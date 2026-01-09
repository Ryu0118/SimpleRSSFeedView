import Foundation

/// Represents a single RSS feed item.
struct RSSFeedItem: Hashable, Sendable {
    let title: String
    let link: URL
    let description: String?
    let pubDate: Date?
}
