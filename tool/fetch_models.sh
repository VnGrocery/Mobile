#!/usr/bin/env bash
set -euo pipefail

# Downloads and extracts the two-stage ONNX freshness models (YOLO11l + 10
# MobileNetV3-Large classifiers) from GitHub Releases into assets/models/.

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
MOBILE_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
MODELS_DIR="${MOBILE_ROOT}/assets/models"

RELEASE_TAG="${VNGROCERY_MODELS_TAG:-models-v1.0.0}"
RELEASE_REPO="${VNGROCERY_MODELS_REPO:-VnGrocery/Mobile}"
MODELS_URL="${VNGROCERY_MODELS_URL:-https://github.com/${RELEASE_REPO}/releases/download/${RELEASE_TAG}/models.zip}"
EXPECTED_SHA256="4454eb6fa3e2dac6218da17bad7fa0ff8b34b0eaaab8051feb73a3c163afcefd"

REQUIRED_ONNX=(
  "detector/yolo11l_final.onnx"
  "classifiers/mobilenet_v3_large/apple/apple_mobilenet_v3_large.onnx"
  "classifiers/mobilenet_v3_large/banana/banana_mobilenet_v3_large.onnx"
  "classifiers/mobilenet_v3_large/bellpepper/bellpepper_mobilenet_v3_large.onnx"
  "classifiers/mobilenet_v3_large/carrot/carrot_mobilenet_v3_large.onnx"
  "classifiers/mobilenet_v3_large/cucumber/cucumber_mobilenet_v3_large.onnx"
  "classifiers/mobilenet_v3_large/mango/mango_mobilenet_v3_large.onnx"
  "classifiers/mobilenet_v3_large/orange/orange_mobilenet_v3_large.onnx"
  "classifiers/mobilenet_v3_large/potato/potato_mobilenet_v3_large.onnx"
  "classifiers/mobilenet_v3_large/strawberry/strawberry_mobilenet_v3_large.onnx"
  "classifiers/mobilenet_v3_large/tomato/tomato_mobilenet_v3_large.onnx"
)

if [[ "${1:-}" != "--force" ]]; then
  all_present=true
  for rel in "${REQUIRED_ONNX[@]}"; do
    if [[ ! -s "${MODELS_DIR}/${rel}" ]]; then
      all_present=false
      break
    fi
  done
  if [[ "${all_present}" == "true" ]]; then
    echo "All 11 ONNX models are already present in ${MODELS_DIR}."
    exit 0
  fi
fi

TMP_DIR="$(mktemp -d)"
trap 'rm -rf "${TMP_DIR}"' EXIT
ZIP_PATH="${TMP_DIR}/models.zip"

echo "Downloading ONNX models (${RELEASE_TAG}) from ${MODELS_URL} ..."
curl -fL --retry 3 --retry-delay 2 -o "${ZIP_PATH}" "${MODELS_URL}"

if command -v sha256sum >/dev/null 2>&1; then
  ACTUAL_SHA256="$(sha256sum "${ZIP_PATH}" | awk '{print $1}')"
elif command -v shasum >/dev/null 2>&1; then
  ACTUAL_SHA256="$(shasum -a 256 "${ZIP_PATH}" | awk '{print $1}')"
else
  echo "Warning: neither sha256sum nor shasum found; skipping checksum check." >&2
  ACTUAL_SHA256="${EXPECTED_SHA256}"
fi

if [[ "${ACTUAL_SHA256}" != "${EXPECTED_SHA256}" ]]; then
  echo "SHA-256 mismatch for models.zip!" >&2
  echo "  Expected: ${EXPECTED_SHA256}" >&2
  echo "  Actual:   ${ACTUAL_SHA256}" >&2
  exit 1
fi

mkdir -p "${MODELS_DIR}"
unzip -oq "${ZIP_PATH}" -d "${MODELS_DIR}"

for rel in "${REQUIRED_ONNX[@]}"; do
  if [[ ! -s "${MODELS_DIR}/${rel}" ]]; then
    echo "Missing expected ONNX file after extraction: ${MODELS_DIR}/${rel}" >&2
    exit 1
  fi
done

echo "Successfully installed 11 ONNX models into ${MODELS_DIR}."
