//
//  ChallengesView.swift
//  SwahiLib
//
//  Every running challenge: today, this week, this month and any special event.
//

import SwiftUI

struct ChallengesView: View {
    @StateObject private var viewModel: MyProgressViewModel = {
        DiContainer.shared.resolve(GameViewModelFactory.self).makeProgress()
    }()

    var body: some View {
        ScrollView {
            VStack(spacing: 14) {
                if viewModel.challenges.isEmpty {
                    Text(localized("challenges.empty"))
                        .foregroundColor(GameColors.mutedText)
                        .multilineTextAlignment(.center)
                        .padding(32)
                }
                ForEach(viewModel.challenges) { challenge in
                    ChallengeCard(challenge: challenge) { activity in
                        viewModel.completeActivity(challengeId: challenge.id, activityId: activity.id)
                    }
                }
            }
            .padding(GameStyle.screenPadding)
        }
        .background(GameColors.background.ignoresSafeArea())
        .navigationTitle(localized("challenges.title"))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.hidden, for: .tabBar)
        .onAppear { viewModel.refresh() }
    }
}
