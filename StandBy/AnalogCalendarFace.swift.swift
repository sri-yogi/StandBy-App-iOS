import SwiftUI

struct AnalogCalendarFace: View {
    let now: Date
    @ObservedObject var settings: SettingsStore

    var body: some View {
        HStack(spacing: 20) {
            AnalogClockView(now: now)
                .padding(16)
                .frame(maxWidth: .infinity, maxHeight: .infinity)

            calendarCard
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .padding(20)
        .background(Color.black)
    }

    private var calendarCard: some View {
        let cal = Calendar.current
        let month = now
        let days = daysInMonth(month)

        return VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 10) {
                Text(monthYear)
                    .font(.system(size: 26, weight: .medium, design: .monospaced))
                    .tracking(2)
                Image(systemName: "globe")
                    .font(.system(size: 18))
                Image(systemName: "arrow.up.right")
                    .font(.system(size: 16))
                Spacer()
            }
            .foregroundStyle(.white)

            HStack {
                ForEach(["S", "M", "T", "W", "T", "F", "S"], id: \.self) { d in
                    Text(d)
                        .font(.system(size: 13, weight: .medium, design: .monospaced))
                        .foregroundStyle(.white.opacity(0.45))
                        .frame(maxWidth: .infinity)
                }
            }

            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 0), count: 7), spacing: 8) {
                ForEach(Array(days.enumerated()), id: \.offset) { _, day in
                    if let day {
                        let isToday = cal.isDate(day, inSameDayAs: now)
                        Text("\(cal.component(.day, from: day))")
                            .font(.system(size: 15, weight: isToday ? .bold : .regular, design: .monospaced))
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity, minHeight: 28)
                            .background(isToday ? Color.white.opacity(0.22) : Color.clear)
                            .clipShape(Circle())
                    } else {
                        Text(" ")
                            .frame(maxWidth: .infinity, minHeight: 28)
                    }
                }
            }

            Spacer()

            Text("No upcoming events today")
                .font(.system(size: 12))
                .foregroundStyle(Color(white: 0.56))
        }
        .padding(24)
    }

    private var monthYear: String {
        let f = DateFormatter()
        f.dateFormat = "MMMM yyyy"
        return f.string(from: now).uppercased()
    }

    private func daysInMonth(_ date: Date) -> [Date?] {
        let cal = Calendar.current
        guard let range = cal.range(of: .day, in: .month, for: date),
              let start = cal.date(from: cal.dateComponents([.year, .month], from: date)) else {
            return []
        }
        let weekday = cal.component(.weekday, from: start) // 1 = Sunday
        var items: [Date?] = Array(repeating: nil, count: weekday - 1)
        for day in range {
            items.append(cal.date(byAdding: .day, value: day - 1, to: start))
        }
        return items
    }
}

struct AnalogClockView: View {
    let now: Date

    var body: some View {
        TimelineView(.periodic(from: .now, by: 1)) { context in
            let date = context.date
            Canvas { ctx, size in
                let center = CGPoint(x: size.width / 2, y: size.height / 2)
                let radius = min(size.width, size.height) / 2 - 6

                for i in 0..<60 {
                    let angle = (Double(i) / 60) * .pi * 2 - .pi / 2
                    let hour = i % 5 == 0
                    let inner = radius - (hour ? 14 : 7)
                    var path = Path()
                    path.move(to: CGPoint(
                        x: center.x + cos(angle) * inner,
                        y: center.y + sin(angle) * inner
                    ))
                    path.addLine(to: CGPoint(
                        x: center.x + cos(angle) * radius,
                        y: center.y + sin(angle) * radius
                    ))
                    ctx.stroke(path, with: .color(.white.opacity(hour ? 0.9 : 0.25)), lineWidth: hour ? 2 : 1)
                }

                let cal = Calendar.current
                let s = Double(cal.component(.second, from: date))
                let m = Double(cal.component(.minute, from: date)) + s / 60
                let h = Double(cal.component(.hour, from: date) % 12) + m / 60

                drawHand(&ctx, center: center, length: radius * 0.55, width: 5, angleTurns: h / 12)
                drawHand(&ctx, center: center, length: radius * 0.78, width: 3, angleTurns: m / 60)
                drawHand(&ctx, center: center, length: radius * 0.82, width: 1.2, angleTurns: s / 60, color: .white)

                let cap = Path(ellipseIn: CGRect(x: center.x - 5, y: center.y - 5, width: 10, height: 10))
                ctx.fill(cap, with: .color(.white))
            }
        }
    }

    private func drawHand(
        _ ctx: inout GraphicsContext,
        center: CGPoint,
        length: CGFloat,
        width: CGFloat,
        angleTurns: Double,
        color: Color = .white
    ) {
        let angle = angleTurns * .pi * 2 - .pi / 2
        var path = Path()
        path.move(to: center)
        path.addLine(to: CGPoint(
            x: center.x + cos(angle) * length,
            y: center.y + sin(angle) * length
        ))
        ctx.stroke(path, with: .color(color), style: StrokeStyle(lineWidth: width, lineCap: .round))
    }
}
