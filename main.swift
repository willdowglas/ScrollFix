// ScrollFix: inverte a rolagem apenas de mouses (roda "discreta"),
// deixando o trackpad (rolagem "contínua") intocado.
import Cocoa
import ApplicationServices

let logURL = FileManager.default.homeDirectoryForCurrentUser
    .appendingPathComponent("Library/Logs/ScrollFix.log")
func log(_ s: String) {
    let line = "\(Date()) \(s)\n"
    if let h = try? FileHandle(forWritingTo: logURL) {
        h.seekToEndOfFile(); h.write(line.data(using: .utf8)!); try? h.close()
    } else {
        try? line.write(to: logURL, atomically: true, encoding: .utf8)
    }
}

log("iniciado, pid \(getpid())")
let opts = [kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: true] as CFDictionary
if !AXIsProcessTrustedWithOptions(opts) {
    log("SEM permissão de Acessibilidade; aguardando...")
    while !AXIsProcessTrusted() { Thread.sleep(forTimeInterval: 2) }
}
log("permissão de Acessibilidade OK")

var tap: CFMachPort?
var logged = 0

let intFields: [CGEventField] = [.scrollWheelEventDeltaAxis1, .scrollWheelEventDeltaAxis2,
                                 .scrollWheelEventPointDeltaAxis1, .scrollWheelEventPointDeltaAxis2]
let fixedFields: [CGEventField] = [.scrollWheelEventFixedPtDeltaAxis1, .scrollWheelEventFixedPtDeltaAxis2]

func describe(_ e: CGEvent) -> String {
    "cont=\(e.getIntegerValueField(.scrollWheelEventIsContinuous)) " +
    "phase=\(e.getIntegerValueField(.scrollWheelEventScrollPhase)) " +
    "mom=\(e.getIntegerValueField(.scrollWheelEventMomentumPhase)) " +
    "d1=\(e.getIntegerValueField(.scrollWheelEventDeltaAxis1)) d2=\(e.getIntegerValueField(.scrollWheelEventDeltaAxis2)) " +
    "p1=\(e.getIntegerValueField(.scrollWheelEventPointDeltaAxis1)) p2=\(e.getIntegerValueField(.scrollWheelEventPointDeltaAxis2)) " +
    "f1=\(e.getDoubleValueField(.scrollWheelEventFixedPtDeltaAxis1)) f2=\(e.getDoubleValueField(.scrollWheelEventFixedPtDeltaAxis2))"
}

let callback: CGEventTapCallBack = { _, type, event, _ in
    if type == .tapDisabledByTimeout || type == .tapDisabledByUserInput {
        log("tap desativado pelo sistema (\(type.rawValue)); reativando")
        if let t = tap { CGEvent.tapEnable(tap: t, enable: true) }
        return Unmanaged.passUnretained(event)
    }
    guard type == .scrollWheel else { return Unmanaged.passUnretained(event) }
    let continuous = event.getIntegerValueField(.scrollWheelEventIsContinuous) != 0
    let before = logged < 300 ? describe(event) : ""
    if !continuous {
        // lê tudo antes de escrever: escrever um campo pode recalcular os outros
        let ints = intFields.map { event.getIntegerValueField($0) }
        let fixeds = fixedFields.map { event.getDoubleValueField($0) }
        for (f, v) in zip(fixedFields, fixeds) { event.setDoubleValueField(f, value: -v) }
        for (f, v) in zip(intFields, ints) { event.setIntegerValueField(f, value: -v) }
    }
    if logged < 300 {
        logged += 1
        log((continuous ? "IGNORADO " : "INVERTIDO ") + before + (continuous ? "" : "  =>  " + describe(event)))
    }
    return Unmanaged.passUnretained(event)
}

guard let t = CGEvent.tapCreate(tap: .cgSessionEventTap, place: .headInsertEventTap,
                                options: .defaultTap,
                                eventsOfInterest: CGEventMask(1 << CGEventType.scrollWheel.rawValue),
                                callback: callback, userInfo: nil) else {
    log("ERRO: não foi possível criar o event tap")
    exit(1)
}
tap = t
let src = CFMachPortCreateRunLoopSource(kCFAllocatorDefault, t, 0)
CFRunLoopAddSource(CFRunLoopGetCurrent(), src, .commonModes)
CGEvent.tapEnable(tap: t, enable: true)
log("ativo; event tap criado")
CFRunLoopRun()
