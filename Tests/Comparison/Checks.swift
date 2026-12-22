import AppKit
@main struct Checks{
 static func main(){
  let left=CGRect(x:0,y:0,width:0.45,height:1),right=CGRect(x:0.55,y:0,width:0.45,height:1)
  let words=[Word(text:"Details",point:CGPoint(x:0.2,y:0.5))]
  let q="点击Details"
  func test(_ name:String,_ result:Bool){print(name,result); if !result{exit(1)}}
  test("chain",Locator.clauses("点击甲，然后点击乙输入框，输入“abc，def”，然后点击丙")==["点击甲","点击乙输入框","输入“abc，def”","点击丙"])
  test("cross",Locator.clauses("打开 A，然后打开 B，点击 C")==["打开 A","打开 B","点击 C"])
  test("conditional",Locator.clauses("如果成功，点击乙").count==1)
  test("read-chain",Locator.clauses("只读，点击乙").count==1)
  test("quotes",Locator.clauses("点击甲，输入“半句，点击乙").count==1)
  test("label-not-verb",!Locator.readOnly("点击描述文件急救") && Locator.exact("点击描述文件急救",[["描述文件急救"]],[left],[])==0)
  test("read-only-verb",Locator.readOnly("请描述当前画面"))
  test("read-app",Locator.metadata("只观察，当前窗口是什么应用？只回答应用名称",app:"Demo",window:"About")=="Demo")
  test("read-title",Locator.metadata("窗口标题是什么？",app:"Demo",window:"About")=="About")
  test("AX-only",Locator.exact(q,[["Details"]],[left],[])==0)
  test("OCR-only",Locator.exact(q,[[""],[""]],[left,right],words)==0)
  test("duplicate-label",Locator.exact(q,[["Details"],["Details"]],[left,right],words)==nil)
  test("AX-OCR-conflict",Locator.exact(q,[[""],["Details"]],[left,right],words)==nil)
  test("ambiguous-overlap",Locator.exact(q,[[""],[""]],[left,left],words)==nil)
  test("stale-position",Locator.exact(q,[["Details"]],[right],words)==nil)
  test("refreshed-position",Locator.exact(q,[["Details"]],[right],[Word(text:"Details",point:CGPoint(x:0.7,y:0.5))])==0)
  test("multi-step",Locator.target("点击顶部秒表标签，然后打开另一个窗口")==nil)
  test("read-only",Locator.target("只观察，点击哪个按钮？")==nil)
  test("risk",Locator.sensitive("AXButton Delete") && Locator.sensitive("移到废纸篓"))
  test("window-offset",Locator.box(CGRect(x:-200,y:100,width:100,height:50),CGRect(x:-300,y:50,width:200,height:100))==CGRect(x:0.5,y:0.5,width:0.5,height:0.5))
 }
}
