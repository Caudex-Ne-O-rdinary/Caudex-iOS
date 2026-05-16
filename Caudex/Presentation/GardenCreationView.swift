//
//  GardenCreationView.swift
//  Caudex
//

import SwiftUI

struct GardenCreationView: View {
    @State private var nickname: String = ""
    @State private var selectedBackgroundIndex: Int = 0
    @State private var isLoading: Bool = false
    @State private var templates: [GardenTemplateDTO] = []
    
    let gardenRepository: GardenRepository
    let onCreated: (Garden) -> Void
    
    private let nicknameLimit = 10
    
    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .top) {
                // 전체 배경
                Color(.k50)
                    .ignoresSafeArea()
                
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
                        
                        if templates.isEmpty {
                            HStack(spacing: 20) {
                                ForEach(0..<3) { _ in
                                    Circle()
                                        .fill(Color(.k100))
                                        .frame(width: 50, height: 50)
                                }
                            }
                        } else {
                            HStack(spacing: 20) {
                                ForEach(Array(templates.enumerated()), id: \.element.id) { index, template in
                                    Button {
                                        selectedBackgroundIndex = index
                                    } label: {
                                        AsyncImage(url: URL(string: template.imageUrl)) { image in
                                            image
                                                .resizable()
                                                .aspectRatio(contentMode: .fill)
                                        } placeholder: {
                                            Color(.k100)
                                        }
                                        .frame(width: 50, height: 50)
                                        .clipShape(Circle())
                                        .overlay(
                                            Circle()
                                                .stroke(Color.primary, lineWidth: selectedBackgroundIndex == index ? 3 : 0)
                                        )
                                    }
                                    .buttonStyle(.plain)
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

                        ZStack {
                            if !templates.isEmpty {
                                AsyncImage(url: URL(string: templates[selectedBackgroundIndex].imageUrl)) { image in
                                    image
                                        .resizable()
                                        .aspectRatio(contentMode: .fill)
                                } placeholder: {
                                    Color(.k100)
                                }
                                .frame(height: 200)
                                .frame(maxWidth: .infinity)
                                .clipped() // 프레임 밖 이미지 영역 제거
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                                .overlay(Color.black.opacity(0.1)) // 가독성을 위한 오버레이
                            } else {
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(Color(.k100))
                                    .frame(height: 200)
                            }
                        }
                        .allowsHitTesting(false) // 미리보기 영역은 터치 이벤트를 가로채지 않음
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
                    .disabled(nickname.isEmpty || isLoading || templates.isEmpty)
                }
                .padding(.top, 24)
                .frame(width: geometry.size.width, height: geometry.size.height) // 높이를 물리적으로 고정
            }
        }
        .ignoresSafeArea(.keyboard)
        .onChange(of: selectedBackgroundIndex) { oldValue, newValue in
            print("🎨 [Background Selected] Index: \(newValue), Template ID: \(templates.indices.contains(newValue) ? String(templates[newValue].id) : "Unknown")")
        }
        .task {
            await loadTemplates()
        }
    }
    
    private func loadTemplates() async {
        do {
            let fetchedTemplates = try await gardenRepository.fetchTemplates()
            await MainActor.run {
                self.templates = fetchedTemplates
            }
        } catch {
            print("Failed to fetch templates: \(error)")
        }
    }
    
    private func createGarden() {
        guard !templates.isEmpty else { return }
        isLoading = true
        Task {
            do {
                let templateId = templates[selectedBackgroundIndex].id
                let garden = try await gardenRepository.createGarden(name: nickname, templateId: templateId)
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
