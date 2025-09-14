//
//  AppBackground.swift
//  ThamanyahPodcast
//
//  Created by Mahmoud Abd ElAziz on 13/09/2025.
//

import Foundation
import SwiftUI

struct AppBackground: ViewModifier {
    func body(content: Content) -> some View {
        ZStack {
            Color.black.ignoresSafeArea()
            content
        }
        .preferredColorScheme(.dark)
        .tint(.white)
    }
}
extension View {
    func appBackground() -> some View { modifier(AppBackground()) }
}

extension View {
    func blackScrollBackground() -> some View {
        self
            .scrollContentBackground(.hidden)
            .background(Color.black)
    }
}

extension View {
    func blackBars() -> some View {
        self
            .toolbarBackground(.visible, for: .navigationBar, .tabBar)
            .toolbarBackground(.black, for: .navigationBar, .tabBar)
            .toolbarColorScheme(.dark, for: .navigationBar, .tabBar)
    }
}
