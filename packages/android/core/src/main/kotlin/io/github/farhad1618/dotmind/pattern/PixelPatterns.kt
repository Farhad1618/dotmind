package io.github.farhad1618.dotmind.pattern

import kotlin.math.floor
import kotlin.math.min

internal object Bug : Pattern {
    private const val PERIOD = 6.3
    private const val FORM = 1.4
    private const val FADE = 5.2
    private const val SCAN_ROW = 0.2
    private const val GLITCH = 0.35
    private val HEAD = Cells.bitmap(
        "........",
        "........",
        "..####..",
        ".######.",
    )
    private val ABDOMEN = Cells.bitmap(
        "........",
        "........",
        "........",
        "........",
        ".######.",
        ".######.",
        "..####..",
    )
    private val ANTENNAE = Cells.path(1 to 0, 2 to 1, 6 to 0, 5 to 1)
    private val EYES = Cells.path(2 to 3, 5 to 3)
    private val LEGS: Array<IntArray> = arrayOf(
        Cells.path(0 to 3, 7 to 3, 0 to 5, 7 to 5, 1 to 7, 6 to 7),
        Cells.path(0 to 4, 7 to 4, 0 to 6, 7 to 6, 2 to 7, 5 to 7),
    )
    private val HEAD_REVEAL = reveal(HEAD)
    private val ABDOMEN_REVEAL = reveal(ABDOMEN)
    private val ANTENNAE_REVEAL = reveal(ANTENNAE)
    private val LEGS_REVEAL: Array<DoubleArray> = Array(LEGS.size) { reveal(LEGS[it]) }
    private val ROW = FloatArray(GRID)

    override fun render(t: Double, out: FloatArray, context: PatternContext) {
        out.fill(0f)
        val u = positiveMod(t, PERIOD)
        val presence = if (u < FORM) u / FORM else if (u < FADE) 1.0 else 1 - (u - FADE) / (PERIOD - FADE)
        sparkle(out, t, 1 - 0.7 * presence)
        val leg = positiveMod(floor(t / 0.3), 2.0).toInt()
        val solid = presence * 1.15
        val dim = 0.5 + 0.5 * presence
        for (k in HEAD.indices) if (HEAD_REVEAL[k] < solid) out.raise(HEAD[k], 0.95 * dim)
        for (k in ABDOMEN.indices) {
            if (ABDOMEN_REVEAL[k] < solid) out.raise(ABDOMEN[k], (if (ABDOMEN[k] % GRID == 3 || ABDOMEN[k] % GRID == 4) 0.6 else 0.85) * dim)
        }
        for (k in ANTENNAE.indices) if (ANTENNAE_REVEAL[k] < solid) out.raise(ANTENNAE[k], 0.8 * dim)
        for (k in LEGS[leg].indices) if (LEGS_REVEAL[leg][k] < solid) out.raise(LEGS[leg][k], 0.8 * dim)
        if (presence >= 1) {
            val blink = u > 3.9 && u < 4.08
            for (cell in EYES) out[cell] = if (blink) 0.95f else 1.5f
        }
        val row = floor(positiveMod(t, SCAN_ROW * GRID) / SCAN_ROW).toInt()
        for (x in 0 until GRID) {
            val i = cellAt(x, row)
            out[i] = if (out[i] > 0.3) min(1.5, out[i] + 0.45).toFloat() else 0.5f
            if (row > 0 && out[i - GRID] < 0.22) out[i - GRID] = 0.22f
        }
        val k = floor(t / GLITCH)
        if (hash(k.toInt(), 29.0) > 0.55) {
            val y = floor(hash(k.toInt(), 31.0) * GRID).toInt()
            val shift = if (hash(k.toInt(), 37.0) > 0.5) 1 else -1
            for (x in 0 until GRID) ROW[x] = out[cellAt(Math.floorMod(x - shift, GRID), y)]
            for (x in 0 until GRID) out[cellAt(x, y)] = ROW[x]
        }
    }

    private fun reveal(cells: IntArray): DoubleArray = DoubleArray(cells.size) { hash(cells[it], 21.0) }

    private fun sparkle(out: FloatArray, t: Double, amount: Double) {
        val k = floor(t / GLITCH)
        for (i in 0 until CELLS) {
            if (hash(i, k) > 1 - 0.14 * amount) out.raise(i, 0.35 + 0.6 * hash(i, k + 0.5))
        }
    }
}

internal object Blocks : Pattern {
    private const val STEP = 0.075
    private const val FLASH = 4
    private const val CLEAR = 8

