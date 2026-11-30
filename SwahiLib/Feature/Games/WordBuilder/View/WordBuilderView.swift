//
//  WordBuilderView.swift
//  SwahiLib
//
//  The Word Builder game screen.
//

import SwiftUI

struct WordBuilderView: View {
    @StateObject private var viewModel: WordBuilderViewModel
    let challengeId: String?
    let activityId: String?
    let difficulty: Difficulty

    init(challengeId: String? = nil, activityId: String? = nil, difficulty: Difficulty = .beginner) {
        _viewModel = StateObject(wrappedValue: DiContainer.shared.resolve(GameViewModelFactory.self).makeWordBuilder())
        self.challengeId = challengeId
        self.activityId = activityId
        self.difficulty = difficulty
    }

    var body: some View {
        GameScreen(
            viewModel: viewModel,
            titleKey: "game.wordBuilder.title",
            taglineKey: "game.wordBuilder.tagline",
            instructionKeys: ["game.wordBuilder.how1", "game.wordBuilder.how2", "game.wordBuilder.how3"],
            emptyMessageKey: "game.wordBuilder.empty"
        ) { state in
            PlayingWordBuilder(state: state, viewModel: viewModel)
        } finished: { finished, actions in
            WordBuilderFinishedView(finished: finished, soundPlayer: viewModel.soundPlayer, actions: actions)
        }
        .task { viewModel.start(challengeId: challengeId, activityId: activityId, difficulty: difficulty) }
    }
}

private struct WordBuilderFinishedView: View {
    let finished: WordBuilderFinished
    let soundPlayer: GameSoundPlayer
    let actions: GameFinishActions

    var body: some View {
        GameFinishedView(
            practice: finished.practice,
            headline: finished.result.isPerfect ? localized("game.wordBuilder.perfect") : localized("game.finished"),
            statLines: [localizedFormat("game.wordBuilder.score", finished.result.correctWords, finished.result.totalWords)],
            xpEarned: finished.result.xpEarned,
            level: finished.level,
            pointsEarned: finished.pointsEarned,
            leveledUp: finished.leveledUp,
            unlocked: finished.unlocked,
            soundPlayer: soundPlayer,
            actions: actions
        ) {
            ForEach(Array(finished.rounds.enumerated()), id: \.offset) { _, round in
                GameReviewRow(
                    correct: round.result.correct,
                    primaryText: round.word.answer,
                    secondaryText: round.word.hint,
                    tertiaryText: round.result.hintsUsed > 0 ? localizedFormat("game.hintsUsed", round.result.hintsUsed) : nil
                )
            }
        }
    }
}
