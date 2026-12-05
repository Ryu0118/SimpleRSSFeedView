#if canImport(UIKit)
    import SafariServices
    import SwiftUI

    /// A SwiftUI wrapper for `SFSafariViewController`.
    ///
    /// ``SimpleRSSFeedView`` uses this view to open an item.
    /// Use it to open an article the same way outside the list.
    public struct SafariView: UIViewControllerRepresentable {
        let url: URL

        /// Creates a Safari view that opens the URL.
        ///
        /// - Parameter url: The URL to open.
        public init(url: URL) {
            self.url = url
        }

        public func makeUIViewController(context _: Context) -> SFSafariViewController {
            SFSafariViewController(url: url)
        }

        public func updateUIViewController(_: SFSafariViewController, context _: Context) {}
    }
#endif
