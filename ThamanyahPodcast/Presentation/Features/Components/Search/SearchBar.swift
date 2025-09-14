//
//  SearchBar.swift
//  ThamanyahPodcast
//
//  Created by Mahmoud Abd ElAziz on 14/09/2025.
//

import SwiftUI

struct SearchBar: View {
    
    @Binding var text: String
    var onSubmit: () -> Void
    var onClear: () -> Void
    @FocusState private var focused: Bool
    
    init(text: Binding<String>, onSubmit: @escaping () -> Void, onClear: @escaping () -> Void) {
        self._text = text
        self.onSubmit = onSubmit
        self.onClear = onClear
    }
    
    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass")
                .imageScale(.medium)
                .symbolRenderingMode(.hierarchical)
                .foregroundStyle(.white.opacity(0.6))
            TextField("", text: $text)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled(true)
                .submitLabel(.search)
                .focused($focused)
                .foregroundColor(.white)
                .placeholder(when: text.isEmpty) {
                    Text("Search for Episodes...")
                        .foregroundColor(.white.opacity(0.6))
                }
                .onSubmit(onSubmit)
                .ibm(16,color: .white)
            
            if !text.isEmpty {
                Button(action: { text = ""; onClear() }) {
                    Image(systemName: "xmark.circle.fill")
                        .imageScale(.medium)
                        .symbolRenderingMode(.hierarchical)
                        .foregroundStyle(.white.opacity(0.6))
                }
                .foregroundStyle(.white.opacity(0.6))
            }
        }
        .padding(.vertical, 10)
        .padding(.horizontal, 12)
        .background(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(Color(.gray.withAlphaComponent(0.2)))
        )
        .padding(.horizontal)
        .padding(.top, 8)
        .task { focused = true }
    }
}

#Preview {
    PreviewContainer()
}

private struct PreviewContainer: View {
    @State private var text = ""
    var body: some View {
        SearchBar(text: $text, onSubmit: {}, onClear: {})
            .padding()
            .previewLayout(.sizeThatFits)
    }

}

extension View {
    func placeholder<Content: View>(
        when shouldShow: Bool,
        alignment: Alignment = .leading,
        @ViewBuilder placeholder: () -> Content) -> some View {
        
        ZStack(alignment: alignment) {
            placeholder().opacity(shouldShow ? 1 : 0)
            self
        }
    }
}
