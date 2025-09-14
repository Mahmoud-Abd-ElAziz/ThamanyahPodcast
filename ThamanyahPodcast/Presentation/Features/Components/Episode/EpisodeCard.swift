//
//  ArtworkCard.swift
//  ThamanyahPodcast
//
//  Created by Mahmoud Abd ElAziz on 13/09/2025.
//

import SwiftUI

struct EpisodeCard: View {
    
    let title: String
    let subtitle: String?
    let imageURL: URL?
    
    init(title: String, subtitle: String? = nil, imageURL: URL?) {
        self.title = title
        self.subtitle = subtitle
        self.imageURL = imageURL
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            RoundedRectangle(cornerRadius: AppTheme.smallCorner)
                .fill(Color(.secondarySystemBackground))
                .overlay(
                    RemoteImage(url: imageURL, contentMode: .fit, cornerRadius: AppTheme.smallCorner) {
                        ProgressView()
                            .scaleEffect(0.9)
                    } failure: {
                        Image(systemName: "waveform")
                            .resizable()
                            .scaledToFit()
                            .padding(28)
                            .foregroundStyle(.secondary)
                    }
                )
                .frame(width: AppTheme.cardWidth, height: AppTheme.cardHeight)
                .clipped()
            
            Text(title)
                .itemTitleStyle()
                .frame(width: AppTheme.cardWidth, alignment: .leading)
                .foregroundStyle(.primary)
                .lineLimit(1)
            if let subtitle, !subtitle.isEmpty {
                Text(subtitle)
                    .itemCaptionStyle()
                    .frame(width: AppTheme.cardWidth, alignment: .leading)
                    .lineLimit(1)
            }
        }
    }
}

#Preview(traits: .sizeThatFitsLayout) {
    ScrollView(.horizontal){
        EpisodeCard(title: "حلقة جديدة",
                    imageURL: .init(string: "https://thmanyah.com/_next/image?url=%2F_next%2Fstatic%2Fmedia%2Flogo-black.37d9e07a.png&w=256&q=75"))
    }
     .blackScrollBackground()
}
