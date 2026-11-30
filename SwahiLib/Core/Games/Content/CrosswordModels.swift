//
//  CrosswordModels.swift
//  SwahiLib
//
//  Models for the Crossword and Sudoku (word search) puzzles.
//

import Foundation

struct GridPoint: Hashable, Codable {
    let row: Int
    let col: Int
}

enum CrosswordDirection: String, CaseIterable {
    case across
    case down
    case diagonalDownRight
    case diagonalDownLeft

    var rowStep: Int {
        switch self {
            case .across: return 0
            default: return 1
        }
    }

    var colStep: Int {
        switch self {
            case .across, .diagonalDownRight: return 1
            case .down: return 0
            case .diagonalDownLeft: return -1
        }
    }
}

struct CrosswordEntry: Identifiable, Equatable {
    let id: String
    let number: Int
    let row: Int
    let col: Int
    let direction: CrosswordDirection
    let answer: String
    let clue: String
}

struct CrosswordCell: Equatable {
    let row: Int
    let col: Int
    let letter: Character
    var number: Int? = nil
}

struct CrosswordPuzzle {
    let rows: Int
    let cols: Int
    let cells: [GridPoint: CrosswordCell]
    let entries: [CrosswordEntry]
}

struct CrosswordResult {
    let totalEntries: Int
    let correctEntries: Int
    let isPerfect: Bool
    var xpEarned: Int
    let secondsSpent: Int
}

enum SudokuTheme: String, CaseIterable {
    case random, animals, food, family, nature, verbs, numbers
}

enum SudokuDirection: CaseIterable {
    case horizontal
    case vertical
    case diagonalDown
    case diagonalUp

    var rowStep: Int {
        switch self {
            case .horizontal: return 0
            case .vertical, .diagonalDown: return 1
            case .diagonalUp: return -1
        }
    }

    var colStep: Int {
        switch self {
            case .vertical: return 0
            default: return 1
        }
    }
}

struct PlacedWord: Identifiable, Equatable {
    var id: String { word }
    let word: String
    let row: Int
    let col: Int
    let direction: SudokuDirection
    let clue: String
    var found = false
}

struct SudokuPuzzle {
    let size: Int
    let grid: [[Character]]
    let words: [PlacedWord]
}

struct SudokuResult {
    let totalWords: Int
    let foundWords: Int
    let isPerfect: Bool
    var xpEarned: Int
    let secondsSpent: Int
}
