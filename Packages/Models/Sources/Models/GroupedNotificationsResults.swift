import Foundation

public struct GroupedNotificationsResults: Codable, Sendable {
  public let accounts: [Account]
  public let statuses: [Status]
  public let notificationGroups: [NotificationGroup]

  public init(
    accounts: [Account],
    statuses: [Status],
    notificationGroups: [NotificationGroup]
  ) {
    self.accounts = accounts
    self.statuses = statuses
    self.notificationGroups = notificationGroups
  }

  enum CodingKeys: String, CodingKey {
    case accounts
    case statuses
    case notificationGroups
  }

  public init(from decoder: Decoder) throws {
    let container = try decoder.container(keyedBy: CodingKeys.self)
    // `expand_accounts` is optional server functionality; some servers (e.g.
    // GoToSocial) omit these keys entirely.
    accounts = (try? container.decode([Account].self, forKey: .accounts)) ?? []
    statuses = (try? container.decode([Status].self, forKey: .statuses)) ?? []
    notificationGroups = try container.decode([NotificationGroup].self, forKey: .notificationGroups)
  }
}
