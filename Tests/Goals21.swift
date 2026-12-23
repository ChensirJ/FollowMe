import AppKit
extension Desk{
 func goals21() async{
  discover()
  for purpose in ["我想管理电脑里的字体","找一个能查看 CPU 和内存使用情况的工具","想知道屏幕上某个像素的颜色值"]{
   do{
    let before=ws.frontmostApplication
    try await runGoal("目标："+purpose)
    print(purpose,status,"previewOnly",before==ws.frontmostApplication)
   }catch{print("ERROR",error.localizedDescription)}
  }
  exit(0)
 }
}
