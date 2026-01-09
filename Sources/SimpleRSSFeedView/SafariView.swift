#if canImport(UIKit)
    import SafariServices
    import SwiftUI

    /// A SwiftUI wrapper for SFSafariViewController.
    struct SafariView: UIViewControllerRepresentable {
        let url: URL

        func makeUIViewController(context _: Context) -> SFSafariViewController {
            SFSafariViewController(url: url)
        }

        func updateUIViewController(_: SFSafariViewController, context _: Context) {}
    }
#endif
