import Foundation

// MARK: - エントリポイント（動作確認用CLI）
// iOSアプリ化する場合はSwiftUIのApp/ContentViewに差し替え

@main
struct HayabusaMobileApp {
    static func main() async {
        print("Hayabusa Mobile - Loading model...")

        do {
            let pipeline = try await InferencePipeline()
            print("Model loaded. Ready.\n")

            // テスト入力
            let testInput = "患者：65歳男性。主訴：胸痛、息切れ。BP 150/90 mmHg。"

            print("Input: \(testInput)\n")
            print("Running SOAP structuring...")

            let output = try await pipeline.run(
                input: testInput,
                outputFormat: .soap
            )

            print("\n--- Output ---")
            print(output.raw)

        } catch {
            print("Error: \(error)")
        }
    }
}
