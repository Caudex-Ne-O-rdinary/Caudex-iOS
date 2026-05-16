//
//  PlantPositioningView.swift
//  Caudex
//

import SwiftUI

struct PlantPositioningView: View {
    @Binding var path: NavigationPath
    
    @State private var plantPosition: CGPoint = CGPoint(x: 150, y: 150)
    @State private var plantWidth: CGFloat = 80
    @State private var plantHeight: CGFloat = 80
    @State private var isSelected: Bool = false
    
    private let minSize: CGFloat = 30
    
    var body: some View {
        VStack(spacing: 0) {
            Text("식물의 위치를 정해주세요")
                .font(.title3.bold())
                .padding(.top, 24)
                .padding(.bottom, 16)

            // 5. 식물 위치 조정 영역
            ZStack {
                Color.clear
                    .contentShape(Rectangle())
                    .onTapGesture { isSelected = false }

                RoundedRectangle(cornerRadius: 16)
                    .fill(Color.green.opacity(0.1))
                    .overlay(
                        Grid(horizontalSpacing: 20, verticalSpacing: 20) {
                            ForEach(0..<10) { _ in
                                Divider()
                                Spacer()
                            }
                        }
                        .opacity(0.2)
                    )
                
                ZStack {
                    Image(systemName: "leaf.circle.fill")
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .foregroundStyle(.green)
                        .background(Circle().fill(.white))
                        .frame(width: plantWidth, height: plantHeight)
                        .shadow(radius: isSelected ? 8 : 5)
                    
                    if isSelected {
                        Rectangle()
                            .stroke(Color(.actionGreen), lineWidth: 1)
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
            .background(Color.secondary.opacity(0.05))
            .cornerRadius(16)
            .padding(.horizontal, 20)
            
            Spacer(minLength: 24)

            // 6. 확인 버튼
            Button("확인") {
                // 루트(GardenView)로 즉시 복귀
                path.removeLast(path.count)
            }
            .buttonStyle(.bottom)
            .padding(.horizontal, 20)
            .padding(.bottom, 12)
        }
        .navigationTitle("위치 조정")
        .navigationBarTitleDisplayMode(.inline)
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
            .overlay(Circle().stroke(Color(.actionGreen), lineWidth: 2))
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

#Preview {
    NavigationStack {
        PlantPositioningView(path: .constant(NavigationPath()))
    }
}
