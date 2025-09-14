//
//  AnyCodingKey.swift
//  HR-Hub
//
//  Created by Mahmoud Abd ElAziz on 04/08/2024.
//


import Foundation

public struct AnyCodingKey: CodingKey {
    public var stringValue: String
    public var intValue: Int? { nil }
    public init?(stringValue: String) { self.stringValue = stringValue }
    public init?(intValue: Int) { return nil }
}

public extension AnyCodingKey {
    static func key(_ s: String) -> AnyCodingKey { AnyCodingKey(stringValue: s)! }
}
