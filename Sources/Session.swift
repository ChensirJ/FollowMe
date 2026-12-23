import AppKit
extension Desk {
 func diagnostics() async {
  let fm=FileManager.default
  let base=Bundle.main.resourceURL!.appendingPathComponent("Runtime")
  let ready=fm.isExecutableFile(atPath:base.appendingPathComponent("node").path) && fm.fileExists(atPath:base.appendingPathComponent("server/out/Default/gen/src/bin/chrome-devtools-mcp.js").path)
  let chrome=ws.urlForApplication(withBundleIdentifier:"com.google.Chrome") != nil
  let items=[("辅助功能",AXIsProcessTrusted()),("屏幕录制",CGPreflightScreenCaptureAccess()),("Chrome",chrome),("MCP",ready)]
  var issues=items.filter{!$0.1}.map{$0.0}
  var req=URLRequest(url:URL(string:"http://127.0.0.1:11434/api/tags")!)
  req.timeoutInterval=2
  if let (data,_)=try? await Local.session.data(for:req),let json=try? JSONSerialization.jsonObject(with:data) as? [String:Any],let list=json["models"] as? [[String:Any]]{
   let names=list.compactMap{$0["name"] as? String}
   for model in ["qwen3.5:4b","frozenlab/qwen3-asr:0.6b"] where !names.contains(model){issues.append(model)}
  }else{issues.append("Ollama")}
  if !Task.isCancelled{status=issues.isEmpty ? "本机检查通过 · 3.0":"待检查："+issues.joined(separator:"、")}
 }
 func recordStep(_ route:String,_ index:Int,_ count:Int){
  completedSteps=index;totalSteps=count
  stepInfo="\(route) · \(index)/\(count)"
  if history.count>40{history=Array(history.suffix(20))}
 }
}
