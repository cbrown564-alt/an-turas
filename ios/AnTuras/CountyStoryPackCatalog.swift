import Foundation

enum CountyStoryPackCatalog {
    private static let bundledNames = [
        "mayo.grainne-1593",
        "offaly.cross-of-the-scriptures",
        "dublin.sihtric-penny",
        "meath.trim-de-lacy",
    ]

    private static let bundledEnvelopes: [CountyStoryPackEnvelope] = bundledNames.compactMap(loadEnvelope(named:))

    /// Installed version-two packs may replace a bundled pack only when they
    /// validate and carry an equal or newer revision. Ordering remains the
    /// authored road order from `bundledNames`.
    static let envelopes: [CountyStoryPackEnvelope] = {
        let installed = CountyStoryPackStore.installedEnvelopes()
        return bundledEnvelopes.map { bundled in
            guard let candidate = installed[bundled.pack.id],
                  candidate.pack.revision >= bundled.pack.revision else {
                return bundled
            }
            return candidate
        }
    }()
    static let packs: [CountyStoryPack] = envelopes.compactMap { envelope in
        guard (try? CountyStoryPackValidator.validate(envelope)) != nil else { return nil }
        return envelope.pack
    }

    static func pack(id: String) -> CountyStoryPack? {
        packs.first { $0.id == id }
    }

    private static func loadEnvelope(named name: String) -> CountyStoryPackEnvelope? {
        let url = Bundle.main.url(forResource: name, withExtension: "json", subdirectory: "CountyStories")
            ?? Bundle.main.url(forResource: name, withExtension: "json")
        guard let url, let data = try? Data(contentsOf: url) else { return nil }
        return try? JSONDecoder().decode(CountyStoryPackEnvelope.self, from: data)
    }
}

/// D29 freeze: the representative Clew Bay Learning run. This fixture is
/// decoded straight from the bundle and is never installed, promoted, or run
/// through the production twenty-word county gate — it proves the shared shell
/// on nine frozen steps without mutating production Mayo content.
enum CountyFreezeRunFixture {
    static let packID = "mayo.clew-bay-freeze"

    /// The nine frozen steps in their fixed order (D29).
    static let stepPageIDs = [
        "mayo.clew-bay.listen-farraige",
        "mayo.clew-bay.match-coast",
        "mayo.clew-bay.build-origin",
        "mayo.clew-bay.type-origin",
        "mayo.clew-bay.conversation-origin",
        "mayo.clew-bay.speak-origin",
        "mayo.clew-bay.comprehend-coast",
        "mayo.clew-bay.completion",
        "mayo.clew-bay.review-struggle",
    ]

    static func pack() -> CountyStoryPack? {
        CountyFixturePackLoader.pack(id: packID)
    }
}

/// D30 phrase-family B proof: hear one *farraige* member, build another.
/// Sibling fixture — does not mutate the D29 Clew Bay freeze or production Mayo.
enum CountyFarraigeFamilyBFixture {
    static let packID = "mayo.farraige-family-b"

    static let stepPageIDs = [
        "mayo.farraige-family.shoreline",
        "mayo.farraige-family.build-sea-here",
    ]

    static func pack() -> CountyStoryPack? {
        CountyFixturePackLoader.pack(id: packID)
    }
}

/// D30 phrase-family C proof: encounter one *farraige* member, delay, type another.
/// Sibling fixture — does not mutate D29, B, or production Mayo.
enum CountyFarraigeFamilyCFixture {
    static let packID = "mayo.farraige-family-c"

    static let stepPageIDs = [
        "mayo.farraige-family-c.encounter-sea-here",
        "mayo.farraige-family-c.bay-delay",
        "mayo.farraige-family-c.delayed-where-sea",
    ]

    static let encounterPageID = "mayo.farraige-family-c.encounter-sea-here"
    static let delayedPageID = "mayo.farraige-family-c.delayed-where-sea"

    static func pack() -> CountyStoryPack? {
        CountyFixturePackLoader.pack(id: packID)
    }
}

enum CountyFixturePackLoader {
    static func pack(id: String) -> CountyStoryPack? {
        let url = Bundle.main.url(
            forResource: id,
            withExtension: "json",
            subdirectory: "Fixtures"
        ) ?? Bundle.main.url(forResource: id, withExtension: "json")
        guard let url,
              let data = try? Data(contentsOf: url),
              let envelope = try? JSONDecoder().decode(CountyStoryPackEnvelope.self, from: data) else {
            return nil
        }
        return envelope.pack
    }
}

/// D30 phrase-family member index loaded from bundled county family files.
enum PhraseFamilyCatalog {
    struct Member: Equatable {
        let id: String
        let text: String
        let lexemeID: String
    }

    private struct FamilyFile: Decodable {
        let county: String
        let lexemeID: String
        let members: [MemberFile]

        private enum CodingKeys: String, CodingKey {
            case county, target, members
            case lexemeID = "lexeme_id"
        }

