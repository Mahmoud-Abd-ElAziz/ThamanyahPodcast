//
//  LossyString.swift
//  HR-Hub
//
//  Created by Mahmoud Abd ElAziz on 04/08/2024.
//

import Foundation

/// Parse Received Object Types to String
@propertyWrapper
public struct LossyString: Codable {
    public var wrappedValue: String
    public init(wrappedValue: String = "") { self.wrappedValue = wrappedValue }

    public init(from decoder: Decoder) throws {
        let c = try decoder.singleValueContainer()
        if let s = try? c.decode(String.self)      { wrappedValue = s }
        else if let i = try? c.decode(Int.self)    { wrappedValue = String(i) }
        else if let d = try? c.decode(Double.self) { wrappedValue = String(d) }
        else if let b = try? c.decode(Bool.self)   { wrappedValue = String(b) }
        else { wrappedValue = "" }
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.singleValueContainer()
        try c.encode(wrappedValue)
    }
}
