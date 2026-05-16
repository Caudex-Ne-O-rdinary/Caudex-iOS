//
//  Typography.swift
//  Caudex
//

import SwiftUI

enum PretendardStyle {
    case head1_sb_24
    case title1_sb_20
    case title2_sb_16
    case body1_r_16
    case body2_sb_14
    case body3_m_14
    case caption1_r_12

    var size: CGFloat {
        switch self {
        case .head1_sb_24: return 24
        case .title1_sb_20: return 20
        case .title2_sb_16: return 16
        case .body1_r_16: return 16
        case .body2_sb_14: return 14
        case .body3_m_14: return 14
        case .caption1_r_12: return 12
        }
    }

    var weight: Font.Weight {
        switch self {
        case .head1_sb_24, .title1_sb_20, .title2_sb_16, .body2_sb_14:
            return .semibold // 600
        case .body3_m_14:
            return .medium // 500
        case .body1_r_16, .caption1_r_12:
            return .regular // 400
        }
    }

    var lineHeight: CGFloat {
        switch self {
        case .head1_sb_24: return 32.4
        case .title1_sb_20: return 27
        case .title2_sb_16: return 21.6
        case .body1_r_16: return 22
        case .body2_sb_14: return 21
        case .body3_m_14: return 21
        case .caption1_r_12: return 18 // 150%
        }
    }

    var letterSpacing: CGFloat {
        switch self {
        case .head1_sb_24: return -0.12
        case .title1_sb_20: return -0.10
        case .title2_sb_16: return -0.08
        case .body1_r_16: return -0.16
        case .body2_sb_14: return -0.14
        case .body3_m_14: return -0.14
        case .caption1_r_12: return -0.12 // -1%
        }
    }
    
    // 가변 폰트(Variable)를 사용할 경우 폰트 이름.
    var fontName: String {
        return "Pretendard Variable" 
    }
}

struct TypographyModifier: ViewModifier {
    let style: PretendardStyle

    func body(content: Content) -> some View {
        content
            // 1. 폰트 이름, 크기, 굵기 적용
            // Note: Variable 폰트가 제대로 등록되어 있지 않으면 시스템 폰트로 폴백됩니다.
            .font(.custom(style.fontName, size: style.size).weight(style.weight))
            // 2. 자간 (Letter Spacing) 적용
            .tracking(style.letterSpacing)
            // 3. 행간 (Line Height) 적용
            // SwiftUI의 lineSpacing은 (원하는 행간 - 폰트 크기)로 계산하는 것이 가장 비슷하게 나옵니다.
            .lineSpacing(style.lineHeight - style.size)
            .padding(.vertical, (style.lineHeight - style.size) / 2) // 상하 여백 보정
    }
}

extension View {
    func pretendard(_ style: PretendardStyle) -> some View {
        self.modifier(TypographyModifier(style: style))
    }
}
