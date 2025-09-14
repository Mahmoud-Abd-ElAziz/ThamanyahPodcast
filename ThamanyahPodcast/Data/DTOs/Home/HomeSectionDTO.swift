//
//  HomeSectionDTO.swift
//  ThamanyahPodcast
//
//  Created by Mahmoud Abd ElAziz on 12/09/2025.
//

import Foundation

public struct HomeSectionDTO: Codable {
    public let name: String
    public let type: SectionLayoutDTO
    public let contentType: ContentTypeDTO
    public var order: LossyString?
    public let content: [SectionItem]

    enum CodingKeys: String, CodingKey {
        case name
        case type
        case contentType = "content_type"
        case order
        case content
    }
}
