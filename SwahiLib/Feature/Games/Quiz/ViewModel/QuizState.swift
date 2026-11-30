//
//  QuizState.swift
//  SwahiLib
//
//  What the Quiz screens show in each phase.
//

import Foundation

enum QuizContentSource {
    case words
    case proverbs
}

struct QuizSetup {
    var previousPoints: Int
    var difficulty: Difficulty
    var questionCount: Int
}

struct QuizPlaying {
    let quizSet: QuizSet
    var index: Int
    var answers: [QuizAnswer]
    var previousPoints: Int
    var livePoints: Int
    var secondsRemaining: Int
    let secondsTotal: Int
    var practice: Bool
    var paused = false
    var answered = false

    var question: QuizQuestion { quizSet.questions[index] }
    var lastAnswer: QuizAnswer? { answered ? answers.last : nil }
}

struct QuizFinished {
    let result: QuizResult
    let quizSet: QuizSet
    let answers: [QuizAnswer]
    let unlocked: [Achievement]
    let pointsEarned: Int
    let practice: Bool
}

enum QuizPhase {
    case loading
    case empty
    case setup(QuizSetup)
    case playing(QuizPlaying)
    case finished(QuizFinished)
}

struct QuizSnapshot: Codable {
    let answers: [QuizAnswer]
}
