//
//  StatisticsEngine.swift
//  SwahiLib
//
//  Records every finished game and summarizes the learner's week.
//

import Foundation

enum StatisticsEngine {
    // Builds the seven-day summary shown on the statistics screen.
    static func summary(state: EngagementState, clock: EngagementClock) -> StatisticsSummary {
        let weekKeys = (0...6).reversed().map { TimeKeys.daysAgoKey($0, clock) }
        let weeklyActivity = weekKeys.map { snapshot(for: $0, state: state) }

        let totalQuizzes = weeklyActivity.reduce(0) { $0 + $1.quizzesTotal }
        let totalCorrect = weeklyActivity.reduce(0) { $0 + $1.quizzesCorrect }
        let accuracy = totalQuizzes == 0 ? 0 : min(max(Double(totalCorrect) / Double(totalQuizzes), 0), 1)
        let activeDays = weekKeys.filter { state.days[$0]?.visited == true }.count

        return StatisticsSummary(
            totalLearningSeconds: state.progress.totalLearningSeconds,
            quizAccuracy: accuracy,
            gamesPlayed: state.progress.gamesPlayed,
            wordsLearned: state.progress.wordsLearned,
            weeklyActivity: weeklyActivity,
            activeDaysThisWeek: activeDays
        )
    }

    // Stores one finished game in history, the daily record and the lifetime totals.
    static func recordEvent(
        state: inout EngagementState,
        type: GameEventType,
        title: String,
        referenceId: String?,
        score: Int?,
        maxScore: Int?,
        xpEarned: Int,
        secondsSpent: Int,
        clock: EngagementClock
    ) {
        let today = TimeKeys.today(clock)
        state.appendHistory(HistoryRecord(
            type: type.rawValue,
            title: title,
            referenceId: referenceId,
            score: score,
            maxScore: maxScore,
            xpEarned: xpEarned,
            secondsSpent: secondsSpent,
            date: today,
            createdAt: TimeKeys.nowMillis(clock)
        ))

        state.playCounts[type.rawValue, default: 0] += 1
        if let score, let maxScore, maxScore > 0, score == maxScore {
            state.perfectCounts[type.rawValue, default: 0] += 1
        }

        state.mutateDay(today) { day in
            day.quizzesCorrect += score ?? 0
            day.quizzesTotal += maxScore ?? 0
            day.wordsLearned += type.wordsLearnedIncrement
            day.gamesPlayed += type.gamePlayedIncrement
            day.visited = true
        }
        state.progress.wordsLearned += type.wordsLearnedIncrement
        state.progress.gamesPlayed += type.gamePlayedIncrement
    }

    private static func snapshot(for date: String, state: EngagementState) -> DailyActivitySnapshot {
        let day = state.days[date] ?? DailyActivityRecord()
        return DailyActivitySnapshot(
            date: date,
            xpEarned: day.xpEarned,
            activitiesCompleted: day.activitiesCompleted,
            secondsSpent: day.secondsSpent,
            quizzesCorrect: day.quizzesCorrect,
            quizzesTotal: day.quizzesTotal,
            wordsLearned: day.wordsLearned,
            gamesPlayed: day.gamesPlayed
        )
    }
}

enum DifficultyEngine {
    private static let minimumSamplesToAdapt = 3
    private static let advancedThreshold = 0.85
    private static let intermediateThreshold = 0.55

    // Picks a difficulty from how accurately the learner played this game recently.
    static func recommend(type: String, state: EngagementState, sampleSize: Int = 10) -> Difficulty {
        let accuracies = recentAccuracies(type: type, state: state, sampleSize: sampleSize)
        guard accuracies.count >= minimumSamplesToAdapt else { return .beginner }

        let average = accuracies.reduce(0, +) / Double(accuracies.count)
        if average >= advancedThreshold { return .advanced }
        if average >= intermediateThreshold { return .intermediate }
        return .beginner
    }

    static func recentAccuracy(type: String, state: EngagementState, sampleSize: Int = 10) -> Double? {
        let accuracies = recentAccuracies(type: type, state: state, sampleSize: sampleSize)
        guard !accuracies.isEmpty else { return nil }
        return accuracies.reduce(0, +) / Double(accuracies.count)
    }

    private static func recentAccuracies(type: String, state: EngagementState, sampleSize: Int) -> [Double] {
        state.recentHistory(type: type, limit: sampleSize).compactMap { entry in
            guard let score = entry.score, let maxScore = entry.maxScore, maxScore > 0 else { return nil }
            return Double(score) / Double(maxScore)
        }
    }
}

enum RecommendationEngine {
    private static let allTypes = [
        "QUIZ", "WORD_BUILDER", "SENTENCE_BUILDER", "SPELLING", "CROSSWORD", "SUDOKU", "PROVERB", "HANGMAN",
    ]

    // Suggests the weakest game the learner has played plus a game they haven't tried yet.
    static func recommendations(state: EngagementState, limit: Int = 3) -> [ActivityRecommendation] {
        let stats = allTypes.map { type -> (type: String, played: Int, accuracy: Double?) in
            let played = state.playCounts[type] ?? 0
            let accuracy = played > 0 ? DifficultyEngine.recentAccuracy(type: type, state: state) : nil
            return (type, played, accuracy)
        }

        let weakest = stats
            .filter { $0.played > 0 && $0.accuracy != nil }
            .sorted { ($0.accuracy ?? 0) < ($1.accuracy ?? 0) }
            .map { ActivityRecommendation(type: $0.type, reasonKey: "recommendation.weak", recentAccuracy: $0.accuracy) }
        let untried = stats
            .filter { $0.played == 0 }
            .map { ActivityRecommendation(type: $0.type, reasonKey: "recommendation.new", recentAccuracy: nil) }

        var combined: [ActivityRecommendation] = []
        if let first = weakest.first { combined.append(first) }
        if let first = untried.first { combined.append(first) }
        combined += weakest.dropFirst()
        combined += untried.dropFirst()

        var seenTypes = Set<String>()
        let unique = combined.filter { seenTypes.insert($0.type).inserted }.prefix(limit)
        if unique.isEmpty {
            return [ActivityRecommendation(type: "QUIZ", reasonKey: "recommendation.start", recentAccuracy: nil)]
        }
        return Array(unique)
    }
}
