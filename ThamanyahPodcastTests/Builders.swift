//
//  Builders.swift
//  ThamanyahPodcastTests
//
//  Created by Mahmoud Abd ElAziz on 13/09/2025.
//

import Foundation
@testable import ThamanyahPodcast

func makeMedia(_ title: String, kind: Media.Kind) -> Media {
    Media(id: UUID().uuidString, kind: kind, title: title, imageURL: nil, authorName: nil, releaseDate: nil,description: nil,scope: nil)
}

func makeFeed(topCount: Int = 2, episodeCount: Int = 2) -> HomeFeed {
    let top = (0..<topCount).map { i in makeMedia(i == 0 ? "Swift Over Coffee" : "iOS Dev Discussions", kind: .podcast) }
    let eps = (0..<episodeCount).map { i in makeMedia(i == 0 ? "Concurrency in Swift" : "Combine vs async/await", kind: .episode) }

    let s1 = FeedSection(name: "Top Podcasts", layout: .square, contentType: .podcast, order: 1, items: top)
    let s2 = FeedSection(name: "Latest Episodes", layout: .grid, contentType: .episode, order: 2, items: eps)
    return HomeFeed(sections: [s1, s2], pagination: Pagination(nextPage: "/home_sections?page=2", totalPages: 10))
}
