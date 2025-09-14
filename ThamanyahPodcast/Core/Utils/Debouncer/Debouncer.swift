//
//  Debouncer.swift
//  HR-Hub
//
//  Created by Mahmoud Abd ElAziz on 04/08/2024.
//

import Foundation

public actor Debouncer {
    
    private var task: Task<Void, Never>?
    
    public init() {}
    
    public func debounce(milliseconds: UInt64, operation: @escaping @Sendable () async -> Void) {
        task?.cancel()
        task = Task { [milliseconds] in
            do { try await Task.sleep(nanoseconds: milliseconds * 1_000_000) } catch { return }
            await operation()
        }
    }
    
    public func cancel() {
        task?.cancel()
    }
}

// MARK: - Debouncer Abstraction (for production & tests)
public protocol DebouncerType {
    func schedule(milliseconds: UInt64, _ operation: @escaping @Sendable () async -> Void) async
    func cancel() async
}

/// Default adapter that wraps the concrete `Debouncer` actor.
public struct DefaultDebouncerAdapter: DebouncerType {
    private let base = Debouncer()
    public init() {}
    public func schedule(milliseconds: UInt64, _ operation: @escaping @Sendable () async -> Void) async {
        await base.debounce(milliseconds: milliseconds, operation: operation)
    }
    public func cancel() async { await base.cancel() }
}

/// Test helper – runs operations immediately (no delay) for deterministic tests.
public struct ImmediateDebouncer: DebouncerType {
    public init() {}
    public func schedule(milliseconds: UInt64, _ operation: @escaping @Sendable () async -> Void) async {
        await operation()
    }
    public func cancel() async {}
}
