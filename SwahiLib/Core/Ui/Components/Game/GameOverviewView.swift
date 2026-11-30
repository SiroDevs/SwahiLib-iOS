//
//  GameOverviewView.swift
//  SwahiLib
//
//  The intro screen of a game: what it is, how to play, and the start/practice buttons.
//

import SwiftUI

struct GameOverviewView: View {
    let taglineKey: String
    let instructionKeys: [String]
    var startTitleKey = "game.start"
    let onStart: () -> Void
    let onPractice: () -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Text(localized(taglineKey))
                    .font(.body)
                    .foregroundColor(GameColors.mutedText)

                VStack(alignment: .leading, spacing: 10) {
                    Text(localized("game.howToPlay"))
                        .font(.headline)
                        .foregroundColor(GameColors.onSurface)
                    ForEach(instructionKeys, id: \.self) { key in
                        HStack(alignment: .top, spacing: 8) {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundColor(GameColors.primary)
                            Text(localized(key))
                                .font(.subheadline)
                                .foregroundColor(GameColors.onSurface)
                        }
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .gameCard(fill: AnyShapeStyle(GameStyle.softGradient(GameColors.primary)))

                VStack(spacing: 10) {
                    Button(action: onStart) {
                        GameButtonLabel(titleKey: startTitleKey, systemImage: "play.fill")
                    }
                    .buttonStyle(GamePrimaryButtonStyle())

                    Button(action: onPractice) {
                        GameButtonLabel(titleKey: "game.practice", systemImage: "graduationcap.fill")
                    }
                    .buttonStyle(GameOutlineButtonStyle())

                    Text(localized("game.practiceNote"))
                        .font(.caption)
                        .foregroundColor(GameColors.mutedText)
                }
            }
            .padding(GameStyle.screenPadding)
        }
    }
}
