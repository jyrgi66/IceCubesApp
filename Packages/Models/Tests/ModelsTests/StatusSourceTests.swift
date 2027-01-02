import Foundation
import Testing

@testable import Models

@Test
func testStatusSourceDecodesTextAndSpoilerText() throws {
  let json = """
    {
      "id": "01a2cefc-4815-7dc0-b922-f40e821c21a1",
      "spoiler_text": "",
      "text": "Liebe Fedizens,\\r\\n\\r\\nich wünsche euch allen ein gutes **Neues Jahr 2027**."
    }
    """

  let decoder = JSONDecoder()
  decoder.keyDecodingStrategy = .convertFromSnakeCase
  let source = try decoder.decode(StatusSource.self, from: Data(json.utf8))

  #expect(source.id == "01a2cefc-4815-7dc0-b922-f40e821c21a1")
  #expect(
    source.text
      == "Liebe Fedizens,\r\n\r\nich wünsche euch allen ein gutes **Neues Jahr 2027**.")
  #expect(source.spoilerText == "")
}

@Test
func testStatusSourceDecodesWithoutSpoilerText() throws {
  let json = """
    {
      "id": "1",
      "text": "Plain source"
    }
    """

  let decoder = JSONDecoder()
  decoder.keyDecodingStrategy = .convertFromSnakeCase
  let source = try decoder.decode(StatusSource.self, from: Data(json.utf8))

  #expect(source.text == "Plain source")
  #expect(source.spoilerText == nil)
}
