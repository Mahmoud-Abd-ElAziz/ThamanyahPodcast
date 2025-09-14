//
//  AnyCodingKey.swift
//  HR-Hub
//
//  Created by Mahmoud Abd ElAziz on 04/08/2024.
//

import Foundation
import SwiftUI
import UIKit
import ImageIO

// MARK: - In-Memory Image Cache (thread-safe via actor)
public protocol ImageCaching: Sendable {
    subscript(_ url: URL) -> Data? { get set }
}

public actor DefaultImageCache: @preconcurrency ImageCaching {
    private let cache = NSCache<NSURL, NSData>()
    public init(countLimit: Int = 300, memoryLimitBytes: Int = 64 * 1024 * 1024) {
        cache.countLimit = countLimit
        cache.totalCostLimit = memoryLimitBytes
    }
    public subscript(_ url: URL) -> Data? {
        get { (cache.object(forKey: url as NSURL) as Data?) }
        set {
            if let data = newValue {
                let nsData = data as NSData
                cache.setObject(nsData, forKey: url as NSURL, cost: data.count)
            } else {
                cache.removeObject(forKey: url as NSURL)
            }
        }
    }
}

// MARK: - Shared Cache
public enum ImageCaches {
    public static let shared = DefaultImageCache()
}

// MARK: - Helpers
fileprivate extension URLRequest {
    var cacheKey: String {
        let urlS = self.url?.absoluteString ?? ""
        let headersS = (self.allHTTPHeaderFields ?? [:])
            .sorted { $0.key < $1.key }
            .map { "\($0.key)=\($0.value)" }
            .joined(separator: "&")
        return urlS + "|" + headersS
    }
}

// MARK: - Networking & Image Helpers
fileprivate enum NetworkError: Error {
    case httpStatus(Int)
}

fileprivate func isRetryable(_ error: Error) -> Bool {
    if let urlError = error as? URLError {
        switch urlError.code {
        case .timedOut, .cannotFindHost, .cannotConnectToHost, .networkConnectionLost,
             .dnsLookupFailed, .notConnectedToInternet, .resourceUnavailable:
            return true
        default:
            return false
        }
    }
    if case let NetworkError.httpStatus(code) = error, (500...599).contains(code) {
        return true
    }
    return false
}

/// Downsample large images to reduce memory usage before creating UIImage.
fileprivate func downsampledImage(data: Data, maxDimension: CGFloat, scale: CGFloat) -> UIImage? {
    guard let source = CGImageSourceCreateWithData(data as CFData, nil) else { return nil }
    let options: [CFString: Any] = [
        kCGImageSourceCreateThumbnailFromImageAlways: true,
        kCGImageSourceShouldCacheImmediately: true,
        kCGImageSourceCreateThumbnailWithTransform: true,
        kCGImageSourceThumbnailMaxPixelSize: Int(maxDimension * scale)
    ]
    guard let cgImage = CGImageSourceCreateThumbnailAtIndex(source, 0, options as CFDictionary) else { return nil }
    return UIImage(cgImage: cgImage, scale: scale, orientation: .up)
}

// MARK: - URLSession with disk cache enabled
fileprivate extension URLSession {
    static let cached: URLSession = {
        let config = URLSessionConfiguration.default
        // 50MB memory / 200MB disk
        config.urlCache = URLCache(
            memoryCapacity: 50 * 1024 * 1024,
            diskCapacity: 200 * 1024 * 1024,
            directory: nil
        )
        config.requestCachePolicy = .returnCacheDataElseLoad
        return URLSession(configuration: config)
    }()
}

// MARK: - Loader
@MainActor
final class RemoteImageLoader: ObservableObject {
    enum State: Equatable {
        case idle
        case loading
        case success(UIImage)
        case failure(String)
        
        static func == (lhs: State, rhs: State) -> Bool {
            switch (lhs, rhs) {
            case (.idle, .idle), (.loading, .loading): return true
            case (.failure(let a), .failure(let b)): return a == b
            case (.success(let a), .success(let b)): return a === b
            default: return false
            }
        }
    }
    
