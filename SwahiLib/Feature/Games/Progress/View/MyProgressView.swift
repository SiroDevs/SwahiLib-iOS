//
//  MyProgressView.swift
//  SwahiLib
//
//  The learner's overview: level, XP, streak, recommendations, today's challenge and badges.
//

import SwiftUI

struct MyProgressView: View {
    @StateObject private var viewModel: MyProgressViewModel = {
        DiContainer.shared.resolve(GameViewModelFactory.self).makeProgress()
    }()

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                if let progress = viewModel.progress {
                    XpProgressCard(progress: progress)
                    statGrid(progress)
                }

                if !viewModel.recommendations.isEmpty {
                    ProgressSectionHeader(titleKey: "progress.recommended")
                    ForEach(viewModel.recommendations) { RecommendationRow(recommendation: $0) }
                }

                if !viewModel.challenges.isEmpty {
                    NavigationLink(value: ProgressRoute.challenges) {
                        ProgressSectionHeader(titleKey: "progress.challenges", actionKey: "progress.seeAll")
                    }
                    .buttonStyle(.plain)
                    ForEach(viewModel.challenges.prefix(1)) { challenge in
                        ChallengeCard(challenge: challenge) { activity in
                            viewModel.completeActivity(challengeId: challenge.id, activityId: activity.id)
                        }
                    }
                }

                NavigationLink(value: ProgressRoute.achievements) {
                    ProgressSectionHeader(titleKey: "progress.achievements", actionKey: "progress.seeAll")
                }
                .buttonStyle(.plain)
                ForEach(viewModel.achievements.filter { $0.unlocked }.prefix(3)) { AchievementCard(achievement: $0) }

                NavigationLink(value: ProgressRoute.statistics) {
                    ProgressSectionHeader(titleKey: "progress.statistics", actionKey: "progress.seeAll")
                }
                .buttonStyle(.plain)
            }
            .padding(GameStyle.screenPadding)
        }
        .background(GameColors.background.ignoresSafeArea())
        .navigationTitle(localized("progress.title"))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.hidden, for: .tabBar)
        .onAppear { viewModel.refresh() }
    }

    private func statGrid(_ progress: UserProgress) -> some View {
        LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)], spacing: 12) {
            StatTile(symbol: "flame.fill", titleKey: "progress.stat.streak", value: "\(progress.currentStreak)", tint: GameColors.warning)
            StatTile(symbol: "bitcoinsign.circle.fill", titleKey: "progress.stat.coins", value: "\(progress.coins)")
            StatTile(symbol: "flag.checkered", titleKey: "progress.stat.challenges", value: "\(progress.challengesCompleted)", tint: GameColors.success)
            StatTile(symbol: "checkmark.seal.fill", titleKey: "progress.stat.activities", value: "\(progress.activitiesCompleted)")
        }
    }
}

struct RecommendationRow: View {
    let recommendation: ActivityRecommendation

    var body: some View {
        let launch = GameNavigation.freePlay(forEventType: recommendation.type)
        NavigationLink(value: launch) {
            VStack(alignment: .leading, spacing: 4) {
                Text(localized(launch.kind.titleKey))
                    .font(.subheadline.weight(.bold))
                    .foregroundColor(GameColors.onSurface)
                Text(localized(recommendation.reasonKey))
                    .font(.caption)
                    .foregroundColor(GameColors.mutedText)
                if let accuracy = recommendation.recentAccuracy {
                    Text(localizedFormat("progress.recentAccuracy", Int(accuracy * 100)))
                        .font(.caption)
                        .foregroundColor(GameColors.primary)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .gameCard(padding: 14)
        }
        .buttonStyle(.plain)
    }
}
