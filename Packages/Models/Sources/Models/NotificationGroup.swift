import Foundation

public struct NotificationGroup: Codable, Identifiable, Sendable {
  public let groupKey: String
  public let notificationsCount: Int
  public let type: String
  public let mostRecentNotificationId: String
  public let pageMinId: String?
  public let pageMaxId: String?
  public let latestPageNotificationAt: ServerDate
  public let sampleAccountIds: [String]
  public let statusId: String?
  /// Attached when `type` is `added_to_collection` or `collection_update` (Mastodon 4.6+).
  public let collection: AccountCollection?

  public var id: String { groupKey }

  enum CodingKeys: String, CodingKey {
    case groupKey
    case notificationsCount
    case type
    case mostRecentNotificationId
    case pageMinId
    case pageMaxId
    case latestPageNotificationAt
    case sampleAccountIds
    case statusId
    case collection
  }

  public init(from decoder: Decoder) throws {
    let container = try decoder.container(keyedBy: CodingKeys.self)
    groupKey = try container.decode(String.self, forKey: .groupKey)
    notificationsCount = try container.decode(Int.self, forKey: .notificationsCount)
    type = try container.decode(String.self, forKey: .type)
    mostRecentNotificationId = try Self.decodeID(from: container, forKey: .mostRecentNotificationId)
    pageMinId = try? Self.decodeID(from: container, forKey: .pageMinId)
    pageMaxId = try? Self.decodeID(from: container, forKey: .pageMaxId)
    latestPageNotificationAt = try container.decode(
      ServerDate.self, forKey: .latestPageNotificationAt)
    sampleAccountIds = try container.decode([String].self, forKey: .sampleAccountIds)
    statusId = try container.decodeIfPresent(String.self, forKey: .statusId)
    collection = try container.decodeIfPresent(AccountCollection.self, forKey: .collection)
  }

  /// Notification IDs are JSON numbers on Mastodon but strings (e.g. ULIDs) on
  /// servers like GoToSocial, so accept both representations.
  private static func decodeID(
    from container: KeyedDecodingContainer<CodingKeys>,
    forKey key: CodingKeys
  ) throws -> String {
    if let string = try? container.decode(String.self, forKey: key) {
      return string
    }
    if let number = try? container.decode(Int64.self, forKey: key) {
      return String(number)
    }
    return try container.decode(String.self, forKey: key)
  }
}
