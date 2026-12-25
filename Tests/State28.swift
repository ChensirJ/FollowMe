import AppKit
extension Desk{
 func state28()async{
  let root=URL(fileURLWithPath:CommandLine.arguments[1])
  let env=ProcessInfo.processInfo.environment
  discover()
  func log(_ s:String){print(s);fflush(stdout)}
  do{
   if env["NATIVE"]=="1"{
    for name in ["Clock","Activity Monitor","Font Book"]{
     let a=try await launch(name);target=a
     try await Task.sleep(nanoseconds:450000000)
     let ax=AXUIElementCreateApplication(a.processIdentifier)
     if let raw=attr(ax,"AXFocusedWindow"){
      let win=raw as! AXUIElement
      let choices=elements(win).filter{["AXRadioButton","AXTab","AXTextField","AXSearchField"].contains(read($0,"AXRole"))}
      let buttons=choices.filter{read($0,"AXRole")=="AXRadioButton"}
      if let initial=buttons.first(where:{attr($0,"AXValue") as? Int==1}),let other=buttons.first(where:{attr($0,"AXValue") as? Int==0}){
       for item in [other,initial]{
        let nameOnScreen=read(item,"AXDescription")
        guard !nameOnScreen.isEmpty else{continue}
        do{
         try await runGoal("点击"+nameOnScreen)
         log(name+" "+nameOnScreen+" selected="+String(attr(item,"AXValue") as? Int==1))
        }catch{log(name+" "+nameOnScreen+" error "+error.localizedDescription)}
       }
      }
     }
    }
   }
   guard let url=ws.urlForApplication(withBundleIdentifier:"com.google.Chrome") else{exit(2)}
   let file=root.appendingPathComponent("Tests/state28.html")
   for mode in (env["CASES"] ?? "noise,modal,after,delay,move,replace,fill").components(separatedBy:","){
    let dest=FileManager.default.temporaryDirectory.appendingPathComponent("FM28-"+UUID().uuidString+".html")
    let source=try String(contentsOf:file,encoding:.utf8).replacingOccurrences(of:"location.hash.slice(1)",with:"'"+mode+"'")
    try source.write(to:dest,atomically:true,encoding:.utf8)
    let a=try await ws.open([dest],withApplicationAt:url,configuration:NSWorkspace.OpenConfiguration())
    let ax=AXUIElementCreateApplication(a.processIdentifier)
    let prefix="FM28 "+mode+" "
    var win:AXUIElement?
    for _ in 0..<40{
     try await Task.sleep(nanoseconds:100000000)
     if a==ws.frontmostApplication,let f=attr(ax,"AXFocusedWindow"),read(f as! AXUIElement,"AXTitle").hasPrefix(prefix){win=(f as! AXUIElement);break}
    }
    guard let win else{log(mode+" NOT LOADED");break}
    if let root=contentRoot(win){for n in elements(root).prefix(2){if let r=frame(n){log("hit "+title(n)+" "+String(hitsTarget(ax,n,CGPoint(x:r.midX,y:r.midY))))}}}
    target=a
    let start=ProcessInfo.processInfo.systemUptime
    var success=false
    do{
     try await runGoal(["fill","replace"].contains(mode) ? "点击Code，然后输入“Delta”":"点击Proceed")
     success=true
    }catch{status=error.localizedDescription}
    let ms=Int((ProcessInfo.processInfo.systemUptime-start)*1000)
    try await Task.sleep(nanoseconds:250000000)
    let final=read(win,"AXTitle")
    let good=["fill","delay","move"].contains(mode)
    let ok=success==good && final.hasPrefix(prefix+(good ? "Passed":"Ready"))
    log("\(mode) \(ok) ms=\(ms) returned=\(success) \(final.hasPrefix(prefix) ? String(final.prefix(26)):"changed window") \(status)")
   }
  }catch{log("ERROR "+error.localizedDescription)}
  exit(0)
 }
}
