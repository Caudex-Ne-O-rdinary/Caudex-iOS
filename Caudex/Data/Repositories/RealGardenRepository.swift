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
        let garden = Garden(name: response.name, templateUrl: response.templateUrl)
        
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
}
