import Foundation

enum PixelPatterns {
    private static let bugHead = GridPoint.bitmap([
        "........",
        "........",
        "..####..",
        ".######.",
    ])
    private static let bugAbdomen = GridPoint.bitmap([
        "........",
        "........",
        "........",
        "........",
        ".######.",
        ".######.",
        "..####..",
    ])
    private static let bugAntennae = GridPoint.list([(1, 0), (2, 1), (6, 0), (5, 1)])
    private static let bugEyes = GridPoint.list([(2, 3), (5, 3)])
    private static let bugLegs = [
        GridPoint.list([(0, 3), (7, 3), (0, 5), (7, 5), (1, 7), (6, 7)]),
        GridPoint.list([(0, 4), (7, 4), (0, 6), (7, 6), (2, 7), (5, 7)]),
    ]
    private static let bugPeriod = 6.3
    private static let bugForm = 1.4
    private static let bugFade = 5.2
    private static let bugScanRow = 0.2
    private static let bugGlitch = 0.35

    private static let lineWidths = [8, 6, 7, 5]
    private static let lineRead = 0.45
    private static let lineCycle = lineRead * Double(lineWidths.count) + 0.6

    private struct Piece {
        var cells: [GridPoint]
        var start: Int
        var land: Int
        var y: Int
    }

    private static let blockDrops: [(rows: [String], x: Int)] = [
        (["##", "##"], 0),
        (["####"], 4),
        (["##", "##"], 2),
        (["####"], 4),
        (["#..", "###"], 0),
        (["..#", "###"], 3),
        (["##", "##"], 6),
        (["####"], 1),
        (["##", "##"], 0),
        (["#", "#", "#"], 2),
        (["###"], 3),
        (["##", "##"], 6),
        (["###"], 3),
        ([".#.", "###"], 3),
    ]
    private static let blockPieces = stackPieces()
    private static let blockStep = 0.075
    private static let blockFilled = (blockPieces.last?.land ?? 0) + 1
    private static let blockFlash = 4
    private static let blockClear = 8
    private static let blockCycle = blockFilled + blockFlash + blockClear

    private static let scanRow = 0.4
    private static let scanPass = scanRow * 8

    static func bug(_ t: Double, _ out: inout [Double]) {
        clear(&out)
        let u = positiveModulo(t, bugPeriod)
        let presence = u < bugForm ? u / bugForm : u < bugFade ? 1 : 1 - (u - bugFade) / (bugPeriod - bugFade)
        sparkle(&out, t, 1 - 0.7 * presence)
        let legs = bugLegs[positiveModulo(floorInt(t / 0.3), bugLegs.count)]
        let solid = presence * 1.15
        let dim = 0.5 + 0.5 * presence
        for point in bugHead where dotHash(point.index, 21) < solid {
            light(&out, point.x, point.y, 0.95 * dim)
        }
        for point in bugAbdomen where dotHash(point.index, 21) < solid {
            light(&out, point.x, point.y, (point.x == 3 || point.x == 4 ? 0.6 : 0.85) * dim)
        }
        for point in bugAntennae where dotHash(point.index, 21) < solid {
            light(&out, point.x, point.y, 0.8 * dim)
        }
        for point in legs where dotHash(point.index, 21) < solid {
            light(&out, point.x, point.y, 0.8 * dim)
        }
        if presence >= 1 {
            let blink = u > 3.9 && u < 4.08
            for point in bugEyes { out[point.index] = blink ? 0.95 : 1.5 }
        }
        let row = floorInt(positiveModulo(t, bugScanRow * 8) / bugScanRow)
        for x in 0..<Grid.side {
            let index = cell(x, row)
            out[index] = out[index] > 0.3 ? min(1.5, out[index] + 0.45) : 0.5
            if row > 0 && out[index - Grid.side] < 0.22 { out[index - Grid.side] = 0.22 }
        }
        let k = floorInt(t / bugGlitch)
        if dotHash(k, 29) > 0.55 {
            let y = floorInt(dotHash(k, 31) * 8)
            let shift = dotHash(k, 37) > 0.5 ? 1 : -1
            let source = (0..<Grid.side).map { out[cell(positiveModulo($0 - shift, Grid.side), y)] }
            for x in 0..<Grid.side { out[cell(x, y)] = source[x] }
        }
    }

