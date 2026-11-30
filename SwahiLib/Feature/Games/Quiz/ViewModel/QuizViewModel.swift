//
//  QuizViewModel.swift
//  SwahiLib
//
//  Logic for the vocabulary and proverb quiz: setup, timed questions, pause, resume and rewards.
//

import Foundation

@MainActor
final class QuizViewModel: ObservableObject {
    static let stepSeconds = 60
    static let pointsPerCorrect = 10
    static let questionCountRange = 3...50

    @Published var phase: QuizPhase = .loading
    let soundPlayer: GameSoundPlayer

    let wordRepo: WordRepoProtocol
    let proverbRepo: ProverbRepoProtocol
    let engagementRepo: EngagementRepo
    let progressRepo: GameProgressRepo
    let rewardService: GameRewardService

    var challengeId: String?
    var activityId: String?
    var difficulty: Difficulty = .beginner
    var source: QuizContentSource = .words
    var questionCount = 10
    var startedAt = Date()
    var contentSeed = 0

    lazy var stepTimer = GameStepTimer(
        onTick: { [weak self] seconds in self?.handleTick(seconds) },
        onExpire: { [weak self] in self?.handleExpired() }
    )

    var eventType: GameEventType { source == .proverbs ? .proverb : .quiz }
    var gameType: String { eventType.rawValue }

    init(
        wordRepo: WordRepoProtocol,
        proverbRepo: ProverbRepoProtocol,
        engagementRepo: EngagementRepo,
        progressRepo: GameProgressRepo,
        rewardService: GameRewardService,
        soundPlayer: GameSoundPlayer
    ) {
        self.wordRepo = wordRepo
        self.proverbRepo = proverbRepo
        self.engagementRepo = engagementRepo
        self.progressRepo = progressRepo
        self.rewardService = rewardService
        self.soundPlayer = soundPlayer
    }

    func start(challengeId: String?, activityId: String?, difficulty: Difficulty, questionCount: Int, source: QuizContentSource) {
        guard case .loading = phase else { return }
        self.challengeId = challengeId
        self.activityId = activityId
        self.source = source
        self.difficulty = difficulty
        self.questionCount = questionCount

        Task {
            if challengeId != nil {
                await beginSession(resume: false, practice: false)
                return
            }
            let recommended = await engagementRepo.recommendedDifficulty(for: eventType)
            let progress = await progressRepo.progress(for: gameType)
            phase = .setup(QuizSetup(previousPoints: progress.totalPoints, difficulty: recommended, questionCount: questionCount))
        }
    }

    func updateSetupDifficulty(_ newDifficulty: Difficulty) {
        guard case .setup(var setup) = phase else { return }
        setup.difficulty = newDifficulty
        phase = .setup(setup)
    }

    func updateSetupCount(by delta: Int) {
        guard case .setup(var setup) = phase else { return }
        setup.questionCount = min(max(setup.questionCount + delta, Self.questionCountRange.lowerBound), Self.questionCountRange.upperBound)
        phase = .setup(setup)
    }

    func confirmSetup(practice: Bool) {
        guard case .setup(let setup) = phase else { return }
        difficulty = setup.difficulty
        questionCount = practice ? min(3, setup.questionCount) : setup.questionCount
        phase = .loading
        Task { await beginSession(resume: !practice, practice: practice) }
    }

    func submitChoice(_ optionId: String) {
        submit { QuizScorer.checkChoice($0, selectedOptionId: optionId) }
    }

    func submitTyped(_ text: String) {
        submit { QuizScorer.checkTyped($0, typed: text) }
    }

    func submitMatches(_ connectedPairs: [String: String]) {
        submit { QuizScorer.checkMatches($0, connectedPairs: connectedPairs) }
    }

    func continueToNext() {
        guard case .playing(let state) = phase, state.answered, !state.paused else { return }
        advance(state)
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

    func restart() {
        var isPractice = false
        if case .playing(let state) = phase { isPractice = state.practice }
        stepTimer.stop()
        phase = .loading
        Task {
            if !isPractice { await progressRepo.clearSession(gameType) }
            await beginSession(resume: false, practice: isPractice)
        }
    }

    func discardAndExit(onDone: @escaping () -> Void) {
        leave()
        Task {
            await progressRepo.clearSession(gameType)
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

    func leave() {
        stepTimer.stop()
        soundPlayer.stopMusic()
    }
}
