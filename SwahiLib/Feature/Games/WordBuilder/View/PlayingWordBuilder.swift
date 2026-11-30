//
//  PlayingWordBuilder.swift
//  SwahiLib
//
//  The play area of Word Builder: clue, answer slots, letter tiles and the bottom bar.
//

import SwiftUI

struct PlayingWordBuilder: View {
    let state: WordBuilderPlaying
    @ObservedObject var viewModel: WordBuilderViewModel

    private var isCorrect: Bool {
        state.assembled.caseInsensitiveCompare(state.word.answer) == .orderedSame
    }

    private var answerState: AnswerState {
        guard state.locked else { return .neutral }
        return isCorrect ? .correct : .wrong
    }

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(spacing: 16) {
                    GameProgressLabel(text: localizedFormat("game.wordBuilder.progress", state.roundIndex + 1, state.totalRounds))
                    GameClueCard(titleKey: "game.wordBuilder.clue", clue: state.word.hint)
                    AnswerSlotsView(slotCount: state.word.answer.count, letters: state.assembledLetters, state: answerState)
                        .frame(maxWidth: .infinity)
                    tiles
                    actionRow
                    if state.locked {
                        FeedbackBanner(
                            correct: isCorrect,
                            message: isCorrect ? localized("game.correct") : localizedFormat("game.answerIs", state.word.answer)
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
                actionEnabled: state.locked || !state.pickedIndices.isEmpty,
                onTogglePause: { viewModel.togglePause() },
                onAction: { state.locked ? viewModel.continueToNext() : viewModel.submit() }
            )
        }
    }

    private var tiles: some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 50), spacing: 8)], spacing: 8) {
            ForEach(Array(state.word.scrambledLetters.enumerated()), id: \.offset) { index, letter in
                LetterTile(letter: String(letter).uppercased(), isUsed: state.pickedIndices.contains(index)) {
                    viewModel.pickLetter(index)
                }
            }
        }
    }

    private var actionRow: some View {
        HStack(spacing: 12) {
            Button { viewModel.useHint() } label: {
                GameButtonLabel(titleKey: "game.hint", systemImage: "lightbulb.fill")
            }
            .buttonStyle(GameOutlineButtonStyle())
            Button { viewModel.clearPicks() } label: {
                GameButtonLabel(titleKey: "game.clear", systemImage: "delete.left.fill")
            }
            .buttonStyle(GameOutlineButtonStyle(tint: GameColors.error))
        }
        .disabled(state.locked)
        .opacity(state.locked ? 0.5 : 1)
    }
}
