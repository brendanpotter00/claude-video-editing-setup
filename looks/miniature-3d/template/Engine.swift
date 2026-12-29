// The renderer: Swift and Metal, no installs. You do not need to read or change this file.
import Foundation
import Metal
import SceneKit
import simd
import ImageIO
import UniformTypeIdentifiers

typealias V3 = SIMD3<Float>
typealias V4 = SIMD4<Float>
typealias M4 = simd_float4x4

func T(_ x: Float, _ y: Float, _ z: Float) -> M4 { var m = matrix_identity_float4x4; m.columns.3 = V4(x, y, z, 1); return m }
func T(_ v: V3) -> M4 { T(v.x, v.y, v.z) }
func S(_ x: Float, _ y: Float, _ z: Float) -> M4 { M4(diagonal: V4(x, y, z, 1)) }
func S(_ s: Float) -> M4 { S(s, s, s) }
func R(_ deg: Float, _ ax: V3) -> M4 { M4(simd_quatf(angle: deg * .pi / 180, axis: simd_normalize(ax))) }
func RX(_ d: Float) -> M4 { R(d, V3(1, 0, 0)) }
func RY(_ d: Float) -> M4 { R(d, V3(0, 1, 0)) }
func RZ(_ d: Float) -> M4 { R(d, V3(0, 0, 1)) }
func pt(_ m: M4, _ p: V3) -> V3 { let r = m * V4(p, 1); return V3(r.x, r.y, r.z) }
func dirv(_ m: M4, _ p: V3) -> V3 { let r = m * V4(p, 0); return V3(r.x, r.y, r.z) }
func mix(_ a: V3, _ b: V3, _ t: Float) -> V3 { a + (b - a) * t }
func hex(_ h: UInt32) -> V3 {
    func l(_ c: UInt32) -> Float { let x = Float(c & 255) / 255; return x <= 0.04045 ? x / 12.92 : pow((x + 0.055) / 1.055, 2.4) }
    return V3(l(h >> 16), l(h >> 8), l(h))
}
struct RNG { var s: UInt64; init(_ x: Int) { s = UInt64(x &* 7919 &+ 13) &* 0x9E3779B97F4A7C15 }
    mutating func f() -> Float { s ^= s << 13; s ^= s >> 7; s ^= s << 17; return Float(s % 1000003) / 1000003 }
    mutating func r(_ a: Float, _ b: Float) -> Float { a + (b - a) * f() } }

struct GMat { var color: V4; var emit: V4; var p: V4; var q: V4 } // p: rough, metal, tex, texScale ; q: spec, glass
struct GLight { var pos: V4; var col: V4; var dir: V4 }            // pos.w radius; dir.w cos half angle (-2 = point); col.w fog strength
struct GU { var camP, camR, camU, camF, sunD, sunC, skyT, skyM, skyB, fogA, fogB, fogC, fogLo, fogHi, m1, m2: V4 }
enum Tex: Float { case none = 0, wood, knit, card, felt, brick, brushed }

final class Scene {
    var mats: [GMat] = []
    var verts: [[Float]] = [[], []]     // 0 casts shadows, 1 does not
    var lights: [GLight] = []
    var camPos = V3(0, 2, 6), target = V3(0, 1, 0), fov: Float = 35, aperture: Float = 0.03, focus: Float? = nil, roll: Float = 0
    var sunDir = V3(-0.5, 0.8, 0.4), sunSoft: Float = 0.12, sunCol = V3(1, 1, 1) * 1.2
    var skyT = hex(0x24405f), skyM = hex(0x5b7a90), skyB = hex(0x2c4258), skyGain: Float = 1
    var fogBase: Float = 0.004, fogLow: Float = 0.25, fogY0: Float = -2, fogY1: Float = -7   // dense below y1, clear above y0
    var fogC = V3(0, 0, 0), fogR0: Float = 1e5, fogR1: Float = 1e6, fogFar: Float = 0           // wall of fog by distance from fogC
    var fogLo = hex(0x5f7f93), fogHi = hex(0x8fa6b5), fogNoise: Float = 0.35, fogClear: Float = 0
    var shift: Float = 0, cutout = false   // shift: lens shift in half frame heights; cutout: see-through background
    var exposure: Float = 1, seed: Float = 1
    var marks: [(String, V3)] = []         // points that matter: main.swift prints where they land in the picture
    func mark(_ n: String, _ p: V3) { marks.append((n, p)) }
    func onFrame(_ p: V3, w: Float = 1080) -> SIMD2<Float> {
        let h = w * 16 / 9, f = simd_normalize(target - camPos), r = simd_normalize(simd_cross(f, V3(0, 1, 0))), u = simd_cross(r, f), v = p - camPos, d = simd_dot(v, f), k = tan(fov * .pi / 360)
        return SIMD2((simd_dot(v, r) / d / k * h / w + 1) / 2 * w, (1 - shift - simd_dot(v, u) / d / k) / 2 * h)
    }

