import SwiftUI

public struct DotMindTheme {
    public var background: Color
    public var edge: Color
    public var well: Color { didSet { wellIsDefault = false } }
    public var ink: Color { didSet { inkIsDefault = false } }
    public var peak: Color { didSet { peakIsDefault = false } }
    public var font: Font
    public var fontSize: CGFloat
    public var shimmerPeriod: Double
    public var auraNear: Double
    public var auraFar: Double
    private var wellIsDefault: Bool
    private var inkIsDefault: Bool
    private var peakIsDefault: Bool

    public init(
        background: Color? = nil,
        edge: Color? = nil,
        well: Color? = nil,
        ink: Color? = nil,
        peak: Color? = nil,
        font: Font? = nil,
        fontSize: CGFloat = 15,
        shimmerPeriod: Double = 2.4,
        auraNear: Double = 0.55,
        auraFar: Double = 0.2
    ) {
        self.background = background ?? Color(hex: 0x0B0B0C)
        self.edge = edge ?? Color(hex: 0x26262A)
        self.well = well ?? Color(hex: 0x050506)
        self.ink = ink ?? Color(hex: 0x8A8A92)
        self.peak = peak ?? .white
        wellIsDefault = well == nil
        inkIsDefault = ink == nil
        peakIsDefault = peak == nil
        self.font = font ?? .system(size: fontSize, weight: .medium)
        self.fontSize = fontSize
        self.shimmerPeriod = shimmerPeriod
        self.auraNear = auraNear
        self.auraFar = auraFar
    }

    public static var standard: DotMindTheme { DotMindTheme() }

    func resolved(for variant: DotMindVariant) -> DotMindTheme {
        guard variant == .bare else { return self }
        var theme = self
        if wellIsDefault { theme.well = .clear }
        if inkIsDefault { theme.ink = Color.primary.opacity(0.6) }
        if peakIsDefault { theme.peak = .primary }
        return theme
    }
}

private struct DotMindThemeKey: EnvironmentKey {
    static var defaultValue: DotMindTheme { .standard }
}

extension EnvironmentValues {
    public var dotMindTheme: DotMindTheme {
        get { self[DotMindThemeKey.self] }
        set { self[DotMindThemeKey.self] = newValue }
    }
}

extension View {
    public func dotMindTheme(_ theme: DotMindTheme) -> some View {
        environment(\.dotMindTheme, theme)
    }
}
