//
//  SectionItemDomain.swift
//  ThamanyahPodcast
//
//  Created by Mahmoud Abd ElAziz on 13/09/2025.
//

import Foundation

public extension SectionItem {
    func asDomain() -> Media {
        switch self {
        case .podcast(let v):
            return Media(id: "podcast-\(v.id)", kind: .podcast,  title: v.title, imageURL: v.imageURL, authorName: v.authorName, releaseDate: v.releaseDate, description: v.description,scope: v.score)
        case .episode(let v):
            return Media(id: "episode-\(v.id)", kind: .episode,  title: v.title, imageURL: v.imageURL, authorName: v.authorName, releaseDate: v.releaseDate,description: v.description,scope: v.score)
        case .audiobook(let v):
            return Media(id: "audiobook-\(v.id)", kind: .audiobook, title: v.title, imageURL: v.imageURL, authorName: v.authorName, releaseDate: v.releaseDate,description: v.description,scope: v.score)
        case .article(let v):
            return Media(id: "article-\(v.id)", kind: .article, title: v.title, imageURL: v.imageURL, authorName: v.authorName, releaseDate: v.releaseDate,description: v.description,scope: v.score)
        }
    }
}
