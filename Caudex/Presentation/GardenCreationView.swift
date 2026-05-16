//
//  GardenCreationView.swift
//  Caudex
//

import SwiftUI

struct GardenCreationView: View {
    @State private var nickname: String = ""
    @State private var selectedBackgroundIndex: Int = 0
    @State private var isLoading: Bool = false
    
    let gardenRepository: GardenRepository
    let onCreated: (Garden) -> Void
    
    private let nicknameLimit = 10
    private let backgroundColors: [Color] = [.green, .blue, .orange]
    
    var body: some View {
        VStack(spacing: 32) {
            // 1. 닉네임 입력
            CaudexFieldWrapper(
                title: "닉네임",
                helperText: "최대 \(nicknameLimit)자까지 입력할 수 있어요",
                characterCountText: "\(nickname.count)/\(nicknameLimit)",
                isError: nickname.count >= nicknameLimit
            ) {
                CaudexTextField(
                    placeholder: "정원에서 사용할 이름을 입력해주세요",
                    text: $nickname,
                    maxLength: nicknameLimit,
                    isError: nickname.count >= nicknameLimit
                )
            }
            .padding(.horizontal)
            
            // 2. 배경 선택
            VStack(alignment: .leading, spacing: 12) {
                Text("배경 선택")
                    .font(.headline)
                
                HStack(spacing: 20) {
                    ForEach(0..<3) { index in
                        Circle()
                            .fill(backgroundColors[index])
                            .frame(width: 50, height: 50)
                            .overlay(
                                Circle()
                                    .stroke(Color.primary, lineWidth: selectedBackgroundIndex == index ? 3 : 0)
                            )
                            .onTapGesture {
                                selectedBackgroundIndex = index
                            }
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal)
            
            // 3. 배경 미리보기
            VStack(alignment: .leading, spacing: 12) {
                Text("배경 미리보기")
                    .font(.headline)
                
                RoundedRectangle(cornerRadius: 12)
                    .fill(backgroundColors[selectedBackgroundIndex].opacity(0.3))
                    .frame(height: 200)
                    .overlay(
                        VStack {
                            Image(systemName: "leaf.fill")
                                .font(.system(size: 60))
                                .foregroundStyle(backgroundColors[selectedBackgroundIndex])
                            
                            if !nickname.isEmpty {
                                Text("\(nickname)의 정원")
                                    .font(.title3.bold())
                                    .padding(.top, 8)
                            }
                        }
                    )
            }
            .padding(.horizontal)
            
            Spacer()
            
            // 4. 방 생성하기 버튼
            Button {
                createGarden()
            } label: {
                if isLoading {
                    ProgressView()
                        .tint(.white)
                } else {
                    Text("방 생성하기")
                }
            }
            .buttonStyle(.bottom)
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
            .disabled(nickname.isEmpty || isLoading)
        }
        .padding(.vertical)
        .navigationTitle("방 생성하기")
    }
    
    private func createGarden() {
        isLoading = true
        Task {
            do {
                // templateId를 selectedBackgroundIndex + 1로 가정하여 전송
                let garden = try await gardenRepository.createGarden(name: nickname, templateId: selectedBackgroundIndex + 1)
                await MainActor.run {
                    isLoading = false
                    onCreated(garden)
                }
            } catch {
                await MainActor.run {
                    isLoading = false
                }
            }
        }
    }
}

#Preview {
    NavigationStack {
        GardenCreationView(gardenRepository: MockGardenRepository(), onCreated: { _ in })
    }
}
