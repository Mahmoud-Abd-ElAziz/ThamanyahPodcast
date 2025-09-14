//
//  HomeHeader.swift
//  ThamanyahPodcast
//
//  Created by Mahmoud Abd ElAziz on 14/09/2025.
//

import SwiftUI


struct HomeHeader: View {
    let title: String

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Circle().fill(Color(.secondarySystemBackground))
                    .frame(width: 34, height: 34)
                    .overlay(Image(systemName: "person.crop.circle").imageScale(.large))
                
                Spacer()

                Text(title)
                    .ibm(22, weight: .semibold)
            }
            .padding(.horizontal)
        }
        .padding(.top, 8)
    }
}
#Preview {
    HomeHeader(title: "هلا محمود عبد العزيز")
}
