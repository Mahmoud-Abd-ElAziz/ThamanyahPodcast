//
//  RemoteImage.swift
//  HR-Hub
//
//  Created by Mahmoud Abd ElAziz on 08/08/2024.
//

import SwiftUI

struct RemoteImage<Placeholder: View, Failure: View>: View {
    enum ContentMode { case fill, fit }
    
    let url: URL?
    var contentMode: ContentMode = .fill
    var cornerRadius: CGFloat? = nil
    var transaction: Transaction = Transaction(animation: .easeInOut(duration: 0.2))
    @ViewBuilder var placeholder: () -> Placeholder
    @ViewBuilder var failure: () -> Failure
    
    init(
        url: URL?,
        contentMode: ContentMode = .fill,
        cornerRadius: CGFloat? = nil,
        transaction: Transaction = Transaction(animation: .easeInOut(duration: 0.2)),
        @ViewBuilder placeholder: @escaping () -> Placeholder = { ProgressView() },
        @ViewBuilder failure: @escaping () -> Failure = { Image(systemName: "photo") }
    ) {
        self.url = url
        self.contentMode = contentMode
        self.cornerRadius = cornerRadius
        self.transaction = transaction
        self.placeholder = placeholder
        self.failure = failure
    }
    
    var body: some View {
        AsyncImage(url: url, transaction: transaction) { phase in
            switch phase {
            case .empty:
                placeholder()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            case .success(let image):
                Group {
                    switch contentMode {
                    case .fill:
                        image.resizable().scaledToFill()
                    case .fit:
                        image.resizable().scaledToFit()
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .clipped()
            case .failure:
                failure()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            @unknown default:
                placeholder()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: cornerRadius ?? 0, style: .continuous))
    }
    
}
