//
//  EpisodeRow.swift
//  ThamanyahPodcast
//
//  Created by Mahmoud Abd ElAziz on 13/09/2025.
//

import SwiftUI

struct EpisodeRow: View {
    
    let media: Media
    
    init(_ media: Media) {
        self.media = media
    }
    
    var body: some View {
        HStack(spacing: AppTheme.spacing) {
            RoundedRectangle(cornerRadius: 10)
                .fill(Color(.secondarySystemBackground))
                .overlay(
                    RemoteImage(url: media.imageURL, contentMode: .fit, cornerRadius: 10) {
                        ProgressView()
                    } failure: {
                        Image(systemName:"music.note.list")
                            .resizable()
                            .scaledToFit()
                            .padding(16)
                            .foregroundStyle(.secondary)
                    }
                )
                .frame(width: 84, height: 84)
            
            VStack(alignment: .leading, spacing: 6) {
                Text(media.title)
                    .itemTitleStyle()
                    .lineLimit(1)
                if let author = media.authorName, !author.isEmpty {
                    Text(author)
                        .itemCaptionStyle()
                        .lineLimit(1)
                }
            }
            Spacer()
            Button {  } label: {
                Image(systemName: "ellipsis")
                    .rotationEffect(.degrees(90))
                    .foregroundStyle(.white)
            }
            .buttonStyle(.plain)
            .foregroundStyle(.secondary)
        }
        .padding(.horizontal)
    }
}

#Preview(traits: .sizeThatFitsLayout){
    ScrollView {
        EpisodeRow(.init(id: "2",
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
