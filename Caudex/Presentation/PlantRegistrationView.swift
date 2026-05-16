//
//  PlantRegistrationView.swift
//  Caudex
//

import SwiftUI
import PhotosUI

struct PlantRegistrationView: View {
    @Binding var path: NavigationPath
    let garden: Garden
    
    @State private var plantName: String = ""
    @State private var managementTip: String = ""
    @State private var selectedItem: PhotosPickerItem?
    @State private var selectedUIImage: UIImage?
    
    private let nameLimit = 10
    private let tipLimit = 100
    
    var body: some View {
        ZStack {
            Color(.k50)
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 32) {
                        // 1. 식물 이미지 선택
                        PhotosPicker(selection: $selectedItem, matching: .images) {
                            ZStack {
                                RoundedRectangle(cornerRadius: 16)
                                    .fill(Color(.k5))
                                    .frame(width: 150, height: 150)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 16)
                                            .stroke(Color(.k200), lineWidth: 1)
                                    )
                                
                                if let selectedUIImage {
                                    Image(uiImage: selectedUIImage)
                                        .resizable()
                                        .scaledToFill()
                                        .frame(width: 150, height: 150)
                                        .clipShape(RoundedRectangle(cornerRadius: 16))
                                } else {
                                    Image(systemName: "camera.fill")
                                        .font(.system(size: 40))
                                        .foregroundStyle(Color(.k400))
                                }
                            }
                        }
                        .padding(.top, 32)
                        .onChange(of: selectedItem) { oldValue, newValue in
                            Task {
                                if let data = try? await newValue?.loadTransferable(type: Data.self),
                                   let uiImage = UIImage(data: data) {
                                    await MainActor.run {
                                        selectedUIImage = uiImage
                                    }
                                }
                            }
                        }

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
                            characterCountText: "\(managementTip.count)/\(tipLimit)",
                            isError: managementTip.count >= tipLimit
                        ) {
                            CaudexTextArea(
                                placeholder: "물 주기, 햇빛 등 관리 노하우를 적어주세요",
                                text: $managementTip,
                                maxLength: tipLimit,
                                isError: managementTip.count >= tipLimit
                            )
                        }
                        .padding(.horizontal)
                    }
                    .padding(.bottom, 24)
                }
                
                // 4. 다음 버튼 (하단 고정)
                Button {
                    if let uiImage = selectedUIImage {
                        let draft = DraftPlant(name: plantName, managementTip: managementTip, image: uiImage)
                        path.append(CaudexRoute.plantPositioning(draft, garden))
                    }
                } label: {
                    Text("다음")
                }
                .buttonStyle(.bottom)
                .padding(.horizontal, 20)
                .padding(.vertical, 12)
                .disabled(plantName.trimmingCharacters(in: .whitespaces).isEmpty || 
                          managementTip.trimmingCharacters(in: .whitespaces).isEmpty || 
                          selectedUIImage == nil)
            }
        }
        .navigationTitle("식물 업로드")
    }
}

#Preview {
    NavigationStack {
        PlantRegistrationView(path: .constant(NavigationPath()), garden: Garden(name: "테스트"))
    }
}
