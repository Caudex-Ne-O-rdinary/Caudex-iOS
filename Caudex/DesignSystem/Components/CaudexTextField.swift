//
//  CaudexTextField.swift
//  Caudex
//

import SwiftUI

struct CaudexTextField: View {
    let placeholder: String
    @Binding var text: String
    var maxLength: Int? = nil
    var isError: Bool = false

    var body: some View {
        HStack(spacing: 0) {
            ZStack(alignment: .leading) {
                // 플레이스홀더 커스텀
                if text.isEmpty {
                    Text(placeholder)
                        .pretendard(.body1_r_16)
                        .foregroundStyle(Color(.k400))
                }

                // 실제 입력창 (한 줄 전용)
                TextField("", text: $text)
                    .pretendard(.body1_r_16)
                    .foregroundStyle(Color(.k900))
                    .tint(Color(.caudexPrimary))
            }
            .padding(.leading, 16)
            .padding(.vertical, 16)

            // X 버튼 (텍스트가 있을 때만 표시)
            if !text.isEmpty {
                Spacer().frame(width: 4)

                Button {
                    text = ""
                } label: {
                    ZStack {
                        Circle()
                            .fill(Color(.k200))
                            .frame(width: 20, height: 20)

                        Image(systemName: "xmark")
                            .font(.system(size: 8, weight: .bold))
                            .foregroundStyle(.white)
                    }
                    .frame(width: 48, height: 48)
                    .contentShape(Rectangle())
                }
                .padding(.trailing, 4)
            } else {
                Spacer().frame(width: 16)
            }
        }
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
        VStack {
            CaudexTextField(placeholder: "닉네임을 입력해주세요", text: .constant(""))
            CaudexTextField(placeholder: "입력된 상태", text: .constant("Caudex"))
        }
        .padding()
    }
}
