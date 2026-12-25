import Foundation

@main enum Cases28 {
 static func main() {
  let pairs: [(String, String)] = [
   ("目标窗口已变化", "Window changed · Stopped"),
   ("页面加载中，已暂停", "Page still loading · Paused"),
   ("弹窗阻挡，已停止", "Dialog detected · Stopped"),
   ("遇到对话框或特殊窗口，已停止", "Dialog or special window · Stopped"),
   ("操作前目标已改变", "Target changed before action"),
   ("输入目标已变化", "Input target changed"),
   ("未检测到滚动变化", "No scrolling detected"),
   ("前台身份变化，已停止", "App identity changed · Stopped")
  ]
  for (zh, en) in pairs {
   let actual = Language.text(zh)
   let expected = Language.chinese ? zh : en
   guard actual == expected else {
    fputs("FAIL \(zh): got '\(actual)', expected '\(expected)'\n", stderr)
    exit(1)
   }
  }
  print("PASS", pairs.count, Language.chinese)
 }
}
