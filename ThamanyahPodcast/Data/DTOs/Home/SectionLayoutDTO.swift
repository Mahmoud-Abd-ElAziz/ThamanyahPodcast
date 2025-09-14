//
//  SectionLayoutDTO.swift
//  ThamanyahPodcast
//
//  Created by Mahmoud Abd ElAziz on 12/09/2025.
//

import Foundation

public enum SectionLayoutDTO: String, Codable {
    case square
    case grid
    case list
    case twoColumn = "two_column"
    case twoLinesGrid = "2_lines_grid"
    case bigSquare = "big square"
    case unknown

    public init(from decoder: Decoder) throws {
        let s = try decoder.singleValueContainer().decode(String.self)
        self = Self(rawValue: s) ?? .unknown
    }
}

