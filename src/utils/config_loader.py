"""
Загрузка и валидация конфигураций.
Поддерживает наследование: base.yaml + mode-specific (supercomputer/local_sme).
"""

from __future__ import annotations

import os
from pathlib import Path
from typing import Any

import yaml


def _deep_merge(base: dict[str, Any], override: dict[str, Any]) -> dict[str, Any]:
    """Рекурсивное слияние словарей. Значения из override приоритетны."""
    result = base.copy()
    for key, value in override.items():
        if key in result and isinstance(result[key], dict) and isinstance(value, dict):
            result[key] = _deep_merge(result[key], value)
        else:
            result[key] = value
    return result


def load_config(
    mode: str | None = None,
    config_dir: str | Path = "configs",
) -> dict[str, Any]:
    """
    Загружает конфигурацию пайплайна.

    Parameters
    ----------
    mode : str | None
        Режим работы: 'supercomputer' | 'local_sme'. Если None — только base.
    config_dir : str | Path
        Путь к директории с .yaml файлами.

    Returns
    -------
    dict
        Полный слитый конфиг.
    """
    config_dir = Path(config_dir)
    if not config_dir.exists():
        raise FileNotFoundError(f"Директория конфигов не найдена: {config_dir.resolve()}")

    base_path = config_dir / "base.yaml"
    if not base_path.exists():
        raise FileNotFoundError(f"Базовый конфиг не найден: {base_path}")

    with open(base_path, "r", encoding="utf-8") as f:
        config = yaml.safe_load(f)

    if mode:
        mode_path = config_dir / f"{mode}.yaml"
        if not mode_path.exists():
            raise FileNotFoundError(f"Mode-конфиг не найден: {mode_path}")
        with open(mode_path, "r", encoding="utf-8") as f:
            mode_config = yaml.safe_load(f)
        config = _deep_merge(config, mode_config)

    _validate_config(config)
    return config


def _validate_config(cfg: dict[str, Any]) -> None:
    """Базовая валидация обязательных полей."""
    required = ["project", "embedding", "clustering", "matching"]
    for section in required:
        if section not in cfg:
            raise ValueError(f"Отсутствует обязательная секция конфига: '{section}'")

    emb = cfg["embedding"]
    for w in ["posts", "subs", "demo"]:
        if w not in emb.get("base_weights", {}):
            raise ValueError(f"Отсутствует базовый вес embedding.base_weights.{w}")


def get_mode_from_env(default: str = "local_sme") -> str:
    """Определяет режим из переменной окружения NCA_RS_MODE."""
    return os.getenv("NCA_RS_MODE", default)