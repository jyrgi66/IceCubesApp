import DesignSystem
import Env
import Models
import NetworkClient
@testable import StatusKit
import XCTest

@MainActor
final class EditorStoreTests: XCTestCase {
  func testConfigureIfNeededSetsInitialTextAndVisibility() {
    let store = StatusEditor.EditorStore(mode: .new(text: "Hello", visibility: .priv))
    let client = MockEditorClient()

    store.configureIfNeeded(
      client: client,
      currentAccount: nil,
      theme: Theme.shared,
      preferences: UserPreferences.shared,
      currentInstance: CurrentInstance.shared
    )

    XCTAssertEqual(store.statusText.string, "Hello")
    XCTAssertEqual(store.visibility, .priv)
  }

  func testConfigureIfNeededRunsOnce() {
    let store = StatusEditor.EditorStore(mode: .new(text: "Hello", visibility: .pub))
    let client = MockEditorClient()

    store.configureIfNeeded(
      client: client,
      currentAccount: nil,
      theme: Theme.shared,
      preferences: UserPreferences.shared,
      currentInstance: CurrentInstance.shared
    )

    store.textState.statusText = NSMutableAttributedString(string: "Changed")

    store.configureIfNeeded(
      client: client,
      currentAccount: nil,
      theme: Theme.shared,
      preferences: UserPreferences.shared,
      currentInstance: CurrentInstance.shared
    )

    XCTAssertEqual(store.statusText.string, "Changed")
  }

  func testPostStatusInvalidatesProgressTimerAfterSuccess() async throws {
    let store = StatusEditor.EditorStore(mode: .new(text: "Hello", visibility: .pub))
    let client = MockEditorClient()
    store.client = client
    var timer: Timer?
    client.onPost = { [weak store] in
      timer = store?.postingTimer
      XCTAssertEqual(timer?.isValid, true)
      return .placeholder()
    }
    let events = StreamWatcher.shared.events
    let latestEvent = StreamWatcher.shared.latestEvent
    defer {
      timer?.invalidate()
      StreamWatcher.shared.events = events
      StreamWatcher.shared.latestEvent = latestEvent
    }

    let status = await store.postStatus()

    XCTAssertNotNil(status)
    XCTAssertFalse(try XCTUnwrap(timer).isValid)
    XCTAssertNil(store.postingTimer)
  }

  func testPostStatusInvalidatesProgressTimerAfterFailure() async throws {
    let store = StatusEditor.EditorStore(mode: .new(text: "Hello", visibility: .pub))
    let client = MockEditorClient()
    store.client = client
    var timer: Timer?
    client.onPost = { [weak store] in
      timer = store?.postingTimer
      XCTAssertEqual(timer?.isValid, true)
      throw MockEditorClient.DummyError()
    }
    defer { timer?.invalidate() }

    let status = await store.postStatus()

    XCTAssertNil(status)
    XCTAssertFalse(try XCTUnwrap(timer).isValid)
    XCTAssertNil(store.postingTimer)
  }

  func testMakeFollowUpStoreCopiesDependencies() {
    let store = StatusEditor.EditorStore(mode: .new(text: nil, visibility: .priv))
    let client = MockEditorClient()

    store.configureIfNeeded(
      client: client,
      currentAccount: nil,
      theme: Theme.shared,
      preferences: UserPreferences.shared,
      currentInstance: CurrentInstance.shared
    )

    let followUp = store.makeFollowUpStore()

    XCTAssertEqual(followUp.visibility, .priv)
    XCTAssertNotNil(followUp.client)
    XCTAssertNotNil(followUp.theme)
    XCTAssertNotNil(followUp.preferences)
    XCTAssertNotNil(followUp.currentInstance)
  }

