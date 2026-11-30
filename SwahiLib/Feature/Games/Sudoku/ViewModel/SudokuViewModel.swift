//
//  SudokuViewModel.swift
//  SwahiLib
//
//  Logic for the word search: tap the first and last letter of each hidden word.
//

import Foundation

@MainActor
final class SudokuViewModel: GameFlowViewModel<SudokuPlaying, SudokuFinished> {
    private let wordRepo: WordRepoProtocol
    private let generator = SudokuGenerator()
    var theme: SudokuTheme = .random

    init(
        wordRepo: WordRepoProtocol,
        progressRepo: GameProgressRepo,
        rewardService: GameRewardService,
        soundPlayer: GameSoundPlayer
    ) {
        self.wordRepo = wordRepo
        super.init(gameType: .sudoku, progressRepo: progressRepo, rewardService: rewardService, soundPlayer: soundPlayer)
    }

    override func beginSession(level: Int?, resume: Bool, practice: Bool) async {
        let setup = await prepareSession(level: level, resume: resume, practice: practice)
        let puzzle = generator.generate(
            words: wordRepo.fetchLocalData(),
            difficulty: setup.difficulty,
            theme: theme,
            wordCount: setup.stepCount(default: 8),
            seed: setup.seed,
            easyFillerPool: level.map { GameLevelConfig.isEasyLevel($0) } ?? false
        )
        guard !puzzle.words.isEmpty else {
            phase = .empty
            return
        }

        var words = puzzle.words
        var livePoints = 0
        if let saved = setup.saved, let snapshot = decodeSnapshot(SudokuSnapshot.self, from: saved) {
            let found = Set(snapshot.foundWords)
            words = words.map { placed in
                var copy = placed
                copy.found = found.contains(placed.word)
                return copy
            }
            livePoints = saved.livePoints
        }

        let totalSeconds = setup.timerSeconds(default: 180, multiplier: 2)
        beginPlaying(SudokuPlaying(
            puzzle: puzzle,
            words: words,
            level: level,
            previousPoints: setup.previousPoints,
            livePoints: livePoints,
            secondsRemaining: totalSeconds,
            secondsTotal: totalSeconds,
            practice: practice
        ))
    }

    override func onStepExpired() {
        guard case .playing(let state) = phase else { return }
        soundPlayer.play(.timeUp)
        finish(state)
    }

    override func saveSnapshot(_ playing: SudokuPlaying) async {
        await storeSnapshot(playing, stepIndex: 0, snapshot: snapshot(of: playing))
    }

    // The first tap marks the start of a word and the second tap marks its end.
    func tapCell(row: Int, col: Int) {
        guard case .playing(let state) = phase, !state.paused else { return }
        let tapped = GridPoint(row: row, col: col)

        guard let start = state.selectionStart else {
            soundPlayer.play(.tap)
            updatePlaying { $0.selectionStart = tapped }
            return
        }
        guard start != tapped else {
            updatePlaying { $0.selectionStart = nil }
            return
        }

        if let found = SudokuScorer.matchSelection(state.words, start: start, end: tapped) {
            onWordFound(found.word)
        } else {
            soundPlayer.play(.wrong)
            updatePlaying { $0.selectionStart = nil }
        }
    }

    func giveUp() {
        guard case .playing(let state) = phase, !state.paused else { return }
        soundPlayer.play(.submit)
        finish(state)
    }

    private func onWordFound(_ foundWord: String) {
        guard case .playing(let state) = phase else { return }
        soundPlayer.play(.correct)
        let bonus = state.level.map { GameLevelConfig.pointsPerCorrect($0) } ?? 10
        updatePlaying { playing in
            playing.words = playing.words.map { placed in
                var copy = placed
                if placed.word == foundWord { copy.found = true }
                return copy
            }
            playing.selectionStart = nil
            playing.lastFoundWord = foundWord
            playing.livePoints += bonus
        }

        guard case .playing(let updated) = phase else { return }
        persistSnapshot(updated, stepIndex: 0, snapshot: snapshot(of: updated))
        if updated.words.allSatisfy({ $0.found }) { finish(updated) }
    }

    private func snapshot(of playing: SudokuPlaying) -> SudokuSnapshot {
        SudokuSnapshot(foundWords: playing.words.filter { $0.found }.map { $0.word })
    }

    private func finish(_ state: SudokuPlaying) {
        leave()
        let seconds = elapsedSeconds(minimum: 1)
        let difficulty = state.level.map { GameLevelConfig.difficulty(forLevel: $0) } ?? baseDifficulty
        let result = SudokuScorer.tally(state.words, difficulty: difficulty, secondsSpent: seconds)

        if state.practice {
            phase = .finished(SudokuFinished(
                result: result, words: state.words, unlocked: [], level: state.level,
                pointsEarned: 0, leveledUp: false, practice: true
            ))
            return
        }

        Task {
            let outcome = await rewardService.finish(
                finishInput(
                    activity: .sudoku, event: .sudoku, titleKey: "game.sudoku.title",
                    difficulty: difficulty, tallyXp: result.xpEarned, isPerfect: result.isPerfect,
                    score: result.foundWords, maxScore: result.totalWords, seconds: seconds,
                    level: state.level, livePoints: state.livePoints
                ),
                gameType: gameType
            )
            if state.level != nil { soundPlayer.play(.levelComplete) }

            var finalResult = result
            finalResult.xpEarned = outcome.xpEarned
            phase = .finished(SudokuFinished(
                result: finalResult, words: state.words, unlocked: outcome.unlockedAchievements,
                level: state.level, pointsEarned: state.livePoints, leveledUp: outcome.leveledUp, practice: false
            ))
        }
    }
}
