//
//  NumberPad.swift
//  SwahiLib
//
//  Created by Siro Devs on 03/12/2026.
//

import SwiftUI

struct NumberPad: View {
    @Binding var text: String
    var maxLength: Int = 3

    private let digitRows = [["1", "2", "3"], ["4", "5", "6"], ["7", "8", "9"]]

    var body: some View {
        VStack(spacing: 10) {
            ForEach(digitRows, id: \.self) { row in
                HStack(spacing: 10) {
                    ForEach(row, id: \.self) { digit in
                        NumberPadKey(label: digit) { append(digit) }
                    }
                }
            }
            HStack(spacing: 10) {
                Color.clear.frame(maxWidth: .infinity)
                NumberPadKey(label: "0") { append("0") }
                NumberPadKey(systemImage: "delete.left") { text = String(text.dropLast()) }
            }
        }
    }

    // Appends a digit while respecting the maximum length.
    private func append(_ digit: String) {
        guard text.count < maxLength else { return }
        text += digit
    }
}

struct NumberPadKey: View {
    var label: String?
    var systemImage: String?
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Group {
                if let systemImage {
                    Image(systemName: systemImage)
                } else {
                    Text(label ?? "")
                }
            }
            .font(.title2)
            .fontWeight(.semibold)
            .foregroundColor(.primary)
            .frame(maxWidth: .infinity)
            .frame(height: 52)
            .background(RoundedRectangle(cornerRadius: 12).fill(Color(.systemGray5)))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label ?? localized("parental.delete"))
    }
}
