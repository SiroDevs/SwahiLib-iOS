//
//  WordGameGenerators.swift
//  SwahiLib
//
//  Builds the rounds for Word Builder, Sentence Builder, Spelling and Hangman.
//

import Foundation

enum WordLength {
    // The word length range that matches a difficulty.
    static func range(for difficulty: Difficulty) -> ClosedRange<Int> {
        switch difficulty {
            case .beginner: return 3...6
            case .intermediate: return 5...9
            case .advanced: return 7...99
        }
    }

    // Words with a clue, narrowed to the difficulty's length (or all of them when none match).
    static func cluedWords(_ words: [Word], difficulty: Difficulty) -> [Word] {
        let all = words
            .filter { !$0.title.trimmingCharacters(in: .whitespaces).isEmpty && $0.definitionText != nil }
            .sorted { $0.rid < $1.rid }
        let narrowed = all.filter { range(for: difficulty).contains($0.title.trimmingCharacters(in: .whitespaces).count) }
        return narrowed.isEmpty ? all : narrowed
    }
}

struct WordGenerator {
    func session(words: [Word], difficulty: Difficulty, count: Int, seed: Int) -> [ScrambledWord] {
        var random = SeededRandom(seed: seed)
        let usable = words.filter { $0.title.trimmingCharacters(in: .whitespaces).count >= 3 }.sorted { $0.rid < $1.rid }
        let narrowed = usable.filter { WordLength.range(for: difficulty).contains($0.title.trimmingCharacters(in: .whitespaces).count) }
        let pool = narrowed.isEmpty ? usable : narrowed

        return pool.shuffled(using: &random).prefix(min(count, pool.count)).enumerated().map { index, word in
            let answer = word.title.trimmingCharacters(in: .whitespaces)
            let letters = Array(answer).shuffledDifferent(using: &random, from: Array(answer))
            return ScrambledWord(
                id: "wb_\(word.rid)_\(index)",
                answer: answer,
                scrambledLetters: letters,
                hint: word.definitionText ?? "",
                sourceWordRid: word.rid
            )
        }
    }
}

struct SentenceGenerator {
    func generate(proverbs: [Proverb], difficulty: Difficulty, count: Int, seed: Int) -> [SentenceQuestion] {
        var random = SeededRandom(seed: seed)
        let wordRange: ClosedRange<Int>
        switch difficulty {
            case .beginner: wordRange = 2...5
            case .intermediate: wordRange = 4...7
            case .advanced: wordRange = 6...99
        }

        let usable = proverbs.filter { $0.definitionText != nil }.sorted { $0.rid < $1.rid }
        let narrowed = usable.filter { wordRange.contains(splitWords($0.title).count) }
        let fallback = usable.filter { splitWords($0.title).count >= 2 }
        let pool = narrowed.isEmpty ? fallback : narrowed

        return pool.shuffled(using: &random).prefix(min(count, pool.count)).enumerated().map { index, proverb in
            let words = splitWords(proverb.title)
            return SentenceQuestion(
                id: "sb_\(proverb.rid)_\(index)",
                shuffledWords: words.shuffledDifferent(using: &random, from: words),
                correctOrder: words,
                explanation: proverb.definitionText ?? "",
                sourceRid: proverb.rid
            )
        }
    }

    private func splitWords(_ text: String) -> [String] {
        text.split(whereSeparator: { $0.isWhitespace }).map(String.init)
    }
}

struct SpellingGenerator {
    func generate(words: [Word], difficulty: Difficulty, count: Int, seed: Int) -> [SpellingQuestion] {
        var random = SeededRandom(seed: seed)
        let pool = WordLength.cluedWords(words, difficulty: difficulty)
        return pool.shuffled(using: &random).prefix(min(count, pool.count)).enumerated().map { index, word in
            SpellingQuestion(
                id: "sp_\(word.rid)_\(index)",
                clue: word.definitionText ?? "",
                answer: word.title.trimmingCharacters(in: .whitespaces),
                sourceRid: word.rid
            )
        }
    }
}

struct HangmanGenerator {
    func session(words: [Word], difficulty: Difficulty, count: Int, seed: Int) -> [HangmanRound] {
        var random = SeededRandom(seed: seed)
        let pool = WordLength.cluedWords(words, difficulty: difficulty)
        return pool.shuffled(using: &random).prefix(min(count, pool.count)).map { word in
            HangmanRound(
                answer: word.title.trimmingCharacters(in: .whitespaces).uppercased(),
                hint: word.definitionText ?? "",
                sourceWordRid: word.rid
            )
        }
    }
}
