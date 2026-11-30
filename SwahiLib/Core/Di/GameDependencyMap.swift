//
//  GameDependencyMap.swift
//  SwahiLib
//
//  Dependency registrations for the Chemsha Bongo games.
//

import Swinject

extension DependencyMap {
    // Chemsha Bongo: engagement store, repos, sound and the view model factory.
    static func registerGameDependencies(in container: Container) {
        container.register(EngagementStore.self) { _ in
            EngagementStore()
        }.inObjectScope(.container)

        container.register(EngagementRepo.self) { resolver in
            EngagementRepo(store: resolver.resolve(EngagementStore.self)!)
        }.inObjectScope(.container)

        container.register(GameProgressRepo.self) { resolver in
            GameProgressRepo(store: resolver.resolve(EngagementStore.self)!)
        }.inObjectScope(.container)

        container.register(GameRewardService.self) { resolver in
            GameRewardService(
                engagementRepo: resolver.resolve(EngagementRepo.self)!,
                progressRepo: resolver.resolve(GameProgressRepo.self)!
            )
        }.inObjectScope(.container)

        container.register(GameSoundPlayer.self) { resolver in
            GameSoundPlayer(prefsRepo: resolver.resolve(PrefsRepo.self)!)
        }.inObjectScope(.container)

        container.register(GameViewModelFactory.self) { resolver in
            GameViewModelFactory(
                wordRepo: resolver.resolve(WordRepoProtocol.self)!,
                proverbRepo: resolver.resolve(ProverbRepoProtocol.self)!,
                idiomRepo: resolver.resolve(IdiomRepoProtocol.self)!,
                engagementRepo: resolver.resolve(EngagementRepo.self)!,
                progressRepo: resolver.resolve(GameProgressRepo.self)!,
                rewardService: resolver.resolve(GameRewardService.self)!,
                soundPlayer: resolver.resolve(GameSoundPlayer.self)!
            )
        }.inObjectScope(.container)
    }
}
