import Foundation

/// The source of a status as returned by `GET /api/v1/statuses/:id/source`.
public struct StatusSource: Codable, Equatable, Sendable {
  public let id: String
  public let text: String
  public let spoilerText: String?

  public init(id: String, text: String, spoilerText: String? = nil) {
    self.id = id
    self.text = text
    self.spoilerText = spoilerText
  }
}
