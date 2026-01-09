import RSSKit
import SwiftUI

/// A simple SwiftUI view for displaying RSS feeds.
///
/// This view fetches and displays RSS feed items with OGP images,
/// supporting pull-to-refresh and item tapping to open in Safari.
///
/// Usage:
/// ```swift
/// NavigationStack {
///     SimpleRSSFeedView(rssURL: URL(string: "https://example.com/feed.xml")!)
///         .navigationTitle("Release Notes")
/// }
/// ```
public struct SimpleRSSFeedView: View {
    private enum Const {
        static let listRowTopInset: CGFloat = 8
        static let listRowLeadingInset: CGFloat = 16
        static let listRowBottomInset: CGFloat = 8
        static let listRowTrailingInset: CGFloat = 16
    }

    private let rssURL: URL
    private let urlSession: URLSession
    private let rssParser: RSSParser

    @State private var loadingState: LoadingState<[RSSFeedItem]> = .idle
    @State private var selectedURL: URL?

    /// Creates a new RSS feed view.
    ///
    /// - Parameters:
    ///   - rssURL: The URL of the RSS feed to display.
    ///   - urlSession: The URL session to use for network requests. Defaults to `.shared`.
    ///   - rssParser: The RSS parser to use. Defaults to a new `RSSParser()` instance.
    public init(
        rssURL: URL,
        urlSession: URLSession = .shared,
        rssParser: RSSParser = RSSParser()
    ) {
        self.rssURL = rssURL
        self.urlSession = urlSession
        self.rssParser = rssParser
    }

    public var body: some View {
        List(loadingState.value ?? [], id: \.self) { item in
            RSSFeedItemRow(item: item) {
                handleItemTap(url: item.link)
            }
            .listRowInsets(
                EdgeInsets(
                    top: Const.listRowTopInset,
                    leading: Const.listRowLeadingInset,
                    bottom: Const.listRowBottomInset,
                    trailing: Const.listRowTrailingInset
                )
            )
            .listRowSeparator(.hidden)
        }
        .listStyle(.plain)
        .refreshable {
            await fetchFeed()
        }
        .overlay {
            overlayContent
        }
        .task {
            if loadingState.value == nil {
                await fetchFeed()
            }
        }
        #if canImport(UIKit)
        .sheet(item: selectedURLBinding) { identifiableURL in
            SafariView(url: identifiableURL.url)
                .ignoresSafeArea()
        }
        #endif
    }

    @ViewBuilder
    private var overlayContent: some View {
        switch loadingState {
        case .idle:
            EmptyView()
        case .initialLoading:
            ProgressView()
        case .reLoading:
            EmptyView()
        case .retryLoading:
            ProgressView()
        case .success(let items) where items.isEmpty:
            emptyView
        case .success:
            EmptyView()
        case .loadingFailure(let error):
            errorView(error)
        case .reLoadingFailure(let items, _) where items.isEmpty:
            emptyView
        case .reLoadingFailure:
            EmptyView()
        }
    }

    private func handleItemTap(url: URL) {
        #if canImport(UIKit)
            selectedURL = url
        #else
            #if canImport(AppKit)
                NSWorkspace.shared.open(url)
            #endif
        #endif
    }

    #if canImport(UIKit)
    private var selectedURLBinding: Binding<IdentifiableURL?> {
        Binding(
            get: { selectedURL.map { IdentifiableURL(url: $0) } },
            set: { selectedURL = $0?.url }
        )
    }
    #endif

    @ViewBuilder
    private func errorView(_ error: Error) -> some View {
        if #available(iOS 17.0, macOS 14.0, visionOS 1.0, *) {
            ContentUnavailableView {
                Label("Failed to Load", systemImage: "exclamationmark.triangle")
            } description: {
                Text(error.localizedDescription)
            } actions: {
                Button("Retry") {
                    Task {
                        await fetchFeed()
                    }
                }
            }
        } else {
            VStack(spacing: 12) {
                Label("Failed to Load", systemImage: "exclamationmark.triangle")
                    .font(.headline)
                Text(error.localizedDescription)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Button("Retry") {
                    Task {
                        await fetchFeed()
                    }
                }
            }
            .padding()
        }
    }

    @ViewBuilder
    private var emptyView: some View {
        if #available(iOS 17.0, macOS 14.0, visionOS 1.0, *) {
            ContentUnavailableView {
                Label("No Items", systemImage: "doc.text")
            }
        } else {
            VStack {
                Label("No Items", systemImage: "doc.text")
                    .font(.headline)
            }
            .padding()
        }
    }

    private func fetchFeed() async {
        if loadingState.isLoading { return }
        loadingState.startLoading()

        do {
            let (data, _) = try await urlSession.data(from: rssURL)
            let feed = try rssParser.parse(data)
            let items = feed.channel.items.map { item in
                RSSFeedItem(
                    title: item.title ?? "No Title",
                    link: item.link ?? rssURL,
                    description: item.description,
                    pubDate: item.pubDate
                )
            }
            loadingState = .success(items)
        } catch {
            loadingState = loadingState.value.map { .reLoadingFailure($0, error) } ?? .loadingFailure(error)
        }
    }
}
