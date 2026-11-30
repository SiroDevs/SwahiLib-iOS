//
//  HangmanFigure.swift
//  SwahiLib
//
//  The gallows and the figure that is drawn one part at a time for each wrong guess.
//

import SwiftUI

struct HangmanFigure: View {
    let wrongGuesses: Int

    var body: some View {
        Canvas { context, size in
            let width = size.width
            let height = size.height
            let style = StrokeStyle(lineWidth: 4, lineCap: .round, lineJoin: .round)
            let gallowsColor = GameColors.mutedText
            let figureColor = GameColors.error

            var gallows = Path()
            gallows.move(to: CGPoint(x: width * 0.15, y: height * 0.95))
            gallows.addLine(to: CGPoint(x: width * 0.85, y: height * 0.95))
            gallows.move(to: CGPoint(x: width * 0.3, y: height * 0.95))
            gallows.addLine(to: CGPoint(x: width * 0.3, y: height * 0.05))
            gallows.addLine(to: CGPoint(x: width * 0.65, y: height * 0.05))
            gallows.addLine(to: CGPoint(x: width * 0.65, y: height * 0.18))
            context.stroke(gallows, with: .color(gallowsColor), style: style)

            let headCenter = CGPoint(x: width * 0.65, y: height * 0.27)
            let headRadius = height * 0.09
            let neck = CGPoint(x: width * 0.65, y: headCenter.y + headRadius)
            let hip = CGPoint(x: width * 0.65, y: height * 0.62)

            if wrongGuesses >= 1 {
                context.stroke(
                    Path(ellipseIn: CGRect(x: headCenter.x - headRadius, y: headCenter.y - headRadius, width: headRadius * 2, height: headRadius * 2)),
                    with: .color(figureColor), style: style
                )
            }
            if wrongGuesses >= 2 { drawLine(&context, from: neck, to: hip, style: style, color: figureColor) }
            if wrongGuesses >= 3 {
                drawLine(&context, from: CGPoint(x: neck.x, y: height * 0.4), to: CGPoint(x: width * 0.5, y: height * 0.5), style: style, color: figureColor)
            }
            if wrongGuesses >= 4 {
                drawLine(&context, from: CGPoint(x: neck.x, y: height * 0.4), to: CGPoint(x: width * 0.8, y: height * 0.5), style: style, color: figureColor)
            }
            if wrongGuesses >= 5 {
                drawLine(&context, from: hip, to: CGPoint(x: width * 0.52, y: height * 0.82), style: style, color: figureColor)
            }
            if wrongGuesses >= 6 {
                drawLine(&context, from: hip, to: CGPoint(x: width * 0.78, y: height * 0.82), style: style, color: figureColor)
            }
        }
        .accessibilityLabel(localizedFormat("game.hangman.wrongCount", wrongGuesses, HangmanRound.maxWrongGuesses))
    }

    private func drawLine(_ context: inout GraphicsContext, from start: CGPoint, to end: CGPoint, style: StrokeStyle, color: Color) {
        var path = Path()
        path.move(to: start)
        path.addLine(to: end)
        context.stroke(path, with: .color(color), style: style)
    }
}
