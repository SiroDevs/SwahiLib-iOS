//
//  GameSoundPlayer.swift
//  SwahiLib
//
//  Plays the short game sound effects and the looping background music.
//

import AVFoundation
import Combine

enum GameSound: String, CaseIterable {
    case tap = "game_tap"
    case submit = "game_submit"
    case correct = "game_correct"
    case wrong = "game_wrong"
    case tick = "game_tick"
    case levelComplete = "game_level_complete"
    case locked = "game_locked"
    case timeUp = "game_timeup"
    case cheer = "game_cheer"
}

final class GameSoundPlayer: ObservableObject {
    private static let musicTracks = ["game_music_loop_1", "game_music_loop_2", "game_music_loop_3"]

    @Published private(set) var sfxEnabled: Bool
    @Published private(set) var musicEnabled: Bool

    private let prefsRepo: PrefsRepo
    private var effectPlayers: [GameSound: AVAudioPlayer] = [:]
    private var musicPlayer: AVAudioPlayer?

    init(prefsRepo: PrefsRepo) {
        self.prefsRepo = prefsRepo
        self.sfxEnabled = prefsRepo.gameSfxEnabled
        self.musicEnabled = prefsRepo.gameMusicEnabled
        try? AVAudioSession.sharedInstance().setCategory(.ambient, mode: .default, options: [.mixWithOthers])
    }

    func setSfxEnabled(_ enabled: Bool) {
        sfxEnabled = enabled
        prefsRepo.gameSfxEnabled = enabled
    }

    func setMusicEnabled(_ enabled: Bool) {
        musicEnabled = enabled
        prefsRepo.gameMusicEnabled = enabled
        if enabled { musicPlayer?.play() } else { musicPlayer?.pause() }
    }

    func play(_ sound: GameSound, volume: Float = 1) {
        guard sfxEnabled, let player = effectPlayer(for: sound) else { return }
        player.volume = volume
        player.currentTime = 0
        player.play()
    }

    func startMusic() {
        if musicPlayer == nil {
            musicPlayer = makePlayer(named: GameSoundPlayer.musicTracks.randomElement() ?? "")
            musicPlayer?.numberOfLoops = -1
            musicPlayer?.volume = 0.4
        }
        if musicEnabled { musicPlayer?.play() }
    }

    // Call when leaving a game so the music doesn't keep playing over the rest of the app.
    func stopMusic() {
        musicPlayer?.stop()
        musicPlayer = nil
    }

    private func effectPlayer(for sound: GameSound) -> AVAudioPlayer? {
        if let cached = effectPlayers[sound] { return cached }
        let created = makePlayer(named: sound.rawValue)
        effectPlayers[sound] = created
        return created
    }

    private func makePlayer(named name: String) -> AVAudioPlayer? {
        guard let url = Bundle.main.url(forResource: name, withExtension: "m4a") else { return nil }
        let player = try? AVAudioPlayer(contentsOf: url)
        player?.prepareToPlay()
        return player
    }
}
