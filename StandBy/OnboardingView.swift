import SwiftUI
import Combine
import CoreLocation
import EventKit
import UserNotifications

struct OnboardingView: View {
    @EnvironmentObject private var appState: AppState
    @StateObject private var permissions = PermissionController()

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            VStack(alignment: .leading, spacing: 16) {
                Text("Allow access")
                    .font(.largeTitle.bold())
                    .foregroundStyle(.white)

                Text("Needed for weather, events, and alerts.")
                    .foregroundStyle(.white.opacity(0.6))

                permissionRow("Location", granted: appState.hasLocation) {
                    permissions.requestLocation()
                }
                permissionRow("Calendar", granted: appState.hasCalendar) {
                    permissions.requestCalendar()
                }
                permissionRow("Notifications", granted: appState.hasNotifications) {
                    permissions.requestNotifications()
                }

                Button("Continue") {
                    appState.finishOnboarding()
                }
                .font(.headline)
                .foregroundStyle(.black)
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.white)
                .clipShape(Capsule())
                .padding(.top, 20)
            }
            .padding(32)
        }
        .onAppear {
            permissions.appState = appState
            appState.refreshPermissions()
        }
    }

    func permissionRow(_ title: String, granted: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack {
                Text(title).foregroundStyle(.white)
                Spacer()
                Image(systemName: granted ? "checkmark.circle.fill" : "circle")
                    .foregroundStyle(granted ? .green : .white.opacity(0.35))
            }
            .padding()
            .background(Color.white.opacity(0.12))
            .cornerRadius(12)
        }
    }
}

@MainActor
final class PermissionController: NSObject, ObservableObject, CLLocationManagerDelegate {
    @Published var dummy = 0
    weak var appState: AppState?
    private let locationManager = CLLocationManager()
    private let eventStore = EKEventStore()

    override init() {
        super.init()
        locationManager.delegate = self
        locationManager.desiredAccuracy = kCLLocationAccuracyKilometer
    }

    func requestLocation() {
        let status = locationManager.authorizationStatus
        if status == .denied || status == .restricted {
            openSettings()
            return
        }
        locationManager.requestWhenInUseAuthorization()
    }

    func requestCalendar() {
        let status = EKEventStore.authorizationStatus(for: .event)
        if status == .denied || status == .restricted {
            openSettings()
            return
        }
        if #available(iOS 17.0, *) {
            eventStore.requestFullAccessToEvents { _, _ in
                DispatchQueue.main.async {
                    self.appState?.refreshPermissions()
                }
            }
        } else {
            eventStore.requestAccess(to: .event) { _, _ in
                DispatchQueue.main.async {
                    self.appState?.refreshPermissions()
                }
            }
        }
    }

    func requestNotifications() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { _, _ in
            DispatchQueue.main.async {
                self.appState?.refreshPermissions()
            }
        }
    }

    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        appState?.refreshPermissions()
    }

    private func openSettings() {
        if let url = URL(string: UIApplication.openSettingsURLString) {
            UIApplication.shared.open(url)
        }
    }
}
