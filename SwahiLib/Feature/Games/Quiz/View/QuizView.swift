//
//  QuizView.swift
//  SwahiLib
//
//  The Quiz game screen (vocabulary and proverb quizzes).
//

import SwiftUI

struct QuizView: View {
    @StateObject private var viewModel: QuizViewModel
    let challengeId: String?
    let activityId: String?
    let difficulty: Difficulty
    let questionCount: Int
    let source: QuizContentSource

    @Environment(\.dismiss) private var dismiss
    @State private var showRestartConfirm = false
    @State private var showExitConfirm = false

    init(
        challengeId: String? = nil,
        activityId: String? = nil,
        difficulty: Difficulty = .beginner,
        questionCount: Int = 10,
        source: QuizContentSource = .words
    ) {
        _viewModel = StateObject(wrappedValue: DiContainer.shared.resolve(GameViewModelFactory.self).makeQuiz())
        self.challengeId = challengeId
        self.activityId = activityId
        self.difficulty = difficulty
        self.questionCount = questionCount
        self.source = source
    }

    private var titleKey: String {
        source == .proverbs ? "quiz.title.proverb" : "game.quiz.title"
    }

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
        .task {
            viewModel.start(
                challengeId: challengeId, activityId: activityId,
                difficulty: difficulty, questionCount: questionCount, source: source
            )
        }
    }

    @ViewBuilder
    private var topBar: some View {
        if case .playing(let state) = viewModel.phase {
            GameTopBar(
                titleKey: titleKey,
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
                Text(localized("game.quiz.empty"))
                    .foregroundColor(GameColors.mutedText)
                    .multilineTextAlignment(.center)
                    .padding(32)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            case .setup(let setup):
                QuizSetupView(setup: setup, viewModel: viewModel)
            case .playing(let state):
                ZStack {
                    QuizPlayingView(state: state, viewModel: viewModel)
                    if state.paused { PauseOverlay { viewModel.togglePause() } }
                }
            case .finished(let finished):
                QuizFinishedView(finished: finished, soundPlayer: viewModel.soundPlayer, onDone: { dismiss() })
        }
    }
}

private struct QuizFinishedView: View {
    let finished: QuizFinished
    let soundPlayer: GameSoundPlayer
    let onDone: () -> Void

    var body: some View {
        GameFinishedView(
            practice: finished.practice,
            headline: finished.result.isPerfect ? localized("game.quiz.perfect") : localized("game.finished"),
            statLines: [
                localizedFormat("game.quiz.score", finished.result.correctAnswers, finished.result.totalQuestions),
                localizedFormat("game.quiz.accuracy", Int(finished.result.accuracy * 100)),
            ],
            xpEarned: finished.result.xpEarned,
            level: nil,
            pointsEarned: finished.pointsEarned,
            unlocked: finished.unlocked,
            soundPlayer: soundPlayer,
            actions: GameFinishActions(onLevels: onDone, onDone: onDone)
        ) {
            ForEach(Array(finished.quizSet.questions.enumerated()), id: \.offset) { index, question in
                let answer = index < finished.answers.count ? finished.answers[index] : nil
                GameReviewRow(
                    correct: answer?.correct ?? false,
                    primaryText: question.prompt,
                    secondaryText: question.explanation
                )
            }
        }
    }
}

private struct QuizSetupView: View {
    let setup: QuizSetup
    @ObservedObject var viewModel: QuizViewModel

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Text(localizedFormat("game.totalPoints", setup.previousPoints))
                    .font(.subheadline)
                    .foregroundColor(GameColors.mutedText)

                VStack(alignment: .leading, spacing: 10) {
                    Text(localized("game.quiz.difficulty")).font(.headline)
                    HStack(spacing: 8) {
                        ForEach(Difficulty.allCases, id: \.self) { option in
                            Button { viewModel.updateSetupDifficulty(option) } label: {
                                Text(localized("difficulty.\(option.rawValue.lowercased())"))
                            }
                            .buttonStyle(difficultyStyle(selected: option == setup.difficulty))
                        }
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .gameCard()

                HStack {
                    Text(localized("game.quiz.questionCount")).font(.headline)
                    Spacer()
                    stepButton("minus") { viewModel.updateSetupCount(by: -1) }
                    Text("\(setup.questionCount)").font(.title3.weight(.bold)).frame(minWidth: 36)
                    stepButton("plus") { viewModel.updateSetupCount(by: 1) }
                }
                .gameCard()

                Button { viewModel.confirmSetup(practice: false) } label: {
                    GameButtonLabel(titleKey: "game.start", systemImage: "play.fill")
                }
                .buttonStyle(GamePrimaryButtonStyle())

                Button { viewModel.confirmSetup(practice: true) } label: {
                    GameButtonLabel(titleKey: "game.practice", systemImage: "graduationcap.fill")
                }
                .buttonStyle(GameOutlineButtonStyle())

                Text(localized("game.practiceNote"))
                    .font(.caption)
                    .foregroundColor(GameColors.mutedText)
            }
            .foregroundColor(GameColors.onSurface)
            .padding(GameStyle.screenPadding)
        }
    }

    private func difficultyStyle(selected: Bool) -> some PrimitiveButtonStyle {
        SelectableChipStyle(selected: selected)
    }

    private func stepButton(_ systemImage: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: systemImage)
                .foregroundColor(GameColors.primary)
                .frame(width: 36, height: 36)
                .background(RoundedRectangle(cornerRadius: GameStyle.cornerRadius).fill(GameColors.secondaryContainer))
        }
    }
}

private struct SelectableChipStyle: PrimitiveButtonStyle {
    let selected: Bool

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.subheadline.weight(.semibold))
            .foregroundColor(selected ? .white : GameColors.onSurface)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 10)
            .background(
                RoundedRectangle(cornerRadius: GameStyle.cornerRadius)
                    .fill(selected ? AnyShapeStyle(GameStyle.brandGradient) : AnyShapeStyle(GameColors.secondaryContainer))
            )
            .onTapGesture { configuration.trigger() }
    }
}
