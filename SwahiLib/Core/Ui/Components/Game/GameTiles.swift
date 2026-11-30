//
//  GameTiles.swift
//  SwahiLib
//
//  Building blocks shared by the letter and word games: tiles, answer slots, clue and feedback cards.
//

import SwiftUI

struct LetterTile: View {
    let letter: String
    var isUsed = false
    var isHighlighted = false
    var minWidth: CGFloat = 46
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(letter)
                .font(.title3.weight(.bold))
                .foregroundColor(isUsed ? GameColors.mutedText : GameColors.onSurface)
                .frame(minWidth: minWidth, minHeight: 46)
                .padding(.horizontal, letter.count > 1 ? 10 : 0)
                .background(
                    RoundedRectangle(cornerRadius: GameStyle.cornerRadius)
                        .fill(fill)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: GameStyle.cornerRadius)
                        .stroke(GameColors.border.opacity(0.7), lineWidth: GameStyle.borderWidth)
                )
                .shadow(color: Color.black.opacity(isUsed ? 0 : 0.1), radius: 3, x: 0, y: 2)
        }
        .buttonStyle(.plain)
        .disabled(isUsed)
    }

    private var fill: AnyShapeStyle {
        if isUsed { return AnyShapeStyle(GameColors.border.opacity(0.25)) }
        if isHighlighted { return AnyShapeStyle(GameStyle.brandGradient.opacity(0.35)) }
        return AnyShapeStyle(GameColors.surface)
    }
}

enum AnswerState {
    case neutral
    case correct
    case wrong
}

// A row of boxes showing the letters picked so far for an answer of a known length.
struct AnswerSlotsView: View {
    let slotCount: Int
    let letters: [Character]
    var state: AnswerState = .neutral

    private var tint: Color {
        switch state {
            case .neutral: return GameColors.primary
            case .correct: return GameColors.success
            case .wrong: return GameColors.error
        }
    }

    var body: some View {
        HStack(spacing: 6) {
            ForEach(0..<max(slotCount, letters.count), id: \.self) { index in
                Text(index < letters.count ? String(letters[index]) : "")
                    .font(.title3.weight(.bold))
                    .foregroundColor(GameColors.onSurface)
                    .frame(width: 36, height: 44)
                    .background(RoundedRectangle(cornerRadius: GameStyle.cornerRadius).fill(tint.opacity(0.12)))
                    .overlay(
                        RoundedRectangle(cornerRadius: GameStyle.cornerRadius)
                            .stroke(tint.opacity(0.6), lineWidth: 1)
                    )
            }
        }
    }
}

struct GameClueCard: View {
    let titleKey: String
    let clue: String

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(localized(titleKey))
                .font(.caption.weight(.semibold))
                .foregroundColor(GameColors.mutedText)
            Text(clue)
                .font(.title3.weight(.medium))
                .foregroundColor(GameColors.onPrimaryContainer)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .gameCard(fill: AnyShapeStyle(GameStyle.softGradient(GameColors.primary)))
    }
}

struct FeedbackBanner: View {
    let correct: Bool
    let message: String

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: correct ? "checkmark.circle.fill" : "xmark.circle.fill")
            Text(message)
                .font(.subheadline.weight(.semibold))
                .multilineTextAlignment(.leading)
            Spacer(minLength: 0)
        }
        .foregroundColor(correct ? GameColors.success : GameColors.error)
        .frame(maxWidth: .infinity, alignment: .leading)
        .gameCard(
            fill: AnyShapeStyle(GameStyle.softGradient(correct ? GameColors.success : GameColors.error)),
            padding: 12
        )
    }
}

struct GameProgressLabel: View {
    let text: String

    var body: some View {
        Text(text)
            .font(.subheadline.weight(.semibold))
            .foregroundColor(GameColors.mutedText)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}
