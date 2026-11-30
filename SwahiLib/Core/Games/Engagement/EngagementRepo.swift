//
//  EngagementRepo.swift
//  SwahiLib
//
//  The single entry point the games use for XP, streaks, challenges, achievements and stats.
//

import Foundation

struct DailyLoginOutcome {
    let streakDay: Int
    let reward: AwardResult?
    let newAchievements: [Achievement]
}

final class EngagementRepo {
    private let store: EngagementStore
    private let clock: EngagementClock

    init(store: EngagementStore, clock: EngagementClock = SystemEngagementClock()) {
        self.store = store
        self.clock = clock
    }

    // Runs once per app launch: updates the streak, creates challenges, and gives the daily reward.
    func onAppOpen() async -> DailyLoginOutcome {
        let clock = self.clock
        return await store.mutate { state in
            let streak = EngagementRepo.recordDailyVisit(&state, clock)
            ChallengeEngine.ensureAllChallenges(state: &state, clock: clock)
            let streakAchievements = AchievementEngine.checkForUnlocks(state: &state, streak: streak, clock: clock)

            let today = TimeKeys.today(clock)
            let award = RewardsEngine.grantDailyLogin(
                streakDay: streak,
                alreadyClaimedToday: state.streak.lastDailyLoginDate == today,
                state: &state,
                clock: clock
            )
            if award != nil { state.streak.lastDailyLoginDate = today }

            return DailyLoginOutcome(
                streakDay: streak,
                reward: award,
                newAchievements: streakAchievements + (award?.unlockedAchievements ?? [])
            )
        }
    }

    func awardXp(_ award: XpAward) async -> AwardResult {
        let clock = self.clock
        return await store.mutate { XpEngine.award(award, state: &$0, clock: clock) }
    }

    func currentProgress() async -> UserProgress {
        await store.read { XpEngine.userProgress(from: $0) }
    }

    func activeChallenges() async -> [Challenge] {
        let clock = self.clock
        return await store.read { ChallengeEngine.activeChallenges(state: $0, clock: clock) }
    }

    func markActivityComplete(challengeId: String, activityId: String, secondsSpent: Int = 0) async -> ChallengeCompletion? {
        let clock = self.clock
        return await store.mutate {
            ChallengeEngine.markActivityComplete(
                state: &$0,
                challengeId: challengeId,
                activityId: activityId,
                secondsSpent: secondsSpent,
                clock: clock
            )
        }
    }

    func statistics() async -> StatisticsSummary {
        let clock = self.clock
        return await store.read { StatisticsEngine.summary(state: $0, clock: clock) }
    }

    func achievementsWithStatus() async -> [Achievement] {
        await store.read { AchievementEngine.catalogWithStatus($0) }
    }

    func recommendedDifficulty(for type: GameEventType) async -> Difficulty {
        await store.read { DifficultyEngine.recommend(type: type.rawValue, state: $0) }
    }

    func recommendedActivities(limit: Int = 3) async -> [ActivityRecommendation] {
        await store.read { RecommendationEngine.recommendations(state: $0, limit: limit) }
    }

    // Records a finished game and returns any achievements it unlocked.
    func recordLearningEvent(
        type: GameEventType,
        title: String,
        referenceId: String? = nil,
        score: Int? = nil,
        maxScore: Int? = nil,
        xpEarned: Int = 0,
        secondsSpent: Int = 0
    ) async -> [Achievement] {
        let clock = self.clock
        return await store.mutate { state in
            StatisticsEngine.recordEvent(
                state: &state,
                type: type,
                title: title,
                referenceId: referenceId,
                score: score,
                maxScore: maxScore,
                xpEarned: xpEarned,
                secondsSpent: secondsSpent,
                clock: clock
            )
            return AchievementEngine.checkForUnlocks(state: &state, streak: 0, clock: clock)
        }
    }

    // Wipes XP, streaks, challenges, achievements, statistics and saved game progress.
    func clearAllEngagementData() async {
        await store.reset()
    }

    private static func recordDailyVisit(_ state: inout EngagementState, _ clock: EngagementClock) -> Int {
        let today = TimeKeys.today(clock)
        if state.streak.lastDate == today { return state.streak.count }

        let continuesStreak = state.streak.lastDate == TimeKeys.daysAgoKey(1, clock)
        state.streak.count = continuesStreak ? state.streak.count + 1 : 1
        state.streak.lastDate = today
        state.streak.best = max(state.streak.best, state.streak.count)
        return state.streak.count
    }
}
