import SwiftUI
import UIKit

/// Wraps content in a secure container that prevents screenshots and screen recording.
/// Uses the UITextField.isSecureTextEntry technique to mark content as protected.
struct SecureView<Content: View>: UIViewRepresentable {
    let content: Content

    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    func makeUIView(context: Context) -> SecureContainerView {
        let secureView = SecureContainerView()
        let hostingController = UIHostingController(rootView: content)
        hostingController.view.backgroundColor = .clear
        hostingController.view.translatesAutoresizingMaskIntoConstraints = false

        secureView.setup(hostingView: hostingController.view)
        context.coordinator.hostingController = hostingController

        return secureView
    }

    func updateUIView(_ uiView: SecureContainerView, context: Context) {
        context.coordinator.hostingController?.rootView = content
    }

    func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    class Coordinator {
        var hostingController: UIHostingController<Content>?
    }
}

class SecureContainerView: UIView {
    private let secureTextField = UITextField()

    func setup(hostingView: UIView) {
        // The secure text field trick: its secure layer prevents screenshots
        secureTextField.isSecureTextEntry = true
        secureTextField.isUserInteractionEnabled = false
        secureTextField.alpha = 0.01 // Nearly invisible but active

        addSubview(secureTextField)
        secureTextField.translatesAutoresizingMaskIntoConstraints = false

        // Find the secure container layer created by isSecureTextEntry
        // and add our content to it
        if let secureContainer = secureTextField.layer.sublayers?.first?.delegate as? UIView {
            secureContainer.addSubview(hostingView)
            NSLayoutConstraint.activate([
                hostingView.leadingAnchor.constraint(equalTo: leadingAnchor),
                hostingView.trailingAnchor.constraint(equalTo: trailingAnchor),
                hostingView.topAnchor.constraint(equalTo: topAnchor),
                hostingView.bottomAnchor.constraint(equalTo: bottomAnchor)
            ])
        } else {
            // Fallback: just add the view normally
            addSubview(hostingView)
            NSLayoutConstraint.activate([
                hostingView.leadingAnchor.constraint(equalTo: leadingAnchor),
                hostingView.trailingAnchor.constraint(equalTo: trailingAnchor),
                hostingView.topAnchor.constraint(equalTo: topAnchor),
                hostingView.bottomAnchor.constraint(equalTo: bottomAnchor)
            ])
        }

        NSLayoutConstraint.activate([
            secureTextField.centerXAnchor.constraint(equalTo: centerXAnchor),
            secureTextField.centerYAnchor.constraint(equalTo: centerYAnchor),
            secureTextField.widthAnchor.constraint(equalToConstant: 1),
            secureTextField.heightAnchor.constraint(equalToConstant: 1)
        ])
    }
}