    @Published private(set) var state: State = .idle
    private var task: Task<Void, Never>?

    private let cache: any ImageCaching
    private let maxPixelDimension: CGFloat?
    private let retryCount: Int
    private let retryBaseDelay: TimeInterval

    init(cache: any ImageCaching, maxPixelDimension: CGFloat?, retryCount: Int, retryBaseDelay: TimeInterval) {
        self.cache = cache
        self.maxPixelDimension = maxPixelDimension
        self.retryCount = retryCount
        self.retryBaseDelay = retryBaseDelay
    }
    
    func load(from request: URLRequest) {
        cancel()
        state = .loading

        // Capture Sendable pieces only to avoid sendability warnings in detached task
        let url = request.url
        let headers = request.allHTTPHeaderFields ?? [:]
        let cachePolicy = request.cachePolicy
        let timeout = request.timeoutInterval

        // Keep a local reference to the cache actor to use outside the MainActor
        var cache = self.cache

        // Capture needed sendable values
        let retryCount = self.retryCount
        let retryBaseDelay = self.retryBaseDelay
        let maxPixelDimension = self.maxPixelDimension
        let screenScale = UIScreen.main.scale

        task = Task.detached { [weak self] in
            guard let url = url else {
                await MainActor.run { self?.state = .failure("Invalid URL.") }
                return
            }

            // 1) Serve from in-memory actor cache if available
            if let cachedData = await cache[url] {
                let maxDim = maxPixelDimension
                let scale = screenScale
                await MainActor.run {
                    let decoded: UIImage?
                    if let maxDim {
                        decoded = downsampledImage(data: cachedData, maxDimension: maxDim, scale: scale)
                    } else {
                        decoded = UIImage(data: cachedData)
                    }
                    if let image = decoded {
                        self?.state = .success(image)
                    } else {
                        self?.state = .failure("Invalid image data.")
                    }
                }
                return
            }

            // 2) Build a fresh URLRequest off-main to avoid capturing a non-Sendable request
            var req = URLRequest(url: url)
            req.allHTTPHeaderFields = headers
            req.cachePolicy = cachePolicy
            req.timeoutInterval = timeout

            var attempt = 0
            var delay = retryBaseDelay

            while true {
                do {
                    // 3) Fetch bytes (suspends off the MainActor)
                    let (data, response) = try await URLSession.cached.data(for: req)
                    if Task.isCancelled { return }

                    if let http = response as? HTTPURLResponse, (500...599).contains(http.statusCode) {
                        throw NetworkError.httpStatus(http.statusCode)
                    }

                    // 4) Populate cache (store bytes) then decode on MainActor
                    await cache[url] = data
                    await MainActor.run {
                        let decoded: UIImage?
                        if let maxDim = maxPixelDimension {
                            decoded = downsampledImage(data: data, maxDimension: maxDim, scale: screenScale)
                        } else {
                            decoded = UIImage(data: data)
                        }
                        if let image = decoded {
                            self?.state = .success(image)
                        } else {
                            self?.state = .failure("Invalid image data.")
                        }
                    }
                    return
                } catch {
                    if Task.isCancelled { return }
                    if attempt < retryCount, isRetryable(error) {
                        let nanoseconds = UInt64((delay * 1_000_000_000).rounded())
                        try? await Task.sleep(nanoseconds: nanoseconds)
                        attempt += 1
                        delay *= 2
                        continue
                    } else {
                        await MainActor.run { self?.state = .failure(error.localizedDescription) }
                        return
                    }
                }
            }
        }
    }
    
    func cancel() {
        task?.cancel()
        task = nil
    }
    
    deinit {
        Task { @MainActor in
            self.cancel()
        }
    }
}

