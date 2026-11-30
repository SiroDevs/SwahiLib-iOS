//
//  ProgressComponents.swift
//  SwahiLib
//
//  Small building blocks for the progress screens: XP card, stat tiles, streak badge, bars.
//

import SwiftUI

struct ProgressBar: View {
    let fraction: Double
    var tint: Color = GameColors.primary

    var body: some View {
        GeometryReader { proxy in
            ZStack(alignment: .leading) {
                Capsule().fill(tint.opacity(0.18))
                Capsule()
                    .fill(tint)
                    .frame(width: proxy.size.width * min(max(fraction, 0), 1))
            }
        }
        .frame(height: 8)
    }
}

struct XpProgressCard: View {
    let progress: UserProgress

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text(localizedFormat("progress.level", progress.level))
                    .font(.title2.weight(.bold))
                Spacer()
                Text("\(progress.totalXp) XP")
                    .font(.headline)
            }
            ProgressBar(fraction: progress.progressToNextLevel, tint: .white)
            Text(localizedFormat("progress.xpToNext", progress.xpIntoLevel, progress.xpForNextLevel))
                .font(.caption)
                .opacity(0.9)
        }
        .foregroundColor(.white)
        .frame(maxWidth: .infinity, alignment: .leading)
        .gameCard(fill: AnyShapeStyle(GameStyle.brandGradient))
    }
}

struct StatTile: View {
    let symbol: String
    let titleKey: String
    let value: String
    var tint: Color = GameColors.primary

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Image(systemName: symbol).foregroundColor(tint)
            Text(value)
                .font(.title2.weight(.bold))
                .foregroundColor(GameColors.onSurface)
            Text(localized(titleKey))
                .font(.caption)
                .foregroundColor(GameColors.mutedText)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .gameCard(fill: AnyShapeStyle(GameStyle.softGradient(tint)), padding: 12)
    }
}

struct StreakBadge: View {
    let days: Int

    var body: some View {
        StatusChip(fill: GameColors.warning.opacity(0.2), foreground: GameColors.onSurface) {
            Image(systemName: "flame.fill").foregroundColor(GameColors.warning)
            Text(localizedFormat("progress.streakDays", days))
                .font(.subheadline.weight(.semibold))
        }
    }
}

struct ProgressSectionHeader: View {
    let titleKey: String
    var actionKey: String? = nil

    var body: some View {
        HStack {
            Text(localized(titleKey))
                .font(.headline)
                .foregroundColor(GameColors.onSurface)
            Spacer()
            if let actionKey {
                Text(localized(actionKey))
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(GameColors.primary)
            }
        }
    }
}
