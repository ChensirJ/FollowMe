import Foundation
@main struct Check {
 static func main(){
 for (label,frames) in [("silence",Array(repeating:Float(-85),count:80)),("fan",Array(repeating:-49,count:80)),("tap",[-80,-31,-80,-80]),("quiet",[-78,-78,-52,-50,-53,-55]+Array(repeating:-80,count:12))]{
 var g=VoiceGate()
 for x in frames{g.tick(x)}
 print(label,g.active,g.finished)
 }
 }
}
