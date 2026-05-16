//
//  CaudexButtonStyle.swift
//  Caudex
//

import SwiftUI

struct BottomButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            // 폰트 설정: 16px, 600 weight, 135% line-height, -0.5% tracking (title2_sb_16 스펙과 동일)
            .pretendard(.title2_sb_16)
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity)
            // 높이 54로 고정
            .frame(height: 54)
            // 배경색: 활성(caudexPrimary), 비활성(k400)
            .background(isEnabled ? Color(.caudexPrimary) : Color(.k400))
            // 글자색: k5 (화이트 계열)
            .foregroundStyle(Color(.k5))
            // 곡률 8px로 설정
            .cornerRadius(8)
            // 누름 효과
            .opacity(configuration.isPressed ? 0.9 : 1.0)
            .scaleEffect(configuration.isPressed ? 0.98 : 1.0)
            .animation(.easeOut(duration: 0.1), value: configuration.isPressed)
    }
}

extension ButtonStyle where Self == BottomButtonStyle {
    static var bottom: BottomButtonStyle {
        BottomButtonStyle()
    }
}

