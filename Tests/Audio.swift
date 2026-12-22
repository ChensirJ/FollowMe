import AppKit
import AVFoundation
extension Desk {
 func testAudio()async{
  for file in ["chain","c","b"] {
   do{
    if file != "chain"{
     let f=try AVAudioFile(forReading:URL(fileURLWithPath:CommandLine.arguments[1]+"/"+file+".wav"))
     let buf=AVAudioPCMBuffer(pcmFormat:f.processingFormat,frameCapacity:800)!
     var gate=VoiceGate()
     input="自主搜索本机应用 Calculator"
     startChain()
     let old=job!
     while !gate.active && f.framePosition<f.length{
      try f.read(into:buf,frameCount:800)
      let x=UnsafeBufferPointer(start:buf.floatChannelData![0],count:Int(buf.frameLength))
      gate.tick(10*log10(max(1e-10,x.reduce(Float(0)){$0+$1*$1}/Float(x.count))))
      try await Task.sleep(nanoseconds:50000000)
     }
     print("trigger",gate.active,f.framePosition/16)
     let running=busy
     if gate.active{cancel()}
     print("running",running,"cancelled",old.isCancelled)
     listening=false;loud=0;quiet=0
    }
    startChain(VoiceGate.clean(try Data(contentsOf:URL(fileURLWithPath:CommandLine.arguments[1]+"/"+file+".wav"))))
    await job?.value
    print(file,input,status,history.suffix(3),ws.frontmostApplication?.bundleIdentifier ?? "-")
   }catch{print(error)}
  }
  print("noise",SpeechCommand.parse("cara")==nil)
  let w=WebSession()
  do{
   let root=URL(fileURLWithPath:CommandLine.arguments[1]).deletingLastPathComponent()
   try await w.client.start(root.appendingPathComponent("Runtime"))
   try await w.load(root.appendingPathComponent("Tests/chrome.html"))
   webSession=w
   w.owner=ws.frontmostApplication?.processIdentifier
   print("webfront",ws.frontmostApplication?.bundleIdentifier ?? "-")
   if ws.frontmostApplication?.bundleIdentifier=="com.google.Chrome"{
    startChain(try Data(contentsOf:root.appendingPathComponent("Tests/web.wav")))
    await job?.value
    print("web",input,status,w.field)
   }
  }catch{print(error.localizedDescription)}
  await w.client.close()
  exit(0)
 }
}
