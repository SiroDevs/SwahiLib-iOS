//
//  SentenceBuilderView.swift
//  SwahiLib
//
//  The Sentence Builder game screen.
//

import SwiftUI

struct SentenceBuilderView: View {
    @StateObject private var viewModel: SentenceBuilderViewModel
    let challengeId: String?
    let activityId: String?
    let difficulty: Difficulty

    init(challengeId: String? = nil, activityId: String? = nil, difficulty: Difficulty = .beginner) {
        _viewModel = StateObject(wrappedValue: DiContainer.shared.resolve(GameViewModelFactory.self).makeSentenceBuilder())
        self.challengeId = challengeId
        self.activityId = activityId
        self.difficulty = difficulty
    }

    var body: some View {
        GameScreen(
            viewModel: viewModel,
            titleKey: "game.sentenceBuilder.title",
            taglineKey: "game.sentenceBuilder.tagline",
            instructionKeys: ["game.sentenceBuilder.how1", "game.sentenceBuilder.how2", "game.sentenceBuilder.how3"],
            emptyMessageKey: "game.sentenceBuilder.empty"
        ) { state in
            PlayingSentenceBuilder(state: state, viewModel: viewModel)
        } finished: { finished, actions in
            GameFinishedView(
                practice: finished.practice,
                headline: finished.result.isPerfect ? localized("game.sentenceBuilder.perfect") : localized("game.finished"),
                statLines: [localizedFormat("game.sentenceBuilder.score", finished.result.correctAnswers, finished.result.totalQuestions)],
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
                        correct: item.answer.correct,
                        primaryText: item.question.correctSentence,
                        secondaryText: item.question.explanation,
                        tertiaryText: item.answer.correct ? nil : localizedFormat("game.yourAnswer", item.answer.submitted.joined(separator: " "))
                    )
                }
            }
        }
        .task { viewModel.start(challengeId: challengeId, activityId: activityId, difficulty: difficulty) }
    }
}

private struct PlayingSentenceBuilder: View {
    let state: SentenceBuilderPlaying
    @ObservedObject var viewModel: SentenceBuilderViewModel

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(spacing: 16) {
                    GameProgressLabel(text: localizedFormat("game.sentenceBuilder.progress", state.questionIndex + 1, state.totalQuestions))
                    GameClueCard(titleKey: "game.sentenceBuilder.meaning", clue: state.question.explanation)
                    placedArea
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 70), spacing: 8)], spacing: 8) {
                        ForEach(Array(state.question.shuffledWords.enumerated()), id: \.offset) { index, word in
                            LetterTile(letter: word, isUsed: state.placedIndices.contains(index), minWidth: 60) {
                                viewModel.placeWord(index)
                            }
                        }
                    }
                    Button { viewModel.clearWords() } label: {
                        GameButtonLabel(titleKey: "game.clear", systemImage: "delete.left.fill")
                    }
                    .buttonStyle(GameOutlineButtonStyle(tint: GameColors.error))
                    .disabled(state.locked)
                    if state.locked {
                        FeedbackBanner(
                            correct: state.lastCorrect,
                            message: state.lastCorrect ? localized("game.correct") : localizedFormat("game.answerIs", state.question.correctSentence)
                        )
                    }
                }
                .padding(GameStyle.screenPadding)
            }
            GameBottomBar(
                remainingSeconds: state.secondsRemaining,
                totalSeconds: state.secondsTotal,
                paused: state.paused,
                actionTitle: state.locked ? "game.continue" : "game.submit",
                actionEnabled: state.locked || !state.placedIndices.isEmpty,
                onTogglePause: { viewModel.togglePause() },
                onAction: { state.locked ? viewModel.continueToNext() : viewModel.submit() }
            )
        }
    }

    private var placedArea: some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 70), spacing: 8)], spacing: 8) {
            ForEach(Array(state.placedWords.enumerated()), id: \.offset) { position, word in
                LetterTile(letter: word, isHighlighted: true, minWidth: 60) { viewModel.removeWord(at: position) }
            }
        }
        .frame(maxWidth: .infinity, minHeight: 64, alignment: .topLeading)
        .gameCard(fill: AnyShapeStyle(GameColors.primaryContainer.opacity(0.5)), padding: 10)
    }
}