  func testEditModeFallsBackToRawTextWithoutSource() throws {
    let decoder = JSONDecoder()
    let content = try decoder.decode(
      HTMLString.self, from: Data("\"<p>Plain status</p>\"".utf8))
    let status = Status(
      id: "1",
      content: content,
      account: .placeholder(),
      createdAt: ServerDate(),
      editedAt: nil,
      reblog: nil,
      mediaAttachments: [],
      mentions: [],
      repliesCount: 0,
      reblogsCount: 0,
      favouritesCount: 0,
      card: nil,
      favourited: false,
      reblogged: false,
      pinned: false,
      bookmarked: false,
      emojis: [],
      url: nil,
      application: nil,
      inReplyToId: nil,
      inReplyToAccountId: nil,
      visibility: .pub,
      poll: nil,
      spoilerText: .init(stringValue: ""),
      filtered: [],
      sensitive: false,
      language: nil,
      tags: [],
      quote: nil,
      quotesCount: nil,
      quoteApproval: nil
    )
    let store = StatusEditor.EditorStore(mode: .edit(status: status))

    store.configureIfNeeded(
      client: MockEditorClient(),
      currentAccount: nil,
      theme: Theme.shared,
      preferences: UserPreferences.shared,
      currentInstance: CurrentInstance.shared
    )

    XCTAssertEqual(store.statusText.string, "Plain status")
  }

  func testEditModeAppliesFetchedSourceText() async throws {
    let status = try makeEditStatus(contentHTML: "<p>Testing <strong>bold</strong></p>")
    let store = StatusEditor.EditorStore(mode: .edit(status: status))
    let client = MockEditorClient()
    client.onStatusSource = { _ in
      StatusSource(id: "1", text: "Testing **bold**\n", spoilerText: "")
    }
    store.client = client
    store.textState.statusText = NSMutableAttributedString(string: "Testing bold")

    await store.fetchAndApplySource(
      for: status,
      initialText: "Testing bold",
      initialSpoilerOn: false,
      initialSpoilerText: ""
    )

    XCTAssertEqual(store.statusText.string, "Testing **bold**")
  }

  func testEditModeKeepsCurrentTextWhenSourceFetchFails() async throws {
    let status = try makeEditStatus(contentHTML: "<p>Plain status</p>")
    let store = StatusEditor.EditorStore(mode: .edit(status: status))
    let client = MockEditorClient()
    store.client = client
    store.textState.statusText = NSMutableAttributedString(string: "Plain status")

    await store.fetchAndApplySource(
      for: status,
      initialText: "Plain status",
      initialSpoilerOn: false,
      initialSpoilerText: ""
    )

    XCTAssertEqual(store.statusText.string, "Plain status")
  }

  func testEditModeDoesNotOverwriteUserEditsWithSourceText() async throws {
    let status = try makeEditStatus(contentHTML: "<p>Testing <strong>bold</strong></p>")
    let store = StatusEditor.EditorStore(mode: .edit(status: status))
    let client = MockEditorClient()
    client.onStatusSource = { _ in
      StatusSource(id: "1", text: "Testing **bold**", spoilerText: "")
    }
    store.client = client
    store.textState.statusText = NSMutableAttributedString(string: "User already typed")

    await store.fetchAndApplySource(
      for: status,
      initialText: "Testing bold",
      initialSpoilerOn: false,
      initialSpoilerText: ""
    )

    XCTAssertEqual(store.statusText.string, "User already typed")
  }

  func testEditModeAppliesContentWarningFromSource() async throws {
    let status = try makeEditStatus(
      contentHTML: "<p>Hidden</p>", spoilerText: "Old warning")
    let store = StatusEditor.EditorStore(mode: .edit(status: status))
    let client = MockEditorClient()
    client.onStatusSource = { _ in
      StatusSource(id: "1", text: "Hidden", spoilerText: "New **warning**\n")
    }
    store.client = client
    store.textState.statusText = NSMutableAttributedString(string: "Hidden")
    store.spoilerOn = true
    store.spoilerText = "Old warning"

    await store.fetchAndApplySource(
      for: status,
      initialText: "Hidden",
      initialSpoilerOn: true,
      initialSpoilerText: "Old warning"
    )

    XCTAssertEqual(store.statusText.string, "Hidden")
    XCTAssertTrue(store.spoilerOn)
    XCTAssertEqual(store.spoilerText, "New **warning**")
  }

