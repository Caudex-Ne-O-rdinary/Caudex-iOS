//
//  CaudexTextArea.swift
//  Caudex
//

import SwiftUI

struct CaudexTextArea: View {
    let placeholder: String
    @Binding var text: String
    var maxLength: Int? = nil
    var isError: Bool = false
    
    var body: some View {
        ZStack(alignment: .topLeading) {
            // 실제 입력창: 스크롤을 명시적으로 비활성화
            TextEditor(text: $text)
                .pretendard(.body1_r_16)
                .foregroundStyle(Color(.k900))
                .tint(Color(.caudexPrimary))
                .padding(.horizontal, 12) // TextEditor 자체의 기본 여백 고려
                .padding(.vertical, 12)
                .scrollContentBackground(.hidden)
                .background(Color.clear)
                .scrollDisabled(true) // 스크롤 절대 금지
            
            // 플레이스홀더: TextEditor의 커서 위치에 맞춰 패딩 조정
            if text.isEmpty {
                Text(placeholder)
                    .pretendard(.body1_r_16)
                    .foregroundStyle(Color(.k400))
                    .padding(.horizontal, 16)
                    .padding(.vertical, 20)
                    .allowsHitTesting(false)
            }
        }
        .frame(height: 180)
        .background(Color(.k5))
        .cornerRadius(8)
        .overlay(
            RoundedRectangle(cornerRadius: 8)
                .stroke(isError ? Color(.actionRed) : Color.clear, lineWidth: 1)
        )
        .onChange(of: text) { oldValue, newValue in
            if let maxLength = maxLength, newValue.count > maxLength {
                text = String(newValue.prefix(maxLength))
            }
        }
    }
}

#Preview {
    ZStack {
        Color(.k100).ignoresSafeArea()
        CaudexTextArea(placeholder: "일기를 작성해주세요", text: .constant(""))
            .frame(height: 200)
            .padding()
    }
}
