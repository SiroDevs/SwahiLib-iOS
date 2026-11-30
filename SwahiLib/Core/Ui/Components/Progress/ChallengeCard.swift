//
//  ChallengeCard.swift
//  SwahiLib
//
//  A challenge with its activities. Activities with a game open it; others can be ticked off.
//

import SwiftUI

struct ChallengeCard: View {
    let challenge: Challenge
    let onCompleteActivity: (ChallengeActivity) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(titleText)
                    .font(.headline)
                    .foregroundColor(GameColors.onSurface)
                Spacer()
                Text(localized("scope.\(challenge.scope.rawValue.lowercased())"))
                    .font(.caption2.weight(.bold))
                    .foregroundColor(GameColors.primary)
            }
            Text(localized(challenge.descriptionKey))
                .font(.subheadline)
                .foregroundColor(GameColors.mutedText)
            ProgressBar(fraction: challenge.progress, tint: GameColors.success)
            Text(localizedFormat(
                "challenge.summary",
                challenge.activities.filter { $0.completed }.count,
                challenge.activities.count,
                challenge.xpReward,
                challenge.coinReward
            ))
            .font(.caption)
            .foregroundColor(GameColors.mutedText)

            ForEach(challenge.activities) { activity in
                activityRow(activity)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .gameCard()
    }

    private var titleText: String {
        let title = localized(challenge.titleKey)
        guard let emoji = challenge.titleEmoji else { return title }
        return "\(emoji) \(title)"
    }

    private func activityRow(_ activity: ChallengeActivity) -> some View {
        HStack(spacing: 10) {
            Image(systemName: activity.completed ? "checkmark.circle.fill" : "circle")
                .foregroundColor(activity.completed ? GameColors.success : GameColors.mutedText)
            VStack(alignment: .leading, spacing: 2) {
                Text(localized(activity.titleKey))
                    .font(.subheadline)
                    .foregroundColor(GameColors.onSurface)
                Text(localizedFormat("challenge.activityMeta", activity.estimatedSeconds, activity.xpReward))
                    .font(.caption2)
                    .foregroundColor(GameColors.mutedText)
            }
            Spacer(minLength: 0)
            if !activity.completed && !challenge.completed {
                startControl(activity)
            }
        }
    }

    @ViewBuilder
    private func startControl(_ activity: ChallengeActivity) -> some View {
        if let launch = GameNavigation.launch(for: challenge, activity: activity) {
            NavigationLink(value: launch) {
                Text(localized("challenge.start"))
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(GameColors.primary)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 6)
                    .background(RoundedRectangle(cornerRadius: GameStyle.cornerRadius).fill(GameColors.secondaryContainer))
            }
        } else {
            Button { onCompleteActivity(activity) } label: {
                Text(localized("challenge.markDone"))
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(GameColors.primary)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 6)
                    .background(RoundedRectangle(cornerRadius: GameStyle.cornerRadius).fill(GameColors.secondaryContainer))
            }
        }
    }
}
