//
//  CelebrationOverlay.swift
//  SwahiLib
//
//  Colorful shapes that float up the screen when a game is finished. Tap to dismiss.
//

import SwiftUI

private struct FloatingShape: Identifiable {
    let id = UUID()
    let horizontalFraction: CGFloat
    let size: CGFloat
    let color: Color
    let secondsToCross: Double
    let delay: Double
    let wobble: CGFloat
    let isBubble: Bool
}

struct CelebrationOverlay: View {
    let soundPlayer: GameSoundPlayer
    let onDismiss: () -> Void

    private static let palette: [Color] = [
        Color(red: 1.00, green: 0.44, blue: 0.57),
        Color(red: 1.00, green: 0.78, blue: 0.37),
        Color(red: 0.52, green: 0.37, blue: 0.76),
        Color(red: 0.00, green: 0.76, blue: 0.66),
        Color(red: 0.30, green: 0.54, blue: 0.94),
        Color(red: 1.00, green: 0.59, blue: 0.44),
    ]

    @State private var shapes: [FloatingShape] = (0..<18).map { _ in
        FloatingShape(
            horizontalFraction: .random(in: 0...1),
            size: .random(in: 18...44),
            color: CelebrationOverlay.palette.randomElement() ?? .pink,
            secondsToCross: .random(in: 3.5...6),
            delay: .random(in: 0...1.5),
            wobble: .random(in: 20...60),
            isBubble: Bool.random()
        )
    }
    @State private var startDate = Date()

    var body: some View {
        TimelineView(.animation) { timeline in
            GeometryReader { proxy in
                ZStack {
                    ForEach(shapes) { shape in
                        shapeView(shape)
                            .position(position(of: shape, in: proxy.size, at: timeline.date))
                    }
                }
            }
        }
        .contentShape(Rectangle())
        .onTapGesture(perform: onDismiss)
        .onAppear { soundPlayer.play(.cheer) }
        .transition(.opacity)
    }

    @ViewBuilder
    private func shapeView(_ shape: FloatingShape) -> some View {
        if shape.isBubble {
            Circle().fill(shape.color.opacity(0.55)).frame(width: shape.size, height: shape.size)
        } else {
            Image(systemName: "star.fill")
                .font(.system(size: shape.size))
                .foregroundColor(shape.color.opacity(0.8))
        }
    }

    private func position(of shape: FloatingShape, in size: CGSize, at date: Date) -> CGPoint {
        let elapsed = date.timeIntervalSince(startDate) - shape.delay
        let cycle = (elapsed / shape.secondsToCross).truncatingRemainder(dividingBy: 1)
        let progress = cycle < 0 ? cycle + 1 : cycle
        let wobbleX = CGFloat(sin(progress * 2 * .pi)) * shape.wobble
        return CGPoint(x: shape.horizontalFraction * size.width + wobbleX, y: size.height * (1 - CGFloat(progress)))
    }
}
