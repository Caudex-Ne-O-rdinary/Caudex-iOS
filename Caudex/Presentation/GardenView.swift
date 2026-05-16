//
//  GardenView.swift
//  Caudex
//

import SwiftUI

struct GardenView: View {
    @Binding var path: NavigationPath
    let garden: Garden // 초기 진입 시 주입받는 정원 정보
    
    @State private var currentGarden: Garden
    @State private var showToast: Bool = false
    @State private var isLoading: Bool = false
    
    private let gardenRepository: GardenRepository = RealGardenRepository()

    init(path: Binding<NavigationPath>, garden: Garden) {
        self._path = path
        self.garden = garden
        self._currentGarden = State(initialValue: garden)
    }
    
    var body: some View {
        ZStack {
            VStack(spacing: 0) {
                // 1. 상단 여백 (제목 제거됨)
                Color.clear
                    .frame(height: 16)
                
                // 2. 정원 이미지 영역
                GeometryReader { geometry in
                    ZStack {
                        // 배경 이미지
                        if let templateUrl = currentGarden.templateUrl, let url = URL(string: templateUrl) {
                            AsyncImage(url: url) { image in
                                image
                                    .resizable()
                                    .aspectRatio(contentMode: .fill)
                            } placeholder: {
                                Color(.actionGreen).opacity(0.1)
                            }
                            .frame(width: geometry.size.width, height: geometry.size.height)
                            .clipShape(RoundedRectangle(cornerRadius: 24))
                        } else {
                            RoundedRectangle(cornerRadius: 24)
                                .fill(Color(.actionGreen).opacity(0.1))
                        }
                        
                        // 서버에서 받아온 식물들 배치
                        ForEach(currentGarden.plants) { plant in
                            AsyncImage(url: URL(string: plant.plantUrl)) { image in
                                image
                                    .resizable()
                                    .scaledToFill()
                            } placeholder: {
                                ProgressView()
                            }
                            .frame(width: CGFloat(plant.scale), height: CGFloat(plant.scale))
                            .clipShape(Circle())
                            .overlay(Circle().stroke(Color.white, lineWidth: 1))
                            .position(
                                x: geometry.size.width * CGFloat(plant.ratioX),
                                y: geometry.size.height * CGFloat(plant.ratioY)
                            )
                        }
                        
                        if isLoading {
                            ProgressView()
                                .scaleEffect(1.5)
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 40) // 위로 패딩 40 추가
                .aspectRatio(0.8, contentMode: .fit) // 세로가 긴 형태의 정원 뷰
                
                Spacer()
                
                // 3. 하단 버튼 영역
                HStack(spacing: 12) {
                    // 공유(링크) 버튼
                    Button {
                        withAnimation {
                            showToast = true
                        }
                        // 2초 후 토스트 숨기기
                        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                            withAnimation {
                                showToast = false
                            }
                        }
                    } label: {
                        Image(systemName: "link")
                            .font(.system(size: 20))
                            .foregroundStyle(Color(.k5))
                            .frame(width: 54, height: 54)
                            .background(Color(.k900))
                            .cornerRadius(8)
                    }
                    
                    // 식물 업로드하기 버튼
                    Button {
                        path.append(CaudexRoute.plantRegistration)
                    } label: {
                        Text("식물 업로드하기")
                    }
                    .buttonStyle(.bottom)
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 12)
            }
            
            // 토스트 메시지 오버레이
            if showToast {
                VStack {
                    Spacer()
                    Text("링크 복사 완료!")
                        .pretendard(.body2_sb_14)
                        .foregroundStyle(.white)
                        .padding(.horizontal, 20)
                        .padding(.vertical, 12)
                        .background(Capsule().fill(Color(.k900).opacity(0.8)))
                        .padding(.bottom, 100)
                }
                .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .navigationBarHidden(true)
        .onAppear {
            print("🏡 [GardenView Appeared] Current Garden ID: \(garden.id)")
            fetchGardenDetail()
        }
    }
    
    private func fetchGardenDetail() {
        // 실제로는 garden.id가 UUID이므로 이를 문자열로 변환하여 조회합니다.
        // 서버 명세에 따라 UUID 형식이 맞는지 확인이 필요합니다.
        isLoading = true
        Task {
            do {
                let updatedGarden = try await gardenRepository.fetchGardenDetail(uuid: garden.id.uuidString)
                await MainActor.run {
                    self.currentGarden = updatedGarden
                    self.isLoading = false
                    print("✅ [GardenView] Detail Sync Success! Plants: \(updatedGarden.plants.count)")
                }
            } catch {
                print("❌ [GardenView] Detail Sync Failed: \(error.localizedDescription)")
                await MainActor.run {
                    self.isLoading = false
                }
            }
        }
    }
}

#Preview {
    GardenView(path: .constant(NavigationPath()), garden: Garden(name: "테스트"))
}
