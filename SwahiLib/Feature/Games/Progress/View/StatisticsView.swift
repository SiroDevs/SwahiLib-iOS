//
//  StatisticsView.swift
//  SwahiLib
//
//  Learning time, accuracy and a seven-day activity chart.
//

import SwiftUI

struct StatisticsView: View {
    @StateObject private var viewModel: MyProgressViewModel = {
        DiContainer.shared.resolve(GameViewModelFactory.self).makeProgress()
    }()

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                if let stats = viewModel.stats {
                    tiles(stats)
                    weeklyChart(stats)
                }
            }
            .padding(GameStyle.screenPadding)
        }
        .background(GameColors.background.ignoresSafeArea())
        .navigationTitle(localized("statistics.title"))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.hidden, for: .tabBar)
        .onAppear { viewModel.refresh() }
    }

    private func tiles(_ stats: StatisticsSummary) -> some View {
        LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)], spacing: 12) {
            StatTile(symbol: "clock.fill", titleKey: "statistics.time", value: formattedDuration(stats.totalLearningSeconds))
            StatTile(symbol: "scope", titleKey: "statistics.accuracy", value: "\(Int(stats.quizAccuracy * 100))%", tint: GameColors.success)
            StatTile(symbol: "gamecontroller.fill", titleKey: "statistics.gamesPlayed", value: "\(stats.gamesPlayed)")
            StatTile(symbol: "book.fill", titleKey: "statistics.wordsLearned", value: "\(stats.wordsLearned)", tint: GameColors.warning)
        }
    }

    private func weeklyChart(_ stats: StatisticsSummary) -> some View {
        let maxXp = max(stats.weeklyActivity.map { $0.xpEarned }.max() ?? 0, 1)
        return VStack(alignment: .leading, spacing: 12) {
            Text(localizedFormat("statistics.activeDays", stats.activeDaysThisWeek))
                .font(.headline)
                .foregroundColor(GameColors.onSurface)
            HStack(alignment: .bottom, spacing: 10) {
                ForEach(stats.weeklyActivity) { day in
                    VStack(spacing: 6) {
                        Text("\(day.xpEarned)")
                            .font(.caption2)
                            .foregroundColor(GameColors.mutedText)
                        RoundedRectangle(cornerRadius: 6)
                            .fill(GameStyle.brandGradient)
                            .frame(height: max(CGFloat(day.xpEarned) / CGFloat(maxXp) * 120, 4))
                        Text(String(day.date.suffix(2)))
                            .font(.caption2)
                            .foregroundColor(GameColors.mutedText)
                    }
                    .frame(maxWidth: .infinity, alignment: .bottom)
                }
            }
            .frame(height: 170, alignment: .bottom)
            Text(localized("statistics.xpPerDay"))
                .font(.caption)
                .foregroundColor(GameColors.mutedText)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .gameCard()
    }

    private func formattedDuration(_ totalSeconds: Int) -> String {
        let hours = totalSeconds / 3600
        let minutes = (totalSeconds % 3600) / 60
        return hours > 0 ? localizedFormat("statistics.hoursMinutes", hours, minutes) : localizedFormat("statistics.minutes", minutes)
    }
}
