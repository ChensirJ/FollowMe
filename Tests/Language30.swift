import Foundation
@main enum LanguageTests{
 static func main(){
  for (raw,expected) in [("Open Calculator, then open Dictionary","打开 Calculator，然后打开 Dictionary"),("Auto: inspect fonts","自主：inspect fonts"),("Click search box then type \"A then B\" then click Go","点击搜索框，然后输入“A then B”，然后点击Go"),("上一個","上一個"),("打开计算器","打开计算器"),("RUN PLAN","执行计划"),("Clear session","清除本次记录"),("Web: click Start","网页：点击Start")]{
   precondition(Language.command(raw)==expected,raw)
  }
  print("8 passed",Language.chinese,Language.text("已核实结果页标题及相关链接"))
 }
}
