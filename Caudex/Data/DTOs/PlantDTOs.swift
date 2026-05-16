//
//  PlantDTOs.swift
//  Caudex
//

import Foundation

// MARK: - Plant Registration (Swagger: result field)
struct PlantRegistrationResponseDTO: Codable {
    let plantId: Int
    let imageUrl: String
}

// MARK: - Diary
struct CreateDiaryRequest: Codable {
    let content: String
}
