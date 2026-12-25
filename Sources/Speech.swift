import Foundation
enum SpeechCommand{
 static func parse(_ raw:String)->String?{
  var s=raw.trimmingCharacters(in:.whitespacesAndNewlines)
  for p in ["不对，改成","不对，","改成","改为","换成","改一下","请帮我","帮我","请"] where s.hasPrefix(p){s=String(s.dropFirst(p.count)).trimmingCharacters(in:CharacterSet(charactersIn:" ，,"))}
  guard ["打开","启动","切换到","切换","点击","点按","点","输入","只观察","只看","描述","本地搜索","查资料","自主搜索","网页","关闭离线网页","滚动","向下","向上","新建","刷新","后退","前进","返回","第","下一个","上一个","open ","click ","switch "].contains(where:s.lowercased().hasPrefix) else{return nil}
  if s.hasSuffix("。") && !s.contains("输入"){s.removeLast()}
  if !s.contains("输入"){
   s=s.replacingOccurrences(of:"。然后",with:"，然后").replacingOccurrences(of:"，然后",with:"然后").replacingOccurrences(of:"然后",with:"，然后")
  }
  if s.hasPrefix("网页，"){s="网页："+s.dropFirst(3)}
  return s
 }
}
