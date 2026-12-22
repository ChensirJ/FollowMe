import Foundation
struct VoiceGate {
 var floor:Float = -64
 var attack=0,tail=0,age=0
 var active=false
 var first:Float = -90,previous:Float = -90
 var seen=0,steady=0
 var cutoff:Float {min(-34,max(-56,floor+10))}
 mutating func tick(_ level:Float){
  seen+=1
  steady=abs(previous-level)<1.2 ? steady+1:0
  if !active && steady>=3 && level < -35 {floor=level;attack=0}
  defer{previous=level}
  if !active{
   if level>cutoff{if attack==0{first=level};attack+=1}else{attack=0;floor += 0.12*(max(-85,level)-floor)}
   if attack>=2 && (abs(level-first)>1.2 || seen>attack || level > -35){active=true;age=attack}
  }else{
   age+=1
   tail=level>cutoff-4 ? 0:tail+1
  }
 }
 var finished:Bool{active && tail>=10}
 // 16 kHz mono PCM: remove low-frequency rumble, gently attenuate quiet
 // frames and apply bounded peak gain. Preserve the RIFF container.
 static func clean(_ d:Data)->Data{
  var p=12
  while p+8<=d.count && d[p..<p+4] != Data("data".utf8){
   var size=0
   for k in 0..<4{size |= Int(d[p+4+k]) << (8*k)}
   p+=8+size+size%2
  }
  p+=8
  guard p<d.count,(d.count-p)%2==0 else{return d}
  var out=d,x:Float=0,y:Float=0,peak:Float=1,env:Float=0
  var samples=[Float]();samples.reserveCapacity((d.count-p)/2)
  for i in stride(from:p,to:d.count,by:2){
   let v=Float(Int16(bitPattern:UInt16(d[i]) | (UInt16(d[i+1])<<8)))
   y=0.968*(y+v-x);x=v
   env=max(abs(y),env*0.999)
   let a=y*min(1,0.4+env/210)
   peak=max(peak,abs(a));samples.append(a)
  }
  let gain=min(6,28000/peak)
  out.withUnsafeMutableBytes{(bytes:UnsafeMutableRawBufferPointer) in
  for (i,v) in samples.enumerated(){
   let n=Int16(clamping:Int(v*gain))
   bytes[p+2*i]=UInt8(truncatingIfNeeded:n);bytes[p+2*i+1]=UInt8(truncatingIfNeeded:n>>8)
  }
  }
  return out
 }
}
