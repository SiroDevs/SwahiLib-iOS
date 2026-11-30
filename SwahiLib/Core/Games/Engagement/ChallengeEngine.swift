//
//  ChallengeEngine.swift
//  SwahiLib
//
//  Creates the daily, weekly, monthly and seasonal challenges and tracks their progress.
//

import Foundation

struct ChallengeCompletion {
    let challenge: Challenge
    let activityAward: AwardResult
    let challengeCompletionAward: AwardResult?
}

enum ChallengeEngine {
    // Makes sure today's, this week's and this month's challenges exist, plus any seasonal one.
    static func ensureAllChallenges(state: inout EngagementState, clock: EngagementClock) {
        let dailyKey = TimeKeys.today(clock)
        upsert(ChallengeTemplates.daily(periodKey: dailyKey), dailyKey, TimeKeys.endOfDay(clock), &state, clock)

        let weeklyKey = TimeKeys.weekKey(clock)
        upsert(ChallengeTemplates.weekly(periodKey: weeklyKey), weeklyKey, TimeKeys.endOfWeek(clock), &state, clock)

        let monthlyKey = TimeKeys.monthKey(clock)
        upsert(ChallengeTemplates.monthly(periodKey: monthlyKey), monthlyKey, TimeKeys.endOfMonth(clock), &state, clock)

        ensureSeasonalChallenge(state: &state, clock: clock)
    }

    // Creates the holiday or weekend challenge when one is running today.
    static func ensureSeasonalChallenge(state: inout EngagementState, clock: EngagementClock) {
        switch seasonalPlan(clock) {
            case .holiday(let event, let periodKey):
                upsert(ChallengeTemplates.holiday(periodKey: periodKey, event: event), periodKey, TimeKeys.endOfDay(clock), &state, clock)
            case .weekend(let periodKey):
                upsert(ChallengeTemplates.weekend(periodKey: periodKey), periodKey, TimeKeys.endOfWeek(clock), &state, clock)
            case .none:
                break
        }
    }

    // The challenges that are currently running and have not expired.
    static func activeChallenges(state: EngagementState, clock: EngagementClock) -> [Challenge] {
        let now = TimeKeys.nowMillis(clock)
        var keys: [(ChallengeScope, String)] = [
            (.daily, TimeKeys.today(clock)),
            (.weekly, TimeKeys.weekKey(clock)),
            (.monthly, TimeKeys.monthKey(clock)),
        ]
        if let seasonalKey = seasonalPlan(clock).periodKey {
            keys.append((.seasonal, seasonalKey))
        }
        return keys
            .compactMap { scope, periodKey in
                state.challenges.first { $0.scope == scope && $0.periodKey == periodKey }
            }
            .filter { $0.expiresAt > now }
    }

    static func challenge(id: String, state: EngagementState) -> Challenge? {
        state.challenges.first { $0.id == id }
    }

    // Marks one activity done, awards its XP, and completes the challenge when every activity is done.
    static func markActivityComplete(
        state: inout EngagementState,
        challengeId: String,
        activityId: String,
        secondsSpent: Int,
        clock: EngagementClock
    ) -> ChallengeCompletion? {
        guard let challengeIndex = state.challenges.firstIndex(where: { $0.id == challengeId }),
              let activityIndex = state.challenges[challengeIndex].activities.firstIndex(where: { $0.id == activityId }),
              !state.challenges[challengeIndex].activities[activityIndex].completed else {
            return nil
        }

        let now = TimeKeys.nowMillis(clock)
        state.challenges[challengeIndex].activities[activityIndex].completed = true
        state.challenges[challengeIndex].activities[activityIndex].completedAt = now
        let activity = state.challenges[challengeIndex].activities[activityIndex]

        let activityAward = XpEngine.award(
            XpAward(
                source: .activityComplete,
                amount: activity.xpReward,
                referenceId: activity.id,
                activityType: activity.type,
                secondsSpent: secondsSpent
            ),
            state: &state,
            clock: clock
        )
        state.progress.activitiesCompleted += 1
        state.mutateDay(TimeKeys.today(clock)) { $0.activitiesCompleted += 1 }

        var challengeAward: AwardResult?
        let challenge = state.challenges[challengeIndex]
        if challenge.activities.allSatisfy({ $0.completed }) && !challenge.completed {
            challengeAward = completeChallenge(at: challengeIndex, state: &state, clock: clock)
        }

        return ChallengeCompletion(
            challenge: state.challenges[challengeIndex],
            activityAward: activityAward,
            challengeCompletionAward: challengeAward
        )
    }

    private enum SeasonalPlan {
        case holiday(SeasonalEventDef, String)
        case weekend(String)
        case none

        var periodKey: String? {
            switch self {
                case .holiday(_, let key), .weekend(let key): return key
                case .none: return nil
            }
        }
    }

    private static func seasonalPlan(_ clock: EngagementClock) -> SeasonalPlan {
        let parts = clock.calendar.dateComponents([.year, .month, .day, .weekday], from: clock.now())
        let year = parts.year ?? 0
        if let event = SeasonalEventCatalog.activeHoliday(month: parts.month ?? 0, day: parts.day ?? 0) {
            return .holiday(event, "\(event.id)_\(year)")
        }
        let isWeekend = parts.weekday == 1 || parts.weekday == 7
        return isWeekend ? .weekend("\(TimeKeys.weekKey(clock))_weekend") : .none
    }

    private static func completeChallenge(
        at challengeIndex: Int,
        state: inout EngagementState,
        clock: EngagementClock
    ) -> AwardResult {
        let challenge = state.challenges[challengeIndex]
        let activityXpTotal = challenge.activities.reduce(0) { $0 + $1.xpReward }
        let bonusXp = RewardRules.challengeCompletionXp(challenge.scope, activityXpTotal: activityXpTotal)
        let bonusCoins = RewardRules.challengeCompletionCoins(challenge.scope)

        if bonusCoins > 0 { RewardsEngine.grantCoins(bonusCoins, state: &state) }
        var award = XpEngine.award(
            XpAward(source: .challengeComplete, amount: bonusXp, referenceId: challenge.id),
            state: &state,
            clock: clock
        )
        award.coinsAwarded = bonusCoins

        state.challenges[challengeIndex].completed = true
        state.challenges[challengeIndex].completedAt = TimeKeys.nowMillis(clock)
        state.progress.challengesCompleted += 1
        state.mutateDay(TimeKeys.today(clock)) { $0.challengesCompleted += 1 }
        return award
    }

    @discardableResult
    private static func upsert(
        _ template: ChallengeTemplate,
        _ periodKey: String,
        _ expiresAt: Int,
        _ state: inout EngagementState,
        _ clock: EngagementClock
    ) -> Challenge {
        if let existing = state.challenges.first(where: { $0.scope == template.scope && $0.periodKey == periodKey }) {
            return existing
        }

        let challenge = Challenge(
            id: "\(template.scope.rawValue.lowercased())_\(periodKey)",
            scope: template.scope,
            periodKey: periodKey,
            titleKey: template.titleKey,
            titleEmoji: template.titleEmoji,
            descriptionKey: template.descriptionKey,
            difficulty: template.difficulty,
            xpReward: RewardRules.challengeCompletionXp(template.scope, activityXpTotal: template.activityXp),
            coinReward: RewardRules.challengeCompletionCoins(template.scope),
            activities: template.activities,
            createdAt: TimeKeys.nowMillis(clock),
            expiresAt: expiresAt
        )
        state.challenges.append(challenge)
        return challenge
    }
}
