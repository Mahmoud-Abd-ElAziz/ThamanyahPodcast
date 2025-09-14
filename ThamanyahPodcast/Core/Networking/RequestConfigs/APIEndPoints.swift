//
//  APIEndPoints.swift
//  ThamanyahPodcast
//
//  Created by Mahmoud Abd ElAziz on 11/09/2025.
//

import Foundation

enum APIEndpoints {
    case home(page:Int?)
    case search(query:String)
    
    var path: String {
        switch self {
        case .home(let page):
            return "https://api-v2-b2sit6oh3a-uc.a.run.app/home_sections?page=\(page ?? 1)"
        case .search(let text):
            return "https://mock.apidog.com/m1/735111-711675-default/search?q=\(text)"
        }
    }
    
    
}
