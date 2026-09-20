import SwiftUI
import Combine

struct StandbyView: View {
    @StateObject private var settings = SettingsStore()
    @StateObject private var weatherStore = WeatherStore()
    @StateObject private var mediaStore = MediaStore()
    @State private var now = Date()
    @State private var showQuick = false
    @State private var showCustomize = false
    @State private var isAmbient = false
    @State private var burnInOffset: CGSize = .zero
    @State private var lastTouch = Date()

    private let clockTimer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    private let burnInTimer = Timer.publish(every: 45, on: .main, in: .common).autoconnect()

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            facePage
                .offset(burnInOffset)
                .opacity(isAmbient ? 0.55 : 1)

            Color.black.opacity(darkRoomAlpha)
                .ignoresSafeArea()
                .allowsHitTesting(false)

            if showQuick {
                QuickSettingsOverlay(
                    settings: settings,
                    onClose: { showQuick = false },
                    onCustomize: {
                        showQuick = false
                        showCustomize = true
                    }
                )
            }

            if showCustomize {
                CustomizationOverlay(settings: settings) {
                    showCustomize = false
                }
            }
        }
        .statusBarHidden(true)
        .persistentSystemOverlays(.hidden)
        .contentShape(Rectangle())
        .simultaneousGesture(
            TapGesture().onEnded { registerTouch() }
        )
        .simultaneousGesture(
            LongPressGesture(minimumDuration: 0.4).onEnded { _ in
                registerTouch()
                showQuick = true
            }
        )
        .onReceive(clockTimer) { date in
            now = date
            if settings.ambientTimeoutSeconds > 0,
               Date().timeIntervalSince(lastTouch) >= Double(settings.ambientTimeoutSeconds) {
                isAmbient = true
            }
        }
        .onReceive(burnInTimer) { _ in
            guard settings.burnInFixEnabled else {
                withAnimation(.easeInOut(duration: 0.4)) { burnInOffset = .zero }
                return
            }
            withAnimation(.easeInOut(duration: 3)) {
                burnInOffset = CGSize(
                    width: CGFloat.random(in: -12...12),
                    height: CGFloat.random(in: -12...12)
                )
            }
        }
        .onAppear {
            setBrightness(settings.userBrightness)
            UIApplication.shared.isIdleTimerDisabled = true
            weatherStore.refresh()
            mediaStore.start()
        }
        .onChange(of: settings.userBrightness) { value in
            setBrightness(value)
        }
        .onChange(of: settings.burnInFixEnabled) { enabled in
            if enabled {
                withAnimation { burnInOffset = CGSize(width: 6, height: -4) }
            } else {
                withAnimation { burnInOffset = .zero }
            }
        }
    }

    private func setBrightness(_ value: Double) {
        let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
        if let screen = scenes.first?.screen {
            screen.brightness = value
        }
    }

    private var darkRoomAlpha: Double {
        guard settings.darkRoomLevel > 0 else { return 0 }
        return 0.15 + Double(settings.darkRoomLevel - 1) * 0.20
    }
    @ViewBuilder
    private var facePage: some View {
        switch settings.activeFaceIndex {
        case 0:
            WeatherSplitFace(now: now, settings: settings, weatherStore: weatherStore)
        case 1:
            MinimalDigitalFace(now: now, settings: settings)
        case 2:
            RetroRadialFace(now: now, settings: settings)
        case 3:
            AnalogCalendarFace(now: now, settings: settings)
        case 4:
            MusicPlayerFace(now: now, settings: settings, mediaStore: mediaStore)
        case 5:
            WeatherCardFace(now: now, settings: settings, weatherStore: weatherStore)
        case 6:
            RadialShortcutsFace(now: now, settings: settings)
        case 7:
            GridBlueprintFace(now: now, settings: settings)
        case 8:
            NaturalTextFace(now: now, settings: settings)
        default:
            PlaceholderFace(
                title: settings.faceNames.indices.contains(settings.activeFaceIndex)
                    ? settings.faceNames[settings.activeFaceIndex]
                    : "StandBy",
                now: now,
                settings: settings
            )
        }
    }

    private func registerTouch() {
        lastTouch = Date()
        isAmbient = false
    }
}

struct PlaceholderFace: View {
    let title: String
    let now: Date
    @ObservedObject var settings: SettingsStore

