//
//  DiskCache.swift
//  ThamanyahPodcast
//
//  Created by Mahmoud Abd ElAziz on 11/09/2025.
//

import Foundation

protocol DiskCacheProtocol {
    func cachedData(for key: String) -> Data?
    func store(_ data: Data, for key: String)
}

final class DiskCacheImpl: DiskCacheProtocol {
    
    private let directory: URL
    private let fm = FileManager.default
    
    init(folderName: String = "DiskCache") {
        let base = fm.urls(for: .cachesDirectory, in: .userDomainMask).first!
        directory = base.appendingPathComponent(folderName, isDirectory: true)
        try? fm.createDirectory(at: directory, withIntermediateDirectories: true)
    }
    
    func cachedData(for key: String) -> Data? {
        let url = directory.appendingPathComponent(key.sanitized())
        return try? Data(contentsOf: url)
    }
    func store(_ data: Data, for key: String) {
        let url = directory.appendingPathComponent(key.sanitized())
        try? data.write(to: url, options: [.atomic])
    }
    
}

private extension String {
    func sanitized() -> String { replacingOccurrences(of: "[^A-Za-z0-9_.-]", with: "_", options: .regularExpression) }
}
