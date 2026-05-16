//
//  PlantRepository.swift
//  Caudex
//

import Foundation
import UIKit

protocol PlantRepository {
    func registerPlant(
        name: String,
        managementTip: String,
        ratioX: Double,
        ratioY: Double,
        scale: Int,
        image: UIImage
    ) async throws -> PlantRegistrationResponseDTO
}
