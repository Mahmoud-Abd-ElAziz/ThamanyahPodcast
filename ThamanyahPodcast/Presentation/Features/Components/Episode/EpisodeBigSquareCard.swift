//
//  EpisodeBigSquareCard.swift
//  ThamanyahPodcast
//
//  Created by Mahmoud Abd ElAziz on 14/09/2025.
//

import SwiftUI

struct EpisodeBigSquareCard: View {
    let media: Media
    
    init(media: Media) {
        self.media = media
    }
    
    public var body: some View {
        ZStack(alignment: .bottomLeading) {
            RoundedRectangle(cornerRadius: AppTheme.bigSquareCorner, style: .continuous)
                .fill(Color(.secondarySystemBackground))
                .overlay(
                    RemoteImage(url: media.imageURL, contentMode: .fill, cornerRadius: AppTheme.bigSquareCorner) {
                        ProgressView().scaleEffect(0.9)
                    } failure: {
                        Image(systemName: "waveform")
                            .resizable().scaledToFit().padding(28)
                            .foregroundStyle(.secondary)
                    }
                )
                .frame(width: AppTheme.bigSquareWidth, height: AppTheme.bigSquareWidth)
                .clipped()
            
         
            LinearGradient(
                colors: [Color.black.opacity(0.0), Color.black.opacity(0.75)],
                startPoint: .top, endPoint: .bottom
            )
            .frame(height: 90)
            .frame(maxWidth: .infinity, alignment: .bottom)
            .clipShape(RoundedRectangle(cornerRadius: AppTheme.bigSquareCorner))
            .overlay(alignment: .bottomLeading) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(media.title)
                        .ibm(18, weight: .semibold, lineLimit: 2)
                        .foregroundStyle(.white)
                        .shadow(radius: 2)
                    if let subtitle = media.releaseDate, !subtitle.isEmpty {
                        Text(subtitle)
                            .ibm(14, weight: .regular, lineLimit: 1)
                            .foregroundStyle(.white.opacity(0.85))
                            .shadow(radius: 1)
                    }
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
            }
        }
        .frame(width: AppTheme.bigSquareWidth, height: AppTheme.bigSquareWidth)
        .contentShape(RoundedRectangle(cornerRadius: AppTheme.bigSquareCorner))
    }
    
    

}

#Preview(traits: .sizeThatFitsLayout) {
    ScrollView(.horizontal) {
        EpisodeBigSquareCard(media: .init(id: "2",
                                    kind: .article,
                                    title: "الحلقة الالولي",
                                    imageURL: .init(string: "https://thmanyah.com/_next/image?url=%2F_next%2Fstatic%2Fmedia%2Flogo-black.37d9e07a.png&w=256&q=75"),
                                    authorName: "Mahmoud",
                                    releaseDate: "12-09-2025",
                                    description: "here a description",
                                    scope: "33"))
    }
    .blackScrollBackground()
}
