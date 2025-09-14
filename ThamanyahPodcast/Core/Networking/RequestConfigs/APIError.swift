//
//  APIError.swift
//  CozyApp
//
//  Created by Mahmoud Abd ElAziz on 02/06/2024.
//

import Foundation
// MARK: - APIError
public enum APIError: Error, Equatable {
    case invalidResponse
    case badStatus(Int, Data?)
    case decoding(Error)
    case transport(URLError)
    case customMsg(String)

    public static func == (lhs: APIError, rhs: APIError) -> Bool {
        switch (lhs, rhs) {
        case (.invalidResponse, .invalidResponse):
            return true
        case (.badStatus(let l, _), .badStatus(let r, _)):
            return l == r
        case (.decoding(let le), .decoding(let re)):
            let ln = le as NSError
            let rn = re as NSError
            return ln.domain == rn.domain && ln.code == rn.code
        case (.transport(let le), .transport(let re)):
            return le.code == re.code
        case (.customMsg(let l), .customMsg(let r)):
            return l == r
        default:
            return false
        }
    }
}

extension APIError: LocalizedError {
    public var errorDescription: String? {
        switch self {
        case .transport(let e):
            switch e.code {
            case .notConnectedToInternet, .networkConnectionLost:
                return NSLocalizedString("error.offline", comment: "")
            case .timedOut:
                return NSLocalizedString("error.timeout", comment: "")
            default:
                return NSLocalizedString("error.transport", comment: "")
            }
        case .badStatus(let code, let data):
            if let message = ResponseDecoder.parseServerMessage(from: data) {
                return message
            }
            switch code {
            case 401: return NSLocalizedString("error.unauthorized", comment: "")
            case 404: return NSLocalizedString("error.notFound", comment: "")
            case 500...599: return NSLocalizedString("error.server", comment: "")
            default: return NSLocalizedString("error.badStatus", comment: "")
            }
        case .invalidResponse:
            return NSLocalizedString("error.invalidResponse", comment: "")
        case .decoding:
            return NSLocalizedString("error.decoding", comment: "")
        case .customMsg(let m):
            return m
        }
    }
}
