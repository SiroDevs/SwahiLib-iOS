//
//  GameStepTimer.swift
//  SwahiLib
//
//  A one-second countdown that reports each tick and fires once when it reaches zero.
//

import Foundation

@MainActor
final class GameStepTimer {
    private var task: Task<Void, Never>?
    private let onTick: (Int) -> Void
    private let onExpire: () -> Void

    init(onTick: @escaping (Int) -> Void, onExpire: @escaping () -> Void) {
        self.onTick = onTick
        self.onExpire = onExpire
    }

    func start(totalSeconds: Int) {
        task?.cancel()
        task = Task { [weak self] in
            var remaining = totalSeconds
            self?.onTick(remaining)
            while remaining > 0 {
                try? await Task.sleep(nanoseconds: 1_000_000_000)
                if Task.isCancelled { return }
                remaining -= 1
                self?.onTick(remaining)
            }
            if !Task.isCancelled { self?.onExpire() }
        }
    }

    func stop() {
        task?.cancel()
        task = nil
    }
}
