// Builds and renders. Run from this folder:
//   swiftc -O *.swift -o mini && ./mini full --draft          out/full.png, quick and grainy
//   ./mini full                                               out/full.png, final quality
//   ./mini full --draft --t0 0 --t1 2 --fps 12                out/full-0001.png and on: a moving shot, one picture per step
import Foundation
var a = Array(CommandLine.arguments.dropFirst())
func opt(_ n: String, _ d: String) -> String { if let i = a.firstIndex(of: n), i + 1 < a.count { let v = a[i + 1]; a.removeSubrange(i...(i + 1)); return v }; return d }
let draft = a.contains("--draft"); a.removeAll { $0 == "--draft" }
let w = Int(opt("--w", draft ? "540" : "1080"))!, spp = Int(opt("--spp", draft ? "96" : "1200"))!, out = opt("--out", "out"), t0 = Float(opt("--t0", "0"))!, t1 = Float(opt("--t1", "-1"))!, fps = Float(opt("--fps", "12"))!
try? FileManager.default.createDirectory(atPath: out, withIntermediateDirectories: true)
let r = try Renderer(shader: String(contentsOfFile: "trace.metal", encoding: .utf8))
let names = shots.map { $0.0 }; for n in a where n != "all" && !names.contains(n) { print("no shot called \(n). There are: \(names)"); exit(2) }
for (n, f) in shots where a.isEmpty || a.contains("all") || a.contains(n) {
    let steps = t1 > t0 ? Int((t1 - t0) * fps) : 1
    for i in 0..<steps { autoreleasepool {
        let t = Date(), s = f(t0 + Float(i) / fps), name = steps > 1 ? String(format: "%@-%04d", n, i + 1) : n
        if i == 0 { for (m, p) in s.marks { let q = s.onFrame(p), bad = q.x < 70 || q.x > (q.y > 840 ? 780 : 890) || q.y < 290 || q.y > 1250; print(String(format: "  %@ lands at x %.0f, y %.0f%@", m, q.x, q.y, bad ? "  <- OUTSIDE the clear area (x 70 to 890, or 780 below y 840; y 290 to 1250)" : "")) } }
        r.render(s, w: w, h: w * 16 / 9, spp: spp, to: URL(fileURLWithPath: "\(out)/\(name).png")); print(name, String(format: "%.1f s", Date().timeIntervalSince(t))) } }
}
