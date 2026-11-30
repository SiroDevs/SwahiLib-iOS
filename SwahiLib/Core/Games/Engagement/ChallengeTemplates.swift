//
//  ChallengeTemplates.swift
//  SwahiLib
//
//  Blueprints for the daily, weekly, monthly and seasonal challenges.
//

import Foundation

struct ChallengeTemplate {
    let scope: ChallengeScope
    let titleKey: String
    let titleEmoji: String?
    let descriptionKey: String
    let difficulty: Difficulty
    let activities: [ChallengeActivity]

    var activityXp: Int { activities.reduce(0) { $0 + $1.xpReward } }
}

enum ChallengeTemplates {
    static func daily(periodKey: String, difficulty: Difficulty = .beginner) -> ChallengeTemplate {
        let plan: [(ActivityType, String)] = [
            (.dailyRead, "activity.dailyRead"),
            (.vocabularyQuiz, "activity.vocabularyQuiz"),
            (.proverbChallenge, "activity.proverbChallenge"),
        ]
        return makeTemplate(.daily, "challenge.daily", nil, difficulty, periodKey, plan) {
            $0 == .dailyRead ? 60 : 120
        }
    }

    static func weekly(periodKey: String) -> ChallengeTemplate {
        let plan: [(ActivityType, String)] = [
            (.vocabularyQuiz, "activity.weekly.quizzes"),
            (.wordBuilder, "activity.weekly.words"),
            (.sentenceBuilder, "activity.weekly.sentences"),
            (.crossword, "activity.weekly.crossword"),
        ]
        return makeTemplate(.weekly, "challenge.weekly", nil, .intermediate, periodKey, plan) { _ in 240 }
    }

    static func monthly(periodKey: String) -> ChallengeTemplate {
        let plan: [(ActivityType, String)] = [
            (.vocabularyQuiz, "activity.monthly.quizzes"),
            (.sudoku, "activity.monthly.wordSearch"),
            (.crossword, "activity.monthly.crosswords"),
            (.sentenceBuilder, "activity.monthly.sentences"),
            (.proverbChallenge, "activity.monthly.proverbs"),
        ]
        return makeTemplate(.monthly, "challenge.monthly", nil, .advanced, periodKey, plan) { _ in 600 }
    }

    static func holiday(periodKey: String, event: SeasonalEventDef) -> ChallengeTemplate {
        let plan: [(ActivityType, String)] = [
            (.vocabularyQuiz, "activity.holiday.quiz"),
            (.proverbChallenge, "activity.holiday.proverbs"),
            (.wordBuilder, "activity.holiday.words"),
        ]
        return ChallengeTemplate(
            scope: .seasonal,
            titleKey: event.titleKey,
            titleEmoji: "🎉",
            descriptionKey: event.descriptionKey,
            difficulty: .intermediate,
            activities: activities(.seasonal, periodKey, .intermediate, plan) { _ in 150 }
        )
    }

    static func weekend(periodKey: String) -> ChallengeTemplate {
        let plan: [(ActivityType, String)] = [
            (.crossword, "activity.weekend.crossword"),
            (.sudoku, "activity.weekend.wordSearch"),
            (.sentenceBuilder, "activity.weekend.sentences"),
        ]
        return ChallengeTemplate(
            scope: .seasonal,
            titleKey: "challenge.weekend.title",
            titleEmoji: "🌞",
            descriptionKey: "challenge.weekend.description",
            difficulty: .intermediate,
            activities: activities(.seasonal, periodKey, .intermediate, plan) { _ in 180 }
        )
    }

    static func activityId(_ periodKey: String, _ scope: ChallengeScope, _ index: Int) -> String {
        "\(scope.rawValue.lowercased())_\(periodKey)_\(index)"
    }

    private static func makeTemplate(
        _ scope: ChallengeScope,
        _ keyPrefix: String,
        _ emoji: String?,
        _ difficulty: Difficulty,
        _ periodKey: String,
        _ plan: [(ActivityType, String)],
        seconds: (ActivityType) -> Int
    ) -> ChallengeTemplate {
        ChallengeTemplate(
            scope: scope,
            titleKey: "\(keyPrefix).title",
            titleEmoji: emoji,
            descriptionKey: "\(keyPrefix).description",
            difficulty: difficulty,
            activities: activities(scope, periodKey, difficulty, plan, seconds: seconds)
        )
    }

    private static func activities(
        _ scope: ChallengeScope,
        _ periodKey: String,
        _ difficulty: Difficulty,
        _ plan: [(ActivityType, String)],
        seconds: (ActivityType) -> Int
    ) -> [ChallengeActivity] {
        plan.enumerated().map { index, entry in
            ChallengeActivity(
                id: activityId(periodKey, scope, index),
                type: entry.0,
                titleKey: entry.1,
                estimatedSeconds: seconds(entry.0),
                xpReward: RewardRules.activityXp(entry.0, difficulty)
            )
        }
    }
}
