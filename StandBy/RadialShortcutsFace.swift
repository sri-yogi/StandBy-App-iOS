import SwiftUI

struct RadialShortcutsFace: View {
    let now: Date
    @ObservedObject var settings: SettingsStore
    @StateObject private var flashlight = Flashlight()

    private let actions: [(icon: String, name: String)] = [
        ("flashlight.off.fill", "Flashlight"),
        ("alarm.fill", "Alarm"),
        ("moon.fill", "DND"),
        ("house.fill", "Home"),
        ("dot.radiowaves.left.and.right", "Bluetooth")
    ]

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            HStack {
                VStack(spacing: 0) {
                    Text(dateString)
                        .font(.app(.geistRegular, size: 20))
                        .foregroundStyle(Color(white: 0.9))
                    Text(timeString)
                        .font(.app(.geistRegular, size: 96))
                        .foregroundStyle(.white)
                        .minimumScaleFactor(0.35)
                        .lineLimit(1)
                        .offset(y: -8)
                }
                .padding(.leading, 24)

                Spacer()

                arcButtons
                    .frame(width: 280, height: 320)
                    .padding(.trailing, 8)
            }
            .padding(20)
        }
    }

    private var arcButtons: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            let cx = w * 0.85
            let cy = h / 2
            let radius = min(w, h) * 0.62

            ZStack {
                ForEach(Array(actions.enumerated()), id: \.offset) { i, item in
                    let t = actions.count == 1 ? 0.5 : Double(i) / Double(actions.count - 1)
                    let angle = (-70.0 + t * 140.0) * .pi / 180.0
                    let x = cx - cos(angle) * radius
                    let y = cy + sin(angle) * radius
                    let isTorch = item.name == "Flashlight"

                    Button {
                        if isTorch { flashlight.toggle() }
                    } label: {
                        Image(systemName: isTorch && flashlight.isOn ? "flashlight.on.fill" : item.icon)
                            .font(.system(size: 18))
                            .foregroundStyle(.white)
                            .frame(width: 52, height: 52)
                            .background(isTorch && flashlight.isOn ? Color.white.opacity(0.35) : Color.white.opacity(0.12))
                            .clipShape(Circle())
                    }
                    .position(x: x, y: y)
                }
            }
        }
    }

    private var dateString: String {
        let f = DateFormatter()
        f.dateFormat = "EEE, MMM d"
        return f.string(from: now)
    }

    private var timeString: String {
        let f = DateFormatter()
        f.dateFormat = settings.is24Hour ? "HH:mm" : "h:mm"
        return f.string(from: now)
    }
}
