import Foundation

struct County: Decodable, Identifiable {
    let ga: String
    let en: String
    let province: String
    let lat: Double
    let lon: Double

    var id: String { en }
}

enum ContentLoader {
    static func counties() -> [County] {
        struct Atlas: Decodable { let counties: [County] }
        return decode(Atlas.self, from: "journey").counties
    }

    private static func decode<T: Decodable>(_ type: T.Type, from resource: String) -> T {
        guard let url = Bundle.main.url(forResource: resource, withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let value = try? JSONDecoder().decode(T.self, from: data)
        else {
            fatalError("\(resource).json missing or malformed — content is the product; fail loudly.")
        }
        return value
    }
}
