//
//  HangmanView.swift
//  SwahiLib
//
//  The Hangman game screen.
//

import SwiftUI

struct HangmanView: View {
    @StateObject private var viewModel: HangmanViewModel
    let challengeId: String?
    let activityId: String?
    let difficulty: Difficulty

    init(challengeId: String? = nil, activityId: String? = nil, difficulty: Difficulty = .beginner) {
        _viewModel = StateObject(wrappedValue: DiContainer.shared.resolve(GameViewModelFactory.self).makeHangman())
        self.challengeId = challengeId
        self.activityId = activityId
        self.difficulty = difficulty
    }

    var body: some View {
        GameScreen(
            viewModel: viewModel,
            titleKey: "game.hangman.title",
            taglineKey: "game.hangman.tagline",
            instructionKeys: ["game.hangman.how1", "game.hangman.how2", "game.hangman.how3"],
            emptyMessageKey: "game.hangman.empty"
        ) { state in
            PlayingHangman(state: state, viewModel: viewModel)
        } finished: { finished, actions in
            GameFinishedView(
                practice: finished.practice,
                headline: finished.result.isPerfect ? localized("game.hangman.perfect") : localized("game.finished"),
                statLines: [localizedFormat("game.hangman.score", finished.result.wonWords, finished.result.totalWords)],
                xpEarned: finished.result.xpEarned,
                level: finished.level,
                pointsEarned: finished.pointsEarned,
                leveledUp: finished.leveledUp,
                unlocked: finished.unlocked,
                soundPlayer: viewModel.soundPlayer,
                actions: actions
            ) {
                ForEach(Array(finished.rounds.enumerated()), id: \.offset) { _, round in
                    GameReviewRow(correct: round.isWon, primaryText: round.answer, secondaryText: round.hint)
                }
            }
        }
        .task { viewModel.start(challengeId: challengeId, activityId: activityId, difficulty: difficulty) }
    }
}

private struct PlayingHangman: View {
    let state: HangmanPlaying
    @ObservedObject var viewModel: HangmanViewModel

    private let rows: [[Character]] = [
        Array("ABCDEFGHI"), Array("JKLMNOPQR"), Array("STUVWXYZ"),
    ]

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(spacing: 14) {
                    GameProgressLabel(text: localizedFormat("game.hangman.progress", state.roundIndex + 1, state.totalRounds))
                    HangmanFigure(wrongGuesses: state.round.wrongGuesses)
                        .frame(height: 170)
                    GameClueCard(titleKey: "game.hangman.clue", clue: state.round.hint)
                    wordDisplay
                    keyboard
                    if state.locked {
                        FeedbackBanner(
                            correct: state.round.isWon,
                            message: state.round.isWon ? localized("game.correct") : localizedFormat("game.answerIs", state.round.answer)
                        )
                    }
                }
                .padding(GameStyle.screenPadding)
            }
            GameBottomBar(
                remainingSeconds: state.secondsRemaining,
                totalSeconds: state.secondsTotal,
                paused: state.paused,
                actionTitle: "game.continue",
                actionEnabled: state.locked,
                onTogglePause: { viewModel.togglePause() },
                onAction: { viewModel.continueToNext() }
            )
        }
    }

    private var wordDisplay: some View {
        HStack(spacing: 6) {
            ForEach(Array(state.round.displayCharacters.enumerated()), id: \.offset) { _, character in
                Text(character)
                    .font(.title.weight(.bold))
                    .foregroundColor(GameColors.onSurface)
                    .frame(minWidth: 26)
                    .overlay(alignment: .bottom) {
                        Rectangle().fill(GameColors.primary).frame(height: 2)
                    }
            }
        }
    }

    private var keyboard: some View {
        VStack(spacing: 8) {
            ForEach(rows, id: \.self) { row in
                HStack(spacing: 6) {
                    ForEach(row, id: \.self) { letter in
                        LetterTile(
                            letter: String(letter),
                            isUsed: state.round.guessedLetters.contains(letter) || state.locked,
                            minWidth: 30
                        ) { viewModel.guessLetter(letter) }
                    }
                }
            }
        }
    }
}
