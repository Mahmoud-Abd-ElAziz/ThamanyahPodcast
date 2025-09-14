//
//  MediaLike.swift
//  ThamanyahPodcast
//
//  Created by Mahmoud Abd ElAziz on 12/09/2025.
//

import Foundation

public protocol MediaLike: Codable, Identifiable {
    var common: MediaCommon { get }
}

public extension MediaLike {
    var id: String { common.id }
    var title: String { common.title }
    var imageURL: URL? { common.imageURL }
    var authorName: String? { common.authorName }
    var releaseDate: String? { common.releaseDate }
    var description:String? { common.description }
    var score: String? { common.score?.wrappedValue }
    var duration: String? { common.duration?.wrappedValue }
}
