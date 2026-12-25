import AppKit
import Security
import SwiftUI

enum BrainProvider: String, CaseIterable {
 case ollama
 case openai

 var label: String {
  switch self {
  case .ollama: return Language.pick("本地 Ollama（离线）", "Local Ollama (Offline)")
  case .openai: return Language.pick("OpenAI 兼容 API（云端/自建）", "OpenAI-Compatible API")
  }
 }
}

struct BrainConfig: Equatable {
 var provider: BrainProvider
 var ollamaURL: String
 var ollamaModel: String
 var openaiURL: String
 var openaiModel: String
 var apiKey: String

 static let defaultOllamaURL = "http://127.0.0.1:11434"
 static let defaultOllamaModel = "qwen3.5:4b"
 static let defaultOpenAIURL = "https://api.openai.com/v1"
 static let defaultOpenAIModel = "gpt-4o-mini"

 var activeModel: String { provider == .ollama ? ollamaModel : openaiModel }
 var activeEndpoint: String { provider == .ollama ? ollamaURL : openaiURL }

 static func load(_ db: UserDefaults = .standard) -> BrainConfig {
  let rawProvider = db.string(forKey: "followme.brain.provider") ?? BrainProvider.ollama.rawValue
  let provider = BrainProvider(rawValue: rawProvider) ?? .ollama
  return BrainConfig(
   provider: provider,
   ollamaURL: db.string(forKey: "followme.brain.ollamaURL") ?? defaultOllamaURL,
   ollamaModel: db.string(forKey: "followme.brain.ollamaModel") ?? defaultOllamaModel,
   openaiURL: db.string(forKey: "followme.brain.openaiURL") ?? defaultOpenAIURL,
   openaiModel: db.string(forKey: "followme.brain.openaiModel") ?? defaultOpenAIModel,
   apiKey: KeychainStore.read(account: "openai_api_key") ?? ""
  )
 }

 func save(_ db: UserDefaults = .standard) {
  db.set(provider.rawValue, forKey: "followme.brain.provider")
  db.set(ollamaURL.trimmingCharacters(in: .whitespacesAndNewlines), forKey: "followme.brain.ollamaURL")
  db.set(ollamaModel.trimmingCharacters(in: .whitespacesAndNewlines), forKey: "followme.brain.ollamaModel")
  db.set(openaiURL.trimmingCharacters(in: .whitespacesAndNewlines), forKey: "followme.brain.openaiURL")
  db.set(openaiModel.trimmingCharacters(in: .whitespacesAndNewlines), forKey: "followme.brain.openaiModel")
  KeychainStore.write(apiKey.trimmingCharacters(in: .whitespacesAndNewlines), account: "openai_api_key")
 }
}

enum KeychainStore {
 private static let service = "local.chenhao.FollowMe"

 static func read(account: String) -> String? {
  let query: [String: Any] = [
   kSecClass as String: kSecClassGenericPassword,
   kSecAttrService as String: service,
   kSecAttrAccount as String: account,
   kSecReturnData as String: true,
   kSecMatchLimit as String: kSecMatchLimitOne
  ]
  var result: AnyObject?
  guard SecItemCopyMatching(query as CFDictionary, &result) == errSecSuccess,
        let data = result as? Data else { return nil }
  return String(data: data, encoding: .utf8)
 }

 static func write(_ value: String, account: String) {
  let query: [String: Any] = [
   kSecClass as String: kSecClassGenericPassword,
   kSecAttrService as String: service,
   kSecAttrAccount as String: account
  ]
  SecItemDelete(query as CFDictionary)
  guard !value.isEmpty, let data = value.data(using: .utf8) else { return }
  var add = query
  add[kSecValueData as String] = data
  SecItemAdd(add as CFDictionary, nil)
 }
}

struct BrainToolCall: Equatable {
 let name: String
 let arguments: [String: String]
 let rawArguments: [String: Any]

 static func == (lhs: BrainToolCall, rhs: BrainToolCall) -> Bool {
  lhs.name == rhs.name && lhs.arguments == rhs.arguments
 }
}

enum Brain {
 typealias JSON = [String: Any]
 private static let session: URLSession = {
  let cfg = URLSessionConfiguration.default
  cfg.timeoutIntervalForRequest = 35
  return URLSession(configuration: cfg)
 }()

