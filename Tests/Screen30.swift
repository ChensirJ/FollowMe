import AppKit
import CoreImage
extension Desk{
 func screen30()async{
  do{
   let f=Feed()
   let base=CIImage(color:.white).cropped(to:CGRect(x:0,y:0,width:960,height:540))
   f.q.sync{
    f.ingest(base)
    for x in [120,240]{
     let patch=CIImage(color:.black).cropped(to:CGRect(x:x,y:60,width:70,height:60))
     f.ingest(patch.composited(over:base))
    }
    print("damage",f.damage,"pixels",Array(f.pixels.prefix(8)))
    let box=f.delta(since:1,through:3)
    print("partial",box.width*box.height<0.42)
    print("region",box,"covers",box.contains(CGPoint(x:0.15,y:0.16)) && box.contains(CGPoint(x:0.28,y:0.16)))
    print("reject stale",f.delta(since:1,through:2).isNull)
   }
   print("AX",AXIsProcessTrusted(),"Screen",CGPreflightScreenCaptureAccess())
   discover()
   if ProcessInfo.processInfo.environment["LIVE_SCREEN"]=="1"{
    if let browser=ws.urlForApplication(withBundleIdentifier:"com.google.Chrome"){
     let file=URL(fileURLWithPath:CommandLine.arguments[1]).appendingPathComponent("Tests/motion30.html")
     let a=try await ws.open([file],withApplicationAt:browser,configuration:NSWorkspace.OpenConfiguration())
     let ax=AXUIElementCreateApplication(a.processIdentifier)
     try await Task.sleep(nanoseconds:1000000000)
     guard let raw=attr(ax,"AXFocusedWindow"),read(raw as! AXUIElement,"AXTitle").contains("FollowMe motion check") else{throw fail("test not active")}
     target=a
    }
    try await observeChanges()
    print("live",status)
   }
  }catch{print("ERROR",error.localizedDescription)}
  exit(0)
 }
}
