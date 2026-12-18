import SwiftUI
import UIKit
import XCTest
@testable import AnTuras

final class TideFontTests: XCTestCase {
    func testBundledTideCoversOpeningAndIrishVowels() throws {
        let font = try XCTUnwrap(UIFont(name: Font.tideName, size: 44))
        XCTAssertEqual(font.fontName, Font.tideName)
        let sample = "Gráinne Ní Mháille An Turas Her son was in prison. Maigh Eo Clew Bay Rockfleet Caisleán ÁÉÍÓÚáéíóú"
        assertCoverage(sample, font: font)
    }

    func testTideCoversAtlasStoryAndCalendarHeadings() throws {
        let font = try XCTUnwrap(UIFont(name: Font.tideName, size: 34))
        assertCoverage("An tOileán An Scéal An Cnuasach Ar Ais An Féilire", font: font)
        XCTAssertFalse(CountyStoryPackCatalog.packs.isEmpty)
        for pack in CountyStoryPackCatalog.packs {
            assertCoverage(pack.title, font: font)
            assertCoverage(pack.presentation.countyGa, font: font)
            for page in pack.pages {
                if page.exercise == nil { assertCoverage(page.title, font: font) }
                if let title = page.exercise?.completionTitle { assertCoverage(title, font: font) }
            }
            for word in pack.targetWords { assertCoverage(word.ga, font: font) }
        }
        for ritual in AtlasCalendarRitual.all {
            assertCoverage(ritual.title, font: font)
            assertCoverage(ritual.ga, font: font)
        }
    }

    private func assertCoverage(_ text: String, font: UIFont) {
        let characters = Array(text.precomposedStringWithCanonicalMapping.utf16)
        guard !characters.isEmpty else { return }
        var glyphs = [CGGlyph](repeating: 0, count: characters.count)
        XCTAssertTrue(CTFontGetGlyphsForCharacters(font, characters, &glyphs, characters.count), text)
    }
}
