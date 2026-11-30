//
//  GameSettingsSection.swift
//  SwahiLib
//
//  The Settings section with the Chemsha Bongo music and sound effect switches.
//

import SwiftUI

struct GameSettingsSection: View {
    @ObservedObject var soundPlayer: GameSoundPlayer

    var body: some View {
        Section(header: Text(localized("settings.games.header"))) {
            Toggle(localized("settings.games.music"), isOn: Binding(
                get: { soundPlayer.musicEnabled },
                set: { soundPlayer.setMusicEnabled($0) }
            ))
            Toggle(localized("settings.games.sfx"), isOn: Binding(
                get: { soundPlayer.sfxEnabled },
                set: { soundPlayer.setSfxEnabled($0) }
            ))
        }
    }
}
