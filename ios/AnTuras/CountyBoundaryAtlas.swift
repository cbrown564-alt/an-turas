import SwiftUI

/// Simplified county geometry for the atlas, as [lon, lat] rings. The source has
/// been reduced for a phone-sized map: coastlines and meaningful islands remain,
/// while survey-level detail that would render as visual noise has been removed.
/// All 32 counties are rebuilt together from Tailte Éireann (CC BY 4.0) and OSNI
/// (OGL v3.0) open data by `tools/build_county_boundaries.py`; the JSON's `sources`
/// array carries the required attribution.
struct CountyBoundary: Decodable {
    let en: String
    let rings: [[[Double]]]
}

struct CountyBoundarySource: Decodable, Identifiable, Equatable {
    let counties: [String]
    let dataset: String
    let publisher: String
    let licence: String
    let attribution: String
    let url: String
    let processing: String

    var id: String { "\(publisher)|\(dataset)" }
}

enum CountyBoundaryAtlas {
    private struct Document: Decodable {
        let sources: [CountyBoundarySource]?
        let counties: [CountyBoundary]
    }

    private static let loadedDocument: Document = {
        guard let url = Bundle.main.url(forResource: "county-boundaries", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let document = try? JSONDecoder().decode(Document.self, from: data)
        else {
            fatalError("county-boundaries.json missing or malformed — the atlas cannot lose its counties.")
        }
        return document
    }()

    static var counties: [CountyBoundary] { loadedDocument.counties }
    static var sources: [CountyBoundarySource] { loadedDocument.sources ?? [] }

    static func path(for county: County, in rect: CGRect) -> Path? {
        guard let boundary = counties.first(where: { $0.en == county.en }) else { return nil }

        let box = Ireland.fit(in: rect)
        func place(_ coordinate: [Double]) -> CGPoint {
            // Every county is stored as [lon, lat]; see `sources` in the JSON.
            let normalized = Ireland.point(lat: coordinate[1], lon: coordinate[0])
            return CGPoint(x: box.minX + normalized.x * box.height,
                           y: box.minY + normalized.y * box.height)
        }

        var path = Path()
        for ring in boundary.rings where ring.count >= 3 {
            path.move(to: place(ring[0]))
            for coordinate in ring.dropFirst() { path.addLine(to: place(coordinate)) }
            path.closeSubpath()
        }
        return path
    }
}
