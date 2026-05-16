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

final class APIManager {
    static let shared = APIManager()

    private let baseURL = "https://caudex.duckdns.org"
    let session: Session

    private init() {
        session = Session(interceptor: CommonHeaderInterceptor())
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
