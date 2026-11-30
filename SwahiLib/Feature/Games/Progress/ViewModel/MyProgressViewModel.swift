//
//  MyProgressViewModel.swift
//  SwahiLib
//
//  Loads everything the progress, challenges, achievements and statistics screens show.
//

import Foundation

@MainActor
final class MyProgressViewModel: ObservableObject {
    @Published private(set) var progress: UserProgress?
    @Published private(set) var challenges: [Challenge] = []
    @Published private(set) var stats: StatisticsSummary?
    @Published private(set) var achievements: [Achievement] = []
    @Published private(set) var recommendations: [ActivityRecommendation] = []

    private let engagementRepo: EngagementRepo

    init(engagementRepo: EngagementRepo) {
        self.engagementRepo = engagementRepo
    }

    func refresh() {
        Task {
            progress = await engagementRepo.currentProgress()
            challenges = await engagementRepo.activeChallenges()
            stats = await engagementRepo.statistics()
            achievements = await engagementRepo.achievementsWithStatus()
            recommendations = await engagementRepo.recommendedActivities()
        }
    }

    // Marks an activity that has no game (like reading the word of the day) as done.
    func completeActivity(challengeId: String, activityId: String) {
        Task {
            _ = await engagementRepo.markActivityComplete(challengeId: challengeId, activityId: activityId)
            refresh()
        }
    }
}
