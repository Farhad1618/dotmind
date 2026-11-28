package io.github.farhad1618.dotmind.compose

import androidx.compose.ui.graphics.Color
import org.junit.Assert.assertEquals
import org.junit.Test

class DotMindVariantDefaultTest {
    @Test
    fun bareIsTheDefaultVariant() {
        assertEquals(DotMindVariant.Bare, DotMindDefaults.Variant)
    }

    @Test
    fun bareHasNoWellAndFollowsTheSystemTheme() {
        val dark = DotMindDefaults.bareColors(dark = true)
        assertEquals(Color.Transparent, dark.well)
        assertEquals(Color.White, dark.peak)
        assertEquals(Color.White.copy(alpha = 0.6f), dark.ink)
        val light = DotMindDefaults.bareColors(dark = false)
        assertEquals(Color.Transparent, light.well)
        assertEquals(Color.Black, light.peak)
        assertEquals(Color.Black.copy(alpha = 0.6f), light.ink)
    }

    @Test
    fun thePillKeepsItsColours() {
        assertEquals(Color(0xFF050506), DotMindDefaults.Colors.well)
        assertEquals(Color(0xFF8A8A92), DotMindDefaults.Colors.ink)
        assertEquals(Color.White, DotMindDefaults.Colors.peak)
        assertEquals(Color(0xFF0B0B0C), DotMindDefaults.Colors.background)
    }

    @Test
    fun theBareShimmerGlowIsThePeak() {
        val bare = DotMindDefaults.bareColors(dark = false)
        assertEquals(Color.Black, shimmerGlow(DotMindVariant.Bare, bare, Color.Magenta))
        assertEquals(Color.Magenta, shimmerGlow(DotMindVariant.Pill, DotMindDefaults.Colors, Color.Magenta))
    }
}
