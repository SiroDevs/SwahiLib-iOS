//
//  RewardRules.swift
//  SwahiLib
//
//  XP, coin and level formulas for the engagement system.
//

import Foundation

enum LevelCurve {
    private static let baseXp = 50.0

    static func xpForLevel(_ level: Int) -> Int {
        let step = max(1, level)
        return Int(baseXp * Double(step) * Double(step - 1))
    }

    static func levelForXp(_ xp: Int) -> Int {
        guard xp > 0 else { return 1 }
        let discriminant = 1.0 + 8.0 * Double(xp) / baseXp
        return max(1, Int((1.0 + discriminant.squareRoot()) / 2.0))
    }

    // Returns the xp earned inside the current level and the xp needed to complete it.
    static func progressWithin(_ xp: Int) -> (into: Int, span: Int) {
        let level = levelForXp(xp)
        let floorXp = xpForLevel(level)
        let ceilXp = xpForLevel(level + 1)
        return (xp - floorXp, ceilXp - floorXp)
    }
}

enum RewardRules {
    static let hintCost = 5

    static func activityXp(_ type: ActivityType, _ difficulty: Difficulty = .beginner) -> Int {
        let base: Int
        switch type {
            case .dailyRead, .streakVisit: base = 5
            case .vocabularyQuiz, .spellingChallenge: base = 15
            case .wordBuilder, .sudoku, .hangman: base = 20
            case .sentenceBuilder, .proverbChallenge: base = 25
            case .crossword: base = 30
            case .custom: base = 10
        }
        return Int(Float(base) * difficultyMultiplier(difficulty))
    }

    static func challengeCompletionXp(_ scope: ChallengeScope, activityXpTotal: Int) -> Int {
        switch scope {
            case .daily: return activityXpTotal / 4
            case .weekly: return activityXpTotal / 3
            case .monthly: return activityXpTotal / 2
            case .practice: return 0
            case .seasonal: return Int(Float(activityXpTotal) * 0.75)
        }
    }

    static func challengeCompletionCoins(_ scope: ChallengeScope) -> Int {
        switch scope {
            case .daily: return 5
            case .weekly: return 25
            case .monthly: return 100
            case .practice: return 0
            case .seasonal: return 50
        }
    }

    static func dailyLoginCoins(_ streakDay: Int) -> Int {
        switch streakDay {
            case ...1: return 2
            case 2..<7: return 3
            case 7..<30: return 5
            case 30..<100: return 8
            default: return 12
        }
    }

    static func dailyLoginXp(_ streakDay: Int) -> Int {
        switch streakDay {
            case ...1: return 10
            case 2..<7: return 15
            case 7..<30: return 25
            default: return 40
        }
    }

    static func streakMilestoneXp(_ streakDay: Int) -> Int {
        switch streakDay {
            case 3: return 25
            case 7: return 75
            case 14: return 150
            case 30: return 400
            case 60: return 800
            case 100: return 1500
            case 365: return 5000
            default: return 0
        }
    }

    static func sourceMultiplier(_ source: XpSource) -> Float {
        switch source {
            case .perfectQuiz: return 1.25
            case .challengeComplete: return 1.1
            default: return 1
        }
    }

    private static func difficultyMultiplier(_ difficulty: Difficulty) -> Float {
        switch difficulty {
            case .beginner: return 1
            case .intermediate: return 1.5
            case .advanced: return 2
        }
    }
}
