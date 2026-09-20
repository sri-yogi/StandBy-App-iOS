import AVFoundation
import Combine

@MainActor
final class Flashlight: ObservableObject {
    @Published var isOn = false

    func toggle() {
        guard let device = AVCaptureDevice.default(for: .video),
              device.hasTorch else { return }

        do {
            try device.lockForConfiguration()
            if device.torchMode == .on {
                device.torchMode = .off
                isOn = false
            } else {
                try device.setTorchModeOn(level: 1.0)
                isOn = true
            }
            device.unlockForConfiguration()
        } catch {
            isOn = false
        }
    }
}
