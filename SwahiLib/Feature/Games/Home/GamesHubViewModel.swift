//
//  GamesHubViewModel.swift
//  SwahiLib
//
//  Feeds the Chemsha Bongo tab: the learner's XP summary and the once-a-day login reward.
//

import Foundation

@MainActor
final class GamesHubViewModel: ObservableObject {
    @Published private(set) var progress: UserProgress?
    @Published var loginOutcome: DailyLoginOutcome?

    private let engagementRepo: EngagementRepo
    private var didHandleAppOpen = false

    init(engagementRepo: EngagementRepo) {
        self.engagementRepo = engagementRepo
    }

    // Runs once per launch: updates the streak, creates today's challenges and gives the login reward.
    func onAppOpen() {
        guard !didHandleAppOpen else { return }
        didHandleAppOpen = true
        Task {
            let outcome = await engagementRepo.onAppOpen()
            progress = await engagementRepo.currentProgress()
            if outcome.reward != nil || !outcome.newAchievements.isEmpty { loginOutcome = outcome }
        }
    }

    func refresh() {
        Task { progress = await engagementRepo.currentProgress() }
    }

    func dismissLoginOutcome() {
        loginOutcome = nil
    }
}
