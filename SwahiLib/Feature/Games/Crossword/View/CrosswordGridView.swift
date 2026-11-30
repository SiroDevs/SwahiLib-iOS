//
//  CrosswordGridView.swift
//  SwahiLib
//
//  Draws the crossword grid with numbered cells, typed letters and the focused word highlighted.
//

import SwiftUI

struct CrosswordGridView: View {
    let state: CrosswordPlaying
    let onTapCell: (GridPoint) -> Void

    var body: some View {
        GeometryReader { proxy in
            let cellSize = min(40, floor(proxy.size.width / CGFloat(max(state.puzzle.cols, 1))))
            let focusedCells = state.focusedEntry.map { state.cells(of: $0) } ?? []

            VStack(spacing: 2) {
                ForEach(0..<state.puzzle.rows, id: \.self) { row in
                    HStack(spacing: 2) {
                        ForEach(0..<state.puzzle.cols, id: \.self) { col in
                            cell(GridPoint(row: row, col: col), size: cellSize - 2, focusedCells: focusedCells)
                        }
                    }
                }
            }
            .frame(maxWidth: .infinity)
        }
        .frame(height: gridHeight)
    }

    private var gridHeight: CGFloat {
        CGFloat(state.puzzle.rows) * 40
    }

    @ViewBuilder
    private func cell(_ point: GridPoint, size: CGFloat, focusedCells: Set<GridPoint>) -> some View {
        if let cell = state.puzzle.cells[point] {
            let isFocused = focusedCells.contains(point)
            ZStack(alignment: .topLeading) {
                RoundedRectangle(cornerRadius: 4)
                    .fill(isFocused ? GameColors.primary.opacity(0.25) : GameColors.surface)
                RoundedRectangle(cornerRadius: 4)
                    .stroke(isFocused ? GameColors.primary : GameColors.border, lineWidth: isFocused ? 1.5 : GameStyle.borderWidth)
                if let number = cell.number {
                    Text("\(number)")
                        .font(.system(size: 8, weight: .semibold))
                        .foregroundColor(GameColors.mutedText)
                        .padding(.leading, 2)
                }
                Text(state.typedLetter(at: point).map { String($0) } ?? "")
                    .font(.system(size: size * 0.5, weight: .bold))
                    .foregroundColor(GameColors.onSurface)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            .frame(width: size, height: size)
            .onTapGesture { onTapCell(point) }
        } else {
            Color.clear.frame(width: size, height: size)
        }
    }
}
