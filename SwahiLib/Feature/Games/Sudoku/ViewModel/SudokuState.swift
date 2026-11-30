//
//  SudokuState.swift
//  SwahiLib
//
//  What the word search (Sudoku) screens show while playing and when finished.
//

import Foundation

struct SudokuPlaying: GamePlayingInfo {
    var puzzle: SudokuPuzzle
    var words: [PlacedWord]
    var selectionStart: GridPoint?
    var lastFoundWord: String?
    var level: Int?
    var previousPoints: Int
    var livePoints = 0
    var secondsRemaining: Int
    var secondsTotal: Int
    var practice = false
    var paused = false
    var locked: Bool { false }

    var foundCells: Set<GridPoint> {
        var cells = Set<GridPoint>()
        for placed in words where placed.found {
            for index in 0..<placed.word.count {
                cells.insert(GridPoint(
                    row: placed.row + index * placed.direction.rowStep,
                    col: placed.col + index * placed.direction.colStep
                ))
            }
        }
        return cells
    }
}

struct SudokuFinished {
    let result: SudokuResult
    let words: [PlacedWord]
    let unlocked: [Achievement]
    let level: Int?
    let pointsEarned: Int
    let leveledUp: Bool
    let practice: Bool
}

struct SudokuSnapshot: Codable {
    let foundWords: [String]
}