 static func chat(
  config: BrainConfig,
  messages: [JSON],
  tools: [JSON],
  imageBase64: String? = nil
 ) async throws -> BrainToolCall {
  switch config.provider {
  case .ollama:
   return try await callOllama(config: config, messages: messages, tools: tools, imageBase64: imageBase64)
  case .openai:
   return try await callOpenAI(config: config, messages: messages, tools: tools, imageBase64: imageBase64)
  }
 }

 static func testConnection(config: BrainConfig) async -> String {
  do {
   let call = try await chat(
    config: config,
    messages: [
     ["role": "system", "content": "You are a connection test. Reply with the done tool."],
     ["role": "user", "content": "Say ok"]
    ],
    tools: [
     [
      "type": "function",
      "function": [
       "name": "done",
       "description": "Finish the test",
       "parameters": [
        "type": "object",
        "properties": ["reply": ["type": "string"]],
        "required": ["reply"]
       ]
      ]
     ]
    ]
   )
   return Language.pick("连接成功 · ", "Connected · ") + config.activeModel + " (" + call.name + ")"
  } catch {
   return Language.pick("连接失败：", "Failed: ") + error.localizedDescription
  }
 }

 private static func callOllama(
  config: BrainConfig,
  messages: [JSON],
  tools: [JSON],
  imageBase64: String?
 ) async throws -> BrainToolCall {
  let base = config.ollamaURL.trimmingCharacters(in: CharacterSet(charactersIn: "/ "))
  guard let url = URL(string: base + "/api/chat") else {
   throw brainError("Ollama 地址无效")
  }
  var payloadMessages = messages
  if let imageBase64, !payloadMessages.isEmpty {
   var last = payloadMessages.removeLast()
   last["images"] = [imageBase64]
   payloadMessages.append(last)
  }
  let body: JSON = [
   "model": config.ollamaModel.isEmpty ? BrainConfig.defaultOllamaModel : config.ollamaModel,
   "stream": false,
   "think": false,
   "tools": tools,
   "messages": payloadMessages,
   "keep_alive": "15m",
   "options": ["temperature": 0.1, "num_ctx": 8192, "num_predict": 320]
  ]
  var req = URLRequest(url: url)
  req.httpMethod = "POST"
  req.timeoutInterval = 35
  req.setValue("application/json", forHTTPHeaderField: "Content-Type")
  req.httpBody = try JSONSerialization.data(withJSONObject: body)
  let (data, resp) = try await session.data(for: req)
  if let http = resp as? HTTPURLResponse, http.statusCode != 200 {
   let msg = String(data: data.prefix(180), encoding: .utf8) ?? "HTTP \(http.statusCode)"
   throw brainError("Ollama HTTP \(http.statusCode): \(msg)")
  }
  guard let obj = try JSONSerialization.jsonObject(with: data) as? JSON,
        let message = obj["message"] as? JSON else {
   throw brainError("Ollama 返回格式异常")
  }
  return parseAssistantMessage(message)
 }

 private static func callOpenAI(
  config: BrainConfig,
  messages: [JSON],
  tools: [JSON],
  imageBase64: String?
 ) async throws -> BrainToolCall {
  let base = config.openaiURL.trimmingCharacters(in: CharacterSet(charactersIn: "/ "))
  let endpoint = base.hasSuffix("/chat/completions") ? base : base + "/chat/completions"
  guard let url = URL(string: endpoint) else {
   throw brainError("API 地址无效")
  }
  guard !config.apiKey.isEmpty else {
   throw brainError("请先在模型设置中填写 API Key")
  }
  var payloadMessages = messages
  if let imageBase64, !payloadMessages.isEmpty {
   var last = payloadMessages.removeLast()
   let text = last["content"] as? String ?? ""
   last["content"] = [
    ["type": "text", "text": text],
    ["type": "image_url", "image_url": ["url": "data:image/jpeg;base64," + imageBase64]]
   ]
   payloadMessages.append(last)
  }
  let body: JSON = [
   "model": config.openaiModel.isEmpty ? BrainConfig.defaultOpenAIModel : config.openaiModel,
   "messages": payloadMessages,
   "tools": tools,
   "tool_choice": "auto",
   "temperature": 0.1,
   "max_tokens": 350
  ]
  var req = URLRequest(url: url)
  req.httpMethod = "POST"
  req.timeoutInterval = 35
  req.setValue("application/json", forHTTPHeaderField: "Content-Type")
  req.setValue("Bearer " + config.apiKey, forHTTPHeaderField: "Authorization")
  req.httpBody = try JSONSerialization.data(withJSONObject: body)
  let (data, resp) = try await session.data(for: req)
  if let http = resp as? HTTPURLResponse, http.statusCode != 200 {
   let msg = String(data: data.prefix(200), encoding: .utf8) ?? "HTTP \(http.statusCode)"
   throw brainError("API HTTP \(http.statusCode): \(msg)")
  }
  guard let obj = try JSONSerialization.jsonObject(with: data) as? JSON,
        let choices = obj["choices"] as? [JSON],
        let first = choices.first,
        let message = first["message"] as? JSON else {
   throw brainError("API 返回格式异常")
  }
  return parseAssistantMessage(message)
 }