    private class Piece(val xs: IntArray, val ys: IntArray, val start: Int, val land: Int, val y: Int)

    private val DROPS: List<Pair<List<String>, Int>> = listOf(
        listOf("##", "##") to 0,
        listOf("####") to 4,
        listOf("##", "##") to 2,
        listOf("####") to 4,
        listOf("#..", "###") to 0,
        listOf("..#", "###") to 3,
        listOf("##", "##") to 6,
        listOf("####") to 1,
        listOf("##", "##") to 0,
        listOf("#", "#", "#") to 2,
        listOf("###") to 3,
        listOf("##", "##") to 6,
        listOf("###") to 3,
        listOf(".#.", "###") to 3,
    )

    private val PIECES: Array<Piece> = stack()
    private val FILLED = PIECES.last().land + 1
    private val CYCLE = FILLED + FLASH + CLEAR

    override fun render(t: Double, out: FloatArray, context: PatternContext) {
        out.fill(0f)
        val step = positiveMod(floor(t / STEP), CYCLE.toDouble()).toInt()
        val flashing = step >= FILLED && step < FILLED + FLASH
        val cleared = step - FILLED - FLASH
        for (piece in PIECES) {
            if (step < piece.start) break
            val landed = step >= piece.land
            val y = if (landed) piece.y else piece.y - (piece.land - step)
            val fresh = landed && step - piece.land < 2
            var v = if (!landed) 1.1 else if (fresh) 1.35 else 0.72
            if (flashing) v = if (step % 2 != 0) 1.4 else 0.9
            for (k in piece.xs.indices) {
                val row = y + piece.ys[k]
                if (cleared >= 0 && row >= GRID - cleared) continue
                out.light(piece.xs[k], row, if (cleared >= 0) 0.72 * (1 - cleared.toDouble() / CLEAR) + 0.1 else v)
            }
        }
    }

    private fun stack(): Array<Piece> {
        val board = BooleanArray(CELLS)
        val pieces = ArrayList<Piece>()
        var clock = 0
        for ((rows, x) in DROPS) {
            val shape = Cells.bitmap(*rows.toTypedArray())
            val cx = IntArray(shape.size) { shape[it] % GRID }
            val cy = IntArray(shape.size) { shape[it] / GRID }
            fun fits(y: Int): Boolean = cx.indices.all { k ->
                val row = y + cy[k]
                row < GRID && (row < 0 || !board[cellAt(x + cx[k], row)])
            }
            var y = -rows.size
            while (fits(y + 1)) y++
            if (y < 0) break
            for (k in cx.indices) board[cellAt(x + cx[k], y + cy[k])] = true
            val fall = y + rows.size
            pieces += Piece(IntArray(cx.size) { x + cx[it] }, cy, clock, clock + fall, y)
            clock += fall + 1
        }
        return pieces.toTypedArray()
    }
}

internal object Scan : Pattern {
    private const val ROW = 0.4
    private const val PASS = ROW * GRID

    override fun render(t: Double, out: FloatArray, context: PatternContext) {
        val pass = floor(t / PASS)
        val u = t - pass * PASS
        val row = floor(u / ROW).toInt()
        val cursor = floor(((u - row * ROW) / ROW) * 9).toInt() - 1
        val noise = floor(t / 1.3)
        for (i in 0 until CELLS) {
            val x = i % GRID
            val y = i / GRID
            val h = hash(i, noise + pass * 17)
            var v = if (h > 0.62) 0.06 + 0.22 * h else 0.0
            if (y < row) v = if (hash(i, pass + 31) > 0.5) 0.42 + (if (y == row - 1) 0.22 else 0.0) else 0.0
            if (y == row) v = if (x < cursor) 0.98 else if (x == cursor) 1.5 else v
            out[i] = v.toFloat()
        }
    }
}

internal object Lines : Pattern {
    private const val READ = 0.45
    private val WIDTHS = intArrayOf(8, 6, 7, 5)
    private val CYCLE = READ * WIDTHS.size + 0.6

    override fun render(t: Double, out: FloatArray, context: PatternContext) {
        out.fill(0f)
        val u = positiveMod(t, CYCLE)
        val line = floor(u / READ).toInt()
        for (k in WIDTHS.indices) {
            val w = WIDTHS[k]
            val y = k * 2
            val cursor = if (k == line) floor(((u - line * READ) / READ) * (w + 1)).toInt() else -1
            for (x in 0 until w) {
                out[cellAt(x, y)] = if (k < line) 0.6f else if (k > line) 0.22f else if (x < cursor) 0.9f else if (x == cursor) 1.5f else 0.22f
            }
        }
    }
}
