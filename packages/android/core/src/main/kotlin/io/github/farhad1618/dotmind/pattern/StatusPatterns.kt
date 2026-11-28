package io.github.farhad1618.dotmind.pattern

import kotlin.math.floor
import kotlin.math.max

internal object Type : Pattern {
    override fun render(t: Double, out: FloatArray, context: PatternContext) {
        out.fill(0f)
        val total = floor(context.progress / 4).toInt()
        var line = 0
        var used = 0
        while (used + lineLength(line) <= total) {
            used += lineLength(line)
            line++
        }
        val pos = total - used
        val first = max(0, line - 7)
        for (k in first..line) {
            val row = k - first
            val n = if (k < line) lineLength(k) else pos
            val value = if (k == line) 0.85f else 0.5f
            for (x in 0 until n) out[cellAt(x, row)] = value
            if (k == line && pos < GRID) out[cellAt(pos, row)] = if (sin(t * 10) > -0.2) 1.45f else 0.25f
        }
    }

    private fun lineLength(k: Int): Int = 3 + floor(hash(k, 7.0) * 5).toInt()
}

internal object Halo : Pattern {
    override fun render(t: Double, out: FloatArray, context: PatternContext) {
        out.fill(0f)
        out.trail(Cells.RING12, t * 10, 6, 0.68)
        out.raiseAll(Cells.CENTER, 0.15 + (0.5 + 0.5 * sin(t * 2.2)) * 0.35)
    }
}

internal object Cross : Pattern {
    override fun render(t: Double, out: FloatArray, context: PatternContext) {
        out.fill(0f)
        val flash = if (t < 0.9) {
            if (sin(t * 22) > 0) 1.4 else 0.35
        } else {
            0.85 + 0.15 * sin(t * 2)
        }
        out.raiseAll(Cells.CROSS, flash)
    }
}

internal object Check : Pattern {
    override fun render(t: Double, out: FloatArray, context: PatternContext) {
        out.fill(0f)
        val drawn = t * 14
        val settled = if (t > 1.2) 0.8 + 0.1 * sin(t * 2) else 1.1
        for (k in Cells.CHECK_STROKE.indices) {
            if (k < drawn) out[Cells.CHECK_STROKE[k]] = (if (k + 1 > drawn) 1.45 else settled).toFloat()
        }
    }
}

internal object Fork : Pattern {
    private const val STEP = 0.14
    private const val GROWN = 11
    private const val CYCLE = 14
    private val CELLS_AT: IntArray = Cells.path(
        3 to 7, 4 to 7, 3 to 6, 4 to 6, 3 to 5, 4 to 5,
        2 to 4, 5 to 4, 1 to 3, 6 to 3, 1 to 2, 6 to 2,
        0 to 1, 2 to 1, 5 to 1, 7 to 1, 0 to 0, 2 to 0, 5 to 0, 7 to 0,
    )
    private val DEPTHS: IntArray = intArrayOf(0, 0, 1, 1, 2, 2, 3, 3, 4, 4, 5, 5, 6, 6, 6, 6, 7, 7, 7, 7)

    override fun render(t: Double, out: FloatArray, context: PatternContext) {
        out.fill(0f)
        val g = positiveMod(t / STEP, CYCLE.toDouble())
        val front = floor(g).toInt()
        val fade = if (g >= GROWN) (CYCLE - g) / (CYCLE - GROWN) else 1.0
        for (k in CELLS_AT.indices) {
            val d = DEPTHS[k]
            if (d > front) continue
            val v = if (d == front) 1.4 else 0.5 + 0.35 * (0.5 + 0.5 * sin(t * 5 - d * 0.9))
            out[CELLS_AT[k]] = (v * fade).toFloat()
        }
    }
}

internal object Spiral : Pattern {
    private const val STEP = 0.045
    private const val TAIL = 10
    private const val REST = 12

    override fun render(t: Double, out: FloatArray, context: PatternContext) {
        out.fill(0f)
        val length = Cells.SPIRAL.size
        val head = floor(positiveMod(t / STEP, (length + REST).toDouble())).toInt()
        val rest = head - length
        out.raiseAll(Cells.CENTER, if (rest >= 0) 0.2 + 1.2 * (1 - rest.toDouble() / REST) else 0.2)
        for (k in 0 until TAIL) {
            val i = head - k
            if (i < 0 || i >= length) continue
            out.raise(Cells.SPIRAL[i], if (k == 0) 1.4 else pow(0.8, k) * 1.05)
        }
    }
}
