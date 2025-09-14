//
//  TryAgainView.swift
//  HR-Hub
//
//  Created by Mahmoud Abd ElAziz on 08/08/2024.
//

import SwiftUI

struct TryAgainView: View {
    var message: String?
    var icon: String?
    var retryTitle: String?
    var retry: () -> Void

    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: icon ?? "exclamationmark.triangle.fill")
                .font(.largeTitle)
                .symbolRenderingMode(.hierarchical)
                .foregroundStyle(.white.opacity(0.9))
            Text(message ?? "")
                .ibm(15)
                .multilineTextAlignment(.center)
                .foregroundStyle(.white)
            Button(retryTitle ?? "Try again") {
                retry()
            }
            .buttonStyle(.bordered)
            .tint(.white.opacity(0.9))
            .foregroundStyle(.white)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.black)
        .ignoresSafeArea()
        .padding()
    }
}
#Preview {
    TryAgainView(retry: { })
}
