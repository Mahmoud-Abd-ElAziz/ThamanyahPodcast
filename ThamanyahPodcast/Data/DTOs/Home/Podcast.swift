//
//  Podcast.swift
//  ThamanyahPodcast
//
//  Created by Mahmoud Abd ElAziz on 12/09/2025.
//

import Foundation

public struct Podcast: MediaLike {
    public let common: MediaCommon
    @LossyString public var episodeCount: String = ""
    @LossyString public var priority: String = ""
    @LossyString public var popularityScore: String = ""

    public init(from decoder: Decoder) throws {
        common = try MediaCommon(from: decoder)
        let c = try decoder.container(keyedBy: AnyCodingKey.self)
        _episodeCount.wrappedValue = try c.decodeLossyString(any: ["episode_count"]) ?? ""
        _priority.wrappedValue = try c.decodeLossyString(any: ["priority"]) ?? ""
        _popularityScore.wrappedValue = try c.decodeLossyString(any: ["popularityScore","popularity_score"]) ?? ""
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: AnyCodingKey.self)
        try common.encodeCommon(into: &c, idKey: "podcast_id")
        try c.encodeIfPresent(episodeCount.isEmpty ? nil : episodeCount, forKeyString: "episode_count")
        try c.encodeIfPresent(priority.isEmpty ? nil : priority, forKeyString: "priority")
        try c.encodeIfPresent(popularityScore.isEmpty ? nil : popularityScore, forKeyString: "popularity_score")
    }
}
