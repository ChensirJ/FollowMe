import Foundation
import AppKit
import Vision
import CoreImage
@MainActor final class Benchmark:NSObject {
    var clicks=0
    @objc func increment(){clicks+=1}
    static func run(_ desk:Desk,folder:URL) async{
        let target=Benchmark()
        let button=NSButton(title:"去设置",target:target,action:#selector(increment))
        let testMode=ProcessInfo.processInfo.environment["FOLLOWME_TEST"] ?? "all"
        func log(_ line:String){print(line);fflush(stdout)}
        func ms(_ t:Double)->Int{Int((ProcessInfo.processInfo.systemUptime-t)*1000)}
        func clock()->Double{ProcessInfo.processInfo.systemUptime}
        func clean(_ s:String)->String{s.lowercased().filter{$0.isLetter || $0.isNumber}}
        do{
            log("engine=Ollama pid=\(getpid())")
            var errors=0
            if testMode != "vision"{
                for i in 0...3{
                    for (file,expected) in [("a","先打开计算器然后打开日历"),("b","改成打开词典"),("c","停止"),("test","open safari")] {
                        let data=try Data(contentsOf:folder.appendingPathComponent(file+".wav"))
                        let t=clock()
                        let answer=try await Local.hear(data)
                        let ok=clean(answer)==clean(expected)
                        if !ok{errors+=1}
                        log("asr\t\(i)\t\(ms(t))\t\(ok)\t\(file) \(answer)")
                    }
                }
            }
            if testMode != "asr"{
                let img=try Data(contentsOf:folder.appendingPathComponent("Preview.png"))
                let feed=Feed()
                guard let ci=CIImage(data:img) else{exit(4)}
                for i in 0...3{
                    for action in [false,true]{
                        let start=clock()
                        feed.q.sync{feed.ingest(ci)}
                        try await feed.settle()
                        let (pic,_)=try await feed.snapshot()
                        let req=VNRecognizeTextRequest();req.recognitionLevel = .fast
                        try VNImageRequestHandler(data:pic).perform([req])
                        let words=(req.results ?? []).compactMap{$0.topCandidates(1).first?.string}.joined(separator:" ")
                        let t=clock()
                        let move=try await desk.decide(action ? "点击去设置按钮":"只观察，回答右边按钮上的文字。",[],"演示",action ? ["0:AXButton 文件夹","1:AXButton 去设置","OCR "+words]:["OCR "+words],pic)
                        let infer=ms(t)
                        let prior=target.clicks
                        if action && move.action=="click" && move.value=="1"{button.performClick(nil)}
                        let ok=action ? target.clicks==prior+1 : move.action=="done" && move.value.contains("去设置")
                        if !ok{errors+=1}
                        log("\(action ? "action":"vision")\t\(i)\t\(ms(start))\t\(ok)\tmodel=\(infer) \(move.action) \(move.value.prefix(60))")
                    }
                }
            }
            log("errors=\(errors)");exit(errors==0 ? 0:2)
        }catch{log("ERROR "+error.localizedDescription);exit(1)}
    }
}
