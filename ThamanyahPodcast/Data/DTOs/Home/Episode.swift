//
//  Episode.swift
//  ThamanyahPodcast
//
//  Created by Mahmoud Abd ElAziz on 12/09/2025.
//

import Foundation

public struct Episode: MediaLike {
    public let common: MediaCommon
    @LossyString public var durationSeconds: String = ""

    public init(from decoder: Decoder) throws {
        common = try MediaCommon(from: decoder)
        let c = try decoder.container(keyedBy: AnyCodingKey.self)
        _durationSeconds.wrappedValue = try c.decodeLossyString(any: ["duration","duration_seconds"]) ?? ""
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: AnyCodingKey.self)
        try common.encodeCommon(into: &c, idKey: "episode_id")
        try c.encodeIfPresent(durationSeconds.isEmpty ? nil : durationSeconds, forKeyString: "duration")
    }
}
