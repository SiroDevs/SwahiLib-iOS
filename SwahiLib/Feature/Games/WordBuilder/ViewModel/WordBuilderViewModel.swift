//
//  WordBuilderViewModel.swift
//  SwahiLib
//
//  Logic for Word Builder: put scrambled letters in the right order to spell the word.
//

import Foundation

@MainActor
final class WordBuilderViewModel: GameFlowViewModel<WordBuilderPlaying, WordBuilderFinished> {
    private let wordRepo: WordRepoProtocol
    private let generator = WordGenerator()
    private var session: [ScrambledWord] = []
    private var rounds: [WordRoundResult] = []

    init(
        wordRepo: WordRepoProtocol,
        progressRepo: GameProgressRepo,
        rewardService: GameRewardService,
        soundPlayer: GameSoundPlayer
    ) {
        self.wordRepo = wordRepo
        super.init(gameType: .wordBuilder, progressRepo: progressRepo, rewardService: rewardService, soundPlayer: soundPlayer)
    }

    override func beginSession(level: Int?, resume: Bool, practice: Bool) async {
        let setup = await prepareSession(level: level, resume: resume, practice: practice)
        session = generator.session(
            words: wordRepo.fetchLocalData(),
            difficulty: setup.difficulty,
            count: setup.stepCount(default: 5),
            seed: setup.seed
        )
        guard !session.isEmpty else {
            phase = .empty
            return
        }

        rounds = []
        var index = 0
        var livePoints = 0
        if let saved = setup.saved, let snapshot = decodeSnapshot(WordBuilderSnapshot.self, from: saved) {
            rounds = snapshot.roundsSoFar
            index = min(max(saved.stepIndex, 0), session.count - 1)
            livePoints = saved.livePoints
        }

        let totalSeconds = setup.timerSeconds(default: 45)
        beginPlaying(WordBuilderPlaying(
            word: session[index],
            roundIndex: index,
            totalRounds: session.count,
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
        recordRound(state, gaveUp: true)
    }

    override func saveSnapshot(_ playing: WordBuilderPlaying) async {
        await storeSnapshot(playing, stepIndex: playing.roundIndex, snapshot: WordBuilderSnapshot(roundsSoFar: rounds))
    }

    func pickLetter(_ index: Int) {
        guard case .playing(let state) = phase, !state.locked, !state.paused, !state.pickedIndices.contains(index) else { return }
        soundPlayer.play(.tap)
        updatePlaying { $0.pickedIndices.append(index) }
    }

    func clearPicks() {
        guard case .playing(let state) = phase, !state.locked, !state.paused else { return }
        updatePlaying { $0.pickedIndices = Array($0.pickedIndices.prefix($0.revealedCount)) }
    }

    // Reveals the next correct letter by picking its tile; each hint lowers the round's reward.
    func useHint() {
        guard case .playing(let state) = phase, !state.locked, !state.paused else { return }
        let answer = Array(state.word.answer)
        guard state.revealedCount < answer.count else { return }

        let nextLetter = answer[state.revealedCount]
        guard let tileIndex = state.word.scrambledLetters.indices.first(where: {
            !state.pickedIndices.contains($0) && state.word.scrambledLetters[$0] == nextLetter
        }) else { return }

        soundPlayer.play(.tap)
        updatePlaying {
            $0.pickedIndices.append(tileIndex)
            $0.revealedCount += 1
            $0.hintsUsed += 1
        }
    }

    func submit() {
        guard case .playing(let state) = phase, !state.locked, !state.paused else { return }
        soundPlayer.play(.submit)
        recordRound(state, gaveUp: false)
    }

    func continueToNext() {
        guard case .playing(let state) = phase, state.locked, !state.paused else { return }
        let nextIndex = state.roundIndex + 1
        guard nextIndex < session.count else {
            finish(state)
            return
        }
        updatePlaying {
            $0.word = session[nextIndex]
            $0.roundIndex = nextIndex
            $0.pickedIndices = []
            $0.revealedCount = 0
            $0.hintsUsed = 0
            $0.locked = false
            $0.secondsRemaining = $0.secondsTotal
        }
        stepTimer.start(totalSeconds: state.secondsTotal)
    }

    private func recordRound(_ state: WordBuilderPlaying, gaveUp: Bool) {
        stepTimer.stop()
        let seconds = elapsedSeconds()
        let result = gaveUp
            ? WordRoundResult(wordId: state.word.id, correct: false, hintsUsed: state.hintsUsed, secondsSpent: seconds, gaveUp: true)
            : WordScorer.checkAnswer(state.word, typed: state.assembled, hintsUsed: state.hintsUsed, secondsSpent: seconds)
        rounds.append(result)

        let bonus = result.correct ? (state.level.map { GameLevelConfig.pointsPerCorrect($0) } ?? 10) : 0
        updatePlaying {
            $0.locked = true
            $0.livePoints += bonus
        }
        if case .playing(let updated) = phase {
            persistSnapshot(updated, stepIndex: updated.roundIndex, snapshot: WordBuilderSnapshot(roundsSoFar: rounds))
        }
    }

    private func finish(_ state: WordBuilderPlaying) {
        leave()
        let seconds = elapsedSeconds(minimum: 1)
        let difficulty = state.level.map { GameLevelConfig.difficulty(forLevel: $0) } ?? baseDifficulty
        let result = WordScorer.tally(rounds, difficulty: difficulty, secondsSpent: seconds)
        let reviewed = Array(zip(session, rounds)).map { (word: $0.0, result: $0.1) }

        if state.practice {
            phase = .finished(WordBuilderFinished(
                result: result, rounds: reviewed, unlocked: [], level: state.level,
                pointsEarned: 0, leveledUp: false, practice: true
            ))
            return
        }

        Task {
            let outcome = await rewardService.finish(
                finishInput(
                    activity: .wordBuilder, event: .wordBuilder, titleKey: "game.wordBuilder.title",
                    difficulty: difficulty, tallyXp: result.xpEarned, isPerfect: result.isPerfect,
                    score: result.correctWords, maxScore: result.totalWords, seconds: seconds,
                    level: state.level, livePoints: state.livePoints
                ),
                gameType: gameType
            )
            if state.level != nil { soundPlayer.play(.levelComplete) }

            var finalResult = result
            finalResult.xpEarned = outcome.xpEarned
            phase = .finished(WordBuilderFinished(
                result: finalResult, rounds: reviewed, unlocked: outcome.unlockedAchievements,
                level: state.level, pointsEarned: state.livePoints, leveledUp: outcome.leveledUp, practice: false
            ))
        }
    }
}
