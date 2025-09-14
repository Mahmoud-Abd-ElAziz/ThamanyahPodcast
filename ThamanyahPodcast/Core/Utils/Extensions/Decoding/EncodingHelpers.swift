//
//  EncodingHelpers.swift
//  HR-Hub
//
//  Created by Mahmoud Abd ElAziz on 04/08/2024.
//

import Foundation

public extension KeyedEncodingContainer where K == AnyCodingKey {
    mutating func encodeIfPresent<T: Encodable>(_ value: T?, forKeyString key: String) throws {
        if let value { try encode(value, forKey: .key(key)) }
    }
}

