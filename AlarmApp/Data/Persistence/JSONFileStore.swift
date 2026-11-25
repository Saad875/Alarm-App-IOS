import Foundation

/// Very small persistence helper: stores an array of Codable items as a JSON file in Documents.
final class JSONFileStore<Item: Codable> {
    private let url: URL
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()

    init(fileName: String, directory: URL? = nil) {
        let folder = directory ?? FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        url = folder.appendingPathComponent(fileName)
    }

    func load() throws -> [Item] {
        guard FileManager.default.fileExists(atPath: url.path) else { return [] }
        let data = try Data(contentsOf: url)
        return try decoder.decode([Item].self, from: data)
    }

    func save(_ items: [Item]) throws {
        let data = try encoder.encode(items)
        try data.write(to: url, options: .atomic)
    }
}

extension JSONFileStore where Item: Identifiable {
    /// Inserts the item, or replaces the one with the same id.
    func upsert(_ item: Item) throws {
        var items = try load()
        if let index = items.firstIndex(where: { $0.id == item.id }) {
            items[index] = item
        } else {
            items.append(item)
        }
        try save(items)
    }

    func remove(id: Item.ID) throws {
        var items = try load()
        items.removeAll { $0.id == id }
        try save(items)
    }
}
