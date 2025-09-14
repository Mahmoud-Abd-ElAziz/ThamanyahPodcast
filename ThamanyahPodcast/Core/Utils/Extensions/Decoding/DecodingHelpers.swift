//
//  DecodingHelpers.swift
//  HR-Hub
//
//  Created by Mahmoud Abd ElAziz on 04/08/2024.
//

import Foundation

public extension KeyedDecodingContainer where K == AnyCodingKey {
    func firstPresentKey(_ keys: [String]) -> AnyCodingKey? {
        for k in keys {
            let key = AnyCodingKey.key(k)
            if contains(key) { return key }
        }
        return nil
    }

    func decodeIfPresent<T: Decodable>(_ type: T.Type, any keys: [String]) throws -> T? {
        for k in keys {
            let key = AnyCodingKey.key(k)
            if contains(key), let v = try decodeIfPresent(T.self, forKey: key) { return v }
        }
        return nil
    }

    /// String tolerant to numbers/bools
    func decodeLossyString(any keys: [String]) throws -> String? {
        for k in keys {
            let key = AnyCodingKey.key(k)
            guard contains(key) else { continue }
            if let s = try? decodeIfPresent(String.self, forKey: key) { return s }
            if let i = try? decodeIfPresent(Int.self, forKey: key)    { return String(i) }
            if let d = try? decodeIfPresent(Double.self, forKey: key) { return String(d) }
            if let b = try? decodeIfPresent(Bool.self, forKey: key)   { return String(b) }
        }
        return nil
    }
}

/// Decodes optional URL from a JSON string. Encodes back as string.
@propertyWrapper
struct DecodedURL: Codable {
    var wrappedValue: URL?

    init(wrappedValue: URL?) { self.wrappedValue = wrappedValue }

    init(from decoder: Decoder) throws {
        let c = try decoder.singleValueContainer()
        if let str = try? c.decode(String.self) {
            self.wrappedValue = URL(string: str)
        } else {
            self.wrappedValue = nil
        }
    }

    func encode(to encoder: Encoder) throws {
        var c = encoder.singleValueContainer()
        if let url = wrappedValue { try c.encode(url.absoluteString) }
        else { try c.encodeNil() }
    }
}

public extension ISO8601DateFormatter {
    static let fractional: ISO8601DateFormatter = {
        let f = ISO8601DateFormatter()
        f.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return f
    }()
}

