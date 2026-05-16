//
//  GardenView.swift
//  Caudex
//

import SwiftUI

struct GardenView: View {
    @Binding var path: NavigationPath
    let garden: Garden
    @State private var showToast: Bool = false
    
    var body: some View {
        ZStack {
            VStack(spacing: 0) {
                // 1. 상단 헤더 (정원 이름 및 링크 버튼)
                HStack {
                    Text("\(garden.name)의 정원")
                        .font(.title2.bold())
                    
                    Spacer()
                    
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
                            .foregroundStyle(Color(.k900))
                            .padding(10)
                            .background(Circle().fill(Color(.k100)))
                    }
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 16)
                
                // 2. 정원 이미지 영역
                ZStack {
                    // 배경 이미지
                    if let templateUrl = garden.templateUrl, let url = URL(string: templateUrl) {
                        AsyncImage(url: url) { image in
                            image
                                .resizable()
                                .aspectRatio(contentMode: .fill)
                        } placeholder: {
                            Color(.actionGreen).opacity(0.1)
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .clipShape(RoundedRectangle(cornerRadius: 24))
                    } else {
                        RoundedRectangle(cornerRadius: 24)
                            .fill(Color(.actionGreen).opacity(0.1))
                    }
                    
                    // 식물이 없을 때의 안내 (추후 식물 데이터가 추가되면 조건부 렌더링)
                    VStack(spacing: 16) {
                        Image(systemName: "leaf.fill")
                            .font(.system(size: 80))
                            .foregroundStyle(Color(.actionGreen))
                        
                        Text("아직 등록된 식물이 없어요")
                            .pretendard(.body1_r_16)
                            .foregroundStyle(Color(.k600))
                    }
                }
                .padding(.horizontal, 20)
                .aspectRatio(0.8, contentMode: .fit) // 세로가 긴 형태의 정원 뷰
                
                Spacer()
                
                // 3. 식물 업로드하기 버튼
                Button {
                    path.append(CaudexRoute.plantRegistration)
                } label: {
                    Text("식물 업로드하기")
                }
                .buttonStyle(.bottom)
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
        }
    }
}

#Preview {
    GardenView(path: .constant(NavigationPath()), garden: Garden(name: "테스트"))
}
