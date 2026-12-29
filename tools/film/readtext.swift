// Reads the words in frames of a video with the Mac's own text reader. check.py compiles and calls it.
//   readtext VIDEO < requests     one a line: frame x y w h   (a part of the picture, in pixels of a 1080 x 1920 frame)
// Prints one JSON a line: {"f": frame, "crop": [..], "lines": [{"s": text, "c": sureness, "words": [{"s": word, "b": [x0, y0, x1, y1]}]}]}
import AVFoundation
import CoreImage
import Vision
setvbuf(stdout, nil, _IOLBF, 0)
struct Ask { let x, y, w, h: Double }
var asks: [Int: [Ask]] = [:]
while let l = readLine() { let p = l.split(separator: " ").compactMap { Double($0) }; if p.count == 5 { asks[Int(p[0]), default: []].append(Ask(x: p[1], y: p[2], w: p[3], h: p[4])) } }
let asset = AVURLAsset(url: URL(fileURLWithPath: CommandLine.arguments[1]))
let gate = DispatchSemaphore(value: 0); var found: AVAssetTrack?
Task { found = try? await asset.loadTracks(withMediaType: .video).first; gate.signal() }
gate.wait()
guard let track = found, let reader = try? AVAssetReader(asset: asset) else { fputs("cannot read the video\n", stderr); exit(1) }
let out = AVAssetReaderTrackOutput(track: track, outputSettings: [kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA])
out.alwaysCopiesSampleData = false; reader.add(out); reader.startReading()
let ctx = CIContext(), room = DispatchSemaphore(value: 8), all = DispatchGroup(), q = DispatchQueue(label: "read", attributes: .concurrent), print1 = DispatchQueue(label: "print")
var i = 0; let last = asks.keys.max() ?? -1
while i <= last, let b = out.copyNextSampleBuffer() {
  guard let px = CMSampleBufferGetImageBuffer(b) else { continue }
  if let list = asks[i] {
    let W = Double(CVPixelBufferGetWidth(px)), H = Double(CVPixelBufferGetHeight(px)), k = W / 1080, f = i
    guard let whole = ctx.createCGImage(CIImage(cvPixelBuffer: px), from: CGRect(x: 0, y: 0, width: W, height: H)) else { i += 1; continue }
    for a in list {
      room.wait(); all.enter()
      q.async {
        defer { room.signal(); all.leave() }
        autoreleasepool {
          guard let part = whole.cropping(to: CGRect(x: a.x * k, y: a.y * k, width: a.w * k, height: a.h * k)) else { return }
          let r = VNRecognizeTextRequest(); r.recognitionLevel = .accurate; r.usesLanguageCorrection = false; r.recognitionLanguages = ["en-US"]
          try? VNImageRequestHandler(cgImage: part).perform([r])
          let lines: [[String: Any]] = (r.results ?? []).compactMap { o in
            guard let c = o.topCandidates(1).first else { return nil }
            var words: [[String: Any]] = []
            for w in c.string.split(separator: " ") {
              guard let q = try? c.boundingBox(for: w.startIndex..<w.endIndex)?.boundingBox else { continue }
              words.append(["s": String(w), "b": [a.x + q.minX * a.w, a.y + (1 - q.maxY) * a.h, a.x + q.maxX * a.w, a.y + (1 - q.minY) * a.h].map { ($0 * 10).rounded() / 10 }])
            }
            return ["s": c.string, "c": (Double(c.confidence) * 100).rounded() / 100, "words": words]
          }
          if let d = try? JSONSerialization.data(withJSONObject: ["f": f, "crop": [a.x, a.y, a.w, a.h], "lines": lines]) { print1.sync { print(String(data: d, encoding: .utf8)!) } }
        }
      }
    }
  }
  i += 1
}
all.wait()
