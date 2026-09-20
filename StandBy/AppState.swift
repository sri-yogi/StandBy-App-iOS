import SwiftUI
import Combine
import CoreLocation
import EventKit
import UserNotifications

enum AppRoute {
    case splash
    case onboarding
    case standby
}

@MainActor
final class AppState: ObservableObject {
    @Published var route: AppRoute = .splash
    @Published var hasLocation = false
    @Published var hasCalendar = false
    @Published var hasNotifications = false

    private let onboardingKey = "onboarding_completed"

    var onboardingCompleted: Bool {
        get { UserDefaults.standard.bool(forKey: onboardingKey) }
        set { UserDefaults.standard.set(newValue, forKey: onboardingKey) }
    }

    var allRequiredGranted: Bool {
        hasLocation && hasCalendar && hasNotifications
    }

    init() {m
        refreshPermissions()
    }

    func refreshPermissions() {
        let locationStatus = CLLocationManager().authorizationStatus
        hasLocation = locationStatus == .authorizedWhenInUse || locationStatus == .authorizedAlways

        let calendarStatus = EKEventStore.authorizationStatus(for: .event)
        if #available(iOS 17.0, *) {
            hasCalendar = calendarStatus == .fullAccess
        } else {
            hasCalendar = calendarStatus == .authorized
        }

        UNUserNotificationCenter.current().getNotificationSettings { settings in
            DispatchQueue.main.async {
                self.hasNotifications = settings.authorizationStatus == .authorized
                    || settings.authorizationStatus == .provisional
            }
        }
    }

    func finishOnboarding() {
        onboardingCompleted = true
        route = .standby
    }

    func goToOnboarding() {
        route = .onboarding
    }
}
