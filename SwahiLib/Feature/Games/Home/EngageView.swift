//
//  EngageView.swift
//  SwahiLib
//
//  The Chemsha Bongo tab: featured quiz, the games, and the way into the learner's progress.
//

import SwiftUI

struct EngageView: View {
    @ObservedObject var homeViewModel: HomeViewModel
    @StateObject private var hub: GamesHubViewModel = {
        DiContainer.shared.resolve(GameViewModelFactory.self).makeGamesHub()
    }()

    private let columns = [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)]

    private struct TileInfo: Identifiable {
        let kind: GameKind
        let taglineKey: String
        var id: GameKind { kind }
    }

    private let tiles = [
        TileInfo(kind: .wordBuilder, taglineKey: "game.wordBuilder.shortTagline"),
        TileInfo(kind: .sentenceBuilder, taglineKey: "game.sentenceBuilder.shortTagline"),
        TileInfo(kind: .spelling, taglineKey: "game.spelling.shortTagline"),
        TileInfo(kind: .crossword, taglineKey: "game.crossword.shortTagline"),
        TileInfo(kind: .wordSearch, taglineKey: "game.sudoku.shortTagline"),
        TileInfo(kind: .hangman, taglineKey: "game.hangman.shortTagline"),
    ]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    if let outcome = hub.loginOutcome {
                        DailyLoginBanner(outcome: outcome) { hub.dismissLoginOutcome() }
                    }
                    if let progress = hub.progress {
                        NavigationLink(value: ProgressRoute.progress) {
                            XpProgressCard(progress: progress)
                        }
                        .buttonStyle(.plain)
                    }
                    FeaturedGameCard(kind: .quiz)
                    LazyVGrid(columns: columns, spacing: 12) {
                        ForEach(tiles) { tile in
                            GameTile(kind: tile.kind, taglineKey: tile.taglineKey)
                        }
                    }
                    NavigationLink(value: ProgressRoute.progress) {
                        GameButtonLabel(titleKey: "games.myProgress", systemImage: "chart.bar.fill")
                    }
                    .buttonStyle(GamePrimaryButtonStyle())
                }
                .padding(GameStyle.screenPadding)
            }
            .background(GameColors.background.ignoresSafeArea())
            .navigationTitle(localized("games.tab.title"))
            .toolbarTitleDisplayMode(.inline)
            .toolbarBackground(.regularMaterial, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button {
                        withAnimation(.easeInOut(duration: 0.25)) { homeViewModel.isDrawerOpen = true }
                    } label: {
                        Image(systemName: "line.3.horizontal")
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    if let streak = hub.progress?.currentStreak, streak > 0 {
                        StreakBadge(days: streak)
                    }
                }
            }
            .navigationDestination(for: GameLaunch.self) { GameLaunchView(launch: $0) }
            .navigationDestination(for: ProgressRoute.self) { route in
                switch route {
                    case .progress: MyProgressView()
                    case .challenges: ChallengesView()
                    case .achievements: AchievementsView()
                    case .statistics: StatisticsView()
                }
            }
            .onAppear {
                hub.onAppOpen()
                hub.refresh()
            }
        }
    }
}
