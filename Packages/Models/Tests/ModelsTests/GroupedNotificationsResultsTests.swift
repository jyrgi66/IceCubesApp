import Foundation
import Testing

@testable import Models

@Test
func testGroupedNotificationsResultsDecodesWithoutExpandedAccounts() throws {
  // Servers without expand_accounts support (e.g. GoToSocial) may omit the
  // accounts and statuses keys entirely.
  let json = """
    {
      "notification_groups": [
        {
          "group_key": "follow-01MB1R5ZQ04RK7R1J281ZKR74Y",
          "notifications_count": 2,
          "type": "follow",
          "most_recent_notification_id": "01MB1R5ZQ04RK7R1J281ZKR74Y",
          "page_min_id": null,
          "page_max_id": null,
          "latest_page_notification_at": "2026-06-10T09:42:00.000Z",
          "sample_account_ids": ["01JB2K5ZQ04RK7R1J281ZKR74Z"],
          "status_id": null
        }
      ]
    }
    """

  let decoder = JSONDecoder()
  decoder.keyDecodingStrategy = .convertFromSnakeCase
  let results = try decoder.decode(GroupedNotificationsResults.self, from: Data(json.utf8))

  #expect(results.accounts.isEmpty)
  #expect(results.statuses.isEmpty)
  #expect(results.notificationGroups.count == 1)
  #expect(
    results.notificationGroups.first?.mostRecentNotificationId == "01MB1R5ZQ04RK7R1J281ZKR74Y")
}
