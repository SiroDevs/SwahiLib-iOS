//
//  GameScreen.swift
//  SwahiLib
//
//  The shared shell for every level-based game: top bar, loading/empty/overview/level states,
//  pause overlay and the restart/exit confirmations. Each game only draws play and result.
//

import SwiftUI

struct GameScreen<ViewModel: GameScreenViewModel, PlayingContent: View, FinishedContent: View>: View {
    @ObservedObject var viewModel: ViewModel
    let titleKey: String
    let taglineKey: String
    let instructionKeys: [String]
    let emptyMessageKey: String
    @ViewBuilder let playing: (ViewModel.Playing) -> PlayingContent
    @ViewBuilder let finished: (ViewModel.Finished, GameFinishActions) -> FinishedContent

    @Environment(\.dismiss) private var dismiss
    @State private var showRestartConfirm = false
    @State private var showExitConfirm = false

    var body: some View {
        VStack(spacing: 0) {
            topBar
            content
        }
        .background(GameColors.background.ignoresSafeArea())
        .navigationBarHidden(true)
        .toolbar(.hidden, for: .tabBar)
        .gameRestartAlert(isPresented: $showRestartConfirm) { viewModel.restart() }
        .gameExitDialog(
            isPresented: $showExitConfirm,
            onSaveAndExit: { viewModel.saveAndExit { dismiss() } },
            onDiscardAndExit: { viewModel.discardAndExit { dismiss() } }
        )
        .onDisappear { viewModel.leave() }
    }

    @ViewBuilder
    private var topBar: some View {
        if case .playing(let state) = viewModel.phase {
            GameTopBar(
                titleKey: titleKey,
                level: state.level,
                previousPoints: state.previousPoints,
                livePoints: state.livePoints,
                isPractice: state.practice,
                onRestart: { showRestartConfirm = true },
                onBack: { showExitConfirm = true }
            )
        } else {
            GameTopBar(titleKey: titleKey, onBack: { dismiss() })
        }
    }

    @ViewBuilder
    private var content: some View {
        switch viewModel.phase {
            case .loading:
                ProgressView().frame(maxWidth: .infinity, maxHeight: .infinity)
            case .empty:
                Text(localized(emptyMessageKey))
                    .font(.body)
                    .foregroundColor(GameColors.mutedText)
                    .multilineTextAlignment(.center)
                    .padding(32)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            case .overview:
                GameOverviewView(
                    taglineKey: taglineKey,
                    instructionKeys: instructionKeys,
                    onStart: { viewModel.proceedToLevelSelect() },
                    onPractice: { viewModel.startPractice() }
                )
            case .levelSelect(let levels, let points):
                LevelSelectView(points: points, levels: levels) { viewModel.chooseLevel($0.level) }
            case .playing(let state):
                ZStack {
                    playing(state)
                    if state.paused {
                        PauseOverlay { viewModel.togglePause() }
                    }
                }
                .animation(.easeInOut(duration: 0.2), value: state.paused)
            case .finished(let result):
                finished(result, GameFinishActions(
                    onLevels: { viewModel.backToLevelSelect() },
                    onDone: { dismiss() }
                ))
        }
    }
}