// MARK: - Shimmer Placeholder
public struct ShimmerView: View {
    @State private var phase: CGFloat = 0
    public init() {}
    public var body: some View {
        RoundedRectangle(cornerRadius: 12)
            .fill(.gray.opacity(0.2))
            .overlay(
                LinearGradient(
                    gradient: Gradient(stops: [
                        .init(color: .white.opacity(0.0), location: 0.3),
                        .init(color: .white.opacity(0.6), location: 0.5),
                        .init(color: .white.opacity(0.0), location: 0.7),
                    ]),
                    startPoint: .leading, endPoint: .trailing
                )
                .mask(RoundedRectangle(cornerRadius: 12))
                .offset(x: phase)
            )
            .onAppear {
                withAnimation(.linear(duration: 1.2).repeatForever(autoreverses: false)) {
                    phase = 240
                }
            }
    }
}

// MARK: - Reusable Async Image
/// A reusable, cache-aware async image view for SwiftUI (iOS 15+), designed for Swift 6 strict concurrency.
/// - Caching: in-memory (actor) + respects URLCache for disk.
/// - Concurrency: heavy work off-main; UI updates on MainActor.
/// - Clean API: configurable headers, cache policy, downsampling, and retry.
public struct AppAsyncImage<Content: View,
                            Placeholder: View,
                            Failure: View>: View {
    private let request: URLRequest?
    private let content: (Image) -> Content
    private let placeholder: () -> Placeholder
    private let failure: (String) -> Failure
    private let cache: any ImageCaching
    private let cachePolicy: URLRequest.CachePolicy
    private let maxPixelDimension: CGFloat?
    private let retryCount: Int
    private let retryBaseDelay: TimeInterval

    @StateObject private var loader: RemoteImageLoader

    public init(
        url: URL?,
        cache: any ImageCaching = ImageCaches.shared,
        headers: [String: String] = [:],
        cachePolicy: URLRequest.CachePolicy = .useProtocolCachePolicy,
        maxPixelDimension: CGFloat? = 1024,
        retryCount: Int = 2,
        retryBaseDelay: TimeInterval = 0.35,
        @ViewBuilder content: @escaping (Image) -> Content,
        @ViewBuilder placeholder: @escaping () -> Placeholder = { ShimmerView() },
        @ViewBuilder failure: @escaping (String) -> Failure = { msg in
            VStack(spacing: 6) {
                Image(systemName: "photo")
                Text(msg).font(.footnote).multilineTextAlignment(.center)
            }
            .padding(8)
            .background(.gray.opacity(0.1), in: RoundedRectangle(cornerRadius: 12))
        }
    ) {
        self.cachePolicy = cachePolicy
        self.maxPixelDimension = maxPixelDimension
        self.retryCount = retryCount
        self.retryBaseDelay = retryBaseDelay
        if let url {
            var req = URLRequest(url: url)
            headers.forEach { req.setValue($1, forHTTPHeaderField: $0) }
            req.cachePolicy = self.cachePolicy
            self.request = req
        } else {
            self.request = nil
        }
        self.cache = cache
        self.content = content
        self.placeholder = placeholder
        self.failure = failure
        _loader = StateObject(wrappedValue: RemoteImageLoader(
            cache: cache,
            maxPixelDimension: maxPixelDimension,
            retryCount: retryCount,
            retryBaseDelay: retryBaseDelay
        ))
    }

    public init(
        request: URLRequest,
        cache: any ImageCaching = ImageCaches.shared,
        cachePolicy: URLRequest.CachePolicy = .useProtocolCachePolicy,
        maxPixelDimension: CGFloat? = 1024,
        retryCount: Int = 2,
        retryBaseDelay: TimeInterval = 0.35,
        @ViewBuilder content: @escaping (Image) -> Content,
        @ViewBuilder placeholder: @escaping () -> Placeholder = { ShimmerView() },
        @ViewBuilder failure: @escaping (String) -> Failure = { msg in
            VStack(spacing: 6) {
                Image(systemName: "photo")
                Text(msg).font(.footnote).multilineTextAlignment(.center)
            }
            .padding(8)
            .background(.gray.opacity(0.1), in: RoundedRectangle(cornerRadius: 12))
        }
    ) {
        self.cachePolicy = cachePolicy
        self.maxPixelDimension = maxPixelDimension
        self.retryCount = retryCount
        self.retryBaseDelay = retryBaseDelay
        self.request = request
        self.cache = cache
        self.content = content
        self.placeholder = placeholder
        self.failure = failure
        _loader = StateObject(wrappedValue: RemoteImageLoader(
            cache: cache,
            maxPixelDimension: maxPixelDimension,
            retryCount: retryCount,
            retryBaseDelay: retryBaseDelay
        ))
    }

    public var body: some View {
        Group {
            switch loader.state {
            case .idle, .loading:
                placeholder()
                    .transition(.opacity)
            case .failure(let message):
                failure(message)
                    .transition(.opacity)
            case .success(let uiImage):
                content(Image(uiImage: uiImage).renderingMode(.original))
                    .transition(.opacity.combined(with: .scale))
            }
        }
        .task(id: request?.cacheKey) { @MainActor in
            if let request { loader.load(from: request) }
        }
        .onDisappear {
            Task { @MainActor in
                loader.cancel()
            }
        }
    }
}

