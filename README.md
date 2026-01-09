# SimpleRSSFeedView

A lightweight Swift library for displaying RSS feeds in SwiftUI

## Features

- 📃 Pure SwiftUI implementation 
- 🎁 Beautiful OGP image display using [OGPToolBox](https://github.com/Ryu0118/OGPToolBox)
- 📱 Cross-platform support: iOS 16+, macOS 13+, visionOS 1+
- ♻️ Pull-to-refresh support
- 🔗 Safari View Controller integration on iOS
- 📦 Minimal API surface: just `SimpleRSSFeedView(rssURL:)`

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

## Dependencies

- [RSSKit](https://github.com/Ryu0118/RSSKit) - Lightweight RSS parsing
- [OGPToolBox](https://github.com/Ryu0118/OGPToolBox) - OGP image fetching and display

## License

MIT
