//
//  GameFlow.swift
//  SwahiLib
//
//  The shared life cycle of every level-based game: overview, level select, play,
//  pause, save/resume, restart and finish. Each game only supplies what is unique to it.
//

import Foundation

@MainActor
class GameFlowViewModel<Playing: GamePlayingInfo, Finished>: ObservableObject, GameScreenViewModel {
    @Published var phase: GamePhase<Playing, Finished> = .loading

    let gameType: String
    let progressRepo: GameProgressRepo
    let rewardService: GameRewardService
    let soundPlayer: GameSoundPlayer

    var challengeId: String?
    var activityId: String?
    var baseDifficulty: Difficulty = .beginner
    var startedAt = Date()
    var contentSeed = 0

    private(set) lazy var stepTimer = GameStepTimer(
        onTick: { [weak self] seconds in self?.handleTick(seconds) },
        onExpire: { [weak self] in self?.onStepExpired() }
    )

    init(gameType: GameEventType, progressRepo: GameProgressRepo, rewardService: GameRewardService, soundPlayer: GameSoundPlayer) {
        self.gameType = gameType.rawValue
        self.progressRepo = progressRepo
        self.rewardService = rewardService
        self.soundPlayer = soundPlayer
    }

    // MARK: Hooks supplied by each game

    func beginSession(level: Int?, resume: Bool, practice: Bool) async {
        fatalError("Subclasses must override beginSession")
    }

    func onStepExpired() {}

    func saveSnapshot(_ playing: Playing) async {}

    // MARK: Entry points

    // Opens the game: straight into play for a challenge, otherwise the overview.
    func start(challengeId: String?, activityId: String?, difficulty: Difficulty = .beginner) {
        guard case .loading = phase else { return }
        self.challengeId = challengeId
        self.activityId = activityId
        baseDifficulty = difficulty

        Task {
            if challengeId != nil {
                await beginSession(level: nil, resume: false, practice: false)
            } else {
                let record = await progressRepo.progress(for: gameType)
                phase = .overview(points: record.totalPoints)
            }
        }
    }

    func proceedToLevelSelect() {
        Task { await showLevelSelect() }
    }

    func backToLevelSelect() {
        Task { await showLevelSelect() }
    }

    func startPractice() {
        Task { await beginSession(level: 1, resume: false, practice: true) }
    }

    func chooseLevel(_ level: Int) {
        Task {
            guard await progressRepo.canPlay(gameType, level: level) else {
                soundPlayer.play(.locked)
                return
            }
            await beginSession(level: level, resume: true, practice: false)
        }
    }

    func restart() {
        guard case .playing(let state) = phase else { return }
        stepTimer.stop()
        phase = .loading
        Task {
            if !state.practice { await progressRepo.clearSession(gameType) }
            await beginSession(level: state.level, resume: false, practice: state.practice)
        }
    }

    func togglePause() {
        guard case .playing(var state) = phase else { return }
        if state.paused {
            state.paused = false
            phase = .playing(state)
            stepTimer.start(totalSeconds: state.secondsRemaining)
        } else {
            stepTimer.stop()
            state.paused = true
            phase = .playing(state)
        }
    }

    func discardAndExit(onDone: @escaping () -> Void) {
        leave()
        var isPractice = false
        if case .playing(let state) = phase { isPractice = state.practice }
        Task {
            if !isPractice { await progressRepo.clearSession(gameType) }
            onDone()
        }
    }

    func saveAndExit(onDone: @escaping () -> Void) {
        leave()
        guard case .playing(let state) = phase, !state.practice else {
            onDone()
            return
        }
        Task {
            await saveSnapshot(state)
            onDone()
        }
    }

    // Stops the timer and music when the learner leaves the screen.
    func leave() {
        stepTimer.stop()
        soundPlayer.stopMusic()
    }

    // MARK: Helpers for subclasses

    // Works out the difficulty, content seed and any saved progress for a new session.
    func prepareSession(level: Int?, resume: Bool, practice: Bool) async -> GameSessionSetup {
        startedAt = Date()
        let record = await progressRepo.progress(for: gameType)
        var saved: GameSessionRecord?
        if resume && !practice, let candidate = await progressRepo.loadSession(gameType), candidate.level == (level ?? 0) {
            saved = candidate
        }
        contentSeed = saved?.contentSeed ?? SeededRandom.newSeed()
        return GameSessionSetup(
            level: level,
            practice: practice,
            difficulty: level.map { GameLevelConfig.difficulty(forLevel: $0) } ?? baseDifficulty,
            seed: contentSeed,
            saved: saved,
            previousPoints: record.totalPoints
        )
    }

    func beginPlaying(_ playing: Playing) {
        soundPlayer.startMusic()
        phase = .playing(playing)
        stepTimer.start(totalSeconds: playing.secondsRemaining)
    }

    func updatePlaying(_ change: (inout Playing) -> Void) {
        guard case .playing(var state) = phase else { return }
        change(&state)
        phase = .playing(state)
    }

    func elapsedSeconds(minimum: Int = 0) -> Int {
        max(Int(Date().timeIntervalSince(startedAt)), minimum)
    }

    func finishInput(
        activity: ActivityType,
        event: GameEventType,
        titleKey: String,
        difficulty: Difficulty,
        tallyXp: Int,
        isPerfect: Bool,
        score: Int,
        maxScore: Int,
        seconds: Int,
        level: Int?,
        livePoints: Int
    ) -> GameFinishInput {
        GameFinishInput(
            activityType: activity,
            eventType: event,
            title: localized(titleKey),
            difficulty: difficulty,
            tallyXp: tallyXp,
            isPerfect: isPerfect,
            score: score,
            maxScore: maxScore,
            secondsSpent: seconds,
            challengeId: challengeId,
            activityId: activityId,
            level: level,
            livePoints: livePoints
        )
    }

    private func showLevelSelect() async {
        let record = await progressRepo.progress(for: gameType)
        let levels = await progressRepo.levelModels(for: gameType)
        phase = .levelSelect(levels: levels, points: record.totalPoints)
    }

    private func handleTick(_ seconds: Int) {
        guard case .playing(var state) = phase else { return }
        state.secondsRemaining = seconds
        phase = .playing(state)
        if (1...5).contains(seconds) && !state.paused { soundPlayer.play(.tick, volume: 0.5) }
    }
}
