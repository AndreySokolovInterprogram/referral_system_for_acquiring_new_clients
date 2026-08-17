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
