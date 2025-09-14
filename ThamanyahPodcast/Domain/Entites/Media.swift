//
//  Media.swift
//  ThamanyahPodcast
//
//  Created by Mahmoud Abd ElAziz on 13/09/2025.
//

import Foundation

public struct Media: Identifiable, Equatable {
    
    public enum Kind {
        case podcast, episode, audiobook, article
    }
    
    public let id: String
    public let kind: Kind
    public let title: String
    public let imageURL: URL?
    public let authorName: String?
    public let releaseDate: String?
    public let description: String?
    public let scope: String?
}
