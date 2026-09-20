import SwiftUI
import Combine

enum ClockFaceType: String, CaseIterable, Identifiable {
    case weatherSplit
    case minimalDigital
    case retroRadial
    case analogCalendar
    case musicPlayer
    case minimalWeatherCard
    case radialShortcuts
    case gridBlueprint
    case minimalText

    var id: String { rawValue }

    var title: String {
        switch self {
        case .weatherSplit: return "Weather & Date"
        case .minimalDigital: return "Minimal Digital"
        case .retroRadial: return "Retro Radial"
        case .analogCalendar: return "Analog & Calendar"
        case .musicPlayer: return "Now Playing"
        case .minimalWeatherCard: return "Framed Weather"
        case .radialShortcuts: return "Quick Actions"
        case .gridBlueprint: return "Blueprint Grid"
        case .minimalText: return "Natural Text"
        }
    }
}

struct StandbyLayout: Identifiable {
    let id: String
    let name: String
    let type: ClockFaceType
}

@MainActor
final class SettingsStore: ObservableObject {
    @Published var isOnboardingCompleted: Bool { didSet { set("onboarding_done", isOnboardingCompleted) } }
    @Published var isStandbyEnabled: Bool { didSet { set("standby_enabled", isStandbyEnabled) } }
    @Published var autoStartOnCharging: Bool { didSet { set("auto_start_charging", autoStartOnCharging) } }
    @Published var exitOnDisconnect: Bool { didSet { set("exit_disconnect", exitOnDisconnect) } }
    @Published var keepScreenOn: Bool { didSet { set("keep_screen_on", keepScreenOn) } }
    @Published var is24Hour: Bool { didSet { set("is_24_hour", is24Hour) } }
    @Published var showSeconds: Bool { didSet { set("show_seconds", showSeconds) } }
    @Published var isFahrenheit: Bool { didSet { set("is_fahrenheit", isFahrenheit) } }
    @Published var ambientTimeoutSeconds: Int { didSet { set("ambient_timeout", ambientTimeoutSeconds) } }
    @Published var activeFaceIndex: Int { didSet { set("active_layout_index", activeFaceIndex) } }
    @Published var darkRoomLevel: Int { didSet { set("dark_room_level_v2", darkRoomLevel) } }
    @Published var burnInFixEnabled: Bool { didSet { set("pixel_burn_in_fix_enabled", burnInFixEnabled) } }
    @Published var isNothingAlbumArtEnabled: Bool { didSet { set("nothing_album_art_enabled", isNothingAlbumArtEnabled) } }
    @Published var typography: String { didSet { set("typography_selection", typography) } }
    @Published var minimalDigitalFont: String { didSet { set("minimal_digital_font", minimalDigitalFont) } }
    @Published var userBrightness: Double { didSet { set("user_brightness", userBrightness) } }

    let layouts: [StandbyLayout] = [
        .init(id: "layout_1", name: "Weather & Date", type: .weatherSplit),
        .init(id: "layout_2", name: "Minimal Digital", type: .minimalDigital),
        .init(id: "layout_3", name: "Retro Radial", type: .retroRadial),
        .init(id: "layout_4", name: "Analog & Calendar", type: .analogCalendar),
        .init(id: "layout_5", name: "Now Playing", type: .musicPlayer),
        .init(id: "layout_6", name: "Framed Weather", type: .minimalWeatherCard),
        .init(id: "layout_7", name: "Quick Actions", type: .radialShortcuts),
        .init(id: "layout_8", name: "Blueprint Grid", type: .gridBlueprint),
        .init(id: "layout_9", name: "Natural Text", type: .minimalText)
    ]

    var faceNames: [String] { layouts.map(\.name) }

    init() {
        let d = UserDefaults.standard
        isOnboardingCompleted = d.object(forKey: "onboarding_done") as? Bool ?? false
        isStandbyEnabled = d.object(forKey: "standby_enabled") as? Bool ?? true
        autoStartOnCharging = d.object(forKey: "auto_start_charging") as? Bool ?? true
        exitOnDisconnect = d.object(forKey: "exit_disconnect") as? Bool ?? true
        keepScreenOn = d.object(forKey: "keep_screen_on") as? Bool ?? true
        is24Hour = d.object(forKey: "is_24_hour") as? Bool ?? false
        showSeconds = d.object(forKey: "show_seconds") as? Bool ?? true
        isFahrenheit = d.object(forKey: "is_fahrenheit") as? Bool ?? false
        ambientTimeoutSeconds = d.object(forKey: "ambient_timeout") as? Int ?? 60
        activeFaceIndex = d.object(forKey: "active_layout_index") as? Int ?? 0
        darkRoomLevel = d.object(forKey: "dark_room_level_v2") as? Int ?? 2
        burnInFixEnabled = d.bool(forKey: "pixel_burn_in_fix_enabled")
        isNothingAlbumArtEnabled = d.object(forKey: "nothing_album_art_enabled") as? Bool ?? true
        typography = d.string(forKey: "typography_selection") ?? "Geist"
        minimalDigitalFont = d.string(forKey: "minimal_digital_font") ?? "pixcel"
        if d.object(forKey: "user_brightness") == nil {
            userBrightness = UIScreen.main.brightness
        } else {
            userBrightness = d.double(forKey: "user_brightness")
        }
    }

    private func set(_ key: String, _ value: Bool) { UserDefaults.standard.set(value, forKey: key) }
    private func set(_ key: String, _ value: Int) { UserDefaults.standard.set(value, forKey: key) }
    private func set(_ key: String, _ value: Double) { UserDefaults.standard.set(value, forKey: key) }
    private func set(_ key: String, _ value: String) { UserDefaults.standard.set(value, forKey: key) }
}
