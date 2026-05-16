//
//  GardenRepository.swift
//  Caudex
//

import Foundation

protocol GardenRepository {
    func fetchMyGarden() async throws -> Garden?
    func createGarden(name: String, templateId: Int) async throws -> Garden
    func fetchTemplates() async throws -> [GardenTemplateDTO]
    func fetchGardenDetail(uuid: String) async throws -> Garden
}

final class MockGardenRepository: GardenRepository {
    private let storageKey = "saved_garden_data"
    private let decoder = JSONDecoder()
    private let encoder = JSONEncoder()

    func fetchMyGarden() async throws -> Garden? {
        // 네트워크 지연 시뮬레이션 (0.5초)
        try await Task.sleep(nanoseconds: 500_000_000)
        
        guard let data = UserDefaults.standard.data(forKey: storageKey) else {
            return nil
        }
        
        return try decoder.decode(Garden.self, from: data)
    }

    func createGarden(name: String, templateId: Int) async throws -> Garden {
        // 네트워크 지연 시뮬레이션 (0.5초)
        try await Task.sleep(nanoseconds: 500_000_000)
        
        let newGarden = Garden(name: name)
        let data = try encoder.encode(newGarden)
        UserDefaults.standard.set(data, forKey: storageKey)
        
        return newGarden
    }

    func fetchTemplates() async throws -> [GardenTemplateDTO] {
        // 네트워크 지연 시뮬레이션 (0.5초)
        try await Task.sleep(nanoseconds: 500_000_000)
        
        return [
            GardenTemplateDTO(id: 1, name: "초원", imageUrl: "https://example.com/1.png"),
            GardenTemplateDTO(id: 2, name: "사막", imageUrl: "https://example.com/2.png"),
            GardenTemplateDTO(id: 3, name: "숲", imageUrl: "https://example.com/3.png")
        ]
    }

    func fetchGardenDetail(uuid: String) async throws -> Garden {
        try await Task.sleep(nanoseconds: 500_000_000)
        return Garden(name: "Mock Garden", templateUrl: "https://example.com/bg.png")
    }
}
