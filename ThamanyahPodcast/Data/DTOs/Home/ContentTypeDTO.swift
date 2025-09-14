//
//  ContentTypeDTO.swift
//  ThamanyahPodcast
//
//  Created by Mahmoud Abd ElAziz on 12/09/2025.
//


import Foundation

public enum ContentTypeDTO: String, Codable {
    case podcast
    case episode
    case audiobook
    case article
    case unknown

    public init(from decoder: Decoder) throws {
        let s = try decoder.singleValueContainer().decode(String.self)
        self = Self(rawValue: s) ?? .unknown
    }
}
