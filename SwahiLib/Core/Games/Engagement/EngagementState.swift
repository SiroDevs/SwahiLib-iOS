//
//  EngagementState.swift
//  SwahiLib
//
//  The complete persisted state of the engagement system.
//

import Foundation

struct UserProgressRecord: Codable, Equatable {
    var totalXp = 0
    var coins = 0
    var level = 1
    var challengesCompleted = 0
    var activitiesCompleted = 0
    var wordsLearned = 0
    var gamesPlayed = 0
    var totalLearningSeconds = 0
}

struct DailyActivityRecord: Codable, Equatable {
    var xpEarned = 0
    var activitiesCompleted = 0
    var secondsSpent = 0
    var quizzesCorrect = 0
    var quizzesTotal = 0
    var wordsLearned = 0
    var gamesPlayed = 0
    var challengesCompleted = 0
    var visited = false
}

struct AchievementRecord: Codable, Equatable {
    let unlockedAt: Int
    let xpAwarded: Int
    let coinsAwarded: Int
}

struct HistoryRecord: Codable, Equatable {
    let type: String
    let title: String
    let referenceId: String?
    let score: Int?
    let maxScore: Int?
    let xpEarned: Int
    let secondsSpent: Int
    let date: String
    let createdAt: Int
}

struct StreakRecord: Codable, Equatable {
    var count = 0
    var best = 0
    var lastDate = ""
    var lastDailyLoginDate = ""
}

struct GameLevelRecord: Codable, Equatable {
    var highestUnlockedLevel = 1
    var totalPoints = 0
    var updatedAt = 0
}

struct GameSessionRecord: Codable, Equatable {
    let level: Int
    let contentSeed: Int
    let stepIndex: Int
    let livePoints: Int
    let snapshotJson: String
    let updatedAt: Int
}

struct EngagementState: Codable {
    static let recentHistoryPerType = 30

    var progress = UserProgressRecord()
    var streak = StreakRecord()
    var challenges: [Challenge] = []
    var achievements: [String: AchievementRecord] = [:]
    var days: [String: DailyActivityRecord] = [:]
    var history: [HistoryRecord] = []
    var playCounts: [String: Int] = [:]
    var perfectCounts: [String: Int] = [:]
    var levelProgress: [String: GameLevelRecord] = [:]
    var sessions: [String: GameSessionRecord] = [:]

    private enum CodingKeys: String, CodingKey {
        case progress, streak, challenges, achievements, days, history
        case playCounts, perfectCounts, levelProgress, sessions
    }

    init() {}

    // Tolerant decoding so fields added in later versions never invalidate saved data.
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        progress = try container.decodeIfPresent(UserProgressRecord.self, forKey: .progress) ?? UserProgressRecord()
        streak = try container.decodeIfPresent(StreakRecord.self, forKey: .streak) ?? StreakRecord()
        challenges = try container.decodeIfPresent([Challenge].self, forKey: .challenges) ?? []
        achievements = try container.decodeIfPresent([String: AchievementRecord].self, forKey: .achievements) ?? [:]
        days = try container.decodeIfPresent([String: DailyActivityRecord].self, forKey: .days) ?? [:]
        history = try container.decodeIfPresent([HistoryRecord].self, forKey: .history) ?? []
        playCounts = try container.decodeIfPresent([String: Int].self, forKey: .playCounts) ?? [:]
        perfectCounts = try container.decodeIfPresent([String: Int].self, forKey: .perfectCounts) ?? [:]
        levelProgress = try container.decodeIfPresent([String: GameLevelRecord].self, forKey: .levelProgress) ?? [:]
        sessions = try container.decodeIfPresent([String: GameSessionRecord].self, forKey: .sessions) ?? [:]
    }

    // Applies a change to the activity record of the given day, creating it if needed.
    mutating func mutateDay(_ date: String, _ change: (inout DailyActivityRecord) -> Void) {
        var record = days[date] ?? DailyActivityRecord()
        change(&record)
        days[date] = record
    }

    // Appends a history entry and keeps only the most recent entries of that type.
    mutating func appendHistory(_ entry: HistoryRecord) {
        history.append(entry)
        let sameType = history.indices.filter { history[$0].type == entry.type }
        let overflow = sameType.count - EngagementState.recentHistoryPerType
        guard overflow > 0 else { return }
        let dropped = Set(sameType.prefix(overflow))
        history = history.enumerated().filter { !dropped.contains($0.offset) }.map { $0.element }
    }

    // Returns the newest history entries of a type, newest first.
    func recentHistory(type: String, limit: Int) -> [HistoryRecord] {
        Array(history.filter { $0.type == type }.reversed().prefix(limit))
    }
}
