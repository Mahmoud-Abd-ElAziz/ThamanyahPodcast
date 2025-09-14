//
//  RequestConfigs.swift
//  CozyApp
//
//  Created by Mahmoud Abd ElAziz on 02/06/2024.
//

import Foundation

enum HTTPMethods: String {
    case get
    case post
    case put
    case delete
    case patch
}

protocol RequestConfigs {
    var path: APIEndpoints { get }
    var method: HTTPMethods { get }
    var headers: [String: String] { get }
}

extension RequestConfigs {
    
    var urlString: String {
        return path.path
    }
    
    var headers: [String: String] {
        var header: [String: String] = [:]
          header["Content-Type"] = "application/json"
          header["Accept"] = "application/json"
        return header
    }
}
