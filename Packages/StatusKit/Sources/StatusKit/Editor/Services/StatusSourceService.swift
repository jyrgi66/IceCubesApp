import Models
import NetworkClient

extension StatusEditor {
  @MainActor
  struct StatusSourceService {
    @MainActor
    protocol Client {
      func statusSource(id: String) async throws -> StatusSource
    }

    /// Fetches the original source of a status via
    /// `GET /api/v1/statuses/:id/source`. Returns nil when the request
    /// fails, so callers can fall back to the values derived from the
    /// rendered HTML.
    func fetchSource(for status: Status, client: Client) async -> StatusSource? {
      try? await client.statusSource(id: status.id)
    }

    func trimmingTrailingWhitespace(_ text: String) -> String {
      var trimmed = text
      while let last = trimmed.last, last.isWhitespace {
        trimmed.removeLast()
      }
      return trimmed
    }
  }
}

@MainActor
extension MastodonClient: StatusEditor.StatusSourceService.Client {
  public func statusSource(id: String) async throws -> StatusSource {
    try await get(endpoint: Statuses.source(id: id))
  }
}
