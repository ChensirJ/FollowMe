import AppKit
extension Desk{
 // Only consider controls in page content, never browser chrome or the address bar.
 func document(_ element:AXUIElement)->AXUIElement?{
  var node=element
  for _ in 0..<40{
   let r=read(node,"AXRole")
   if r=="AXWebArea"{return node}
   guard !["AXWindow","AXToolbar","AXApplication"].contains(r),let p=attr(node,"AXParent") else{return nil}
   node=p as! AXUIElement
  }
  return nil
 }
 func pageField(_ nodes:[AXUIElement],_ next:[String],_ box:CGRect)->Int?{
  guard let step=next.first,step.hasPrefix("输入“"),next.count>=2,let label=Locator.target(next[1]),!Locator.sensitive(label) else{return nil}
  let actions=nodes.filter{read($0,"AXRole")=="AXButton" && Locator.norm(read($0,"AXTitle"))==label}
  guard actions.count==1,let button=actions.first,let page=document(button),let b=frame(button),box.contains(b) else{return nil}
  let fields=nodes.indices.filter{i in
   let n=nodes[i]
   guard ["AXTextField","AXSearchField","AXTextArea"].contains(read(n,"AXRole")),
         read(n,"AXSubrole") != "AXSecureTextField",!Locator.sensitive(title(n)),
         let r=frame(n),r.width>60,r.height>10,box.contains(r),
         r.insetBy(dx:-160,dy:-100).intersects(b),
         let root=document(n),CFEqual(root,page) else{return false}
   return true
  }
  guard fields.count==1,let i=fields.first,attr(nodes[i],"AXValue") as? String=="" else{return nil}
  return i
 }
}
