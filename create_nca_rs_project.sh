#!/usr/bin/env bash
# =============================================================================
# NCA-RS Pipeline — генератор структуры проекта
# Создает полную файловую иерархию для пайплайна рекомендательной системы
# привлечения новых клиентов (согласно статье, модуль 4)
# =============================================================================

set -euo pipefail

PROJECT_NAME="nca-rs-pipeline"

if [ -d "$PROJECT_NAME" ]; then
    echo "[WARN] Директория '$PROJECT_NAME' уже существует."
    read -p "Пересоздать? (y/N): " confirm
    if [[ "$confirm" =~ ^[Yy]$ ]]; then
        rm -rf "$PROJECT_NAME"
    else
        echo "Отмена."
        exit 1
    fi
fi

echo "[INFO] Создание структуры проекта '$PROJECT_NAME'..."
mkdir -p "$PROJECT_NAME"
cd "$PROJECT_NAME"

# ── Корневые файлы ──────────────────────────────────────────────────────────
touch README.md

# requirements.txt
cat > requirements.txt << 'EOF'
# Базовые зависимости (SME-режим)
numpy>=1.24.0
pandas>=2.0.0
scikit-learn>=1.3.0
scipy>=1.11.0
matplotlib>=3.7.0
seaborn>=0.12.0
pyyaml>=6.0
tqdm>=4.65.0
requests>=2.31.0
python-dotenv>=1.0.0

# Векторизация / ML
sentence-transformers>=2.2.0
transformers>=4.40.0
torch>=2.4.0
torchvision>=0.19.0
huggingface-hub>=0.23.0

# Кластеризация
scikit-learn-extra>=0.3.0

# Визуализация кластеров
umap-learn>=0.5.0

# Jupyter (для локальных ноутбуков)
jupyterlab>=4.0.0
ipywidgets>=8.0.0
EOF

# requirements-supercomputer.txt
cat > requirements-supercomputer.txt << 'EOF'
# Зависимости для суперкомпьютера (H100, Jupyter-only)
# Устанавливать в conda-env / venv на суперкомпьютере

-r requirements.txt

# Оптимизации GPU
flash-attn>=2.5.0
nvidia-pyindex
nvidia-tensorrt>=8.6.0

# Видео-обработка (VPF, NVIDIA Video Processing Framework)
# Установка из исходников: https://github.com/NVIDIA/VideoProcessingFramework
# nvidia-vpf

# Компиляция моделей
torch-tensorrt>=2.4.0

# Распределенная обработка
ray[default]>=2.38.0
EOF

# pyproject.toml
cat > pyproject.toml << 'EOF'
[build-system]
requires = ["setuptools>=61.0", "wheel"]
build-backend = "setuptools.build_meta"

[project]
name = "nca-rs-pipeline"
version = "0.1.0"
description = "Рекомендательная система привлечения новых клиентов (модуль 4)"
readme = "README.md"
requires-python = ">=3.10"
license = {text = "MIT"}
authors = [
    {name = "Author 1", email = "author1@example.com"},
]
keywords = ["recommender-systems", "clustering", "multimodal", "cold-start", "LLM"]

[project.optional-dependencies]
dev = ["pytest>=7.0", "black>=23.0", "ruff>=0.1.0", "mypy>=1.0"]

[tool.setuptools.packages.find]
where = ["src"]

[tool.black]
line-length = 100
target-version = ["py310"]

[tool.ruff.lint]
select = ["E", "F", "W", "I"]
EOF

# .gitignore
cat > .gitignore << 'EOF'
# =============================================================================
# Python
# =============================================================================
__pycache__/
*.py[cod]
*$py.class
*.so
.Python
build/
develop-eggs/
dist/
downloads/
eggs/
.eggs/
lib/
lib64/
parts/
sdist/
var/
wheels/
*.egg-info/
.installed.cfg
*.egg

# =============================================================================
# Virtual environments
# =============================================================================
venv/
ENV/
env/
.venv

# =============================================================================
# IDEs
# =============================================================================
.idea/
.vscode/
*.swp
*.swo
*~

# =============================================================================
# Jupyter
# =============================================================================
.ipynb_checkpoints/
*.ipynb_checkpoints
profile_default/
ipython_config.py

# =============================================================================
# Data & Models — НЕ КОММИТИМ!
# =============================================================================
data/
results/
models/
checkpoints/
*.pt
*.pth
*.bin
*.safetensors
*.npy
*.npz
*.pkl
*.pickle
*.h5
*.hdf5
*.onnx

# =============================================================================
# Logs & Experiments
# =============================================================================
*.log
logs/
wandb/
mlruns/
tensorboard/

