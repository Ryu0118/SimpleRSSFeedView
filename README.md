# SimpleRSSFeedView

A lightweight Swift library for displaying RSS feeds in SwiftUI

## Features

- 📃 Pure SwiftUI implementation 
- 🎁 Beautiful OGP image display using [OGPToolBox](https://github.com/Ryu0118/OGPToolBox)
- 📱 Cross-platform support: iOS 16+, macOS 13+, visionOS 1+
- ♻️ Pull-to-refresh support
- 🔗 Safari View Controller integration on iOS
- 📦 Minimal API surface: just `SimpleRSSFeedView(rssURL:)`, with optional hooks for selection, unread badges and texts

## Installation

### Swift Package Manager

```swift
dependencies: [
    .package(url: "https://github.com/Ryu0118/SimpleRSSFeedView.git", from: "0.1.0")
]
```

## Usage

```swift
import SimpleRSSFeedView
import SwiftUI

struct ContentView: View {
    var body: some View {
        NavigationStack {
            SimpleRSSFeedView(rssURL: URL(string: "https://example.com/feed.xml")!)
                .navigationTitle("Release Notes")
        }
    }
}
```

### Options

All parameters except `rssURL` are optional. Without them the view behaves as before.

```swift
@State private var openedURL: URL?
@State private var readURLs: Set<URL> = []

SimpleRSSFeedView(
    rssURL: feedURL,
    // Localize the texts (default: English)
    strings: SimpleRSSFeedViewStrings(
        loadFailedTitle: "読み込めませんでした",
        retryButtonTitle: "もう一度読み込む",
        emptyTitle: "まだ記事がありません",
        emptyDescription: "新しい記事が出たら、ここに並びます",
        unreadBadgeTitle: "New",
        unreadAccessibilityLabel: "未読"
    ),
    // Own the Safari sheet: set `openedURL = nil` to close it
    selection: $openedURL,
    // Show a badge on unread items
    isUnread: { !readURLs.contains($0) },
    // Know which item was opened
    onOpenItem: { readURLs.insert($0) }
)
```

- `selection`: the link of the item shown in the Safari sheet (iOS / visionOS). Setting it to `nil` closes the sheet, for example before moving to another screen from a link in the article.
- `isUnread`: unread items show a sparkle and the `unreadBadgeTitle` text. VoiceOver reads `unreadAccessibilityLabel` for the badge.
- `onOpenItem`: called with the item's link each time the user opens an item.
- `SafariView(url:)` is public, so you can open an article the same way outside the list (iOS / visionOS).

## Dependencies

- [RSSKit](https://github.com/Ryu0118/RSSKit) - Lightweight RSS parsing
- [OGPToolBox](https://github.com/Ryu0118/OGPToolBox) - OGP image fetching and display

## License

MIT
