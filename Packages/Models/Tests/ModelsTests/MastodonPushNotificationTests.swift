import Foundation
import Testing

@testable import Models

@Test
func testPushNotificationDecodesNumericNotificationID() throws {
  // Mastodon sends notification_id as a JSON number.
  let json = """
    {
      "access_token": "token",
      "notification_id": 123456,
      "notification_type": "mention",
      "preferred_locale": "en",
      "title": "Title",
      "body": "Body"
    }
    """

  let notification = try JSONDecoder().decode(
    MastodonPushNotification.self, from: Data(json.utf8))
  #expect(notification.notificationID == "123456")
  #expect(notification.accessToken == "token")
  #expect(notification.title == "Title")
}

@Test
func testPushNotificationDecodesStringNotificationID() throws {
  // GoToSocial sends notification_id as a string (ULID).
  let json = """
    {
      "access_token": "token",
      "notification_id": "01JZK4E8061NKSN19F89X6Z3B0S",
      "notification_type": "favourite",
      "title": "Title",
      "body": "Body"
    }
    """

  let notification = try JSONDecoder().decode(
    MastodonPushNotification.self, from: Data(json.utf8))
  #expect(notification.notificationID == "01JZK4E8061NKSN19F89X6Z3B0S")
  #expect(notification.preferredLocale == nil)
  #expect(notification.icon == nil)
}
