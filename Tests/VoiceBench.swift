import AVFoundation
extension Desk{
 func voiceBench() async throws{
  let samples=[("chain","打开计算器然后打开词典"),("b","改成打开词典"),("c","停止"),("web","点击开始测试然后点击测试内容输入框"),("a","先打开计算器然后打开日历")]
  await Local.warmVoice()
  for (j,pair) in samples.enumerated(){
   let (name,expected)=pair
   let url=URL(fileURLWithPath:CommandLine.arguments[1]+"/"+name+".wav")
   let f=try AVAudioFile(forReading:url)
   let buf=AVAudioPCMBuffer(pcmFormat:f.processingFormat,frameCapacity:800)!
   var db=[Float]()
   while f.framePosition<f.length{
    try f.read(into:buf,frameCount:800)
    let x=UnsafeBufferPointer(start:buf.floatChannelData![0],count:Int(buf.frameLength))
    db.append(10*log10(max(1e-10,x.reduce(Float(0)){$0+$1*$1}/Float(x.count))))
   }
   let original=try Data(contentsOf:url)
   for weak in [false,true]{
    var data=original
    if weak,let p=data.range(of:Data("data".utf8))?.upperBound{
     for i in stride(from:p+4,to:data.count-1,by:2){
      let x=Int16(bitPattern:UInt16(data[i]) | UInt16(data[i+1])<<8)/16
      data[i]=UInt8(truncatingIfNeeded:x);data[i+1]=UInt8(truncatingIfNeeded:x>>8)
     }
    }
    for mode in [j%2,1-j%2]{
     var gate=VoiceGate(),l=0,q=0,at=0,end=0
     for (i,v) in (db+Array(repeating:Float(-90),count:20)).enumerated(){
      let level=v-(weak ? 24:0)
      gate.tick(level)
      if level > -36{l+=1;q=0}else if l>=3{q+=1}else{l=0}
      if at==0 && (mode==0 ? l>=3:gate.active){at=(i+1)*50}
      if mode==0 ? q>=15:gate.finished{end=(i+1)*50;break}
     }
     var heard="",ms=0
     if at>0{
      let start=ProcessInfo.processInfo.systemUptime
      heard=try await Local.hear(mode==0 ? data:VoiceGate.clean(data))
      ms=Int((ProcessInfo.processInfo.systemUptime-start)*1000)
     }
     print(name,weak,mode,at,end,ms,heard.filter{$0.isLetter}==expected,heard,separator:"\t")
     fflush(stdout)
    }
   }
 }
}
}
