//
//  HangmanState.swift
//  SwahiLib
//
//  What the Hangman screens show while playing and when finished.
//

import Foundation

struct HangmanPlaying: GamePlayingInfo {
    var round: HangmanRound
    var roundIndex: Int
    var totalRounds: Int
    var level: Int?
    var previousPoints: Int
    var livePoints: Int
    var locked = false
    var secondsRemaining: Int
    var secondsTotal: Int
    var practice = false
    var paused = false
}

struct HangmanFinished {
    let result: HangmanSessionResult
    let rounds: [HangmanRound]
    let unlocked: [Achievement]
    let level: Int?
    let pointsEarned: Int
    let leveledUp: Bool
    let practice: Bool
}

struct HangmanSnapshot: Codable {
    let finishedRounds: [HangmanRound]
}
