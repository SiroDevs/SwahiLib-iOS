//
//  SpellingState.swift
//  SwahiLib
//
//  What the Spelling screens show while playing and when finished.
//

import Foundation

struct SpellingPlaying: GamePlayingInfo {
    var question: SpellingQuestion
    var questionIndex: Int
    var totalQuestions: Int
    var level: Int?
    var previousPoints: Int
    var livePoints: Int
    var typed = ""
    var revealedCount = 0
    var hintsUsed = 0
    var locked = false
    var lastResult: SpellingRoundResult?
    var secondsRemaining: Int
    var secondsTotal: Int
    var practice = false
    var paused = false
}

struct SpellingFinished {
    let result: SpellingResult
    let reviewed: [(question: SpellingQuestion, round: SpellingRoundResult)]
    let unlocked: [Achievement]
    let level: Int?
    let pointsEarned: Int
    let leveledUp: Bool
    let practice: Bool
}

struct SpellingSnapshot: Codable {
    let roundsSoFar: [SpellingRoundResult]
}
