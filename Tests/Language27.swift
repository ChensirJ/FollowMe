import Foundation
@main enum Cases27{
 static func main(){
  let pairs=[
   ("Page search: Mac keyboard shortcuts; Button: 百度一下","页面搜索：Mac keyboard shortcuts；按钮：百度一下"),
   ("Page search: query","页面搜索："),
   ("Web: Achieve: Ready; Code=Delta; Allow: Verify, Expand","网页：达成：Ready；Code=Delta；允许：Verify、Expand"),
   ("Web: Achieve: yes; Code=\"a;b=c\"; Allow: Go","网页：达成：yes；Code=a;b=c；允许：Go"),
   ("Web: Achieve: ok; Bad","网页：达成："),
   ("Plan: Open in order: Clock, Chess","规划：依次打开 Clock、Chess"),
   ("Auto: system logs; read only: window title","自主：system logs；只读窗口标题"),
   ("Auto: clocks; read only: current app","自主：clocks；只读应用名称"),
   ("Auto: clocks; click Reset","自主：clocks；click Reset"),
   ("Learn app: Chess","学习应用：Chess"),("Read only: What is visible?","只读What is visible?"),
   ("Save skill: Morning","记为技能Morning"),("run skill: Morning","运行技能Morning"),("DELETE SKILL: Morning","删除技能Morning"),
   ("Task history","任务记录"),("Open offline page, then click Go","打开离线网页，点击Go"),
   ("Research: Chess","查资料Chess"),("Online search: Clock","联网搜索Clock"),("Auto search: Chess","自主搜索Chess"),
   ("Click search box then type \"Go then stop\" then click 搜索","点击搜索框，然后输入“Go then stop”，然后点击搜索"),
   ("Scroll down","向下滚动"),("App name","只读应用名称"),("Switch to Clock","打开 Clock"),("Open in order: Clock, Calculator","依次打开 Clock、Calculator")]
  for (english,expected) in pairs{
   guard Language.command(english)==expected,Language.command(expected)==expected else{print("FAIL",english,Language.command(english),Language.command(expected));exit(1)}
  }
  print("PASS",pairs.count,Language.chinese)
 }
}
