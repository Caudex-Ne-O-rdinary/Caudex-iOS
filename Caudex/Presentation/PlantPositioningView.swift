//
//  PlantPositioningView.swift
//  Caudex
//

import SwiftUI

struct PlantPositioningView: View {
    @State private var plantPosition: CGPoint = CGPoint(x: 150, y: 150)
    @State private var plantWidth: CGFloat = 80
    @State private var plantHeight: CGFloat = 80
    @State private var isSelected: Bool = false
    
    // 최소 크기 제한
    private let minSize: CGFloat = 30
    
    var body: some View {
        VStack(spacing: 24) {
            Text("식물의 위치를 정해주세요")
                .font(.title3.bold())
                .padding(.top)

            // 5. 식물 위치 조정 영역 (Drawable/Draggable Area)
            ZStack {
                // 배경 터치 시 선택 해제
                Color.clear
                    .contentShape(Rectangle())
                    .onTapGesture {
                        isSelected = false
                    }

                // 정원 배경 시뮬레이션
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color.green.opacity(0.1))
                    .overlay(
                        Grid(horizontalSpacing: 20, verticalSpacing: 20) {
                            // 단순 그리드 배경
                            ForEach(0..<10) { _ in
                                Divider()
                                Spacer()
                            }
                        }
                        .opacity(0.2)
                    )
                
                // 식물 및 핸들 그룹
                ZStack {
                    // 메인 아이콘
                    Image(systemName: "leaf.circle.fill")
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .foregroundStyle(.green)
                        .background(Circle().fill(.white))
                        .frame(width: plantWidth, height: plantHeight)
                        .shadow(radius: isSelected ? 8 : 5)
                    
                    if isSelected {
                        // 가이드라인 테두리
                        Rectangle()
                            .stroke(Color(.actionGreen), lineWidth: 1)
                            .frame(width: plantWidth + 4, height: plantHeight + 4)
                        
                        // 4개 모서리 핸들
                        handleView(at: .topLeft)
                        handleView(at: .topRight)
                        handleView(at: .bottomLeft)
                        handleView(at: .bottomRight)
                    }
                }
                .position(plantPosition)
                .onTapGesture {
                    isSelected = true
                }
                .gesture(
                    DragGesture()
                        .onChanged { value in
                            isSelected = true
                            plantPosition = value.location
                        }
                )
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color.secondary.opacity(0.05))
            .cornerRadius(16)
            .padding(.horizontal)

            // 6. 확인 버튼
            Button("확인") {
                // 최종 등록 로직
            }
            .buttonStyle(.bottom)
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
        }
        .padding(.bottom)
        .navigationTitle("위치 조정")
    }

    // MARK: - Handle Helpers
    
    enum HandleLocation {
        case topLeft, topRight, bottomLeft, bottomRight
    }
    
    @ViewBuilder
    private func handleView(at location: HandleLocation) -> some View {
        let xOffset: CGFloat = (location == .topLeft || location == .bottomLeft) ? -(plantWidth / 2 + 2) : (plantWidth / 2 + 2)
        let yOffset: CGFloat = (location == .topLeft || location == .topRight) ? -(plantHeight / 2 + 2) : (plantHeight / 2 + 2)
        
        Circle()
            .fill(Color.white)
            .frame(width: 12, height: 12)
            .overlay(Circle().stroke(Color(.actionGreen), lineWidth: 2))
            .offset(x: xOffset, y: yOffset)
            .gesture(
                DragGesture()
                    .onChanged { value in
                        resize(location: location, translation: value.translation)
                    }
            )
    }
    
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

#Preview {
    NavigationStack {
        PlantPositioningView()
    }
}
