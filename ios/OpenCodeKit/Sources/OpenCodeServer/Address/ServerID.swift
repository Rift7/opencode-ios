import Foundation

/// IDs in the server's own shape: a prefix, 12 lowercase hex characters of
/// `milliseconds * 0x1000 + counter` (inverted for descending IDs), then 14 letters/digits.
///
/// The server validates these shapes. Local UI identities stay on `UuidClient`.
public enum ServerID {
  public static let randomLength = 14

  public static func timePart(milliseconds: Int64, counter: Int64, descending: Bool) -> String {
    let current = UInt64(max(0, milliseconds)) &* 0x1000 &+ UInt64(max(0, counter))
    let value = descending ? ~current : current
    return (0..<6).map { index in
      String(format: "%02x", (value >> (40 - 8 * index)) & 0xff)
    }.joined()
  }

  public static func id(
    prefix: String,
    at date: Date,
    descending: Bool,
    entropy: String = UUID().uuidString.uppercased()
  ) -> String {
    let milliseconds = max(0, Int64((date.timeIntervalSince1970 * 1_000).rounded(.down)))
    let time = timePart(milliseconds: milliseconds, counter: 1, descending: descending)
    let random = entropy.split(separator: "_").last.map(String.init) ?? entropy
    let filtered = random.filter { $0.isLetter || $0.isNumber }
    let tail = String(filtered.suffix(randomLength))
    return prefix + time + tail.padding(toLength: randomLength, withPad: "0", startingAt: 0)
  }

  /// A client-made session ID: `ses_`, descending time so the newest sorts first.
  public static func newSessionID(
    at date: Date = Date(),
    entropy: String = UUID().uuidString.uppercased()
  ) -> String {
    id(prefix: "ses_", at: date, descending: true, entropy: entropy)
  }

  /// A client-made message ID: `msg_`, ascending time.
  public static func newMessageID(
    at date: Date = Date(),
    entropy: String = UUID().uuidString.uppercased()
  ) -> String {
    id(prefix: "msg_", at: date, descending: false, entropy: entropy)
  }
}
