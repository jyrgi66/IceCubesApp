import Foundation

public struct MastodonPushNotification: Codable {
  public let accessToken: String

  /// Mastodon sends this as a JSON number, GoToSocial as a string (ULID).
  /// Decoded tolerantly and always stored as String, so both work.
  public let notificationID: String
  public let notificationType: String

  public let preferredLocale: String?
  public let icon: String?
  public let title: String
  public let body: String

  enum CodingKeys: String, CodingKey {
    case accessToken = "access_token"
    case notificationID = "notification_id"
    case notificationType = "notification_type"
    case preferredLocale = "preferred_locale"
    case icon
    case title
    case body
  }

  public init(from decoder: Decoder) throws {
    let container = try decoder.container(keyedBy: CodingKeys.self)
    accessToken = try container.decode(String.self, forKey: .accessToken)
    if let intID = try? container.decode(Int.self, forKey: .notificationID) {
      notificationID = String(intID)
    } else {
      notificationID = try container.decode(String.self, forKey: .notificationID)
    }
    notificationType = try container.decode(String.self, forKey: .notificationType)
    preferredLocale = try container.decodeIfPresent(String.self, forKey: .preferredLocale)
    icon = try container.decodeIfPresent(String.self, forKey: .icon)
    title = try container.decode(String.self, forKey: .title)
    body = try container.decode(String.self, forKey: .body)
  }
}

extension MastodonPushNotification: Sendable {}
