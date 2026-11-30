//
//  WordGameModels.swift
//  SwahiLib
//
//  Models for Word Builder, Sentence Builder, Spelling and Hangman.
//

import Foundation

struct ScrambledWord: Identifiable, Equatable {
    let id: String
    let answer: String
    let scrambledLetters: [Character]
    let hint: String
    let sourceWordRid: Int
}

struct WordRoundResult: Codable, Equatable {
    let wordId: String
    let correct: Bool
    let hintsUsed: Int
    let secondsSpent: Int
    var gaveUp: Bool = false
}

struct WordSessionResult {
    let totalWords: Int
    let correctWords: Int
    let totalHintsUsed: Int
    var xpEarned: Int
    let secondsSpent: Int
    let isPerfect: Bool
}

struct SentenceQuestion: Identifiable, Equatable {
    let id: String
    let shuffledWords: [String]
    let correctOrder: [String]
    let explanation: String
    let sourceRid: Int

    var correctSentence: String { correctOrder.joined(separator: " ") }
}

struct SentenceResult {
    let totalQuestions: Int
    let correctAnswers: Int
    let accuracy: Double
    let isPerfect: Bool
    var xpEarned: Int
    let secondsSpent: Int
}

struct SpellingQuestion: Identifiable, Equatable {
    let id: String
    let clue: String
    let answer: String
    let sourceRid: Int
}

struct SpellingRoundResult: Codable, Equatable {
    let questionId: String
    let typed: String
    let fullyCorrect: Bool
    let partialCredit: Double
    let hintsUsed: Int
}

struct SpellingResult {
    let totalQuestions: Int
    let fullyCorrectCount: Int
    let averageCredit: Double
    let isPerfect: Bool
    var xpEarned: Int
    let secondsSpent: Int
}

struct HangmanRound: Equatable {
    static let maxWrongGuesses = 6

    let answer: String
    let hint: String
    let sourceWordRid: Int
    var guessedLetters: Set<Character> = []
    var wrongGuesses = 0

    // Characters that are not letters (spaces, hyphens) are always shown.
    func isRevealed(_ character: Character) -> Bool {
        !character.isLetter || guessedLetters.contains(character)
    }

    var displayCharacters: [String] {
        answer.map { isRevealed($0) ? String($0) : "_" }
    }

    var isWon: Bool { answer.allSatisfy { isRevealed($0) } }
    var isLost: Bool { wrongGuesses >= HangmanRound.maxWrongGuesses }
    var isOver: Bool { isWon || isLost }
}

// Character is not Codable, so guessed letters are saved as strings.
extension HangmanRound: Codable {
    private enum CodingKeys: String, CodingKey {
        case answer, hint, sourceWordRid, guessedLetters, wrongGuesses
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let letters = try container.decode([String].self, forKey: .guessedLetters)
        self.init(
            answer: try container.decode(String.self, forKey: .answer),
            hint: try container.decode(String.self, forKey: .hint),
            sourceWordRid: try container.decode(Int.self, forKey: .sourceWordRid),
            guessedLetters: Set(letters.compactMap { $0.first }),
            wrongGuesses: try container.decode(Int.self, forKey: .wrongGuesses)
        )
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(answer, forKey: .answer)
        try container.encode(hint, forKey: .hint)
        try container.encode(sourceWordRid, forKey: .sourceWordRid)
        try container.encode(guessedLetters.map { String($0) }.sorted(), forKey: .guessedLetters)
        try container.encode(wrongGuesses, forKey: .wrongGuesses)
    }
}

struct HangmanSessionResult {
    let totalWords: Int
    let wonWords: Int
    var xpEarned: Int
    let secondsSpent: Int
    let isPerfect: Bool
}
