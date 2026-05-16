//
//  GardenDTOs.swift
//  Caudex
//

import Foundation

// MARK: - Garden Templates
struct GardenTemplatesResponseDTO: Codable {
    let templates: [GardenTemplateDTO]
}

struct GardenTemplateDTO: Codable, Identifiable {
    let id: Int
    let name: String
    let imageUrl: String
    
    enum CodingKeys: String, CodingKey {
        case id = "templateId"
        case name
        case imageUrl
    }
}

// MARK: - Garden Requests
struct CreateGardenRequest: Codable {
    let name: String
    let templateId: Int
}

// MARK: - Garden Responses
struct CreateGardenResponseDTO: Codable {
    let gardenUrl: String?
    let name: String
    let templateUrl: String
    let createdAt: String
}

// MARK: - Garden Detail
struct GardenDetailResponseDTO: Codable {
    let templateUrl: String
    let plants: [GardenPlantDTO]
}

struct GardenPlantDTO: Codable, Identifiable, Hashable {
    var id: Int { plantId }
    let plantId: Int
    let ratioX: Double
    let ratioY: Double
    let scale: Int
    let plantUrl: String
}