 static func parseAssistantMessage(_ message: JSON) -> BrainToolCall {
  if let calls = message["tool_calls"] as? [JSON],
     let first = calls.first,
     let fn = first["function"] as? JSON,
     let name = fn["name"] as? String {
   let rawArgs = decodeArguments(fn["arguments"])
   return BrainToolCall(name: name, arguments: stringify(rawArgs), rawArguments: rawArgs)
  }
  let content = (message["content"] as? String ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
  if let parsed = parseFallbackJSON(content) {
   return parsed
  }
  return BrainToolCall(name: "done", arguments: ["reply": content.isEmpty ? "已完成" : content], rawArguments: ["reply": content])
 }

 private static func decodeArguments(_ raw: Any?) -> JSON {
  if let dict = raw as? JSON { return dict }
  if let str = raw as? String, let data = str.data(using: .utf8),
     let dict = try? JSONSerialization.jsonObject(with: data) as? JSON {
   return dict
  }
  return [:]
 }

 private static func stringify(_ dict: JSON) -> [String: String] {
  var out = [String: String]()
  for (k, v) in dict {
   if let arr = v as? [Any] {
    out[k] = arr.map { String(describing: $0) }.joined(separator: ",")
   } else {
    out[k] = String(describing: v)
   }
  }
  return out
 }

 private static func parseFallbackJSON(_ content: String) -> BrainToolCall? {
  var candidate = content
  if let start = candidate.range(of: "{"), let end = candidate.range(of: "}", options: .backwards), start.lowerBound < end.upperBound {
   candidate = String(candidate[start.lowerBound..<end.upperBound])
  }
  guard let data = candidate.data(using: .utf8),
        let obj = try? JSONSerialization.jsonObject(with: data) as? JSON else { return nil }
  if let name = (obj["tool"] as? String) ?? (obj["name"] as? String) ?? (obj["action"] as? String) {
   let args = decodeArguments(obj["arguments"] ?? obj["args"] ?? obj)
   return BrainToolCall(name: name, arguments: stringify(args), rawArguments: args)
  }
  return nil
 }

 private static func brainError(_ msg: String) -> NSError {
  NSError(domain: "FollowMe.Brain", code: 1, userInfo: [NSLocalizedDescriptionKey: msg])
 }
}

@MainActor final class BrainSettingsModel: ObservableObject {
 @Published var config: BrainConfig = BrainConfig.load()
 @Published var testStatus: String = ""
 @Published var testing: Bool = false
}

struct BrainSettingsView: View {
 @ObservedObject var model: BrainSettingsModel
 let onClose: () -> Void

