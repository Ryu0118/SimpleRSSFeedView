import Foundation

/// A wrapper to make URL identifiable for sheet presentation.
struct IdentifiableURL: Identifiable {
    let url: URL

    var id: URL { url }
}
