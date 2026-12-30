import Foundation

public enum AppInfo {
  public static let appStoreAppId = "6444915884"
  public static let clientName = "IceCubesApp"
  public static let scheme = "icecubesapp://"
  public static let scopes = "read write follow push"
  public static let weblink = "https://github.com/Dimillian/IceCubesApp"
  public static let revenueCatKey = "appl_JXmiRckOzXXTsHKitQiicXCvMQi"
  public static let defaultServer = "mastodon.social"
  public static var keychainGroup: String? {
    Bundle.main.object(forInfoDictionaryKey: "KeychainGroup") as? String
  }

  public static var appGroup: String? {
    Bundle.main.object(forInfoDictionaryKey: "AppGroup") as? String
  }

  /// URL of the push relay that bridges Web Push to APNs. Read from the
  /// PushRelayEndpoint Info.plist key so local builds can point at their own
  /// relay via a build setting (e.g. in a gitignored xcconfig). Falls back to
  /// Dimillian's public relay, which only serves the App Store bundle ID.
  ///
  /// The value is a host name without scheme: xcconfig files treat `//` as a
  /// comment, so a full URL cannot be stored in a build setting.
  public static var pushRelayEndpoint: String {
    guard let value = Bundle.main.object(forInfoDictionaryKey: "PushRelayEndpoint") as? String,
      !value.isEmpty, !value.hasPrefix("$")
    else {
      return "https://icecubesrelay.fly.dev"
    }
    if value.hasPrefix("http://") || value.hasPrefix("https://") {
      return value
    }
    return "https://" + value
  }
}
