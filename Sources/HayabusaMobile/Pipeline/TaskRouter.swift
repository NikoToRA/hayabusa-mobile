import Foundation

/// Hayabusa思想：右ツールに右タスク
/// ルールベースで分類 → LLM呼び出し最小化
enum TaskType {
    case simpleFormat   // テンプレート充填のみ（LLM不要）
    case structuring    // 情報抽出→構造化（LLM必要）
    case complex        // 複雑な推論（LLM + KB検索）
}

struct TaskRouter {
    // MARK: - 閾値
    private static let shortTextThreshold = 50
    private static let complexKeywords = ["鑑別", "原因", "なぜ", "推論", "考えられる"]

    static func route(_ input: String) -> TaskType {
        let trimmed = input.trimmingCharacters(in: .whitespaces)

        // 短文 + テンプレートキーワード → ルールで処理
        if trimmed.count < shortTextThreshold && !containsComplexKeywords(trimmed) {
            return .simpleFormat
        }

        // 複雑な推論キーワード → KB検索付きで処理
        if containsComplexKeywords(trimmed) {
            return .complex
        }

        return .structuring
    }

    private static func containsComplexKeywords(_ text: String) -> Bool {
        complexKeywords.contains { text.contains($0) }
    }
}
