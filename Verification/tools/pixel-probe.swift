import Foundation
import AppKit

guard CommandLine.arguments.count > 1 else { exit(2) }
let pathUCM = CommandLine.arguments[1]
guard let dataUCM = FileManager.default.contents(atPath: pathUCM),
      let repUCM = NSBitmapImageRep(data: dataUCM) else { exit(1) }
let widthUCM = repUCM.pixelsWide
let heightUCM = repUCM.pixelsHigh
print("SIZE: \(widthUCM)x\(heightUCM)")
func hexUCM(_ colorUCM: NSColor?) -> String {
    guard let colorUCM = colorUCM?.usingColorSpace(.sRGB) else { return "nil" }
    return String(format: "#%02X%02X%02X", Int(round(colorUCM.redComponent * 255)), Int(round(colorUCM.greenComponent * 255)), Int(round(colorUCM.blueComponent * 255)))
}
func scanUCM(_ labelUCM: String, _ yUCM: Int) {
    let xsUCM = [widthUCM / 2, widthUCM / 6, widthUCM * 5 / 6]
    let colorsUCM = xsUCM.map { hexUCM(repUCM.colorAt(x: $0, y: yUCM)) }
    print("\(labelUCM) y=\(yUCM): \(colorsUCM.joined(separator: " "))")
}
scanUCM("top", 0)
scanUCM("upper-third", heightUCM / 3)
scanUCM("center", heightUCM / 2)
scanUCM("lower-third", heightUCM * 2 / 3)
scanUCM("tabbar-icons", heightUCM - 130)
scanUCM("tabbar-body", heightUCM - 60)
scanUCM("home-indicator-area", heightUCM - 20)
scanUCM("bottom-edge", heightUCM - 2)
