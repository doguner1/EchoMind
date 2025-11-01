//
//  View+Extensions.swift
//  EchoMind
//
//  Created on 2025
//

import SwiftUI

extension View {
    
    // MARK: - Card Style
    // Kullanım: .cardStyle(colorScheme: colorScheme)
    func cardStyle(colorScheme: ColorScheme, backgroundColor: Color? = nil) -> some View {
        self
            .padding(Constants.UI.cardPadding)
            .background(backgroundColor ?? Color.cardBackground(for: colorScheme))
            .cornerRadius(Constants.UI.cornerRadius)
            .shadow(color: Color.Shadow.light, radius: 8, x: 0, y: 4)
    }
    
    // MARK: - Custom Corner Radius
    func cornerRadius(_ radius: CGFloat, corners: UIRectCorner) -> some View {
        clipShape(RoundedCorner(radius: radius, corners: corners))
    }
    
    // MARK: - Haptic Feedback
    func hapticFeedback(_ style: UIImpactFeedbackGenerator.FeedbackStyle = .light) -> some View {
        self.onTapGesture {
            let generator = UIImpactFeedbackGenerator(style: style)
            generator.impactOccurred()
        }
    }
    
    // MARK: - Conditional Modifier
    @ViewBuilder
    func `if`<Transform: View>(_ condition: Bool, transform: (Self) -> Transform) -> some View {
        if condition {
            transform(self)
        } else {
            self
        }
    }
    
    // MARK: - Shimmer Effect (Loading)
    func shimmer() -> some View {
        self.modifier(ShimmerModifier())
    }
    
    // MARK: - Shake Animation (Error)
    func shake(trigger: Int) -> some View {
        self.modifier(ShakeEffect(shakes: trigger))
    }
}

// MARK: - Rounded Corner Shape
struct RoundedCorner: Shape {
    var radius: CGFloat = .infinity
    var corners: UIRectCorner = .allCorners
    
    func path(in rect: CGRect) -> Path {
        let path = UIBezierPath(
            roundedRect: rect,
            byRoundingCorners: corners,
            cornerRadii: CGSize(width: radius, height: radius)
        )
        return Path(path.cgPath)
    }
}

// MARK: - Shimmer Modifier
struct ShimmerModifier: ViewModifier {
    @State private var phase: CGFloat = 0
    
    func body(content: Content) -> some View {
        content
            .overlay(
                Rectangle()
                    .fill(
                        LinearGradient(
                            colors: [
                                Color.white.opacity(0),
                                Color.white.opacity(0.3),
                                Color.white.opacity(0)
                            ],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .rotationEffect(.degrees(30))
                    .offset(x: phase)
                    .onAppear {
                        withAnimation(
                            Animation.linear(duration: 1.5)
                                .repeatForever(autoreverses: false)
                        ) {
                            phase = 300
                        }
                    }
            )
            .clipped()
    }
}

// MARK: - Shake Effect
struct ShakeEffect: GeometryEffect {
    var shakes: Int
    var animatableData: Int {
        get { shakes }
        set { shakes = newValue }
    }
    
    func modifier(_ x: CGFloat) -> CGFloat {
        10 * sin(x * .pi * CGFloat(shakes))
    }
    
    func effectValue(size: CGSize) -> ProjectionTransform {
        ProjectionTransform(
            CGAffineTransform(translationX: modifier(CGFloat(shakes)), y: 0)
        )
    }
}