        private struct Target: Decodable {
            let lexemeID: String
            enum CodingKeys: String, CodingKey { case lexemeID = "lexeme_id" }
        }

        init(from decoder: Decoder) throws {
            let values = try decoder.container(keyedBy: CodingKeys.self)
            county = try values.decode(String.self, forKey: .county)
            if let legacy = try values.decodeIfPresent(String.self, forKey: .lexemeID) {
                lexemeID = legacy
            } else {
                lexemeID = try values.decode(Target.self, forKey: .target).lexemeID
            }
            members = try values.decode([MemberFile].self, forKey: .members)
        }
    }

    private struct MemberFile: Decodable {
        let id: String
        let text: String

        private enum CodingKeys: String, CodingKey { case id, text, irish }
        private struct Irish: Decodable { let text: String }

        init(from decoder: Decoder) throws {
            let values = try decoder.container(keyedBy: CodingKeys.self)
            id = try values.decode(String.self, forKey: .id)
            if let legacy = try values.decodeIfPresent(String.self, forKey: .text) {
                text = legacy
            } else {
                text = try values.decode(Irish.self, forKey: .irish).text
            }
        }
    }

    private static var cache: [String: [String: Member]] = [:]

    static func members(forCounty county: String) -> [String: Member] {
        if let cached = cache[county] { return cached }
        var map: [String: Member] = [:]
        for url in familyURLs(forCounty: county) {
            guard let data = try? Data(contentsOf: url),
                  let family = try? JSONDecoder().decode(FamilyFile.self, from: data),
                  family.county == county else {
                continue
            }
            for member in family.members {
                map[member.id] = Member(id: member.id, text: member.text, lexemeID: family.lexemeID)
            }
        }
        cache[county] = map
        return map
    }

    /// Clears the in-memory index (tests).
    static func resetCache() {
        cache.removeAll()
    }

    private static func familyURLs(forCounty county: String) -> [URL] {
        let bundle = Bundle.main
        let candidates = [
            bundle.urls(forResourcesWithExtension: "json", subdirectory: "PhraseFamilies/\(county)"),
            bundle.urls(forResourcesWithExtension: "json", subdirectory: county),
            bundle.urls(forResourcesWithExtension: "json", subdirectory: "PhraseFamilies"),
        ].compactMap { $0 }
        if let nested = candidates.first(where: { !$0.isEmpty }) {
            return nested.filter(isFamilyFile)
        }
        // Xcode may flatten resources. Decoding checks county before indexing members.
        let root = bundle.urls(forResourcesWithExtension: "json", subdirectory: nil) ?? []
        return root.filter(isFamilyFile)
    }

    private static func isFamilyFile(_ url: URL) -> Bool {
        url.lastPathComponent.hasSuffix(".v1.json") || url.lastPathComponent.hasSuffix(".v2.json")
    }
}

enum CountyStoryPackStore {
    @discardableResult
    static func install(data: Data) throws -> URL {
        let envelope = try JSONDecoder().decode(CountyStoryPackEnvelope.self, from: data)
        try CountyStoryPackValidator.validate(envelope)
        let folder = try packsFolder()
        let destination = folder
            .appendingPathComponent(safeFilename(for: envelope.pack.id))
            .appendingPathExtension("json")
        try data.write(to: destination, options: [.atomic])
        return destination
    }

    static func validate(data: Data) throws -> CountyPackReport {
        let envelope = try JSONDecoder().decode(CountyStoryPackEnvelope.self, from: data)
        return try CountyStoryPackValidator.validate(envelope)
    }

    static func installedEnvelopes() -> [String: CountyStoryPackEnvelope] {
        guard let folder = try? packsFolder(),
              let urls = try? FileManager.default.contentsOfDirectory(
                at: folder,
                includingPropertiesForKeys: nil,
                options: [.skipsHiddenFiles]
              ) else { return [:] }

        var result: [String: CountyStoryPackEnvelope] = [:]
        for url in urls where url.pathExtension.lowercased() == "json" {
            guard let data = try? Data(contentsOf: url),
                  let envelope = try? JSONDecoder().decode(CountyStoryPackEnvelope.self, from: data),
                  (try? CountyStoryPackValidator.validate(envelope)) != nil else { continue }
            if let current = result[envelope.pack.id],
               current.pack.revision > envelope.pack.revision {
                continue
            }
            result[envelope.pack.id] = envelope
        }
        return result
    }

    private static func packsFolder() throws -> URL {
        let root = try FileManager.default.url(
            for: .applicationSupportDirectory,
            in: .userDomainMask,
            appropriateFor: nil,
            create: true
        )
        let folder = root.appendingPathComponent("CountyPacks", isDirectory: true)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        return folder
    }

    private static func safeFilename(for packID: String) -> String {
        packID.map { character in
            character.isLetter || character.isNumber || character == "." || character == "-"
                ? String(character)
                : "-"
        }.joined()
    }
}
