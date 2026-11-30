//
//  SudokuView.swift
//  SwahiLib
//
//  The word search (Sudoku) game screen.
//

import SwiftUI

struct SudokuView: View {
    @StateObject private var viewModel: SudokuViewModel
    let challengeId: String?
    let activityId: String?
    let difficulty: Difficulty

    init(challengeId: String? = nil, activityId: String? = nil, difficulty: Difficulty = .beginner, theme: SudokuTheme = .random) {
        let model = DiContainer.shared.resolve(GameViewModelFactory.self).makeSudoku()
        model.theme = theme
        _viewModel = StateObject(wrappedValue: model)
        self.challengeId = challengeId
        self.activityId = activityId
        self.difficulty = difficulty
    }

    var body: some View {
        GameScreen(
            viewModel: viewModel,
            titleKey: "game.sudoku.title",
            taglineKey: "game.sudoku.tagline",
            instructionKeys: ["game.sudoku.how1", "game.sudoku.how2", "game.sudoku.how3"],
            emptyMessageKey: "game.sudoku.empty"
        ) { state in
            PlayingSudoku(state: state, viewModel: viewModel)
        } finished: { finished, actions in
            GameFinishedView(
                practice: finished.practice,
                headline: finished.result.isPerfect ? localized("game.sudoku.perfect") : localized("game.finished"),
                statLines: [localizedFormat("game.sudoku.score", finished.result.foundWords, finished.result.totalWords)],
                xpEarned: finished.result.xpEarned,
                level: finished.level,
                pointsEarned: finished.pointsEarned,
                leveledUp: finished.leveledUp,
                unlocked: finished.unlocked,
                soundPlayer: viewModel.soundPlayer,
                actions: actions
            ) {
                ForEach(finished.words) { placed in
                    GameReviewRow(correct: placed.found, primaryText: placed.word, secondaryText: placed.clue)
                }
            }
        }
        .task { viewModel.start(challengeId: challengeId, activityId: activityId, difficulty: difficulty) }
    }
}

private struct PlayingSudoku: View {
    let state: SudokuPlaying
    @ObservedObject var viewModel: SudokuViewModel

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(spacing: 14) {
                    GameProgressLabel(text: localizedFormat(
                        "game.sudoku.found", state.words.filter { $0.found }.count, state.words.count
                    ))
                    grid
                    wordList
                    Button { viewModel.giveUp() } label: {
                        GameButtonLabel(titleKey: "game.sudoku.giveUp", systemImage: "flag.fill")
                    }
                    .buttonStyle(GameOutlineButtonStyle(tint: GameColors.error))
                }
                .padding(GameStyle.screenPadding)
            }
            GameBottomBar(
                remainingSeconds: state.secondsRemaining,
                totalSeconds: state.secondsTotal,
                paused: state.paused,
                actionTitle: "game.finish",
                actionEnabled: true,
                onTogglePause: { viewModel.togglePause() },
                onAction: { viewModel.giveUp() }
            )
        }
    }

    private var grid: some View {
        let size = state.puzzle.size
        let foundCells = state.foundCells
        return GeometryReader { proxy in
            let cellSize = floor(proxy.size.width / CGFloat(max(size, 1)))
            VStack(spacing: 0) {
                ForEach(0..<size, id: \.self) { row in
                    HStack(spacing: 0) {
                        ForEach(0..<size, id: \.self) { col in
                            let point = GridPoint(row: row, col: col)
                            Text(String(state.puzzle.grid[row][col]))
                                .font(.system(size: cellSize * 0.5, weight: .bold))
                                .foregroundColor(GameColors.onSurface)
                                .frame(width: cellSize, height: cellSize)
                                .background(background(for: point, foundCells: foundCells))
                                .contentShape(Rectangle())
                                .onTapGesture { viewModel.tapCell(row: row, col: col) }
                        }
                    }
                }
            }
        }
        .aspectRatio(1, contentMode: .fit)
        .gameCard(padding: 4)
    }

    private func background(for point: GridPoint, foundCells: Set<GridPoint>) -> Color {
        if point == state.selectionStart { return GameColors.warning.opacity(0.6) }
        if foundCells.contains(point) { return GameColors.success.opacity(0.35) }
        return Color.clear
    }

    private var wordList: some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 120), spacing: 8)], alignment: .leading, spacing: 8) {
            ForEach(state.words) { placed in
                VStack(alignment: .leading, spacing: 2) {
                    Text(placed.found ? placed.word : String(repeating: "•", count: placed.word.count))
                        .font(.subheadline.weight(.bold))
                        .strikethrough(placed.found)
                    Text(placed.clue)
                        .font(.caption2)
                        .foregroundColor(GameColors.mutedText)
                        .lineLimit(2)
                }
                .foregroundColor(placed.found ? GameColors.success : GameColors.onSurface)
                .frame(maxWidth: .infinity, alignment: .leading)
                .gameCard(padding: 8)
            }
        }
    }
}
