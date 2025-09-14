//
//  HomeView.swift
//  ThamanyahPodcast
//
//  Created by Mahmoud Abd ElAziz on 11/09/2025.
//

import SwiftUI

struct HomeView: View {
    @StateObject var vm: HomeViewModel
    let onSelectMedia: (Media) -> Void
    
    init(viewModel: HomeViewModel, onSelectMedia: @escaping (Media) -> Void = { _ in }) {
        _vm = StateObject(wrappedValue: viewModel)
        self.onSelectMedia = onSelectMedia
    }
    
    var body: some View {
        NavigationView {
            Group {
                switch vm.state {
                case .idle, .loading:
                    ScrollView {
                        skeleton
                    }.skeleton()
                    
                case .loaded:
                    ScrollView {
                        VStack(alignment: .leading, spacing: 20) {
                            HomeHeader(title: "هلا , محمود عبد العزيز ")
                            ForEach(vm.sections) { section in
                                SectionRenderer(section: section)
                            }
                        }
                    }
                case .error(let msg):
                    TryAgainView(message: msg) {
                        Task {
                            await vm.loadInitial()
                        }
                    }
                }
            }
            .navigationBarHidden(true)
            .toolbar(.hidden, for: .navigationBar)
            .safeAreaInset(edge: .bottom) {
                        Color.clear.frame(height: 16)
             }
            .task { await vm.loadInitial() }
            .blackScrollBackground()
            .loadingState(vm.state == .idle || vm.state == .loading)
        }
    }

    private var skeleton: some View {
        SkeletonList()
            .preferredColorScheme(.dark)
    }
    
}

#Preview {
    HomeView(viewModel: DI.shared.makeHomeViewModel())
}
