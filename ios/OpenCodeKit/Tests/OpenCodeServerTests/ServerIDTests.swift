import Foundation
import OpenCodeServer
import Testing

@Suite("Server IDs")
struct ServerIDTests {
  private let date = Date(timeIntervalSince1970: 1_700_000_000.123)
  private let entropy = "A1B2C3D4-E5F6-7890-ABCD-EF1234567890"

  @Test("session and message IDs use the server's prefix and length")
  func shapes() {
    let session = ServerID.newSessionID(at: date, entropy: entropy)
    let message = ServerID.newMessageID(at: date, entropy: entropy)
    #expect(session.hasPrefix("ses_"))
    #expect(message.hasPrefix("msg_"))
    #expect(session.count == 4 + 12 + 14)
    #expect(message.count == 4 + 12 + 14)
    #expect(session.dropFirst(4).prefix(12).allSatisfy { $0.isHexDigit })
    #expect(message.dropFirst(4).prefix(12).allSatisfy { $0.isHexDigit })
    #expect(session.suffix(14).allSatisfy { $0.isLetter || $0.isNumber })
    #expect(message.suffix(14).allSatisfy { $0.isLetter || $0.isNumber })
  }

  @Test("sessions sort newest first and messages oldest first")
  func ordering() {
    let later = date.addingTimeInterval(1)
    let olderSession = ServerID.newSessionID(at: date, entropy: entropy)
    let newerSession = ServerID.newSessionID(at: later, entropy: entropy)
    let olderMessage = ServerID.newMessageID(at: date, entropy: entropy)
    let newerMessage = ServerID.newMessageID(at: later, entropy: entropy)
    #expect(newerSession < olderSession)
    #expect(newerMessage > olderMessage)
  }
}
