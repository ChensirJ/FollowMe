import AppKit

// Unordered user grants, not a recorded macro. Never infer a new grant from DOM text.
struct Outcome {
 let expected:String,field:String,value:String,buttons:[String]
 init(_ request:String)throws{
  let p=request.dropFirst(3).components(separatedBy:"；")
  guard p.count==3,p[2].hasPrefix("允许：") else{throw problem("格式：达成：结果；字段=值；允许：按钮甲、按钮乙")}
  let pair=p[1].split(separator:"=",maxSplits:1)
  let grants=p[2].dropFirst(3).components(separatedBy:"、")
  guard pair.count==2,!p[0].isEmpty,(1...8).contains(grants.count),
        Set(grants.map(Locator.norm)).count==grants.count,
        !request.contains("\""),!request.contains("\\"),!request.contains(where:{$0.isNewline}),
        !grants.contains(where:{Locator.norm($0).isEmpty || Locator.sensitive($0)}),
        !Locator.sensitive(String(pair[0])) else{throw problem("目标含歧义或敏感操作")}
  expected=p[0];field=String(pair[0]);value=String(pair[1]);buttons=grants
 }
}

extension Desk{
 func achieve(_ request:String,_ w:WebSession)async throws{
  let goal=try Outcome(request)
  let scope=Capabilities.hash("web3|"+w.url)
  let route=Capabilities.hash(goal.expected+"|"+goal.field+"|"+goal.buttons.sorted().joined(separator:"|"))
  var used=Set<String>(),filled=false,waits=0
  var resultWasAbsent=false
  var trail=[(String,String)]()
  let until=ProcessInfo.processInfo.systemUptime+12
  while ProcessInfo.processInfo.systemUptime<until {
   try Task.checkCancellation()
   guard webSession===w,Capabilities.hash("web3|"+w.url)==scope else{throw fail("会话已变化")}
   try await w.refresh()
   let nodes=w.nodes
   let visible=nodes.contains(where:{["StaticText","status","heading"].contains($0.role) && $0.label==goal.expected})
   if !visible{resultWasAbsent=true}
   guard resultWasAbsent else{throw fail("结果已存在，无法核实本次操作")}
   if filled && visible{
    for (state,label) in trail{Capabilities.learn(scope,state,label)}
    status="网页已核实："+goal.expected;return
   }
   let fields=nodes.filter{["textbox","searchbox"].contains($0.role) && $0.label==goal.field}
   guard fields.count<=1 else{throw fail("同名字段，未输入")}
   if let f=fields.first,!f.line.contains(" disabled"){
    if f.line.contains("value=\""+goal.value+"\""){filled=true}
    else if !filled && !f.line.contains("value=\""){
     status="定位 · "+goal.field
     _=try await w.act("click",goal.field)
     _=try await w.act("type",goal.value)
     filled=true;waits=0;continue
    }else{throw fail("字段内容冲突，不覆盖或重填")}
   }
   let candidates=nodes.filter{$0.role=="button" && goal.buttons.contains($0.label) && !used.contains($0.label) && !$0.line.contains(" disabled")}
   guard Set(candidates.map{$0.label}).count==candidates.count else{throw fail("同名按钮，已停止")}
   let state=route+String(filled)+Capabilities.hash(used.sorted().joined(separator:"|"))
   let known=candidates.filter{Capabilities.known(scope,state,$0.label)}
   if let n=(known.count==1 ? known:candidates).first{
    guard candidates.count==1 || known.count==1 else{throw fail("多条路径可用，请缩小允许范围")}
    status=(known.isEmpty ? "规划 · ":"复核经验 · ")+n.label
    guard nodes.filter({Locator.norm($0.label)==Locator.norm(n.label) && ["button","textbox","searchbox","tab","checkbox","radio"].contains($0.role)}).count==1 else{throw fail("控件不唯一")}
    _=try await w.act("click",n.label)
    used.insert(n.label);trail.append((state,n.label));waits=0
   }else{
    waits+=1;status="等待画面更新 · "+String(waits)
    try await Task.sleep(nanoseconds:UInt64(min(waits,5)*40000000))
   }
  }
  throw fail("未核实目标，不重复提交")
 }
}

extension Desk{
 // Read-only, bounded sampling; no raw observations in UserDefaults.
 func observeChanges()async throws{
  guard let a=target,a.processIdentifier != getpid(),AXIsProcessTrusted(),CGPreflightScreenCaptureAccess() else{throw fail("请检查授权和前台应用")}
  a.activate(options:[])
  guard try await verifyFront(a) else{throw fail("未核实前台")}
  let ax=AXUIElementCreateApplication(a.processIdentifier)
  guard let raw=attr(ax,"AXFocusedWindow") else{throw fail("没有可读窗口")}
  let win=raw as! AXUIElement
  guard let box=frame(win) else{throw fail("无窗口范围")}
  let feed=Feed();defer{feed.close()}
  try await connect(feed,a.processIdentifier,box)
  let end=ProcessInfo.processInfo.systemUptime+5
  var last=0,regions=0,full=0,words=[Word]()
  while ProcessInfo.processInfo.systemUptime<end{
   try Task.checkCancellation()
   guard same(a,ax,win,box) else{throw fail("目标已改变")}
   if last==0 || feed.q.sync(execute:{feed.revision != last}){
    let (pic,rev)=try await feed.snapshot()
    let roi=feed.q.sync{feed.delta(since:last,through:rev)}
    let partial=last>0 && !roi.isNull && roi.width*roi.height<0.42 && (regions+full)%5 != 0
    let found=await Desk.inspect(pic,accurate:false,region:partial ? roi:nil)
    if partial{
     words.removeAll{roi.contains(CGPoint(x:$0.point.x,y:1-$0.point.y))}
     regions+=1
    }else{words=[];full+=1}
    words+=found;last=rev
    status="观察中 · "+String(words.count)+" 个文字片段"
   }
   try await Task.sleep(nanoseconds:80000000)
  }
  status="画面 "+String(last)+" · 全图 "+String(full)+" · 局部 "+String(regions)
 }
}