    func mat(_ c: V3, rough: Float = 0.6, metal: Float = 0, tex: Tex = .none, scale: Float = 1, emit: V3 = V3(0, 0, 0), spec: Float = 1, glass: Bool = false) -> Int {
        mats.append(GMat(color: V4(c, 1), emit: V4(emit, 0), p: V4(rough, metal, tex.rawValue, scale), q: V4(spec, glass ? 1 : 0, 0, 0)))
        return mats.count - 1
    }
    func light(_ p: V3, _ c: V3, radius: Float = 0.08, fog: Float = 1, dir: V3 = V3(0, 0, 1), half: Float = 0) {
        lights.append(GLight(pos: V4(p, radius), col: V4(c, fog), dir: V4(simd_normalize(dir), half > 0 ? cos(half * .pi / 180) : -2)))
    }
    func tri(_ m: M4, _ nm: simd_float3x3, _ p: [V3], _ n: [V3]?, _ mat: Int, _ g: Int) {
        let w = p.map { pt(m, $0) }
        let c = simd_cross(w[1] - w[0], w[2] - w[0]); if simd_length(c) < 1e-12 { return }
        let fn = simd_normalize(c)
        for i in 0..<3 {
            var k = n != nil ? nm * n![i] : fn
            k = simd_length(k) > 1e-9 ? simd_normalize(k) : fn
            verts[g] += [w[i].x, w[i].y, w[i].z, k.x, k.y, k.z, p[i].x, p[i].y, p[i].z, Float(mat)]
        }
    }
    func nmat(_ m: M4) -> simd_float3x3 {
        let a = simd_float3x3(V3(m.columns.0.x, m.columns.0.y, m.columns.0.z), V3(m.columns.1.x, m.columns.1.y, m.columns.1.z), V3(m.columns.2.x, m.columns.2.y, m.columns.2.z))
        return a.inverse.transpose
    }
    func add(_ geo: SCNGeometry, _ m: M4, _ mat: Int, shadow: Bool = true) {
        func src(_ s: SCNGeometrySource) -> [V3] {
            (0..<s.vectorCount).map { i in
                s.data.withUnsafeBytes { b in
                    let o = s.dataOffset + i * s.dataStride
                    func f(_ k: Int) -> Float { s.bytesPerComponent == 4 ? b.loadUnaligned(fromByteOffset: o + 4 * k, as: Float.self) : Float(b.loadUnaligned(fromByteOffset: o + 8 * k, as: Double.self)) }
                    return V3(f(0), f(1), f(2)) } }
        }
        guard let ps = geo.sources(for: .vertex).first else { return }
        let P = src(ps); let N = geo.sources(for: .normal).first.map(src); let nm = nmat(m), g = shadow ? 0 : 1
        for e in geo.elements {
            let bpi = e.bytesPerIndex
            func ix(_ i: Int) -> Int { e.data.withUnsafeBytes { b in bpi == 2 ? Int(b.loadUnaligned(fromByteOffset: i * 2, as: UInt16.self)) : bpi == 4 ? Int(b.loadUnaligned(fromByteOffset: i * 4, as: UInt32.self)) : Int(b[i]) } }
            func put(_ a: Int, _ b: Int, _ c: Int) { tri(m, nm, [P[a], P[b], P[c]], N.map { [$0[a], $0[b], $0[c]] }, mat, g) }
            switch e.primitiveType {
            case .triangles: for t in 0..<e.primitiveCount { put(ix(3 * t), ix(3 * t + 1), ix(3 * t + 2)) }
            case .triangleStrip: for t in 0..<e.primitiveCount { t % 2 == 0 ? put(ix(t), ix(t + 1), ix(t + 2)) : put(ix(t + 1), ix(t), ix(t + 2)) }
            case .polygon:
                var o = e.primitiveCount
                for t in 0..<e.primitiveCount { let k = ix(t); if k >= 3 { for j in 1..<(k - 1) { put(ix(o), ix(o + j), ix(o + j + 1)) } }; o += k }
            default: break
            }
        }
    }
    // ---- basic shapes ----
    func box(_ w: Float, _ h: Float, _ l: Float, _ m: M4, _ mat: Int, r: Float = 0.02, shadow: Bool = true) {
        let r = min(r, min(w, min(h, l)) * 0.49), n = r > 0.05 ? 4 : 2, c = V3(w / 2 - r, h / 2 - r, l / 2 - r), nm = nmat(m), g = shadow ? 0 : 1
        func e(_ i: Int) -> (Float, Float) { i <= n ? (-1, tan(-(1 - Float(i) / Float(n)) * .pi / 4)) : (1, tan(Float(i - n - 1) / Float(n) * .pi / 4)) }
        for ax in 0..<3 { let u = (ax + 1) % 3, v = (ax + 2) % 3; for sg in [Float(-1), 1] {
            func q(_ i: Int, _ j: Int) -> (V3, V3) { let (bu, du) = e(i), (bv, dv) = e(j); var d = V3(0, 0, 0), b = V3(0, 0, 0); d[ax] = sg; d[u] = du; d[v] = dv; b[ax] = sg * c[ax]; b[u] = bu * c[u]; b[v] = bv * c[v]; d = simd_normalize(d); return (b + d * r, d) }
            for i in 0...(2 * n) { for j in 0...(2 * n) { let A = q(i, j), B = q(i + 1, j), C = q(i + 1, j + 1), D = q(i, j + 1); tri(m, nm, [A.0, B.0, C.0], [A.1, B.1, C.1], mat, g); tri(m, nm, [A.0, C.0, D.0], [A.1, C.1, D.1], mat, g) } }
        } }
    }
    func ball(_ r: Float, _ m: M4, _ mat: Int, seg: Int = 40, shadow: Bool = true) { let n = seg / 2; lathe((0...n).map { let a = Float($0) / Float(n) * .pi; return (r * sin(a), -r * cos(a)) }, m, mat, seg: seg, shadow: shadow) }
    func cyl(_ r: Float, _ h: Float, _ m: M4, _ mat: Int, shadow: Bool = true) { let b = min(0.02, min(r, h) * 0.3); lathe([(0, -h/2), (r - b, -h/2), (r, -h/2 + b), (r, h/2 - b), (r - b, h/2), (0, h/2)], m, mat, sharp: true, shadow: shadow) }
    func tube(_ a: V3, _ b: V3, _ r: Float, _ mat: Int, shadow: Bool = true) {
        let d = b - a, l = simd_length(d); if l < 1e-5 { return }
        let q = simd_quatf(from: V3(0, 1, 0), to: d / l)
        var pr: [(Float, Float)] = []; for i in 0...8 { let t = Float(i) / 8 * .pi / 2; pr.append((r * sin(t), -l / 2 - r * cos(t))) }; for i in 0...8 { let t = Float(i) / 8 * .pi / 2; pr.append((r * cos(t), l / 2 + r * sin(t))) }
        lathe(pr, T((a + b) / 2) * M4(q), mat, seg: 24, shadow: shadow)
    }
    func torus(_ R: Float, _ r: Float, _ m: M4, _ mat: Int) { lathe((0...14).map { let a = Float($0) / 14 * 2 * .pi; return (R + r * cos(a), r * sin(a)) }, m, mat, seg: 48) }
    func lathe(_ pr: [(Float, Float)], _ m: M4, _ mat: Int, seg: Int = 48, sharp: Bool = false, from a0: Float = 0, to a1: Float = 360, shadow: Bool = true) {
        let nm = nmat(m); let P = pr.map { V3($0.0, $0.1, 0) }
        func rot(_ v: V3, _ a: Float) -> V3 { V3(v.x * cos(a), v.y, v.x * sin(a)) }
        var en: [V3] = []
        for i in 0..<(P.count - 1) { let d = P[i + 1] - P[i]; let l = simd_length(d); en.append(l > 0 ? V3(d.y, -d.x, 0) / l : V3(1, 0, 0)) }
        var vn: [V3] = []
        for i in 0..<P.count { let a = i > 0 ? en[i - 1] : en[0], b = i < en.count ? en[i] : en.last!; vn.append(simd_normalize(a + b + V3(1e-6, 0, 0))) }
        for s in 0..<seg {
            let a = (a0 + (a1 - a0) * Float(s) / Float(seg)) * .pi / 180, b = (a0 + (a1 - a0) * Float(s + 1) / Float(seg)) * .pi / 180
            for i in 0..<(P.count - 1) {
                let p = [rot(P[i], a), rot(P[i + 1], a), rot(P[i + 1], b), rot(P[i], b)]
                let n0 = sharp ? en[i] : vn[i], n1 = sharp ? en[i] : vn[i + 1]
                let n = [rot(n0, a), rot(n1, a), rot(n1, b), rot(n0, b)]
                tri(m, nm, [p[0], p[1], p[2]], [n[0], n[1], n[2]], mat, shadow ? 0 : 1)
                tri(m, nm, [p[0], p[2], p[3]], [n[0], n[2], n[3]], mat, shadow ? 0 : 1)
            }
        }
    }
    func quad(_ a: V3, _ b: V3, _ c: V3, _ d: V3, _ m: M4, _ mat: Int, shadow: Bool = true) { let n = nmat(m); tri(m, n, [a, b, c], nil, mat, shadow ? 0 : 1); tri(m, n, [a, c, d], nil, mat, shadow ? 0 : 1) }
    func text(_ s: String, size: Float, depth: Float, _ m: M4, _ mat: Int, weight: NSFont.Weight = .heavy, shadow: Bool = true) {
        let g = SCNText(string: s, extrusionDepth: CGFloat(depth * 100)); g.font = NSFont(name: "ArialRoundedMTBold", size: CGFloat(size * 100)) ?? NSFont.systemFont(ofSize: CGFloat(size * 100), weight: weight); g.flatness = 0.3
        SCNTransaction.flush(); let (a, b) = g.boundingBox
        add(g, m * S(0.01) * T(-Float(a.x + b.x) / 2, -Float(a.y + b.y) / 2, 0), mat, shadow: shadow)
    }
    // a flat slab with an uneven outline
    func slab(_ pts: [SIMD2<Float>], h: Float, _ m: M4, _ mat: Int, bevel: Float = 0.03) {
        let n = pts.count; let nm = nmat(m); var c = SIMD2<Float>(0, 0); for p in pts { c += p / Float(n) }
        func ins(_ p: SIMD2<Float>) -> SIMD2<Float> { let d = c - p; return p + d / max(simd_length(d), 1e-4) * bevel }
        for i in 0..<n {
            let a = pts[i], b = pts[(i + 1) % n], ai = ins(a), bi = ins(b)
            let A0 = V3(a.x, bevel, a.y), B0 = V3(b.x, bevel, b.y), A1 = V3(a.x, h - bevel, a.y), B1 = V3(b.x, h - bevel, b.y)
            let At = V3(ai.x, h, ai.y), Bt = V3(bi.x, h, bi.y), Ab = V3(ai.x, 0, ai.y), Bb = V3(bi.x, 0, bi.y), Ct = V3(c.x, h, c.y), Cb = V3(c.x, 0, c.y)
            tri(m, nm, [A0, A1, B1], nil, mat, 0); tri(m, nm, [A0, B1, B0], nil, mat, 0)
            tri(m, nm, [A1, At, Bt], nil, mat, 0); tri(m, nm, [A1, Bt, B1], nil, mat, 0)
            tri(m, nm, [Ab, A0, B0], nil, mat, 0); tri(m, nm, [Ab, B0, Bb], nil, mat, 0)
            tri(m, nm, [At, Ct, Bt], nil, mat, 0); tri(m, nm, [Ab, Bb, Cb], nil, mat, 0)
        }
    }
    func rock(_ w: Float, _ l: Float, h: Float, _ m: M4, _ mat: Int, seed: Int, rough: Float = 0.13, n: Int = 14) {
        var g = RNG(seed); var p: [SIMD2<Float>] = []
        for i in 0..<n { let a = Float(i) / Float(n) * 2 * .pi; let c = cos(a), s = sin(a); let k = pow(pow(abs(c), 5) + pow(abs(s), 5), -0.2) * (1 - rough * g.f()); p.append(SIMD2(c * k * w / 2, s * k * l / 2)) }
        slab(p, h: h, m, mat, bevel: min(0.05, h * 0.2))
    }
}

