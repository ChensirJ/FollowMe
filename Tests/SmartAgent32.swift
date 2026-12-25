import AppKit

@main enum SmartAgentTests {
 static func main() {
  // 1. OpenAI-style tool_calls (arguments as JSON string)
  let openAIMsg: [String: Any] = [
   "role": "assistant",
   "tool_calls": [[
    "id": "call_1",
    "type": "function",
    "function": [
     "name": "press_key",
     "arguments": "{\"key\":\"1\",\"modifiers\":[\"cmd\"]}"
    ]
   ]]
  ]
  let c1 = Brain.parseAssistantMessage(openAIMsg)
  precondition(c1.name == "press_key" && c1.arguments["key"] == "1" && c1.arguments["modifiers"] == "cmd", "OpenAI tool call parse failed: \(c1)")

  // 2. Ollama-style tool_calls (arguments as dictionary)
  let ollamaMsg: [String: Any] = [
   "role": "assistant",
   "tool_calls": [[
    "function": [
     "name": "open_app",
     "arguments": ["name": "Google Chrome"]
    ]
   ]]
  ]
  let c2 = Brain.parseAssistantMessage(ollamaMsg)
  precondition(c2.name == "open_app" && c2.arguments["name"] == "Google Chrome", "Ollama tool call parse failed: \(c2)")

  // 3. Fallback JSON in content
  let fallbackMsg: [String: Any] = [
   "role": "assistant",
   "content": "```json\n{\"name\":\"click\",\"arguments\":{\"id\":3}}\n```"
  ]
  let c3 = Brain.parseAssistantMessage(fallbackMsg)
  precondition(c3.name == "click" && c3.arguments["id"] == "3", "Fallback JSON parse failed: \(c3)")

  // 4. Plain text reply -> done
  let textMsg: [String: Any] = ["role": "assistant", "content": "已切换到第一个标签页"]
  let c4 = Brain.parseAssistantMessage(textMsg)
  precondition(c4.name == "done" && c4.arguments["reply"] == "已切换到第一个标签页", "Plain text parse failed: \(c4)")

  // 5. KeyMap resolution
  let k1 = KeyMap.resolve("1", modifiers: ["cmd"])
  precondition(k1?.0 == 18 && k1?.1.contains(.maskCommand) == true, "cmd+1 failed")
  let k2 = KeyMap.resolve("cmd+t", modifiers: [])
  precondition(k2?.0 == 17 && k2?.1.contains(.maskCommand) == true, "cmd+t failed")
  let k3 = KeyMap.resolve("tab", modifiers: ["ctrl", "shift"])
  precondition(k3?.0 == 48 && k3?.1.contains(.maskControl) == true && k3?.1.contains(.maskShift) == true, "ctrl+shift+tab failed")

  // 6. Natural speech passes through without rigid prefix whitelist
  precondition(SpeechCommand.parse("打开第一个 tab 页。") == "打开第一个 tab 页。", "Natural speech rejected")
  precondition(SpeechCommand.parse("帮我刷新一下当前页面") == "帮我刷新一下当前页面", "Natural speech rejected")
  precondition(SpeechCommand.parse("在谷歌里搜一下今天深圳天气") == "在谷歌里搜一下今天深圳天气", "Natural speech rejected")
  precondition(SpeechCommand.parse("。") == nil, "Punctuation noise should be rejected")

  print("PASS SmartAgent32 6/6")
 }
}
