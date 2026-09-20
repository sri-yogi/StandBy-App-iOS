import SwiftUI

struct WeatherSplitFace: View {
    let now: Date
    @ObservedObject var settings: SettingsStore
    @ObservedObject var weatherStore: WeatherStore

    var body: some View {
        HStack(spacing: 16) {
            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 8) {
                    Text(weatherStore.weather.cityName)
                        .font(.app(.geistMono, size: 18))
                    Image(systemName: "location.fill")
                        .font(.system(size: 11))
                }

                Text("\(temp(weatherStore.weather.temperatureCelsius))")
                    .font(.app(.ndot, size: 72))
                    .minimumScaleFactor(0.5)
                    .lineLimit(1)

                Spacer()

                Image(systemName: "sun.max.fill")
                    .font(.system(size: 18))
                Text(weatherStore.weather.conditionText)
                    .font(.app(.geistMono, size: 16))
                Text("FEELS LIKE \(temp(weatherStore.weather.apparentTemperatureCelsius))°")
                    .font(.app(.geistMono, size: 16))
            }
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
            .padding(20)

            VStack(spacing: 12) {
                ZStack {
                    RoundedRectangle(cornerRadius: 16)
                        .fill(Color.white.opacity(0.08))
                    Text(dayNumber)
                        .font(.app(.nstyle, size: 84))
                        .minimumScaleFactor(0.4)
                        .foregroundStyle(.white)
                }

                ZStack {
                    RoundedRectangle(cornerRadius: 16)
                        .fill(Color.white.opacity(0.08))
                    VStack(spacing: 4) {
                        Text(monthWeekday)
                        Text(timeString)
                    }
                    .font(.app(.geistRegular, size: 18))
                    .foregroundStyle(.white)
                }
                .frame(height: 90)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .padding(16)
        .background(Color.black)
    }

    private func temp(_ celsius: Double) -> Int {
        weatherStore.displayTemp(celsius, fahrenheit: settings.isFahrenheit)
    }

    private var dayNumber: String {
        let f = DateFormatter()
        f.dateFormat = "d"
        return f.string(from: now)
    }

    private var monthWeekday: String {
        let f = DateFormatter()
        f.dateFormat = "EEE MMM"
        return f.string(from: now)
    }

    private var timeString: String {
        let f = DateFormatter()
        f.dateFormat = settings.is24Hour ? "HH:mm" : "h:mm a"
        return f.string(from: now)
    }
}
