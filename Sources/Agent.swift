import AppKit

// Only explicitly named, successfully activated applications can become a skill.
// No page contents, typed text, screenshots or model replies are persisted.
struct Routine:Codable,Equatable {
 let names:[String]
 let paths:[String]
 static func read(_ db:UserDefaults)->[String:Routine]{
  guard let data=db.data(forKey:"followme.routines.v2"),
        let items=try? JSONDecoder().decode([String:Routine].self,from:data) else{return [:]}
  return items
 }
 static func save(_ routines:[String:Routine],_ db:UserDefaults)throws{
  db.set(try JSONEncoder().encode(routines),forKey:"followme.routines.v2")
 }
}
@MainActor final class Journey {
 var db=UserDefaults.standard
 var lastPurpose:String?
 var recent=[Routine]()
 var origin:NSRunningApplication?
 var last:Routine?
 var pending:Routine?
 var checkpoint:(WebSession,String,String)?
 var model="qwen3.5:4b"
 func clear(){
  lastPurpose=nil;recent=[];origin=nil;last=nil;pending=nil;checkpoint=nil
 }
}

extension Desk {
 func appRoutine(_ names:[String])throws->Routine{
  guard (1...16).contains(names.count) else{throw fail("请指定 1 至 16 个应用")}
  let paths=try names.map{n ->String in
   guard let u=catalog[n],!n.isEmpty else{throw fail("未找到应用："+n)}
   return u.resolvingSymlinksInPath().path
  }
  return Routine(names:names,paths:paths)
 }
 func prepared(_ text:String)async throws->Routine{
  if let names=orderedNames(text){journey.model="本机顺序解析";return try appRoutine(names)}
  let parts=Locator.clauses(text)
  if !parts.isEmpty,parts.allSatisfy({$0.hasPrefix("打开") && !$0.hasPrefix("打开离线网页")}){
   let names=parts.map{Language.trim(String($0.dropFirst(2)))}
   if names.allSatisfy({catalog[$0] != nil}){return try appRoutine(names)}
  }
  let mentions=catalog.keys.filter{!$0.isEmpty && text.localizedCaseInsensitiveContains($0)}.sorted()
  guard !mentions.isEmpty,mentions.count<=32 else{throw fail("请明确写出本机应用名")}
  let prompt="只从候选应用中选出用户明确要求打开的应用，按任务顺序输出 JSON 对象，apps 是应用原名字符串数组。不要添加应用。不能确定则返回空数组。候选："+mentions.joined(separator:"、")+"。任务："+text
  journey.model=await textModel(text.count)
  let raw=try await Local.request(["model":journey.model,"prompt":prompt,"format":"json","think":false,"stream":false,"options":["temperature":0,"num_predict":200]])
  try Task.checkCancellation()
  guard let result=try? JSONSerialization.jsonObject(with:Data(raw.utf8)) as? [String:Any],
        let names=result["apps"] as? [String],!names.isEmpty,names.allSatisfy(mentions.contains),Set(names).count==names.count else{throw fail("计划未通过本机校验")}
  return try appRoutine(names)
 }
 func activateRoutine(_ routine:Routine)async throws{
  guard try appRoutine(routine.names)==routine else{throw fail("应用位置已变化，请重新规划")}
  journey.origin=ws.frontmostApplication==NSRunningApplication.current ? target:ws.frontmostApplication
  journey.last=nil
  for (i,n) in routine.names.enumerated(){
   try Task.checkCancellation()
   recordStep("原生",i+1,routine.names.count)
   status="切换到 "+n
   let a=try await launch(n)
   try await safeFront(a)
   guard ws.frontmostApplication==a,a.bundleURL?.resolvingSymlinksInPath().path==routine.paths[i] else{throw fail("前台身份变化，已停止")}
   history.append("open "+n)
  }
  journey.last=routine
  for n in routine.names{
   let item=try appRoutine([n])
   journey.recent.removeAll{$0.paths==item.paths}
   journey.recent=Array((journey.recent+[item]).suffix(6))
  }
  status="已核实 "+String(routine.names.count)+" 步 · "+(routine.names.last ?? "")
 }
 func runGoal(_ raw:String)async throws{
  try Task.checkCancellation()
  discover()
  let g=Language.command(raw)
  let j=journey
  if g != "记住选择"{j.lastPurpose=nil}
  if g=="观察变化"{try await observeChanges();return}
  if g=="清除本次记录"{j.clear();try await drive(g);return}
  if ["刚才那个","上一个应用","再打开刚才那个","再来一次","刚才的应用"].contains(g){
   if g=="刚才的应用"{status=j.recent.map{$0.names[0]}.joined(separator:" → ");return}
   let pick=g=="再来一次" ? j.last:(g=="上一个应用" ? j.recent.dropLast().last:j.recent.last)
   guard let r=pick else{throw fail("暂无已核实的应用记录")}
   j.pending=nil;j.checkpoint=nil;try await activateRoutine(r);return
  }
  if g=="记住选择"{
   guard let key=j.lastPurpose,let r=j.last,r.names.count==1,let url=catalog[r.names[0]],ws.frontmostApplication?.bundleURL==url else{throw fail("请先完成单应用自主任务")}
   Capabilities.learn(Capabilities.scope(url),"purpose",key)
   j.lastPurpose=nil;status="已记住本机选择";return
  }
  j.lastPurpose=nil
  if g.hasPrefix("自主："){
   j.pending=nil;j.checkpoint=nil;j.last=nil
   let clauses=String(g.dropFirst(3)).components(separatedBy:"；")
   let input=clauses[0].trimmingCharacters(in:.whitespacesAndNewlines)
   guard clauses.count==1 || (clauses.count==2 && clauses[1].hasPrefix("只读") && Locator.readOnly(clauses[1])) else{throw fail("用途后仅支持只读问题")}
   guard !input.isEmpty,!Locator.sensitive(input) else{throw fail("请仅描述要打开的应用用途")}
   status="匹配本机应用…"
   let key=Capabilities.hash(input)
   let matches=Set(catalog.values).filter{Capabilities.known(Capabilities.scope($0),"purpose",key)}
   let plan:Routine
   if matches.count==1,let name=catalog.keys.sorted().first(where:{catalog[$0]==matches.first}){
    plan=try appRoutine([name])
   }else{plan=try await infer(input)}
   try Task.checkCancellation()
   try await activateRoutine(plan)
   if clauses.count==2,let n=plan.names.last{
    guard let front=ws.frontmostApplication,front.bundleURL==catalog[n] else{throw fail("目标已变化")}
    target=front
    try await drive(clauses[1]);return
   }
   j.lastPurpose=key
   for n in plan.names.suffix(1){
    do{try await inventory(n)}
    catch is CancellationError{throw CancellationError()}
    catch{guard ws.frontmostApplication?.bundleURL==catalog[n] else{throw fail("前台已切换，停止学习")};status="已打开 "+n+"，控件未核实"}
   }
   return
  }
  if g=="返回原应用"{
   guard let a=j.origin,!a.isTerminated else{throw fail("没有可恢复的前台应用")}
   a.activate(options:[])
   guard try await verifyFront(a) else{throw fail("未恢复前台")}
   j.origin=nil;status="已恢复前台 · 未撤销内容";return
  }
  if g=="关闭离线网页"{j.checkpoint=nil;try await drive(g);return}
  if g=="继续任务"{
   guard let (w,url,steps)=j.checkpoint,w===webSession,w.url==url else{throw fail("没有可安全恢复的等待步骤")}
   try await w.refresh()
   try await webSteps(steps);return
  }
  if g=="查看计划"{status=j.pending?.names.joined(separator:" → ") ?? "没有待执行计划";return}
  if g=="执行计划"{
   guard let r=j.pending else{throw fail("请先规划")}
   j.pending=nil;try await activateRoutine(r);return
  }
  j.pending=nil
  if g.hasPrefix("学习应用："){
   j.checkpoint=nil;j.last=nil
   try await inventory(String(g.dropFirst(5)).trimmingCharacters(in:.whitespaces));return
  }
  if g=="能力地图"{status="已观察 "+String(Capabilities.records.count)+" 个应用版本 · 已核实 "+String(Capabilities.records.values.reduce(0){$0+$1.verified.count})+" 个控件";return}
  if g.hasPrefix("目标："){
   j.checkpoint=nil
   let purpose=String(g.dropFirst(3)).trimmingCharacters(in:.whitespaces)
   guard !purpose.isEmpty else{throw fail("请说明目标")}
   status="根据本机能力匹配应用…"
   let plan=try await infer(purpose)
   j.pending=plan;status=plan.names.joined(separator:" → ")+" · 输入执行计划";return
  }
  var skills=Routine.read(j.db)
  if g=="技能列表"{status=skills.isEmpty ? "暂无技能":skills.keys.sorted().joined(separator:" · ");return}
  for verb in ["记为技能","运行技能","删除技能"] where g.hasPrefix(verb){
   let name=String(g.dropFirst(4)).trimmingCharacters(in:.whitespaces)
   guard (1...24).contains(name.count),name.allSatisfy({$0.isLetter || $0.isNumber || $0=="-"}) else{throw fail("技能名限 1–24 个字母、汉字、数字或短横线")}
   if verb=="记为技能"{
    guard let r=j.last,skills[name]==nil,skills.count<32 else{throw fail("请先完成应用切换，且不要重名")}
    skills[name]=r;try Routine.save(skills,j.db);status="已保存："+name;return
   }
   guard let r=skills[name] else{throw fail("技能不存在")}
   if verb=="删除技能"{skills[name]=nil;try Routine.save(skills,j.db);status="已删除："+name;return}
   j.checkpoint=nil;try await activateRoutine(r);return
  }
  j.checkpoint=nil
  if g.hasPrefix("规划："){
   status="本地规划中"
   let plan=try await prepared(String(g.dropFirst(3)))
   j.pending=plan;status=plan.names.joined(separator:" → ")+" · 输入执行计划";return
  }
  if let names=orderedNames(g){try await activateRoutine(appRoutine(names));return}
  let parts=Locator.clauses(g)
  if parts.allSatisfy({$0.hasPrefix("打开") && !$0.hasPrefix("打开离线网页")}) && (parts.count>1 || catalog[String(g.dropFirst(2)).trimmingCharacters(in:.whitespaces)] != nil){
   let names=parts.map{String($0.dropFirst(2)).trimmingCharacters(in:.whitespaces)}
   if names.allSatisfy({catalog[$0] != nil}){
    try await activateRoutine(appRoutine(names));return
   }
  }
  j.last=nil
  j.origin=ws.frontmostApplication==NSRunningApplication.current ? target:ws.frontmostApplication
  let systemCommands = ["本机检查","严格离线","任务记录","清除本次记录","清除经验"]
  let legacyPrefixes = ["本地搜索","联网搜索","查资料","自主搜索","页面搜索：","打开离线网页","关闭离线网页","网页：","file:///"]
  if systemCommands.contains(g) || legacyPrefixes.contains(where:g.hasPrefix) || (webSession != nil && target?.processIdentifier == webSession?.owner && webSession?.owner != nil){
   try await drive(g)
  }else{
   try await runSmartAgent(raw)
  }
 }
 func verifyFront(_ app:NSRunningApplication)async throws->Bool{
  for _ in 0..<25{
   try Task.checkCancellation()
   if ws.frontmostApplication==app{return true}
   try await Task.sleep(nanoseconds:40000000)
  }
  return false
 }
 func takeover(){
  guard busy else{return}
  stopLive();status="已接管 · 后续动作已取消"
 }
}

extension Desk {
 func textModel(_ length:Int)async ->String{
  let fallback="qwen3.5:4b"
  guard length<140 else{return fallback}
  var r=URLRequest(url:URL(string:"http://127.0.0.1:11434/api/tags")!)
  r.timeoutInterval=1
  guard let (data,_)=try? await Local.session.data(for:r),
        let object=try? JSONSerialization.jsonObject(with:data) as? [String:Any],
        let models=object["models"] as? [[String:Any]] else{return fallback}
  return models.contains{$0["name"] as? String=="qwen3.5:2b"} ? "qwen3.5:2b":fallback
 }
}
