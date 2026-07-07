import AVFoundation
import SwiftUI
import UIKit

struct CameraPreviewView: UIViewRepresentable {
    let previewLayer: AVCaptureVideoPreviewLayer?

    func makeUIView(context: Context) -> PreviewContainerView {
        let view = PreviewContainerView()
        view.previewLayer = previewLayer
        return view
    }

    func updateUIView(_ uiView: PreviewContainerView, context: Context) {
        uiView.previewLayer = previewLayer
    }
}

final class PreviewContainerView: UIView {
    private let fallbackView = UIImageView(image: PreviewContainerView.makeFallbackImage())

    override init(frame: CGRect) {
        super.init(frame: frame)
        isOpaque = true
        backgroundColor = .black
        fallbackView.contentMode = .scaleAspectFill
        fallbackView.clipsToBounds = true
        addSubview(fallbackView)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    var previewLayer: AVCaptureVideoPreviewLayer? {
        didSet {
            oldValue?.removeFromSuperlayer()
            fallbackView.isHidden = previewLayer != nil

            guard let previewLayer else { return }
            layer.addSublayer(previewLayer)
            setNeedsLayout()
        }
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        fallbackView.frame = bounds
        previewLayer?.frame = bounds
    }
}

private extension PreviewContainerView {
    static func makeFallbackImage() -> UIImage {
        let renderer = UIGraphicsImageRenderer(size: CGSize(width: 720, height: 960))
        return renderer.image { context in
            let rect = CGRect(origin: .zero, size: CGSize(width: 720, height: 960))
            UIColor(white: 0.07, alpha: 1).setFill()
            context.fill(rect)

            let gradientColors = [
                UIColor(red: 0.92, green: 0.93, blue: 0.98, alpha: 0.95).cgColor,
                UIColor(red: 0.62, green: 0.68, blue: 0.82, alpha: 0.55).cgColor,
                UIColor(red: 0.16, green: 0.17, blue: 0.21, alpha: 1).cgColor
            ] as CFArray

            guard let gradient = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: gradientColors, locations: [0, 0.36, 1]) else {
                return
            }

            context.cgContext.drawLinearGradient(
                gradient,
                start: CGPoint(x: 360, y: 32),
                end: CGPoint(x: 360, y: 960),
                options: []
            )

            UIColor.white.withAlphaComponent(0.12).setFill()
            context.fill(CGRect(x: 88, y: 116, width: 544, height: 728))

            UIColor.white.withAlphaComponent(0.72).setStroke()
            context.cgContext.setLineWidth(8)
            context.cgContext.strokeEllipse(in: CGRect(x: 226, y: 224, width: 268, height: 268))

            UIColor.white.withAlphaComponent(0.22).setFill()
            context.fill(CGRect(x: 202, y: 566, width: 316, height: 18))
            context.fill(CGRect(x: 240, y: 622, width: 240, height: 18))
        }
    }
}
