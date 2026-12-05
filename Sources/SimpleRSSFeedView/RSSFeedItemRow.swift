import OGPImageView
import SwiftUI

/// A row view for displaying a single RSS feed item.
struct RSSFeedItemRow: View {
    private enum Const {
        static let verticalPadding: CGFloat = 8
        static let imageAspectRatio: CGFloat = 16 / 9
        static let imageCornerRadius: CGFloat = 12
        static let imagePlaceholderOpacity: CGFloat = 0.15
        static let textContentTopPadding: CGFloat = 12
        static let textContentSpacing: CGFloat = 6
        static let titleLineLimit: Int = 3
        static let descriptionLineLimit: Int = 2
        static let unreadBadgeIconName = "sparkles"
    }

    let item: RSSFeedItem
    let isUnread: Bool
    let strings: SimpleRSSFeedViewStrings
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: 0) {
                ogpImageView
                textContent
            }
            .padding(.vertical, Const.verticalPadding)
            .padding(.horizontal)
        }
        .buttonStyle(.plain)
    }

    @ViewBuilder
    private var ogpImageView: some View {
        OGPImageView(url: item.link) { image in
            image
                .resizable()
                .aspectRatio(contentMode: .fill)
                .frame(maxWidth: .infinity)
                .aspectRatio(Const.imageAspectRatio, contentMode: .fit)
                .clipped()
                .clipShape(RoundedRectangle(cornerRadius: Const.imageCornerRadius))
        } placeholder: {
            RoundedRectangle(cornerRadius: Const.imageCornerRadius)
                .fill(Color.secondary.opacity(Const.imagePlaceholderOpacity))
                .aspectRatio(Const.imageAspectRatio, contentMode: .fit)
                .overlay {
                    ProgressView()
                }
        }
    }

    @ViewBuilder
    private var textContent: some View {
        VStack(alignment: .leading, spacing: Const.textContentSpacing) {
            if isUnread {
                unreadBadge
            }

            Text(item.title)
                .font(.headline)
                .foregroundStyle(.primary)
                .lineLimit(Const.titleLineLimit)
                .multilineTextAlignment(.leading)

            if let description = item.description {
                Text(description)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .lineLimit(Const.descriptionLineLimit)
                    .multilineTextAlignment(.leading)
            }

            if let pubDate = item.pubDate {
                Text(pubDate, format: .dateTime.year().month().day())
                    .font(.caption)
                    .foregroundStyle(.tertiary)
            }
        }
        .padding(.top, Const.textContentTopPadding)
    }

    /// The badge shown on unread items: a sparkle and a short text, without a background.
    /// VoiceOver reads ``SimpleRSSFeedViewStrings/unreadAccessibilityLabel`` instead of the text,
    /// so the state is not told only by color.
    private var unreadBadge: some View {
        Label(strings.unreadBadgeTitle, systemImage: Const.unreadBadgeIconName)
            .font(.caption.weight(.semibold))
            .foregroundStyle(.tint)
            .accessibilityLabel(strings.unreadAccessibilityLabel)
    }
}
