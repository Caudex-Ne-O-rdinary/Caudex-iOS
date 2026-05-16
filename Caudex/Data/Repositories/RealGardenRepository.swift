//
//  RealGardenRepository.swift
//  Caudex
//

import Foundation

final class RealGardenRepository: GardenRepository {
    private let gardenService = GardenService.shared
    private let storageKey = "saved_garden_data"
    private let decoder = JSONDecoder()
    private let encoder = JSONEncoder()

    func fetchMyGarden() async throws -> Garden? {
        guard let data = UserDefaults.standard.data(forKey: storageKey) else {
            return nil
        }
        return try? decoder.decode(Garden.self, from: data)
    }

    func createGarden(name: String, templateId: Int) async throws -> Garden {
        let response = try await gardenService.createGarden(name: name, templateId: templateId)
        
        // gardenUrl (예: "https://.../api/gardens/uuid") 에서 uuid 추출 시도
        var serverUUID: UUID = UUID()
        if let gardenUrl = response.gardenUrl,
           let lastPathComponent = gardenUrl.split(separator: "/").last,
           let uuid = UUID(uuidString: String(lastPathComponent)) {
            serverUUID = uuid
        }
        
        let garden = Garden(id: serverUUID, name: response.name, templateUrl: response.templateUrl)
        
        print("🌳 [Garden Created]: \(garden.name) (ID: \(garden.id))")
        
        // 로컬에 저장하여 앱 재시작 시 유지되도록 함
        if let data = try? encoder.encode(garden) {
            UserDefaults.standard.set(data, forKey: storageKey)
        }
        
        return garden
    }

    func fetchTemplates() async throws -> [GardenTemplateDTO] {
        return try await gardenService.fetchTemplates()
    }

    func fetchGardenDetail(uuid: String) async throws -> Garden {
        let detail = try await gardenService.fetchGardenDetail(uuid: uuid)
        
        // 로컬에 저장된 기본 정보(이름 등)를 가져와서 합쳐야 할 수 있음
        var currentGarden = try await fetchMyGarden() ?? Garden(name: "알 수 없는 정원")
        currentGarden.templateUrl = detail.templateUrl
        currentGarden.plants = detail.plants
        
        // 동기화된 정보를 다시 로컬에 저장
        if let data = try? encoder.encode(currentGarden) {
            UserDefaults.standard.set(data, forKey: storageKey)
        }
        
        return currentGarden
    }
}
