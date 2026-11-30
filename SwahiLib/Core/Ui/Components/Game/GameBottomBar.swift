//
//  GameBottomBar.swift
//  SwahiLib
//
//  The bar under every game: countdown, main action button and pause control.
//

import SwiftUI

struct GameBottomBar: View {
    let remainingSeconds: Int
    let totalSeconds: Int
    let paused: Bool
    let actionTitle: String
    let actionEnabled: Bool
    let onTogglePause: () -> Void
    let onAction: () -> Void

    @State private var pulse = false

    private var fraction: Double {
        totalSeconds <= 0 ? 0 : min(max(Double(remainingSeconds) / Double(totalSeconds), 0), 1)
    }

    private var isUrgent: Bool { !paused && (1...5).contains(remainingSeconds) }

    private var timerColor: Color {
        if fraction > 0.4 { return GameColors.primary }
        if fraction > 0.15 { return GameColors.warning }
        return GameColors.error
    }

    var body: some View {
        VStack(spacing: 8) {
            ProgressView(value: fraction)
                .progressViewStyle(LinearProgressViewStyle(tint: timerColor))
                .animation(.linear(duration: 0.3), value: fraction)

            HStack(spacing: 10) {
                StatusChip(fill: timerColor.opacity(0.15), foreground: timerColor) {
                    Image(systemName: "timer")
                    Text(TimeFormat.minutesAndSeconds(remainingSeconds))
                        .font(.subheadline.weight(.bold))
                        .monospacedDigit()
                }
                .scaleEffect(isUrgent && pulse ? 1.08 : 1)

                Button(action: onAction) {
                    GameButtonLabel(titleKey: actionTitle, systemImage: "checkmark")
                }
                .buttonStyle(GamePrimaryButtonStyle())
                .disabled(!actionEnabled)

                Button(action: onTogglePause) {
                    Image(systemName: paused ? "play.fill" : "pause.fill")
                        .foregroundColor(GameColors.onSurface)
                        .frame(width: 40, height: 40)
                        .background(RoundedRectangle(cornerRadius: GameStyle.cornerRadius).fill(GameColors.secondaryContainer))
                }
                .accessibilityLabel(localized(paused ? "game.resume" : "game.pause"))
            }
        }
        .padding(.horizontal, GameStyle.screenPadding)
        .padding(.vertical, 10)
        .background(
            GameColors.surface
                .shadow(color: Color.black.opacity(0.1), radius: 8, x: 0, y: -2)
                .ignoresSafeArea(edges: .bottom)
        )
        .onChange(of: isUrgent) { urgent in
            if urgent {
                withAnimation(.easeInOut(duration: 0.42).repeatForever(autoreverses: true)) { pulse = true }
            } else {
                withAnimation(.default) { pulse = false }
            }
        }
    }
}
