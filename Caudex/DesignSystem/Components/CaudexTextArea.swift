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
            // 플레이스홀더: 상단 시작
            if text.isEmpty {
                Text(placeholder)
                    .pretendard(.body1_r_16)
                    .foregroundStyle(Color(.k400))
                    .padding(16)
                    .allowsHitTesting(false)
            }
            
            // 실제 입력창: 여러 줄 지원, X 버튼 없음
            TextField("", text: $text, axis: .vertical)
                .pretendard(.body1_r_16)
                .foregroundStyle(Color(.k900))
                .tint(Color(.caudexPrimary))
                .padding(16)
        }
        .frame(height: 180, alignment: .top) // 높이 180 고정 및 상단 정렬
        .background(Color(.k5))
        .cornerRadius(8)
        .overlay(
            RoundedRectangle(cornerRadius: 8)
                .stroke(isError ? Color(.actionRed) : Color.clear, lineWidth: 1)
        )
        .onChange(of: text) { newValue in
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