  func testEditModeTurnsOffContentWarningWhenSourceHasNone() async throws {
    let status = try makeEditStatus(
      contentHTML: "<p>Hidden</p>", spoilerText: "Old warning")
    let store = StatusEditor.EditorStore(mode: .edit(status: status))
    let client = MockEditorClient()
    client.onStatusSource = { _ in
      StatusSource(id: "1", text: "Hidden", spoilerText: "")
    }
    store.client = client
    store.textState.statusText = NSMutableAttributedString(string: "Hidden")
    store.spoilerOn = true
    store.spoilerText = "Old warning"

    await store.fetchAndApplySource(
      for: status,
      initialText: "Hidden",
      initialSpoilerOn: true,
      initialSpoilerText: "Old warning"
    )

    XCTAssertFalse(store.spoilerOn)
    XCTAssertEqual(store.spoilerText, "")
  }

  func testEditModeDoesNotOverwriteUserContentWarning() async throws {
    let status = try makeEditStatus(
      contentHTML: "<p>Hidden</p>", spoilerText: "Old warning")
    let store = StatusEditor.EditorStore(mode: .edit(status: status))
    let client = MockEditorClient()
    client.onStatusSource = { _ in
      StatusSource(id: "1", text: "Hidden", spoilerText: "New warning")
    }
    store.client = client
    store.textState.statusText = NSMutableAttributedString(string: "Hidden")
    store.spoilerOn = true
    store.spoilerText = "User edited warning"

    await store.fetchAndApplySource(
      for: status,
      initialText: "Hidden",
      initialSpoilerOn: true,
      initialSpoilerText: "Old warning"
    )

    XCTAssertTrue(store.spoilerOn)
    XCTAssertEqual(store.spoilerText, "User edited warning")
  }
}

@MainActor
private func makeEditStatus(contentHTML: String, spoilerText: String = "") throws -> Status {
  let decoder = JSONDecoder()
  let content = try decoder.decode(
    HTMLString.self, from: Data("\"\(contentHTML)\"".utf8))
  return Status(
    id: "1",
    content: content,
    account: .placeholder(),
    createdAt: ServerDate(),
    editedAt: nil,
    reblog: nil,
    mediaAttachments: [],
    mentions: [],
    repliesCount: 0,
    reblogsCount: 0,
    favouritesCount: 0,
    card: nil,
    favourited: false,
    reblogged: false,
    pinned: false,
    bookmarked: false,
    emojis: [],
    url: nil,
    application: nil,
    inReplyToId: nil,
    inReplyToAccountId: nil,
    visibility: .pub,
    poll: nil,
    spoilerText: .init(stringValue: spoilerText),
    filtered: [],
    sensitive: false,
    language: nil,
    tags: [],
    quote: nil,
    quotesCount: nil,
    quoteApproval: nil
  )
}

@MainActor
private final class MockEditorClient: StatusEditor.AutocompleteService.Client,
  StatusEditor.MediaUploadService.Client,
  StatusEditor.MediaDescriptionService.Client,
  StatusEditor.PostingService.Client,
  StatusEditor.CustomEmojiService.Client,
  StatusEditor.StatusSourceService.Client
{
  struct DummyError: Error {}

  var onPost: (() throws -> Status)?
  var onStatusSource: ((String) throws -> StatusSource)?

  func searchHashtags(query: String) async throws -> [Tag] { [] }

  func searchAccounts(query: String) async throws -> [Account] { [] }

  func uploadMedia(
    data: Data,
    mimeType: String,
    progressHandler: @escaping @Sendable (Double) -> Void
  ) async throws -> MediaAttachment? {
    nil
  }

  func fetchMedia(id: String) async throws -> MediaAttachment {
    throw DummyError()
  }

  func updateDescription(mediaId: String, description: String) async throws -> MediaAttachment {
    throw DummyError()
  }

  func postStatus(data: StatusData) async throws -> Status {
    if let onPost {
      return try onPost()
    }
    throw DummyError()
  }

  func editStatus(id: String, data: StatusData) async throws -> Status {
    throw DummyError()
  }

  func fetchCustomEmojis() async throws -> [Emoji] { [] }

  func statusSource(id: String) async throws -> StatusSource {
    if let onStatusSource {
      return try onStatusSource(id)
    }
    throw DummyError()
  }
}
