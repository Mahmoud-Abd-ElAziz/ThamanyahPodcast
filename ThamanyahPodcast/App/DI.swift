//
//  DI.swift
//  ThamanyahPodcast
//
//  Created by Mahmoud Abd ElAziz on 11/09/2025.
//

import Foundation

final class DI {
    static let shared = DI()

    let apiServices: APIServiceProtocol

    let homeRepository: HomeRepository
    let searchRepository: SearchRepository

    let homeUsecase: HomeUseCase
    let searchUsecase: SearchUseCase
    
    init() {
        apiServices = APIServiceImpl()

        self.homeRepository = HomeRepositoryImpl(api: apiServices)
        self.searchRepository = SearchRepositoryImpl(api: apiServices)
        
        self.homeUsecase = HomeUseCaseImpl(repo: homeRepository)
        self.searchUsecase = SearchUseCaseImpl(repo: searchRepository)
        
    }
}

@MainActor
extension DI {
    
     func makeHomeViewModel() -> HomeViewModel {
         HomeViewModel(homeUC: self.homeUsecase)
    }
    func makeSearchViewModel() -> SearchViewModel {
        SearchViewModel(searchUC: self.searchUsecase)
   }
   
    
}
