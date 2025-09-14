//
//  MainTabView.swift
//  ThamanyahPodcast
//
//  Created by Mahmoud Abd ElAziz on 14/09/2025.
//

import SwiftUI

private let kTabBarHeight: CGFloat = 64

public enum Tab {
    case home
    case search
    
    var icon:String {
        switch self {
        case .home : return "house.fill"
        case .search : return "magnifyingglass"
        }
    }
    
    var title:String {
        switch self {
        case .home : return "Home"
        case .search : return "Search"
        }
    }
}

struct MainTabView: View {
    
    @State private var selected: Tab = .home
    
    @StateObject private var homeVM: HomeViewModel
    @StateObject private var searchVM: SearchViewModel

    init(homeUC: HomeUseCase = HomeUseCaseImpl(),searchUC: SearchUseCase = SearchUseCaseImpl()) {
        _homeVM   = StateObject(wrappedValue: HomeViewModel(homeUC: homeUC))
        _searchVM = StateObject(wrappedValue: SearchViewModel(searchUC: searchUC))
    }
    
    var body: some View {
        ZStack {
            Group {
                switch selected {
                case .home:
                    HomeView(viewModel: homeVM)
                case .search:
                    SearchView(viewModel: searchVM)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(.background)
            .contentMargins(.bottom, kTabBarHeight + 30, for: .scrollContent)
            .safeAreaPadding(.bottom, kTabBarHeight+30)
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            TabBarView(selected: $selected)
                .frame(height: kTabBarHeight)
                .background(.clear)
        }
    }
    
}

#Preview {
    MainTabView()
}
