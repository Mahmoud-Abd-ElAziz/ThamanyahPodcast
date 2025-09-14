//
//  TabBarView.swift
//  ThamanyahPodcast
//
//  Created by Mahmoud Abd ElAziz on 14/09/2025.
//

import SwiftUI

struct TabBarView: View {
    @Binding var selected: Tab

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                TabButton(systemImage: Tab.home.icon,
                          title: Tab.home.title,
                          isActive: selected == .home) {
                    selected = .home
                }
                .frame(maxWidth: .infinity)

                TabButton(systemImage: Tab.search.icon,
                          title: Tab.search.title,
                          isActive: selected == .search) {
                    selected = .search
                }
                .frame(maxWidth: .infinity)
            }
            .padding(.horizontal, 12)
            .padding(.top, 8)
            .padding(.bottom, 12)
            .background(.gray.opacity(0.8))
            .clipShape(Capsule())
        }
        .padding(.horizontal)
    }
}

#Preview(traits: .sizeThatFitsLayout) {
    TabBarView(selected: .constant(.home))
}
