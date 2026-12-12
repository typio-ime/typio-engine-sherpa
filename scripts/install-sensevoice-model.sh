#!/usr/bin/env bash
set -euo pipefail

MODEL_VERSION="2024-07-17"
SHA256=7d1efa2138a65b0b488df37f8b89e3d91a60676e416f515b952358d83dfd347e
SAMPLE=""
DATA_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/typio/sherpa-onnx"
UPSTREAM_NAME="sherpa-onnx-sense-voice-zh-en-ja-ko-yue-int8-${MODEL_VERSION}"
URL="https://github.com/k2-fsa/sherpa-onnx/releases/download/asr-models/${UPSTREAM_NAME}.tar.bz2"

usage() {
    cat <<EOF
Usage: $(basename "$0") [OPTIONS]

Download and install the SenseVoice Small int8 model for typio-engine-sherpa.

Installs to:  <data-dir>/sherpa-onnx/${UPSTREAM_NAME}/
Config key:   model = "${UPSTREAM_NAME}"

Options:
    -d DIR   Override target data directory (default: ${DATA_DIR})
    -s WAV   Copy the English speech sample to WAV
    -f       Force re-download even if model exists
    -h       Show this help
EOF
}

FORCE=0

while getopts "d:s:fh" opt; do
    case "$opt" in
        d) DATA_DIR="$OPTARG" ;;
        s) SAMPLE="$OPTARG" ;;
        f) FORCE=1 ;;
        h) usage; exit 0 ;;
        *) usage; exit 1 ;;
    esac
done

TARGET_DIR="${DATA_DIR}/${UPSTREAM_NAME}"

if [[ -s "$TARGET_DIR/model.int8.onnx" && -s "$TARGET_DIR/tokens.txt" && -z "$SAMPLE" && "$FORCE" -eq 0 ]]; then
    echo "Model already installed at ${TARGET_DIR}"
    echo "Use -f to force re-download."
    exit 0
fi

TMPDIR="$(mktemp -d)"
trap 'rm -rf "$TMPDIR"' EXIT

echo "Downloading ${UPSTREAM_NAME}.tar.bz2 ..."
curl -fSL -o "${TMPDIR}/${UPSTREAM_NAME}.tar.bz2" "$URL"

printf '%s  %s\n' "$SHA256" "${TMPDIR}/${UPSTREAM_NAME}.tar.bz2" | sha256sum --check --strict

echo "Extracting model files..."
tar xf "${TMPDIR}/${UPSTREAM_NAME}.tar.bz2" -C "$TMPDIR"

if [[ -n "$SAMPLE" ]]; then
    cp "${TMPDIR}/${UPSTREAM_NAME}/test_wavs/en.wav" "$SAMPLE"
fi
mkdir -p "$TARGET_DIR"
cp "${TMPDIR}/${UPSTREAM_NAME}/model.int8.onnx" "$TARGET_DIR/"
cp "${TMPDIR}/${UPSTREAM_NAME}/tokens.txt" "$TARGET_DIR/"

echo "Installed to ${TARGET_DIR}"
ls -lh "$TARGET_DIR"
