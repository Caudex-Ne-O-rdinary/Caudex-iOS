//
//  PlantRegistrationView.swift
//  Caudex
//

import SwiftUI

struct PlantRegistrationView: View {
    @State private var plantName: String = ""
    @State private var careTip: String = ""
    
    private let nameLimit = 10
    private let tipLimit = 100
    
    var body: some View {
        VStack(spacing: 32) {
            // 1. 식물 이미지 (Placeholder)
            VStack(spacing: 12) {
                ZStack {
                    RoundedRectangle(cornerRadius: 20)
                        .fill(Color.secondary.opacity(0.1))
                        .frame(width: 150, height: 150)
                    
                    Image(systemName: "camera.fill")
                        .font(.system(size: 40))
                        .foregroundStyle(.secondary)
                }
                Text("식물 사진 추가")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            .padding(.top)

            // 2. 식물 이름 입력
            CaudexFieldWrapper(
                title: "식물 이름",
                helperText: "최대 \(nameLimit)자까지 입력할 수 있어요",
                characterCountText: "\(plantName.count)/\(nameLimit)",
                isError: plantName.count >= nameLimit
            ) {
                CaudexTextField(
                    placeholder: "식물의 이름을 지어주세요",
                    text: $plantName,
                    maxLength: nameLimit,
                    isError: plantName.count >= nameLimit
                )
            }
            .padding(.horizontal)

            // 3. 관리 Tip 입력
            CaudexFieldWrapper(
                title: "관리 Tip",
                helperText: "최대 \(tipLimit)자까지 입력할 수 있어요",
                characterCountText: "\(careTip.count)/\(tipLimit)",
                isError: careTip.count >= tipLimit
            ) {
                CaudexTextArea(
                    placeholder: "물 주기, 햇빛 등 관리 노하우를 적어주세요",
                    text: $careTip,
                    maxLength: tipLimit,
                    isError: careTip.count >= tipLimit
                )
            }
            .padding(.horizontal)

            Spacer()

            // 4. 다음 버튼
            NavigationLink {
                PlantPositioningView()
            } label: {
                Text("다음")
            }
            .buttonStyle(.bottom)
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
            .disabled(plantName.isEmpty)
        }
        .padding(.vertical)
        .navigationTitle("식물 등록")
    }
}

// MARK: - 식물 위치 조정 뷰
struct PlantPositioningView: View {
    @State private var plantPosition: CGPoint = CGPoint(x: 150, y: 150)
    
    var body: some View {
        VStack(spacing: 24) {
            Text("식물의 위치를 정해주세요")
                .font(.title3.bold())
                .padding(.top)

            // 5. 식물 위치 조정 영역 (Drawable/Draggable Area)
            ZStack {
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
                
                // 드래그 가능한 식물 아이콘
                VStack {
                    Image(systemName: "leaf.circle.fill")
                        .font(.system(size: 60))
                        .foregroundStyle(.green)
                        .background(Circle().fill(.white))
                        .shadow(radius: 5)
                }
                .position(plantPosition)
                .gesture(
                    DragGesture()
                        .onChanged { value in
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
}

#Preview {
    NavigationStack {
        PlantRegistrationView()
    }
}
