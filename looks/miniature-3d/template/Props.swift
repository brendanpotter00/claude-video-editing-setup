import SceneKit
import simd

// Colours. Amber = the person and their thinking. White and cyan = the machine. Red = danger only.
let cSlate = hex(0x5b6876), cSlateD = hex(0x3f4a57), cAmber = hex(0xf0a030), cPale = hex(0xe9eff2), cCyan = hex(0x35c4e4), cRed = hex(0xe5484d)
let cWood = hex(0xc99a63), cSkin = hex(0xe3bd8b), cRust = hex(0xb5452c), cNavy = hex(0x2b3a4f), cGrass = hex(0x86a864), cBrass = hex(0xd6934a)
let amberLight = V3(1.0, 0.56, 0.18), cyanLight = V3(0.22, 0.80, 1.0), warmWhite = V3(1.0, 0.80, 0.55)

struct Pose {
    var hip = V3(0, 0.62, 0), lean: Float = 0, twist: Float = 0, headPitch: Float = 0, headYaw: Float = 0, headRoll: Float = 0
    var footL = V3(-0.14, 0, 0), footR = V3(0.14, 0, 0), handL = V3(-0.40, 0.70, -0.04), handR = V3(0.40, 0.70, -0.04)
    var elbL = V3(-0.5, -0.4, 0.5), elbR = V3(0.5, -0.4, 0.5)
}
// The worker faces -z. Feet at y = 0. About 1.8 tall.
final class Kit {
    let s: Scene
    var skin = 0, trouser = 0, boot = 0, pale = 0, paleD = 0, dash = 0, dashLit = 0, amber = 0, wood = 0, woodD = 0, slate = 0, slateD = 0, white = 0, joint = 0, rubber = 0, brass = 0, brassD = 0, glass = 0, flame = 0, cyanE = 0, cyanDim = 0, screen = 0, code = 0, dark = 0, paper = 0, ink = 0, grass = 0, brick = 0, rust = 0, cream = 0, redM = 0, amberE = 0, letter = 0, steel = 0, letterD = 0
    var hats: [String: Int] = [:], bead = 0, thread = 0, blush = 0, head = matrix_identity_float4x4
    init(_ s: Scene) {
        self.s = s
        skin = s.mat(cSkin, rough: 0.5, tex: .wood, scale: 1.6); trouser = s.mat(hex(0x35455c), rough: 0.9, tex: .card, scale: 2); boot = s.mat(hex(0x5a3a26), rough: 0.55)
        pale = s.mat(cPale * 0.92, rough: 0.42, tex: .card, scale: 0.35); paleD = s.mat(hex(0xb7c3cb), rough: 0.5); dash = s.mat(hex(0x7f97a6), rough: 0.6); dashLit = s.mat(cCyan, rough: 0.5, emit: cyanLight * 1.6)
        amber = s.mat(hex(0xe39a34), rough: 0.5, tex: .wood, scale: 0.9); wood = s.mat(cWood, rough: 0.5, tex: .wood, scale: 1); woodD = s.mat(hex(0x80562f), rough: 0.55, tex: .wood, scale: 1)
        slate = s.mat(cSlate, rough: 0.85, tex: .card, scale: 0.5); slateD = s.mat(cSlateD, rough: 0.9, tex: .card, scale: 0.5)
        white = s.mat(hex(0xeef3f5), rough: 0.32); joint = s.mat(hex(0x39434e), rough: 0.4, metal: 0.3); rubber = s.mat(hex(0x23282e), rough: 0.75)
        brass = s.mat(cBrass, rough: 0.30, metal: 1, tex: .brushed); brassD = s.mat(hex(0x8f6424), rough: 0.36, metal: 1); steel = s.mat(hex(0xaab4bc), rough: 0.35, metal: 1)
        glass = s.mat(V3(0.97, 0.97, 0.95), glass: true); flame = s.mat(amberLight, emit: V3(1.0, 0.60, 0.20) * 5); cyanE = s.mat(cCyan, emit: cyanLight * 1.9); cyanDim = s.mat(cCyan, emit: cyanLight * 0.7)
        screen = s.mat(hex(0x16222e), rough: 0.25, emit: hex(0x16303f) * 0.5); code = s.mat(cPale, emit: hex(0xbfe4ee) * 1.6); dark = s.mat(hex(0x12161b), rough: 0.3)
        paper = s.mat(hex(0xf3ead8), rough: 0.9); ink = s.mat(hex(0x39414a), rough: 0.9); grass = s.mat(cGrass, rough: 1, tex: .felt, scale: 0.6); brick = s.mat(hex(0xe9dcc8), rough: 0.75, tex: .brick, scale: 0.34)
        rust = s.mat(cRust, rough: 0.6); cream = s.mat(hex(0xefe4cf), rough: 0.6); redM = s.mat(cRed, rough: 0.5); amberE = s.mat(cAmber, emit: V3(1.0, 0.58, 0.18) * 2.2); letter = s.mat(hex(0xfff6e2), rough: 0.6, emit: hex(0xfff0d0) * 0.35); letterD = s.mat(hex(0x2a2f36), rough: 0.7)
    }
    func beam(_ a: V3, _ b: V3, _ w: Float, _ h: Float, _ mat: Int, r: Float = 0.04, up: V3 = V3(0, 1, 0), ext: Float = 0) {
        let d = b - a, l = simd_length(d); let z = d / l; var x = simd_cross(up, z); if simd_length(x) < 1e-3 { x = V3(1, 0, 0) }; x = simd_normalize(x); let y = simd_cross(z, x)
        let m = M4(columns: (V4(x, 0), V4(y, 0), V4(z, 0), V4((a + b) / 2, 1))); s.box(w, h, l + ext, m, mat, r: r)
    }
    @discardableResult
    func worker(_ m: M4, jumper: V3 = cRust, hat: V3? = nil, face: Int = 0, nightcap: Bool = false, _ p: Pose = Pose()) -> (l: V3, r: V3) {
        let j = s.mat(jumper, rough: 0.95, tex: .knit, scale: 1), h = s.mat(hat ?? jumper * 0.62, rough: 0.95, tex: .knit, scale: 1.3)
        let B = m * T(p.hip) * RY(p.twist) * RX(-p.lean)
        s.lathe([(0, -0.03), (0.17, -0.03), (0.235, 0.0), (0.262, 0.06), (0.270, 0.18), (0.255, 0.34), (0.215, 0.47), (0.155, 0.555), (0.125, 0.60), (0.12, 0.64), (0, 0.645)], B, j)
        s.torus(0.245, 0.035, B * T(0, 0.02, 0), h); s.torus(0.115, 0.038, B * T(0, 0.61, 0), h)
        s.ball(0.20, B * S(1, 0.75, 1), trouser)
        let H = B * T(0, 0.62, 0) * RY(p.headYaw) * RX(-p.headPitch) * RZ(p.headRoll) * T(0, 0.25, 0)
        s.ball(0.275, H * S(1, 0.97, 1), skin, seg: 64); s.ball(0.045, H * T(0, -0.035, -0.285), skin)
        head = H; faceOn(H, face)
        if nightcap { // a long floppy cap that falls to one side
            s.lathe([(0.283, 0.0), (0.288, 0.06), (0.262, 0.15), (0.20, 0.24), (0.10, 0.31), (0, 0.33)], H * RX(9) * T(0, 0.035, 0), h); s.torus(0.275, 0.048, H * RX(9) * T(0, 0.045, 0), cream)
            var pr = V3(0.0, 0.24, 0.02); let pp: [V3] = [V3(0.10, 0.36, 0.05), V3(0.22, 0.38, 0.06), V3(0.33, 0.30, 0.06), V3(0.39, 0.16, 0.05), V3(0.40, 0.02, 0.03)]; var rr: Float = 0.19 * simd_length(dirv(m, V3(0, 1, 0))); for q in pp { s.tube(pt(H * RX(9), pr), pt(H * RX(9), q), rr, h); pr = q; rr *= 0.78 }; s.ball(0.085, H * RX(9) * T(0.40, -0.06, 0.03), cream)
        } else { s.lathe([(0.283, 0.0), (0.288, 0.06), (0.270, 0.15), (0.215, 0.235), (0.12, 0.29), (0, 0.305)], H * RX(9) * T(0, 0.035, 0), h); s.torus(0.275, 0.043, H * RX(9) * T(0, 0.045, 0), h); s.ball(0.062, H * RX(9) * T(0, 0.35, 0), h) }
        func arm(_ sh: V3, _ hand: V3, _ el: V3) -> V3 {
            let a = pt(B, sh); var c = pt(m, hand); let L: Float = 0.33 * simd_length(dirv(m, V3(0, 1, 0))); if simd_length(c - a) > 1.98 * L { c = a + simd_normalize(c - a) * 1.98 * L }; let d = simd_length(c - a); let half = min(d / 2, L * 0.999); let off = sqrt(max(0, L * L - half * half))
            var e = dirv(m, el); let ax = simd_normalize(c - a); e -= ax * simd_dot(e, ax); let k = simd_length(dirv(m, V3(0, 1, 0)))
            let mid = (a + c) / 2 + (simd_length(e) > 1e-4 ? simd_normalize(e) : V3(0, 0, 0)) * off
            s.tube(a, mid, 0.080 * k, j); s.tube(mid, c - ax * 0.05 * k, 0.070 * k, j); s.ball(0.084 * k, T(c - ax * 0.05 * k), h); s.ball(0.082 * k, T(c), skin); return c
        }
        func leg(_ hp: V3, _ f: V3) {
            let a = pt(B, hp), c = pt(m, f + V3(0, 0.10, 0)); let k = simd_length(dirv(m, V3(0, 1, 0))); let L: Float = 0.29 * k; let d = simd_length(c - a), half = min(d / 2, L * 0.999), off = sqrt(max(0, L * L - half * half))
            let mid = (a + c) / 2 + simd_normalize(dirv(m, V3(0, 0.1, -1))) * off
            s.tube(a, mid, 0.095 * k, trouser); s.tube(mid, c, 0.085 * k, trouser)
            s.box(0.185, 0.13, 0.30, m * T(f + V3(0, 0.065, -0.045)), boot, r: 0.055)
        }
        leg(V3(-0.12, 0, 0), p.footL); leg(V3(0.12, 0, 0), p.footR)
        return (arm(V3(-0.225, 0.47, 0), p.handL, p.elbL), arm(V3(0.225, 0.47, 0), p.handR, p.elbR))
    }
    // 0 open bead eyes, 1 asleep, 2 smiling, 3 sad, 4 startled. The head faces -z.
    func faceOn(_ H: M4, _ f: Int) {
        func on(_ x: Float, _ y: Float, _ o: Float = 0.0) -> V3 { let r: Float = 0.275 + o; let z = -sqrt(max(0, r * r - x * x - y * y)); return pt(H, V3(x, y * 0.97, z)) }
        let k = simd_length(dirv(H, V3(0, 1, 0))); if bead == 0 { bead = s.mat(hex(0x15120f), rough: 0.12); thread = s.mat(hex(0x4a2f22), rough: 0.9); blush = s.mat(hex(0xd98a68), rough: 0.8) }
        for sx in [Float(-1), 1] {
            if f == 1 { var q = on(sx * 0.055, -0.020, 0.004); for i in 1...6 { let t = Float(i) / 6; let n = on(sx * (0.055 + 0.095 * t), -0.020 - 0.034 * sin(t * .pi), 0.004); s.tube(q, n, 0.0105 * k, bead); q = n } }
            else { s.ball(0.031 * k, T(on(sx * 0.098, -0.012, 0.004)), bead, seg: 24) }
            if f >= 3 { let a = f == 3 ? on(sx * 0.055, 0.082, 0.006) : on(sx * 0.055, 0.080, 0.006), b = f == 3 ? on(sx * 0.150, 0.038, 0.006) : on(sx * 0.145, 0.088, 0.006); s.tube(a, b, 0.0125 * k, thread) }
            s.ball(0.040, H * T(pt(H.inverse, on(sx * 0.150, -0.095, -0.004))) * S(1, 0.75, 0.35), blush, seg: 24)
        }
        if f == 4 { s.ball(0.034, H * T(pt(H.inverse, on(0, -0.140, -0.002))) * S(0.85, 1.1, 0.4), bead, seg: 24); return }
        let w: Float = f == 2 ? 0.062 : (f == 3 ? 0.052 : 0.036), d: Float = f == 2 ? 0.028 : (f == 3 ? -0.030 : (f == 1 ? -0.006 : 0.012)); var q = on(-w, -0.115, 0.002); for i in 1...6 { let t = Float(i) / 6; let n = on(-w + 2 * w * t, -0.115 - d * sin(t * .pi), 0.002); s.tube(q, n, 0.0075 * k, thread); q = n }
    }
    // Hangs from its ring at the origin. open: 0 shut with a thin line of light, 1 open towards -z.
    func lantern(_ m: M4, open: Float = 1, power: Float = 3, fog: Float = 0.6, core: Bool = true, slitYaw: Float = 0) {
        let k = simd_length(dirv(m, V3(0, 1, 0)))
        s.torus(0.055, 0.010, m * T(0, -0.05, 0) * RX(90), brass)
        s.lathe([(0, -0.095), (0.035, -0.095), (0.045, -0.12), (0.06, -0.135), (0.13, -0.185), (0.158, -0.200), (0.158, -0.222), (0, -0.222)], m, brass)
        s.lathe([(0, -0.50), (0.142, -0.50), (0.160, -0.512), (0.160, -0.545), (0.135, -0.575), (0.150, -0.60), (0, -0.60)], m, brass)
        for i in 0..<4 { let a = Float(i) * .pi / 2 + .pi / 4; s.tube(pt(m, V3(0.140 * cos(a), -0.215, 0.140 * sin(a))), pt(m, V3(0.140 * cos(a), -0.505, 0.140 * sin(a))), 0.0095 * k, brass) }
        s.lathe([(0.118, -0.50), (0.118, -0.222)], m, glass, shadow: false)
        // angles run from +x to +z, so -z is 270 degrees
        let gap: Float = 5 + open * 175
        s.lathe([(0.126, -0.50), (0.126, -0.222)], m * RY(slitYaw), brassD, seg: 60, from: 270 + gap / 2, to: 270 + 360 - gap / 2)
        s.lathe([(0.129, -0.222), (0.129, -0.50)], m * RY(slitYaw), brass, seg: 60, from: 270 + gap / 2, to: 270 + 360 - gap / 2)
        if core { s.lathe([(0, -0.43), (0.030, -0.41), (0.038, -0.375), (0.022, -0.315), (0, -0.275)], m, flame, shadow: false); s.cyl(0.05, 0.06, m * T(0, -0.465, 0), brassD, shadow: false)
            s.light(pt(m, V3(0, -0.36, 0)), amberLight * power, radius: 0.045 * k, fog: fog) }
    }
    // The machine: a white arm on small tracks. m = its base, facing -z. wrist and aim in world space.
    func machine(_ m: M4, wrist: V3, aim: V3, grip: Float = 0.5, lamp: Float = 2, lampFog: Float = 0.6, spotHalf: Float = 0, up1: Float = 1.75, up2: Float = 1.65, holding: Bool = false, gripDir: V3 = V3(0, -1, 0), base: Bool = true) {
        let k = simd_length(dirv(m, V3(0, 1, 0)))
        if base {
            for x in [Float(-0.45), 0.45] {
                s.box(0.26, 0.34, 1.45, m * T(x, 0.17, 0), rubber, r: 0.16)
                for i in 0..<4 { s.cyl(0.115, 0.29, m * T(x, 0.17, -0.48 + Float(i) * 0.32) * RZ(90), paleD) }
                for i in 0..<14 { s.box(0.27, 0.02, 0.05, m * T(x, 0.345, -0.6 + Float(i) * 0.092), joint, r: 0.008) }
            }
            s.box(0.86, 0.26, 1.15, m * T(0, 0.42, 0), white, r: 0.09); s.box(0.88, 0.035, 0.9, m * T(0, 0.40, 0), cyanDim, r: 0.01); s.cyl(0.34, 0.14, m * T(0, 0.60, 0), joint); s.cyl(0.30, 0.26, m * T(0, 0.74, 0), white)
        }
        let sh = pt(m, V3(0, 0.98, 0)); let d = wrist - sh, L = simd_length(d); let a = up1 * k, b = up2 * k; let LL = min(L, (a + b) * 0.998)
        let x = (a * a - b * b + LL * LL) / (2 * LL), y = sqrt(max(0, a * a - x * x)); let ax = d / L; var up = V3(0, 1, 0) - ax * ax.y; up = simd_length(up) < 1e-3 ? V3(0, 0, 1) : simd_normalize(up); let el = sh + ax * x + up * y; let w = sh + ax * LL
        var side = simd_cross(ax, up); side = simd_normalize(side); let q = M4(simd_quatf(from: V3(0, 1, 0), to: side))
        beam(sh, el, 0.24 * k, 0.30 * k, white, r: 0.09 * k, up: up); beam(el, w, 0.19 * k, 0.22 * k, white, r: 0.07 * k, up: up)
        for (p, r, wd) in [(sh, Float(0.235), Float(0.42)), (el, 0.20, 0.36), (w, 0.135, 0.28)] { s.cyl(r * k, wd * k, T(p) * q, joint); s.cyl(r * 0.68 * k, (wd + 0.05) * k, T(p) * q, white); s.cyl(r * 0.25 * k, (wd + 0.07) * k, T(p) * q, cyanDim) }
        // lamp on the wrist
        let A = simd_normalize(aim - w); let qa = M4(simd_quatf(from: V3(0, 1, 0), to: A)); let lc = w + A * 0.17 * k + V3(0, 0.10 * k, 0)
        s.lathe([(0, -0.10), (0.09, -0.10), (0.125, -0.04), (0.150, 0.07), (0.150, 0.10), (0.122, 0.10), (0.118, 0.06), (0, 0.06)], T(lc) * qa * S(k), white); s.lathe([(0, 0.075), (0.112, 0.065)], T(lc) * qa * S(k), cyanE, shadow: false)
        if lamp > 0 { s.light(lc + A * 0.17 * k, cyanLight * lamp, radius: 0.07 * k, fog: lampFog, dir: A, half: spotHalf) }
        // gripper
        let G = simd_normalize(gripDir), qg = M4(simd_quatf(from: V3(0, -1, 0), to: G)); let gm = T(w) * qg * S(k)
        s.cyl(0.085, 0.22, gm * T(0, -0.16, 0), joint); s.box(0.42, 0.075, 0.13, gm * T(0, -0.27, 0), white, r: 0.03)
        for sx in [Float(-1), 1] { let ox = sx * (0.05 + 0.13 * grip); s.box(0.05, 0.27, 0.10, gm * T(ox, -0.42, 0), joint, r: 0.02); s.box(0.03, 0.12, 0.105, gm * T(ox - sx * 0.022, -0.49, 0), cyanDim, r: 0.01) }
    }
    func plank(_ m: M4, mine: Bool = false, seed: Int, lit: Bool = false, w: Float = 2.2, l: Float = 0.56) {
        var g = RNG(seed); s.box(w, 0.13, l, m * T(0, -0.065, 0), mine ? amber : pale, r: 0.03)
        if mine { for x in [-w * 0.42, w * 0.42] { s.cyl(0.035, 0.02, m * T(x, 0.004, 0.1), brassD); s.cyl(0.035, 0.02, m * T(x, 0.004, -0.1), brassD) } ; return }
        var x = -w * 0.42 + Float(Int(g.f() * 3.99)) * 0.17
        for _ in 0..<3 { let d = g.r(0.16, 0.52); if x + d > w * 0.43 { break }; s.box(d, 0.022, 0.075, m * T(x + d / 2, 0.004, 0), lit ? dashLit : dash, r: 0.01); x += d + 0.09 }
    }
    func bridge(z0: Float, z1: Float, x: Float = 0, y: Float = 0, seed: Int = 1, lit: Bool = false, w: Float = 2.2) {
        var z = z0, i = seed; while z > z1 { plank(T(x, y, z), seed: i, lit: lit, w: w); z -= 0.62; i += 1 }
        for sx in [-w * 0.33, w * 0.33] { s.box(0.10, 0.12, z0 - z1 + 0.3, T(x + sx, y - 0.19, (z0 + z1) / 2 + 0.2), paleD, r: 0.02) }
    }
    func path(_ f: (Float) -> V3, n: Int, seed: Int = 3, w: Float = 2.2, lit: Bool = false) {
        for i in 0..<n { let t = (Float(i) + 0.5) / Float(n); let p = f(t), d = simd_normalize(f(min(1, t + 0.004)) - f(max(0, t - 0.004))); let x = simd_normalize(simd_cross(d, V3(0, 1, 0))), y = simd_cross(x, d)
            let m = M4(columns: (V4(x, 0), V4(y, 0), V4(-d, 0), V4(p, 1))); plank(m, seed: seed + i, lit: lit, w: w); for sx in [-w * 0.33, w * 0.33] { s.box(0.09, 0.11, 0.66, m * T(sx, -0.19, 0), paleD, r: 0.02) } }
    }
    func desk(_ m: M4, on: Bool = true, lampOn: Bool = true, mug: Bool = true, lampPower: Float = 1.2) {
        s.box(1.7, 0.08, 0.80, m * T(0, 0.82, 0), wood, r: 0.025); for x in [Float(-0.76), 0.76] { for z in [Float(-0.32), 0.32] { s.box(0.07, 0.78, 0.07, m * T(x, 0.40, z), woodD, r: 0.015) } }; s.box(1.5, 0.12, 0.03, m * T(0, 0.72, -0.34), woodD, r: 0.01)
        // the monitor faces +z, where the chair is
        s.box(0.95, 0.60, 0.05, m * T(0.08, 1.28, -0.20), joint, r: 0.03); s.box(0.88, 0.53, 0.02, m * T(0.08, 1.28, -0.168), on ? screen : dark, r: 0.01); s.box(0.07, 0.2, 0.04, m * T(0.08, 0.93, -0.22), joint); s.box(0.34, 0.025, 0.2, m * T(0.08, 0.872, -0.2), joint)
        if on { var g = RNG(5); for r in 0..<6 { var x: Float = -0.30 + Float(Int(g.f() * 2.99)) * 0.07; for _ in 0..<2 { let d = g.r(0.07, 0.24); s.box(d, 0.026, 0.01, m * T(0.08 + x + d / 2, 1.48 - Float(r) * 0.078, -0.155), code, r: 0.004); x += d + 0.04 } } }
        s.box(0.55, 0.03, 0.18, m * T(0.08, 0.876, 0.15), paleD, r: 0.012)
        // lamp
        let a = pt(m, V3(-0.66, 0.88, -0.1)), b = pt(m, V3(-0.74, 1.28, -0.12)), c = pt(m, V3(-0.48, 1.55, -0.04)); s.cyl(0.12, 0.035, m * T(-0.66, 0.878, -0.1), rust); s.tube(a, b, 0.016, steel); s.tube(b, c, 0.016, steel)
        s.lathe([(0.03, 0.10), (0.05, 0.08), (0.15, -0.08), (0.143, -0.08), (0.04, 0.07)], m * T(-0.44, 1.54, -0.02) * RZ(20), rust); s.ball(0.045, m * T(-0.42, 1.48, -0.02), lampOn ? flame : cream, shadow: false)
        if lampOn { s.light(pt(m, V3(-0.41, 1.41, 0)), warmWhite * lampPower, radius: 0.05, fog: 0.15) }
        if mug { self.mug(m * T(0.62, 0.86, 0.12)) }
    }
    func mug(_ m: M4) { s.lathe([(0, 0), (0.075, 0), (0.085, 0.012), (0.088, 0.17), (0.078, 0.17), (0.074, 0.03), (0, 0.03)], m, cream); s.torus(0.05, 0.014, m * T(0.10, 0.09, 0) * RX(90), cream); s.lathe([(0, 0.13), (0.077, 0.13)], m, boot); s.lathe([(0.0885, 0.05), (0.0890, 0.08)], m, rust) }
    func chair(_ m: M4) { s.box(0.55, 0.07, 0.52, m * T(0, 0.50, 0), rust, r: 0.03); s.box(0.52, 0.50, 0.06, m * T(0, 0.90, 0.25) * RX(6), rust, r: 0.03); for x in [Float(-0.22), 0.22] { for z in [Float(-0.2), 0.2] { s.tube(pt(m, V3(x, 0.03, z)), pt(m, V3(x, 0.48, z)), 0.022, woodD) }; s.tube(pt(m, V3(x, 0.5, 0.24)), pt(m, V3(x, 0.8, 0.26)), 0.02, woodD) } }
    // a rock shelf with its top at y = 0
    func shelf(_ m: M4, w: Float = 3.6, l: Float = 3.0, seed: Int, h: Float = 0.42) { s.rock(w, l, h: h, m * T(0, -h, 0), slate, seed: seed); s.rock(w * 0.82, l * 0.86, h: h * 1.1, m * T(0.05, -h * 2.05, 0.18), slateD, seed: seed + 1); s.rock(w * 0.58, l * 0.7, h: h * 1.2, m * T(-0.05, -h * 3.2, 0.42), slate, seed: seed + 2) }
    // a cliff of stacked card. front face near z = 0, looking towards -z
    func cliff(_ m: M4, w: Float = 26, y0: Float = -16, y1: Float = 14, depth: Float = 7, seed: Int = 11, wob: Float = 1.3, mats: [Int]? = nil) {
        var g = RNG(seed); var y = y0; var i = 0; let ms = mats ?? [slate, slateD, slate]
        while y < y1 {
            let h = g.r(0.42, 0.95); var p: [SIMD2<Float>] = []; let n = 16; let off = g.r(-0.35, 0.35)
            for k in 0...n { let x = -w / 2 + w * Float(k) / Float(n); let wave = sin(x * 0.55 + y * 0.25 + Float(seed)) * wob * 0.5 + sin(x * 1.3 - y * 0.6) * wob * 0.25; p.append(SIMD2(x + g.r(-0.25, 0.25), wave + off + g.r(-0.22, 0.22))) }
            p.append(SIMD2(w / 2, depth)); p.append(SIMD2(-w / 2, depth))
            s.slab(p, h: h, m * T(0, y, 0), ms[i % ms.count], bevel: 0.05); y += h - 0.005; i += 1
        }
    }
    func sign(_ m: M4, _ lines: [String], w: Float, h: Float, size: Float, post: Float = 1.3, lit: Bool = false) { // faces +z
        s.box(0.11, post + h * 0.7, 0.09, m * T(0, (post + h * 0.7) / 2, -0.07), woodD, r: 0.02); s.box(w, h, 0.09, m * T(0, post + h / 2, 0), wood, r: 0.03)
        for sx in [Float(-1), 1] { s.cyl(0.025, 0.02, m * T(sx * w * 0.45, post + h * 0.86, 0.05) * RX(90), steel) }
        let lh = size * 1.22; for (i, t) in lines.enumerated() { s.text(t, size: size, depth: 0.03, m * T(0, post + h / 2 + (Float(lines.count - 1) / 2 - Float(i)) * lh, 0.045), lit ? letter : letterD) }
    }
    // Lighthouse with its foot at the origin. Returns the lamp position.
    @discardableResult
    func lighthouse(_ m: M4, height: Float = 14, on: Bool = true, power: Float = 30, fog: Float = 1) -> V3 {
        let k = simd_length(dirv(m, V3(0, 1, 0))); let r0 = height * 0.150, r1 = height * 0.092
        s.lathe([(r0 * 1.22, 0), (r0 * 1.22, 0.35), (r0 * 1.12, 0.45), (r0 * 1.08, 0.46)], m, slate); var pr: [(Float, Float)] = []; for i in 0...24 { let t = Float(i) / 24; pr.append((r1 + (r0 - r1) * pow(1 - t, 1.6), 0.4 + (height - 0.4) * t)) }; s.lathe(pr, m, brick, seg: 96)
        // two rust bands
        for b in [Float(0.40), 0.72] { var q: [(Float, Float)] = []; for i in 0...5 { let t = b + Float(i) / 5 * 0.12; q.append((r1 + (r0 - r1) * pow(1 - t, 1.6) + 0.02, 0.4 + (height - 0.4) * t)) }; s.lathe(q, m, bandMat(), seg: 96) }
        // gallery
        s.lathe([(r1 * 0.98, height - 0.35), (r1 * 1.30, height - 0.02), (r1 * 1.48, height), (r1 * 1.48, height + 0.16), (0, height + 0.16)], m, slateD, seg: 72)
        let gy = height + 0.16, gr = r1 * 1.40; for i in 0..<20 { let a = Float(i) / 20 * 2 * .pi; s.tube(pt(m, V3(gr * cos(a), gy, gr * sin(a))), pt(m, V3(gr * cos(a), gy + 0.85, gr * sin(a))), 0.028 * k, joint) }; for y in [Float(0.45), 0.85] { s.torus(gr, 0.032, m * T(0, gy + y, 0), joint) }
        // lamp room
        let lr = r1 * 0.80, lh: Float = height * 0.115; s.lathe([(lr * 1.05, gy), (lr * 1.05, gy + 0.32), (0, gy + 0.32)], m, cream); for i in 0..<8 { let a = Float(i) / 8 * 2 * .pi + 0.2; s.tube(pt(m, V3(lr * cos(a), gy + 0.3, lr * sin(a))), pt(m, V3(lr * cos(a), gy + lh, lr * sin(a))), 0.035 * k, joint) }
        s.lathe([(lr * 0.97, gy + 0.3), (lr * 0.97, gy + lh)], m, glass, shadow: false)
        s.lathe([(0, gy + lh), (lr * 1.30, gy + lh), (lr * 1.32, gy + lh + 0.10), (lr * 1.05, gy + lh + lr * 0.45), (lr * 0.55, gy + lh + lr * 0.85), (0.08, gy + lh + lr * 1.02), (0, gy + lh + lr * 1.05)], m, rust); s.tube(pt(m, V3(0, gy + lh + lr, 0)), pt(m, V3(0, gy + lh + lr * 1.45, 0)), 0.04 * k, brass); s.ball(0.11, m * T(0, gy + lh + lr * 1.12, 0), brass)
        let lp = pt(m, V3(0, gy + 0.32 + (lh - 0.32) * 0.5, 0)); s.cyl(lr * 1.2, 0.05, m * T(0, gy + lh - 0.03, 0), cream, shadow: false); s.ball((lh - 0.3) * 0.36, T(lp) * S(k), on ? flame : cream, shadow: false); if on { s.light(lp, amberLight * power, radius: 0.2 * k, fog: fog) }
        // door and windows, facing +z
        s.box(0.95, 1.75, 0.35, m * T(0, 1.25, r0 * 0.985), slateD, r: 0.1); s.box(0.72, 1.5, 0.38, m * T(0, 1.15, r0 * 0.99), woodD, r: 0.08); s.ball(0.05, m * T(0.24, 1.1, r0 * 0.99 + 0.2), brass)
        for t in [Float(0.30), 0.60, 0.88] { let r = r1 + (r0 - r1) * pow(1 - t, 1.6); s.box(0.44, 0.74, 0.14, m * T(0, height * t, r + 0.0), slateD, r: 0.06); s.box(0.28, 0.56, 0.16, m * T(0, height * t, r + 0.012), amberE, r: 0.04) }
        return lp
    }
    // a stack of card rock standing in the fog, for depth
    func spire(_ x: Float, _ z: Float, top: Float, w: Float, seed: Int) { var g = RNG(seed); var y: Float = -14; var i = 0; while y < top { let h = g.r(0.5, 1.1); let q = w * (1.0 + 0.35 * max(0, (top - y) / 18)) * g.r(0.86, 1.08); s.rock(q, q * 0.9, h: h, T(x + g.r(-0.2, 0.2), y, z + g.r(-0.2, 0.2)) * RY(g.r(0, 40)), i % 2 == 0 ? slate : slateD, seed: seed * 31 + i, rough: 0.22, n: 13); y += h - 0.01; i += 1 } }
    var _band = -1
    func bandMat() -> Int { if _band < 0 { _band = s.mat(cRust * 1.05, rough: 0.75, tex: .brick, scale: 0.34) }; return _band }
    func stones(_ m: M4, h: Float = 0.80, w: Float = 3.0, l: Float = 2.2, offs: [(M4)] = [], lit: Int = 4) { // four numbered slabs, 1 at the bottom, numbers facing +z
        for i in 0..<4 { let mm = m * T(0, Float(i) * h, 0) * (i < offs.count ? offs[i] : matrix_identity_float4x4)
            s.box(w, h * 0.965, l, mm * T(0, h / 2, 0), i % 2 == 0 ? slate : slateD, r: 0.07); s.text("\(i + 1)", size: h * 0.86, depth: 0.05, mm * T(-w * 0.26, h / 2, l / 2 - 0.01), i < lit ? amberE : paleD)
            let bk = mm * T(w * 0.20, h * 0.47, l / 2 + 0.03) * RX(8) // an open book in relief
            for sx in [Float(-1), 1] { s.box(0.46 * h, 0.52 * h, 0.05, bk * T(sx * 0.235 * h, 0, 0) * RY(-sx * 14), i < lit ? cream : paleD, r: 0.02); for q in 0..<3 { s.box(0.30 * h, 0.035 * h, 0.012, bk * T(sx * 0.235 * h, (0.13 - Float(q) * 0.13) * h, 0.0) * RY(-sx * 14) * T(0, 0, 0.03), dash, r: 0.004) } }
        }
    }
}
