//
//  SpellingViewModel.swift
//  SwahiLib
//
//  Logic for Spelling: read a clue and type the word, with partial credit for near misses.
//

import Foundation

@MainActor
final class SpellingViewModel: GameFlowViewModel<SpellingPlaying, SpellingFinished> {
    private let wordRepo: WordRepoProtocol
    private let generator = SpellingGenerator()
    private var questions: [SpellingQuestion] = []
    private var rounds: [SpellingRoundResult] = []

    init(
        wordRepo: WordRepoProtocol,
        progressRepo: GameProgressRepo,
        rewardService: GameRewardService,
        soundPlayer: GameSoundPlayer
    ) {
        self.wordRepo = wordRepo
        super.init(gameType: .spelling, progressRepo: progressRepo, rewardService: rewardService, soundPlayer: soundPlayer)
    }

    override func beginSession(level: Int?, resume: Bool, practice: Bool) async {
        let setup = await prepareSession(level: level, resume: resume, practice: practice)
        questions = generator.generate(
            words: wordRepo.fetchLocalData(),
            difficulty: setup.difficulty,
            count: setup.stepCount(default: 5),
            seed: setup.seed
        )
        guard !questions.isEmpty else {
            phase = .empty
            return
        }

        rounds = []
        var index = 0
        var livePoints = 0
        if let saved = setup.saved, let snapshot = decodeSnapshot(SpellingSnapshot.self, from: saved) {
            rounds = snapshot.roundsSoFar
            index = min(max(saved.stepIndex, 0), questions.count - 1)
            livePoints = saved.livePoints
        }

        let totalSeconds = setup.timerSeconds(default: 45)
        beginPlaying(SpellingPlaying(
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
        recordRound(state)
    }

    override func saveSnapshot(_ playing: SpellingPlaying) async {
        await storeSnapshot(playing, stepIndex: playing.questionIndex, snapshot: SpellingSnapshot(roundsSoFar: rounds))
    }

    func updateTyped(_ text: String) {
        guard case .playing(let state) = phase, !state.locked, !state.paused else { return }
        updatePlaying { $0.typed = text }
    }

    // Fills in the next correct letter; each hint lowers the credit for this word.
    func useHint() {
        guard case .playing(let state) = phase, !state.locked, !state.paused else { return }
        let revealed = state.revealedCount + 1
        guard revealed <= state.question.answer.count else { return }
        soundPlayer.play(.tap)
        updatePlaying {
            $0.revealedCount = revealed
            $0.hintsUsed += 1
            $0.typed = String($0.question.answer.prefix(revealed))
        }
    }

    func submit() {
        guard case .playing(let state) = phase, !state.locked, !state.paused else { return }
        soundPlayer.play(.submit)
        recordRound(state)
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
            $0.typed = ""
            $0.revealedCount = 0
            $0.hintsUsed = 0
            $0.locked = false
            $0.lastResult = nil
            $0.secondsRemaining = $0.secondsTotal
        }
        stepTimer.start(totalSeconds: state.secondsTotal)
    }

    private func recordRound(_ state: SpellingPlaying) {
        stepTimer.stop()
        let result = SpellingScorer.checkAnswer(state.question, typed: state.typed, hintsUsed: state.hintsUsed)
        rounds.append(result)

        let fullPoints = state.level.map { GameLevelConfig.pointsPerCorrect($0) } ?? 10
        let bonus = Int(Double(fullPoints) * result.partialCredit)
        updatePlaying {
            $0.locked = true
            $0.lastResult = result
            $0.livePoints += bonus
        }
        if case .playing(let updated) = phase {
            persistSnapshot(updated, stepIndex: updated.questionIndex, snapshot: SpellingSnapshot(roundsSoFar: rounds))
        }
    }

    private func finish(_ state: SpellingPlaying) {
        leave()
        let seconds = elapsedSeconds(minimum: 1)
        let difficulty = state.level.map { GameLevelConfig.difficulty(forLevel: $0) } ?? baseDifficulty
        let result = SpellingScorer.tally(rounds, difficulty: difficulty, secondsSpent: seconds)
        let reviewed = Array(zip(questions, rounds)).map { (question: $0.0, round: $0.1) }

        if state.practice {
            phase = .finished(SpellingFinished(
                result: result, reviewed: reviewed, unlocked: [], level: state.level,
                pointsEarned: 0, leveledUp: false, practice: true
            ))
            return
        }

        Task {
            let outcome = await rewardService.finish(
                finishInput(
                    activity: .spellingChallenge, event: .spelling, titleKey: "game.spelling.title",
                    difficulty: difficulty, tallyXp: result.xpEarned, isPerfect: result.isPerfect,
                    score: result.fullyCorrectCount, maxScore: result.totalQuestions, seconds: seconds,
                    level: state.level, livePoints: state.livePoints
                ),
                gameType: gameType
            )
            if state.level != nil { soundPlayer.play(.levelComplete) }

            var finalResult = result
            finalResult.xpEarned = outcome.xpEarned
            phase = .finished(SpellingFinished(
                result: finalResult, reviewed: reviewed, unlocked: outcome.unlockedAchievements,
                level: state.level, pointsEarned: state.livePoints, leveledUp: outcome.leveledUp, practice: false
            ))
        }
    }
}
