import Foundation

extension SceneName {
    public var defaultColor: RGB {
        switch self {
        case .breathe: RGB(160, 160, 172)
        case .comet: RGB(143, 125, 255)
        case .radar: RGB(61, 123, 255)
        case .globe: RGB(74, 168, 255)
        case .code: RGB(255, 162, 31)
        case .pages: RGB(56, 210, 190)
        case .stack: RGB(255, 122, 26)
        case .prism: RGB(255, 190, 60)
        case .circuit: RGB(74, 168, 255)
        case .type: RGB(228, 228, 236)
        case .halo: RGB(255, 176, 32)
        case .cross: RGB(255, 74, 62)
        case .check: RGB(70, 220, 130)
        case .ember: RGB(255, 74, 42)
        case .orbit: RGB(61, 123, 255)
        case .serpent: RGB(154, 107, 255)
        case .pulse: RGB(255, 122, 26)
        case .fork: RGB(168, 120, 255)
        case .spiral: RGB(236, 84, 200)
        case .neural: RGB(150, 104, 255)
        case .magnifier: RGB(64, 196, 236)
        case .glyph: RGB(255, 214, 64)
        case .sort: RGB(255, 120, 32)
        case .rocket: RGB(236, 72, 196)
        case .verified: RGB(64, 214, 140)
        case .bug: RGB(72, 164, 255)
        case .blocks: RGB(255, 150, 40)
        case .scan: RGB(255, 82, 72)
        case .lines: RGB(64, 112, 255)
        }
    }

    public var drift: RGB? {
        switch self {
        case .bug: RGB(70, 220, 130)
        default: nil
        }
    }
}

public let sceneDriftSeconds = 5.0

public func sceneColor(_ color: RGB, drift: RGB?, at time: Double) -> RGB {
    guard let drift else { return color }
    let amount = 0.5 - 0.5 * cos(time * tau / sceneDriftSeconds)
    return color.mixed(with: drift, by: amount)
}
