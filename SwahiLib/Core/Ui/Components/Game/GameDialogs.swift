//
//  GameDialogs.swift
//  SwahiLib
//
//  The restart and exit confirmations plus the pause overlay shared by all games.
//

import SwiftUI

extension View {
    // Asks for confirmation before restarting a game.
    func gameRestartAlert(isPresented: Binding<Bool>, onConfirm: @escaping () -> Void) -> some View {
        alert(localized("game.restart.title"), isPresented: isPresented) {
            Button(localized("game.yes"), role: .destructive, action: onConfirm)
            Button(localized("game.no"), role: .cancel) {}
        } message: {
            Text(localized("game.restart.message"))
        }
    }

    // Offers to save progress, discard it, or keep playing when the learner tries to leave.
    func gameExitDialog(
        isPresented: Binding<Bool>,
        onSaveAndExit: @escaping () -> Void,
        onDiscardAndExit: @escaping () -> Void
    ) -> some View {
        confirmationDialog(localized("game.exit.title"), isPresented: isPresented, titleVisibility: .visible) {
            Button(localized("game.exit.save"), action: onSaveAndExit)
            Button(localized("game.exit.discard"), role: .destructive, action: onDiscardAndExit)
            Button(localized("game.cancel"), role: .cancel) {}
        } message: {
            Text(localized("game.exit.message"))
        }
    }
}

struct PauseOverlay: View {
    let onResume: () -> Void

    var body: some View {
        ZStack {
            Color.black.opacity(0.6).ignoresSafeArea()
            VStack(spacing: 16) {
                Text(localized("game.paused"))
                    .font(.title2.weight(.bold))
                    .foregroundColor(.white)
                Button(action: onResume) {
                    GameButtonLabel(titleKey: "game.resumePlaying", systemImage: "play.fill")
                }
                .buttonStyle(GamePrimaryButtonStyle())
                .frame(maxWidth: 260)
            }
        }
        .transition(.opacity)
    }
}
