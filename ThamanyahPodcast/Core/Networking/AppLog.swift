//
//  AppLog.swift
//  CozyApp
//
//  Created by Mahmoud Abd ElAziz on 02/06/2024.
//

import Foundation

enum AppLog {
    @inline(__always)
    static func debug(_ message: String) {
#if DEBUG
        print("🐛", message)
#endif
    }
    @inline(__always)
    static func info(_ message: String) {
#if DEBUG
        print("ℹ️", message)
#endif
    }
    @inline(__always)
    static func warn(_ message: String) {
#if DEBUG
        print("⚠️", message)
#endif
    }
    @inline(__always)
    static func error(_ message: String) {
#if DEBUG
        print("❌", message)
#endif
    }
    /// Pretty preview for JSON/Data in DEBUG only
    @inline(__always)
    static func jsonPreview(_ data: Data, limit: Int = 500) {
#if DEBUG
        if let pretty = String(data: data, encoding: .utf8) {
            let preview = pretty.count > limit ? String(pretty.prefix(limit)) + "…" : pretty
            print("🧩 Payload preview:", preview)
        } else {
            print("🧩 Payload bytes:", data.count)
        }
#endif
    }
}
