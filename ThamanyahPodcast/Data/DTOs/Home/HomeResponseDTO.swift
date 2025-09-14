//
//  HomeResponseDTO.swift
//  ThamanyahPodcast
//
//  Created by Mahmoud Abd ElAziz on 12/09/2025.
//

import Foundation

public struct HomeResponseDTO: Codable {
    public let sections: [HomeSectionDTO]
    public let pagination: PaginationDTO?
}
