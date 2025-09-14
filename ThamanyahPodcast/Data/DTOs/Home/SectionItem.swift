//
//  SectionItem.swift
//  ThamanyahPodcast
//
//  Created by Mahmoud Abd ElAziz on 12/09/2025.
//

import Foundation

public enum SectionItem: Codable, Identifiable {
    case podcast(Podcast)
    case episode(Episode)
    case audiobook(AudioBook)
    case article(AudioArticle)

    public var id: String {
        switch self {
          case .podcast(let v):   return "podcast-\(v.id)"
          case .episode(let v):   return "episode-\(v.id)"
          case .audiobook(let v): return "audiobook-\(v.id)"
          case .article(let v):   return "article-\(v.id)"
        }
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: AnyCodingKey.self)

        if c.firstPresentKey(["podcast_id"]) != nil {
            self = .podcast(try Podcast(from: decoder))
            return
        }
        
        if c.firstPresentKey(["episode_id"]) != nil {
            self = .episode(try Episode(from: decoder))
            return
        }
        
        if c.firstPresentKey(["audiobook_id"]) != nil {
            self = .audiobook(try AudioBook(from: decoder))
            return
        }
        if c.firstPresentKey(["article_id"]) != nil {
            self = .article(try AudioArticle(from: decoder))
            return
        }

        if let v = try? Podcast(from: decoder) {
            self = .podcast(v)
            return
        }
        if let v = try? Episode(from: decoder) {
            self = .episode(v)
            return
        }
        if let v = try? AudioBook(from: decoder) {
            self = .audiobook(v)
            return
        }
        if let v = try? AudioArticle(from: decoder) {
            self = .article(v)
            return
        }

        throw DecodingError.dataCorrupted(.init(codingPath: decoder.codingPath,
                                                debugDescription: "Unknown SectionItem shape: no known id keys present and all decoders failed."))
    }

    public func encode(to encoder: Encoder) throws {
        switch self {
           case .podcast(let v):   try v.encode(to: encoder)
           case .episode(let v):   try v.encode(to: encoder)
           case .audiobook(let v): try v.encode(to: encoder)
           case .article(let v):   try v.encode(to: encoder)
        }
    }
}