final class Renderer {
    let dev = MTLCreateSystemDefaultDevice()!; let q: MTLCommandQueue; let pso: MTLComputePipelineState; let res: MTLComputePipelineState
    init(shader: String) throws {
        q = dev.makeCommandQueue()!; let lib = try dev.makeLibrary(source: shader, options: nil)
        pso = try dev.makeComputePipelineState(function: lib.makeFunction(name: "trace")!)
        res = try dev.makeComputePipelineState(function: lib.makeFunction(name: "resolve")!)
    }
    func build(_ d: MTLAccelerationStructureDescriptor) -> MTLAccelerationStructure {
        let s = dev.accelerationStructureSizes(descriptor: d); let a = dev.makeAccelerationStructure(size: s.accelerationStructureSize)!
        let sb = dev.makeBuffer(length: max(16, s.buildScratchBufferSize), options: .storageModePrivate)!
        let cb = q.makeCommandBuffer()!, e = cb.makeAccelerationStructureCommandEncoder()!
        e.build(accelerationStructure: a, descriptor: d, scratchBuffer: sb, scratchBufferOffset: 0); e.endEncoding(); cb.commit(); cb.waitUntilCompleted(); return a
    }
    func render(_ s: Scene, w: Int, h: Int, spp: Int, to url: URL) {
        for g in 0..<2 where s.verts[g].isEmpty { s.tri(T(0, -999, 0), simd_float3x3(1), [V3(0, 0, 0), V3(0.1, 0, 0), V3(0, 0.1, 0)], nil, 0, g) }
        let n0 = s.verts[0].count / 30
        let all = s.verts[0] + s.verts[1]; let vb = dev.makeBuffer(bytes: all, length: all.count * 4)!
        var prims: [MTLAccelerationStructure] = []
        for g in 0..<2 {
            let t = MTLAccelerationStructureTriangleGeometryDescriptor(); t.vertexBuffer = vb; t.vertexBufferOffset = g == 0 ? 0 : n0 * 120; t.vertexStride = 40; t.triangleCount = s.verts[g].count / 30; t.opaque = true
            let d = MTLPrimitiveAccelerationStructureDescriptor(); d.geometryDescriptors = [t]; prims.append(build(d))
        }
        var inst = [MTLAccelerationStructureInstanceDescriptor(), MTLAccelerationStructureInstanceDescriptor()]
        for g in 0..<2 {
            inst[g].transformationMatrix = MTLPackedFloat4x3(columns: (MTLPackedFloat3Make(1, 0, 0), MTLPackedFloat3Make(0, 1, 0), MTLPackedFloat3Make(0, 0, 1), MTLPackedFloat3Make(0, 0, 0)))
            inst[g].mask = g == 0 ? 1 : 2; inst[g].accelerationStructureIndex = UInt32(g); inst[g].options = .opaque
        }
        let ib = dev.makeBuffer(bytes: inst, length: MemoryLayout<MTLAccelerationStructureInstanceDescriptor>.stride * 2)!
        let idd = MTLInstanceAccelerationStructureDescriptor(); idd.instancedAccelerationStructures = prims; idd.instanceCount = 2; idd.instanceDescriptorBuffer = ib
        let top = build(idd)
        let mb = dev.makeBuffer(bytes: s.mats, length: s.mats.count * MemoryLayout<GMat>.stride)!
        if s.lights.isEmpty { s.light(V3(0, -500, 0), V3(0, 0, 0)) }
        let lb = dev.makeBuffer(bytes: s.lights, length: s.lights.count * MemoryLayout<GLight>.stride)!
        let ab = dev.makeBuffer(length: w * h * 16)!, fb = dev.makeBuffer(length: w * h * 16)!, ob = dev.makeBuffer(length: w * h * 4)!, pb = dev.makeBuffer(length: w * h * 4)!; memset(pb.contents(), 0, w * h * 4)
        memset(ab.contents(), 0, w * h * 16); memset(fb.contents(), 0, w * h * 16)
        let f = simd_normalize(s.target - s.camPos); var r = simd_normalize(simd_cross(f, abs(f.y) > 0.999 ? V3(0, 0, -1) : V3(0, 1, 0))); var u = simd_cross(r, f)
        if s.roll != 0 { let m = R(s.roll, f); r = dirv(m, r); u = dirv(m, u) }
        let foc = s.focus ?? simd_length(s.target - s.camPos)
        var U = GU(camP: V4(s.camPos, s.aperture), camR: V4(r, tan(s.fov * .pi / 360)), camU: V4(u, Float(w) / Float(h)), camF: V4(f, foc), sunD: V4(simd_normalize(s.sunDir), s.sunSoft), sunC: V4(s.sunCol, s.shift),
            skyT: V4(s.skyT * s.skyGain, s.cutout ? 1 : 0), skyM: V4(s.skyM * s.skyGain, 0), skyB: V4(s.skyB * s.skyGain, 0), fogA: V4(s.fogBase, s.fogLow, s.fogY0, s.fogY1), fogB: V4(s.fogC, s.fogR0), fogC: V4(s.fogR1, s.fogFar, s.fogNoise, s.fogClear),
            fogLo: V4(s.fogLo, 0), fogHi: V4(s.fogHi, 0), m1: V4(Float(s.lights.count), 0, Float(w), Float(h)), m2: V4(s.seed, Float(spp), s.exposure, Float(n0)))
        let per = 4; var done = 0
        while done < spp {
            U.m1.y = Float(done); let cb = q.makeCommandBuffer()!, e = cb.makeComputeCommandEncoder()!
            e.setComputePipelineState(pso); e.setAccelerationStructure(top, bufferIndex: 0); e.setBuffer(vb, offset: 0, index: 1); e.setBuffer(mb, offset: 0, index: 2); e.setBuffer(lb, offset: 0, index: 3)
            e.setBytes(&U, length: MemoryLayout<GU>.stride, index: 4); e.setBuffer(ab, offset: 0, index: 5); e.setBuffer(fb, offset: 0, index: 6); e.setBuffer(pb, offset: 0, index: 8)
            for p in prims { e.useResource(p, usage: .read) }
            e.dispatchThreads(MTLSize(width: w, height: h, depth: 1), threadsPerThreadgroup: MTLSize(width: 8, height: 8, depth: 1)); e.endEncoding(); cb.commit(); cb.waitUntilCompleted()
            if let er = cb.error { print("GPU error", er); exit(1) }
            done += per
        }
        let cb = q.makeCommandBuffer()!, e = cb.makeComputeCommandEncoder()!
        e.setComputePipelineState(res); e.setBytes(&U, length: MemoryLayout<GU>.stride, index: 4); e.setBuffer(ab, offset: 0, index: 5); e.setBuffer(fb, offset: 0, index: 6); e.setBuffer(pb, offset: 0, index: 8); e.setBuffer(ob, offset: 0, index: 7)
        e.dispatchThreads(MTLSize(width: w, height: h, depth: 1), threadsPerThreadgroup: MTLSize(width: 8, height: 8, depth: 1)); e.endEncoding(); cb.commit(); cb.waitUntilCompleted()
        if s.cutout { // a png with a clear background
            let p = ob.contents().bindMemory(to: UInt8.self, capacity: w * h * 4); for i in 0..<(w * h) { let al = Int(p[i * 4 + 3]); for c in 0..<3 { p[i * 4 + c] = UInt8(Int(p[i * 4 + c]) * al / 255) } }
        }
        let ctx = CGContext(data: ob.contents(), width: w, height: h, bitsPerComponent: 8, bytesPerRow: w * 4, space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: (s.cutout ? CGImageAlphaInfo.premultipliedLast : .noneSkipLast).rawValue)!
        let jpg = url.pathExtension == "jpg"
        let dst = CGImageDestinationCreateWithURL(url as CFURL, (jpg ? UTType.jpeg : UTType.png).identifier as CFString, 1, nil)!
        CGImageDestinationAddImage(dst, ctx.makeImage()!, jpg ? [kCGImageDestinationLossyCompressionQuality: 0.93] as CFDictionary : nil); CGImageDestinationFinalize(dst)
    }
}
