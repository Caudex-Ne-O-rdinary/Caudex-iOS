//
//  PlantService.swift
//  Caudex
//

import Alamofire
import Foundation
import UIKit

final class PlantService {
    static let shared = PlantService()
    private let apiManager = APIManager.shared
    private let baseURL = "https://caudex.duckdns.org/api/plants"

    /// 식물 등록 (POST /api/plants)
    func registerPlant(
        name: String,
        managementTip: String,
        ratioX: Double,
        ratioY: Double,
        scale: Int,
        image: UIImage
    ) async throws -> PlantRegistrationResponseDTO {
        let (result, _) = try await registerPlantWithRaw(name: name, managementTip: managementTip, ratioX: ratioX, ratioY: ratioY, scale: scale, image: image)
        return result
    }

    /// 식물 등록 (원본 데이터 포함 - 디버깅용)
    func registerPlantWithRaw(
        name: String,
        managementTip: String,
        ratioX: Double,
        ratioY: Double,
        scale: Int,
        image: UIImage
    ) async throws -> (PlantRegistrationResponseDTO, String) {
        guard let imageData = image.jpegData(compressionQuality: 0.8) else {
            throw NSError(domain: "PlantService", code: -1, userInfo: [NSLocalizedDescriptionKey: "이미지 데이터 변환 실패"])
        }

        let plantInfo: [String: Any] = [
            "name": name,
            "managementTip": managementTip,
            "ratioX": ratioX,
            "ratioY": ratioY,
            "scale": scale
        ]
        let jsonData = try JSONSerialization.data(withJSONObject: plantInfo)

        let request = apiManager.upload(
            "/api/plants",
            method: .post,
            multipartFormData: { multipart in
                multipart.append(imageData, withName: "image", fileName: "plant.jpg", mimeType: "image/jpeg")
                // 포스트맨 검증 결과에 따라 dto로 확정
                multipart.append(jsonData, withName: "dto", mimeType: "application/json")
            }
        )
        
        let dataTask = request.serializingData()
        let data = try await dataTask.value
        let rawJSON = String(data: data, encoding: .utf8) ?? "문자열 변환 실패"

        do {
            let response = try JSONDecoder().decode(BaseResponse<PlantRegistrationResponseDTO>.self, from: data)
            if response.isSuccess, let result = response.result {
                return (result, rawJSON)
            } else {
                throw NSError(domain: "PlantService", code: -1, userInfo: [NSLocalizedDescriptionKey: response.message])
            }
        } catch {
            throw NSError(domain: "PlantService", code: -1, userInfo: [NSLocalizedDescriptionKey: "파싱 실패: \(error.localizedDescription)\n원본: \(rawJSON)"])
        }
    }
}
