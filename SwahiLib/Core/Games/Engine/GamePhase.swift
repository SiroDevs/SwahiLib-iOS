//
//  GamePhase.swift
//  SwahiLib
//
//  The screens a level-based game moves through, and what the shared screen needs from a game.
//

import Foundation

enum GamePhase<Playing, Finished> {
    case loading
    case empty
    case overview(points: Int)
    case levelSelect(levels: [GameLevelUiModel], points: Int)
    case playing(Playing)
    case finished(Finished)
}

protocol GamePlayingInfo {
    var level: Int? { get }
    var previousPoints: Int { get }
    var livePoints: Int { get }
    var practice: Bool { get }
    var secondsTotal: Int { get }
    var locked: Bool { get }
    var paused: Bool { get set }
    var secondsRemaining: Int { get set }
}

@MainActor
protocol GameScreenViewModel: ObservableObject {
    associatedtype Playing: GamePlayingInfo
    associatedtype Finished

    var phase: GamePhase<Playing, Finished> { get }
    var soundPlayer: GameSoundPlayer { get }

    func proceedToLevelSelect()
    func startPractice()
    func chooseLevel(_ level: Int)
    func restart()
    func togglePause()
    func backToLevelSelect()
    func discardAndExit(onDone: @escaping () -> Void)
    func saveAndExit(onDone: @escaping () -> Void)
    func leave()
}

struct GameSessionSetup {
    let level: Int?
    let practice: Bool
    let difficulty: Difficulty
    let seed: Int
    let saved: GameSessionRecord?
    let previousPoints: Int

    func stepCount(default defaultCount: Int) -> Int {
        level.map { GameLevelConfig.stepCount(forLevel: $0) } ?? defaultCount
    }

    func timerSeconds(default defaultSeconds: Int, multiplier: Int = 1) -> Int {
        level.map { GameLevelConfig.timerSeconds(forLevel: $0) * multiplier } ?? defaultSeconds
    }
}
