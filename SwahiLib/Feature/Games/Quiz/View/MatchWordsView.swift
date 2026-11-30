//
//  MatchWordsView.swift
//  SwahiLib
//
//  Pairs each word with its meaning: tap a word, then tap the meaning that goes with it.
//

import SwiftUI

struct MatchWordsView: View {
    let question: QuizQuestion
    let answered: Bool
    let onSubmit: ([String: String]) -> Void

    @State private var connections: [String: String] = [:]
    @State private var selectedLeftId: String?

    private var connectedRightIds: Set<String> { Set(connections.values) }
    private var allConnected: Bool { connections.count == question.matchLeft.count }

    var body: some View {
        VStack(spacing: 12) {
            HStack(alignment: .top, spacing: 12) {
                column(options: question.matchLeft, isLeft: true)
                column(options: question.matchRight, isLeft: false)
            }
            Button { onSubmit(connections) } label: {
                GameButtonLabel(titleKey: "game.submit", systemImage: "checkmark")
            }
            .buttonStyle(GamePrimaryButtonStyle())
            .disabled(answered || !allConnected)

            if !connections.isEmpty && !answered {
                Button { connections = [:]; selectedLeftId = nil } label: {
                    GameButtonLabel(titleKey: "game.clear", systemImage: "delete.left.fill")
                }
                .buttonStyle(GameOutlineButtonStyle(tint: GameColors.error))
            }
        }
    }

    private func column(options: [QuizOption], isLeft: Bool) -> some View {
        VStack(spacing: 8) {
            ForEach(options) { option in
                QuizOptionButton(text: option.text, appearance: appearance(of: option, isLeft: isLeft)) {
                    tap(option, isLeft: isLeft)
                }
                .disabled(answered)
            }
        }
        .frame(maxWidth: .infinity)
    }

    private func appearance(of option: QuizOption, isLeft: Bool) -> QuizOptionButton.Appearance {
        let isConnected = isLeft ? connections[option.id] != nil : connectedRightIds.contains(option.id)
        if isLeft && selectedLeftId == option.id { return .correct }
        return isConnected ? .dimmed : .idle
    }

    private func tap(_ option: QuizOption, isLeft: Bool) {
        if isLeft {
            connections[option.id] = nil
            selectedLeftId = option.id
        } else if let leftId = selectedLeftId, !connectedRightIds.contains(option.id) {
            connections[leftId] = option.id
            selectedLeftId = nil
        }
    }
}
