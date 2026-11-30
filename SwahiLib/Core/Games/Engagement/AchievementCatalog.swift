//
//  AchievementCatalog.swift
//  SwahiLib
//
//  Every achievement a learner can unlock. Titles and descriptions are localized by id.
//

import Foundation

enum AchievementCatalog {
    static let firstSteps = "first_steps"
    static let weekWarrior = "week_warrior"
    static let monthMaster = "month_master"
    static let centurion = "centurion"
    static let challengeRookie = "challenge_rookie"
    static let challengeRegular = "challenge_regular"
    static let challengeLegend = "challenge_legend"
    static let wordCollector10 = "word_collector_10"
    static let wordCollector50 = "word_collector_50"
    static let wordCollector200 = "word_collector_200"
    static let quizSharpshooter = "quiz_sharpshooter"
    static let level5 = "level_5"
    static let level10 = "level_10"
    static let level25 = "level_25"
    static let vocabApprentice = "vocab_apprentice"
    static let vocabMaster = "vocab_master"
    static let wordExpert = "word_expert"
    static let sentenceMaster = "sentence_master"
    static let crosswordChampion = "crossword_champion"
    static let sudokuWizard = "sudoku_wizard"
    static let spellingChampion = "spelling_champion"
    static let proverbSage = "proverb_sage"
    static let perfectStreak5 = "perfect_streak_5"
    static let grandSlam = "grand_slam"

    static let all: [Achievement] = [
        Achievement(id: firstSteps, iconKey: "footprints", xpReward: 25, coinReward: 5),
        Achievement(id: weekWarrior, iconKey: "flame", xpReward: 100, coinReward: 20),
        Achievement(id: monthMaster, iconKey: "trophy", xpReward: 500, coinReward: 100),
        Achievement(id: centurion, iconKey: "crown", xpReward: 2000, coinReward: 500),
        Achievement(id: challengeRookie, iconKey: "star", xpReward: 50, coinReward: 10),
        Achievement(id: challengeRegular, iconKey: "star", xpReward: 200, coinReward: 50),
        Achievement(id: challengeLegend, iconKey: "star", xpReward: 1000, coinReward: 250),
        Achievement(id: wordCollector10, iconKey: "book", xpReward: 25, coinReward: 5),
        Achievement(id: wordCollector50, iconKey: "book", xpReward: 100, coinReward: 25),
        Achievement(id: wordCollector200, iconKey: "book", xpReward: 500, coinReward: 100),
        Achievement(id: quizSharpshooter, iconKey: "target", xpReward: 50, coinReward: 10),
        Achievement(id: level5, iconKey: "medal", xpReward: 50, coinReward: 10),
        Achievement(id: level10, iconKey: "medal", xpReward: 150, coinReward: 30),
        Achievement(id: level25, iconKey: "medal", xpReward: 500, coinReward: 100),
        Achievement(id: vocabApprentice, iconKey: "book", xpReward: 75, coinReward: 15),
        Achievement(id: vocabMaster, iconKey: "book", xpReward: 300, coinReward: 75),
        Achievement(id: wordExpert, iconKey: "puzzle", xpReward: 200, coinReward: 50),
        Achievement(id: sentenceMaster, iconKey: "puzzle", xpReward: 200, coinReward: 50),
        Achievement(id: crosswordChampion, iconKey: "grid", xpReward: 250, coinReward: 60),
        Achievement(id: sudokuWizard, iconKey: "grid", xpReward: 200, coinReward: 50),
        Achievement(id: spellingChampion, iconKey: "pencil", xpReward: 200, coinReward: 50),
        Achievement(id: proverbSage, iconKey: "scroll", xpReward: 250, coinReward: 60),
        Achievement(id: perfectStreak5, iconKey: "target", xpReward: 150, coinReward: 40),
        Achievement(id: grandSlam, iconKey: "crown", xpReward: 750, coinReward: 150),
    ]

    static func byId(_ id: String) -> Achievement? {
        all.first { $0.id == id }
    }
}
