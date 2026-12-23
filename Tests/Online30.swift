import AppKit
extension Desk{
 func online30()async{
  do{
   guard ProcessInfo.processInfo.environment["BAIDU_TEST"]=="1",let url=ws.urlForApplication(withBundleIdentifier:"com.google.Chrome") else{exit(2)}
   let a=try await ws.open([URL(string:"https://www.baidu.com/")!],withApplicationAt:url,configuration:NSWorkspace.OpenConfiguration())
   try await Task.sleep(nanoseconds:1800000000)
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
    if buttons.isEmpty || !field.contains(where:{read($0,"AXValue").isEmpty && document($0) != nil}){continue}
    let query=Language.chinese ? "苹果电脑截图快捷键":"Mac keyboard shortcuts"
    let start=ProcessInfo.processInfo.systemUptime
    try await runGoal(Language.chinese ? "页面搜索："+query+"；按钮：百度一下":"Page search: "+query+"; Button: 百度一下")
    print("drive",Language.text(status),Int((ProcessInfo.processInfo.systemUptime-start)*1000))
    for _ in 0..<40{
     try await Task.sleep(nanoseconds:250000000)
     guard ws.frontmostApplication==a,let now=attr(ax,"AXFocusedWindow"),CFEqual(now,win) else{break}
     if Locator.norm(read(win,"AXTitle")).contains(Locator.norm(query)) && read(win,"AXTitle").contains("百度"){
      let count=resultLinks(win,query);if count>0{print("result title true",count);exit(0)}
     }
    }
    print("result unverified");exit(1)
   }
   print("no verified homepage")
  }catch{
   print("error",Language.text(error.localizedDescription))
   if let a=target,let raw=attr(AXUIElementCreateApplication(a.processIdentifier),"AXFocusedWindow"){
    let win=raw as! AXUIElement
    let t=read(win,"AXTitle")
    if t.contains("百度"){
     print("title",t.prefix(60))
     if let area=elements(win).compactMap({document($0)}).first{
      print("path",(attr(area,"AXURL") as? URL)?.path ?? "-")
     }
    }
   }
  }
  exit(1)
 }
}
