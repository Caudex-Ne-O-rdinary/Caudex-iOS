//
//  AppRootView.swift
//  Caudex
//

import SwiftUI

enum AppState {
    case checking
    case unregistered
    case registered(Garden)
}

enum CaudexRoute: Hashable {
    case plantRegistration
    case plantPositioning
}

struct AppRootView: View {
    @State private var appState: AppState = .checking
    @State private var path = NavigationPath()
    
    // 나중에 DI(의존성 주입) 형태로 발전시킬 수 있습니다.
    private let gardenRepository: GardenRepository = MockGardenRepository()

    var body: some View {
        NavigationStack(path: $path) {
            Group {
                switch appState {
                case .checking:
                    ProgressView("정원 확인 중...")
                    
                case .unregistered:
                    GardenCreationView(gardenRepository: gardenRepository) { garden in
                        appState = .registered(garden)
                    }
                    
                case .registered(let garden):
                    GardenView(path: $path)
                }
            }
            .navigationDestination(for: CaudexRoute.self) { route in
                switch route {
                case .plantRegistration:
                    PlantRegistrationView(path: $path)
                case .plantPositioning:
                    PlantPositioningView(path: $path)
                }
            }
        }
        .onTapGesture {
            hideKeyboard()
        }
        .task {
            await checkGardenStatus()
        }
    }
    
    @Sendable
    private func checkGardenStatus() async {
        do {
            if let garden = try await gardenRepository.fetchMyGarden() {
                appState = .registered(garden)
            } else {
                appState = .unregistered
            }
        } catch {
            // 에러 시 우선 미등록 상태로 보냄
            appState = .unregistered
        }
    }
}

#Preview("Root") {
    AppRootView()
}
