//
//  PlantPositioningView.swift
//  Caudex
//

import SwiftUI

struct PlantPositioningView: View {
    @Binding var path: NavigationPath
    let draft: DraftPlant
    let garden: Garden
    
    @State private var plantPosition: CGPoint = CGPoint(x: 150, y: 150)
    @State private var plantWidth: CGFloat = 80
    @State private var plantHeight: CGFloat = 80
    @State private var isSelected: Bool = false
    @State private var isLoading: Bool = false
    
    private let plantRepository: PlantRepository = RealPlantRepository()
    private let minSize: CGFloat = 30
    
    var body: some View {
        VStack(spacing: 0) {
            // 상단 여백 확보
            Color.clear
                .frame(height: 24)

            // 5. 식물 위치 조정 영역
            GeometryReader { geometry in
                ZStack {
                    Color.clear
                        .contentShape(Rectangle())
                        .onTapGesture { isSelected = false }

                    // 실제 정원 배경 이미지 적용
                    ZStack {
                        if let templateUrl = garden.templateUrl, let url = URL(string: templateUrl) {
                            AsyncImage(url: url) { image in
                                image
                                    .resizable()
                                    .aspectRatio(contentMode: .fill)
                            } placeholder: {
                                Color.green.opacity(0.1)
                            }
                        } else {
                            RoundedRectangle(cornerRadius: 16)
                                .fill(Color.green.opacity(0.1))
                        }
                        
                        // 위치 조정을 위한 그리드 오버레이 (선택사항)
                        Grid(horizontalSpacing: 20, verticalSpacing: 20) {
                            ForEach(0..<10) { _ in
                                Divider()
                                Spacer()
                            }
                        }
                        .opacity(0.1)
                    }
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                    
                    ZStack {
                        // 실제 식물 사진 표시
                        Image(uiImage: draft.image)
                            .resizable()
                            .scaledToFill()
                            .frame(width: plantWidth, height: plantHeight)
                            .clipped() // 프레임 밖으로 나가는 이미지 제거
                            .overlay(Rectangle().stroke(Color.white, lineWidth: 2)) // 흰색 사각형 테두리
                            .shadow(radius: isSelected ? 8 : 5)
                        
                        if isSelected {
                            // 선택 영역 가이드 (흰색 사각형)
                            Rectangle()
                                .stroke(Color.white, lineWidth: 1)
                                .frame(width: plantWidth + 4, height: plantHeight + 4)
                            
                            handleView(at: .topLeft)
                            handleView(at: .topRight)
                            handleView(at: .bottomLeft)
                            handleView(at: .bottomRight)
                        }
                    }
                    .position(plantPosition)
                    .onTapGesture { isFocused() }
                    .gesture(
                        DragGesture()
                            .onChanged { value in
                                isFocused()
                                plantPosition = value.location
                            }
                    )
                }
                .onAppear {
                    // 초기 위치를 중앙으로 설정
                    plantPosition = CGPoint(x: geometry.size.width / 2, y: geometry.size.height / 2)
                }
                .onChange(of: geometry.size) { _, newSize in
                    // 화면 크기 변경 시 위치 재조정
                    plantPosition = CGPoint(x: newSize.width / 2, y: newSize.height / 2)
                }
            }
            .background(Color.secondary.opacity(0.05))
            .cornerRadius(16)
            .padding(.horizontal, 20)
            
            Spacer(minLength: 24)

            // 6. 확인 버튼
            Button {
                // 실제 컨테이너 크기를 대략적으로 계산 (화면 너비 - 패딩 40)
                let containerWidth = UIScreen.main.bounds.width - 40
                let containerHeight = containerWidth / 0.8 // aspectRatio(0.8) 기준
                performRegistration(containerSize: CGSize(width: containerWidth, height: containerHeight))
            } label: {
                if isLoading {
                    ProgressView()
                        .tint(.white)
                } else {
                    Text("확인")
                }
            }
            .buttonStyle(.bottom)
            .padding(.horizontal, 20)
            .padding(.bottom, 12)
            .disabled(isLoading)
        }
        .navigationTitle("식물 위치 조정")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func performRegistration(containerSize: CGSize) {
        let ratioX = Double(plantPosition.x / containerSize.width)
        let ratioY = Double(plantPosition.y / containerSize.height)
        let scale = Int(plantWidth) // 실제 크기(너비) 전송
        
        isLoading = true
        
        Task {
            do {
                print("🌱 [Plant Registration] Starting... Name: \(draft.name), Size(Scale): \(scale)")
                let response = try await plantRepository.registerPlant(
                    name: draft.name,
                    managementTip: draft.managementTip,
                    ratioX: ratioX,
                    ratioY: ratioY,
                    scale: scale,
                    image: draft.image
                )
                
                print("✅ [Plant Registration] Success! ID: \(response.plantId), URL: \(response.imageUrl)")
                
                await MainActor.run {
                    isLoading = false
                    path.removeLast(path.count)
                }
            } catch {
                print("❌ [Plant Registration] Failed: \(error.localizedDescription)")
                await MainActor.run {
                    isLoading = false
                }
            }
        }
    }

    private func isFocused() {
        withAnimation(.easeInOut(duration: 0.2)) {
            isSelected = true
        }
    }

    @ViewBuilder
    private func handleView(at location: HandleLocation) -> some View {
        let xOffset: CGFloat = (location == .topLeft || location == .bottomLeft) ? -(plantWidth / 2 + 2) : (plantWidth / 2 + 2)
        let yOffset: CGFloat = (location == .topLeft || location == .topRight) ? -(plantHeight / 2 + 2) : (plantHeight / 2 + 2)
        
        Circle()
            .fill(Color.white)
            .frame(width: 12, height: 12)
            .overlay(Circle().stroke(Color.white, lineWidth: 2)) // 핸들도 흰색으로 통일
            .offset(x: xOffset, y: yOffset)
            .gesture(
                DragGesture()
                    .onChanged { value in
                        resize(location: location, translation: value.translation)
                    }
            )
    }
    
    enum HandleLocation { case topLeft, topRight, bottomLeft, bottomRight }
    
    private func resize(location: HandleLocation, translation: CGSize) {
        let deltaW = translation.width
        let deltaH = translation.height
        switch location {
        case .bottomRight:
            let newW = max(minSize, plantWidth + deltaW)
            let newH = max(minSize, plantHeight + deltaH)
            plantPosition.x += (newW - plantWidth) / 2
            plantPosition.y += (newH - plantHeight) / 2
            plantWidth = newW
            plantHeight = newH
        case .bottomLeft:
            let newW = max(minSize, plantWidth - deltaW)
            let newH = max(minSize, plantHeight + deltaH)
            plantPosition.x -= (newW - plantWidth) / 2
            plantPosition.y += (newH - plantHeight) / 2
            plantWidth = newW
            plantHeight = newH
        case .topRight:
            let newW = max(minSize, plantWidth + deltaW)
            let newH = max(minSize, plantHeight - deltaH)
            plantPosition.x += (newW - plantWidth) / 2
            plantPosition.y -= (newH - plantHeight) / 2
            plantWidth = newW
            plantHeight = newH
        case .topLeft:
            let newW = max(minSize, plantWidth - deltaW)
            let newH = max(minSize, plantHeight - deltaH)
            plantPosition.x -= (newW - plantWidth) / 2
            plantPosition.y -= (newH - plantHeight) / 2
            plantWidth = newW
            plantHeight = newH
        }
    }
}
