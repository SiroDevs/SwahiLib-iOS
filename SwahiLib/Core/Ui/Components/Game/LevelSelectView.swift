//
//  LevelSelectView.swift
//  SwahiLib
//
//  A horizontal carousel of the five levels; locked levels play a sound instead of opening.
//

import SwiftUI

struct LevelSelectView: View {
    let points: Int
    let levels: [GameLevelUiModel]
    let onLevelTap: (GameLevelUiModel) -> Void

    var body: some View {
        VStack(spacing: 6) {
            Text(localized("game.chooseLevel"))
                .font(.title2.weight(.bold))
                .foregroundColor(GameColors.onSurface)
            Text(localizedFormat("game.totalPoints", points))
                .font(.subheadline)
                .foregroundColor(GameColors.mutedText)
                .padding(.bottom, 20)

            ScrollViewReader { proxy in
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 14) {
                        ForEach(levels) { model in
                            LevelCard(model: model) { onLevelTap(model) }
                                .id(model.level)
                        }
                    }
                    .padding(.horizontal, 24)
                    .padding(.vertical, 12)
                }
                .onAppear {
                    if let current = levels.first(where: { $0.isCurrent }) {
                        proxy.scrollTo(current.level, anchor: .center)
                    }
                }
            }
            Spacer()
        }
        .padding(.top, 24)
    }
}

private struct LevelCard: View {
    let model: GameLevelUiModel
    let onTap: () -> Void

    private var fill: AnyShapeStyle {
        if !model.unlocked { return AnyShapeStyle(GameColors.border.opacity(0.35)) }
        if model.isCurrent { return AnyShapeStyle(GameStyle.brandGradient) }
        return AnyShapeStyle(GameStyle.softGradient(GameColors.primary))
    }

    private var textColor: Color {
        model.isCurrent && model.unlocked ? .white : GameColors.onSurface
    }

    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 8) {
                Text(localized("game.level"))
                    .font(.caption.weight(.semibold))
                Text("\(model.level)")
                    .font(.system(size: 40, weight: .heavy))
                if model.unlocked {
                    Label("\(model.bannerPoints)", systemImage: "star.fill")
                        .font(.subheadline.weight(.semibold))
                } else {
                    Label(localized("game.locked"), systemImage: "lock.fill")
                        .font(.caption)
                }
            }
            .foregroundColor(textColor)
            .frame(width: 132, height: 150)
            .background(RoundedRectangle(cornerRadius: GameStyle.cornerRadius).fill(fill))
            .overlay(
                RoundedRectangle(cornerRadius: GameStyle.cornerRadius)
                    .stroke(GameColors.border.opacity(0.6), lineWidth: GameStyle.borderWidth)
            )
            .shadow(color: Color.black.opacity(model.isCurrent ? 0.18 : 0.06), radius: model.isCurrent ? 10 : 4, x: 0, y: 3)
            .scaleEffect(model.isCurrent ? 1 : 0.92)
        }
        .buttonStyle(.plain)
    }
}
