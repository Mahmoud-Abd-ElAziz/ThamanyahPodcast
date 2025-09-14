//
//  Skeleton+Shimmer.swift.swift
//  HR-Hub
//
//  Created by Mahmoud Abd ElAziz on 08/08/2024.
//

import SwiftUI

private struct IsLoadingKey: EnvironmentKey {
    static let defaultValue: Bool = false
}

public extension EnvironmentValues {
    var isLoading: Bool {
        get { self[IsLoadingKey.self] }
        set { self[IsLoadingKey.self] = newValue }
    }
}

public extension View {
    func loadingState(_ isLoading: Bool) -> some View {
        environment(\.isLoading, isLoading)
    }
}

// MARK: - Shimmer
public struct ShimmerModifier: ViewModifier {
    @State private var phase: CGFloat = -1.0
    let active: Bool
    let speed: Double

    public init(active: Bool = true, speed: Double = 1.2) {
        self.active = active
        self.speed = speed
    }

    public func body(content: Content) -> some View {
        content
            .overlay(
                GeometryReader { geo in
                    if active {
                        let gradient = LinearGradient(
                            gradient: Gradient(stops: [
                                .init(color: .white.opacity(0.15), location: 0.35),
                                .init(color: .white.opacity(0.55), location: 0.50),
                                .init(color: .white.opacity(0.15), location: 0.65),
                            ]),
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )

                        Rectangle()
                            .fill(gradient)
                            .rotationEffect(.degrees(15))
                            .offset(x: geo.size.width * phase)
                            .frame(width: geo.size.width * 1.6, height: geo.size.height * 1.4)
                            .mask(content)
                            .onAppear {
                                withAnimation(.linear(duration: speed).repeatForever(autoreverses: false)) {
                                    phase = 1.6
                                }
                            }
                    }
                }
            )
    }
}

public extension View {
    func shimmer(active: Bool = true, speed: Double = 1.2) -> some View {
        modifier(ShimmerModifier(active: active, speed: speed))
    }
}

public struct SkeletonModifier: ViewModifier {
    let active: Bool
    let animated: Bool
    let speed: Double

    public init(active: Bool, animated: Bool = true, speed: Double = 1.2) {
        self.active = active
        self.animated = animated
        self.speed = speed
    }

    public func body(content: Content) -> some View {
        Group {
            if active {
                content
                    .redacted(reason: .placeholder)
                    .shimmer(active: animated, speed: speed)
            } else {
                content
            }
        }
    }
}

public struct SkeletonEnvAwareModifier: ViewModifier {
    @Environment(\.isLoading) private var isLoading
    let animated: Bool
    let speed: Double

    public init(animated: Bool = true, speed: Double = 1.2) {
        self.animated = animated
        self.speed = speed
    }

    public func body(content: Content) -> some View {
        content.modifier(SkeletonModifier(active: isLoading, animated: animated, speed: speed))
    }
}

public extension View {
    /// Unified skeleton helper. When `active` is true, applies placeholder redaction and optional shimmer.
    func skeleton(_ active: Bool, animated: Bool = true, speed: Double = 1.2) -> some View {
        modifier(SkeletonModifier(active: active, animated: animated, speed: speed))
    }
    /// Environment-driven skeleton. Reads `\.isLoading` and applies skeleton automatically.
    func skeleton(animated: Bool = true, speed: Double = 1.2) -> some View {
        modifier(SkeletonEnvAwareModifier(animated: animated, speed: speed))
    }
}
