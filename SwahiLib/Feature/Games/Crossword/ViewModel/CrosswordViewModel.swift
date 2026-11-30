//
//  CrosswordViewModel.swift
//  SwahiLib
//
//  Logic for Crossword: fill in crossing words from their clues before the puzzle timer ends.
//

import Foundation

@MainActor
final class CrosswordViewModel: GameFlowViewModel<CrosswordPlaying, CrosswordFinished> {
    private let wordRepo: WordRepoProtocol
    private let idiomRepo: IdiomRepoProtocol
    private let generator = CrosswordGenerator()

    init(
        wordRepo: WordRepoProtocol,
        idiomRepo: IdiomRepoProtocol,
        progressRepo: GameProgressRepo,
        rewardService: GameRewardService,
        soundPlayer: GameSoundPlayer
    ) {
        self.wordRepo = wordRepo
        self.idiomRepo = idiomRepo
        super.init(gameType: .crossword, progressRepo: progressRepo, rewardService: rewardService, soundPlayer: soundPlayer)
    }

    override func beginSession(level: Int?, resume: Bool, practice: Bool) async {
        let setup = await prepareSession(level: level, resume: resume, practice: practice)
        let puzzle = generator.generate(
            words: wordRepo.fetchLocalData(),
            idioms: idiomRepo.fetchLocalData(),
            difficulty: setup.difficulty,
            targetEntries: setup.stepCount(default: 7),
            seed: setup.seed
        )
        guard !puzzle.entries.isEmpty else {
            phase = .empty
            return
        }

        var answers: [String: String] = [:]
        if let saved = setup.saved, let snapshot = decodeSnapshot(CrosswordSnapshot.self, from: saved) {
            answers = snapshot.answers
        }

        let totalSeconds = setup.timerSeconds(default: 180, multiplier: 2)
        beginPlaying(CrosswordPlaying(
            puzzle: puzzle,
            answers: answers,
            focusedEntryId: puzzle.entries.first?.id,
            level: level,
            previousPoints: setup.previousPoints,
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

    override func saveSnapshot(_ playing: CrosswordPlaying) async {
        await storeSnapshot(playing, stepIndex: 0, snapshot: CrosswordSnapshot(answers: playing.answers))
    }

    func focusEntry(_ entryId: String) {
        guard case .playing(let state) = phase, !state.paused else { return }
        soundPlayer.play(.tap)
        updatePlaying { $0.focusedEntryId = entryId }
    }

    func focusEntry(at point: GridPoint) {
        guard case .playing(let state) = phase, let entry = state.entry(at: point) else { return }
        focusEntry(entry.id)
    }

    // Stores the letters typed for an entry, limited to its length and to letters only.
    func updateAnswer(entryId: String, text: String) {
        guard case .playing(let state) = phase, !state.paused,
              let entry = state.puzzle.entries.first(where: { $0.id == entryId }) else { return }
        let cleaned = String(text.uppercased().filter { $0.isLetter }.prefix(entry.answer.count))
        updatePlaying { $0.answers[entryId] = cleaned }
        if case .playing(let updated) = phase {
            persistSnapshot(updated, stepIndex: 0, snapshot: CrosswordSnapshot(answers: updated.answers))
        }
    }

    func finishNow() {
        guard case .playing(let state) = phase, !state.paused else { return }
        soundPlayer.play(.submit)
        finish(state)
    }

    private func finish(_ state: CrosswordPlaying) {
        leave()
        let seconds = elapsedSeconds(minimum: 1)
        let difficulty = state.level.map { GameLevelConfig.difficulty(forLevel: $0) } ?? baseDifficulty
        let result = CrosswordScorer.tally(
            entries: state.puzzle.entries, answers: state.answers, difficulty: difficulty, secondsSpent: seconds
        )
        let pointsEarned = (state.level.map { GameLevelConfig.pointsPerCorrect($0) } ?? 10) * result.correctEntries

        if state.practice {
            phase = .finished(CrosswordFinished(
                result: result, puzzle: state.puzzle, answers: state.answers, unlocked: [],
                level: state.level, pointsEarned: 0, leveledUp: false, practice: true
            ))
            return
        }

        Task {
            let outcome = await rewardService.finish(
                finishInput(
                    activity: .crossword, event: .crossword, titleKey: "game.crossword.title",
                    difficulty: difficulty, tallyXp: result.xpEarned, isPerfect: result.isPerfect,
                    score: result.correctEntries, maxScore: result.totalEntries, seconds: seconds,
                    level: state.level, livePoints: pointsEarned
                ),
                gameType: gameType
            )
            if state.level != nil { soundPlayer.play(.levelComplete) }

            var finalResult = result
            finalResult.xpEarned = outcome.xpEarned
            phase = .finished(CrosswordFinished(
                result: finalResult, puzzle: state.puzzle, answers: state.answers, unlocked: outcome.unlockedAchievements,
                level: state.level, pointsEarned: pointsEarned, leveledUp: outcome.leveledUp, practice: false
            ))
        }
    }
}
