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
    case plantPositioning(DraftPlant, Garden)
}

struct DraftPlant: Hashable {
    let name: String
    let managementTip: String
    let image: UIImage
    
    func hash(into hasher: inout Hasher) {
        hasher.combine(name)
        hasher.combine(managementTip)
    }
    
    static func == (lhs: DraftPlant, rhs: DraftPlant) -> Bool {
        lhs.name == rhs.name && lhs.managementTip == rhs.managementTip
    }
}

struct AppRootView: View {
    @State private var appState: AppState = .checking
    @State private var path = NavigationPath()
    
    // 실제 서버 연동을 위해 RealGardenRepository를 사용합니다.
    private let gardenRepository: GardenRepository = RealGardenRepository()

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
                    GardenView(path: $path, garden: garden)
                }
            }
            .navigationDestination(for: CaudexRoute.self) { route in
                switch route {
                case .plantRegistration:
                    // 등록 시작 시점의 가든 정보를 넘겨줘야 하므로, 
                    // 앱 상태가 registered일 때의 가든을 가져와야 합니다.
                    if case .registered(let garden) = appState {
                        PlantRegistrationView(path: $path, garden: garden)
                    }
                case .plantPositioning(let draft, let garden):
                    PlantPositioningView(path: $path, draft: draft, garden: garden)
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
