//
//  ThamanyahPodcastApp.swift
//  ThamanyahPodcast
//
//  Created by Mahmoud Abd ElAziz on 11/09/2025.
//

import SwiftUI

@main
struct ThamanyahPodcastApp: App {
    
    let appDi: DI = DI.shared
    
    var body: some Scene {
        WindowGroup {
            MainTabView(homeUC: appDi.homeUsecase,searchUC: appDi.searchUsecase)
                .preferredColorScheme(.dark)
                .blackBars()
//            HomeView(viewModel: appDi.makeHomeViewModel())
//                .preferredColorScheme(.dark)
//                .appBackground()
//                .blackBars()
        }
    }
    
}
