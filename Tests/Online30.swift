import AppKit
extension Desk{
 func online30()async{
  do{
   guard ProcessInfo.processInfo.environment["BAIDU_TEST"]=="1",let url=ws.urlForApplication(withBundleIdentifier:"com.google.Chrome") else{exit(2)}
   let a:NSRunningApplication
   if let existing=ws.runningApplications.first(where:{$0.bundleURL==url}),let win=attr(AXUIElementCreateApplication(existing.processIdentifier),"AXFocusedWindow"),read(win as! AXUIElement,"AXTitle").hasPrefix("百度一下"){
    existing.activate(options:[]);a=existing
   }else{a=try await ws.open([URL(string:"https://www.baidu.com/")!],withApplicationAt:url,configuration:NSWorkspace.OpenConfiguration())}
   target=a
   let ax=AXUIElementCreateApplication(a.processIdentifier)
   for _ in 0..<60{
    try await Task.sleep(nanoseconds:200000000)
    guard ws.frontmostApplication==a,let raw=attr(ax,"AXFocusedWindow") else{continue}
    let win=raw as! AXUIElement
    guard read(win,"AXTitle").contains("百度") else{continue}
    let nodes=elements(win)
    let field=nodes.filter{["AXTextField","AXTextArea","AXComboBox"].contains(read($0,"AXRole"))}
    let buttons=nodes.filter{title($0).contains("百度一下") && read($0,"AXRole")=="AXButton"}
    print("page",nodes.count,"fields",field.count,"button",buttons.count)
    if buttons.isEmpty{continue}
    let start=ProcessInfo.processInfo.systemUptime
    try await runGoal("点击搜索框，然后输入“苹果电脑截图快捷键”，然后点击百度一下")
    print("drive",status,Int((ProcessInfo.processInfo.systemUptime-start)*1000))
    for _ in 0..<40{
     try await Task.sleep(nanoseconds:250000000)
     guard ws.frontmostApplication==a,let now=attr(ax,"AXFocusedWindow"),CFEqual(now,win) else{break}
     if read(win,"AXTitle").contains("苹果电脑截图快捷键") && read(win,"AXTitle").contains("百度"){
      let count=elements(win).filter{read($0,"AXRole")=="AXLink" && title($0).contains("快捷键")}.count;if count>0{print("result title true",count);exit(0)}
     }
    }
    print("result unverified");exit(1)
   }
   print("no verified homepage")
  }catch{print("error",error.localizedDescription,status,history.map{$0.prefix(5)})}
  exit(1)
 }
}
