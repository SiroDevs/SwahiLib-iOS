//
//  PuzzleScorers.swift
//  SwahiLib
//
//  Scoring for the spelling, crossword and sudoku (word search) games.
//

import Foundation

enum SpellingScorer {
    private static let partialCreditFloor = 0.5
    private static let hintPenaltyPerLetter = 0.15

    static func checkAnswer(_ question: SpellingQuestion, typed: String, hintsUsed: Int) -> SpellingRoundResult {
        let typedText = typed.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let answerText = question.answer.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let longest = max(typedText.count, answerText.count)
        let similarity = answerText.isEmpty ? 0 : 1 - Double(levenshtein(typedText, answerText)) / Double(longest)
        let hintAdjusted = min(max(similarity - hintPenaltyPerLetter * Double(hintsUsed), 0), 1)

        let credit: Double
        if typedText == answerText {
            credit = min(max(1 - hintPenaltyPerLetter * Double(hintsUsed), 0), 1)
        } else if hintAdjusted < partialCreditFloor {
            credit = 0
        } else {
            credit = hintAdjusted
        }

        return SpellingRoundResult(
            questionId: question.id,
            typed: typed,
            fullyCorrect: typedText == answerText && hintsUsed == 0,
            partialCredit: credit,
            hintsUsed: hintsUsed
        )
    }

    static func tally(_ rounds: [SpellingRoundResult], difficulty: Difficulty, secondsSpent: Int) -> SpellingResult {
        let total = rounds.count
        let fullyCorrect = rounds.filter { $0.fullyCorrect }.count
        let averageCredit = total == 0 ? 0 : rounds.reduce(0) { $0 + $1.partialCredit } / Double(total)
        let xpPerQuestion = Double(RewardRules.activityXp(.spellingChallenge, difficulty)) / Double(max(total, 1))
        let xpEarned = rounds.reduce(0) { $0 + max(Int(xpPerQuestion * $1.partialCredit), 0) }
        return SpellingResult(
            totalQuestions: total,
            fullyCorrectCount: fullyCorrect,
            averageCredit: averageCredit,
            isPerfect: total > 0 && fullyCorrect == total,
            xpEarned: xpEarned,
            secondsSpent: secondsSpent
        )
    }

    private static func levenshtein(_ first: String, _ second: String) -> Int {
        let left = Array(first)
        let right = Array(second)
        if left == right { return 0 }
        if left.isEmpty { return right.count }
        if right.isEmpty { return left.count }

        var previous = Array(0...right.count)
        var current = Array(repeating: 0, count: right.count + 1)
        for row in 1...left.count {
            current[0] = row
            for column in 1...right.count {
                let cost = left[row - 1] == right[column - 1] ? 0 : 1
                current[column] = min(current[column - 1] + 1, previous[column] + 1, previous[column - 1] + cost)
            }
            swap(&previous, &current)
        }
        return previous[right.count]
    }
}

enum CrosswordScorer {
    static func checkEntry(_ entry: CrosswordEntry, typed: String) -> Bool {
        typed.trimmingCharacters(in: .whitespaces).caseInsensitiveCompare(entry.answer) == .orderedSame
    }

    static func tally(
        entries: [CrosswordEntry],
        answers: [String: String],
        difficulty: Difficulty,
        secondsSpent: Int
    ) -> CrosswordResult {
        let total = entries.count
        let correct = entries.filter { checkEntry($0, typed: answers[$0.id] ?? "") }.count
        let xpPerEntry = RewardRules.activityXp(.crossword, difficulty) / max(total, 1)
        return CrosswordResult(
            totalEntries: total,
            correctEntries: correct,
            isPerfect: total > 0 && correct == total,
            xpEarned: max(xpPerEntry * correct, correct > 0 ? 1 : 0),
            secondsSpent: secondsSpent
        )
    }
}

enum SudokuScorer {
    // Finds the hidden word that starts and ends at the two tapped cells (in either order).
    static func matchSelection(_ words: [PlacedWord], start: GridPoint, end: GridPoint) -> PlacedWord? {
        guard start != end else { return nil }
        return words.first { placed in
            guard !placed.found else { return false }
            let lastRow = placed.row + placed.direction.rowStep * (placed.word.count - 1)
            let lastCol = placed.col + placed.direction.colStep * (placed.word.count - 1)
            let forward = placed.row == start.row && placed.col == start.col && lastRow == end.row && lastCol == end.col
            let backward = placed.row == end.row && placed.col == end.col && lastRow == start.row && lastCol == start.col
            return forward || backward
        }
    }

    static func tally(_ words: [PlacedWord], difficulty: Difficulty, secondsSpent: Int) -> SudokuResult {
        let total = words.count
        let found = words.filter { $0.found }.count
        let xpPerWord = RewardRules.activityXp(.sudoku, difficulty) / max(total, 1)
        return SudokuResult(
            totalWords: total,
            foundWords: found,
            isPerfect: total > 0 && found == total,
            xpEarned: max(xpPerWord * found, found > 0 ? 1 : 0),
            secondsSpent: secondsSpent
        )
    }
}
