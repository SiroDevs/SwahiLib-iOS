//
//  GameTopBar.swift
//  SwahiLib
//
//  The title row of a game screen with back, points and restart controls.
//

import SwiftUI

struct GameTopBar: View {
    let titleKey: String
    var level: Int? = nil
    var previousPoints: Int? = nil
    var livePoints: Int = 0
    var isPractice = false
    var onRestart: (() -> Void)? = nil
    let onBack: () -> Void

    var body: some View {
        HStack(spacing: 10) {
            Button(action: onBack) {
                Image(systemName: "chevron.backward")
                    .font(.headline)
                    .foregroundColor(GameColors.onSurface)
                    .frame(width: 36, height: 36)
            }
            .accessibilityLabel(localized("game.back"))

            VStack(alignment: .leading, spacing: 2) {
                Text(localized(titleKey))
                    .font(.title3.weight(.semibold))
                    .foregroundColor(GameColors.onSurface)
                    .lineLimit(1)
                subtitle
            }

            Spacer(minLength: 4)

            if let previousPoints {
                PointsChip(previousPoints: previousPoints, livePoints: livePoints)
            }
            if let onRestart {
                Button(action: onRestart) {
                    Image(systemName: "arrow.clockwise")
                        .foregroundColor(GameColors.onSurface)
                        .frame(width: 36, height: 36)
                }
                .accessibilityLabel(localized("game.restart"))
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(GameColors.surface.shadow(color: Color.black.opacity(0.06), radius: 4, x: 0, y: 2))
    }

    @ViewBuilder
    private var subtitle: some View {
        HStack(spacing: 8) {
            if let level {
                Text(localizedFormat("game.levelNumber", level))
                    .font(.caption)
                    .foregroundColor(GameColors.mutedText)
            }
            if isPractice {
                Text(localized("game.practiceBadge"))
                    .font(.caption.weight(.semibold))
                    .foregroundColor(GameColors.primary)
            }
        }
    }
}
