//
//  GameFinishedView.swift
//  SwahiLib
//
//  The result screen shown at the end of every game, with a review list of the answers.
//

import SwiftUI

struct GameFinishActions {
    let onLevels: () -> Void
    let onDone: () -> Void
}

struct GameFinishedView<Review: View>: View {
    let practice: Bool
    let headline: String
    let statLines: [String]
    let xpEarned: Int
    let level: Int?
    let pointsEarned: Int
    var leveledUp = false
    let unlocked: [Achievement]
    let soundPlayer: GameSoundPlayer
    var reviewTitleKey: String? = "game.answers"
    let actions: GameFinishActions
    @ViewBuilder let review: () -> Review

    @State private var celebrating = true

    var body: some View {
        ZStack {
            VStack(spacing: 8) {
                header
                AchievementUnlockBanner(achievements: unlocked)
                    .padding(.vertical, 4)
                if let reviewTitleKey {
                    Text(localized(reviewTitleKey))
                        .font(.headline)
                        .foregroundColor(GameColors.onSurface)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                ScrollView {
                    LazyVStack(spacing: 8) { review() }
                }
                buttons
            }
            .padding(GameStyle.screenPadding)

            if celebrating {
                CelebrationOverlay(soundPlayer: soundPlayer) { celebrating = false }
            }
        }
    }

    private var header: some View {
        VStack(spacing: 6) {
            if practice {
                Text(localized("game.practiceBadge"))
                    .font(.footnote.weight(.semibold))
                    .foregroundColor(GameColors.primary)
            }
            Text(headline)
                .font(.title.weight(.bold))
                .foregroundColor(GameColors.onSurface)
                .multilineTextAlignment(.center)
            ForEach(statLines, id: \.self) { line in
                Text(line)
                    .font(.headline)
                    .foregroundColor(GameColors.onSurface)
            }
            if !practice {
                Text("+\(xpEarned) XP")
                    .font(.title2.weight(.semibold))
                    .foregroundColor(GameColors.primary)
                if let level {
                    Text(localizedFormat("game.pointsEarned", pointsEarned, level))
                        .font(.headline)
                        .foregroundColor(GameColors.success)
                }
                if leveledUp {
                    Text(localized("game.newLevelUnlocked"))
                        .font(.subheadline.weight(.semibold))
                        .foregroundColor(GameColors.warning)
                }
            }
        }
    }

    private var buttons: some View {
        HStack(spacing: 12) {
            if level != nil {
                Button { celebrating = false; actions.onLevels() } label: {
                    Text(localized("game.levels"))
                }
                .buttonStyle(GameOutlineButtonStyle())
            }
            Button { celebrating = false; actions.onDone() } label: {
                Text(localized("game.ok"))
            }
            .buttonStyle(GamePrimaryButtonStyle())
        }
    }
}

// One row of the answer review: green when correct, red when not.
struct GameReviewRow: View {
    let correct: Bool
    let primaryText: String
    var secondaryText: String? = nil
    var tertiaryText: String? = nil

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: correct ? "checkmark.circle.fill" : "xmark.circle.fill")
                .foregroundColor(correct ? GameColors.success : GameColors.error)
            VStack(alignment: .leading, spacing: 2) {
                Text(primaryText)
                    .font(.body.weight(.bold))
                    .foregroundColor(GameColors.onSurface)
                if let secondaryText, !secondaryText.isEmpty {
                    Text(secondaryText).font(.caption).foregroundColor(GameColors.mutedText)
                }
                if let tertiaryText, !tertiaryText.isEmpty {
                    Text(tertiaryText).font(.caption).foregroundColor(GameColors.mutedText)
                }
            }
            Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .gameCard(
            fill: AnyShapeStyle(correct ? GameColors.tertiaryContainer : GameColors.errorContainer),
            padding: 12
        )
    }
}
