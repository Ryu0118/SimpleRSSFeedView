/// Represents the loading state of the RSS feed.
///
/// This enum follows the pattern described in:
/// https://zenn.dev/kntk/articles/d1090ada19d3f5
enum LoadingState<V> {
    case idle

    case initialLoading
    case reLoading(V)
    case retryLoading(Error)

    case success(V)
    case loadingFailure(Error)
    case reLoadingFailure(V, Error)
}

extension LoadingState {
    /// Transitions to the appropriate loading state based on current state.
    mutating func startLoading() {
        switch self {
        case .idle:
            self = .initialLoading
        case .success(let value),
             .reLoadingFailure(let value, _):
            self = .reLoading(value)
        case .loadingFailure(let error):
            self = .retryLoading(error)
        default:
            return
        }
    }

    /// Returns the value if available, regardless of error state.
    var value: V? {
        switch self {
        case .success(let value),
             .reLoading(let value),
             .reLoadingFailure(let value, _):
            return value
        default:
            return nil
        }
    }

    /// Returns the error if available.
    var error: Error? {
        switch self {
        case .loadingFailure(let error),
             .reLoadingFailure(_, let error),
             .retryLoading(let error):
            return error
        default:
            return nil
        }
    }

    /// Returns true if currently loading.
    var isLoading: Bool {
        switch self {
        case .initialLoading, .reLoading, .retryLoading:
            return true
        default:
            return false
        }
    }
}
