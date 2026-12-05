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
///
/// To know which item was opened, close the article from the app,
/// mark unread items, or localize the texts, pass the optional parameters of
/// ``init(rssURL:urlSession:rssParser:strings:selection:isUnread:onOpenItem:)``.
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
    private let strings: SimpleRSSFeedViewStrings
    private let externalSelection: Binding<URL?>?
    private let isUnread: (URL) -> Bool
    private let onOpenItem: (URL) -> Void

    @State private var loadingState: LoadingState<[RSSFeedItem]> = .idle
    @State private var internalSelection: URL?

    /// Creates a new RSS feed view.
    ///
    /// - Parameters:
    ///   - rssURL: The URL of the RSS feed to display.
    ///   - urlSession: The URL session to use for network requests. Defaults to `.shared`.
    ///   - rssParser: The RSS parser to use. Defaults to a new `RSSParser()` instance.
    ///   - strings: The texts to show. Defaults to ``SimpleRSSFeedViewStrings/english``.
    ///   - selection: The URL of the item opened in the Safari sheet (iOS and visionOS).
    ///     Pass a binding to own the sheet: set it to `nil` to close the sheet.
    ///     Defaults to `nil`, which keeps the selection inside the view.
    ///   - isUnread: Returns whether the item with the link is unread. Unread items show a badge.
    ///     Defaults to treating every item as read (no badge).
    ///   - onOpenItem: Called with the item's link when the user opens an item.
    ///     Defaults to doing nothing.
    public init(
        rssURL: URL,
        urlSession: URLSession = .shared,
        rssParser: RSSParser = RSSParser(),
        strings: SimpleRSSFeedViewStrings = .english,
        selection: Binding<URL?>? = nil,
        isUnread: @escaping (URL) -> Bool = { _ in false },
        onOpenItem: @escaping (URL) -> Void = { _ in }
    ) {
        self.rssURL = rssURL
        self.urlSession = urlSession
        self.rssParser = rssParser
        self.strings = strings
        externalSelection = selection
        self.isUnread = isUnread
        self.onOpenItem = onOpenItem
    }

    public var body: some View {
        List(loadingState.value ?? [], id: \.self) { item in
            RSSFeedItemRow(item: item, isUnread: isUnread(item.link), strings: strings) {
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
        onOpenItem(url)
        #if canImport(UIKit)
            selectedURL.wrappedValue = url
        #else
            #if canImport(AppKit)
                NSWorkspace.shared.open(url)
            #endif
        #endif
    }

    /// The selection owned by the app when it passed one, otherwise the view's own.
    private var selectedURL: Binding<URL?> {
        externalSelection ?? $internalSelection
    }

    #if canImport(UIKit)
    private var selectedURLBinding: Binding<IdentifiableURL?> {
        Binding(
            get: { selectedURL.wrappedValue.map { IdentifiableURL(url: $0) } },
            set: { selectedURL.wrappedValue = $0?.url }
        )
    }
    #endif

    @ViewBuilder
    private func errorView(_ error: Error) -> some View {
        if #available(iOS 17.0, macOS 14.0, visionOS 1.0, *) {
            ContentUnavailableView {
                Label(strings.loadFailedTitle, systemImage: "exclamationmark.triangle")
            } description: {
                Text(error.localizedDescription)
            } actions: {
                Button(strings.retryButtonTitle) {
                    Task {
                        await fetchFeed()
                    }
                }
            }
        } else {
            VStack(spacing: 12) {
                Label(strings.loadFailedTitle, systemImage: "exclamationmark.triangle")
                    .font(.headline)
                Text(error.localizedDescription)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Button(strings.retryButtonTitle) {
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
                Label(strings.emptyTitle, systemImage: "doc.text")
            } description: {
                if let emptyDescription = strings.emptyDescription {
                    Text(emptyDescription)
                }
            }
        } else {
            VStack(spacing: 12) {
                Label(strings.emptyTitle, systemImage: "doc.text")
                    .font(.headline)
                if let emptyDescription = strings.emptyDescription {
                    Text(emptyDescription)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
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
