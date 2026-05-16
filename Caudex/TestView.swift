//
//  TestView.swift
//  Caudex
//

import SwiftUI
import Alamofire

struct TestView: View {
    @State private var logText: String = "API 테스트 로그가 여기에 표시됩니다."
    @State private var isLoading: Bool = false
    
    private let gardenService = GardenService.shared
    private let plantService = PlantService.shared

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                headerView
                
                // 1. Garden API Group
                VStack(alignment: .leading, spacing: 12) {
                    Text("Garden API")
                        .font(.headline)
                    
                    HStack {
                        testButton(title: "템플릿 조회", icon: "list.bullet") {
                            await testFetchTemplates()
                        }
                        
                        testButton(title: "정원 생성", icon: "plus.circle") {
                            await testCreateGarden()
                        }
                    }
                }
                
                // 2. Plant API Group
                VStack(alignment: .leading, spacing: 12) {
                    Text("Plant API")
                        .font(.headline)
                    
                    testButton(title: "식물 등록 (Multipart)", icon: "leaf.fill") {
                        await testRegisterPlant()
                    }
                }
                
                // 3. Log View
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("Response Log")
                            .font(.headline)
                        Spacer()
                        Button("Clear") { logText = "" }
                            .font(.caption)
                    }
                    
                    ZStack(alignment: .topLeading) {
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color(.k5))
                        
                        ScrollView {
                            Text(logText)
                                .font(.system(size: 12, design: .monospaced))
                                .padding()
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }
                    }
                    .frame(height: 300)
                }
                
                if isLoading {
                    ProgressView("요청 중...")
                        .padding()
                        .frame(maxWidth: .infinity)
                }
            }
            .padding()
        }
        .navigationTitle("API Test Board")
    }
    
    // MARK: - API Test Methods
    
    private func testFetchTemplates() async {
        appendLog("🚀 [GET] 정원 템플릿 조회 시작...")
        do {
            let (templates, rawJSON) = try await gardenService.fetchTemplatesWithRaw()
            appendLog("✅ 성공: \(templates.count)개의 템플릿")
            appendLog("📄 Raw Response: \(rawJSON)")
        } catch {
            appendLog("❌ 실패: \(error.localizedDescription)")
        }
    }
    
    private func testCreateGarden() async {
        appendLog("🚀 [POST] 정원 생성 테스트 시작...")
        do {
            let (response, rawJSON) = try await gardenService.createGardenWithRaw(name: "Test Garden", templateId: 1)
            appendLog("✅ 생성 성공!")
            appendLog("📄 Raw Response: \(rawJSON)")
        } catch {
            appendLog("❌ 실패: \(error.localizedDescription)")
        }
    }
    
    private func testRegisterPlant() async {
        appendLog("🚀 [POST] 식물 등록(Multipart) 테스트 시작...")
        
        guard let sampleImage = UIImage(systemName: "leaf.fill")?.withTintColor(.green) else {
            appendLog("❌ 실패: 샘플 이미지를 생성할 수 없습니다.")
            return
        }
        
        do {
            let (result, rawJSON) = try await plantService.registerPlantWithRaw(
                name: "테스트 식물",
                managementTip: "햇빛을 좋아해요",
                ratioX: 0.5,
                ratioY: 0.5,
                scale: 80,
                image: sampleImage
            )
            appendLog("✅ 등록 성공!")
            appendLog("📄 Raw Response: \(rawJSON)")
        } catch {
            appendLog("❌ 실패: \(error.localizedDescription)")
        }
    }
    
    // MARK: - Helper Views & Methods
    
    private var headerView: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("종합 API 검증")
                .font(.title2.bold())
            Text("현재까지 구현된 모든 Service 로직을 실제 서버와 연동하여 확인합니다.")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }
    
    private func testButton(title: String, icon: String, action: @escaping () async -> Void) -> some View {
        Button {
            isLoading = true
            Task {
                await action()
                isLoading = false
            }
        } label: {
            HStack {
                Image(systemName: icon)
                Text(title)
            }
            .padding()
            .frame(maxWidth: .infinity)
            .background(Color(.caudexPrimary))
            .foregroundStyle(.white)
            .cornerRadius(12)
        }
        .disabled(isLoading)
    }
    
    private func appendLog(_ message: String) {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm:ss"
        let timestamp = formatter.string(from: Date())
        logText += "\n[\(timestamp)] \(message)"
    }
}

#Preview {
    NavigationStack {
        TestView()
    }
}
