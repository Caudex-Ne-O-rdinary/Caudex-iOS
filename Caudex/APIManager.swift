//
//  APIManager.swift
//  Caudex
//
//  Created by Codex on 5/16/26.
//

import Alamofire
import Foundation
import UIKit

final class CommonHeaderInterceptor: RequestInterceptor {
    func adapt(
        _ urlRequest: URLRequest,
        for session: Session,
        completion: @escaping (Result<URLRequest, Error>) -> Void
    ) {
        var request = urlRequest
        let deviceUID = UIDevice.current.identifierForVendor?.uuidString ?? "unknown_uid"
        
        print("📱 [Device UID]: \(deviceUID)")

        request.setValue(deviceUID, forHTTPHeaderField: "X-Device-UID")
        request.setValue("ios", forHTTPHeaderField: "X-OS-Type")

        completion(.success(request))
    }
}

final class APILogger: EventMonitor {
    func requestDidFinish(_ request: Request) {
        print("➡️ [API Request]: \(request.request?.httpMethod ?? "") \(request.request?.url?.absoluteString ?? "")")
    }

    func request<Value>(_ request: DataRequest, didParseResponse response: DataResponse<Value, AFError>) {
        let statusCode = response.response?.statusCode ?? 0
        let statusEmoji = (200...299).contains(statusCode) ? "✅" : "❌"
        
        print("\(statusEmoji) [API Response]: \(statusCode) | \(request.request?.url?.path ?? "")")
        
        if let data = response.data, let jsonString = String(data: data, encoding: .utf8) {
            print("📦 [Response Body]: \(jsonString)")
        } else {
            print("📦 [Response Body]: 데이터가 없거나 변환할 수 없습니다.")
        }
        
        if let error = response.error {
            print("❗ [API Error]: \(error.localizedDescription)")
        }
    }
}

final class APIManager {
    static let shared = APIManager()

    private let baseURL = "https://caudex.duckdns.org"
    let session: Session

    private init() {
        session = Session(
            interceptor: CommonHeaderInterceptor(),
            eventMonitors: [APILogger()]
        )
    }

    func request(_ path: String, method: HTTPMethod = .get) -> DataRequest {
        session.request(baseURL + path, method: method)
    }

    func upload(
        _ path: String,
        method: HTTPMethod = .post,
        multipartFormData: @escaping (MultipartFormData) -> Void
    ) -> UploadRequest {
        session.upload(
            multipartFormData: multipartFormData,
            to: baseURL + path,
            method: method
        )
    }
}