// MARK: - Convenience Initializer from String
public extension AppAsyncImage {
    init(
        urlString: String?,
        cache: any ImageCaching = ImageCaches.shared,
        headers: [String: String] = [:],
        cachePolicy: URLRequest.CachePolicy = .useProtocolCachePolicy,
        maxPixelDimension: CGFloat? = 1024,
        retryCount: Int = 2,
        retryBaseDelay: TimeInterval = 0.35,
        @ViewBuilder content: @escaping (Image) -> Content,
        @ViewBuilder placeholder: @escaping () -> Placeholder = { ShimmerView() },
        @ViewBuilder failure: @escaping (String) -> Failure = { msg in
            VStack(spacing: 6) {
                Image(systemName: "photo")
                Text(msg).font(.footnote).multilineTextAlignment(.center)
            }
            .padding(8)
            .background(.gray.opacity(0.1), in: RoundedRectangle(cornerRadius: 12))
        }
    ) {
        self.init(
            url: urlString.flatMap(URL.init(string:)),
            cache: cache,
            headers: headers,
            cachePolicy: cachePolicy,
            maxPixelDimension: maxPixelDimension,
            retryCount: retryCount,
            retryBaseDelay: retryBaseDelay,
            content: content,
            placeholder: placeholder,
            failure: failure
        )
    }
}

// MARK: - Image Styling Helpers (sane defaults)
public extension Image {
    /// Fill-style card with rounded corners, border, and subtle shadow.
    func remoteCardStyle() -> some View {
        self
            .resizable()
            .scaledToFill()
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .strokeBorder(.black.opacity(0.08))
            )
            .shadow(radius: 2, y: 1)
    }

    /// Fit-style variant if you ever need to preserve aspect without cropping.
    func remoteFitStyle() -> some View {
        self
            .resizable()
            .scaledToFit()
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .strokeBorder(.black.opacity(0.08))
            )
            .shadow(radius: 2, y: 1)
    }
}

// MARK: - Preview / Usage
struct AppAsyncImage_Previews: PreviewProvider {
    static var previews: some View {
        VStack(spacing: 16) {
            AppAsyncImage(
                urlString: "https://picsum.photos/400/240"
            ) { img in
                img.remoteCardStyle()
                    .frame(width: 320, height: 180)
                    .animation(.easeInOut(duration: 0.25), value: UUID())
            }
            
            // With headers (e.g., Authorization) & custom placeholder/failure
            AppAsyncImage(
                urlString: "https://example.com/protected.jpg",
                headers: ["Authorization": "Bearer <token>"]
            ) { img in
                img.resizable().scaledToFit().frame(height: 120).clipShape(RoundedRectangle(cornerRadius: 12))
            } placeholder: {
                ShimmerView().frame(height: 120)
            } failure: { _ in
                HStack(spacing: 8) {
                    Image(systemName: "wifi.exclamationmark")
                    Text("Image unavailable")
                }
                .font(.footnote)
                .padding(10)
                .background(.red.opacity(0.08), in: RoundedRectangle(cornerRadius: 12))
            }
        }
        .padding()
    }
}
