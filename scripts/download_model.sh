#!/bin/bash
# モデルダウンロードスクリプト
# iPhone SE3向け: Phi-3.5-mini-instruct-4bit (~2.0GB)
# 軽量版: Qwen2.5-1.5B-Instruct-4bit (~0.9GB)

set -e

MODEL=${1:-"mlx-community/Phi-3.5-mini-instruct-4bit"}
OUTPUT_DIR="./models"

echo "Downloading: $MODEL"
echo "Output: $OUTPUT_DIR"

pip install huggingface_hub -q

python3 -c "
from huggingface_hub import snapshot_download
snapshot_download(
    repo_id='$MODEL',
    local_dir='$OUTPUT_DIR/$(basename $MODEL)',
    ignore_patterns=['*.md', '*.txt']
)
print('Done.')
"
