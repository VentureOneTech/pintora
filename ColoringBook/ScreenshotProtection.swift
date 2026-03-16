import SwiftUI
import UIKit

/// Displays a UIImage inside a screenshot-protected container.
/// Uses the UITextField.isSecureTextEntry technique — the image is invisible in screenshots/recordings.
struct SecureImageView: UIViewRepresentable {
    let image: UIImage?

    func makeUIView(context: Context) -> UIView {
        let container = UIView()
        container.backgroundColor = .clear

        let textField = UITextField()
        textField.isSecureTextEntry = true
        textField.isUserInteractionEnabled = false
        textField.translatesAutoresizingMaskIntoConstraints = false
        container.addSubview(textField)

        NSLayoutConstraint.activate([
            textField.topAnchor.constraint(equalTo: container.topAnchor),
            textField.bottomAnchor.constraint(equalTo: container.bottomAnchor),
            textField.leadingAnchor.constraint(equalTo: container.leadingAnchor),
            textField.trailingAnchor.constraint(equalTo: container.trailingAnchor)
        ])

        // The secure text field creates a hidden container view — add our image view to it
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFit
        imageView.backgroundColor = .clear
        imageView.clipsToBounds = true
        imageView.tag = 200
        imageView.translatesAutoresizingMaskIntoConstraints = false

        // White background view that will be sized to match the actual image
        let whiteBackground = UIView()
        whiteBackground.backgroundColor = .white
        whiteBackground.layer.cornerRadius = 12
        whiteBackground.clipsToBounds = true
        whiteBackground.tag = 201
        whiteBackground.translatesAutoresizingMaskIntoConstraints = false

        let targetView: UIView
        if let secureContainer = textField.subviews.first {
            targetView = secureContainer
        } else {
            targetView = container
        }

        targetView.addSubview(whiteBackground)
        targetView.addSubview(imageView)

        NSLayoutConstraint.activate([
            imageView.topAnchor.constraint(equalTo: container.topAnchor),
            imageView.bottomAnchor.constraint(equalTo: container.bottomAnchor),
            imageView.leadingAnchor.constraint(equalTo: container.leadingAnchor),
            imageView.trailingAnchor.constraint(equalTo: container.trailingAnchor)
        ])

        // White background is centered and sized by the coordinator based on actual image rect
        let cx = whiteBackground.centerXAnchor.constraint(equalTo: container.centerXAnchor)
        let cy = whiteBackground.centerYAnchor.constraint(equalTo: container.centerYAnchor)
        let w = whiteBackground.widthAnchor.constraint(equalToConstant: 0)
        let h = whiteBackground.heightAnchor.constraint(equalToConstant: 0)
        NSLayoutConstraint.activate([cx, cy, w, h])

        context.coordinator.imageView = imageView
        context.coordinator.whiteBackground = whiteBackground
        context.coordinator.container = container
        context.coordinator.bgWidthConstraint = w
        context.coordinator.bgHeightConstraint = h
        imageView.image = image

        return container
    }

    func updateUIView(_ uiView: UIView, context: Context) {
        context.coordinator.imageView?.image = image
        // Layout the white background to match the image's actual displayed rect
        DispatchQueue.main.async {
            context.coordinator.updateBackgroundSize()
        }
    }

    func makeCoordinator() -> Coordinator { Coordinator() }

    class Coordinator {
        weak var imageView: UIImageView?
        weak var whiteBackground: UIView?
        weak var container: UIView?
        var bgWidthConstraint: NSLayoutConstraint?
        var bgHeightConstraint: NSLayoutConstraint?

        func updateBackgroundSize() {
            guard let imageView, let image = imageView.image else {
                bgWidthConstraint?.constant = 0
                bgHeightConstraint?.constant = 0
                return
            }

            let viewSize = imageView.bounds.size
            guard viewSize.width > 0, viewSize.height > 0 else { return }

            let imageSize = image.size
            let widthRatio = viewSize.width / imageSize.width
            let heightRatio = viewSize.height / imageSize.height
            let scale = min(widthRatio, heightRatio)

            let displayedWidth = imageSize.width * scale
            let displayedHeight = imageSize.height * scale

            bgWidthConstraint?.constant = displayedWidth
            bgHeightConstraint?.constant = displayedHeight
            whiteBackground?.layer.cornerRadius = 12
        }
    }
}
