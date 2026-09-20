import Foundation
import Combine
import MediaPlayer
import UIKit

struct MediaInfo {
    var title: String = "Nothing Playing"
    var artist: String = "No active audio player"
    var isPlaying: Bool = false
    var progress: Double = 0
    var artwork: UIImage? = nil
    var hasSession: Bool = false
}

@MainActor
final class MediaStore: ObservableObject {
    @Published var media = MediaInfo()

    private let player = MPMusicPlayerController.systemMusicPlayer
    private var timer: Timer?

    func start() {
        player.beginGeneratingPlaybackNotifications()
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(changed),
            name: .MPMusicPlayerControllerNowPlayingItemDidChange,
            object: player
        )
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(changed),
            name: .MPMusicPlayerControllerPlaybackStateDidChange,
            object: player
        )
        refresh()
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
            Task { @MainActor in self?.refresh() }
        }
    }

    func stop() {
        timer?.invalidate()
        timer = nil
        player.endGeneratingPlaybackNotifications()
        NotificationCenter.default.removeObserver(self)
    }

    @objc private func changed() {
        refresh()
    }

    func refresh() {
        guard let item = player.nowPlayingItem else {
            media = MediaInfo()
            return
        }
        let duration = item.playbackDuration
        let position = player.currentPlaybackTime
        media = MediaInfo(
            title: item.title ?? "Unknown Track",
            artist: item.artist ?? "Unknown Artist",
            isPlaying: player.playbackState == .playing,
            progress: duration > 0 ? position / duration : 0,
            artwork: item.artwork?.image(at: CGSize(width: 300, height: 300)),
            hasSession: true
        )
    }

    func playPause() {
        if player.playbackState == .playing {
            player.pause()
        } else {
            player.play()
        }
        refresh()
    }

    func next() {
        player.skipToNextItem()
        refresh()
    }

    func previous() {
        player.skipToPreviousItem()
        refresh()
    }
}
