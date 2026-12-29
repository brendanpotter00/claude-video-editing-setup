// The only file you write. Units are about metres on a tabletop: x right, y up, z towards the camera. A doll is 1.8 tall.
// T(x, y, z) moves, RX RY RZ(degrees) turn, S(size) scales. Read right to left: T(1, 0, 0) * RY(90) turns first, then moves.
// A doll faces away from the camera until you turn it: RY(180) faces us, RY(220) looks to our right, RY(140) to our left.
import SceneKit
import simd
typealias Shot = (String, (Float) -> Scene)   // the number is the time in seconds, for a moving shot
let shots: [Shot] = [

// Line: "Nobody checks what the machine makes." Idea: someone barely awake presses one button and the machine drops the same picture again and again.
("full", { t in
    let (s, k) = world(8); room(k)
    vending(k, T(0.42, 0, -1.25) * RY(-7), screen: ["looks good", "to me"])
    for (p, r) in [(V3(0.52, 1.60, -0.10), V3(-72, -4, 0)), (V3(0.42, 1.36, 0.75), V3(-50, -3, 4)), (V3(0.56, 0.98, 1.17), V3(-28, -20, -14)), (V3(0.62, 0.62, 1.50), V3(-20, 3, 18))] { picture(k, T(p) * RY(r.y) * RX(r.x) * RZ(r.z)) }
    heap(n: 26, r: 1.15, h: 0.45) { m, i in picture(k, T(0.50, 0, 1.15) * m) }
    pushButton(k, T(-0.98, 0, 0.92)); stool(k, T(-1.98, 0, 0.85))
    k.worker(T(-1.98, 0.06, 0.85) * RY(244) * S(1.16), jumper: hex(0x5b74ad), hat: hex(0x3f5488), face: 1, nightcap: true,
             Pose(hip: V3(0, 0.58, 0), lean: 20, headPitch: -24, headYaw: -34, headRoll: 16, footL: V3(-0.20, -0.05, -0.42), footR: V3(0.18, -0.05, -0.30), handL: V3(-0.02, 0.985, -0.84), handR: V3(0.42, 0.50, 0.02), elbL: V3(-1, -0.6, 0), elbR: V3(1, 0, 0.4)))
    for (i, q) in [V4(-1.55, 2.62, 0.9, 0.26), V4(-1.28, 2.95, 0.9, 0.34), V4(-1.52, 3.36, 0.9, 0.46)].enumerated() { s.text("Z", size: q.w, depth: 0.07, T(q.x, q.y, q.z) * RZ(Float(i) * 9 - 12), k.cream) }
    s.mark("button", V3(-0.98, 1.1, 0.92)); s.mark("sleeper's head", pt(k.head, V3(0, 0, 0))); s.mark("screen", V3(0.42, 3.05, -0.4)); s.mark("falling picture", V3(0.62, 0.62, 1.5))
    s.skyGain = 0.75; s.sunCol = V3(1, 0.80, 0.58) * 2.7; s.light(V3(3, 4.5, 6), V3(0.8, 0.9, 1) * 14, radius: 0.8, fog: 0)
    cam(s, V3(-0.55, 2.35, 9.9), V3(-0.25, 1.78, 0), 46.5, focus: V3(-0.8, 1.4, 1.0)); s.shift = 0.16; return s
}),

// The layout with the face: a stage hanging above the head, on a clear background. face.html puts it behind the hair.
// Line: "The tool helps, the person decides." Idea: an artist paints while the machine hands over a brush.
("face", { t in
    let (s, k) = world(3); onStage(s); stage(k)
    easel(k, T(-1.42, 0, -0.15) * RY(16))
    let h = k.worker(T(-0.30, 0, 0.22) * RY(214), face: 2, Pose(lean: 3, headPitch: 6, headYaw: -10, footL: V3(-0.15, 0, -0.10), footR: V3(0.15, 0, 0.08), handL: V3(-0.36, 0.98, -0.42), handR: V3(0.40, 0.92, -0.26), elbL: V3(-0.8, -1, 0.2), elbR: V3(0.8, -1, 0.3)))
    palette(k, T(h.r + V3(-0.12, 0.05, 0.10)) * RY(-20) * RX(-48))
    let grip = V3(0.74, 1.30, 0.34); brush(k, grip, h.l + simd_normalize(h.l - grip) * 0.20, tip: s.mat(hex(0x3b86c4), rough: 0.5), 1.35)
    k.machine(T(1.42, 0, -0.10) * RY(84) * S(0.86), wrist: V3(0.72, 1.76, 0.32), aim: V3(-0.3, 1.45, 0.3), grip: 0.02, lamp: 0.5, lampFog: 0, up1: 1.05, up2: 1.05, gripDir: V3(-0.12, -1, 0.05))
    s.mark("artist's head", pt(k.head, V3(0, 0, 0))); s.mark("brush", grip); s.mark("machine arm", V3(1.42, 1.0, -0.1)); return s
}),
]
