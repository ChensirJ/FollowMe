import AppKit

extension Desk {
 // Never use a frame number as proof that a target is still actionable.
 func checkScene(_ a:NSRunningApplication,_ ax:AXUIElement,_ win:AXUIElement,_ box:CGRect)throws{
  try Task.checkCancellation()
  guard same(a,ax,win,box),read(win,"AXSubrole")=="AXStandardWindow",
        attr(win,"AXModal") as? Bool != true,
        (attr(win,"AXSheets") as? [AXUIElement] ?? []).isEmpty else{throw fail("遇到对话框或特殊窗口，已停止")}
  var todo=[win],left=550
  while let item=todo.popLast(),left>0{
   left-=1
   let r=read(item,"AXRole")
   if ["AXSheet","AXDialog","AXPopover","AXAlert"].contains(r) || (r=="AXGroup" && ["AXApplicationDialog","AXApplicationAlertDialog","AXDialog","AXSystemDialog"].contains(read(item,"AXSubrole"))){
    throw fail("遇到对话框或特殊窗口，已停止")
   }
   if r=="AXWebArea" && (attr(item,"AXBusy") as? Bool==true || attr(item,"AXLoaded") as? Bool==false){throw fail("页面加载中，已暂停")}
   if ["AXStaticText","AXLink","AXImage","AXRow","AXMenuBar","AXToolbar","AXButton"].contains(r){continue}
   if let children=attr(item,"AXChildren") as? [AXUIElement]{todo.append(contentsOf:children.prefix(100).reversed())}
  }
 }
 func readyScene(_ a:NSRunningApplication,_ ax:AXUIElement,_ win:AXUIElement,_ box:CGRect)async throws{
  for i in 0...12{
   do{try checkScene(a,ax,win,box);return}
   catch where error.localizedDescription=="页面加载中，已暂停" && i<12{
    try await Task.sleep(nanoseconds:150000000)
   }
  }
 }
 func confirmTarget(_ a:NSRunningApplication,_ ax:AXUIElement,_ win:AXUIElement,_ box:CGRect,_ n:AXUIElement,_ label:String,_ rect:CGRect)async throws->Bool{
  guard !rect.isEmpty,box.intersects(rect) else{return false}
  let doc=document(n)
  let url=doc.flatMap{attr($0,"AXURL") as? URL}
  for pass in 0...1{
   if pass==1{try await Task.sleep(nanoseconds:70000000);try checkScene(a,ax,win,box)}
   guard same(a,ax,win,box),frame(n)==rect,title(n)==label,
         attr(n,"AXEnabled") as? Bool != false,attr(n,"AXHidden") as? Bool != true,
         read(n,"AXSubrole") != "AXSecureTextField" else{return false}
   if let doc{
    guard let now=document(n),CFEqual(now,doc),attr(now,"AXURL") as? URL==url,
          attr(now,"AXBusy") as? Bool != true,attr(now,"AXLoaded") as? Bool != false else{return false}
   }
  }
  return true
 }
 func scrollStamp(_ win:AXUIElement)->[String]{
  var todo=[win],values=[String](),left=350
  while let n=todo.popLast(),left>0{
   left-=1
   let role=read(n,"AXRole")
   if role=="AXScrollBar",let v=attr(n,"AXValue") as? NSNumber{values.append(v.stringValue)}
   if ["AXStaticText","AXRow","AXLink"].contains(role){continue}
   if let children=attr(n,"AXChildren") as? [AXUIElement]{todo.append(contentsOf:children.prefix(80).reversed())}
  }
  return values
 }
}

extension Desk {
 func contentRoot(_ win:AXUIElement)->AXUIElement?{
  var todo=[win],limit=450
  while let n=todo.popLast(),limit>0{
   limit-=1
   let r=read(n,"AXRole")
   if r=="AXWebArea"{return n}
   if ["AXToolbar","AXRow","AXTable","AXOutline","AXStaticText","AXButton","AXTabGroup","AXRadioButton","AXImage"].contains(r){continue}
   if let kids=attr(n,"AXChildren") as? [AXUIElement]{todo.append(contentsOf:kids.prefix(120).reversed())}
  }
  return nil
 }
 func safeFront(_ app:NSRunningApplication)async throws{
  try Task.checkCancellation()
  guard ws.frontmostApplication==app else{throw fail("前台已改变")}
  try await Task.sleep(nanoseconds:35000000)
  guard ws.frontmostApplication==app,!app.isTerminated else{throw fail("前台已改变")}
 }
}

extension Desk{
 func hitsTarget(_ ax:AXUIElement,_ n:AXUIElement,_ p:CGPoint)->Bool{
  var raw:AXUIElement?
  guard AXUIElementCopyElementAtPosition(ax,Float(p.x),Float(p.y),&raw) == .success,var hit=raw else{return false}
  for _ in 0..<6{
   if CFEqual(hit,n){return true}
   guard let parent=attr(hit,"AXParent"),CFGetTypeID(parent as CFTypeRef)==AXUIElementGetTypeID() else{break}
   hit=parent as! AXUIElement
  }
  return false
 }
}
