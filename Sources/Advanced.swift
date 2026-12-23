import Foundation

extension Language {
 static func trim(_ s:String)->String{s.trimmingCharacters(in:.whitespacesAndNewlines)}
 static func after(_ s:String,_ token:String)->String?{
  guard s.prefix(token.count).lowercased()==token.lowercased() else{return nil}
  return trim(String(s.dropFirst(token.count)))
 }
 static func split(_ s:String,_ separators:String)->[String]{
  var parts=[String](),current="",end:Character?
  for c in s{
   if let close=end{if close==c{end=nil};current.append(c)}
   else if c=="\"" || c=="“"{end=c=="“" ? "”":"\"";current.append(c)}
   else if separators.contains(c){parts.append(trim(current));current=""}
   else{current.append(c)}
  }
  guard end==nil else{return []}
  return parts+[trim(current)]
 }
 static func literal(_ s:String)->String{
  if s.count>1 && ((s.first=="\"" && s.last=="\"") || (s.first=="“" && s.last=="”")){return String(s.dropFirst().dropLast())}
  return s
 }
 static func readQuestion(_ text:String)->String{
  let q=after(text,"read only:") ?? after(text,"read-only:") ?? after(text,"read:") ?? text
  switch q.lowercased(){
  case "window title","current window title":return "只读窗口标题"
  case "app name","current app","application name":return "只读应用名称"
  default:return q==text ? q:"只读"+q
  }
 }
 static func advanced(_ text:String)->String?{
  let s=text.replacingOccurrences(of:"^([A-Za-z -]+)：",with:"$1:",options:.regularExpression)
  if let body=after(s,"page search:") ?? after(s,"页面搜索："){
   let parts=split(body,body.contains("；") ? "；":";")
   guard parts.count==2,let label=after(parts[1],"button:") ?? after(parts[1],"按钮：") else{return "页面搜索："}
   return "页面搜索："+literal(parts[0])+"；按钮："+literal(label)
  }
  if let r=after(s,"web:") ?? after(s,"网页："){
   if let spec=after(r,"achieve:") ?? after(r,"达成："){
    let invalid="网页：达成："
    let p=split(spec,r.hasPrefix("达成：") && spec.contains("；") ? "；":";；")
    guard p.count==3,let grants=after(p[2],"allow:") ?? after(p[2],"允许："),
          let eq=p[1].firstIndex(of:"=") else{return invalid}
    let labels=split(grants,",，、").map(literal)
    let items=[literal(p[0]),literal(trim(String(p[1][..<eq]))),literal(trim(String(p[1][p[1].index(after:eq)...])))]
    guard !labels.isEmpty,!(items+labels).contains(where:{$0.isEmpty || $0.contains("；")}),
          !labels.contains(where:{$0.contains("、")}) else{return invalid}
    return "网页：达成："+items[0]+"；"+items[1]+"="+items[2]+"；允许："+labels.joined(separator:"、")
   }
   return "网页："+sequence(r)
  }
  if let r=after(s,"auto:") ?? after(s,"自主："){
   let parts=split(r,";；")
   guard !parts.isEmpty else{return "自主："}
   return "自主："+([parts[0]]+parts.dropFirst().map(readQuestion)).joined(separator:"；")
  }
  let preview=after(s,"plan:") ?? after(s,"规划：")
  let body=preview ?? s
  if let list=after(body,"open in order:") ?? after(body,"open in sequence:"){
   return (preview==nil ? "":"规划：")+"依次打开 "+split(list,",，、").map(literal).joined(separator:"、")
  }
  if let preview{return "规划："+sequence(preview)}
  for (en,zh) in [("delete skill:","删除技能"),("online search:","联网搜索"),("web search:","联网搜索"),("research:","查资料"),("auto search:","自主搜索"),("search locally:","本地搜索"),("switch to ","打开 "),("launch ","打开 ")]{
   if let v=after(s,en){return zh+v}
  }
  if let tail=after(s,"open offline page, then ") ?? after(s,"open offline page then "){
   return "打开离线网页，"+sequence(tail)
  }
  let question=readQuestion(s)
  if question != s{return question}
  return nil
 }
}
