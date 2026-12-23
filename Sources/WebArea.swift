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

extension Desk{
 // Search verification is separate from the 72 actionable-control budget.
 // Skip the browser toolbar and tabs. Read full labels only inside page content.
 func resultLinks(_ win:AXUIElement,_ query:String)->Int{
  let q=Locator.norm(query)
  let terms=q.split(separator:" ").map(String.init).filter{$0.count>=4}
  let tokens=q.allSatisfy{$0.isASCII} ? (terms.isEmpty ? [q]:terms):[String(q.suffix(3))]
  guard !q.isEmpty else{return 0}
  var stack=[(win,false)],visited=0,found=0
  while let (node,inside)=stack.popLast(),visited<1100,found<10{
   if Task.isCancelled{break}
   visited+=1
   let role=read(node,"AXRole")
   if ["AXToolbar","AXTabGroup","AXMenuBar","AXTextField","AXTextArea"].contains(role){continue}
   let content=inside || role=="AXWebArea"
   if content && role=="AXLink"{
    let caption=Locator.norm(read(node,"AXTitle")+" "+read(node,"AXDescription"))
    if tokens.contains(where:caption.contains){found+=1}
    continue
   }
   if let children=attr(node,"AXChildren") as? [AXUIElement]{
    stack.append(contentsOf:children.prefix(150).reversed().map{($0,content)})
   }
  }
  return found
 }
}
