//
//  AuthWaveBackground.swift
//  SpeakFlow-iOS
//
//  Created by Dhairya bhardwaj on 22/11/26.
//

import SwiftUI

struct AuthWaveBackground: View {
    var body: some View {
        ZStack {
            Color.white
            AuthTopWave()
                .fill(AppColors.authWave)
            AuthBottomWave(crest: 0.83)
                .fill(AppColors.authWave)
                .opacity(0.5)
            AuthBottomWave(crest: 0.86)
                .fill(AppColors.authWave)
        }
        .ignoresSafeArea()
        .accessibilityHidden(true)
    }
}

struct AuthTopWave: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        var path = Path()
        path.move(to: .zero)
        path.addLine(to: CGPoint(x: w, y: 0))
        path.addLine(to: CGPoint(x: w, y: h * 0.07))
        path.addCurve(
            to: CGPoint(x: 0, y: h * 0.24),
            control1: CGPoint(x: w * 0.6, y: h * 0.01),
            control2: CGPoint(x: w * 0.15, y: h * 0.05)
        )
        path.closeSubpath()
        return path
    }
}

struct AuthBottomWave: Shape {
    let crest: CGFloat

    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        var path = Path()
        path.move(to: CGPoint(x: 0, y: h))
        path.addLine(to: CGPoint(x: 0, y: h * crest))
        path.addCurve(
            to: CGPoint(x: w * 0.55, y: h * (crest + 0.05)),
            control1: CGPoint(x: w * 0.15, y: h * (crest - 0.03)),
            control2: CGPoint(x: w * 0.35, y: h * (crest - 0.01))
        )
        path.addCurve(
            to: CGPoint(x: w, y: h * (crest + 0.03)),
            control1: CGPoint(x: w * 0.75, y: h * (crest + 0.11)),
            control2: CGPoint(x: w * 0.9, y: h * (crest + 0.05))
        )
        path.addLine(to: CGPoint(x: w, y: h))
        path.closeSubpath()
        return path
    }
}
