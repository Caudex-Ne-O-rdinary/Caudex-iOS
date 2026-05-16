//
//  Garden.swift
//  Caudex
//

import Foundation

struct Garden: Identifiable, Codable, Hashable {
    let id: UUID
    var name: String
    var templateUrl: String?
    var plants: [GardenPlantDTO]

    init(id: UUID = UUID(), name: String, templateUrl: String? = nil, plants: [GardenPlantDTO] = []) {
        self.id = id
        self.name = name
        self.templateUrl = templateUrl
        self.plants = plants
    }
}
