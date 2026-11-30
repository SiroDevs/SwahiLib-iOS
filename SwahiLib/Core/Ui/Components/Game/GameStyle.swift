//
//  GameStyle.swift
//  SwahiLib
//
//  Design tokens for the Chemsha Bongo screens: system font, 12 pt corners,
//  brand gradients, soft shadows and subtle borders.
//

import SwiftUI

enum GameColors {
    static let primary = Color.primary2
    static let primaryDark = Color.primary1
    static let surface = Color.surface
    static let onSurface = Color.onSurface
    static let background = Color.background1
    static let error = Color.error
    static let onPrimaryContainer = Color.onPrimaryContainer
    static let primaryContainer = Color("primaryContainer")
    static let secondaryContainer = Color("secondaryContainer")
    static let tertiaryContainer = Color("tertiaryContainer")
    static let errorContainer = Color("errorContainer")
    static let border = Color("outlineVariant")
    static let mutedText = Color("onSurfaceVariant")
    static let success = Color(red: 0.18, green: 0.65, blue: 0.40)
    static let warning = Color(red: 0.98, green: 0.66, blue: 0.15)
}

enum GameStyle {
    static let cornerRadius: CGFloat = 12
    static let borderWidth: CGFloat = 0.5
    static let screenPadding: CGFloat = 16

    static var brandGradient: LinearGradient {
        LinearGradient(
            colors: [GameColors.primary, GameColors.primaryDark],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    static func softGradient(_ color: Color) -> LinearGradient {
        LinearGradient(
            colors: [color.opacity(0.22), color.opacity(0.08)],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
}

extension View {
    // A card with a gradient or solid fill, a subtle border and a soft shadow.
    func gameCard(fill: AnyShapeStyle = AnyShapeStyle(GameColors.surface), padding: CGFloat = GameStyle.screenPadding) -> some View {
        self
            .padding(padding)
            .background(RoundedRectangle(cornerRadius: GameStyle.cornerRadius).fill(fill))
            .overlay(
                RoundedRectangle(cornerRadius: GameStyle.cornerRadius)
                    .stroke(GameColors.border.opacity(0.6), lineWidth: GameStyle.borderWidth)
            )
            .shadow(color: Color.black.opacity(0.08), radius: 6, x: 0, y: 2)
    }
}

struct GamePrimaryButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(
                RoundedRectangle(cornerRadius: GameStyle.cornerRadius)
                    .fill(isEnabled ? AnyShapeStyle(GameStyle.brandGradient) : AnyShapeStyle(Color.gray.opacity(0.4)))
            )
            .shadow(color: GameColors.primary.opacity(isEnabled ? 0.3 : 0), radius: 6, x: 0, y: 3)
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
    }
}

struct GameOutlineButtonStyle: ButtonStyle {
    var tint: Color = GameColors.primary

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .foregroundColor(tint)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 13)
            .background(RoundedRectangle(cornerRadius: GameStyle.cornerRadius).fill(GameColors.surface))
            .overlay(
                RoundedRectangle(cornerRadius: GameStyle.cornerRadius)
                    .stroke(tint.opacity(0.6), lineWidth: 1)
            )
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
    }
}

// A labelled icon used for primary and outline buttons.
struct GameButtonLabel: View {
    let titleKey: String
    let systemImage: String

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: systemImage)
            Text(localized(titleKey))
        }
    }
}
