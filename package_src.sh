#!/usr/bin/env bash
set -euo pipefail

OUTPUT_FILE="${1:-bazel-bin/openxla_bundle_src.tar.gz}"
WORK_DIR=$(mktemp -d)
trap 'rm -rf "$WORK_DIR"' EXIT

mkdir -p "$WORK_DIR/src"
mkdir -p "$(dirname "$OUTPUT_FILE")"

# Bazelキャッシュのベースパスを取得
BAZEL_CACHE_BASE="${HOME}/.cache/bazel/_bazel_$(whoami)"

# 1. xla の検索とコピー
XLA_DIR=$(find "${BAZEL_CACHE_BASE}/cache/repos/v1/contents" -maxdepth 3 -type d -name "xla" 2>/dev/null | head -n 1)
if [ -z "$XLA_DIR" ]; then
  # Bzlmodのexternalフォルダ側にある場合のフォールバック
  XLA_DIR=$(find "${BAZEL_CACHE_BASE}" -maxdepth 4 -type d -name "xla" -path "*/external/*" 2>/dev/null | head -n 1)
fi

# 2. stablehlo の検索とコピー
STABLEHLO_DIR=$(find "${BAZEL_CACHE_BASE}" -maxdepth 4 -type d -name "xla++third_party_ext+stablehlo" 2>/dev/null | head -n 1)

# 3. llvm-project の検索とコピー
LLVM_DIR=$(find "${BAZEL_CACHE_BASE}" -maxdepth 4 -type d -name "xla++llvm_extension+llvm-project" 2>/dev/null | head -n 1)

# 存在チェック
for dir in "$XLA_DIR" "$STABLEHLO_DIR" "$LLVM_DIR"; do
  if [ -z "$dir" ] || [ ! -d "$dir" ]; then
    echo "Error: Required source directory not found in Bazel cache." >&2
    exit 1
  fi
done

echo "Copying xla from: $XLA_DIR"
cp -rL "$XLA_DIR" "$WORK_DIR/src/xla"

echo "Copying stablehlo from: $STABLEHLO_DIR"
cp -rL "$STABLEHLO_DIR" "$WORK_DIR/src/stablehlo"

echo "Copying llvm-project from: $LLVM_DIR"
cp -rL "$LLVM_DIR" "$WORK_DIR/src/llvm-project"

# シンボリックリンクや不要なビルド生成物を除外して tar.gz 化
echo "Creating $OUTPUT_FILE..."
tar -czf "$OUTPUT_FILE" -C "$WORK_DIR" src

echo "Done: $OUTPUT_FILE"
