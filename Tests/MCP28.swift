import AppKit
extension Desk{
 func mcp28()async{
  let base=URL(fileURLWithPath:CommandLine.arguments[1])
  let w=WebSession()
  do{
   try await w.client.start(base.appendingPathComponent("FollowMe.app/Contents/Resources/Runtime"));webSession=w
   for mode in ["modal","after","noise","move","delay","replace","fill"]{
    let dest=FileManager.default.temporaryDirectory.appendingPathComponent("FM28-"+UUID().uuidString+".html")
    let html=try String(contentsOf:base.appendingPathComponent("Tests/state28.html"),encoding:.utf8).replacingOccurrences(of:"location.hash.slice(1)",with:"'"+mode+"'")
    try html.write(to:dest,atomically:true,encoding:.utf8)
    do{
     try await w.load(dest)
     let one=w.nodes.map{$0.id};try await w.refresh()
     print("stable",one==w.nodes.map{$0.id},w.nodes.map{$0.role})
     try await webSteps(["fill","replace"].contains(mode) ? "点击Code，然后输入“Delta”":"点击Proceed")
     print(mode,"OK",status)
    }catch{print(mode,"STOP",error.localizedDescription.prefix(85))}
    try? await w.refresh()
    print("result",w.snapshot.contains(mode+" Passed"),"wrong",w.snapshot.contains(mode+" Wrong"),"dialog",w.snapshot.contains("dialog"))
    fflush(stdout)
   }
   for file in ["chrome.html","flex27.html","delay21.html"]{
    do{
     try await w.load(base.appendingPathComponent("Tests/"+file))
     switch file{
     case "chrome.html":try await webSteps("点击开始测试，然后点击测试内容输入框，输入“FollowMe 030”，然后点击检查结果，然后等待出现“通过”")
     case "flex27.html":try await webSteps("达成：Ready；Code=Delta；允许：Verify、Expand")
     default:try await webSteps("点击检查状态，然后等待出现“完成”")
     }
     print(file,status)
    }catch{print(file,"ERROR",error.localizedDescription)}
   }
  }catch{print("ERROR",error.localizedDescription)}
  await w.client.close();exit(0)
 }
}
