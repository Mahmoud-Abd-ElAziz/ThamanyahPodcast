//
//  TextStyles.swift
//  ThamanyahPodcast
//
//  Created by Mahmoud Abd ElAziz on 13/09/2025.
//

import Foundation
import SwiftUI

enum PlexArabic: String {
    case extraLight = "IBMPlexSansArabic-ExtraLight"
    case light      = "IBMPlexSansArabic-Light"
    case regular    = "IBMPlexSansArabic"
    case medium     = "IBMPlexSansArabic-Medium"
    case semibold   = "IBMPlexSansArabic-SemiBold"
    case bold       = "IBMPlexSansArabic-Bold"
    case thin       = "IBMPlexSansArabic-Thin"
    case text       = "IBMPlexSansArabic-Text"
}

private extension PlexArabic {
    static func from(_ weight: Font.Weight) -> PlexArabic {
        switch weight {
        case .ultraLight, .thin: return .thin
        case .light:             return .light
        case .regular:           return .regular
        case .medium:            return .medium
        case .semibold:          return .semibold
        case .bold, .heavy, .black: return .bold
        default:                 return .regular
        }
    }
}

extension Font {
    static func plex(_ weight: PlexArabic, size: CGFloat, relativeTo textStyle: TextStyle = .body) -> Font {
        .custom(weight.rawValue, size: size, relativeTo: textStyle)
    }
}

public struct IBMText: ViewModifier {
    let size: CGFloat
    let weight: Font.Weight
    let color: Color
    let lineLimit: Int?
    let relativeTo: Font.TextStyle
    let alignment: TextAlignment
    let minimumScaleFactor: CGFloat

    public func body(content: Content) -> some View {
        content
            .font(.plex(PlexArabic.from(weight), size: size, relativeTo: relativeTo))
            .foregroundStyle(color)
            .lineLimit(lineLimit)
            .minimumScaleFactor(minimumScaleFactor)
            .multilineTextAlignment(alignment)
    }
}

public extension View {
    func ibm(_ size: CGFloat,
             weight: Font.Weight = .regular,
             lineLimit: Int? = nil,
             color: Color = .white,
             relativeTo: Font.TextStyle = .body,
             alignment: TextAlignment = .leading,
             minimumScaleFactor: CGFloat = 0.8
    ) -> some View {
        modifier(
            IBMText(
                size: size,
                weight: weight,
                color: color,
                lineLimit: lineLimit,
                relativeTo: relativeTo,
                alignment: alignment,
                minimumScaleFactor: minimumScaleFactor
            )
        )
    }
    func sectionTitleStyle() -> some View {
        ibm(23, weight: .semibold, relativeTo: .title3)
    }
    func itemTitleStyle() -> some View {
        ibm(14, weight: .medium, lineLimit: 1, relativeTo: .headline)
    }
    func itemCaptionStyle() -> some View {
        ibm(13, weight: .regular, lineLimit: 1, color: .white, relativeTo: .caption)
            .foregroundStyle(.secondary)
    }
}
