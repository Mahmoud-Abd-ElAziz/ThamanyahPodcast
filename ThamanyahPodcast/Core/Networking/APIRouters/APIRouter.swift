//
//  APIRouter.swift
//  ThamanyahPodcast
//
//  Created by Mahmoud Abd ElAziz on 12/09/2025.
//

import Foundation

enum AppAPIRouter:RequestConfigs {
    
    case home(page:Int?)
    case search(query:String)
    
    var path: APIEndpoints {
        switch self {
        case .home(let page):
            return .home(page: page)
        case .search(let text):
            return .search(query: text)
        }
    }
    
    var method: HTTPMethods {
        return .get
    }
    
    
    
    
    
}
