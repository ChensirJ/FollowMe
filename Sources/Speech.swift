import Foundation

enum SpeechCommand {
 static func parse(_ raw: String) -> String? {
  var s = raw.trimmingCharacters(in: .whitespacesAndNewlines)
  for p in ["不对，改成", "不对，", "改成", "改为", "换成", "改一下"] where s.hasPrefix(p) {
   s = String(s.dropFirst(p.count)).trimmingCharacters(in: CharacterSet(charactersIn: " ，,"))
  }
  let stripped = s.trimmingCharacters(in: CharacterSet(charactersIn: " \t\n\r。.,，!！?？;；"))
  guard stripped.count >= 2 else { return nil }
  if s.hasPrefix("网页，") { s = "网页：" + s.dropFirst(3) }
  return s
 }
}
