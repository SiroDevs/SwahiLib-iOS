//
//  SudokuGenerator.swift
//  SwahiLib
//
//  Hides words inside a grid of letters for the "find the words" game.
//

import Foundation

struct SudokuGenerator {
    private let fillerLetters = Array("AAAEEEIIOOUUNNMMKKWWLLTTSSBBRRDDGGHHYYFFPPVVJJCCZZ")

    func generate(
        words: [Word],
        difficulty: Difficulty,
        theme: SudokuTheme,
        wordCount: Int,
        seed: Int,
        easyFillerPool: Bool
    ) -> SudokuPuzzle {
        var random = SeededRandom(seed: seed)
        let size: Int
        switch difficulty {
            case .beginner: size = 10
            case .intermediate: size = 12
            case .advanced: size = 14
        }

        let candidates = sourceWords(words, theme: theme, gridSize: size)
        guard !candidates.isEmpty else { return SudokuPuzzle(size: size, grid: [], words: []) }

        var grid = Array(repeating: Array(repeating: Character(" "), count: size), count: size)
        var placed: [PlacedWord] = []
        for candidate in candidates.shuffled(using: &random).prefix(wordCount) where candidate.word.count <= size {
            if let placement = tryPlace(&grid, Array(candidate.word), size, &random) {
                placed.append(PlacedWord(
                    word: candidate.word,
                    row: placement.row,
                    col: placement.col,
                    direction: placement.direction,
                    clue: candidate.clue
                ))
            }
        }

        let placedLetters = Array(Set(placed.flatMap { Array($0.word) }))
        let fillerPool = easyFillerPool && !placedLetters.isEmpty ? placedLetters : fillerLetters
        for row in 0..<size {
            for col in 0..<size where grid[row][col] == " " {
                grid[row][col] = fillerPool.randomElement(using: &random) ?? "A"
            }
        }
        return SudokuPuzzle(size: size, grid: grid, words: placed)
    }

    private func sourceWords(_ words: [Word], theme: SudokuTheme, gridSize: Int) -> [(word: String, clue: String)] {
        if theme != .random {
            let themed = ThemeWordBank.words(for: theme).map { (word: $0.word.uppercased(), clue: $0.clue) }
            if !themed.isEmpty { return themed }
        }
        return words.sorted { $0.rid < $1.rid }.compactMap { entity -> (word: String, clue: String)? in
            let answer = entity.title.trimmingCharacters(in: .whitespaces).uppercased()
            guard let clue = entity.definitionText,
                  !answer.isEmpty,
                  answer.allSatisfy({ $0.isLetter }),
                  (3...gridSize).contains(answer.count) else { return nil }
            return (word: answer, clue: clue)
        }
    }

    // Tries random spots and directions until the word fits without clashing with letters already placed.
    private func tryPlace(
        _ grid: inout [[Character]],
        _ letters: [Character],
        _ size: Int,
        _ random: inout SeededRandom,
        maxAttempts: Int = 60
    ) -> (row: Int, col: Int, direction: SudokuDirection)? {
        let length = letters.count

        func startRange(_ step: Int) -> ClosedRange<Int>? {
            let low = max(0, -step * (length - 1))
            let high = min(size - 1, size - 1 - step * (length - 1))
            return low <= high ? low...high : nil
        }

        for _ in 0..<maxAttempts {
            guard let direction = SudokuDirection.allCases.randomElement(using: &random),
                  let rowRange = startRange(direction.rowStep),
                  let colRange = startRange(direction.colStep) else { continue }

            let row = Int.random(in: rowRange, using: &random)
            let col = Int.random(in: colRange, using: &random)
            let fits = letters.indices.allSatisfy { index in
                let existing = grid[row + direction.rowStep * index][col + direction.colStep * index]
                return existing == " " || existing == letters[index]
            }
            guard fits else { continue }

            for index in letters.indices {
                grid[row + direction.rowStep * index][col + direction.colStep * index] = letters[index]
            }
            return (row, col, direction)
        }
        return nil
    }
}