# =============================================================================
# OS
# =============================================================================
.DS_Store
Thumbs.db

# =============================================================================
# Secrets & Credentials
# =============================================================================
configs/secrets.yaml
.env
*.token
*.key
secrets/
EOF

# ── configs ─────────────────────────────────────────────────────────────────
mkdir -p configs
cat > configs/base.yaml << 'EOF'
# Базовые параметры пайплайна (общие для всех режимов)

project:
  name: "nca-rs-pipeline"
  seed: 42

embedding:
  unified_space: true
  encoder_only: true
  base_weights:
    posts: 0.70
    subs: 0.20
    demo: 0.10

video_compression:
  mad_threshold: 0.05
  k_max: 32
  target_resolution: "short_side_720"
  codec: "h264_nvenc"

clustering:
  algorithms:
    - agglomerative_ward
    - agglomerative_average
    - bayesian_gmm
  metrics:
    - silhouette
    - calinski_harabasz
    - dbcv

matching:
  similarity_metric: "cosine"
  sparsity_max: 0.15
  tau_quantile_alpha: 0.90

interpretation:
  k_max_segments: 20
  coherence_threshold: 0.15
  ngram_top_n: 20
  delta_threshold: 0.10
EOF

cat > configs/supercomputer.yaml << 'EOF'
# Конфигурация для суперкомпьютера (H100, полная совокупность)

mode: "supercomputer"

hardware:
  gpu: "NVIDIA H100"
  vram_gb: 20
  cpu_cores: 3
  ram_gb: 16
  use_flash_attention: true
  use_tensorrt: true
  torch_compile_mode: "reduce-overhead"
  ray_nodes: 32

data:
  sampling: false
  max_company_posts: null
  max_user_posts: null
  max_users: null

embedding:
  primary_model: "Qwen3-VL-Embedding-2B"
  fallback_model: "Jina-v5-omni"
  batch_size: 64
  use_vpf: true

video:
  processing: "gpu"
  use_nvenc: true

clustering:
  exhaustive_grid_search: true
  n_clusters_range: [5, 100]

llm:
  profile_generator: "Qwen3.5-9B-Instruct"
  trigger_generator: "o1-preview"
  local_deployment: true
  use_api_for_reasoning: true
EOF

cat > configs/local_sme.yaml << 'EOF'
# Конфигурация для локального развертывания (SME-режим, ограниченные ресурсы)

mode: "local_sme"

hardware:
  gpu: "auto"
  vram_gb: null
  use_flash_attention: false
  use_tensorrt: false
  torch_compile_mode: null
  ray_nodes: 1

data:
  sampling: true
  max_company_posts: 10000      # n' <= 10^4
  max_users: 100000             # m' <= 10^5
  max_posts_per_user: 20
  max_posts_per_company_group: 100
  max_post_age_days: 365
  max_group_age_days: 180

embedding:
  primary_model: "Jina-v5-omni"
  fallback_model: null
  batch_size: 8
  use_vpf: false

video:
  processing: "cpu"
  use_nvenc: false
  fallback_to_frames: true

clustering:
  exhaustive_grid_search: false
  n_clusters_range: [5, 50]
  max_iter: 100

llm:
  profile_generator: "Llama-3.1-8B"
  trigger_generator: "Llama-3.1-8B"
  local_deployment: true
  use_api_for_reasoning: false
EOF

# ── notebooks ───────────────────────────────────────────────────────────────
mkdir -p notebooks/supercomputer
mkdir -p notebooks/local

touch notebooks/supercomputer/01_data_collection.ipynb
touch notebooks/supercomputer/02_video_preprocessing.ipynb
touch notebooks/supercomputer/03_embedding_companies.ipynb
touch notebooks/supercomputer/04_embedding_users.ipynb
touch notebooks/supercomputer/05_clustering.ipynb
touch notebooks/supercomputer/06_matching.ipynb
touch notebooks/supercomputer/07_interpretation.ipynb
touch notebooks/local/01_sme_pipeline.ipynb

# ── src ─────────────────────────────────────────────────────────────────────
mkdir -p src/data/preprocessing
mkdir -p src/embedding
mkdir -p src/clustering
mkdir -p src/matching
mkdir -p src/interpretation
mkdir -p src/utils

# __init__.py файлы
touch src/__init__.py
touch src/data/__init__.py
touch src/data/preprocessing/__init__.py
touch src/embedding/__init__.py
touch src/clustering/__init__.py
touch src/matching/__init__.py
touch src/interpretation/__init__.py
touch src/utils/__init__.py

