package io.github.farhad1618.dotmind

import io.github.farhad1618.dotmind.pattern.cos
import io.github.farhad1618.dotmind.pattern.TAU

public object SceneDrift {
    public const val SECONDS: Double = 5.0

    public operator fun get(scene: Scene): Rgb? = when (scene) {
        Scene.BUG -> Rgb(70, 220, 130)
        else -> null
    }

    public fun color(base: Rgb, drift: Rgb?, t: Double): Rgb {
        if (drift == null) return base
        return base.mix(drift, 0.5 - 0.5 * cos(t * TAU / SECONDS))
    }

    internal fun colorInto(base: Rgb, drift: Rgb?, t: Double, out: DoubleArray) {
        val k = if (drift != null) 0.5 - 0.5 * cos(t * TAU / SECONDS) else 0.0
        val to = drift ?: base
        out[0] = base.red + (to.red - base.red) * k
        out[1] = base.green + (to.green - base.green) * k
        out[2] = base.blue + (to.blue - base.blue) * k
    }
}

public object SceneColors {
    private val colors: Array<Rgb> = Array(Scene.entries.size) { index -> colorOf(Scene.entries[index]) }

    public operator fun get(scene: Scene): Rgb = colors[scene.ordinal]

    private fun colorOf(scene: Scene): Rgb = when (scene) {
        Scene.BREATHE -> Rgb(160, 160, 172)
        Scene.COMET -> Rgb(143, 125, 255)
        Scene.RADAR -> Rgb(61, 123, 255)
        Scene.GLOBE -> Rgb(74, 168, 255)
        Scene.CODE -> Rgb(255, 162, 31)
        Scene.PAGES -> Rgb(56, 210, 190)
        Scene.STACK -> Rgb(255, 122, 26)
        Scene.PRISM -> Rgb(255, 190, 60)
        Scene.CIRCUIT -> Rgb(74, 168, 255)
        Scene.TYPE -> Rgb(228, 228, 236)
        Scene.HALO -> Rgb(255, 176, 32)
        Scene.CROSS -> Rgb(255, 74, 62)
        Scene.CHECK -> Rgb(70, 220, 130)
        Scene.EMBER -> Rgb(255, 74, 42)
        Scene.ORBIT -> Rgb(61, 123, 255)
        Scene.SERPENT -> Rgb(154, 107, 255)
        Scene.PULSE -> Rgb(255, 122, 26)
        Scene.FORK -> Rgb(168, 120, 255)
        Scene.SPIRAL -> Rgb(236, 84, 200)
        Scene.NEURAL -> Rgb(150, 104, 255)
        Scene.MAGNIFIER -> Rgb(64, 196, 236)
        Scene.GLYPH -> Rgb(255, 214, 64)
        Scene.SORT -> Rgb(255, 120, 32)
        Scene.ROCKET -> Rgb(236, 72, 196)
        Scene.VERIFIED -> Rgb(64, 214, 140)
        Scene.BUG -> Rgb(72, 164, 255)
        Scene.BLOCKS -> Rgb(255, 150, 40)
        Scene.SCAN -> Rgb(255, 82, 72)
        Scene.LINES -> Rgb(64, 112, 255)
    }
}
