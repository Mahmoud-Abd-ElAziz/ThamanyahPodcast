//
//  AudioBook.swift
//  ThamanyahPodcast
//
//  Created by Mahmoud Abd ElAziz on 12/09/2025.
//

import Foundation

public struct AudioBook: MediaLike {
    public let common: MediaCommon
    @LossyString public var chapters: String = ""

    public init(from decoder: Decoder) throws {
        common = try MediaCommon(from: decoder)
        let c = try decoder.container(keyedBy: AnyCodingKey.self)
        _chapters.wrappedValue = try c.decodeLossyString(any: ["chapters","chapter_count"]) ?? ""
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: AnyCodingKey.self)
        try common.encodeCommon(into: &c, idKey: "audiobook_id")
        try c.encodeIfPresent(chapters.isEmpty ? nil : chapters, forKeyString: "chapters")
    }
}