# data
touch src/data/vk_api_client.py
touch src/data/collectors.py
touch src/data/sampling.py
touch src/data/preprocessing/video_compression.py
touch src/data/preprocessing/text_cleaners.py

# embedding
touch src/embedding/models.py
touch src/embedding/company_embedder.py
touch src/embedding/user_embedder.py
touch src/embedding/aggregators.py

# clustering
touch src/clustering/algorithms.py
touch src/clustering/hyperparam_search.py
touch src/clustering/validation.py

# matching
touch src/matching/similarity.py
touch src/matching/threshold.py
touch src/matching/algorithms.py
touch src/matching/tas_metric.py

# interpretation
touch src/interpretation/feature_extraction.py
touch src/interpretation/segment_profiles.py
touch src/interpretation/trigger_extraction.py
touch src/interpretation/llm_clients.py

# utils
touch src/utils/config_loader.py
touch src/utils/device_manager.py
touch src/utils/io_utils.py
touch src/utils/logger.py

# ── scripts ─────────────────────────────────────────────────────────────────
mkdir -p scripts

cat > scripts/run_supercomputer.sh << 'EOF'
#!/usr/bin/env bash
# Запуск Jupyter на суперкомпьютере (Innopolis / H100)
# sbatch или интерактивный запуск

#SBATCH --job-name=nca-rs
#SBATCH --partition=gpu
#SBATCH --gres=gpu:1
#SBATCH --cpus-per-task=3
#SBATCH --mem=16G
#SBATCH --time=24:00:00

module load CUDA/12.2
module load Python/3.10

source venv/bin/activate

export PYTHONPATH="${PWD}/src:${PYTHONPATH}"
export HF_HOME="${PWD}/models/hf_cache"
export CUDA_VISIBLE_DEVICES=0

# Запуск Jupyter с пробросом порта
jupyter lab \
    --no-browser \
    --ip=0.0.0.0 \
    --port=8888 \
    --NotebookApp.token='' \
    --NotebookApp.password='' \
    --notebook-dir=notebooks/supercomputer
EOF
chmod +x scripts/run_supercomputer.sh

cat > scripts/run_local.sh << 'EOF'
#!/usr/bin/env bash
# Локальный запуск SME-пайплайна

set -euo pipefail

export PYTHONPATH="${PWD}/src:${PYTHONPATH}"
export HF_HOME="${PWD}/models/hf_cache"

echo "[INFO] Запуск SME-пайплайна..."
python -m notebooks.local.01_sme_pipeline
EOF
chmod +x scripts/run_local.sh

cat > scripts/download_models.py << 'EOF'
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
EOF
chmod +x scripts/download_models.py

cat > scripts/export_results.py << 'EOF'
#!/usr/bin/env python3
"""Формирование итогового отчета R для маркетолога."""
import json
import argparse
from pathlib import Path


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--results-dir", default="./results")
    parser.add_argument("--output", default="./results/reports/final_report.html")
    args = parser.parse_args()

    # TODO: сборка HTML/PDF отчета из segment_profiles + triggers
    print(f"[INFO] Формирование отчета: {args.output}")
    Path(args.output).parent.mkdir(parents=True, exist_ok=True)
    print("[OK] Отчет сформирован.")


if __name__ == "__main__":
    main()
EOF
chmod +x scripts/export_results.py

# ── tests ───────────────────────────────────────────────────────────────────
mkdir -p tests
touch tests/__init__.py
touch tests/test_video_compression.py
touch tests/test_embedding_shapes.py
touch tests/test_clustering_metrics.py
touch tests/test_matching_algorithms.py

# ── data / results (в .gitignore, создаем пустые директории для удобства) ───
mkdir -p data/raw
mkdir -p data/processed
mkdir -p data/embeddings
mkdir -p data/samples

mkdir -p results/clusters
mkdir -p results/matching_matrices
mkdir -p results/figures
mkdir -p results/segment_profiles
mkdir -p results/reports

# ── models (кэш HF) ─────────────────────────────────────────────────────────
mkdir -p models/hf_cache

# ── Итоговое дерево ─────────────────────────────────────────────────────────
echo ""
echo "[OK] Структура проекта создана успешно!"
echo ""
echo "Дерево:"
tree -a -I '.git' --dirsfirst 2>/dev/null || find . -maxdepth 3 -print | sed -e 's;[^/]*/;|____;g;s;____|; |;g'
echo ""
echo "Следующие шаги:"
echo "  1. cd $PROJECT_NAME"
echo "  2. python -m venv venv && source venv/bin/activate"
echo "  3. pip install -r requirements.txt"
echo "  4. python scripts/download_models.py --model jina-v5-omni"
echo "  5. jupyter lab notebooks/local/"
