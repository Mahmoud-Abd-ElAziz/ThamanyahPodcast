//
//  SectionHeader.swift
//  ThamanyahPodcast
//
//  Created by Mahmoud Abd ElAziz on 13/09/2025.
//

import SwiftUI

struct SectionHeader: View {
    let title: String
    var action: (() -> Void)? = nil
    
    public init(title: String, action: (() -> Void)? = nil) {
        self.title = title
        self.action = action
    }
    
    public var body: some View {
        HStack(alignment: .firstTextBaseline) {
            Text(title)
                .sectionTitleStyle()
                .lineLimit(1)
            Spacer()
            if let action {
                Button(action: action) {
                    Image(systemName: "chevron.forward")
                        .symbolRenderingMode(.monochrome)
                        .imageScale(.small)
                        .foregroundStyle(.white)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal)
    }
}

#Preview {
    ScrollView {
        SectionHeader(title: "الحلقات الجديدة", action: {})
    }
    .blackScrollBackground()
}
