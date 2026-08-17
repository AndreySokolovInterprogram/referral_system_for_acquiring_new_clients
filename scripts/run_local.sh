#!/usr/bin/env bash
# Локальный запуск SME-пайплайна

set -euo pipefail

export PYTHONPATH="${PWD}/src:${PYTHONPATH}"
export HF_HOME="${PWD}/models/hf_cache"

echo "[INFO] Запуск SME-пайплайна..."
python -m notebooks.local.01_sme_pipeline
