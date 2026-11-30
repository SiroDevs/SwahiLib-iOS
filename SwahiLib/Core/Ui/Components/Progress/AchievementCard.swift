//
//  AchievementCard.swift
//  SwahiLib
//
//  One badge in the achievements list, dimmed until it is unlocked.
//

import SwiftUI

struct AchievementCard: View {
    let achievement: Achievement

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: AchievementIcons.symbol(for: achievement.iconKey))
                .font(.title2)
                .foregroundColor(achievement.unlocked ? GameColors.warning : GameColors.mutedText)
                .frame(width: 44, height: 44)
                .background(
                    RoundedRectangle(cornerRadius: GameStyle.cornerRadius)
                        .fill(achievement.unlocked ? GameColors.warning.opacity(0.18) : GameColors.border.opacity(0.25))
                )
            VStack(alignment: .leading, spacing: 2) {
                Text(localized(achievement.titleKey))
                    .font(.subheadline.weight(.bold))
                    .foregroundColor(GameColors.onSurface)
                Text(localized(achievement.descriptionKey))
                    .font(.caption)
                    .foregroundColor(GameColors.mutedText)
                Text(localizedFormat("achievement.reward", achievement.xpReward, achievement.coinReward))
                    .font(.caption2.weight(.semibold))
                    .foregroundColor(GameColors.primary)
            }
            Spacer(minLength: 0)
            if achievement.unlocked {
                Image(systemName: "checkmark.seal.fill").foregroundColor(GameColors.success)
            } else {
                Image(systemName: "lock.fill").foregroundColor(GameColors.mutedText)
            }
        }
        .opacity(achievement.unlocked ? 1 : 0.65)
        .frame(maxWidth: .infinity, alignment: .leading)
        .gameCard(padding: 12)
    }
}
