import Foundation
import Combine
import CoreLocation

struct WeatherInfo {
    var cityName: String = "London"
    var temperatureCelsius: Double = 22
    var apparentTemperatureCelsius: Double = 21
    var conditionText: String = "SUNNY"
    var weatherCode: Int = 0
    var isError: Bool = false
}

@MainActor
final class WeatherStore: NSObject, ObservableObject, CLLocationManagerDelegate {
    @Published var weather = WeatherInfo()

    private let locationManager = CLLocationManager()
    private var lastFetch: Date = .distantPast
    private let cache: TimeInterval = 30 * 60

    override init() {
        super.init()
        locationManager.delegate = self
        locationManager.desiredAccuracy = kCLLocationAccuracyKilometer
    }

    func refresh(force: Bool = false) {
        if !force, Date().timeIntervalSince(lastFetch) < cache { return }
        locationManager.requestWhenInUseAuthorization()
        locationManager.requestLocation()
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        let loc = locations.last ?? CLLocation(latitude: 51.5074, longitude: -0.1278)
        Task { await fetch(lat: loc.coordinate.latitude, lon: loc.coordinate.longitude, location: loc) }
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        Task { await fetch(lat: 51.5074, lon: -0.1278, location: nil) }
    }

    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        refresh(force: true)
    }

    private func fetch(lat: Double, lon: Double, location: CLLocation?) async {
        var city = "London"
        if let location {
            city = await reverseCity(location)
        }

        guard let url = URL(string:
            "https://api.open-meteo.com/v1/forecast?latitude=\(lat)&longitude=\(lon)&current=temperature_2m,apparent_temperature,weather_code"
        ) else { return }

        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            let json = try JSONSerialization.jsonObject(with: data) as? [String: Any]
            let current = json?["current"] as? [String: Any]
            let temp = current?["temperature_2m"] as? Double ?? 22
            let feels = current?["apparent_temperature"] as? Double ?? temp
            let code = current?["weather_code"] as? Int ?? 0

            weather = WeatherInfo(
                cityName: city,
                temperatureCelsius: temp,
                apparentTemperatureCelsius: feels,
                conditionText: Self.condition(for: code),
                weatherCode: code,
                isError: false
            )
            lastFetch = Date()
        } catch {
            weather.cityName = city
        }
    }

    private func reverseCity(_ location: CLLocation) async -> String {
        await withCheckedContinuation { cont in
            CLGeocoder().reverseGeocodeLocation(location) { marks, _ in
                let name = marks?.first?.locality
                    ?? marks?.first?.subAdministrativeArea
                    ?? marks?.first?.administrativeArea
                    ?? "London"
                cont.resume(returning: name)
            }
        }
    }

    static func condition(for code: Int) -> String {
        switch code {
        case 0: return "SUNNY"
        case 1, 2: return "MOSTLY CLEAR"
        case 3: return "CLOUDY"
        case 45, 48: return "FOG"
        case 51, 53, 55, 56, 57: return "DRIZZLE"
        case 61, 63, 65, 66, 67, 80, 81, 82: return "RAIN"
        case 71, 73, 75, 77, 85, 86: return "SNOW"
        case 95, 96, 99: return "THUNDER"
        default: return "CLEAR"
        }
    }

    func displayTemp(_ celsius: Double, fahrenheit: Bool) -> Int {
        let value = fahrenheit ? (celsius * 9 / 5 + 32) : celsius
        return Int(value.rounded())
    }
}
