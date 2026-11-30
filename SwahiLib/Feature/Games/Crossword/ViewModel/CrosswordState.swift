//
//  CrosswordState.swift
//  SwahiLib
//
//  What the Crossword screens show while playing and when finished.
//

import Foundation

struct CrosswordPlaying: GamePlayingInfo {
    var puzzle: CrosswordPuzzle
    var answers: [String: String] = [:]
    var focusedEntryId: String?
    var level: Int?
    var previousPoints: Int
    var livePoints = 0
    var secondsRemaining: Int
    var secondsTotal: Int
    var practice = false
    var paused = false
    var locked: Bool { false }

    var focusedEntry: CrosswordEntry? {
        puzzle.entries.first { $0.id == focusedEntryId }
    }

    // The letter the learner has typed into a grid cell, if any.
    func typedLetter(at point: GridPoint) -> Character? {
        for entry in puzzle.entries {
            guard let typed = answers[entry.id] else { continue }
            let letters = Array(typed)
            for index in letters.indices {
                let cell = GridPoint(
                    row: entry.row + index * entry.direction.rowStep,
                    col: entry.col + index * entry.direction.colStep
                )
                if cell == point { return letters[index] }
            }
        }
        return nil
    }

    func entry(at point: GridPoint) -> CrosswordEntry? {
        puzzle.entries.first { entry in
            (0..<entry.answer.count).contains { index in
                GridPoint(
                    row: entry.row + index * entry.direction.rowStep,
                    col: entry.col + index * entry.direction.colStep
                ) == point
            }
        }
    }

    func cells(of entry: CrosswordEntry) -> Set<GridPoint> {
        Set((0..<entry.answer.count).map {
            GridPoint(row: entry.row + $0 * entry.direction.rowStep, col: entry.col + $0 * entry.direction.colStep)
        })
    }
}

struct CrosswordFinished {
    let result: CrosswordResult
    let puzzle: CrosswordPuzzle
    let answers: [String: String]
    let unlocked: [Achievement]
    let level: Int?
    let pointsEarned: Int
    let leveledUp: Bool
    let practice: Bool
}

struct CrosswordSnapshot: Codable {
    let answers: [String: String]
}
