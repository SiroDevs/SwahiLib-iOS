//
//  SentenceBuilderState.swift
//  SwahiLib
//
//  What the Sentence Builder screens show while playing and when finished.
//

import Foundation

struct SentenceAnswer: Codable, Equatable {
    let questionId: String
    let submitted: [String]
    let correct: Bool
}

struct SentenceBuilderPlaying: GamePlayingInfo {
    var question: SentenceQuestion
    var questionIndex: Int
    var totalQuestions: Int
    var level: Int?
    var previousPoints: Int
    var livePoints: Int
    var placedIndices: [Int] = []
    var locked = false
    var lastCorrect = false
    var secondsRemaining: Int
    var secondsTotal: Int
    var practice = false
    var paused = false

    var placedWords: [String] { placedIndices.map { question.shuffledWords[$0] } }
}

struct SentenceBuilderFinished {
    let result: SentenceResult
    let reviewed: [(question: SentenceQuestion, answer: SentenceAnswer)]
    let unlocked: [Achievement]
    let level: Int?
    let pointsEarned: Int
    let leveledUp: Bool
    let practice: Bool
}

struct SentenceBuilderSnapshot: Codable {
    let answersSoFar: [SentenceAnswer]
}
