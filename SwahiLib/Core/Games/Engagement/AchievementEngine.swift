//
//  AchievementEngine.swift
//  SwahiLib
//
//  Decides which achievements are unlocked and records them.
//

import Foundation

enum AchievementEngine {
    private static let gameTypes = [
        "QUIZ", "WORD_BUILDER", "SENTENCE_BUILDER", "SPELLING", "CROSSWORD", "SUDOKU", "PROVERB",
    ]

    // Unlocks every achievement whose condition is now met and credits its coins.
    static func checkForUnlocks(state: inout EngagementState, streak: Int, clock: EngagementClock) -> [Achievement] {
        var unlocked: [Achievement] = []
        var coinDelta = 0

        for definition in AchievementCatalog.all {
            guard state.achievements[definition.id] == nil, isMet(definition.id, state, streak) else { continue }

            let unlockedAt = TimeKeys.nowMillis(clock)
            state.achievements[definition.id] = AchievementRecord(
                unlockedAt: unlockedAt,
                xpAwarded: definition.xpReward,
                coinsAwarded: definition.coinReward
            )
            coinDelta += definition.coinReward

            var achievement = definition
            achievement.unlockedAt = unlockedAt
            unlocked.append(achievement)
        }

        state.progress.coins += coinDelta
        return unlocked
    }

    // The whole catalog, with the unlock time filled in for achievements already earned.
    static func catalogWithStatus(_ state: EngagementState) -> [Achievement] {
        AchievementCatalog.all.map { definition in
            var achievement = definition
            achievement.unlockedAt = state.achievements[definition.id]?.unlockedAt
            return achievement
        }
    }

    private static func plays(_ state: EngagementState, _ type: String) -> Int {
        state.playCounts[type] ?? 0
    }

    private static func perfects(_ state: EngagementState, _ type: String) -> Int {
        state.perfectCounts[type] ?? 0
    }

    private static func isMet(_ id: String, _ state: EngagementState, _ streak: Int) -> Bool {
        let progress = state.progress
        switch id {
            case AchievementCatalog.firstSteps: return progress.challengesCompleted >= 1
            case AchievementCatalog.weekWarrior: return streak >= 7
            case AchievementCatalog.monthMaster: return streak >= 30
            case AchievementCatalog.centurion: return streak >= 100
            case AchievementCatalog.challengeRookie: return progress.challengesCompleted >= 5
            case AchievementCatalog.challengeRegular: return progress.challengesCompleted >= 25
            case AchievementCatalog.challengeLegend: return progress.challengesCompleted >= 100
            case AchievementCatalog.wordCollector10: return progress.wordsLearned >= 10
            case AchievementCatalog.wordCollector50: return progress.wordsLearned >= 50
            case AchievementCatalog.wordCollector200: return progress.wordsLearned >= 200
            case AchievementCatalog.level5: return progress.level >= 5
            case AchievementCatalog.level10: return progress.level >= 10
            case AchievementCatalog.level25: return progress.level >= 25
            case AchievementCatalog.quizSharpshooter: return perfects(state, "QUIZ") >= 1
            case AchievementCatalog.vocabApprentice: return plays(state, "QUIZ") >= 10
            case AchievementCatalog.vocabMaster: return plays(state, "QUIZ") >= 50
            case AchievementCatalog.wordExpert: return plays(state, "WORD_BUILDER") >= 25
            case AchievementCatalog.sentenceMaster: return plays(state, "SENTENCE_BUILDER") >= 25
            case AchievementCatalog.crosswordChampion: return plays(state, "CROSSWORD") >= 10
            case AchievementCatalog.sudokuWizard: return plays(state, "SUDOKU") >= 15
            case AchievementCatalog.spellingChampion: return plays(state, "SPELLING") >= 25
            case AchievementCatalog.proverbSage: return plays(state, "PROVERB") >= 20
            case AchievementCatalog.perfectStreak5: return gameTypes.reduce(0) { $0 + perfects(state, $1) } >= 5
            case AchievementCatalog.grandSlam: return gameTypes.allSatisfy { perfects(state, $0) >= 1 }
            default: return false
        }
    }
}
