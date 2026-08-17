#!/usr/bin/env python3
"""Загрузка энкодеров из HuggingFace Hub."""
import os
import argparse
from huggingface_hub import snapshot_download

MODELS = {
    "qwen3-vl-embedding-2b": "Qwen/Qwen3-VL-Embedding-2B",
    "jina-v5-omni": "jinaai/jina-embeddings-v3",  # уточнить реальное имя
    "qwen3.5-9b-instruct": "Qwen/Qwen3.5-9B-Instruct",
    "llama-3.1-8b": "meta-llama/Llama-3.1-8B-Instruct",
}


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--model", choices=list(MODELS.keys()), required=True)
    parser.add_argument("--cache-dir", default="./models/hf_cache")
    args = parser.parse_args()

    os.makedirs(args.cache_dir, exist_ok=True)
    repo_id = MODELS[args.model]

    print(f"[INFO] Скачивание {repo_id} ...")
    snapshot_download(repo_id=repo_id, cache_dir=args.cache_dir)
    print("[OK] Готово.")


if __name__ == "__main__":
    main()
