import Foundation

enum AmbientPatterns {
    static func breathe(_ t: Double, _ out: inout [Double]) {
        clear(&out)
        let pulse = 0.5 + 0.5 * sin(t * 1.6)
        fill(&out, Shapes.center, 0.18 + pulse * 0.5)
    }

    static func comet(_ t: Double, _ out: inout [Double]) {
        clear(&out)
        for k in 0..<14 {
            let angle = t * 2.6 - Double(k) * 0.17
            let x = roundHalfUp(Grid.center + 3.2 * sin(angle))
            let y = roundHalfUp(Grid.center + 3.1 * sin(2 * angle))
            let index = cell(clamp(x, 0, 7), clamp(y, 0, 7))
            out[index] = max(out[index], k == 0 ? 1.45 : pow(0.8, Double(k)))
        }
    }

    static func ember(_ t: Double, _ out: inout [Double]) {
        let hx = Grid.center + 2.4 * sin(t * 1.3)
        let hy = Grid.center + 2.4 * sin(t * 1.9 + 1)
        for index in 0..<Grid.cells {
            let dx = Double(index % 8) - hx
            let dy = Double(index / 8) - hy
            let wave = sin(t * (2 + dotHash(index, 1) * 3) + dotHash(index, 2) * tau)
            let flick = pow(max(0, wave), 6) * 0.75
            out[index] = min(1.5, 0.12 + flick + 1.35 * exp(-(dx * dx + dy * dy) / 1.1))
        }
    }

    static func orbit(_ t: Double, _ out: inout [Double]) {
        let head = t * tau / 1.5
        for index in 0..<Grid.cells {
            let dx = Double(index % 8) - Grid.center
            let dy = Double(index / 8) - Grid.center
            if abs(hypot(dx, dy) - 3.1) > 0.75 {
                out[index] = 0
                continue
            }
            out[index] = 0.22 + 1.25 * exp(-wrapAngle(head - atan2(dy, dx)) * 1.1)
        }
    }

    static func serpent(_ t: Double, _ out: inout [Double]) {
        clear(&out)
        trail(&out, Shapes.serpent, head: t * 11, length: 9, decay: 0.78)
    }

    static func pulse(_ t: Double, _ out: inout [Double]) {
        for x in 0..<8 {
            let column = Double(x)
            let height = 1 + 6.5 * (0.5 + 0.5 * sin(t * 3.1 + column * 0.8) * cos(t * 1.3 - column * 0.35))
            for y in 0..<8 {
                let up = Double(7 - y)
                out[cell(x, y)] = up < height - 1 ? 0.7 : (up < height ? 1.4 : 0)
            }
        }
    }

    private static let forkCells: [(point: GridPoint, depth: Int)] = [
        (3, 7, 0), (4, 7, 0), (3, 6, 1), (4, 6, 1), (3, 5, 2), (4, 5, 2),
        (2, 4, 3), (5, 4, 3), (1, 3, 4), (6, 3, 4), (1, 2, 5), (6, 2, 5),
        (0, 1, 6), (2, 1, 6), (5, 1, 6), (7, 1, 6), (0, 0, 7), (2, 0, 7), (5, 0, 7), (7, 0, 7),
    ].map { (GridPoint($0.0, $0.1), $0.2) }
    private static let forkStep = 0.14
    private static let forkGrown = 11.0
    private static let forkCycle = 14.0

    private static let spiralPath: [GridPoint] = {
        var path: [GridPoint] = []
        var left = 0
        var top = 0
        var right = 7
        var bottom = 7
        while left <= right && top <= bottom {
            for x in left...right { path.append(GridPoint(x, top)) }
            if top < bottom { for y in (top + 1)...bottom { path.append(GridPoint(right, y)) } }
            if right > left { for x in stride(from: right - 1, through: left, by: -1) { path.append(GridPoint(x, bottom)) } }
            if bottom - 1 > top { for y in stride(from: bottom - 1, to: top, by: -1) { path.append(GridPoint(left, y)) } }
            left += 1
            top += 1
            right -= 1
            bottom -= 1
        }
        return path
    }()
    private static let spiralStep = 0.045
    private static let spiralTail = 10
    private static let spiralRest = 12

    static func fork(_ t: Double, _ out: inout [Double]) {
        clear(&out)
        let g = positiveModulo(t / forkStep, forkCycle)
        let front = floorInt(g)
        let fade = g >= forkGrown ? (forkCycle - g) / (forkCycle - forkGrown) : 1
        for (point, depth) in forkCells where depth <= front {
            let value = depth == front ? 1.4 : 0.5 + 0.35 * (0.5 + 0.5 * sin(t * 5 - Double(depth) * 0.9))
            out[point.index] = value * fade
        }
    }

    static func spiral(_ t: Double, _ out: inout [Double]) {
        clear(&out)
        let head = floorInt(positiveModulo(t / spiralStep, Double(spiralPath.count + spiralRest)))
        let rest = head - spiralPath.count
        fill(&out, Shapes.center, rest >= 0 ? 0.2 + 1.2 * (1 - Double(rest) / Double(spiralRest)) : 0.2)
        for k in 0..<spiralTail {
            let i = head - k
            if i < 0 || i >= spiralPath.count { continue }
            let point = spiralPath[i]
            light(&out, point.x, point.y, k == 0 ? 1.4 : pow(0.8, Double(k)) * 1.05)
        }
    }
}
