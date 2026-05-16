//
//  Garden.swift
//  Caudex
//

import Foundation

struct Garden: Identifiable, Codable {
    let id: UUID
    var name: String
    var templateUrl: String?

    init(id: UUID = UUID(), name: String, templateUrl: String? = nil) {
        self.id = id
        self.name = name
        self.templateUrl = templateUrl
    }
}
