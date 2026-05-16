//
//  DiaryWritingView.swift
//  Caudex
//

import SwiftUI

struct DiaryWritingView: View {
    @State private var careTip: String = ""
    @State private var diaryText: String = ""
    
    private let careTipLimit = 10
    private let diaryLimit = 100
    
    var body: some View {
        VStack(spacing: 24) {
            // 1. 이미지 선택 영역
            VStack(spacing: 12) {
                ZStack {
                    RoundedRectangle(cornerRadius: 16)
                        .fill(Color.secondary.opacity(0.1))
                        .frame(maxWidth: .infinity)
                        .aspectRatio(4/3, contentMode: .fit)
                    
                    Image(systemName: "photo.fill")
                        .font(.system(size: 50))
                        .foregroundStyle(.secondary)
                }
                Text("오늘의 식물 사진")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            .padding(.horizontal)
            
            // 2. 관리 TIP 입력
            CaudexFieldWrapper(
                title: "관리 TIP",
                helperText: "최대 \(careTipLimit)자까지 입력할 수 있어요",
                characterCountText: "\(careTip.count)/\(careTipLimit)",
                isError: careTip.count >= careTipLimit
            ) {
                CaudexTextField(
                    placeholder: "오늘 식물에게 해준 특별한 관리가 있나요?",
                    text: $careTip,
                    maxLength: careTipLimit,
                    isError: careTip.count >= careTipLimit
                )
            }
            .padding(.horizontal)
            
            // 3. 식물 일기 입력
            CaudexFieldWrapper(
                title: "식물 일기",
                helperText: "최대 \(diaryLimit)자까지 입력할 수 있어요",
                characterCountText: "\(diaryText.count)/\(diaryLimit)",
                isError: diaryText.count >= diaryLimit
            ) {
                CaudexTextArea(
                    placeholder: "식물의 변화나 오늘 느낀 점을 기록해주세요",
                    text: $diaryText,
                    maxLength: diaryLimit,
                    isError: diaryText.count >= diaryLimit
                )
            }
            .padding(.horizontal)
            
            Spacer()
            
            // 4. 작성완료 버튼
            Button("작성완료") {
                // 작성 완료 로직
            }
            .buttonStyle(.bottom)
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
            .disabled(diaryText.isEmpty)
        }
        .padding(.vertical)
        .navigationTitle("일기 작성하기")
    }
}

#Preview {
    NavigationStack {
        DiaryWritingView()
    }
}
