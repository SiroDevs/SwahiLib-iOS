//
//  WordBuilderState.swift
//  SwahiLib
//
//  What the Word Builder screens show while playing and when finished.
//

import Foundation

struct WordBuilderPlaying: GamePlayingInfo {
    var word: ScrambledWord
    var roundIndex: Int
    var totalRounds: Int
    var level: Int?
    var previousPoints: Int
    var livePoints: Int
    var pickedIndices: [Int] = []
    var revealedCount = 0
    var hintsUsed = 0
    var locked = false
    var secondsRemaining: Int
    var secondsTotal: Int
    var practice = false
    var paused = false

    var assembledLetters: [Character] { pickedIndices.map { word.scrambledLetters[$0] } }
    var assembled: String { String(assembledLetters) }
}

struct WordBuilderFinished {
    let result: WordSessionResult
    let rounds: [(word: ScrambledWord, result: WordRoundResult)]
    let unlocked: [Achievement]
    let level: Int?
    let pointsEarned: Int
    let leveledUp: Bool
    let practice: Bool
}

struct WordBuilderSnapshot: Codable {
    let roundsSoFar: [WordRoundResult]
}
