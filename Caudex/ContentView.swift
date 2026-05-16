//
//  ContentView.swift
//  Caudex
//
//  Created by oliver on 5/16/26.
//

import Alamofire
import SwiftUI

struct ContentView: View {
    @State private var responseText = "아직 요청하지 않았습니다."
    @State private var statusCode: Int?
    @State private var isLoading = false

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 20) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("API Test")
                        .font(.largeTitle.bold())
                    Text("GET /api/test")
                        .font(.headline)
                        .foregroundStyle(.secondary)
                }

                VStack(alignment: .leading, spacing: 8) {
                    Text("Headers")
                        .font(.headline)
                    Text("X-Device-UID: 기기 UID값")
                    Text("X-OS-Type: ios")
                }
                .font(.subheadline)

                Button {
                    sendTestRequest()
                } label: {
                    if isLoading {
                        ProgressView()
                    } else {
                        Label("Send Test Request", systemImage: "paperplane")
                    }
                }
                .buttonStyle(.borderedProminent)
                .disabled(isLoading)

                VStack(alignment: .leading, spacing: 8) {
                    Text("Response")
                        .font(.headline)

                    if let statusCode {
                        Text("Status: \(statusCode)")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(statusCode.isSuccessStatusCode ? .green : .red)
                    }

                    ScrollView {
                        Text(responseText)
                            .font(.system(.body, design: .monospaced))
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .textSelection(.enabled)
                    }
                    .frame(maxHeight: .infinity)
                }

                Spacer()
            }
            .padding()
            .navigationTitle("Caudex")
        }
    }

    private func sendTestRequest() {
        isLoading = true
        statusCode = nil
        responseText = "요청 중..."

        APIManager.shared
            .request("/api/test")
            .validate()
            .responseString { response in
                isLoading = false
                statusCode = response.response?.statusCode

                switch response.result {
                case .success(let text):
                    responseText = text
                case .failure(let error):
                    responseText = error.localizedDescription
                }
            }
    }
}

private extension Int {
    var isSuccessStatusCode: Bool {
        (200..<300).contains(self)
    }
}

#Preview {
    ContentView()
}
