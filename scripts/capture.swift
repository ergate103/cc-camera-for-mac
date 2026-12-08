// Continuity Camera로 근처 iPhone의 카메라를 띄우고, 찍힌 사진을 파일로 저장한 뒤 경로를 stdout에 출력한다.
// 사용: capture.sh [--scan] [--out DIR] [--timeout SEC]
// 종료 코드: 0 성공, 2 iPhone 못 찾음, 3 시간 초과(폰에서 취소 포함)
import AppKit

// 사진에는 개인정보가 많다. 새 파일은 0600, 새 폴더는 0700으로 만든다.
umask(0o077)

var scan = false, outDir = FileManager.default.currentDirectoryPath, timeout = 180.0
var args = CommandLine.arguments.dropFirst().makeIterator()
while let a = args.next() {
  switch a {
  case "--scan": scan = true
  case "--out": outDir = args.next() ?? outDir
  case "--timeout": timeout = Double(args.next() ?? "") ?? timeout
  default: FileHandle.standardError.write("unknown arg: \(a)\n".data(using: .utf8)!); exit(64)
  }
}

func fail(_ code: Int32, _ msg: String) -> Never {
  FileHandle.standardError.write((msg + "\n").data(using: .utf8)!); exit(code)
}

final class Receiver: NSView, NSServicesMenuRequestor {
  override var acceptsFirstResponder: Bool { true }
  override func validRequestor(forSendType s: NSPasteboard.PasteboardType?, returnType r: NSPasteboard.PasteboardType?) -> Any? {
    if let r, NSImage.imageTypes.contains(r.rawValue) { return self }
    return super.validRequestor(forSendType: s, returnType: r)
  }
  func readSelection(from pb: NSPasteboard) -> Bool {
    // JPEG·PDF는 그대로 저장하고, 그 밖의 형식(HEIC 등)은 Claude가 읽을 수 있게 JPEG로 바꾼다.
    let known: [(String, String)] = [("public.jpeg", "jpg"), ("com.adobe.pdf", "pdf")]
    var data: Data?, ext = "jpg"
    for (uti, e) in known { if let d = pb.data(forType: .init(uti)) { data = d; ext = e; break } }
    if data == nil, let img = NSImage(pasteboard: pb), let tiff = img.tiffRepresentation,
       let rep = NSBitmapImageRep(data: tiff) { data = rep.representation(using: .jpeg, properties: [.compressionFactor: 0.9]) }
    guard let data else { fail(1, "pasteboard had no image: \(pb.types ?? [])") }
    let f = DateFormatter(); f.dateFormat = "yyyyMMdd-HHmmss"
    let url = URL(fileURLWithPath: outDir).appendingPathComponent("iphone-\(f.string(from: Date())).\(ext)")
    do { try FileManager.default.createDirectory(atPath: outDir, withIntermediateDirectories: true); try data.write(to: url, options: .withoutOverwriting) }
    catch { fail(1, "write failed: \(error)") }
    print(url.path); exit(0)
  }
}

let app = NSApplication.shared
app.setActivationPolicy(.accessory)
// Continuity Camera 항목은 메인 메뉴에 importFromDeviceIdentifier 항목이 있어야 AppKit이 기기 목록을 채운다.
let mainMenu = NSMenu(), fileItem = NSMenuItem(), fileMenu = NSMenu(title: "File")
mainMenu.addItem(NSMenuItem()); mainMenu.addItem(fileItem); fileItem.submenu = fileMenu
let cam = NSMenuItem(title: "Import", action: nil, keyEquivalent: "")
cam.identifier = NSMenuItem.importFromDeviceIdentifier
fileMenu.addItem(cam); app.mainMenu = mainMenu

let win = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 260, height: 60), styleMask: [.titled], backing: .buffered, defer: false)
win.title = scan ? "iPhone 스캔 대기" : "iPhone 촬영 대기"
let recv = Receiver(frame: win.contentView!.bounds); win.contentView = recv

DispatchQueue.main.async {
  win.center(); win.makeKeyAndOrderFront(nil); win.makeFirstResponder(recv)
  app.activate(ignoringOtherApps: true)
  fileMenu.update()
  // 기기 목록은 비동기로 채워진다. 채워지면 첫 기기의 Take Photo(또는 Scan Documents)를 실행한다.
  let start = Date()
  Timer.scheduledTimer(withTimeInterval: 0.3, repeats: true) { t in
    if let sm = fileMenu.items.first?.submenu {
      sm.update()
      let actions = sm.items.enumerated().filter { $0.element.action == NSSelectorFromString("importFromDevice:") }
      // 기기 하나당 Take Photo, Scan Documents, Add Sketch 순서
      if actions.count >= 3 {
        t.invalidate()
        FileHandle.standardError.write("\(scan ? "Scan Documents" : "Take Photo") 요청, 폰에서 촬영하세요\n".data(using: .utf8)!)
        sm.performActionForItem(at: actions[scan ? 1 : 0].offset)
        DispatchQueue.main.asyncAfter(deadline: .now() + timeout) { fail(3, "timeout: \(Int(timeout))초 안에 사진이 오지 않았음(폰에서 취소했을 수 있음)") }
        return
      }
    }
    if Date().timeIntervalSince(start) > 8 { fail(2, "iPhone을 찾지 못함: 같은 Apple ID·Wi-Fi·Bluetooth 켜짐·폰 잠금 해제 확인") }
  }
}
app.run()
