//
//  QuizModels.swift
//  SwahiLib
//
//  Models for the vocabulary and proverb quiz.
//

import Foundation

enum QuizFormat {
    case multipleChoice
    case trueFalse
    case fillInBlank
    case matchWords
}

struct QuizOption: Identifiable, Hashable {
    let id: String
    let text: String
}

struct QuizQuestion: Identifiable {
    let id: String
    let format: QuizFormat
    let prompt: String
    var options: [QuizOption] = []
    var correctOptionIds: Set<String> = []
    var expectedText: String? = nil
    var matchLeft: [QuizOption] = []
    var matchRight: [QuizOption] = []
    let explanation: String
    var sourceWordRid: Int? = nil
}

struct QuizSet {
    let id: String
    let difficulty: Difficulty
    let questions: [QuizQuestion]
}

struct QuizAnswer: Codable, Equatable {
    let questionId: String
    var selectedOptionIds: Set<String> = []
    var typedText: String? = nil
    let correct: Bool
}

struct QuizResult {
    let totalQuestions: Int
    let correctAnswers: Int
    let accuracy: Double
    let isPerfect: Bool
    var xpEarned: Int
    let secondsSpent: Int
}
