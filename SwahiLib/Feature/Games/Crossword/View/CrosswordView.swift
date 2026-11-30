//
//  CrosswordView.swift
//  SwahiLib
//
//  The Crossword game screen.
//

import SwiftUI

struct CrosswordView: View {
    @StateObject private var viewModel: CrosswordViewModel
    let challengeId: String?
    let activityId: String?
    let difficulty: Difficulty

    init(challengeId: String? = nil, activityId: String? = nil, difficulty: Difficulty = .beginner) {
        _viewModel = StateObject(wrappedValue: DiContainer.shared.resolve(GameViewModelFactory.self).makeCrossword())
        self.challengeId = challengeId
        self.activityId = activityId
        self.difficulty = difficulty
    }

    var body: some View {
        GameScreen(
            viewModel: viewModel,
            titleKey: "game.crossword.title",
            taglineKey: "game.crossword.tagline",
            instructionKeys: ["game.crossword.how1", "game.crossword.how2", "game.crossword.how3"],
            emptyMessageKey: "game.crossword.empty"
        ) { state in
            PlayingCrossword(state: state, viewModel: viewModel)
        } finished: { finished, actions in
            GameFinishedView(
                practice: finished.practice,
                headline: finished.result.isPerfect ? localized("game.crossword.perfect") : localized("game.finished"),
                statLines: [localizedFormat("game.crossword.score", finished.result.correctEntries, finished.result.totalEntries)],
                xpEarned: finished.result.xpEarned,
                level: finished.level,
                pointsEarned: finished.pointsEarned,
                leveledUp: finished.leveledUp,
                unlocked: finished.unlocked,
                soundPlayer: viewModel.soundPlayer,
                actions: actions
            ) {
                ForEach(finished.puzzle.entries) { entry in
                    let typed = finished.answers[entry.id] ?? ""
                    let correct = CrosswordScorer.checkEntry(entry, typed: typed)
                    GameReviewRow(
                        correct: correct,
                        primaryText: entry.answer,
                        secondaryText: entry.clue,
                        tertiaryText: correct || typed.isEmpty ? nil : localizedFormat("game.youTyped", typed)
                    )
                }
            }
        }
        .task { viewModel.start(challengeId: challengeId, activityId: activityId, difficulty: difficulty) }
    }
}

private struct PlayingCrossword: View {
    let state: CrosswordPlaying
    @ObservedObject var viewModel: CrosswordViewModel

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(spacing: 14) {
                    CrosswordGridView(state: state) { viewModel.focusEntry(at: $0) }
                    if let entry = state.focusedEntry {
                        answerField(entry)
                    }
                    clueList
                }
                .padding(GameStyle.screenPadding)
            }
            GameBottomBar(
                remainingSeconds: state.secondsRemaining,
                totalSeconds: state.secondsTotal,
                paused: state.paused,
                actionTitle: "game.submit",
                actionEnabled: true,
                onTogglePause: { viewModel.togglePause() },
                onAction: { viewModel.finishNow() }
            )
        }
    }

    private func answerField(_ entry: CrosswordEntry) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("\(entry.number). \(entry.clue)")
                .font(.subheadline.weight(.semibold))
                .foregroundColor(GameColors.onPrimaryContainer)
            TextField(
                localizedFormat("game.crossword.lettersPlaceholder", entry.answer.count),
                text: Binding(
                    get: { state.answers[entry.id] ?? "" },
                    set: { viewModel.updateAnswer(entryId: entry.id, text: $0) }
                )
            )
            .textInputAutocapitalization(.characters)
            .autocorrectionDisabled(true)
            .font(.title3.weight(.bold))
            .padding(12)
            .background(RoundedRectangle(cornerRadius: GameStyle.cornerRadius).fill(GameColors.surface))
            .overlay(
                RoundedRectangle(cornerRadius: GameStyle.cornerRadius)
                    .stroke(GameColors.primary.opacity(0.6), lineWidth: 1)
            )
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .gameCard(fill: AnyShapeStyle(GameStyle.softGradient(GameColors.primary)))
    }

    private var clueList: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(localized("game.crossword.clues"))
                .font(.headline)
                .foregroundColor(GameColors.onSurface)
            ForEach(state.puzzle.entries.sorted { $0.number < $1.number }) { entry in
                Button { viewModel.focusEntry(entry.id) } label: {
                    HStack(alignment: .top, spacing: 8) {
                        Text("\(entry.number)").font(.subheadline.weight(.bold)).frame(minWidth: 22, alignment: .leading)
                        Text(entry.clue).font(.subheadline).multilineTextAlignment(.leading)
                        Spacer(minLength: 0)
                        Text(String(entry.answer.count)).font(.caption).foregroundColor(GameColors.mutedText)
                    }
                    .foregroundColor(entry.id == state.focusedEntryId ? GameColors.primary : GameColors.onSurface)
                    .padding(.vertical, 4)
                }
                .buttonStyle(.plain)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
