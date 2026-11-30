//
//  AchievementsView.swift
//  SwahiLib
//
//  The full list of badges, with unlocked ones first.
//

import SwiftUI

struct AchievementsView: View {
    @StateObject private var viewModel: MyProgressViewModel = {
        DiContainer.shared.resolve(GameViewModelFactory.self).makeProgress()
    }()

    private var sortedAchievements: [Achievement] {
        viewModel.achievements.sorted { first, second in
            if first.unlocked != second.unlocked { return first.unlocked }
            return (first.unlockedAt ?? 0) > (second.unlockedAt ?? 0)
        }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 10) {
                Text(localizedFormat(
                    "achievements.unlockedCount",
                    viewModel.achievements.filter { $0.unlocked }.count,
                    viewModel.achievements.count
                ))
                .font(.subheadline)
                .foregroundColor(GameColors.mutedText)

                ForEach(sortedAchievements) { AchievementCard(achievement: $0) }
            }
            .padding(GameStyle.screenPadding)
        }
        .background(GameColors.background.ignoresSafeArea())
        .navigationTitle(localized("achievements.title"))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.hidden, for: .tabBar)
        .onAppear { viewModel.refresh() }
    }
}
