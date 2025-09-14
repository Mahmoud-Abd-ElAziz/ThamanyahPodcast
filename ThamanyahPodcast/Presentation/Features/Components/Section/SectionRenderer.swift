//
//  SectionRenderer.swift
//  ThamanyahPodcast
//
//  Created by Mahmoud Abd ElAziz on 13/09/2025.
//

import SwiftUI

struct SectionRenderer: View {
    let section: FeedSection
    
    init(section: FeedSection) {
        self.section = section
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: AppTheme.spacing) {
            SectionHeader(title: section.name)
            content
        }
        .padding(.bottom, AppTheme.sectionSpacing)
    }
    
    @ViewBuilder private var content: some View {
        switch section.contentType {
        case .podcast:
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: AppTheme.spacing) {
                    ForEach(section.items) { item in
                        EpisodeCard(title: item.title, subtitle: nil, imageURL: item.imageURL)
                    }
                }
                .padding(.horizontal)
            }
        case .episode:
            switch section.layout {
            case .twoLinesGrid:
                TwoLinesEpisodeGrid(items: section.items)
            case .bigSquare:
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: AppTheme.spacing) {
                        ForEach(section.items) { item in
                            EpisodeBigSquareCard(media: item)
                        }
                    }
                    .padding(.horizontal)
                }
            default:
                VStack(spacing: 12) {
                    ForEach(section.items) { item in
                        EpisodeRow(item)
                    }
                }
            }
        default:
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: AppTheme.spacing) {
                    ForEach(section.items) { item in
                        EpisodeCard(title: item.title, subtitle: item.authorName, imageURL: item.imageURL)
                    }
                }
                .padding(.horizontal)
            }
        }
    }
}

#Preview {
    ScrollView(.vertical) {
        SectionRenderer(section: .init(name: "Podcase",
                                       layout: .twoColumn,
                                       contentType: .audiobook,
                                       order: 2,
                                       items: [.init(id: "2", kind: .audiobook, title: "thamanyah", imageURL: .init(string: "https://thmanyah.com/_next/image?url=%2F_next%2Fstatic%2Fmedia%2Flogo-black.37d9e07a.png&w=256&q=75"), authorName: "mahmoud", releaseDate: "23-12-3333", description: "here a description", scope: "3")]))
        SectionRenderer(section: .init(name: "Podcase",
                                       layout: .twoColumn,
                                       contentType: .audiobook,
                                       order: 2,
                                       items: [.init(id: "2", kind: .audiobook, title: "thamanyah", imageURL: .init(string: "https://thmanyah.com/_next/image?url=%2F_next%2Fstatic%2Fmedia%2Flogo-black.37d9e07a.png&w=256&q=75"), authorName: "mahmoud", releaseDate: "23-12-3333", description: "here a description", scope: "3")]))
    }
    .blackScrollBackground()
}
