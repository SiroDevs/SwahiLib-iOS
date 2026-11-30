//
//  QuizPlayingView.swift
//  SwahiLib
//
//  The question area of the Quiz: choices, true/false, typed answers and word matching.
//

import SwiftUI

struct QuizPlayingView: View {
    let state: QuizPlaying
    @ObservedObject var viewModel: QuizViewModel

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(spacing: 16) {
                    GameProgressLabel(text: localizedFormat("game.quiz.progress", state.index + 1, state.quizSet.questions.count))
                    Text(state.question.prompt)
                        .font(.title3.weight(.semibold))
                        .foregroundColor(GameColors.onPrimaryContainer)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .gameCard(fill: AnyShapeStyle(GameStyle.softGradient(GameColors.primary)))
                    answerArea
                        .id(state.question.id)
                    if let answer = state.lastAnswer {
                        FeedbackBanner(correct: answer.correct, message: state.question.explanation)
                    }
                }
                .padding(GameStyle.screenPadding)
            }
            GameBottomBar(
                remainingSeconds: state.secondsRemaining,
                totalSeconds: state.secondsTotal,
                paused: state.paused,
                actionTitle: "game.continue",
                actionEnabled: state.answered,
                onTogglePause: { viewModel.togglePause() },
                onAction: { viewModel.continueToNext() }
            )
        }
    }

    @ViewBuilder
    private var answerArea: some View {
        switch state.question.format {
            case .multipleChoice, .trueFalse:
                VStack(spacing: 10) {
                    ForEach(state.question.options) { option in
                        QuizOptionButton(text: option.text, appearance: appearance(of: option)) {
                            viewModel.submitChoice(option.id)
                        }
                        .disabled(state.answered)
                    }
                }
            case .fillInBlank:
                TypedAnswerView(answered: state.answered) { viewModel.submitTyped($0) }
            case .matchWords:
                MatchWordsView(question: state.question, answered: state.answered) { viewModel.submitMatches($0) }
        }
    }

    private func appearance(of option: QuizOption) -> QuizOptionButton.Appearance {
        guard let answer = state.lastAnswer else { return .idle }
        if state.question.correctOptionIds.contains(option.id) { return .correct }
        return answer.selectedOptionIds.contains(option.id) ? .wrong : .dimmed
    }
}

struct QuizOptionButton: View {
    enum Appearance {
        case idle, correct, wrong, dimmed
    }

    let text: String
    let appearance: Appearance
    let action: () -> Void

    private var fill: AnyShapeStyle {
        switch appearance {
            case .idle: return AnyShapeStyle(GameColors.surface)
            case .correct: return AnyShapeStyle(GameStyle.softGradient(GameColors.success))
            case .wrong: return AnyShapeStyle(GameStyle.softGradient(GameColors.error))
            case .dimmed: return AnyShapeStyle(GameColors.border.opacity(0.2))
        }
    }

    var body: some View {
        Button(action: action) {
            HStack {
                Text(text)
                    .font(.body.weight(.medium))
                    .foregroundColor(appearance == .dimmed ? GameColors.mutedText : GameColors.onSurface)
                    .multilineTextAlignment(.leading)
                Spacer(minLength: 0)
                if appearance == .correct { Image(systemName: "checkmark.circle.fill").foregroundColor(GameColors.success) }
                if appearance == .wrong { Image(systemName: "xmark.circle.fill").foregroundColor(GameColors.error) }
            }
            .gameCard(fill: fill, padding: 14)
        }
        .buttonStyle(.plain)
    }
}

private struct TypedAnswerView: View {
    let answered: Bool
    let onSubmit: (String) -> Void
    @State private var typed = ""

    var body: some View {
        VStack(spacing: 12) {
            TextField(localized("game.quiz.typePlaceholder"), text: $typed)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled(true)
                .font(.title3.weight(.semibold))
                .multilineTextAlignment(.center)
                .disabled(answered)
                .padding(14)
                .background(RoundedRectangle(cornerRadius: GameStyle.cornerRadius).fill(GameColors.surface))
                .overlay(
                    RoundedRectangle(cornerRadius: GameStyle.cornerRadius)
                        .stroke(GameColors.primary.opacity(0.6), lineWidth: 1)
                )
            Button { onSubmit(typed) } label: {
                GameButtonLabel(titleKey: "game.submit", systemImage: "checkmark")
            }
            .buttonStyle(GamePrimaryButtonStyle())
            .disabled(answered || typed.trimmingCharacters(in: .whitespaces).isEmpty)
        }
    }
}
