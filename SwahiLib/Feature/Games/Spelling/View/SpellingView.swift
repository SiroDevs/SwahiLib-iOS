//
//  SpellingView.swift
//  SwahiLib
//
//  The Spelling game screen.
//

import SwiftUI

struct SpellingView: View {
    @StateObject private var viewModel: SpellingViewModel
    let challengeId: String?
    let activityId: String?
    let difficulty: Difficulty

    init(challengeId: String? = nil, activityId: String? = nil, difficulty: Difficulty = .beginner) {
        _viewModel = StateObject(wrappedValue: DiContainer.shared.resolve(GameViewModelFactory.self).makeSpelling())
        self.challengeId = challengeId
        self.activityId = activityId
        self.difficulty = difficulty
    }

    var body: some View {
        GameScreen(
            viewModel: viewModel,
            titleKey: "game.spelling.title",
            taglineKey: "game.spelling.tagline",
            instructionKeys: ["game.spelling.how1", "game.spelling.how2", "game.spelling.how3"],
            emptyMessageKey: "game.spelling.empty"
        ) { state in
            PlayingSpelling(state: state, viewModel: viewModel)
        } finished: { finished, actions in
            GameFinishedView(
                practice: finished.practice,
                headline: finished.result.isPerfect ? localized("game.spelling.perfect") : localized("game.finished"),
                statLines: [
                    localizedFormat("game.spelling.score", finished.result.fullyCorrectCount, finished.result.totalQuestions),
                    localizedFormat("game.spelling.credit", Int(finished.result.averageCredit * 100)),
                ],
                xpEarned: finished.result.xpEarned,
                level: finished.level,
                pointsEarned: finished.pointsEarned,
                leveledUp: finished.leveledUp,
                unlocked: finished.unlocked,
                soundPlayer: viewModel.soundPlayer,
                actions: actions
            ) {
                ForEach(Array(finished.reviewed.enumerated()), id: \.offset) { _, item in
                    GameReviewRow(
                        correct: item.round.fullyCorrect,
                        primaryText: item.question.answer,
                        secondaryText: item.question.clue,
                        tertiaryText: item.round.fullyCorrect ? nil : localizedFormat("game.youTyped", item.round.typed)
                    )
                }
            }
        }
        .task { viewModel.start(challengeId: challengeId, activityId: activityId, difficulty: difficulty) }
    }
}

private struct PlayingSpelling: View {
    let state: SpellingPlaying
    @ObservedObject var viewModel: SpellingViewModel
    @FocusState private var focused: Bool

    private var isExact: Bool {
        state.typed.trimmingCharacters(in: .whitespaces).caseInsensitiveCompare(state.question.answer) == .orderedSame
    }

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(spacing: 16) {
                    GameProgressLabel(text: localizedFormat("game.spelling.progress", state.questionIndex + 1, state.totalQuestions))
                    GameClueCard(titleKey: "game.spelling.clue", clue: state.question.clue)
                    Text(localizedFormat("game.spelling.letters", state.question.answer.count))
                        .font(.subheadline)
                        .foregroundColor(GameColors.mutedText)

                    TextField(localized("game.spelling.placeholder"), text: Binding(
                        get: { state.typed },
                        set: { viewModel.updateTyped($0) }
                    ))
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled(true)
                    .focused($focused)
                    .font(.title2.weight(.semibold))
                    .multilineTextAlignment(.center)
                    .disabled(state.locked)
                    .padding(14)
                    .background(RoundedRectangle(cornerRadius: GameStyle.cornerRadius).fill(GameColors.surface))
                    .overlay(
                        RoundedRectangle(cornerRadius: GameStyle.cornerRadius)
                            .stroke(GameColors.primary.opacity(0.6), lineWidth: 1)
                    )

                    Button { viewModel.useHint() } label: {
                        GameButtonLabel(titleKey: "game.hint", systemImage: "lightbulb.fill")
                    }
                    .buttonStyle(GameOutlineButtonStyle())
                    .disabled(state.locked)

                    if state.locked, let result = state.lastResult {
                        FeedbackBanner(
                            correct: isExact,
                            message: isExact ? localized("game.correct") : localizedFormat("game.answerIs", state.question.answer)
                        )
                        .accessibilityValue(Text("\(Int(result.partialCredit * 100))%"))
                    }
                }
                .padding(GameStyle.screenPadding)
            }
            GameBottomBar(
                remainingSeconds: state.secondsRemaining,
                totalSeconds: state.secondsTotal,
                paused: state.paused,
                actionTitle: state.locked ? "game.continue" : "game.submit",
                actionEnabled: state.locked || !state.typed.isEmpty,
                onTogglePause: { viewModel.togglePause() },
                onAction: { state.locked ? viewModel.continueToNext() : viewModel.submit() }
            )
        }
    }
}
