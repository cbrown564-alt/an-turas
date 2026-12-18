import SwiftUI
import UIKit
import XCTest
@testable import AnTuras

final class TideFontTests: XCTestCase {
    func testBundledTideCoversOpeningAndIrishVowels() throws {
        let font = try XCTUnwrap(UIFont(name: Font.tideName, size: 44))
        XCTAssertEqual(font.fontName, Font.tideName)
        let sample = "Gráinne Ní Mháille An Turas Her son was in prison. Maigh Eo Clew Bay Rockfleet Caisleán ÁÉÍÓÚáéíóú"
        let characters = Array(sample.utf16)
        var glyphs = [CGGlyph](repeating: 0, count: characters.count)
        XCTAssertTrue(CTFontGetGlyphsForCharacters(font, characters, &glyphs, characters.count))
    }
}
