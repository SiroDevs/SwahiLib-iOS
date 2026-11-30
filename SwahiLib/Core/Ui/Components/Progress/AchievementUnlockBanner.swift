//
//  AchievementUnlockBanner.swift
//  SwahiLib
//
//  Announces the badges a learner has just unlocked.
//

import SwiftUI

struct AchievementUnlockBanner: View {
    let achievements: [Achievement]

    var body: some View {
        VStack(spacing: 8) {
            ForEach(achievements) { achievement in
                HStack(spacing: 12) {
                    Image(systemName: AchievementIcons.symbol(for: achievement.iconKey))
                        .font(.title2)
                        .foregroundColor(GameColors.warning)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(localizedFormat("achievement.newBadge", localized(achievement.titleKey)))
                            .font(.subheadline.weight(.bold))
                            .foregroundColor(GameColors.onSurface)
                        Text(localizedFormat(
                            "achievement.rewardLine",
                            localized(achievement.descriptionKey),
                            achievement.xpReward
                        ))
                        .font(.caption)
                        .foregroundColor(GameColors.mutedText)
                    }
                    Spacer(minLength: 0)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .gameCard(
                    fill: AnyShapeStyle(GameStyle.softGradient(GameColors.warning)),
                    padding: 12
                )
            }
        }
    }
}
