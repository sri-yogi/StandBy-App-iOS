import SwiftUI

struct NaturalTextFace: View {
    let now: Date
    @ObservedObject var settings: SettingsStore

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            HStack(alignment: .bottom) {
                Text(naturalText)
                    .font(.app(.geistRegular, size: 30))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.leading, 48)
                    .padding(.bottom, 70)

                HourglassShape(progress: hourProgress)
                    .frame(width: 160, height: 200)
                    .padding(.trailing, 36)
                    .padding(.bottom, 40)
            }
        }
    }

    private var hourProgress: CGFloat {
        let minute = Calendar.current.component(.minute, from: now)
        let second = Calendar.current.component(.second, from: now)
        return CGFloat(minute) / 60 + CGFloat(second) / 3600
    }

    private var naturalText: String {
        let cal = Calendar.current
        let weekday = DateFormatter()
        weekday.dateFormat = "EEEE"
        let monthDay = DateFormatter()
        monthDay.dateFormat = "MMMM d"

        var hour = cal.component(.hour, from: now)
        let minute = cal.component(.minute, from: now)
        let period: String
        if hour < 12 {
            period = "in the morning"
        } else if hour < 17 {
            period = "in the afternoon"
        } else {
            period = "in the evening"
        }

        let displayHour = hour % 12 == 0 ? 12 : hour % 12
        let hourWord = numberWord(displayHour)
        let minuteText: String
        if minute == 0 {
            minuteText = "\(hourWord) o'clock"
        } else {
            minuteText = "\(hourWord) \(numberWord(minute))"
        }

        return "\(weekday.string(from: now)),\n\(monthDay.string(from: now))\n\(minuteText) \(period)."
    }

    private func numberWord(_ n: Int) -> String {
        let ones = ["zero","one","two","three","four","five","six","seven","eight","nine",
                    "ten","eleven","twelve","thirteen","fourteen","fifteen","sixteen",
                    "seventeen","eighteen","nineteen"]
        let tens = ["", "", "twenty", "thirty", "forty", "fifty"]
        if n < 20 { return ones[n] }
        let t = n / 10
        let o = n % 10
        return o == 0 ? tens[t] : "\(tens[t])-\(ones[o])"
    }
}

struct HourglassShape: View {
    var progress: CGFloat

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            ZStack {
                Rectangle()
                    .fill(Color(white: 0.19))

                VStack(spacing: 0) {
                    Spacer(minLength: 0)
                    Rectangle()
                        .fill(Color(white: 0.28))
                        .frame(height: max(4, h * progress))
                }

                HourglassMask()
                    .stroke(Color.black, lineWidth: 18)
                    .blendMode(.destinationOut)
            }
            .compositingGroup()
            .clipShape(RoundedRectangle(cornerRadius: 8))
        }
    }
}

struct HourglassMask: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        let midY = rect.midY
        p.move(to: CGPoint(x: rect.minX + 16, y: rect.minY + 10))
        p.addLine(to: CGPoint(x: rect.maxX - 16, y: rect.minY + 10))
        p.addLine(to: CGPoint(x: rect.midX + 8, y: midY))
        p.addLine(to: CGPoint(x: rect.maxX - 16, y: rect.maxY - 10))
        p.addLine(to: CGPoint(x: rect.minX + 16, y: rect.maxY - 10))
        p.addLine(to: CGPoint(x: rect.midX - 8, y: midY))
        p.closeSubpath()
        return p
    }
}
