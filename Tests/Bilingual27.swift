import AppKit
extension Desk{
 func bilingual27()async{
  let zh=Language.chinese
  let root=URL(fileURLWithPath:CommandLine.arguments[1])
  let db=UserDefaults(suiteName:"FollowMeTests-"+UUID().uuidString)!
  journey.db=db;Capabilities.db=db;Capabilities.records=[:]
  discover()
  func run(_ cn:String,_ en:String)async throws{
   try await runGoal(zh ? cn:en)
  }
  let names=["Clock","Chess","Calculator"]
  func front()->String{ws.frontmostApplication?.bundleURL?.deletingPathExtension().lastPathComponent ?? "-"}
  print("locale",zh ? "zh":"en")
  for (i,name) in names.enumerated(){
   let local=["时钟","国际象棋","计算器"][i]
   do{
    try await run("学习应用："+local,"Learn app: "+name)
    print("learn",name,front()==name,Language.text(status))
   }catch{print("learn error",name,error.localizedDescription)}
   do{
    try await run("打开 "+local,"Open "+name)
    target=ws.frontmostApplication
    try await run("只读应用名称","Read only: app name")
    let ok=front()==name && status=="系统回读："+(target?.localizedName ?? "-")
    print("read",name,ok,Language.text(status))
   }catch{print("read error",name,error.localizedDescription)}
  }
  do{
   try await run("规划：依次打开 时钟、国际象棋、计算器","Plan: open in order: Clock, Chess, Calculator")
   print("plan",journey.pending?.paths==names.compactMap{catalog[$0]?.resolvingSymlinksInPath().path})
   try await run("执行计划","Run plan")
   print("execute",journey.last?.paths==names.compactMap{catalog[$0]?.resolvingSymlinksInPath().path} && front()==names.last)
   try await run("记为技能Demo27","Save skill: Demo27")
   try await run("上一个应用","Previous app")
   print("context",front()=="Chess")
   try await run("运行技能Demo27","Run skill: Demo27")
   print("skill",front()==names.last && journey.last?.paths==names.compactMap{catalog[$0]?.resolvingSymlinksInPath().path})
   try await run("删除技能Demo27","Delete skill: Demo27")
   print("delete",Routine.read(db).isEmpty)
   try await run("本地搜索 Clock","Local search: Clock")
   print("local",status.contains("Clock"))
  }catch{print("error",error.localizedDescription)}
  let w=WebSession()
  do{
   try await w.client.start(root.appendingPathComponent("FollowMe.app/Contents/Resources/Runtime"))
   webSession=w
   try await w.load(root.appendingPathComponent(zh ? "Tests/flex30.html":"Tests/flex27.html"))
   try await run("网页：达成：就绪；代号=Delta；允许：核对、展开","Web: Achieve: Ready; Code=Delta; Allow: Verify, Expand")
   print("achieve",w.nodes.contains{$0.role=="StaticText" && $0.label==(zh ? "就绪":"Ready")},Language.text(status))
   try await w.load(root.appendingPathComponent("Tests/chrome.html"))
   try await run("网页：点击开始测试，然后点击测试内容输入框，输入“FollowMe 030”，然后点击检查结果，然后等待出现“通过”","Web: click 开始测试 then click 测试内容输入框 then type \"FollowMe 030\" then click 检查结果 then wait for 通过")
   print("web chain",w.nodes.contains{$0.role=="StaticText" && $0.label=="通过"})
  }catch{print("web error",error.localizedDescription)}
  await w.client.close();fflush(stdout)
  if ProcessInfo.processInfo.environment["BAIDU_TEST"]=="1"{webSession=nil;await online30()}
  exit(0)
 }
}