    var body: some View {
        VStack(spacing: 8) {
            Text(timeString)
                .font(.system(size: 84, weight: .ultraLight, design: .default))
                .foregroundStyle(.white)
                .minimumScaleFactor(0.4)
                .lineLimit(1)
            Text(dateString)
                .font(.system(size: 20, weight: .regular))
                .foregroundStyle(.white.opacity(0.55))
            Text(title)
                .font(.caption)
                .foregroundStyle(.white.opacity(0.35))
                .padding(.top, 8)
        }
        .padding(.horizontal, 40)
    }

    private var timeString: String {
        let f = DateFormatter()
        f.dateFormat = settings.is24Hour ? "HH:mm" : "h:mm"
        return f.string(from: now)
    }

    private var dateString: String {
        let f = DateFormatter()
        f.dateFormat = "EEEE, MMM d"
        return f.string(from: now)
    }
}

struct QuickSettingsOverlay: View {
    @ObservedObject var settings: SettingsStore
    let onClose: () -> Void
    let onCustomize: () -> Void

    var body: some View {
        ZStack {
            Color.black.opacity(0.45).ignoresSafeArea().onTapGesture { onClose() }

            VStack {
                Spacer()
                HStack(spacing: 24) {
                    Button {
                        if settings.activeFaceIndex > 0 {
                            settings.activeFaceIndex -= 1
                        }
                    } label: {
                        Image(systemName: "chevron.left")
                            .font(.title2.weight(.semibold))
                            .frame(width: 52, height: 52)
                            .background(.white.opacity(0.12))
                            .clipShape(Circle())
                    }

                    Button(action: onCustomize) {
                        Image(systemName: "slider.horizontal.3")
                            .font(.title2)
                            .frame(width: 52, height: 52)
                            .background(.white.opacity(0.12))
                            .clipShape(Circle())
                    }

                    Button {
                        if settings.activeFaceIndex < settings.faceNames.count - 1 {
                            settings.activeFaceIndex += 1
                        }
                    } label: {
                        Image(systemName: "chevron.right")
                            .font(.title2.weight(.semibold))
                            .frame(width: 52, height: 52)
                            .background(.white.opacity(0.12))
                            .clipShape(Circle())
                    }
                }
                .foregroundStyle(.white)
                .padding(.bottom, 28)
            }
        }
    }
}

struct CustomizationOverlay: View {
    @ObservedObject var settings: SettingsStore
    let onClose: () -> Void

    var body: some View {
        ZStack {
            Color.black.opacity(0.55).ignoresSafeArea().onTapGesture { onClose() }

            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    Text("Customize")
                        .font(.title2.bold())
                    Spacer()
                    Button(action: onClose) {
                        Image(systemName: "xmark")
                            .font(.headline)
                    }
                }
                .foregroundStyle(.white)

                Text("Dark room")
                    .foregroundStyle(.white.opacity(0.6))
                HStack(spacing: 8) {
                    ForEach(0..<4, id: \.self) { i in
                        Capsule()
                            .fill(i < settings.darkRoomLevel ? Color.white : Color.white.opacity(0.2))
                            .frame(height: 10)
                            .onTapGesture { settings.darkRoomLevel = i + 1 }
                    }
                    Button("Off") { settings.darkRoomLevel = 0 }
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.6))
                }

                Toggle("Pixel burn-in fix", isOn: $settings.burnInFixEnabled)
                    .foregroundStyle(.white)
                    .tint(.white)

                Toggle("24-hour time", isOn: $settings.is24Hour)
                    .foregroundStyle(.white)
                    .tint(.white)

                Toggle("Fahrenheit", isOn: $settings.isFahrenheit)
                    .foregroundStyle(.white)
                    .tint(.white)

                Text("Brightness")
                    .foregroundStyle(.white.opacity(0.6))
                Slider(value: $settings.userBrightness, in: 0.05...1)
                    .tint(.white)

                HStack {
                    fontButton("Geist")
                    fontButton("Inter")
                }
            }
            .padding(24)
            .frame(maxWidth: 520)
            .background(.ultraThinMaterial)
            .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
            .padding(32)
        }
    }

    private func fontButton(_ name: String) -> some View {
        Button(name) {
            settings.typography = name
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .background(settings.typography == name ? Color.white : Color.white.opacity(0.12))
        .foregroundStyle(settings.typography == name ? Color.black : Color.white)
        .clipShape(Capsule())
    }
}

struct ContentView: View {
    var body: some View {
        StandbyView()
    }
}
