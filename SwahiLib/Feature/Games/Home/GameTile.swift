//
//  GameTile.swift
//  SwahiLib
//
//  The featured quiz card and the game tiles shown on the Chemsha Bongo tab.
//

import SwiftUI

struct FeaturedGameCard: View {
    let kind: GameKind

    var body: some View {
        NavigationLink(value: GameLaunch(kind: kind)) {
            HStack(spacing: 14) {
                Image(systemName: kind.symbol)
                    .font(.system(size: 34))
                    .foregroundColor(.white)
                    .frame(width: 64, height: 64)
                    .background(RoundedRectangle(cornerRadius: GameStyle.cornerRadius).fill(Color.white.opacity(0.2)))
                VStack(alignment: .leading, spacing: 4) {
                    Text(localized("games.featured.title"))
                        .font(.title3.weight(.bold))
                    Text(localized("games.featured.subtitle"))
                        .font(.subheadline)
                        .opacity(0.9)
                }
                Spacer(minLength: 0)
                Image(systemName: "chevron.right")
            }
            .foregroundColor(.white)
            .gameCard(fill: AnyShapeStyle(GameStyle.brandGradient), padding: 16)
        }
        .buttonStyle(.plain)
    }
}

struct GameTile: View {
    let kind: GameKind
    let taglineKey: String

    var body: some View {
        NavigationLink(value: GameLaunch(kind: kind)) {
            VStack(alignment: .leading, spacing: 8) {
                Image(systemName: kind.symbol)
                    .font(.title)
                    .foregroundColor(GameColors.primary)
                Text(localized(kind.titleKey))
                    .font(.headline)
                    .foregroundColor(GameColors.onSurface)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                Text(localized(taglineKey))
                    .font(.caption)
                    .foregroundColor(GameColors.mutedText)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)
            }
            .frame(maxWidth: .infinity, minHeight: 118, alignment: .topLeading)
            .gameCard(fill: AnyShapeStyle(GameStyle.softGradient(GameColors.primary)), padding: 14)
        }
        .buttonStyle(.plain)
    }
}

// Announces the daily login reward, streak and any badges earned when the app opened.
struct DailyLoginBanner: View {
    let outcome: DailyLoginOutcome
    let onDismiss: () -> Void

    var body: some View {
        VStack(spacing: 8) {
            if let reward = outcome.reward {
                HStack(spacing: 10) {
                    Image(systemName: "gift.fill")
                        .font(.title2)
                        .foregroundColor(GameColors.warning)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(localizedFormat("games.login.title", outcome.streakDay))
                            .font(.subheadline.weight(.bold))
                            .foregroundColor(GameColors.onSurface)
                        Text(localizedFormat("games.login.reward", reward.coinsAwarded))
                            .font(.caption)
                            .foregroundColor(GameColors.mutedText)
                    }
                    Spacer(minLength: 0)
                    Button(action: onDismiss) {
                        Image(systemName: "xmark").foregroundColor(GameColors.mutedText)
                    }
                    .accessibilityLabel(localized("game.cancel"))
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .gameCard(fill: AnyShapeStyle(GameStyle.softGradient(GameColors.warning)), padding: 12)
            }
            AchievementUnlockBanner(achievements: outcome.newAchievements)
        }
    }
}
