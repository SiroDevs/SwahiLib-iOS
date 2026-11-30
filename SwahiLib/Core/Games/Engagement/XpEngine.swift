//
//  XpEngine.swift
//  SwahiLib
//
//  Awards XP, levels the learner up, and hands out coins.
//

import Foundation

enum XpEngine {
    // Adds XP to the learner's progress and checks for newly unlocked achievements.
    static func award(_ award: XpAward, state: inout EngagementState, clock: EngagementClock) -> AwardResult {
        let adjustedAmount = max(0, Int(Float(award.amount) * RewardRules.sourceMultiplier(award.source)))
        let previousLevel = state.progress.level

        state.progress.totalXp += adjustedAmount
        state.progress.level = LevelCurve.levelForXp(state.progress.totalXp)
        state.progress.totalLearningSeconds += award.secondsSpent
        state.mutateDay(TimeKeys.today(clock)) { day in
            day.xpEarned += adjustedAmount
            day.secondsSpent += award.secondsSpent
            day.visited = true
        }

        // A level-up can itself unlock an achievement, so check after progress is updated.
        let unlocked = AchievementEngine.checkForUnlocks(state: &state, streak: 0, clock: clock)
        return AwardResult(
            progress: userProgress(from: state),
            leveledUp: state.progress.level > previousLevel,
            previousLevel: previousLevel,
            unlockedAchievements: unlocked,
            coinsAwarded: 0
        )
    }

    static func userProgress(from state: EngagementState) -> UserProgress {
        let within = LevelCurve.progressWithin(state.progress.totalXp)
        return UserProgress(
            totalXp: state.progress.totalXp,
            coins: state.progress.coins,
            level: state.progress.level,
            xpIntoLevel: within.into,
            xpForNextLevel: within.span,
            currentStreak: state.streak.count,
            bestStreak: state.streak.best,
            challengesCompleted: state.progress.challengesCompleted,
            activitiesCompleted: state.progress.activitiesCompleted
        )
    }
}

enum RewardsEngine {
    static func grantCoins(_ amount: Int, state: inout EngagementState) {
        state.progress.coins = max(0, state.progress.coins + amount)
    }

    // Spends coins if the learner can afford it; returns whether the purchase went through.
    static func spendCoins(_ amount: Int, state: inout EngagementState) -> Bool {
        guard state.progress.coins >= amount else { return false }
        state.progress.coins -= amount
        return true
    }

    // Gives the once-a-day login reward and any streak milestone bonus.
    static func grantDailyLogin(
        streakDay: Int,
        alreadyClaimedToday: Bool,
        state: inout EngagementState,
        clock: EngagementClock
    ) -> AwardResult? {
        guard !alreadyClaimedToday else { return nil }

        let coinReward = RewardRules.dailyLoginCoins(streakDay)
        let milestoneXp = RewardRules.streakMilestoneXp(streakDay)
        if coinReward > 0 { grantCoins(coinReward, state: &state) }

        var loginAward = XpEngine.award(
            XpAward(source: .dailyLogin, amount: RewardRules.dailyLoginXp(streakDay)),
            state: &state,
            clock: clock
        )
        if milestoneXp > 0 {
            _ = XpEngine.award(
                XpAward(source: .streakBonus, amount: milestoneXp, referenceId: "streak_\(streakDay)"),
                state: &state,
                clock: clock
            )
        }
        loginAward.coinsAwarded = coinReward
        return loginAward
    }
}
