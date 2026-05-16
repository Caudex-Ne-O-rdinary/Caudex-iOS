//
//  RealPlantRepository.swift
//  Caudex
//

import Foundation
import UIKit

final class RealPlantRepository: PlantRepository {
    private let plantService = PlantService.shared

    func registerPlant(
        name: String,
        managementTip: String,
        ratioX: Double,
        ratioY: Double,
        scale: Int,
        image: UIImage
    ) async throws -> PlantRegistrationResponseDTO {
        return try await plantService.registerPlant(
            name: name,
            managementTip: managementTip,
            ratioX: ratioX,
            ratioY: ratioY,
            scale: scale,
            image: image
        )
    }
}
