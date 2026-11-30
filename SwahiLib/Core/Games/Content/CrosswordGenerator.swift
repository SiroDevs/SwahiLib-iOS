//
//  CrosswordGenerator.swift
//  SwahiLib
//
//  Lays out words so they cross each other on a grid, with numbered clues.
//

import Foundation

struct CrosswordGenerator {
    private struct Candidate {
        let answer: String
        let clue: String
    }

    private struct Placed {
        let candidate: Candidate
        let row: Int
        let col: Int
        let direction: CrosswordDirection
    }

    func generate(words: [Word], idioms: [Idiom], difficulty: Difficulty, targetEntries: Int, seed: Int) -> CrosswordPuzzle {
        var random = SeededRandom(seed: seed)
        let maxLength: Int
        switch difficulty {
            case .beginner: maxLength = 7
            case .intermediate: maxLength = 9
            case .advanced: maxLength = 12
        }
        let lengthRange = 3...maxLength

        let wordCandidates = words.sorted { $0.rid < $1.rid }.compactMap { word -> Candidate? in
            guard let clue = word.definitionText else { return nil }
            return candidate(title: word.title, clue: clue, lengthRange: lengthRange)
        }
        let idiomCandidates = idioms.sorted { $0.rid < $1.rid }.compactMap { idiom -> Candidate? in
            let meaning = idiom.meaning.trimmingCharacters(in: .whitespaces)
            guard !meaning.isEmpty else { return nil }
            return candidate(
                title: idiom.title,
                clue: localizedFormat("crossword.idiomClue", meaning),
                lengthRange: lengthRange
            )
        }

        var seenAnswers = Set<String>()
        let unique = (wordCandidates + idiomCandidates).filter { seenAnswers.insert($0.answer).inserted }
        let ordered = unique.shuffled(using: &random).sorted { $0.answer.count > $1.answer.count }
        guard !ordered.isEmpty else { return CrosswordPuzzle(rows: 0, cols: 0, cells: [:], entries: []) }
        return place(ordered, targetEntries: targetEntries)
    }

    private func candidate(title: String, clue: String, lengthRange: ClosedRange<Int>) -> Candidate? {
        let answer = title.trimmingCharacters(in: .whitespaces).uppercased()
        guard !answer.isEmpty, answer.allSatisfy({ $0.isLetter }), lengthRange.contains(answer.count) else { return nil }
        return Candidate(answer: answer, clue: clue)
    }

    private func place(_ candidates: [Candidate], targetEntries: Int) -> CrosswordPuzzle {
        var placed: [Placed] = []
        var plane: [GridPoint: Character] = [:]

        func fits(_ candidate: Candidate, _ row: Int, _ col: Int, _ direction: CrosswordDirection) -> Bool {
            for (index, letter) in candidate.answer.enumerated() {
                let point = GridPoint(row: row + index * direction.rowStep, col: col + index * direction.colStep)
                if let existing = plane[point], existing != letter { return false }
            }
            return true
        }

        func commit(_ candidate: Candidate, _ row: Int, _ col: Int, _ direction: CrosswordDirection) {
            for (index, letter) in candidate.answer.enumerated() {
                plane[GridPoint(row: row + index * direction.rowStep, col: col + index * direction.colStep)] = letter
            }
            placed.append(Placed(candidate: candidate, row: row, col: col, direction: direction))
        }

        commit(candidates[0], 0, 0, .across)

        for candidate in candidates.dropFirst() {
            if placed.count >= targetEntries { break }
            let letters = Array(candidate.answer)

            search: for existing in placed {
                for (existingIndex, existingLetter) in existing.candidate.answer.enumerated() {
                    guard let matchIndex = letters.firstIndex(of: existingLetter) else { continue }
                    let crossRow = existing.row + existingIndex * existing.direction.rowStep
                    let crossCol = existing.col + existingIndex * existing.direction.colStep

                    for direction in CrosswordDirection.allCases where direction != existing.direction {
                        let row = crossRow - matchIndex * direction.rowStep
                        let col = crossCol - matchIndex * direction.colStep
                        if fits(candidate, row, col, direction) {
                            commit(candidate, row, col, direction)
                            break search
                        }
                    }
                }
            }
        }
        return buildPuzzle(placed: placed, plane: plane)
    }

    private func buildPuzzle(placed: [Placed], plane: [GridPoint: Character]) -> CrosswordPuzzle {
        let minRow = plane.keys.map { $0.row }.min() ?? 0
        let minCol = plane.keys.map { $0.col }.min() ?? 0
        let shiftedPlane = Dictionary(uniqueKeysWithValues: plane.map {
            (GridPoint(row: $0.key.row - minRow, col: $0.key.col - minCol), $0.value)
        })

        let entries = placed.enumerated().map { index, item in
            CrosswordEntry(
                id: "cw_\(index)",
                number: 0,
                row: item.row - minRow,
                col: item.col - minCol,
                direction: item.direction,
                answer: item.candidate.answer,
                clue: item.candidate.clue
            )
        }

        let startPoints = Set(entries.map { GridPoint(row: $0.row, col: $0.col) })
            .sorted { ($0.row, $0.col) < ($1.row, $1.col) }
        var numberByPoint: [GridPoint: Int] = [:]
        for (index, point) in startPoints.enumerated() { numberByPoint[point] = index + 1 }

        let numbered = entries.map { entry in
            CrosswordEntry(
                id: entry.id,
                number: numberByPoint[GridPoint(row: entry.row, col: entry.col)] ?? 0,
                row: entry.row,
                col: entry.col,
                direction: entry.direction,
                answer: entry.answer,
                clue: entry.clue
            )
        }

        var cells: [GridPoint: CrosswordCell] = [:]
        for (point, letter) in shiftedPlane {
            cells[point] = CrosswordCell(row: point.row, col: point.col, letter: letter, number: numberByPoint[point])
        }
        return CrosswordPuzzle(
            rows: (shiftedPlane.keys.map { $0.row }.max() ?? 0) + 1,
            cols: (shiftedPlane.keys.map { $0.col }.max() ?? 0) + 1,
            cells: cells,
            entries: numbered
        )
    }
}
