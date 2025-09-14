//
//  AudioArticle.swift
//  ThamanyahPodcast
//
//  Created by Mahmoud Abd ElAziz on 12/09/2025.
//

import Foundation

public struct AudioArticle: MediaLike {
    public let common: MediaCommon
    public var durationSeconds: Int?

    public init(from decoder: Decoder) throws {
        common = try MediaCommon(from: decoder)
        let c = try decoder.container(keyedBy: AnyCodingKey.self)
        durationSeconds = try c.decodeIfPresent(Int.self, any: ["duration"]) // Int only here
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: AnyCodingKey.self)
        try common.encodeCommon(into: &c, idKey: "article_id")
        try c.encodeIfPresent(durationSeconds, forKeyString: "duration")
    }
}
