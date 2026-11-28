import SwiftUI
import XCTest
@testable import DotMind

final class BareVariantTests: XCTestCase {
    func testBareIsTheDefaultVariant() {
        XCTAssertEqual(DotMindVariant.standard, .bare)
    }

    func testBareHasNoWellAndTakesTheHostTextColour() {
        let theme = DotMindTheme.standard.resolved(for: .bare)
        XCTAssertEqual(theme.well, .clear)
        XCTAssertEqual(theme.ink, Color.primary.opacity(0.6))
        XCTAssertEqual(theme.peak, .primary)
    }

    func testCallerColoursWinInBare() {
        let theme = DotMindTheme(well: .blue, ink: .red, peak: .green).resolved(for: .bare)
        XCTAssertEqual(theme.well, .blue)
        XCTAssertEqual(theme.ink, .red)
        XCTAssertEqual(theme.peak, .green)
        var edited = DotMindTheme.standard
        edited.ink = .orange
        XCTAssertEqual(edited.resolved(for: .bare).ink, .orange)
    }

    func testPillKeepsItsColours() {
        let theme = DotMindTheme.standard.resolved(for: .pill)
        XCTAssertEqual(theme.well, Color(hex: 0x050506))
        XCTAssertEqual(theme.ink, Color(hex: 0x8A8A92))
        XCTAssertEqual(theme.peak, .white)
    }

    func testBareShimmerGlowIsThePeak() {
        let bare = DotMindTheme.standard.resolved(for: .bare)
        XCTAssertEqual(ShimmerLabel.glow(for: .bare, theme: bare, scene: .purple), bare.peak)
        XCTAssertEqual(ShimmerLabel.glow(for: .pill, theme: .standard, scene: .purple), .purple)
    }
}
