import AppKit
extension Desk{
 func liveCheck()async{
 let w=WebSession()
 let now={ProcessInfo.processInfo.systemUptime}
 do{
 let t=now()
 try await w.client.start(URL(fileURLWithPath:CommandLine.arguments[1]))
 webSession=w
 for i in 0..<4{
 let file=URL(fileURLWithPath:CommandLine.arguments[2])
 try await w.load(file)
 if i==0{print("startup",Int((now()-t)*1000))}
 let b=now()
 try await webSteps("点击开始测试，然后点击测试内容输入框，输入“FollowMe 030”，然后点击检查结果"+(i==3 ? "，然后打开 System Information，然后打开 Audio MIDI Setup，然后打开 ColorSync Utility":""))
 print("form",i,Int((now()-b)*1000),w.nodes.contains{$0.label=="通过" && $0.role=="StaticText"},status)
 print(w.snapshot)
 }

 print("cross",status,ws.frontmostApplication?.bundleIdentifier ?? "none",history.suffix(3))
 }catch{print("FAIL",error.localizedDescription,w.snapshot)}
 await w.client.close()
 exit(0)
 }
}
