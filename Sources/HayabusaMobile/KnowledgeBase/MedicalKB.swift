import Foundation
import SQLite3

struct KBEntry {
    let id: Int
    let category: String
    let content: String
    let keywords: [String]
}

/// ローカル医療KB（SQLite）
/// 知識はLLMに持たせず、ここで管理する（Hayabusa思想の構造化分離）
class MedicalKB {
    private var db: OpaquePointer?

    init() throws {
        let path = Self.dbPath()
        guard sqlite3_open(path, &db) == SQLITE_OK else {
            throw KBError.openFailed
        }
        try createTableIfNeeded()
    }

    deinit {
        sqlite3_close(db)
    }

    // MARK: - 検索（キーワードマッチ）
    func search(query: String, topK: Int = 3) async throws -> [KBEntry] {
        let keywords = extractKeywords(from: query)
        var results: [KBEntry] = []

        for keyword in keywords {
            let entries = try queryByKeyword(keyword)
            results.append(contentsOf: entries)
        }

        // 重複除去 + 上位K件
        let unique = Array(Dictionary(grouping: results, by: { $0.id })
            .compactMapValues { $0.first }
            .values)
            .prefix(topK)

        return Array(unique)
    }

    // MARK: - 登録
    func insert(category: String, content: String, keywords: [String]) throws {
        let keywordsStr = keywords.joined(separator: ",")
        let sql = "INSERT INTO entries (category, content, keywords) VALUES (?, ?, ?);"
        var stmt: OpaquePointer?
        sqlite3_prepare_v2(db, sql, -1, &stmt, nil)
        sqlite3_bind_text(stmt, 1, category, -1, nil)
        sqlite3_bind_text(stmt, 2, content, -1, nil)
        sqlite3_bind_text(stmt, 3, keywordsStr, -1, nil)
        sqlite3_step(stmt)
        sqlite3_finalize(stmt)
    }

    // MARK: - Private
    private func createTableIfNeeded() throws {
        let sql = """
        CREATE TABLE IF NOT EXISTS entries (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            category TEXT NOT NULL,
            content TEXT NOT NULL,
            keywords TEXT NOT NULL
        );
        """
        sqlite3_exec(db, sql, nil, nil, nil)
    }

    private func queryByKeyword(_ keyword: String) throws -> [KBEntry] {
        let sql = "SELECT id, category, content, keywords FROM entries WHERE keywords LIKE ? OR content LIKE ? LIMIT 5;"
        var stmt: OpaquePointer?
        sqlite3_prepare_v2(db, sql, -1, &stmt, nil)
        let pattern = "%\(keyword)%"
        sqlite3_bind_text(stmt, 1, pattern, -1, nil)
        sqlite3_bind_text(stmt, 2, pattern, -1, nil)

        var results: [KBEntry] = []
        while sqlite3_step(stmt) == SQLITE_ROW {
            let id = Int(sqlite3_column_int(stmt, 0))
            let category = String(cString: sqlite3_column_text(stmt, 1))
            let content = String(cString: sqlite3_column_text(stmt, 2))
            let keywords = String(cString: sqlite3_column_text(stmt, 3)).split(separator: ",").map(String.init)
            results.append(KBEntry(id: id, category: category, content: content, keywords: keywords))
        }
        sqlite3_finalize(stmt)
        return results
    }

    private func extractKeywords(from text: String) -> [String] {
        // 簡易キーワード抽出（助詞除去）
        let stopWords = Set(["は", "が", "を", "に", "で", "の", "と", "も", "や", "か", "て", "し", "い", "た"])
        return text.components(separatedBy: .whitespaces + .punctuationCharacters)
            .filter { $0.count >= 2 && !stopWords.contains($0) }
    }

    private static func dbPath() -> String {
        let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        return docs.appendingPathComponent("medical_kb.sqlite").path
    }

    enum KBError: Error {
        case openFailed
    }
}

private extension CharacterSet {
    static let whitespaces = CharacterSet.whitespaces
    static let punctuationCharacters = CharacterSet.punctuationCharacters

    static func +(lhs: CharacterSet, rhs: CharacterSet) -> CharacterSet {
        lhs.union(rhs)
    }
}
