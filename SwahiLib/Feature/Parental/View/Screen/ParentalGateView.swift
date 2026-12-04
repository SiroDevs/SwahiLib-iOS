//
//  ParentalGateView.swift
//  SwahiLib
//
//  Created by @sirodevs on 28/08/2025.
//

import SwiftUI

struct ParentalGateView: View {
    @State private var challenge = ParentalChallenge.random()
    @State private var answer = ""
    @State private var errorMessage: String?
    @State private var isShaking = false

    var onSuccess: () -> Void
    var onCancel: () -> Void

    var body: some View {
        ZStack {
            Color(.systemBackground).ignoresSafeArea()

            ScrollView {
                VStack(spacing: 20) {
                    header
                    answerField
                    NumberPad(text: $answer)
                    errorLabel
                    continueButton
                    cancelButton
                }
                .padding()
                .frame(maxWidth: 420)
                .frame(maxWidth: .infinity)
            }
        }
    }

    private var header: some View {
        VStack(spacing: 12) {
            Image(systemName: "lock.shield")
                .font(.system(size: 50))
                .foregroundColor(.blue)
                .symbolRenderingMode(.hierarchical)

            Text(localized("parental.title"))
                .font(.title2)
                .fontWeight(.bold)

            Text(localized("parental.instruction"))
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)

            Text(challenge.question)
                .font(.title3)
                .fontWeight(.semibold)
                .multilineTextAlignment(.center)
        }
    }

    private var answerField: some View {
        Text(answer.isEmpty ? localized("parental.answer.placeholder") : answer)
            .font(.title3)
            .foregroundColor(answer.isEmpty ? .secondary : .primary)
            .frame(maxWidth: .infinity, minHeight: 28)
            .padding()
            .overlay(Rectangle().stroke(Color(.separator), lineWidth: 1))
            .modifier(ParentalShakeEffect(animatableData: isShaking ? 1 : 0))
    }

    @ViewBuilder
    private var errorLabel: some View {
        if let errorMessage {
            Label(errorMessage, systemImage: "exclamationmark.triangle")
                .font(.subheadline)
                .foregroundColor(.red)
                .multilineTextAlignment(.center)
        }
    }

    private var continueButton: some View {
        Button(action: validateAnswer) {
            Text(localized("parental.continue"))
                .fontWeight(.semibold)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 6)
        }
        .buttonStyle(.borderedProminent)
    }

    private var cancelButton: some View {
        Button(localized("parental.cancel"), action: onCancel)
            .foregroundColor(.secondary)
    }

    // Checks the answer and swaps in a new question after a wrong attempt.
    private func validateAnswer() {
        guard let userAnswer = Int(answer) else {
            showError(localized("parental.error.empty"))
            return
        }

        if userAnswer == challenge.answer {
            UINotificationFeedbackGenerator().notificationOccurred(.success)
            onSuccess()
        } else {
            showError(localized("parental.error.wrong"))
            challenge = .random()
            answer = ""
        }
    }

    private func showError(_ message: String) {
        errorMessage = message
        withAnimation(.spring(response: 0.3, dampingFraction: 0.3)) { isShaking = true }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) { isShaking = false }
        UINotificationFeedbackGenerator().notificationOccurred(.error)
    }
}
