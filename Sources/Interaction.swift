import AppKit

struct OptionPair {
 private var down:TimeInterval?
 private var last:TimeInterval?
 private var keyCount:UInt32=0
 mutating func update(code:UInt16,flags:NSEvent.ModifierFlags,time:TimeInterval,keys:UInt32)->Bool{
  let mods=flags.intersection([.option,.shift,.control,.command])
  guard code==58 || code==61 else{self=Self();return false}
  if mods == [.option]{
   if down != nil || keyCount != keys{last=nil}
   down=time;keyCount=keys;return false
  }
  defer{down=nil}
  guard mods.isEmpty,let d=down,time>=d,time-d<=0.32,keys==keyCount else{last=nil;return false}
  if let t=last,d>=t,time-t<=0.42{last=nil;return true}
  last=time;return false
 }
}
enum Interaction {
 static func count(_ type:CGEventType)->UInt32{
  CGEventSource.counterForEventType(.combinedSessionState,eventType:type)
 }
 static func clicks()->UInt32{count(.leftMouseDown) &+ count(.rightMouseDown) &+ count(.otherMouseDown)}
 static func placement(_ panel:CGRect,_ target:CGRect,_ safe:CGRect)->CGPoint?{
  let rect=target.insetBy(dx:-12,dy:-12)
  guard panel.intersects(rect) else{return nil}
  let area=safe.insetBy(dx:8,dy:8)
  let x=max(area.minX,min(panel.minX,area.maxX-panel.width))
  let y=max(area.minY,min(panel.minY,area.maxY-panel.height))
  let choices=[CGPoint(x:x,y:area.maxY-panel.height),CGPoint(x:x,y:area.minY),
    CGPoint(x:area.minX,y:y),CGPoint(x:area.maxX-panel.width,y:y),
    CGPoint(x:area.minX,y:area.minY),CGPoint(x:area.maxX-panel.width,y:area.maxY-panel.height),
    CGPoint(x:area.minX,y:area.maxY-panel.height),CGPoint(x:area.maxX-panel.width,y:area.minY)]
  return choices.first{let r=CGRect(origin:$0,size:panel.size);return area.contains(r) && !rect.intersects(r)}
 }
}
extension Desk {
 func avoid(_ axFrame:CGRect){
  guard let panel=capsule,let top=NSScreen.screens.first?.frame.maxY,let safe=panel.screen?.visibleFrame else{return}
  let target=CGRect(x:axFrame.minX,y:top-axFrame.maxY,width:axFrame.width,height:axFrame.height)
  if let point=Interaction.placement(panel.frame,target,safe){panel.setFrameOrigin(point)}
 }
 func observeClicks(){
  mouseWatch?.cancel()
  mouseWatch=Task{[weak self] in
   do{try await Task.sleep(nanoseconds:180000000)}catch{return}
   var start=Interaction.clicks()
   var buttons=NSEvent.pressedMouseButtons
   var hid=CGEventSource.counterForEventType(.hidSystemState,eventType:.leftMouseDown)
   while !Task.isCancelled{
    do{try await Task.sleep(nanoseconds:25000000)}catch{return}
    guard let d=self,d.busy else{return}
    let held=NSEvent.pressedMouseButtons
    let count=CGEventSource.counterForEventType(.hidSystemState,eventType:.leftMouseDown)
    if NSApp.modalWindow != nil{start=Interaction.clicks();buttons=held;hid=count;continue}
    if Interaction.clicks() != start || held & ~buttons != 0 || count != hid{
     d.takeover();return
    }
    buttons=held
   }
  }
 }
}
