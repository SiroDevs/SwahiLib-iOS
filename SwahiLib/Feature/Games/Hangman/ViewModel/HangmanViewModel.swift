//
//  HangmanViewModel.swift
//  SwahiLib
//
//  Logic for Hangman: guess the hidden word one letter at a time before the drawing is complete.
//

import Foundation

@MainActor
final class HangmanViewModel: GameFlowViewModel<HangmanPlaying, HangmanFinished> {
    private let wordRepo: WordRepoProtocol
    private let generator = HangmanGenerator()
    private var session: [HangmanRound] = []
    private var finishedRounds: [HangmanRound] = []

    init(
        wordRepo: WordRepoProtocol,
        progressRepo: GameProgressRepo,
        rewardService: GameRewardService,
        soundPlayer: GameSoundPlayer
    ) {
        self.wordRepo = wordRepo
        super.init(gameType: .hangman, progressRepo: progressRepo, rewardService: rewardService, soundPlayer: soundPlayer)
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

        finishedRounds = []
        var index = 0
        var livePoints = 0
        if let saved = setup.saved, let snapshot = decodeSnapshot(HangmanSnapshot.self, from: saved) {
            finishedRounds = snapshot.finishedRounds
            index = min(max(saved.stepIndex, 0), session.count - 1)
            livePoints = saved.livePoints
        }

        let totalSeconds = setup.timerSeconds(default: 60, multiplier: 2)
        beginPlaying(HangmanPlaying(
            round: session[index],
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
        var lostRound = state.round
        lostRound.wrongGuesses = HangmanRound.maxWrongGuesses
        completeRound(lostRound, state: state)
    }

    override func saveSnapshot(_ playing: HangmanPlaying) async {
        await storeSnapshot(playing, stepIndex: playing.roundIndex, snapshot: HangmanSnapshot(finishedRounds: finishedRounds))
    }

    func guessLetter(_ letter: Character) {
        guard case .playing(let state) = phase, !state.locked, !state.paused else { return }
        let updated = HangmanScorer.guess(state.round, letter: letter)
        guard updated != state.round else { return }

        soundPlayer.play(state.round.answer.contains(letter) ? .correct : .wrong)
        if updated.isOver {
            completeRound(updated, state: state)
        } else {
            updatePlaying { $0.round = updated }
        }
    }

    func continueToNext() {
        guard case .playing(let state) = phase, state.locked, !state.paused else { return }
        let nextIndex = state.roundIndex + 1
        guard nextIndex < session.count else {
            finish(state)
            return
        }
        updatePlaying {
            $0.round = session[nextIndex]
            $0.roundIndex = nextIndex
            $0.locked = false
            $0.secondsRemaining = $0.secondsTotal
        }
        stepTimer.start(totalSeconds: state.secondsTotal)
    }

    private func completeRound(_ round: HangmanRound, state: HangmanPlaying) {
        stepTimer.stop()
        finishedRounds.append(round)

        let bonus = round.isWon ? (state.level.map { GameLevelConfig.pointsPerCorrect($0) } ?? 10) : 0
        updatePlaying {
            $0.round = round
            $0.locked = true
            $0.livePoints += bonus
        }
        if case .playing(let updated) = phase {
            persistSnapshot(updated, stepIndex: updated.roundIndex, snapshot: HangmanSnapshot(finishedRounds: finishedRounds))
        }
    }

    private func finish(_ state: HangmanPlaying) {
        leave()
        let seconds = elapsedSeconds(minimum: 1)
        let difficulty = state.level.map { GameLevelConfig.difficulty(forLevel: $0) } ?? baseDifficulty
        let result = HangmanScorer.tally(finishedRounds, difficulty: difficulty, secondsSpent: seconds)

        if state.practice {
            phase = .finished(HangmanFinished(
                result: result, rounds: finishedRounds, unlocked: [], level: state.level,
                pointsEarned: 0, leveledUp: false, practice: true
            ))
            return
        }

        Task {
            let outcome = await rewardService.finish(
                finishInput(
                    activity: .hangman, event: .hangman, titleKey: "game.hangman.title",
                    difficulty: difficulty, tallyXp: result.xpEarned, isPerfect: result.isPerfect,
                    score: result.wonWords, maxScore: result.totalWords, seconds: seconds,
                    level: state.level, livePoints: state.livePoints
                ),
                gameType: gameType
            )
            if state.level != nil { soundPlayer.play(.levelComplete) }

            var finalResult = result
            finalResult.xpEarned = outcome.xpEarned
            phase = .finished(HangmanFinished(
                result: finalResult, rounds: finishedRounds, unlocked: outcome.unlockedAchievements,
                level: state.level, pointsEarned: state.livePoints, leveledUp: outcome.leveledUp, practice: false
            ))
        }
    }
}
