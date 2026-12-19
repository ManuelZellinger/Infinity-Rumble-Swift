import SwiftUI
import CoreImage
import CoreImage.CIFilterBuiltins

/// QR generation via Apple Core Image (CIQRCodeGenerator).
enum QRCodeGenerator {
    static func image(from string: String, scale: CGFloat = 12) -> UIImage? {
        let filter = CIFilter.qrCodeGenerator()
        filter.message = Data(string.utf8)
        filter.correctionLevel = "M"
        guard let output = filter.outputImage else { return nil }
        let scaled = output.transformed(by: CGAffineTransform(scaleX: scale, y: scale))
        let context = CIContext(options: [.useSoftwareRenderer: false])
        guard let cg = context.createCGImage(scaled, from: scaled.extent) else { return nil }
        return UIImage(cgImage: cg)
    }
}

struct QRCodeView: View {
    let payload: String
    var body: some View {
        Group {
            if payload.isEmpty {
                Text("—").foregroundStyle(.secondary)
            } else if let img = QRCodeGenerator.image(from: payload) {
                Image(uiImage: img)
                    .interpolation(.none)
                    .resizable()
                    .scaledToFit()
                    .frame(maxWidth: 240, maxHeight: 240)
                    .padding(14)
                    .background(Color.white, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            } else {
                Text("QR error").foregroundStyle(.red)
            }
        }
        .accessibilityLabel("QR Code")
    }
}
