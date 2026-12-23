import AppKit
extension Desk{
 func agent27()async{
  let zh=Language.chinese
  discover()
  let name="Calculator"
  let goal=zh ? "我需要做基础加减乘除计算":"I need to do basic arithmetic"
  do{
   let before=ws.frontmostApplication
   try await runGoal((zh ? "目标：":"Goal: ")+goal)
   print("preview",journey.pending?.names.first.flatMap{catalog[$0]}==catalog[name],before==ws.frontmostApplication)
   try await runGoal(zh ? "自主："+goal+"；只读应用名称":"Auto: "+goal+"; Read only: app name")
   let front=ws.frontmostApplication
   print("auto read",front?.bundleURL==catalog[name],status=="系统回读："+(front?.localizedName ?? "-"),Language.text(status))
  }catch{print("error",error.localizedDescription)}
  allowSearch=false
  do{
   try await runGoal(zh ? "联网搜索 abc":"Online search: abc")
   print("unexpected success");exit(1)
  }catch{print("offline guard",Language.text(error.localizedDescription))}
  exit(0)
 }
}
