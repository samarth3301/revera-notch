import AVFoundation
import SwiftUI

struct MirrorView: View {
    @State private var access = AVCaptureDevice.authorizationStatus(for: .video)

    var body: some View {
        switch access {
        case .authorized:
            CameraPreview()
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .accessibilityLabel("Camera preview")
        case .notDetermined:
            EmptyState(symbol: "web.camera", message: "Check how you look before a call") {
                Button("Turn on camera") {
                    Task { access = await AVCaptureDevice.requestAccess(for: .video) ? .authorized : .denied }
                }
                .buttonStyle(PillButtonStyle())
            }
        default:
            EmptyState(symbol: "web.camera", message: "Camera access is off") {
                Button("Open Privacy settings") { PrivacySettings.open(.camera) }.buttonStyle(PillButtonStyle())
            }
        }
    }
}

private struct CameraPreview: NSViewRepresentable {
    func makeNSView(context: Context) -> PreviewView { PreviewView() }
    func updateNSView(_ view: PreviewView, context: Context) {}
    static func dismantleNSView(_ view: PreviewView, coordinator: ()) { view.camera.stop() }

    final class PreviewView: NSView {
        let camera = Camera()

        init() {
            super.init(frame: .zero)
            let preview = AVCaptureVideoPreviewLayer(session: camera.session)
            preview.videoGravity = .resizeAspectFill
            layer = preview
            wantsLayer = true
            camera.start()
            if let connection = preview.connection, connection.isVideoMirroringSupported {
                connection.automaticallyAdjustsVideoMirroring = false
                connection.isVideoMirrored = true
            }
        }

        @available(*, unavailable)
        required init?(coder: NSCoder) { fatalError() }
    }
}

/// Starting and stopping a capture session blocks, so both happen on a background queue.
private nonisolated final class Camera: @unchecked Sendable {
    let session = AVCaptureSession()
    private let queue = DispatchQueue(label: "revera.camera")

    func start() {
        if let device = AVCaptureDevice.default(for: .video), let input = try? AVCaptureDeviceInput(device: device),
           session.canAddInput(input) {
            session.addInput(input)
        }
        queue.async { self.session.startRunning() }
    }

    func stop() {
        queue.async { self.session.stopRunning() }
    }
}
