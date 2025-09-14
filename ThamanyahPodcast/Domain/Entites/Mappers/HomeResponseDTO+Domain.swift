//
//  HomeResponseDTO+Domain.swift
//  ThamanyahPodcast
//
//  Created by Mahmoud Abd ElAziz on 13/09/2025.
//

import Foundation

public extension HomeResponseDTO {
    func asDomain() -> HomeFeed {
        let mappedSections: [FeedSection] = sections
            .map { s in
                let mappedItems = s.content.map { $0.asDomain() }
                return FeedSection(
                    name: s.name,
                    layout: SectionLayout(from: s.type),
                    contentType: ContentType(from: s.contentType),
                    order: Int(s.order?.wrappedValue ?? "0") ?? 0,
                    items: mappedItems
                )
            }
            .sorted { $0.order < $1.order }

        let p = Pagination(nextPage: pagination?.nextPage, totalPages: pagination?.totalPages ?? 1)
        return HomeFeed(sections: mappedSections, pagination: p)
    }
}

private extension SectionLayout {
    init(from dto: SectionLayoutDTO) {
        switch dto {
        case .square: self = .square
        case .grid: self = .grid
        case .list: self = .list
        case .twoColumn: self = .twoColumn
        case .twoLinesGrid: self = .twoLinesGrid
        case .bigSquare:     self = .bigSquare
        case .unknown: self = .unknown
        }
    }
}

private extension ContentType {
    init(from dto: ContentTypeDTO) {
        switch dto {
        case .podcast: self = .podcast
        case .episode: self = .episode
        case .audiobook: self = .audiobook
        case .article: self = .article
        case .unknown: self = .unknown
        }
    }
}
