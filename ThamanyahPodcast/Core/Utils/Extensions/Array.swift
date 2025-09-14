//
//  Array.swift
//  ThamanyahPodcast
//
//  Created by Mahmoud Abd ElAziz on 14/09/2025.
//

import Foundation

public extension Array {
    func chunked(into size: Int) -> [[Element]] {
        guard size > 0 else { return [] }
        var result: [[Element]] = []
        var i = 0
        while i < count {
            let j = Swift.min(i + size, count)
            result.append(Array(self[i..<j]))
            i = j
        }
        return result
    }
}
