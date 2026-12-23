import AppKit
extension Desk{
 func compare30()async{
  let root=URL(fileURLWithPath:CommandLine.arguments[1])
  let w=WebSession()
  let names=["ColorSync Utility","Console","Print Center"]
  let now={ProcessInfo.processInfo.systemUptime}
  func record(_ key:String,_ n:Int,_ t:Double,_ ok:Bool,_ message:String){
   print(key,n,Int((now()-t)*1000),ok,message,separator:"\t");fflush(stdout)
  }
  do{
   discover()
   let t=now()
   try await w.client.start(root.appendingPathComponent("FollowMe.app/Contents/Resources/Runtime"))
   webSession=w
   for i in 0..<4{
    try await w.load(root.appendingPathComponent("Tests/chrome.html"))
    if i==0{record("cold",i,t,true,"")}
    let start=now()
    do{
     try await webSteps("点击开始测试，然后点击测试内容输入框，输入“FollowMe 030”，然后点击检查结果，然后等待出现“通过”")
     record("form",i,start,w.nodes.contains{$0.role=="StaticText" && $0.label=="通过"},status)
    }catch{record("form",i,start,false,error.localizedDescription)}
   }
   for i in 0..<3{
    try await w.load(root.appendingPathComponent("Tests/flex30.html"))
    let b=now()
    do{
     try await runGoal("网页：达成：就绪；代号=Delta；允许：核对、展开")
     record("flex",i,b,w.nodes.contains{$0.role=="StaticText" && $0.label=="就绪"},status)
    }catch{record("flex",i,b,false,error.localizedDescription)}
   }
   if ProcessInfo.processInfo.environment["MORE_CASES"]=="1"{
    for file in ["alternate30","ambiguous30","stale30"]{
     try await w.load(root.appendingPathComponent("Tests/"+file+".html"))
     let initial=w.nodes.filter{$0.role=="button"}.count
     let b=now()
     do{
      try await runGoal("网页：达成：就绪；代号=Delta；允许：核对、展开")
      record(file,0,b,file=="alternate30" && w.nodes.contains{$0.role=="StaticText" && $0.label=="就绪"},status)
     }catch{
      try await w.refresh()
      record(file,0,b,file != "alternate30" && initial==w.nodes.filter{$0.role=="button"}.count,error.localizedDescription)
     }
    }
   }
   for i in 0..<3{
    try await w.load(root.appendingPathComponent("Tests/delay21.html"))
    let start=now()
    do{
     try await webSteps("点击检查状态，然后等待出现“完成”")
     record("delay",i,start,w.nodes.contains{$0.role=="StaticText" && $0.label=="完成"},status)
    }catch{record("delay",i,start,false,error.localizedDescription)}
   }
   for i in 0..<4{
    let b=now()
    do{
     let r=try await prepared("依次打开 ColorSync Utility、Console 和 Print Center")
     record("plan",i,b,r.names==names,r.names.joined(separator:","))
    }catch{record("plan",i,b,false,error.localizedDescription)}
    for name in names{
     let start=now()
     do{
      try await runGoal("打开 "+name)
      let f=ws.frontmostApplication
      record("app",i,start,f?.bundleURL?.deletingPathExtension().lastPathComponent==name,name)
     }catch{record("app",i,start,false,error.localizedDescription)}
    }
   }
   let start=now()
   try await w.load(root.appendingPathComponent("Tests/chrome.html"))
   try await webSteps("点击开始测试，然后点击测试内容输入框，输入“FollowMe 030”，然后点击检查结果，然后等待出现“通过”，然后打开 "+names.joined(separator:"，然后打开 "))
   record("chain",0,start,w.nodes.contains{$0.label=="通过"} && journey.last?.names==names && ws.frontmostApplication?.bundleURL?.deletingPathExtension().lastPathComponent==names.last,status)
  }catch{print("FAIL",error.localizedDescription)}
  await w.client.close();exit(0)
 }
}
