//
//  AsyncTestHelpers.swift
//  HR-Hub
//
//  Created by Mahmoud Abd ElAziz on 04/08/2024.
//

import Foundation
import XCTest

public func waitMilliseconds(_ ms: UInt64) async {
    try? await Task.sleep(nanoseconds: ms * 1_000_000)
}

@MainActor
public func assertEventually(_ timeoutMs: UInt64 = 1500, file: StaticString = #filePath, line: UInt = #line, _ predicate: @escaping () -> Bool) async {
    let start = Date()
    while Date().timeIntervalSince(start) < Double(timeoutMs) / 1000.0 {
        if predicate() { return }
        try? await Task.sleep(nanoseconds: 20_000_00)
    }
    XCTFail("Condition not met within timeout", file: file, line: line)
}
