//
//  EngagementModels.swift
//  SwahiLib
//
//  Domain models for the Chemsha Bongo engagement system (XP, challenges, achievements).
//

import Foundation

enum Difficulty: String, Codable, CaseIterable {
    case beginner = "BEGINNER"
    case intermediate = "INTERMEDIATE"
    case advanced = "ADVANCED"
}

enum ChallengeScope: String, Codable {
    case daily = "DAILY"
    case weekly = "WEEKLY"
    case monthly = "MONTHLY"
    case practice = "PRACTICE"
    case seasonal = "SEASONAL"
}

enum ActivityType: String, Codable {
    case vocabularyQuiz = "VOCABULARY_QUIZ"
    case wordBuilder = "WORD_BUILDER"
    case crossword = "CROSSWORD"
    case sudoku = "SUDOKU"
    case sentenceBuilder = "SENTENCE_BUILDER"
    case spellingChallenge = "SPELLING_CHALLENGE"
    case proverbChallenge = "PROVERB_CHALLENGE"
    case hangman = "HANGMAN"
    case dailyRead = "DAILY_READ"
    case streakVisit = "STREAK_VISIT"
    case custom = "CUSTOM"
}

enum XpSource: String, Codable {
    case dailyLogin = "DAILY_LOGIN"
    case streakBonus = "STREAK_BONUS"
    case activityComplete = "ACTIVITY_COMPLETE"
    case challengeComplete = "CHALLENGE_COMPLETE"
    case achievementUnlock = "ACHIEVEMENT_UNLOCK"
    case perfectQuiz = "PERFECT_QUIZ"
    case wordLearned = "WORD_LEARNED"
    case manual = "MANUAL"
}

// The kinds of learning events that are recorded in history and statistics.
enum GameEventType: String, Codable, CaseIterable {
    case quiz = "QUIZ"
    case wordBuilder = "WORD_BUILDER"
    case crossword = "CROSSWORD"
    case sudoku = "SUDOKU"
    case sentenceBuilder = "SENTENCE_BUILDER"
    case spelling = "SPELLING"
    case hangman = "HANGMAN"
    case proverb = "PROVERB"
    case wordLookup = "WORD_LOOKUP"
    case dailyRead = "DAILY_READ"

    var gamePlayedIncrement: Int {
        switch self {
            case .proverb, .wordLookup, .dailyRead: return 0
            default: return 1
        }
    }

    var wordsLearnedIncrement: Int {
        switch self {
            case .wordBuilder, .sudoku, .spelling, .hangman, .wordLookup, .dailyRead: return 1
            case .crossword: return 2
            default: return 0
        }
    }
}

struct Achievement: Identifiable, Hashable {
    let id: String
    let iconKey: String
    let xpReward: Int
    let coinReward: Int
    var unlockedAt: Int? = nil

    var unlocked: Bool { unlockedAt != nil }
    var titleKey: String { "achievement.\(id).title" }
    var descriptionKey: String { "achievement.\(id).description" }
}

struct ChallengeActivity: Identifiable, Codable, Hashable {
    let id: String
    let type: ActivityType
    let titleKey: String
    let estimatedSeconds: Int
    let xpReward: Int
    var completed: Bool = false
    var completedAt: Int? = nil
}

struct Challenge: Identifiable, Codable, Hashable {
    let id: String
    let scope: ChallengeScope
    let periodKey: String
    let titleKey: String
    let titleEmoji: String?
    let descriptionKey: String
    let difficulty: Difficulty
    let xpReward: Int
    let coinReward: Int
    var activities: [ChallengeActivity]
    let createdAt: Int
    let expiresAt: Int
    var completed: Bool = false
    var completedAt: Int? = nil

    var estimatedSeconds: Int { activities.reduce(0) { $0 + $1.estimatedSeconds } }

    var progress: Double {
        guard !activities.isEmpty else { return 0 }
        return Double(activities.filter { $0.completed }.count) / Double(activities.count)
    }
}

struct UserProgress: Equatable {
    let totalXp: Int
    let coins: Int
    let level: Int
    let xpIntoLevel: Int
    let xpForNextLevel: Int
    let currentStreak: Int
    let bestStreak: Int
    let challengesCompleted: Int
    let activitiesCompleted: Int

    var progressToNextLevel: Double {
        guard xpForNextLevel > 0 else { return 0 }
        return min(max(Double(xpIntoLevel) / Double(xpForNextLevel), 0), 1)
    }
}

struct XpAward {
    let source: XpSource
    let amount: Int
    var referenceId: String? = nil
    var activityType: ActivityType? = nil
    var secondsSpent: Int = 0
}

struct AwardResult {
    let progress: UserProgress
    let leveledUp: Bool
    let previousLevel: Int
    let unlockedAchievements: [Achievement]
    var coinsAwarded: Int
}

struct DailyActivitySnapshot: Identifiable, Equatable {
    var id: String { date }
    let date: String
    let xpEarned: Int
    let activitiesCompleted: Int
    let secondsSpent: Int
    let quizzesCorrect: Int
    let quizzesTotal: Int
    let wordsLearned: Int
    let gamesPlayed: Int
}

struct StatisticsSummary {
    let totalLearningSeconds: Int
    let quizAccuracy: Double
    let gamesPlayed: Int
    let wordsLearned: Int
    let weeklyActivity: [DailyActivitySnapshot]
    let activeDaysThisWeek: Int
}

struct ActivityRecommendation: Identifiable {
    var id: String { type }
    let type: String
    let reasonKey: String
    let recentAccuracy: Double?
}
