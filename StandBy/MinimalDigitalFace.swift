import SwiftUI

struct MinimalDigitalFace: View {
    let now: Date
    @ObservedObject var settings: SettingsStore

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            VStack(spacing: 12) {
                Text(dateString)
                    .font(.system(size: 20, weight: .regular))
                    .foregroundStyle(.white)

                Text(timeString)
                    .font(.app(.pixcel, size: 90))
                    .foregroundStyle(.white)
                    .foregroundStyle(.white)
                    .tracking(7)
                    .minimumScaleFactor(0.3)
                    .lineLimit(1)
                Text(dateString)
                    .font(.app(.geistRegular, size: 20))
                    .foregroundStyle(.white)
            }
        }
        .padding(20)
    }

    private var dateString: String {
        let f = DateFormatter()
        f.dateFormat = "EEE, MMM d"
        return f.string(from: now)
    }

    private var timeString: String {
        let f = DateFormatter()
        f.dateFormat = settings.is24Hour ? "HHmm" : "hhmm"
        return f.string(from: now)
    }
}
