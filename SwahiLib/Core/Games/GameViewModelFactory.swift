//
//  GameViewModelFactory.swift
//  SwahiLib
//
//  Builds the game view models. They are main-actor isolated, so they are created
//  through these @MainActor methods instead of directly inside the DI container.
//

import Foundation

final class GameViewModelFactory {
    private let wordRepo: WordRepoProtocol
    private let proverbRepo: ProverbRepoProtocol
    private let idiomRepo: IdiomRepoProtocol
    private let engagementRepo: EngagementRepo
    private let progressRepo: GameProgressRepo
    private let rewardService: GameRewardService
    private let soundPlayer: GameSoundPlayer
    private var sharedHub: GamesHubViewModel?

    init(
        wordRepo: WordRepoProtocol,
        proverbRepo: ProverbRepoProtocol,
        idiomRepo: IdiomRepoProtocol,
        engagementRepo: EngagementRepo,
        progressRepo: GameProgressRepo,
        rewardService: GameRewardService,
        soundPlayer: GameSoundPlayer
    ) {
        self.wordRepo = wordRepo
        self.proverbRepo = proverbRepo
        self.idiomRepo = idiomRepo
        self.engagementRepo = engagementRepo
        self.progressRepo = progressRepo
        self.rewardService = rewardService
        self.soundPlayer = soundPlayer
    }

    // The hub is shared so the launch-time daily reward and the Engage tab see the same state.
    @MainActor
    func makeGamesHub() -> GamesHubViewModel {
        if let sharedHub { return sharedHub }
        let hub = GamesHubViewModel(engagementRepo: engagementRepo)
        sharedHub = hub
        return hub
    }

    @MainActor
    func makeProgress() -> MyProgressViewModel {
        MyProgressViewModel(engagementRepo: engagementRepo)
    }

    @MainActor
    func makeQuiz() -> QuizViewModel {
        QuizViewModel(
            wordRepo: wordRepo, proverbRepo: proverbRepo, engagementRepo: engagementRepo,
            progressRepo: progressRepo, rewardService: rewardService, soundPlayer: soundPlayer
        )
    }

    @MainActor
    func makeWordBuilder() -> WordBuilderViewModel {
        WordBuilderViewModel(wordRepo: wordRepo, progressRepo: progressRepo, rewardService: rewardService, soundPlayer: soundPlayer)
    }

    @MainActor
    func makeSentenceBuilder() -> SentenceBuilderViewModel {
        SentenceBuilderViewModel(proverbRepo: proverbRepo, progressRepo: progressRepo, rewardService: rewardService, soundPlayer: soundPlayer)
    }

    @MainActor
    func makeSpelling() -> SpellingViewModel {
        SpellingViewModel(wordRepo: wordRepo, progressRepo: progressRepo, rewardService: rewardService, soundPlayer: soundPlayer)
    }

    @MainActor
    func makeHangman() -> HangmanViewModel {
        HangmanViewModel(wordRepo: wordRepo, progressRepo: progressRepo, rewardService: rewardService, soundPlayer: soundPlayer)
    }

    @MainActor
    func makeCrossword() -> CrosswordViewModel {
        CrosswordViewModel(
            wordRepo: wordRepo, idiomRepo: idiomRepo, progressRepo: progressRepo,
            rewardService: rewardService, soundPlayer: soundPlayer
        )
    }

    @MainActor
    func makeSudoku() -> SudokuViewModel {
        SudokuViewModel(wordRepo: wordRepo, progressRepo: progressRepo, rewardService: rewardService, soundPlayer: soundPlayer)
    }
}