 var body: some View {
  VStack(alignment: .leading, spacing: 14) {
   HStack {
    Text(Language.pick("FollowMe 模型设置", "FollowMe Model Settings"))
     .font(.headline)
    Spacer()
    Text(model.config.provider == .ollama ? "Offline" : "API")
     .font(.caption.bold())
     .padding(.horizontal, 8).padding(.vertical, 3)
     .background(model.config.provider == .ollama ? Color.mint.opacity(0.2) : Color.blue.opacity(0.2), in: Capsule())
   }

   Picker(Language.pick("推理后端", "Backend"), selection: $model.config.provider) {
    ForEach(BrainProvider.allCases, id: \.self) { p in
     Text(p.label).tag(p)
    }
   }
   .pickerStyle(.segmented)

   if model.config.provider == .ollama {
    VStack(alignment: .leading, spacing: 8) {
     Text(Language.pick("Ollama 地址", "Ollama URL")).font(.caption).foregroundStyle(.secondary)
     TextField("http://127.0.0.1:11434", text: $model.config.ollamaURL).textFieldStyle(.roundedBorder)
     Text(Language.pick("本地模型名称", "Local Model")).font(.caption).foregroundStyle(.secondary)
     TextField("qwen3.5:4b", text: $model.config.ollamaModel).textFieldStyle(.roundedBorder)
    }
   } else {
    VStack(alignment: .leading, spacing: 8) {
     HStack(spacing: 6) {
      Text(Language.pick("快捷预设：", "Presets:")).font(.caption).foregroundStyle(.secondary)
      Button("OpenAI") {
       model.config.openaiURL = "https://api.openai.com/v1"
       model.config.openaiModel = "gpt-4o-mini"
      }.buttonStyle(.bordered).controlSize(.small)
      Button("Gemini") {
       model.config.openaiURL = "https://generativelanguage.googleapis.com/v1beta/openai"
       model.config.openaiModel = "gemini-2.5-flash"
      }.buttonStyle(.bordered).controlSize(.small)
      Button("DeepSeek") {
       model.config.openaiURL = "https://api.deepseek.com/v1"
       model.config.openaiModel = "deepseek-chat"
      }.buttonStyle(.bordered).controlSize(.small)
     }
     Text("Base URL").font(.caption).foregroundStyle(.secondary)
     TextField("https://api.openai.com/v1", text: $model.config.openaiURL).textFieldStyle(.roundedBorder)
     Text("Model").font(.caption).foregroundStyle(.secondary)
     TextField("gpt-4o-mini", text: $model.config.openaiModel).textFieldStyle(.roundedBorder)
     Text("API Key").font(.caption).foregroundStyle(.secondary)
     SecureField("sk-...", text: $model.config.apiKey).textFieldStyle(.roundedBorder)
    }
   }

   if !model.testStatus.isEmpty {
    Text(model.testStatus)
     .font(.caption)
     .foregroundStyle(model.testStatus.contains("失败") || model.testStatus.contains("Failed") ? .orange : .mint)
     .lineLimit(2)
   }

   HStack {
    Button(model.testing ? Language.pick("测试中…", "Testing…") : Language.pick("测试连接", "Test Connection")) {
     model.testing = true
     model.testStatus = ""
     let snap = model.config
     Task {
      let res = await Brain.testConnection(config: snap)
      await MainActor.run {
       model.testStatus = res
       model.testing = false
      }
     }
    }.disabled(model.testing)
    Spacer()
    Button(Language.pick("取消", "Cancel")) { onClose() }
    Button(Language.pick("保存", "Save")) {
     model.config.save()
     onClose()
    }.keyboardShortcut(.defaultAction)
   }
  }
  .padding(18)
  .frame(width: 420)
 }
}

@MainActor final class SettingsWindowController {
 static let shared = SettingsWindowController()
 private var window: NSWindow?
 private let model = BrainSettingsModel()

 func show() {
  model.config = BrainConfig.load()
  model.testStatus = ""
  if let w = window {
   w.makeKeyAndOrderFront(nil)
   NSApp.activate(ignoringOtherApps: true)
   return
  }
  let w = NSWindow(
   contentRect: NSRect(x: 0, y: 0, width: 420, height: 320),
   styleMask: [.titled, .closable],
   backing: .buffered,
   defer: false
  )
  w.title = Language.pick("FollowMe 模型设置", "FollowMe Model Settings")
  w.isReleasedWhenClosed = false
  w.center()
  w.contentView = NSHostingView(rootView: BrainSettingsView(model: model) { [weak w] in
   w?.close()
  })
  window = w
  w.makeKeyAndOrderFront(nil)
  NSApp.activate(ignoringOtherApps: true)
 }
}
