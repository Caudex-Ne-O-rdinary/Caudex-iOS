//
//  GardenService.swift
//  Caudex
//

import Alamofire
import Foundation

final class GardenService {
    static let shared = GardenService()
    private let apiManager = APIManager.shared
    private let baseURL = "https://caudex.duckdns.org/api/gardens"

    /// 정원 템플릿 목록 조회 (GET /api/gardens)
    func fetchTemplates() async throws -> [GardenTemplateDTO] {
        let task = apiManager.request("/api/gardens", method: .get)
            .serializingDecodable(BaseResponse<GardenTemplatesResponseDTO>.self)
        
        let response = try await task.value
        
        if response.isSuccess, let result = response.result {
            return result.templates
        } else {
            throw NSError(domain: "GardenService", code: -1, userInfo: [NSLocalizedDescriptionKey: response.message])
        }
    }

    /// 정원 템플릿 목록 조회 (원본 데이터 포함 - 디버깅용)
    func fetchTemplatesWithRaw() async throws -> ([GardenTemplateDTO], String) {
        let request = apiManager.session.request(baseURL)
        let dataTask = request.serializingData()
        let data = try await dataTask.value
        
        let rawJSON = String(data: data, encoding: .utf8) ?? "문자열 변환 실패"
        
        do {
            let response = try JSONDecoder().decode(BaseResponse<GardenTemplatesResponseDTO>.self, from: data)
            if response.isSuccess, let result = response.result {
                return (result.templates, rawJSON)
            } else {
                return ([], rawJSON)
            }
        } catch {
            return ([], rawJSON)
        }
    }

    /// 정원 상세 정보 조회 (GET /api/gardens/{gardenUuid})
    func fetchGardenDetail(uuid: String) async throws -> GardenDetailResponseDTO {
        let task = apiManager.request("/api/gardens/\(uuid)", method: .get)
            .serializingDecodable(BaseResponse<GardenDetailResponseDTO>.self)
        
        let response = try await task.value
        
        if response.isSuccess, let result = response.result {
            return result
        } else {
            throw NSError(domain: "GardenService", code: -1, userInfo: [NSLocalizedDescriptionKey: response.message])
        }
    }

    /// 정원 생성 (POST /api/gardens)
    func createGarden(name: String, templateId: Int) async throws -> CreateGardenResponseDTO {
        let requestDTO = CreateGardenRequest(name: name, templateId: templateId)
        let task = apiManager.session.request(
            baseURL,
            method: .post,
            parameters: requestDTO,
            encoder: JSONParameterEncoder.default
        ).serializingDecodable(BaseResponse<CreateGardenResponseDTO>.self)
        
        let response = try await task.value
        
        if response.isSuccess, let result = response.result {
            return result
        } else {
            throw NSError(domain: "GardenService", code: -1, userInfo: [NSLocalizedDescriptionKey: response.message])
        }
    }

    /// 정원 생성 (원본 데이터 포함 - 디버깅용)
    func createGardenWithRaw(name: String, templateId: Int) async throws -> (CreateGardenResponseDTO, String) {
        let requestDTO = CreateGardenRequest(name: name, templateId: templateId)
        let request = apiManager.session.request(
            baseURL,
            method: .post,
            parameters: requestDTO,
            encoder: JSONParameterEncoder.default
        )
        let dataTask = request.serializingData()
        let data = try await dataTask.value
        
        let rawJSON = String(data: data, encoding: .utf8) ?? "문자열 변환 실패"
        
        do {
            let response = try JSONDecoder().decode(BaseResponse<CreateGardenResponseDTO>.self, from: data)
            if response.isSuccess, let result = response.result {
                return (result, rawJSON)
            } else {
                throw NSError(domain: "GardenService", code: -1, userInfo: [NSLocalizedDescriptionKey: rawJSON])
            }
        } catch {
            throw NSError(domain: "GardenService", code: -1, userInfo: [NSLocalizedDescriptionKey: rawJSON])
        }
    }
}