    static func blocks(_ t: Double, _ out: inout [Double]) {
        clear(&out)
        let step = positiveModulo(floorInt(t / blockStep), blockCycle)
        let flashing = step >= blockFilled && step < blockFilled + blockFlash
        let cleared = step - blockFilled - blockFlash
        for piece in blockPieces {
            if step < piece.start { break }
            let landed = step >= piece.land
            let y = landed ? piece.y : piece.y - (piece.land - step)
            let fresh = landed && step - piece.land < 2
            var value = !landed ? 1.1 : fresh ? 1.35 : 0.72
            if flashing { value = step % 2 == 1 ? 1.4 : 0.9 }
            for point in piece.cells {
                if cleared >= 0 && y + point.y >= Grid.side - cleared { continue }
                let shown = cleared >= 0 ? 0.72 * (1 - Double(cleared) / Double(blockClear)) + 0.1 : value
                light(&out, point.x, y + point.y, shown)
            }
        }
    }

    static func scan(_ t: Double, _ out: inout [Double]) {
        let pass = floor(t / scanPass)
        let u = t - pass * scanPass
        let row = floorInt(u / scanRow)
        let cursor = floorInt((u - Double(row) * scanRow) / scanRow * 9) - 1
        let noise = floor(t / 1.3)
        for index in 0..<Grid.cells {
            let x = index % Grid.side
            let y = index / Grid.side
            let h = dotHash(index, noise + pass * 17)
            var value = h > 0.62 ? 0.06 + 0.22 * h : 0
            if y < row { value = dotHash(index, pass + 31) > 0.5 ? 0.42 + (y == row - 1 ? 0.22 : 0) : 0 }
            if y == row { value = x < cursor ? 0.98 : x == cursor ? 1.5 : value }
            out[index] = value
        }
    }

    static func lines(_ t: Double, _ out: inout [Double]) {
        clear(&out)
        let u = positiveModulo(t, lineCycle)
        let line = floorInt(u / lineRead)
        for (k, width) in lineWidths.enumerated() {
            let y = k * 2
            let cursor = k == line ? floorInt((u - Double(line) * lineRead) / lineRead * Double(width + 1)) : -1
            for x in 0..<width {
                out[cell(x, y)] = k < line ? 0.6 : k > line ? 0.22 : x < cursor ? 0.9 : x == cursor ? 1.5 : 0.22
            }
        }
    }

    private static func sparkle(_ out: inout [Double], _ t: Double, _ amount: Double) {
        let k = floor(t / bugGlitch)
        for index in 0..<Grid.cells where dotHash(index, k) > 1 - 0.14 * amount {
            out[index] = max(out[index], 0.35 + 0.6 * dotHash(index, k + 0.5))
        }
    }

    private static func stackPieces() -> [Piece] {
        var board = [Bool](repeating: false, count: Grid.cells)
        var pieces: [Piece] = []
        var clock = 0
        for drop in blockDrops {
            let shape = GridPoint.bitmap(drop.rows)
            let height = drop.rows.count
            func fits(_ y: Int) -> Bool {
                shape.allSatisfy { point in
                    let row = y + point.y
                    return row < Grid.side && (row < 0 || !board[cell(drop.x + point.x, row)])
                }
            }
            var y = -height
            while fits(y + 1) { y += 1 }
            if y < 0 { break }
            for point in shape { board[cell(drop.x + point.x, y + point.y)] = true }
            let fall = y + height
            pieces.append(Piece(
                cells: shape.map { GridPoint(drop.x + $0.x, $0.y) },
                start: clock,
                land: clock + fall,
                y: y
            ))
            clock += fall + 1
        }
        return pieces
    }
}
