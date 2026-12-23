import AppKit
extension Desk{
 func liveCheck()async{
 let key="FollowMeTests."+UUID().uuidString
 let db=UserDefaults(suiteName:key)!
 journey.db=db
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
 try await webSteps("点击开始测试，然后点击测试内容输入框，输入“FollowMe 030”，然后点击检查结果，然后等待出现“通过”"+(i==3 ? "，然后打开 System Information，然后打开 Audio MIDI Setup，然后打开 ColorSync Utility":""))
 print("form",i,Int((now()-b)*1000),w.nodes.contains{$0.label=="通过" && $0.role=="StaticText"},status)
 print(w.snapshot)
 }

 print("cross",status,ws.frontmostApplication?.bundleIdentifier ?? "none",history.suffix(3))
 let before=history
 do{try await webSteps("等待出现“未达到的条件”，然后打开 Calculator");print("FAIL negative")}catch{print("negative",error.localizedDescription,history==before)}
 do{_=try await web("offline");print("FAIL offline")}catch{print("offline",error.localizedDescription)}
 let task=Task{try await self.webSteps("等待出现“未达到的条件”，然后打开 Calculator")}
 try await Task.sleep(nanoseconds:300000000);task.cancel()
 do{try await task.value;print("FAIL cancel")}catch{print("cancel",task.isCancelled,history==before)}
 try await runGoal("记为技能晨间")
 print("saved",Routine.read(db)["晨间"]?.names ?? [])
 try await runGoal("运行技能晨间")
 print("routine",status)
 try await runGoal("删除技能晨间")
 print("erased",Routine.read(db).isEmpty)
 try await runGoal("规划：先打开 System Information，然后打开 Audio MIDI Setup")
 print("plan",status,journey.model)
 if journey.pending?.names==["System Information","Audio MIDI Setup"]{
  try await runGoal("执行计划");print("executed",status)
  try await runGoal("返回原应用");print("restore",status)
 }
 let delayed=URL(fileURLWithPath:CommandLine.arguments[2]).deletingLastPathComponent().appendingPathComponent("async.html")
 try await w.load(delayed)
 try await webSteps("点击启动计时")
 let pending=Task{try await self.webSteps("等待出现“就绪”，然后点击下一步")}
 try await Task.sleep(nanoseconds:350000000)
 pending.cancel()
 _=try? await pending.value
 print("checkpoint",journey.checkpoint != nil)
 try await runGoal("继续任务")
 print("resumed",journey.checkpoint==nil,w.nodes.contains{$0.label=="完成"})
 }catch{print("FAIL",error.localizedDescription,w.snapshot)}
 db.removePersistentDomain(forName:key)
 await w.client.close()
 exit(0)
 }
}
