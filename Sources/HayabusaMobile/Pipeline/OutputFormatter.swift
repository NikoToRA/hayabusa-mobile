import Foundation

enum OutputFormat {
    case soap
    case json(schema: String)
    case icd10
    case freeText

    var systemInstruction: String {
        switch self {
        case .soap:
            return """
            以下をSOAP形式で構造化してください。
            必ずこの形式で出力し、余分な文章を含めないこと。
            S（主観的情報）:
            O（客観的情報）:
            A（評価）:
            P（計画）:
            """
        case .json(let schema):
            return """
            以下をJSON形式で出力してください。
            スキーマ: \(schema)
            JSONのみ出力し、説明文は含めないこと。
            """
        case .icd10:
            return """
            症状からICD-10コードを特定してください。
            形式: {"code": "X00.0", "name": "疾患名", "confidence": 0.0-1.0}
            """
        case .freeText:
            return "以下を簡潔にまとめてください。"
        }
    }
}

struct StructuredOutput {
    let raw: String
    let format: OutputFormat
    let data: [String: Any]?
}

struct OutputFormatter {
    func formatDirect(input: String, format: OutputFormat) -> StructuredOutput {
        StructuredOutput(raw: input, format: format, data: nil)
    }

    func parse(raw: String, format: OutputFormat) -> StructuredOutput {
        switch format {
        case .json, .icd10:
            let data = parseJSON(raw)
            return StructuredOutput(raw: raw, format: format, data: data)
        default:
            return StructuredOutput(raw: raw, format: format, data: nil)
        }
    }

    private func parseJSON(_ text: String) -> [String: Any]? {
        // JSONブロックを抽出
        let pattern = #"\{[\s\S]*\}"#
        guard let range = text.range(of: pattern, options: .regularExpression),
              let data = text[range].data(using: .utf8),
              let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any]
        else { return nil }
        return json
    }
}
