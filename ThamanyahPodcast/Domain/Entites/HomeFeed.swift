//
//  HomeFeed.swift
//  ThamanyahPodcast
//
//  Created by Mahmoud Abd ElAziz on 12/09/2025.
//

import Foundation

public enum SectionLayout: Equatable {
    case square, grid, list , twoColumn, twoLinesGrid, bigSquare ,unknown
}

public enum ContentType: Equatable {
    case podcast, episode, audiobook, article, unknown
}

public struct FeedSection: Identifiable, Equatable {
    public var id: String {
        "\(order)-\(name)"
    }
    public let name: String
    public let layout: SectionLayout
    public let contentType: ContentType
    public let order: Int
    public let items: [Media]
}

public struct Pagination: Equatable {
    public let nextPage: String?
    public let totalPages: Int
}

public struct HomeFeed: Equatable {
    public let sections: [FeedSection]
    public let pagination: Pagination
}
