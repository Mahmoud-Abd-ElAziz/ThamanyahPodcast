//
//  SaarchView.swift
//  ThamanyahPodcast
//
//  Created by Mahmoud Abd ElAziz on 14/09/2025.
//

import SwiftUI

struct SearchView: View {
    @StateObject var vm: SearchViewModel
    
    init(viewModel: SearchViewModel) {
        _vm = StateObject(wrappedValue: viewModel)
    }
    
    var body: some View {
        VStack(spacing: 12) {
            SearchBar(text: $vm.query, onSubmit: vm.searchNow, onClear: vm.clear)
            viewContent
                .blackScrollBackground()
        }
        .toolbar(.hidden, for: .tabBar)
        .navigationBarTitleDisplayMode(.inline)
        .blackScrollBackground()
    }
    
    @ViewBuilder private var viewContent: some View {
        switch vm.state {
        case .idle:
            placeholder
        case .loading:
            ScrollView { placeholder.redacted(reason: .placeholder) }
        case .ready:
            if vm.resultsSections.isEmpty {
                emptyResults
            } else {
                ScrollView {
                    VStack(alignment: .leading, spacing: 8) {
                        ForEach(vm.resultsSections) { section in
                            SectionRenderer(section: section)
                        }
                    }
                }
            }
        case .error(let msg):
            TryAgainView(message: msg, retryTitle: "Try again", retry: {
                vm.searchNow()
            })
        }
    }
    
    private var placeholder: some View {
        VStack(alignment: .center, spacing: 12) {
            Image(systemName: "text.magnifyingglass")
                .font(.largeTitle)
                .symbolRenderingMode(.hierarchical)
                .foregroundStyle(.white.opacity(0.6))
            Text("Search...")
                .ibm(16)
                .foregroundStyle(.white.opacity(0.5))
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .padding(.top, 60)
    }
    
    private var emptyResults: some View {
        VStack(spacing: 12) {
            Image(systemName: "magnifyingglass")
                .font(.largeTitle)
                .symbolRenderingMode(.hierarchical)
                .foregroundStyle(.white.opacity(0.6))
            Text("No Results Found")
                .ibm(13)
                .foregroundStyle(.white.opacity(0.6))
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(.top, 60)
    }
}
#Preview {
    SearchView(viewModel: DI.shared.makeSearchViewModel())
}
