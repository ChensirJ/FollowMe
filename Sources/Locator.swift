import AppKit
import Vision
struct Word {
 let text:String
 let point:CGPoint
}
enum Locator {
 static func clauses(_ text:String)->[String]{
  guard !readOnly(text),!text.contains("如果"),!text.contains("不要"),!text.contains("除非") else{return [text]}
  var parts=[String](),word="",quoted=false
  for ch in text{
   if "“”「」\"".contains(ch){quoted.toggle()}
   if !quoted && "，；;".contains(ch){
    parts.append(word);word=""
   }else{word.append(ch)}
  }
  parts.append(word)
  guard !quoted,parts.count>1,parts.count<=20 else{return [text]}
  for i in parts.indices{
   var v=parts[i].trimmingCharacters(in:.whitespaces)
   if v.hasPrefix("然后") || v.hasPrefix("最后"){v=String(v.dropFirst(2))}
   let typing=v.hasPrefix("输入“") && v.hasSuffix("”") && v.count>4
   guard typing || v.hasPrefix("等待出现“") && v.hasSuffix("”") || v.hasPrefix("打开") || (target(v) != nil && !v.contains("并") && !v.contains("再")) else{return [text]}
   parts[i]=v
  }
  return parts
 }

 static func words(_ hits:[VNRecognizedTextObservation])->[Word]{
  var result=[Word]()
  for item in hits {
   guard let candidate=item.topCandidates(1).first,candidate.confidence>=0.5 else{continue}
   let full=candidate.string
   let parts=full.split(whereSeparator:{$0.isWhitespace})
   if parts.count>1{
    for part in parts {
     guard let bounds=try? candidate.boundingBox(for:part.startIndex..<part.endIndex) else{continue}
     let box=bounds.boundingBox
     result.append(Word(text:String(part),point:CGPoint(x:box.midX,y:1-box.midY)))
    }
   }
   result.append(Word(text:full,point:CGPoint(x:item.boundingBox.midX,y:1-item.boundingBox.midY)))
  }
  return result
 }
 static func norm(_ name:String)->String{
  name.trimmingCharacters(in:.whitespacesAndNewlines).folding(options:[.caseInsensitive,.widthInsensitive],locale:Locale(identifier:"en_US_POSIX"))
 }
 static func readOnly(_ s:String)->Bool{
  let q=norm(s)
  return ["只看","只观察","禁止任何操作","只读","不要操作"].contains(where:q.contains) || q.range(of:"^(?:请|帮我|请帮我)?描述",options:.regularExpression) != nil || metadata(q,app:"app",window:"window") != nil
 }
 static func metadata(_ s:String,app:String,window:String)->String?{
  let q=norm(s)
  let asks=q.contains("什么") || q.contains("名称") || q.contains("标题") || q.contains("名字")
  if asks && !q.contains("点击") && !q.contains("输入") && !q.contains("然后"){
   if q.contains("窗口标题") || q.contains("窗口名称"){return window.isEmpty ? "当前窗口没有可读标题":window}
   if q.contains("什么应用") || q.contains("应用名称") || q.contains("应用名"){return app}
  }
  return nil
 }
 static func target(_ goal:String)->String?{
  let text=norm(goal)
  guard let prefix=["点击","点按","click "].first(where:text.hasPrefix) else{return nil}
  var name=String(text.dropFirst(prefix.count)).trimmingCharacters(in:CharacterSet(charactersIn:" 「」“”\"。"))
  if name.hasPrefix("顶部"){name=String(name.dropFirst(2))}
  for suffix in ["标签页","标签","按钮"] where name.hasSuffix(suffix) && name.count>suffix.count {name=String(name.dropLast(suffix.count));break}
  guard !name.isEmpty,!name.contains("然后"),!name.contains("，"),!name.contains("、") else{return nil}
  return name
 }
 static func exact(_ goal:String,_ names:[[String]],_ boxes:[CGRect],_ evidence:[Word])->Int?{
  guard let name=target(goal),names.count==boxes.count else{return nil}
  let ax=names.indices.filter{names[$0].map(norm).contains(name)}
  guard ax.count<=1 else{return nil}
  let hits=evidence.filter{norm($0.text)==name}
  guard hits.count<=1 else{return nil}
  if let p=hits.first?.point{
   let found=boxes.indices.filter{boxes[$0].contains(p)}
   guard found.count==1,let i=found.first,ax.isEmpty || ax.first==i else{return nil}
   if ax.isEmpty && !names[i].allSatisfy({norm($0).isEmpty}) {return nil}
   return i
  }
  return ax.first
 }
 static func box(_ rect:CGRect?,_ window:CGRect)->CGRect{
  guard let r=rect,window.width>0,window.height>0 else{return .null}
  return CGRect(x:(r.minX-window.minX)/window.width,y:(r.minY-window.minY)/window.height,width:r.width/window.width,height:r.height/window.height)
 }
 static func sensitive(_ text:String)->Bool{
  let lower=norm(text)
  return ["运行","执行","支付","提交","确认","下载","安装","退出","清空","保存","删除","发送","购买","允许","共享","移到废纸篓","授权","转账","抹掉","发布","save","run","submit","pay","install","confirm","purchase","delete","send","share","remove","trash","close","minimize","zoom","allow","erase","publish","transfer"].contains(where:lower.contains)
 }
}
extension Desk {
 func same(_ a:NSRunningApplication,_ ax:AXUIElement,_ window:AXUIElement,_ box:CGRect)->Bool{
  guard ws.frontmostApplication==a,let raw=attr(ax,"AXFocusedWindow") else{return false}
  return CFEqual(raw,window) && frame(window)==box
 }
 func verify(_ a:NSRunningApplication,_ check:()->Bool) async throws ->Bool{
  for i in 0...20{
   try Task.checkCancellation()
   guard ws.frontmostApplication==a else{throw fail("前台已改变，停止")}
   if check(){return true}
   if i<20 {try await Task.sleep(nanoseconds:UInt64(i<4 ? 25000000:75000000))}
  }
  return false
 }
 nonisolated static func inspect(_ pic:Data,accurate:Bool,region:CGRect?=nil) async -> [Word]{
  await Task.detached(priority:.userInitiated){
   let req=VNRecognizeTextRequest()
   if let region{req.regionOfInterest=region}
   req.recognitionLevel=accurate ? .accurate:.fast
   if accurate {req.recognitionLanguages=["zh-Hans","en-US"];req.usesLanguageCorrection=false}
   try? VNImageRequestHandler(data:pic).perform([req])
   return Locator.words(req.results ?? [])
  }.value
 }
}
