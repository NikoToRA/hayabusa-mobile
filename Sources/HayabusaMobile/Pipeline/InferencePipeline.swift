import Foundation

/// Hayabusa思想：複数バックエンドのパイプライン
/// Router → KB検索 → LLM（必要な場合のみ） → Formatter
actor InferencePipeline {
    private let llm: MLXInference
    private let kb: MedicalKB
    private let formatter: OutputFormatter

    init() async throws {
        self.llm = try await MLXInference()
        self.kb = try MedicalKB()
        self.formatter = OutputFormatter()
    }

    func run(input: String, outputFormat: OutputFormat) async throws -> StructuredOutput {
        let taskType = TaskRouter.route(input)

        switch taskType {
        case .simpleFormat:
            // LLM不使用 → ルールベースで即時返却
            return formatter.formatDirect(input: input, format: outputFormat)

        case .structuring:
            // LLM呼び出し（KB検索なし）
            let prompt = buildPrompt(input: input, context: nil, format: outputFormat)
            let raw = try await llm.generate(prompt: prompt)
            return formatter.parse(raw: raw, format: outputFormat)

        case .complex:
            // KB検索 → コンテキスト注入 → LLM
            let context = try await kb.search(query: input, topK: 3)
            let prompt = buildPrompt(input: input, context: context, format: outputFormat)
            let raw = try await llm.generate(prompt: prompt)
            return formatter.parse(raw: raw, format: outputFormat)
        }
    }

    // MARK: - プロンプト構築
    private func buildPrompt(input: String, context: [KBEntry]?, format: OutputFormat) -> String {
        var prompt = ""

        if let context, !context.isEmpty {
            prompt += "【参考情報】\n"
            for entry in context {
                prompt += "- \(entry.content)\n"
            }
            prompt += "\n"
        }

        prompt += format.systemInstruction
        prompt += "\n\n【入力】\n\(input)\n\n【出力】\n"
        return prompt
    }
}
