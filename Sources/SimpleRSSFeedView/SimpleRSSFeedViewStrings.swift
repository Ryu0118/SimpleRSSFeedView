/// Texts shown by ``SimpleRSSFeedView``.
///
/// Pass your own values to localize the view. The default is ``english``.
public struct SimpleRSSFeedViewStrings: Sendable, Hashable {
    /// The title shown when the feed failed to load.
    public var loadFailedTitle: String
    /// The title of the button that reloads the feed after a failure.
    public var retryButtonTitle: String
    /// The title shown when the feed has no items.
    public var emptyTitle: String
    /// The description shown under ``emptyTitle``. `nil` shows no description.
    public var emptyDescription: String?
    /// The text of the badge shown on unread items.
    public var unreadBadgeTitle: String
    /// The label VoiceOver reads for the unread badge.
    public var unreadAccessibilityLabel: String

    /// Creates texts for ``SimpleRSSFeedView``.
    public init(
        loadFailedTitle: String,
        retryButtonTitle: String,
        emptyTitle: String,
        emptyDescription: String? = nil,
        unreadBadgeTitle: String,
        unreadAccessibilityLabel: String
    ) {
        self.loadFailedTitle = loadFailedTitle
        self.retryButtonTitle = retryButtonTitle
        self.emptyTitle = emptyTitle
        self.emptyDescription = emptyDescription
        self.unreadBadgeTitle = unreadBadgeTitle
        self.unreadAccessibilityLabel = unreadAccessibilityLabel
    }

    /// The default English texts.
    public static let english = SimpleRSSFeedViewStrings(
        loadFailedTitle: "Failed to Load",
        retryButtonTitle: "Retry",
        emptyTitle: "No Items",
        unreadBadgeTitle: "New",
        unreadAccessibilityLabel: "Unread"
    )
}
