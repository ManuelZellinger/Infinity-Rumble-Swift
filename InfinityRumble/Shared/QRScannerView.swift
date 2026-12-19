import SwiftUI
import AVFoundation

/// Camera QR scanner using AVFoundation metadata output.
struct QRScannerView: View {
    var onFound: (String) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var permissionDenied = false

    var body: some View {
        ZStack {
            QRScannerRepresentable { raw in
                if let name = AppState.parseFriendPayload(raw) {
                    onFound(name)
                    dismiss()
                }
            }
            .ignoresSafeArea()

            VStack {
                Text("QR scannen")
                    .font(.headline)
                    .padding(12)
                    .irGlass(16)
                    .padding(.top, 24)
                Spacer()
                Text("Freund-Code in den Rahmen halten")
                    .font(.footnote)
                    .padding(10)
                    .irGlass(14)
                    .padding(.bottom, 40)
            }

            if permissionDenied {
                Color.black.opacity(0.8).ignoresSafeArea()
                Text("Kamerazugriff verweigert. In den Systemeinstellungen erlauben.")
                    .multilineTextAlignment(.center)
                    .padding()
            }
        }
        .navigationTitle("Scanner")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            switch AVCaptureDevice.authorizationStatus(for: .video) {
            case .authorized: break
            case .notDetermined:
                AVCaptureDevice.requestAccess(for: .video) { ok in
                    if !ok { permissionDenied = true }
                }
            default:
                permissionDenied = true
            }
        }
    }
}

struct QRScannerRepresentable: UIViewControllerRepresentable {
    var onCode: (String) -> Void

    func makeUIViewController(context: Context) -> ScannerVC {
        let vc = ScannerVC()
        vc.onCode = onCode
        return vc
    }

    func updateUIViewController(_ uiViewController: ScannerVC, context: Context) {}

    final class ScannerVC: UIViewController, AVCaptureMetadataOutputObjectsDelegate {
        var onCode: ((String) -> Void)?
        private let session = AVCaptureSession()
        private var handled = false

        override func viewDidLoad() {
            super.viewDidLoad()
            view.backgroundColor = .black
            guard let device = AVCaptureDevice.default(for: .video),
                  let input = try? AVCaptureDeviceInput(device: device),
                  session.canAddInput(input) else { return }
            session.addInput(input)
            let output = AVCaptureMetadataOutput()
            guard session.canAddOutput(output) else { return }
            session.addOutput(output)
            output.setMetadataObjectsDelegate(self, queue: .main)
            output.metadataObjectTypes = [.qr]
            let preview = AVCaptureVideoPreviewLayer(session: session)
            preview.videoGravity = .resizeAspectFill
            preview.frame = view.layer.bounds
            view.layer.addSublayer(preview)
            DispatchQueue.global(qos: .userInitiated).async { [weak self] in
                self?.session.startRunning()
            }
        }

        func metadataOutput(_ output: AVCaptureMetadataOutput,
                            didOutput metadataObjects: [AVMetadataObject],
                            from connection: AVCaptureConnection) {
            guard !handled,
                  let obj = metadataObjects.first as? AVMetadataMachineReadableCodeObject,
                  let s = obj.stringValue else { return }
            handled = true
            session.stopRunning()
            onCode?(s)
        }
    }
}
