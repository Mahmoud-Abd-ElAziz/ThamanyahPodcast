//
//  APIClient.swift
//  CozyApp
//
//  Created by Mahmoud Abd ElAziz on 02/06/2024.
//

import Foundation


protocol APIClient {
    func get<T: Decodable>(for reqConfigs: RequestConfigs, with response: T.Type) async throws -> T
}

extension APIClient {
    func get<T>(for reqConfigs: RequestConfigs, with response: T.Type) async throws -> T where T: Decodable {
        guard let builtRequest = RequestBuilder.build(with: reqConfigs) else {
            throw APIError.invalidResponse
        }

        let session = URLSessionManager.shared.session
        do {
            let (data, urlResponse) = try await session.data(for: builtRequest)
            return try ResponseDecoder.decodeResponse(data: data, response: urlResponse)
        } catch let e as APIError {
            throw e
        } catch let e as URLError {
            throw APIError.transport(e)
        } catch {
            throw APIError.transport(URLError(.unknown))
        }
    }
}

// MARK: - Request builder
enum RequestBuilder {
    static func build(with requestConfig: RequestConfigs) -> URLRequest? {
        guard let url = URL(string: requestConfig.urlString) else { return nil }
        let components = URLComponents(url: url, resolvingAgainstBaseURL: true)
        guard let finalURL = components?.url else { return nil }

        var request = URLRequest(url: finalURL)
        request.httpMethod = requestConfig.method.rawValue

        var headers = requestConfig.headers
        if headers["Accept"] == nil { headers["Accept"] = "application/json" }
        request.allHTTPHeaderFields = headers
        return request
    }
}

// MARK: - Response decoder
struct ResponseDecoder {
    static func decodeResponse<T: Decodable>(data: Data, response: URLResponse) throws -> T {
        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIError.invalidResponse
        }
        switch httpResponse.statusCode {
        case 200..<300:
            let contentType = httpResponse.value(forHTTPHeaderField: "Content-Type")?.lowercased()
            #if DEBUG
            if let contentType { AppLog.info("Content-Type: \(contentType)") }
            #endif
            if let contentType, contentType.contains("text/html"),
               let str = String(data: data, encoding: .utf8) {
                throw APIError.customMsg("Expected JSON but received HTML: \(str.prefix(120))…")
            }
            return try decodeData(data)
        case 400...499:
            if let message = parseServerMessage(from: data) {
                throw APIError.customMsg(message)
            }
            throw APIError.badStatus(httpResponse.statusCode, data)
        case 500...599:
            throw APIError.badStatus(httpResponse.statusCode, data)
        default:
            throw APIError.badStatus(httpResponse.statusCode, data)
        }
    }

    private static func decodeData<T: Decodable>(_ data: Data) throws -> T {
        // Shared date / float strategies
        func configure(_ decoder: JSONDecoder) {
            decoder.nonConformingFloatDecodingStrategy = .convertFromString(
                positiveInfinity: "Infinity",
                negativeInfinity: "-Infinity",
                nan: "NaN"
            )
            decoder.dateDecodingStrategy = .custom { decoder in
                let container = try decoder.singleValueContainer()
                // String dates (ISO8601 with/without fractional seconds, RFC3339, plain date)
                if let s = try? container.decode(String.self) {
                    let isoFS = ISO8601DateFormatter()
                    isoFS.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
                    if let d = isoFS.date(from: s) { return d }
                    let iso = ISO8601DateFormatter()
                    iso.formatOptions = [.withInternetDateTime]
                    if let d = iso.date(from: s) { return d }
                    let rfc = DateFormatter()
                    rfc.locale = Locale(identifier: "en_US_POSIX")
                    rfc.timeZone = TimeZone(secondsFromGMT: 0)
                    rfc.dateFormat = "yyyy-MM-dd'T'HH:mm:ssXXXXX"
                    if let d = rfc.date(from: s) { return d }
                    let df = DateFormatter()
                    df.locale = Locale(identifier: "en_US_POSIX")
                    df.timeZone = TimeZone(secondsFromGMT: 0)
                    df.dateFormat = "yyyy-MM-dd"
                    if let d = df.date(from: s) { return d }
                }
                // Numeric timestamps (seconds / milliseconds)
                if let seconds = try? container.decode(Double.self) {
                    let v = seconds > 3_000_000_000 ? seconds / 1000.0 : seconds
                    return Date(timeIntervalSince1970: v)
                }
                if let int = try? container.decode(Int.self) {
                    let v = int > 3_000_000_000 ? Double(int) / 1000.0 : Double(int)
                    return Date(timeIntervalSince1970: v)
                }
                throw DecodingError.dataCorruptedError(in: container, debugDescription: "Unsupported date format")
            }
        }

        do {
            let decoder1 = JSONDecoder()
            decoder1.keyDecodingStrategy = .convertFromSnakeCase
            configure(decoder1)
            return try decoder1.decode(T.self, from: data)
        } catch let e1 as DecodingError {
            #if DEBUG
            AppLog.error("Decoding (convertFromSnakeCase) failed: \(e1)")
            #endif
            do {
                let decoder2 = JSONDecoder()
                decoder2.keyDecodingStrategy = .useDefaultKeys
                configure(decoder2)
                let value = try decoder2.decode(T.self, from: data)
                #if DEBUG
                print("✅ Decoding succeeded with .useDefaultKeys fallback")
                #endif
                return value
            } catch let e2 {
                #if DEBUG
                AppLog.jsonPreview(data)
                #endif
                // Prefer the most recent error, but keep original in context
                throw APIError.decoding(e2)
            }
        } catch {
            throw APIError.decoding(error)
        }
    }

    static func parseServerMessage(from data: Data?) -> String? {
        guard let data, !data.isEmpty else { return nil }
        if let str = String(data: data, encoding: .utf8), str.first == "<" {
            return nil
        }
        guard let obj = try? JSONSerialization.jsonObject(with: data, options: []) as? [String: Any] else { return nil }
        if let msg = obj["message"] as? String, !msg.isEmpty { return msg }
        if let err = obj["error"] as? [String: Any], let msg = err["message"] as? String, !msg.isEmpty { return msg }
        if let detail = obj["detail"] as? String, !detail.isEmpty { return detail }
        return nil
    }
}
