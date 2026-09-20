import SwiftUI

struct GridBlueprintFace: View {
    let now: Date
    @ObservedObject var settings: SettingsStore

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            GridPaperView()
                .opacity(0.35)

            VStack {
                HStack {
                    Spacer()
                    VStack(alignment: .trailing, spacing: 2) {
                        Text(weekdayString)
                        Text(monthDayString)
                    }
                    .font(.app(.geistRegular, size: 18))
                    .foregroundStyle(Color(white: 0.48))
                    .padding(.top, 16)
                    .padding(.trailing, 26)
                }
                Spacer()
            }

            Text(timeString)
                .font(.app(.slime, size: 90))
                .foregroundStyle(.white)
                .minimumScaleFactor(0.3)
                .lineLimit(1)
                .padding(.horizontal, 40)
        }
        .padding(20)
    }

    private var timeString: String {
        let f = DateFormatter()
        f.dateFormat = settings.is24Hour ? "HHmm" : "hhmm"
        return f.string(from: now)
    }

    private var weekdayString: String {
        let f = DateFormatter()
        f.dateFormat = "EEEE,"
        return f.string(from: now)
    }

    private var monthDayString: String {
        let f = DateFormatter()
        f.dateFormat = "MMM d"
        return f.string(from: now)
    }
}

struct GridPaperView: View {
    var body: some View {
        Canvas { context, size in
            let step: CGFloat = 24
            var path = Path()
            var x: CGFloat = 0
            while x <= size.width {
                path.move(to: CGPoint(x: x, y: 0))
                path.addLine(to: CGPoint(x: x, y: size.height))
                x += step
            }
            var y: CGFloat = 0
            while y <= size.height {
                path.move(to: CGPoint(x: 0, y: y))
                path.addLine(to: CGPoint(x: size.width, y: y))
                y += step
            }
            context.stroke(path, with: .color(.white.opacity(0.22)), lineWidth: 0.6)
        }
    }
}
