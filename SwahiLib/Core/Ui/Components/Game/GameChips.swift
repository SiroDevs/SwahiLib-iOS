//
//  GameChips.swift
//  SwahiLib
//
//  Small pill-shaped badges used in the game bars.
//

import SwiftUI

struct StatusChip<Content: View>: View {
    let fill: Color
    let foreground: Color
    @ViewBuilder let content: () -> Content

    var body: some View {
        HStack(spacing: 4) {
            content()
        }
        .foregroundColor(foreground)
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .background(Capsule().fill(fill))
    }
}

// Shows the learner's total points and the points earned in this session.
struct PointsChip: View {
    let previousPoints: Int
    let livePoints: Int

    var body: some View {
        StatusChip(fill: GameColors.tertiaryContainer, foreground: GameColors.onSurface) {
            Image(systemName: "star.circle.fill")
            Text("\(previousPoints + livePoints)")
                .font(.subheadline.weight(.bold))
            if livePoints > 0 {
                Text("(+\(livePoints))")
                    .font(.caption2)
                    .opacity(0.8)
            }
        }
    }
}

enum TimeFormat {
    // Formats seconds as m:ss.
    static func minutesAndSeconds(_ totalSeconds: Int) -> String {
        let safe = max(totalSeconds, 0)
        return String(format: "%d:%02d", safe / 60, safe % 60)
    }
}
