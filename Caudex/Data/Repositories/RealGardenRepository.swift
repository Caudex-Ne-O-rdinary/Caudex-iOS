//
//  RealGardenRepository.swift
//  Caudex
//

import Foundation

final class RealGardenRepository: GardenRepository {
    private let gardenService = GardenService.shared

    func fetchMyGarden() async throws -> Garden? {
        // TODO: Implement fetchMyGarden if needed
        return nil
    }

    func createGarden(name: String, templateId: Int) async throws -> Garden {
        let response = try await gardenService.createGarden(name: name, templateId: templateId)
        return Garden(name: response.name)
    }

    func fetchTemplates() async throws -> [GardenTemplateDTO] {
        return try await gardenService.fetchTemplates()
    }
}
