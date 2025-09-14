//
//  MediaCommon.swift
//  ThamanyahPodcast
//
//  Created by Mahmoud Abd ElAziz on 12/09/2025.
//

import Foundation

public struct MediaCommon: Codable {
    public let id: String
    public let title: String
    public let imageURL: URL?
    public let authorName: String?
    public let releaseDate: String?
    public var score: LossyString?
    public var duration: LossyString?
    public let description: String?
    
    private enum Synonyms {
        static let id        = ["id","podcast_id","episode_id","audiobook_id","article_id"]
        static let title     = ["title","name"]
        static let image     = ["image_url","imageUrl","image","avatar_url"]
        static let author    = ["author","creator","speaker"]
        static let released  = ["releaseDate","release_date","published_at"]
        static let score     = ["score"]
        static let duration  = ["duration"]
        static let description = ["description"]
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: AnyCodingKey.self)

        guard let id = try c.decodeLossyString(any: Synonyms.id),
              let title = try c.decodeLossyString(any: Synonyms.title) else {
            throw DecodingError.dataCorrupted(.init(
                codingPath: decoder.codingPath,
                debugDescription: "Missing required id/title (checked \(Synonyms.id) & \(Synonyms.title))"
            ))
        }
        self.id = id
        self.title = title

        if let img = try c.decodeLossyString(any: Synonyms.image) {
            self.imageURL = URL(string: img)
        } else {
            self.imageURL = nil
        }

        self.authorName = try c.decodeIfPresent(String.self, any: Synonyms.author)
        self.releaseDate = try c.decodeIfPresent(String.self, any: Synonyms.released)
        self.score      = try c.decodeIfPresent(LossyString.self, any: Synonyms.score)
        self.duration = try c.decodeIfPresent(LossyString.self, any: Synonyms.duration)
        self.description = try c.decodeIfPresent(String.self, any: Synonyms.description)
    }

    public func encodeCommon(into c: inout KeyedEncodingContainer<AnyCodingKey>, idKey: String) throws {
        try c.encode(id, forKey: .key(idKey))
        try c.encode(title, forKey: .key("title"))
        if let imageURL { try c.encode(imageURL.absoluteString, forKey: .key("avatar_url")) }
        try c.encodeIfPresent(authorName, forKeyString: "author")
        try c.encodeIfPresent(releaseDate, forKeyString: "release_date")
        try c.encodeIfPresent(score?.wrappedValue, forKeyString: "score")
        try c.encodeIfPresent(duration?.wrappedValue, forKeyString: "duration")
        try c.encodeIfPresent(description, forKeyString: "description")
    }
}

