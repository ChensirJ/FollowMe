import Foundation

@main enum VoiceGateTests {
 static func run(_ levels: [Float]) -> (activated: Int?, finished: Int?) {
  var gate = VoiceGate()
  var activated: Int?
  for (i, db) in levels.enumerated() {
   gate.tick(db)
   if activated == nil && gate.active { activated = i }
   if gate.finished { return (activated, i) }
  }
  return (activated, nil)
 }

 static func main() {
  // 1. Ambient -45 dB room noise, then speech at -20 dB, then back to -45 dB
  let roomNoise = Array(repeating: Float(-45), count: 8)
  let speech = Array(repeating: Float(-20), count: 16)
  let tailNoise = Array(repeating: Float(-45), count: 20)
  let r1 = run(roomNoise + speech + tailNoise)
  precondition(r1.activated != nil && r1.finished != nil, "Room noise + speech must finish: \(r1)")
  precondition((r1.finished! - (roomNoise.count + speech.count)) <= 12, "Should finish within ~0.6s after speech: \(r1)")

  // 2. Speech starts immediately on frame 1 at -20 dB, then drops to -45 dB ambient noise
  let r2 = run(speech + tailNoise)
  precondition(r2.activated != nil && r2.finished != nil, "Immediate speech + room noise must finish: \(r2)")

  // 3. Quiet studio (-80 dB) with weak speech (-40 dB)
  let r3 = run(Array(repeating: Float(-80), count: 6) + Array(repeating: Float(-40), count: 12) + Array(repeating: Float(-80), count: 15))
  precondition(r3.activated != nil && r3.finished != nil, "Weak speech in quiet room must finish: \(r3)")

  // 4. Steady -45 dB ambient noise only should never false-trigger
  let r4 = run(Array(repeating: Float(-45), count: 60))
  precondition(r4.activated == nil, "Steady room noise should not trigger: \(r4)")

  print("PASS VoiceGate 4/4", r1, r2, r3, r4)
 }
}
