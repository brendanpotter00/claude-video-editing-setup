// Cameras, light and extra props. See ../props.md for how to call each one.
import SceneKit
import simd

func cam(_ s: Scene, _ p: V3, _ t: V3, _ fov: Float, ap: Float = 0.03, focus: V3? = nil) {
    s.camPos = p; s.target = t; s.fov = fov; s.aperture = ap; if let f = focus { s.focus = simd_dot(f - p, simd_normalize(t - p)) }
}
func world(_ seed: Float) -> (Scene, Kit) { // warm late light on the tabletop
    let s = Scene(); let k = Kit(s); s.seed = seed; s.fogBase = 0; s.fogLow = 0; s.fogNoise = 0
    s.skyT = hex(0x8fb4cc); s.skyM = hex(0xf6d3ae); s.skyB = hex(0xb79d8c); s.sunCol = V3(1.0, 0.78, 0.54) * 3.0; s.sunDir = simd_normalize(V3(-0.65, 0.62, 0.55)); s.sunSoft = 0.10
    return (s, k)
}
// flat felt or card shapes, built in the xy plane and facing +z
func disc(_ s: Scene, _ r: Float, _ m: M4, _ mat: Int, h: Float = 0.014, sx: Float = 1, seg: Int = 22) { s.lathe([(r, 0), (r, h), (0, h)], m * S(sx, 1, 1) * RX(90), mat, seg: seg, sharp: true) }
func plate(_ s: Scene, _ p: [SIMD2<Float>], _ m: M4, _ mat: Int, h: Float = 0.014) { // convex outline, any winding
    let n = p.count; var c = SIMD2<Float>(0, 0); for q in p { c += q / Float(n) }; let nm = s.nmat(m)
    for i in 0..<n { let a = p[i], b = p[(i + 1) % n]; s.tri(m, nm, [V3(c.x, c.y, h), V3(a.x, a.y, h), V3(b.x, b.y, h)], [V3(0, 0, 1), V3(0, 0, 1), V3(0, 0, 1)], mat, 0); s.quad(V3(a.x, a.y, 0), V3(b.x, b.y, 0), V3(b.x, b.y, h), V3(a.x, a.y, h), m, mat) }
}
func mallet(_ k: Kit, _ m: M4) { k.s.tube(pt(m, V3(0, 0, 0)), pt(m, V3(0, 0.55, 0)), 0.032 * simd_length(dirv(m, V3(0, 1, 0))), k.woodD); k.s.box(0.40, 0.20, 0.20, m * T(0, 0.60, 0), k.amber, r: 0.03) }
func brush(_ k: Kit, _ a: V3, _ b: V3, tip: Int, _ q: Float = 1) { // handle end a, tip end b
    let d = simd_normalize(b - a); k.s.tube(a, b - d * 0.20 * q, 0.021 * q, k.woodD); k.s.tube(b - d * 0.20 * q, b - d * 0.10 * q, 0.027 * q, k.steel); let r = M4(simd_quatf(from: V3(0, 1, 0), to: d)); k.s.lathe([(0.026, 0), (0.040, 0.05), (0.028, 0.12), (0, 0.17)], T(b - d * 0.10 * q) * r * S(q), tip, seg: 24)
}
func easel(_ k: Kit, _ m: M4, stage: Int = 0) { // faces +z
    let s = k.s; for sx in [Float(-1), 1] { s.tube(pt(m, V3(sx * 0.50, 0.03, 0.16)), pt(m, V3(sx * 0.16, 2.05, -0.12)), 0.033, k.woodD) }; s.tube(pt(m, V3(0, 0.03, -0.75)), pt(m, V3(0, 1.95, -0.14)), 0.033, k.woodD); s.box(1.12, 0.07, 0.16, m * T(0, 0.66, 0.13), k.wood, r: 0.015)
    let c = m * T(0, 1.22, 0.06) * RX(-7.5); s.box(1.12, 1.04, 0.06, c, k.cream, r: 0.012); let f = c * T(0, 0, 0.032)
    let sky = s.mat(hex(0x7fc0d6), rough: 0.9), sea = s.mat(hex(0x2f7f9c), rough: 0.9), sun = s.mat(hex(0xf6b63c), rough: 0.9), hull = s.mat(cRust, rough: 0.9)
    s.box(1.0, 0.92, 0.012, f, sky, r: 0.004); s.box(1.0, 0.32, 0.016, f * T(0, -0.30, 0.001), sea, r: 0.004); disc(s, 0.13, f * T(0.27, 0.24, 0.004), sun)
    if stage == 0 { plate(s, [SIMD2(-0.32, -0.14), SIMD2(0.20, -0.14), SIMD2(0.10, -0.28), SIMD2(-0.22, -0.28)], f * T(0, 0, 0.010), hull); plate(s, [SIMD2(-0.09, -0.11), SIMD2(-0.09, 0.32), SIMD2(0.20, -0.11)], f * T(0, 0, 0.010), k.white); plate(s, [SIMD2(-0.13, -0.11), SIMD2(-0.13, 0.22), SIMD2(-0.31, -0.11)], f * T(0, 0, 0.010), k.white) }
}
func palette(_ k: Kit, _ m: M4) { disc(k.s, 0.21, m, k.wood, h: 0.03, sx: 1.25, seg: 32); let cs: [V3] = [hex(0xe5484d), hex(0xf6b63c), hex(0x3b86c4), hex(0x5a9a4a), hex(0xf3ead8)]; for (i, c) in cs.enumerated() { let a = Float(i) * 0.85 + 0.3; disc(k.s, 0.042, m * T(0.165 * cos(a), 0.125 * sin(a), 0.03), k.s.mat(c, rough: 0.25), h: 0.022, seg: 16) } }
func bubble(_ k: Kit, _ m: M4, _ q: Float, tail: Float, lines: V3?, words: String = "no way!", size: Float = 0.33) { // an angry comment cut from red felt
    let s = k.s; let red = s.mat(hex(0xd8363c), rough: 0.95, tex: .felt, scale: 0.5), b = m * S(q)
    s.box(1.50, 0.60, 0.11, b, red, r: 0.055); let r = b * T(tail * 0.42, -0.27, -0.045); plate(s, [SIMD2(-0.13, 0.04), SIMD2(0.13, 0.04), SIMD2(tail * 0.16, -0.25)], r, red, h: 0.09)
    s.text(words, size: size, depth: 0.035, b * T(0, 0, 0.05), k.letter)
    if let d = lines { let e = simd_normalize(d); for i in 0..<3 { let o = pt(b, V3(0, (Float(i) - 1) * 0.19, 0)) + e * (0.88 + 0.05 * Float(i % 2)) * q; s.tube(o, o + e * (0.34 - 0.12 * Float(abs(i - 1))) * q, 0.020 * q, red) } }
}
let junk: [UInt32] = [0xc65b8e, 0x7fae4b, 0x7a62b5, 0xc98b3c, 0x4b8fa6, 0xb9534b, 0x8f9aa3, 0xa9a24a]
final class Junk { // a small upright video with a cheap picture and a play button, front and back
    let k: Kit, bg: [Int], w: Int, y: Int, r: Int, b: Int, p: Int, fr: Int
    init(_ k: Kit) { self.k = k; let s = k.s; bg = junk.map { let c = hex($0), g = simd_dot(c, V3(0.3, 0.6, 0.1)); return s.mat(mix(V3(g, g, g) * V3(0.95, 1, 1.06), c, 0.42) * 0.62, rough: 0.7) }; w = s.mat(hex(0xc9cbc8), rough: 0.6); y = s.mat(hex(0xb79c50), rough: 0.6); r = s.mat(hex(0x9c4a48), rough: 0.6); b = s.mat(hex(0x1f2329), rough: 0.6); p = s.mat(hex(0xb8928f), rough: 0.6); fr = s.mat(hex(0x2b3036), rough: 0.45) }
    func card(_ m: M4, _ i: Int) {
        let s = k.s; s.box(0.72, 1.16, 0.075, m, fr, r: 0.035); for side in 0..<2 { let f = m * RY(Float(side) * 180) * T(0, 0, 0.036); s.box(0.64, 1.08, 0.012, f, bg[(i * 5 + side) % bg.count], r: 0.004); let z = f * T(0, 0.12, 0.006)
            switch (i + side * 3) % 5 {
            case 0: disc(s, 0.23, z, y); for sx in [Float(-1), 1] { disc(s, 0.075, z * T(sx * 0.085, 0.06, 0.008), w); disc(s, 0.032, z * T(sx * 0.085, 0.05, 0.016), b) }; disc(s, 0.07, z * T(0, -0.11, 0.008), b)
            case 1: disc(s, 0.21, z, p); for sx in [Float(-1), 0, 1] { disc(s, 0.055, z * T(sx * 0.12, 0.05, 0.008), w); disc(s, 0.028, z * T(sx * 0.12, 0.05, 0.016), b) }; s.box(0.20, 0.035, 0.01, z * T(0, -0.10, 0.02), b, r: 0.003)
            case 2: plate(s, [SIMD2(-0.10, 0.22), SIMD2(0.10, 0.22), SIMD2(0.10, -0.04), SIMD2(-0.10, -0.04)], z, r); plate(s, [SIMD2(-0.22, -0.03), SIMD2(0.22, -0.03), SIMD2(0, -0.25)], z, r)
            case 3: for q in 0..<4 { s.box(0.46 - 0.09 * Float(q % 2), 0.07, 0.012, z * T(0, 0.17 - Float(q) * 0.12, 0), w, r: 0.004) }
            default: for sx in [Float(-1), 1] { plate(s, [SIMD2(sx * 0.18, 0.05), SIMD2(sx * 0.20, 0.27), SIMD2(sx * 0.04, 0.15)], z, w) }; disc(s, 0.19, z, w); for sx in [Float(-1), 1] { disc(s, 0.045, z * T(sx * 0.08, 0.04, 0.008), r) }; disc(s, 0.03, z * T(0, -0.05, 0.008), b) }
            let g = f * T(0, -0.36, 0.006); disc(s, 0.115, g, w); plate(s, [SIMD2(-0.035, 0.055), SIMD2(-0.035, -0.055), SIMD2(0.060, 0)], g * T(0, 0, 0.012), b) }
    }
}
func picture(_ k: Kit, _ m: M4) { // the one picture the machine makes, front and back
    let s = k.s; if k.hats["pf"] == nil { let cols: [(String, UInt32)] = [("pf", 0xf3ead8), ("sk", 0x46b7b4), ("ct", 0xf0893a), ("in", 0xf8cfa0), ("dk", 0x231c1a), ("wh", 0xffffff), ("gr", 0x4c8f55)]; for (n, c) in cols { k.hats[n] = s.mat(hex(c), rough: 0.75) } }
    func c(_ n: String) -> Int { k.hats[n]! }
    s.box(0.94, 0.94, 0.045, m, c("pf"), r: 0.012); for side in 0..<2 { let f = m * RY(Float(side) * 180) * T(0, 0, 0.0225); s.box(0.80, 0.80, 0.010, f, c("sk"), r: 0.003); s.box(0.80, 0.17, 0.014, f * T(0, -0.315, 0.001), c("gr"), r: 0.003); let z = f * T(0, -0.04, 0.007)
        for sx in [Float(-1), 1] { plate(s, [SIMD2(sx * 0.245, 0.06), SIMD2(sx * 0.235, 0.33), SIMD2(sx * 0.05, 0.20)], z, c("ct")) }; disc(s, 0.25, z, c("ct"), sx: 1.08, seg: 32); disc(s, 0.105, z * T(0, -0.10, 0.006), c("in"), sx: 1.35)
        for sx in [Float(-1), 1] { disc(s, 0.066, z * T(sx * 0.105, 0.045, 0.006), c("wh")); disc(s, 0.036, z * T(sx * 0.095, 0.04, 0.012), c("dk")) }; disc(s, 0.028, z * T(0, -0.055, 0.012), c("dk")); s.box(0.10, 0.018, 0.008, z * T(0, -0.125, 0.022), c("dk"), r: 0.002) }
}
// a big white machine with a screen, three lamps and a slot, facing +z. 2.7 wide, 3.9 high. Pictures come out near pt(m, V3(0.25, 1.62, 1.1)).
func vending(_ k: Kit, _ m: M4, screen: [String], size: Float = 0.215, name: String = "AI") {
    let s = k.s; s.box(2.7, 3.75, 1.7, m * T(0, 2.02, 0), k.white, r: 0.16); for x in [Float(-1), 1] { s.box(0.4, 0.2, 1.3, m * T(x, 0.10, 0), k.rubber, r: 0.05) }
    s.box(2.2, 1.18, 0.08, m * T(0, 3.05, 0.84), k.joint, r: 0.07); s.box(2.04, 1.02, 0.05, m * T(0, 3.05, 0.87), k.screen, r: 0.04); for (i, t) in screen.enumerated() { s.text(t, size: size, depth: 0.012, m * T(0, 3.02 + (Float(screen.count - 1) / 2 - Float(i)) * size * 1.5, 0.90), k.code) }
    for (i, c) in [k.cyanE, k.amberE, k.cyanE].enumerated() { s.ball(0.075, m * T(-0.85 + Float(i) * 0.22, 2.24, 0.86), c) }; s.box(1.36, 0.52, 0.12, m * T(0.25, 1.66, 0.85), k.joint, r: 0.05); s.box(1.16, 0.32, 0.06, m * T(0.25, 1.66, 0.90), k.dark, r: 0.03)
    s.text(name, size: 0.40, depth: 0.05, m * T(0.92, 0.95, 0.84), k.cyanE)
}
// a red push button on a stand, its top at 1.14. Its foot is at the origin of m.
func pushButton(_ k: Kit, _ m: M4) { let s = k.s; s.cyl(0.36, 0.10, m * T(0, 0.05, 0), k.joint); s.cyl(0.13, 0.86, m * T(0, 0.45, 0), k.white); s.cyl(0.36, 0.13, m * T(0, 0.90, 0), k.white); s.cyl(0.27, 0.05, m * T(0, 0.98, 0), k.steel); s.lathe([(0.225, 0), (0.225, 0.075), (0.17, 0.125), (0, 0.14)], m * T(0, 1.0, 0), s.mat(hex(0xe0302f), rough: 0.25, emit: V3(0.25, 0.015, 0.01))) }
// a stool, its seat at 0.65
func stool(_ k: Kit, _ m: M4) { k.s.cyl(0.36, 0.10, m * T(0, 0.60, 0), k.wood); for q in 0..<3 { let a = Float(q) * 2.09 + 0.5; k.s.tube(pt(m, V3(0.30 * cos(a), 0.03, 0.30 * sin(a))), pt(m, V3(0.2 * cos(a), 0.56, 0.2 * sin(a))), 0.036, k.woodD) } }
// a sheet of card with words on it, facing +z, middle at the origin of m. Letters are in the units of the scene (0.2 reads well).
func sheet(_ k: Kit, _ m: M4, w: Float, h: Float, _ lines: [String], size: Float, ink: Int? = nil) { k.s.box(w, h, 0.03, m, k.paper, r: 0.01); for (i, t) in lines.enumerated() { k.s.text(t, size: size, depth: 0.015, m * T(0, (Float(lines.count - 1) / 2 - Float(i)) * size * 1.35, 0.015), ink ?? k.ink) } }
// a closed book lying flat, spine towards +z, its underside at y = 0. words go on the spine.
func book(_ k: Kit, _ m: M4, w: Float = 1.2, h: Float = 0.24, l: Float = 0.85, color: V3, words: String = "") { let s = k.s, c = s.mat(color, rough: 0.8, tex: .card, scale: 1); s.box(w * 0.96, h - 0.06, l * 0.96, m * T(0, h / 2, -0.01), k.paper, r: 0.01); for y in [Float(0.02), h - 0.02] { s.box(w, 0.04, l, m * T(0, y, 0), c, r: 0.012) }; s.box(w, h, 0.05, m * T(0, h / 2, l / 2 - 0.01), c, r: 0.02); if !words.isEmpty { s.text(words, size: h * 0.62, depth: 0.012, m * T(0, h / 2, l / 2 + 0.014), k.cream) } }
// a flat square cap with a tassel. Put it on a head: gradCap(k, k.head)  (k.head is set by the last worker, hat: nil is fine under it)
func gradCap(_ k: Kit, _ head: M4) { let s = k.s, c = s.mat(hex(0x1f2733), rough: 0.85, tex: .card, scale: 1), m = head * RX(9) * T(0, 0.30, 0); s.box(0.86, 0.05, 0.86, m * T(0, 0.07, 0) * RY(20), c, r: 0.015); s.cyl(0.24, 0.12, m, c); s.ball(0.035, m * T(0, 0.11, 0), k.amber); let e = pt(m, V3(0.36, 0.10, -0.30)); s.tube(pt(m, V3(0, 0.11, 0)), e, 0.014, k.amber); s.tube(e, e - V3(0, 0.22, 0), 0.020, k.amber) }
// a low heap: n flat things dropped inside radius r, higher in the middle. put gets a matrix lying flat, and its number.
func heap(n: Int, r: Float, h: Float, seed: Int = 41, _ put: (M4, Int) -> Void) { var g = RNG(seed); for i in 0..<n { let t = Float(i) / Float(n), a = g.r(0, 6.28), q = (0.2 + 0.8 * sqrt(g.f())) * (1 - 0.35 * t); put(T(r * q * cos(a), 0.03 + h * max(0, 1 - q) * t + 0.012 * Float(i % 5), r * q * sin(a)) * RY(g.r(-60, 60)) * RX(-90 + g.r(-9, 9)), i) } }
// a wooden floor and a painted wall behind it, at z = -2.7
func room(_ k: Kit, wall: V3 = hex(0x7fb0ac)) { let s = k.s, f = s.mat(hex(0xc8925a), rough: 0.6, tex: .wood, scale: 0.55); for i in 0..<16 { s.box(0.78, 0.2, 14, T(-6 + Float(i) * 0.8, -0.10, 0), f, r: 0.015) }; s.box(16, 14, 0.3, T(0, 6, -2.7), s.mat(wall, rough: 0.95, tex: .card, scale: 0.12)); s.box(16, 0.35, 0.08, T(0, 0.17, -2.52), k.cream, r: 0.02) }
// the hanging stage for the layout with the face: a plank floor 4.6 wide on four ropes. The floor is y = 0.
func stage(_ k: Kit) { let s = k.s; for i in 0..<8 { s.box(0.575, 0.15, 1.9, T(-2.03 + Float(i) * 0.58, -0.075, 0), i % 2 == 0 ? k.wood : k.amber, r: 0.025) }; for z in [Float(-0.7), 0.7] { s.box(4.6, 0.13, 0.16, T(0, -0.21, z), k.woodD, r: 0.03) }; for x in [Float(-2.20), 2.20] { for z in [Float(-0.72), 0.72] { s.tube(V3(x, -0.02, z), V3(x * 0.97, 9, z * 0.4), 0.024, k.cream); s.ball(0.06, T(x, 0.03, z), k.cream) } } }
// 0 before a, 1 after b, a soft start and stop between: for moves over time
func ease(_ t: Float, _ a: Float, _ b: Float) -> Float { let x = max(0, min(1, (t - a) / (b - a))); return x * x * (3 - 2 * x) }
// light and camera for the layout with the face: clear background, soft daylight, stage in the upper part of the frame (y 290 to 700)
func onStage(_ s: Scene) {
    s.cutout = true; s.skyT = hex(0xf2f1ee); s.skyM = hex(0xe6e3de); s.skyB = hex(0xa59d92); s.skyGain = 0.80; s.sunCol = V3(1, 0.93, 0.84) * 2.0; s.sunDir = simd_normalize(V3(-0.55, 0.75, 0.75)); s.sunSoft = 0.30
    cam(s, V3(0.30, 1.75, 17.3), V3(0.30, 1.75, 0), 32, ap: 0.05, focus: V3(0, 1, 0.3)); s.shift = 0.56
}
