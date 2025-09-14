//
//  TwoLinesEpisodeGrid.swift
//  ThamanyahPodcast
//
//  Created by Mahmoud Abd ElAziz on 14/09/2025.
//

import SwiftUI

struct TwoLinesEpisodeGrid: View {
    
    let items: [Media]
    
    private let rowHeight: CGFloat = 96
    private let vSpacing: CGFloat = 8
    
    init(items: [Media]) {
        self.items = items
    }
    
    var body: some View {
        GeometryReader { proxy in
            let pageWidth  = proxy.size.width
            let pageHeight = (rowHeight * 2) + vSpacing
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 0) {
                    ForEach(pages.indices, id: \.self) { i in
                        VStack(spacing: vSpacing) {
                            ForEach(pages[i]) { EpisodeRow($0) }
                            if pages[i].count == 1 {
                                Color.clear.frame(height: rowHeight)
                            }
                        }
                        .frame(width: pageWidth, height: pageHeight, alignment: .topLeading)
                    }
                }
            }
            .scrollTargetLayout()
            .scrollTargetBehavior(.paging)
            .scrollIndicators(.hidden)
        }
        .frame(height: (rowHeight * 2) + vSpacing)
        .clipped()
    }
    
    // MARK: - Helpers
    private var pages: [[Media]] {
        stride(from: 0, to: items.count, by: 2).map { i in
            Array(items[i ..< min(i + 2, items.count)])
        }
    }
    
}

#Preview(traits: .sizeThatFitsLayout) {
    ScrollView {
        TwoLinesEpisodeGrid(items: [
            .init(id: "2",
                  kind: .article,
                  title: "الحلقة الالولي",
                  imageURL: .init(string: "https://thmanyah.com/_next/image?url=%2F_next%2Fstatic%2Fmedia%2Flogo-black.37d9e07a.png&w=256&q=75"),
                  authorName: "Mahmoud",
                  releaseDate: "12-09-2025",
                  description: "here a description",
                  scope: "33"),
            .init(id: "2",
                  kind: .article,
                  title: "الحلقة الالولي",
                  imageURL: .init(string: "https://thmanyah.com/_next/image?url=%2F_next%2Fstatic%2Fmedia%2Flogo-black.37d9e07a.png&w=256&q=75"),
                  authorName: "Mahmoud",
                  releaseDate: "12-09-2025",
                  description: "here a description",
                  scope: "33"),
        ])
    }.blackScrollBackground()
}
