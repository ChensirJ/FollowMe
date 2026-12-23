import AppKit
import CoreImage
extension Desk{
 func probe30()async{
  let now={ProcessInfo.processInfo.systemUptime}
  let f=Feed(),rect=CGRect(x:0,y:0,width:1120,height:680)
  let base=CIImage(color:.white).cropped(to:rect)
  do{
   for n in 0..<4{
    let t=now()
    for i in 0..<60{
     let patch=CIImage(color:.black).cropped(to:CGRect(x:100+(i%4)*22,y:80,width:60,height:44))
     f.q.sync{f.ingest(patch.composited(over:base))}
     if i%10==9{_=try await f.snapshot()}
    }
    print("frame",n,Int((now()-t)*1000),f.q.sync{f.revision})
   }
   if ProcessInfo.processInfo.environment["FRAMES_ONLY"] != nil{exit(0)}
   Capabilities.db=UserDefaults(suiteName:"fm-test-"+UUID().uuidString)!
   Capabilities.records=[:]
   discover()
   try await runGoal("依次打开 ColorSync Utility、Console 和 Print Center")
   try await runGoal("上一个应用")
   print("context",ws.frontmostApplication?.bundleURL?.deletingPathExtension().lastPathComponent=="Console")
   try await runGoal("上一个应用")
   print("context",ws.frontmostApplication?.bundleURL?.deletingPathExtension().lastPathComponent=="Print Center")
   try await runGoal("清除本次记录")
   do{try await runGoal("刚才那个");print("clear false")}catch{print("clear true")}
   for q in ["查看系统日志","管理打印队列","检查颜色配置文件"]{
    do{try await runGoal("自主："+q)}catch{print("miss",q,error.localizedDescription);continue}
    if q=="查看系统日志",ws.frontmostApplication?.bundleURL?.deletingPathExtension().lastPathComponent=="Console"{
     try await runGoal("记住选择")
     let start=now()
     try await runGoal("自主："+q)
     print("reuse",Int((now()-start)*1000),status)
    }
    print("auto",q,ws.frontmostApplication?.bundleURL?.deletingPathExtension().lastPathComponent ?? "-",status)
   }
  }catch{print("STOP",error.localizedDescription)}
  exit(0)
 }
}
