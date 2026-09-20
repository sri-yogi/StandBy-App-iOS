import SwiftUI

struct RetroRadialFace: View {
    let now: Date
    @ObservedObject var settings: SettingsStore

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            RadialTicksView()

            VStack(spacing: 16) {
                HStack(alignment: .center, spacing: 14) {
                    Text(timeString)
                        .font(.app(.nstyle, size: 80))
                        .foregroundStyle(.white)
                        .minimumScaleFactor(0.3)
                        .lineLimit(1)

                    if !settings.is24Hour {
                        VStack(spacing: 4) {
                            amPmLabel("AM", active: !isPM)
                            amPmLabel("PM", active: isPM)
                        }
                    }
                }
                .padding(.top, 24)

                Text(dateString)
                    .font(.app(.geistRegular, size: 18))
                    .foregroundStyle(.white)
                    .padding(.top, 28)
            }
        }
        .padding(20)
    }

    private var timeString: String {
        let f = DateFormatter()
        f.dateFormat = settings.is24Hour ? "HHmm" : "hhmm"
        return f.string(from: now)
    }

    private var dateString: String {
        let f = DateFormatter()
        f.dateFormat = "EEE, MMM d"
        return f.string(from: now)
    }

    private var isPM: Bool {
        Calendar.current.component(.hour, from: now) >= 12
    }

    private func amPmLabel(_ text: String, active: Bool) -> some View {
        Text(text)
            .font(.app(.geistRegular, size: 12))
            .foregroundStyle(.white)
            .padding(.horizontal, 10)
            .padding(.vertical, 8)
            .background(active ? Color.white.opacity(0.22) : Color.white.opacity(0.06))
            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
    }
}

struct RadialTicksView: View {
    var body: some View {
        Canvas { context, size in
            let center = CGPoint(x: size.width / 2, y: size.height / 2)
            let radius = min(size.width, size.height) / 2 - 8

            for i in 0..<60 {
                let angle = (Double(i) / 60.0) * .pi * 2 - .pi / 2
                let isHour = i % 5 == 0
                let inner = radius - (isHour ? 16 : 8)
                let start = CGPoint(
                    x: center.x + CGFloat(cos(angle)) * inner,
                    y: center.y + CGFloat(sin(angle)) * inner
                )
                let end = CGPoint(
                    x: center.x + CGFloat(cos(angle)) * radius,
                    y: center.y + CGFloat(sin(angle)) * radius
                )
                var path = Path()
                path.move(to: start)
                path.addLine(to: end)
                context.stroke(
                    path,
                    with: .color(.white.opacity(isHour ? 0.85 : 0.28)),
                    lineWidth: isHour ? 2 : 1
                )
            }
        }
        .padding(12)
    }
}
