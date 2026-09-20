import SwiftUI

struct MusicPlayerFace: View {
    let now: Date
    @ObservedObject var settings: SettingsStore
    @ObservedObject var mediaStore: MediaStore

    var body: some View {
        ZStack(alignment: .top) {
            Color.black.ignoresSafeArea()

            Circle()
                .fill(
                    RadialGradient(
                        colors: [Color.white.opacity(0.12), Color.black],
                        center: .center,
                        startRadius: 10,
                        endRadius: 150
                    )
                )
                .frame(width: 300, height: 300)
                .offset(y: -150)

            VStack {
                HStack {
                    Text(timeString)
                        .font(.system(size: 18))
                        .foregroundStyle(.white)
                        .padding(20)
                    Spacer()
                }
                Spacer()
            }

            VStack(spacing: 12) {
                ZStack {
                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                        .fill(Color.white.opacity(0.08))
                        .frame(width: 152, height: 152)
                    if let art = mediaStore.media.artwork {
                        Image(uiImage: art)
                            .resizable()
                            .scaledToFill()
                            .frame(width: 152, height: 152)
                            .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                    } else {
                        Image(systemName: "music.note")
                            .font(.system(size: 44))
                            .foregroundStyle(.white.opacity(0.85))
                    }
                }

                Capsule()
                    .fill(Color.white.opacity(0.2))
                    .frame(width: 30, height: 4)
                    .overlay(alignment: .leading) {
                        Capsule()
                            .fill(Color.white)
                            .frame(width: max(2, 30 * mediaStore.media.progress))
                    }

                Text("\(mediaStore.media.title) — \(mediaStore.media.artist)")
                    .font(.system(size: 20))
                    .foregroundStyle(.white)
                    .lineLimit(1)
                    .padding(.horizontal, 24)

                HStack(spacing: 60) {
                    Button { mediaStore.previous() } label: {
                        Image(systemName: "backward.fill").font(.system(size: 20))
                    }
                    Button { mediaStore.playPause() } label: {
                        Image(systemName: mediaStore.media.isPlaying ? "pause.fill" : "play.fill")
                            .font(.system(size: 26))
                    }
                    Button { mediaStore.next() } label: {
                        Image(systemName: "forward.fill").font(.system(size: 20))
                    }
                }
                .foregroundStyle(.white)
            }
        }
    }

    private var timeString: String {
        let f = DateFormatter()
        f.dateFormat = settings.is24Hour ? "HH:mm" : "h:mm"
        return f.string(from: now)
    }
}
