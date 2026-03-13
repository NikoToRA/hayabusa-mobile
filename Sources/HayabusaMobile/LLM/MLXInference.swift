import Foundation
import MLXLLM
import MLXLMCommon

/// Hayabusa思想：MLXバックエンド直叩き（Pythonゼロ）
/// 対象モデル: mlx-community/Phi-3.5-mini-instruct-4bit
///             mlx-community/Qwen2.5-1.5B-Instruct-4bit（SE3向け軽量版）
actor MLXInference {
    private var model: any LanguageModel
    private var tokenizer: any Tokenizer

    // 生成パラメータ（構造化タスクに最適化）
    private let generateParams = GenerateParameters(
        temperature: 0.1,   // 低温度 = 確定的出力（構造化に必須）
        topP: 0.9,
        maxTokens: 512      // 構造化出力は短くていい
    )

    init() async throws {
        let config = ModelConfiguration(
            id: "mlx-community/Phi-3.5-mini-instruct-4bit"
        )
        let container = try await LLMModelFactory.shared.loadContainer(configuration: config)
        self.model = container.model
        self.tokenizer = container.tokenizer
    }

    func generate(prompt: String) async throws -> String {
        var result = ""
        for await token in try model.generate(
            input: .init(prompt: prompt),
            parameters: generateParams,
            context: .init()
        ) {
            result += token
        }
        return result
    }
}
