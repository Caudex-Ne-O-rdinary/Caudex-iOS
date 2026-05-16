//
//  DiaryWritingView.swift
//  Caudex
//

import SwiftUI

struct DiaryWritingView: View {
    @State private var careTip: String = ""
    @State private var diaryText: String = ""
    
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
            VStack(alignment: .leading, spacing: 8) {
                Text("관리 TIP")
                    .font(.headline)
                
                TextField("오늘 식물에게 해준 특별한 관리가 있나요?", text: $careTip)
                    .textFieldStyle(.roundedBorder)
            }
            .padding(.horizontal)
            
            // 3. 식물 일기 입력
            VStack(alignment: .leading, spacing: 8) {
                Text("식물 일기")
                    .font(.headline)
                
                TextField("식물의 변화나 오늘 느낀 점을 기록해주세요", text: $diaryText, axis: .vertical)
                    .textFieldStyle(.roundedBorder)
                    .pretendard(.body1_r_16)
                    .lineLimit(5...10)
            }
            .padding(.horizontal)
            
            Spacer()
            
            // 4. 작성완료 버튼
            Button {
                // 작성 완료 로직
            } label: {
                Text("작성완료")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding()
            }
            .buttonStyle(.borderedProminent)
            .padding(.horizontal)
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
