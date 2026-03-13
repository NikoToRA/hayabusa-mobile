# hayabusa-mobile

**Hayabusa思想をiPhone SE3に。GPT-4.1 mini品質の構造化をローカル完結で。**

---

## コンセプト

[Hayabusa](https://github.com/tanimurahifukka/hayabusa) が Apple Silicon Mac向けに実現したことを、iPhoneで再現する。

| Hayabusa (Mac) | hayabusa-mobile (iPhone) |
|---|---|
| llama.cpp + MLX デュアルバックエンド | ルールベース + MLX 役割分担 |
| 連続バッチング | チャンク並列処理 |
| Swift ネイティブ / Python ゼロ | Swift ネイティブ / Python ゼロ |
| Metal 直叩き | Neural Engine 直叩き (Core ML) |

---

## アーキテクチャ

```
入力
 ↓
TaskRouter（ルールベース、LLM不使用）
 ├─ simple  → OutputFormatter が即時返却
 ├─ structuring → LLM のみ
 └─ complex → MedicalKB 検索 → LLM
                  ↓
             MLXInference（Phi-3.5 Mini 4bit）
                  ↓
             OutputFormatter → SOAP / JSON / ICD-10
```

**知識はLLMに持たせない。MedicalKB（SQLite）が担う。**
LLMは「整形・構造化」だけを担当。

---

## モデル

| モデル | サイズ | 対象デバイス |
|---|---|---|
| `mlx-community/Phi-3.5-mini-instruct-4bit` | ~2.0GB | iPhone SE3 (4GB RAM) |
| `mlx-community/Qwen2.5-1.5B-Instruct-4bit` | ~0.9GB | iPhone SE2 (3GB RAM) |

---

## セットアップ

```bash
# モデルダウンロード
chmod +x scripts/download_model.sh
./scripts/download_model.sh

# ビルド（Xcode / swift build）
swift build

# 動作確認
swift run
```

---

## 対応出力フォーマット

- **SOAP** — 医療記録の標準フォーマット
- **JSON** — 任意スキーマ指定
- **ICD-10** — 診断コード自動割り当て
- **freeText** — 自由文要約

---

## ライセンス

MIT
