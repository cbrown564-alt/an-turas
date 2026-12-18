import XCTest
import SwiftUI
@testable import AnTuras

final class CountyBoundaryAtlasTests: XCTestCase {
    private let rect = CGRect(x: 0, y: 0, width: 420, height: 560)

    func testEveryCountyHasABoundary() {
        let counties = ContentLoader.counties()
        XCTAssertEqual(counties.count, 32)
        for county in counties {
            XCTAssertNotNil(CountyBoundaryAtlas.path(for: county, in: rect), county.en)
        }
    }

    func testEveryBoundaryIsStoredAsIrishLonLat() {
        for boundary in CountyBoundaryAtlas.counties {
            for coordinate in boundary.rings.joined() {
                XCTAssertEqual(coordinate.count, 2, boundary.en)
                XCTAssertTrue((-10.7 ... -5.3).contains(coordinate[0]), "\(boundary.en) lon \(coordinate[0])")
                XCTAssertTrue((51.3 ... 55.5).contains(coordinate[1]), "\(boundary.en) lat \(coordinate[1])")
            }
        }
    }

    func testCountiesAreSurveyedOutlinesNotPlaceholders() throws {
        for boundary in CountyBoundaryAtlas.counties {
            let main = try XCTUnwrap(boundary.rings.first, boundary.en)
            XCTAssertGreaterThan(main.count, 80, "\(boundary.en) should carry coastline and border detail")

            // No skipped stretch of coast or border. The longest genuine straight edges
            // (the Shannon mouth, the Wexford beaches) are under 17 km; the retired
            // placeholders skipped up to 97 km.
            for (a, b) in zip(main, main.dropFirst() + [main[0]]) {
                let km = hypot((a[0] - b[0]) * 0.5948, a[1] - b[1]) * 111
                XCTAssertLessThan(km, 20, "\(boundary.en) jumps \(Int(km)) km")
            }
        }
    }

    func testCountyAnchorsFallInsideTheirOwnBoundary() throws {
        let box = Ireland.fit(in: rect)
        for county in ContentLoader.counties() {
            let path = try XCTUnwrap(CountyBoundaryAtlas.path(for: county, in: rect), county.en)
            let p = Ireland.point(lat: county.lat, lon: county.lon)
            let anchor = CGPoint(x: box.minX + p.x * box.height, y: box.minY + p.y * box.height)
            XCTAssertTrue(path.contains(anchor), county.en)
        }
    }

    func testNorthernAndSouthernSurveysShareTheirBorder() throws {
        func vertices(_ name: String) throws -> Set<[Double]> {
            let boundary = try XCTUnwrap(CountyBoundaryAtlas.counties.first { $0.en == name }, name)
            return Set(boundary.rings.joined())
        }
        // Each pair meets along the border, so a joint simplification leaves the same points on both
        // (at least one whole shared edge; Down and Louth meet only across Carlingford Lough).
        let borders = [("Derry", "Donegal"), ("Tyrone", "Donegal"), ("Fermanagh", "Donegal"),
                       ("Fermanagh", "Cavan"), ("Armagh", "Monaghan"), ("Down", "Louth"), ("Armagh", "Louth")]
        for (northern, southern) in borders {
            let shared = try vertices(northern).intersection(vertices(southern)).count
            XCTAssertGreaterThanOrEqual(shared, 2, "\(northern) and \(southern) should share border vertices")
        }
    }

    func testEveryCountyCarriesSourceAttribution() throws {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "county-boundaries", withExtension: "json"))
        let object = try JSONSerialization.jsonObject(with: Data(contentsOf: url)) as? [String: Any]
        let sources = try XCTUnwrap(object?["sources"] as? [[String: Any]])
        let attributed = Set(sources.flatMap { $0["counties"] as? [String] ?? [] })
        XCTAssertEqual(attributed, Set(CountyBoundaryAtlas.counties.map(\.en)))
        for source in sources {
            XCTAssertFalse((source["licence"] as? String ?? "").isEmpty)
            XCTAssertFalse((source["attribution"] as? String ?? "").isEmpty)
        }

        // Verify runtime CountyBoundaryAtlas.sources decodes both survey credits cleanly.
        XCTAssertEqual(CountyBoundaryAtlas.sources.count, 2)
        XCTAssertEqual(
            Set(CountyBoundaryAtlas.sources.flatMap(\.counties)),
            Set(CountyBoundaryAtlas.counties.map(\.en))
        )
        XCTAssertTrue(CountyBoundaryAtlas.sources.contains { $0.attribution.contains("Tailte Éireann") })
        XCTAssertTrue(CountyBoundaryAtlas.sources.contains { $0.licence.contains("Open Government Licence") })
    }
}
