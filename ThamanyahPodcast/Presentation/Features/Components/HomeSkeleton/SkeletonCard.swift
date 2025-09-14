//
//  SkeletonCard.swift
//  ThamanyahPodcast
//
//  Created by Mahmoud Abd ElAziz on 14/09/2025.
//

import SwiftUI

public struct SkeletonCard: View {
    
    public var width: CGFloat = AppTheme.cardWidth
    public var height: CGFloat = AppTheme.cardHeight
    public var cornerRadius: CGFloat = AppTheme.smallCorner

    public init(width: CGFloat = AppTheme.cardWidth,
                height: CGFloat = AppTheme.cardHeight,
                cornerRadius: CGFloat = AppTheme.smallCorner) {
        self.width = width
        self.height = height
        self.cornerRadius = cornerRadius
    }

    public var body: some View {
        RoundedRectangle(cornerRadius: cornerRadius)
            .fill(Color(.secondarySystemBackground))
            .frame(width: width, height: height)
    }
    
}

public struct SkeletonCarousel: View {
    public var count: Int = 5
    public var spacing: CGFloat = AppTheme.spacing

    public init(count: Int = 5, spacing: CGFloat = AppTheme.spacing) {
        self.count = count
        self.spacing = spacing
    }

    public var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: spacing) {
                ForEach(0..<count, id: \.self) { _ in
                    SkeletonCard()
                }
            }
            .padding(.horizontal)
        }
    }
}

public struct SkeletonEpisodeRow: View {
    public init() {}

    public var body: some View {
        EpisodeRow(
            Media(
                id: UUID().uuidString,
                kind: .episode,
                title: " ",
                imageURL: nil,
                authorName: nil,
                releaseDate: nil,
                description: nil,
                scope: nil
            )
        )
    }
}

public struct SkeletonList: View {
    public var episodeCount: Int = 3

    public init(episodeCount: Int = 3) {
        self.episodeCount = episodeCount
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 24) {
            SectionHeader(title: " ")
            SkeletonCarousel()
            ForEach(0..<episodeCount, id: \.self) { _ in
                SkeletonEpisodeRow()
            }
        }
    }
}

#Preview {
    SkeletonCard()
}

#Preview("SkeletonCarousel") {
    SkeletonCarousel(count: 8)
        .padding()
        .frame(height: AppTheme.cardHeight + 40)
}

#Preview("SkeletonEpisodeRow",traits: .sizeThatFitsLayout) {
    SkeletonEpisodeRow()
        .padding()
}

#Preview("SkeletonList") {
    ScrollView {
        SkeletonList(episodeCount: 4)
            .padding()
    }
}

#Preview("SkeletonList - Dark") {
    ScrollView {
        SkeletonList(episodeCount: 4)
            .padding()
    }
    .preferredColorScheme(.dark)
}
