import SwiftUI

struct WeatherCardFace: View {
    let now: Date
    @ObservedObject var settings: SettingsStore
    @ObservedObject var weatherStore: WeatherStore

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            HStack {
                outlinedCircle(hourString)
                    .offset(x: -40)
                Spacer()
                outlinedCircle(minuteString)
                    .offset(x: 40)
            }

            VStack(spacing: 6) {
                HStack(spacing: 6) {
                    Text(weatherStore.weather.cityName)
                        .font(.app(.geistRegular, size: 20))
                    Image(systemName: "location.fill")
                        .font(.system(size: 12))
                }

                Text("\(temp)")
                    .font(.app(.ndot, size: 88))

                Text(weatherStore.weather.conditionText.capitalized)
                    .font(.app(.geistRegular, size: 20))
            }
            .foregroundStyle(.black)
            .padding(.horizontal, 28)
            .padding(.vertical, 24)
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
            .padding(.top, 40)
        }
    }

    private var temp: Int {
        weatherStore.displayTemp(
            weatherStore.weather.temperatureCelsius,
            fahrenheit: settings.isFahrenheit
        )
    }

    private func outlinedCircle(_ text: String) -> some View {
        ZStack {
            Circle()
                .stroke(Color.white.opacity(0.35), lineWidth: 2)
            Text(text)
                .font(.app(.geistRegular, size: 110))
                .foregroundStyle(.white.opacity(0.85))
        }
        .frame(width: 280, height: 280)
    }

    private var hourString: String {
        let f = DateFormatter()
        f.dateFormat = settings.is24Hour ? "HH" : "hh"
        return f.string(from: now)
    }

    private var minuteString: String {
        let f = DateFormatter()
        f.dateFormat = "mm"
        return f.string(from: now)
    }
}
