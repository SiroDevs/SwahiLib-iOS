//
//  GameProgressRepo.swift
//  SwahiLib
//
//  Per-game level unlocks, total points and the saved session a learner can resume.
//

import Foundation

enum GameLevelConfig {
    static let levelCount = 5
    static let defaultStepCount = 6

    static var levels: ClosedRange<Int> { 1...levelCount }

    static func timerSeconds(forLevel level: Int) -> Int {
        let clamped = min(max(level, 1), levelCount)
        let start = 120
        let end = 30
        let step = (start - end) / (levelCount - 1)
        let raw = start - step * (clamped - 1)
        return (raw / 5) * 5
    }

    static func pointsPerCorrect(_ level: Int) -> Int { 10 * min(max(level, 1), levelCount) }

    static func stepCount(forLevel level: Int) -> Int { defaultStepCount }

    static func bannerPoints(forLevel level: Int) -> Int {
        pointsPerCorrect(level) * stepCount(forLevel: level)
    }

    static func difficulty(forLevel level: Int) -> Difficulty {
        switch min(max(level, 1), levelCount) {
            case 1, 2: return .beginner
            case 3: return .intermediate
            default: return .advanced
        }
    }

    static func isEasyLevel(_ level: Int) -> Bool { level <= 2 }
}

struct GameLevelUiModel: Identifiable {
    var id: Int { level }
    let level: Int
    let bannerPoints: Int
    let unlocked: Bool
    let isCurrent: Bool
}

final class GameProgressRepo {
    private let store: EngagementStore

    init(store: EngagementStore) {
        self.store = store
    }

    func progress(for gameType: String) async -> GameLevelRecord {
        await store.read { $0.levelProgress[gameType] ?? GameLevelRecord() }
    }

    func levelModels(for gameType: String) async -> [GameLevelUiModel] {
        let record = await progress(for: gameType)
        return GameLevelConfig.levels.map { level in
            GameLevelUiModel(
                level: level,
                bannerPoints: GameLevelConfig.bannerPoints(forLevel: level),
                unlocked: level <= record.highestUnlockedLevel,
                isCurrent: level == record.highestUnlockedLevel
            )
        }
    }

    func canPlay(_ gameType: String, level: Int) async -> Bool {
        let record = await progress(for: gameType)
        return level >= 1 && level <= record.highestUnlockedLevel
    }

    // Banks the points, unlocks the next level when the highest one was cleared, and drops the saved session.
    func completeLevel(_ gameType: String, level: Int, pointsEarned: Int) async {
        await store.mutate { state in
            var record = state.levelProgress[gameType] ?? GameLevelRecord()
            if level >= record.highestUnlockedLevel {
                record.highestUnlockedLevel = min(level + 1, GameLevelConfig.levelCount)
            }
            record.totalPoints += pointsEarned
            record.updatedAt = TimeKeys.millis(Date())
            state.levelProgress[gameType] = record
            state.sessions[gameType] = nil
        }
    }

    func saveSession<Snapshot: Encodable>(
        gameType: String,
        level: Int,
        contentSeed: Int,
        stepIndex: Int,
        livePoints: Int,
        snapshot: Snapshot
    ) async {
        guard let data = try? JSONEncoder().encode(snapshot),
              let json = String(data: data, encoding: .utf8) else { return }
        await store.mutate { state in
            state.sessions[gameType] = GameSessionRecord(
                level: level,
                contentSeed: contentSeed,
                stepIndex: stepIndex,
                livePoints: livePoints,
                snapshotJson: json,
                updatedAt: TimeKeys.millis(Date())
            )
        }
    }

    func loadSession(_ gameType: String) async -> GameSessionRecord? {
        await store.read { $0.sessions[gameType] }
    }

    func clearSession(_ gameType: String) async {
        await store.mutate { $0.sessions[gameType] = nil }
    }
}
