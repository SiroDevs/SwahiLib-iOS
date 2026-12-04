//
//  ParentalGate.swift
//  SwahiLib
//
//  Parental gate entry points: every purchase screen and every link out of the app goes through these.
//

import SwiftUI
import RevenueCatUI

private struct GateRequest: Identifiable {
    let id = 0
}

private struct ParentalGateModifier<Item: Identifiable>: ViewModifier {
    @Binding var item: Item?
    let onPass: (Item) -> Void
    @State private var passedItem: Item?

    func body(content: Content) -> some View {
        content.sheet(item: $item, onDismiss: handleDismiss) { requested in
            ParentalGateView(
                onSuccess: {
                    passedItem = requested
                    item = nil
                },
                onCancel: { item = nil }
            )
        }
    }

    // Runs the gated action only after the gate sheet has fully closed.
    private func handleDismiss() {
        guard let passed = passedItem else { return }
        passedItem = nil
        onPass(passed)
    }
}

private struct GatedPaywallModifier: ViewModifier {
    @Binding var isPresented: Bool
    @State private var didPass = false

    func body(content: Content) -> some View {
        content.sheet(isPresented: $isPresented, onDismiss: { didPass = false }) {
            if didPass {
                paywall
            } else {
                ParentalGateView(
                    onSuccess: { didPass = true },
                    onCancel: { isPresented = false }
                )
            }
        }
    }

    @ViewBuilder
    private var paywall: some View {
        #if DEBUG
        Color.clear
        #else
        PaywallView(displayCloseButton: true)
        #endif
    }
}

extension View {
    // Runs `onPass` only after the parent answers a fresh gate question.
    func parentalGate<Item: Identifiable>(item: Binding<Item?>, onPass: @escaping (Item) -> Void) -> some View {
        modifier(ParentalGateModifier(item: item, onPass: onPass))
    }

    func parentalGate(isPresented: Binding<Bool>, onPass: @escaping () -> Void) -> some View {
        let request = Binding<GateRequest?>(
            get: { isPresented.wrappedValue ? GateRequest() : nil },
            set: { isPresented.wrappedValue = $0 != nil }
        )
        return parentalGate(item: request) { _ in onPass() }
    }

    // Shows the paywall only after the parent passes the gate.
    func gatedPaywall(isPresented: Binding<Bool>) -> some View {
        modifier(GatedPaywallModifier(isPresented: isPresented))
    }
}
