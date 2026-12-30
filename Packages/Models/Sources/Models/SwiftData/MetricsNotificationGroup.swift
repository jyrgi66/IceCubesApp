import Foundation
import SwiftData

@Model public class MetricsNotificationGroup {
  public var groupKey: String = ""
  public var type: String = ""
  public var notificationsCount: Int = 0
  // Kept for store schema compatibility; IDs are stored as strings because
  // servers like GoToSocial use non-numeric (ULID) notification IDs.
  public var mostRecentNotificationId: Int = 0
  public var mostRecentNotificationIdString: String = ""
  public var latestPageNotificationAt: Date = Date()
  public var dayStart: Date = Date()
  public var statusId: String = ""
  public var accountId: String = ""
  public var server: String = ""

  public init(
    groupKey: String,
    type: String,
    notificationsCount: Int,
    mostRecentNotificationIdString: String,
    latestPageNotificationAt: Date,
    dayStart: Date,
    statusId: String,
    accountId: String,
    server: String
  ) {
    self.groupKey = groupKey
    self.type = type
    self.notificationsCount = notificationsCount
    self.mostRecentNotificationIdString = mostRecentNotificationIdString
    self.latestPageNotificationAt = latestPageNotificationAt
    self.dayStart = dayStart
    self.statusId = statusId
    self.accountId = accountId
    self.server = server
  }
}
