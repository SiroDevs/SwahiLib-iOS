//
//  ParentalComponents.swift
//  SwahiLib
//
//  Created by @sirodevs on 15/11/2025.
//

import SwiftUI

struct ParentalShakeEffect: GeometryEffect {
    var animatableData: CGFloat

    func effectValue(size: CGSize) -> ProjectionTransform {
        let translation = sin(animatableData * .pi * 4) * 10
        return ProjectionTransform(CGAffineTransform(translationX: translation, y: 0))
    }
}
