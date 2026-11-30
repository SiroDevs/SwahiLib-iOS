//
//  SentenceBuilderViewModel.swift
//  SwahiLib
//
//  Logic for Sentence Builder: put the shuffled words of a proverb back in order.
//

import Foundation

@MainActor
final class SentenceBuilderViewModel: GameFlowViewModel<SentenceBuilderPlaying, SentenceBuilderFinished> {
    private let proverbRepo: ProverbRepoProtocol
    private let generator = SentenceGenerator()
    private var questions: [SentenceQuestion] = []
    private var answers: [SentenceAnswer] = []

    init(
        proverbRepo: ProverbRepoProtocol,
        progressRepo: GameProgressRepo,
        rewardService: GameRewardService,
        soundPlayer: GameSoundPlayer
    ) {
        self.proverbRepo = proverbRepo
        super.init(gameType: .sentenceBuilder, progressRepo: progressRepo, rewardService: rewardService, soundPlayer: soundPlayer)
    }

    override func beginSession(level: Int?, resume: Bool, practice: Bool) async {
        let setup = await prepareSession(level: level, resume: resume, practice: practice)
        questions = generator.generate(
            proverbs: proverbRepo.fetchLocalData(),
            difficulty: setup.difficulty,
            count: setup.stepCount(default: 5),
            seed: setup.seed
        )
        guard !questions.isEmpty else {
            phase = .empty
            return
        }

        answers = []
        var index = 0
        var livePoints = 0
        if let saved = setup.saved, let snapshot = decodeSnapshot(SentenceBuilderSnapshot.self, from: saved) {
            answers = snapshot.answersSoFar
            index = min(max(saved.stepIndex, 0), questions.count - 1)
            livePoints = saved.livePoints
        }

        let totalSeconds = setup.timerSeconds(default: 60, multiplier: 2)
        beginPlaying(SentenceBuilderPlaying(
            question: questions[index],
            questionIndex: index,
            totalQuestions: questions.count,
            level: level,
            previousPoints: setup.previousPoints,
            livePoints: livePoints,
            secondsRemaining: totalSeconds,
            secondsTotal: totalSeconds,
            practice: practice
        ))
    }

    override func onStepExpired() {
        guard case .playing(let state) = phase, !state.locked else { return }
        soundPlayer.play(.timeUp)
        recordAnswer(state)
    }

    override func saveSnapshot(_ playing: SentenceBuilderPlaying) async {
        await storeSnapshot(playing, stepIndex: playing.questionIndex, snapshot: SentenceBuilderSnapshot(answersSoFar: answers))
    }

    func placeWord(_ index: Int) {
        guard case .playing(let state) = phase, !state.locked, !state.paused, !state.placedIndices.contains(index) else { return }
        soundPlayer.play(.tap)
        updatePlaying { $0.placedIndices.append(index) }
    }

    func removeWord(at position: Int) {
        guard case .playing(let state) = phase, !state.locked, !state.paused, state.placedIndices.indices.contains(position) else { return }
        soundPlayer.play(.tap)
        updatePlaying { $0.placedIndices.remove(at: position) }
    }

    func clearWords() {
        guard case .playing(let state) = phase, !state.locked, !state.paused else { return }
        updatePlaying { $0.placedIndices = [] }
    }

    func submit() {
        guard case .playing(let state) = phase, !state.locked, !state.paused else { return }
        soundPlayer.play(.submit)
        recordAnswer(state)
    }

    func continueToNext() {
        guard case .playing(let state) = phase, state.locked, !state.paused else { return }
        let nextIndex = state.questionIndex + 1
        guard nextIndex < questions.count else {
            finish(state)
            return
        }
        updatePlaying {
            $0.question = questions[nextIndex]
            $0.questionIndex = nextIndex
            $0.placedIndices = []
            $0.locked = false
            $0.lastCorrect = false
            $0.secondsRemaining = $0.secondsTotal
        }
        stepTimer.start(totalSeconds: state.secondsTotal)
    }

    private func recordAnswer(_ state: SentenceBuilderPlaying) {
        stepTimer.stop()
        let correct = SentenceScorer.check(state.question, submittedOrder: state.placedWords)
        answers.append(SentenceAnswer(questionId: state.question.id, submitted: state.placedWords, correct: correct))

        let bonus = correct ? (state.level.map { GameLevelConfig.pointsPerCorrect($0) } ?? 10) : 0
        updatePlaying {
            $0.locked = true
            $0.lastCorrect = correct
            $0.livePoints += bonus
        }
        if case .playing(let updated) = phase {
            persistSnapshot(updated, stepIndex: updated.questionIndex, snapshot: SentenceBuilderSnapshot(answersSoFar: answers))
        }
    }

    private func finish(_ state: SentenceBuilderPlaying) {
        leave()
        let seconds = elapsedSeconds(minimum: 1)
        let difficulty = state.level.map { GameLevelConfig.difficulty(forLevel: $0) } ?? baseDifficulty
        let result = SentenceScorer.tally(answers.map { $0.correct }, difficulty: difficulty, secondsSpent: seconds)
        let reviewed = Array(zip(questions, answers)).map { (question: $0.0, answer: $0.1) }

        if state.practice {
            phase = .finished(SentenceBuilderFinished(
                result: result, reviewed: reviewed, unlocked: [], level: state.level,
                pointsEarned: 0, leveledUp: false, practice: true
            ))
            return
        }

        Task {
            let outcome = await rewardService.finish(
                finishInput(
                    activity: .sentenceBuilder, event: .sentenceBuilder, titleKey: "game.sentenceBuilder.title",
                    difficulty: difficulty, tallyXp: result.xpEarned, isPerfect: result.isPerfect,
                    score: result.correctAnswers, maxScore: result.totalQuestions, seconds: seconds,
                    level: state.level, livePoints: state.livePoints
                ),
                gameType: gameType
            )
            if state.level != nil { soundPlayer.play(.levelComplete) }

            var finalResult = result
            finalResult.xpEarned = outcome.xpEarned
            phase = .finished(SentenceBuilderFinished(
                result: finalResult, reviewed: reviewed, unlocked: outcome.unlockedAchievements,
                level: state.level, pointsEarned: state.livePoints, leveledUp: outcome.leveledUp, practice: false
            ))
        }
    }
}
