//
//  TabButton.swift
//  ThamanyahPodcast
//
//  Created by Mahmoud Abd ElAziz on 14/09/2025.
//

import SwiftUI

struct TabButton: View {
    let systemImage: String
    let title: String
    let isActive: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Image(systemName: systemImage)
                    .font(.system(size: 18, weight: .semibold))
                Text(title)
                    .font(.caption2)
                    .fontWeight(isActive ? .semibold : .regular)
            }
            .padding(.vertical, 6)
            .frame(maxWidth: .infinity)
            .foregroundStyle(isActive ? Color.white : Color.white.opacity(0.6))
            .opacity(isActive ? 1.0 : 0.9)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

#Preview(traits: .sizeThatFitsLayout) {
    TabButton(systemImage: "house.fill", title: "Home", isActive: false) {
    }
    .padding()
    .blackScrollBackground()
}
