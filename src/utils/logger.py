"""
Настройка логирования с ротацией и консольным выводом.
"""

from __future__ import annotations

import logging
import sys
from pathlib import Path
from typing import Any


def setup_logger(
    name: str = "nca_rs",
    level: int = logging.INFO,
    log_file: str | Path | None = "logs/pipeline.log",
    fmt: str | None = None,
) -> logging.Logger:
    """
    Настраивает корневой логгер проекта.

    Parameters
    ----------
    name : str
        Имя логгера.
    level : int
        Уровень логирования.
    log_file : str | Path | None
        Путь к файлу логов. None — только консоль.
    fmt : str | None
        Кастомный формат строки.

    Returns
    -------
    logging.Logger
    """
    logger = logging.getLogger(name)
    logger.setLevel(level)

    if logger.hasHandlers():
        logger.handlers.clear()

    if fmt is None:
        fmt = "%(asctime)s | %(levelname)-8s | %(name)s | %(message)s"
    formatter = logging.Formatter(fmt, datefmt="%Y-%m-%d %H:%M:%S")

    # Консоль
    console = logging.StreamHandler(sys.stdout)
    console.setLevel(level)
    console.setFormatter(formatter)
    logger.addHandler(console)

    # Файл
    if log_file:
        log_path = Path(log_file)
        log_path.parent.mkdir(parents=True, exist_ok=True)
        file_handler = logging.FileHandler(log_path, encoding="utf-8")
        file_handler.setLevel(level)
        file_handler.setFormatter(formatter)
        logger.addHandler(file_handler)

    return logger


def get_logger(name: str) -> logging.Logger:
    """Получает дочерний логгер."""
    return logging.getLogger(f"nca_rs.{name}")