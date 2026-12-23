import Foundation
func problem(_ msg:String)->NSError{NSError(domain:"MCP",code:1,userInfo:[NSLocalizedDescriptionKey:msg])}
actor MCP {
 typealias J=[String:Any]
 let p=Process(),input=Pipe(),out=Pipe()
 var seq=0,buf=Data(),names=Set<String>()
 func close(){try? input.fileHandleForWriting.close()}
 func rpc(_ method:String,_ params:J,notify:Bool=false)throws->J{
  try Task.checkCancellation()
  guard p.isRunning else{throw problem("MCP 已退出")}
  seq+=1
  var req:J=["jsonrpc":"2.0","method":method,"params":params]
  if !notify{req["id"]=seq}
  let timeout=DispatchWorkItem{[p] in if p.isRunning{p.terminate()}}
  DispatchQueue.global().asyncAfter(deadline:.now()+30,execute:timeout)
  defer{timeout.cancel()}
  try input.fileHandleForWriting.write(contentsOf:JSONSerialization.data(withJSONObject:req)+Data([10]))
  if notify{return [:]}
  while true{
   while !buf.contains(10){
    let chunk=out.fileHandleForReading.availableData
    guard !chunk.isEmpty,buf.count<8000000 else{throw problem("MCP 无响应")}
    buf.append(chunk)
   }
   let i=buf.firstIndex(of:10)!
   let msg=try JSONSerialization.jsonObject(with:buf.prefix(upTo:i)) as? J
   buf.removeSubrange(...i)
   guard msg?["id"] as? Int==seq else{continue}
   guard let result=msg?["result"] as? J else{throw problem(String(describing:msg?["error"] ?? "RPC 失败"))}
   try Task.checkCancellation()
   return result
  }
 }
 func start(_ root:URL)throws{
  p.executableURL=root.appendingPathComponent("node")
  p.arguments=[root.appendingPathComponent("server/out/Default/gen/src/bin/chrome-devtools-mcp.js").path,"--isolated","--no-page-id-routing","--no-usage-statistics","--no-performance-crux","--proxy-server=http://127.0.0.1:1","--chrome-arg=--disable-background-networking","--chrome-arg=--proxy-bypass-list=<-loopback>","--blocked-url-pattern=http://*:*/*","--blocked-url-pattern=https://*:*/*","--blocked-url-pattern=ws://*:*/*","--blocked-url-pattern=wss://*:*/*"]
  p.environment=["HOME":NSHomeDirectory(),"PATH":"/usr/bin:/bin","TMPDIR":NSTemporaryDirectory(),"CI":"1"]
  p.standardInput=input;p.standardOutput=out
  try p.run()
  _=try rpc("initialize",["protocolVersion":"2025-06-18","clientInfo":["name":"FollowMe","version":"3.0.0"],"capabilities":J()])
  _=try rpc("notifications/initialized",[:],notify:true)
  names=Set((try rpc("tools/list",[:])["tools"] as? [J] ?? []).compactMap{$0["name"] as? String})
 }
 func call(_ name:String,_ args:[String:String]=[:])throws->String{
  guard names.contains(name),["navigate_page","take_snapshot","click","fill","list_pages"].contains(name) else{throw problem("不可用："+name)}
  var options:J=args
  if name=="click" || name=="fill"{options["includeSnapshot"]=true}
  let res=try rpc("tools/call",["name":name,"arguments":options])
  let s=(res["content"] as? [J] ?? []).compactMap{$0["text"] as? String}.joined(separator:"\n")
  if res["isError"] as? Bool==true{throw problem(String(s.prefix(180)))}
  return s
 }
}
