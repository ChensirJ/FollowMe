import Foundation

enum Language {
 static let chinese = (Locale.preferredLanguages.first ?? "en").lowercased().hasPrefix("zh")
 static func pick(_ zh:String,_ en:String)->String{chinese ? zh:en}
 static let commands=[
  "Capability map":"能力地图","Resume task":"继续任务","Run plan":"执行计划","Return to app":"返回原应用","List skills":"技能列表",
  "Check setup":"本机检查","Clear session":"清除本次记录","Close offline page":"关闭离线网页","Open offline page":"打开离线网页",
  "Previous app":"上一个应用","Last app":"刚才那个","Recent apps":"刚才的应用","Repeat":"再来一次",
  "Remember choice":"记住选择","Clear experience":"清除经验","Observe changes":"观察变化","Show plan":"查看计划","Offline only":"严格离线",
  "Task history":"任务记录","App name":"只读应用名称","Scroll down":"向下滚动","Scroll up":"向上滚动","Window title":"只读窗口标题","Stop":"停止"
 ]
 static func command(_ raw:String)->String{
  let s=raw.trimmingCharacters(in:.whitespacesAndNewlines)
  if let v=commands.first(where:{$0.key.caseInsensitiveCompare(s) == .orderedSame}){return v.value}
  if let resolved=advanced(s){return resolved}
  for (en,zh) in [("goal:","目标："),("learn app:","学习应用："),("run skill:","运行技能"),("save skill:","记为技能"),("local search:","本地搜索"),("describe ","描述")] where s.lowercased().hasPrefix(en){
   let value=String(s.dropFirst(en.count)).trimmingCharacters(in:.whitespaces)
   return zh+value
  }
  return sequence(s)
 }
 static func sequence(_ s:String)->String{
  // Split only outside quoted text. Keep field labels and typed content verbatim.
  let tokens=["open ","click ","type ","wait for "]
  guard tokens.contains(where:s.lowercased().hasPrefix) else{return s}
  var pieces=[String](),buffer="",quoted=false
  var rest=s[...]
  while let c=rest.first{
   if c=="\"" || c=="“" || c=="”"{quoted.toggle()}
   if !quoted,let delimiter=[", then "," then ","; "].first(where:{rest.prefix($0.count).lowercased()==$0}){
    pieces.append(buffer);buffer="";rest=rest.dropFirst(delimiter.count);continue
   }
   buffer.append(c);rest=rest.dropFirst()
  }
  guard !quoted else{return s}
  pieces.append(buffer)
  var out=[String]()
  for p in pieces{
   guard let verb=tokens.first(where:p.lowercased().hasPrefix) else{return s}
   var arg=String(p.dropFirst(verb.count)).trimmingCharacters(in:.whitespaces)
   if arg.count>=2 && ((arg.first=="\"" && arg.last=="\"") || (arg.first=="“" && arg.last=="”")){arg=String(arg.dropFirst().dropLast())}
   guard !arg.isEmpty else{return s}
   switch verb{
   case "open ":out.append("打开 "+arg)
   case "click ":out.append("点击"+(arg.lowercased()=="search box" ? "搜索框":arg))
   case "type ":out.append("输入“"+arg+"”")
   default:out.append("等待出现“"+arg+"”")
   }
  }
  return out.joined(separator:"，然后")
 }
 static let labels=[
  "目标窗口已变化":"Window changed · Stopped","页面加载中，已暂停":"Page still loading · Paused","弹窗阻挡，已停止":"Dialog detected · Stopped",
  "本机应用无匹配":"No matching app","当前窗口没有可读标题":"No readable window title","已核实输入焦点 · ":"Focus confirmed · ",
  "MCP 已退出":"MCP exited",
  "MCP 无响应":"MCP timed out",
  "不可用：":"Unavailable: ",
  "仅可输入已聚焦的空文本框":"Focus an empty field first",
  "会话已变化":"Session changed",
  "前台已切换，停止学习":"Active app changed · Learning stopped",
  "前台已改变，停止":"Active app changed · Stopped",
  "前台已核实：":"Active app verified: ",
  "前台身份变化，已停止":"App identity changed · Stopped",
  "前台验证失败":"Could not verify the active app",
  "只读任务，已阻止操作":"Read-only task · Action blocked",
  "同名字段，未输入":"Duplicate field · No input",
  "同名按钮，已停止":"Duplicate buttons · Stopped",
  "同名控件，未点击：":"Duplicate control: ",
  "多条路径可用，请缩小允许范围":"Narrow the allowed actions",
  "字段内容冲突，不覆盖或重填":"Field changed · No overwrite",
  "已操作过该控件，避免重复执行":"Already used this control",
  "已达到本次观察上限":"Observation limit reached",
  "已达时间或重试上限":"Time or retry limit reached",
  "已验证搜索框：":"Search field verified: ",
  "应用位置已变化，请重新规划":"App moved · Replan",
  "应用名不明确":"Ambiguous app name",
  "应用身份不唯一":"Ambiguous app identity",
  "当前控件不允许插入文本":"Field does not accept text",
  "录音中断":"Recording interrupted",
  "技能不存在":"Skill not found",
  "技能名限 1–24 个字母、汉字、数字或短横线":"Use 1–24 letters, digits or hyphens",
  "控件不唯一":"Ambiguous control",
  "控件未就绪，未点击：":"Control not ready: ",
  "搜索栏不为空或目标不确定":"Search field not empty or ambiguous",
  "搜索次数已达上限":"Search limit reached",
  "搜索窗口改变，未重复操作":"Search window changed · No retry",
  "操作前目标已改变":"Target changed before action",
  "文本回读未确认，已停止且不重复输入":"Could not verify input · No retry",
  "无法核实输入框原值":"Could not read the field",
  "无窗口范围":"Missing window bounds",
  "未匹配到前台窗口":"No matching foreground window",
  "未匹配应用全名：":"No exact app match: ",
  "未恢复前台":"Could not restore app",
  "未核实前台":"Active app not verified",
  "未核实目标，不重复提交":"Goal unverified · No resubmission",
  "未核实结果页标题和链接，不重复搜索":"Results unverified · Search not repeated",
  "未核实网页操作，未重复执行":"Page action unverified · No retry",
  "未检测到滚动变化":"No scrolling detected",
  "未看到指定结果，后续操作已停止":"Expected result not seen · Stopped",
  "未知操作，停止":"Unknown action · Stopped",
  "未观察到点击效果，避免重复执行":"No visible response · No retry",
  "未返回唯一合法工具调用，已停止":"Invalid tool selection · Stopped",
  "查询失败":"Query failed",
  "查询词必须来自用户原话":"Use your original query terms",
  "标签与指令不符":"Label does not match request",
  "格式：达成：结果；字段=值；允许：按钮甲、按钮乙":"Use Web: Achieve: result; field=value; Allow: A, B",
  "检测到同名控件，未按旧经验点击":"Duplicate control · Saved hint ignored",
  "模型：":"Model: ",
  "没有可安全恢复的等待步骤":"No safe point to resume",
  "没有可恢复的前台应用":"No app to return to",
  "没有可用窗口，请先打开或恢复窗口再试":"Open or restore a window first",
  "没有可读控件，未记录":"No readable controls · Nothing saved",
  "没有可读窗口":"No readable window",
  "没有网页":"No web page",
  "没有观察到操作，无法确认完成":"No action observed · Cannot verify",
  "滚动失败":"Scroll failed",
  "用途后仅支持只读问题":"Only read-only follow-ups are supported",
  "目标含歧义或敏感操作":"Ambiguous or sensitive goal",
  "目标已变化":"Target changed",
  "目标无可核实标签":"Cannot verify control label",
  "离线语音仅支持本地搜索":"Offline voice supports local search only",
  "结果已存在，无法核实本次操作":"Result already present · Cannot verify",
  "网页会话不可用":"Web session unavailable",
  "网页会话未就绪，请先打开离线网页":"Open an offline page first",
  "网页已改变":"Page changed",
  "网页目标待确认":"Confirm the page target",
  "视觉结果不确定":"Uncertain visual result",
  "计划未通过本机校验":"Plan failed local checks",
  "请仅描述要打开的应用用途":"Describe the app purpose only",
  "请先完成单应用自主任务":"Complete a single-app Auto task first",
  "请先完成应用切换，且不要重名":"Switch apps first and use a unique name",
  "请先明确点击目标输入框":"Select the intended field first",
  "请在指令中明确允许打开：":"Explicitly allow opening: ",
  "请手动确认目标":"Check the target manually",
  "请指定 1 至 16 个应用":"Choose 1–16 apps",
  "请指定要等待的文字":"Specify the expected text",
  "请明确写出本机应用名":"Name an installed app",
  "请明确指定应用原名，未操作原窗口":"Use the exact app name · Window untouched",
  "请检查授权和前台应用":"Check permissions and the active app",
  "请缩短查询":"Shorten your query",
  "请说明目标":"Describe your goal",
  "请选择本地 HTML":"Choose a local HTML file",
  "输入前焦点或内容已变化":"Focus or content changed",
  "输入目标已变化":"Input target changed",
  "达到网页步骤上限":"Web step limit reached",
  "遇到对话框或特殊窗口，已停止":"Dialog or special window · Stopped",
  "避免重复输入或覆盖选区":"No duplicate input or overwriting selections",
  "需要辅助功能权限":"Accessibility permission required",
  "非搜索输入框，停止":"Not a search field · Stopped",
  "页面上没有唯一可操作的：":"No unique page control: ",
  "页面已变化，停止":"Page changed · Stopped",
  "页面或输入内容已变化":"Page or field changed",
  "本地运行":"On device","暂无记录":"No history",
  "权限指引":"Permission guide","本机检查":"Check setup","允许逐次询问联网搜索":"Ask before each online search","清除本次记录":"Clear session","关闭离线网页":"Close offline page","停止任务":"Stop task","退出 FollowMe":"Quit FollowMe",
  "去设置":"Settings","执行":"Run","停止":"Stop","关闭监听并停止":"Stop listening","连续语音":"Voice commands",
  "正在听 · 说出新指令":"Listening · Say a command","麦克风弹窗请点「允许」":"Choose Allow for microphone access","点此进入麦克风设置 → 开启 FollowMe":"Click to enable microphone access",
  "点击开启辅助功能":"Click to enable Accessibility","点击开启屏幕录制 · 授权后重启":"Enable Screen Recording, then restart",
  "找不到？点文件夹，把本版拖入权限列表":"Drag this app from Finder into the list","若已开启，请选「退出并重新打开」":"Choose Quit & Reopen","系统弹窗中选「打开系统设置」":"Choose Open System Settings","点「去设置」→ 打开 FollowMe 右侧开关":"Open Settings and enable FollowMe",
  "记录已清除":"Session cleared","已清除本次记录":"Session cleared","已接管 · 后续动作已取消":"Control returned to you · Task stopped","授权完成 · 输入任务或点麦克风":"Ready · Type or speak",
  "严格离线 · 右键悬浮窗可开启逐次询问":"Offline · Right-click to enable search prompts","已关闭外部搜索":"Online search off","仅此次联网查询？":"Allow this online search?","保持离线":"Stay offline","允许一次":"Allow once",
  "已停止":"Stopped","已关闭":"Closed","就绪":"Ready","正在听 · 说话可打断":"Listening · Speak to interrupt","正在听 · 已暂停原任务":"Listening · Task paused","已打断 · 请说新指令":"Interrupted · Say a new command","等待麦克风授权":"Waiting for microphone access","请允许麦克风":"Enable microphone access","麦克风不可用":"Microphone unavailable",
  "没有听清，已停止":"Speech unclear · Stopped","未识别到明确指令，未执行":"No clear command · No action taken","本机检查通过 · 3.0":"Setup verified · 3.0",
  "匹配本机应用…":"Matching installed apps…","根据本机能力匹配应用…":"Matching installed apps…","候选名未核实 · 按编号重选":"Checking app choices again","本地规划中":"Planning locally","已记住本机选择":"App choice saved","已恢复前台 · 未撤销内容":"Returned to app · Edits unchanged","已核实结果页标题及相关链接":"Verified result title and links","已回读输入":"Verified input","输入已回读":"Verified input","已核实输入焦点":"Focus verified","MCP · 网页就绪":"MCP · Page ready",
  "没有待执行计划":"No pending plan","暂无技能":"No saved skills","暂无已核实的应用记录":"No verified apps in this session","经验已清除":"Experience cleared","目标已经选中":"Already selected","请先规划":"Create a plan first","查询中":"Searching","保持离线，未发送":"Stayed offline · Nothing sent",
  "点击后画面有变化，请核对":"Screen changed · Check the result","目标已改变":"Target changed","前台已改变":"Active app changed","前台已切换，停止":"Active app changed · Stopped","请给 FollowMe 开启辅助功能并重启":"Enable Accessibility, then restart","请允许屏幕录制并重启":"Enable Screen Recording, then restart","请先切换到任意目标应用":"Switch to the target app first","请先聚焦文本框":"Focus a text field first","无法确定目标应用，请补充用途":"No app match · Describe your goal","该控件需要手动操作":"This control requires manual interaction"
 ]
 static func text(_ s:String)->String{
  guard !chinese else{return s}
  if s.hasPrefix("系统回读："){let item=String(s.dropFirst(5));return "Readback: "+(item=="当前窗口没有可读标题" ? "No readable window title":item)}
  for (prefix,label) in [("网页已核实：","Page verified: "),("已核实：","Verified: "),("模型回复：","Reply: "),("已保存：","Saved: "),("已删除：","Deleted: "),("已聚焦 ","Focused: "),("页面变化：","Page changed: ")] where s.hasPrefix(prefix){
   return label+String(s.dropFirst(prefix.count))
  }
  if let literal=labels[s]{return literal}
  if let cmd=commands.first(where:{$0.value==s}){return cmd.key}
  for (prefix,label) in labels where prefix.hasSuffix("：") && s.hasPrefix(prefix){return label+String(s.dropFirst(prefix.count))}
  if let idx=s.range(of:" 步，末步："),s.hasPrefix("已执行 "){
   return "Completed "+String(s[..<idx.lowerBound].dropFirst(4))+" steps · "+text(String(s[idx.upperBound...]))
  }
  if s.contains(" 次观察 · "){return s.replacingOccurrences(of:"第 ",with:"Observation ").replacingOccurrences(of:" 次观察 · ",with:" · ")}
  var output=s
  for (a,b) in [(" · 输入执行计划"," · Type Run plan"),("已核实 ","Verified: "),(" 步 · "," steps · "),(" 步，末步："," steps · "),("已执行 ","Completed "),("已观察 ","Profiles: "),(" 个应用版本",""),(" 个控件"," controls"),(" 类 / "," roles / "),("已复核 · ","Rechecked · "),("已学习 · ","Learned · "),("仅视觉可读 · ","Vision only · "),(" 个片段"," fragments"),("切换到 ","Opening "),("已打开 ","Opened "),("，控件未核实"," · Controls unverified"),("未找到应用：","App not found: "),("已验证前台：","Active: "),("已核实：","Verified: "),("已保存：","Saved: "),("已删除：","Deleted: "),("系统回读：","Readback: "),("等待控件可用 · ","Waiting for control · "),("等待画面更新 · ","Waiting for changes · "),("已聚焦 ","Focused: "),("页面变化：","Page changed: "),("网页已核实：","Verified page: "),("定位 · ","Locating · "),("重新定位 · ","Retry · "),("画面 ","Frames "),(" · 全图 "," · Full "),(" · 局部 "," · Partial "),("观察中 · ","Observing · "),(" 个文字片段"," text blocks"),("模型回复：","Reply: "),("暂停：","Paused: "),("待检查：","Check: "),("辅助功能","Accessibility"),("屏幕录制","Screen Recording"),("无法唯一核实目标，未点击：","Ambiguous target: ")] where output.contains(a){output=output.replacingOccurrences(of:a,with:b)}
  return output.replacingOccurrences(of:" · 1 roles /",with:" · 1 role /")
 }
}
