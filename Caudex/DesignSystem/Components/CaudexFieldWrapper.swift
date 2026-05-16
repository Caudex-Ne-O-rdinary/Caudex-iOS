//
//  CaudexFieldWrapper.swift
//  Caudex
//

import SwiftUI

struct CaudexFieldWrapper<Content: View>: View {
    let title: String
    let helperText: String?
    let characterCountText: String?
    let isError: Bool
    let content: Content
    
    init(
        title: String,
        helperText: String? = nil,
        characterCountText: String? = nil,
        isError: Bool = false,
        @ViewBuilder content: () -> Content
    ) {
        self.title = title
        self.helperText = helperText
        self.characterCountText = characterCountText
        self.isError = isError
        self.content = content()
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            VStack(alignment: .leading, spacing: 8) {
                Text(title)
                    .pretendard(.body2_sb_14)
                    .foregroundStyle(Color(.k900))
                
                content
            }
            
            HStack(alignment: .bottom) {
                if let helperText = helperText {
                    Text(helperText)
                        .pretendard(.caption1_r_12)
                        .foregroundStyle(isError ? Color(.actionRed) : Color(.k400))
                }
                
                Spacer()
                
                if let characterCountText = characterCountText {
                    Text(characterCountText)
                        .pretendard(.caption1_r_12)
                        .foregroundStyle(isError ? Color(.actionRed) : Color(.k400))
                }
            }
        }
    }
}

#Preview {
    CaudexFieldWrapper(title: "닉네임", helperText: "특수문자는 사용할 수 없습니다.", characterCountText: "0/10") {
        CaudexTextField(placeholder: "이름을 입력해주세요", text: .constant(""))
    }
    .padding()
}
