"""
Управление вычислительным устройством: GPU/CPU, оптимизации, очистка памяти.
"""

from __future__ import annotations

import logging
import os
from typing import Any

import torch

logger = logging.getLogger(__name__)


class DeviceManager:
    """
    Единая точка управления устройством и оптимизациями PyTorch.
    Синглтон-паттерн через модуль.
    """

    _instance: DeviceManager | None = None

    def __new__(cls, *args: Any, **kwargs: Any) -> DeviceManager:
        if cls._instance is None:
            cls._instance = super().__new__(cls)
            cls._instance._initialized = False
        return cls._instance

    def __init__(self, config: dict[str, Any] | None = None) -> None:
        if self._initialized:
            return
        self.cfg = config or {}
        self.device = self._resolve_device()
        self.use_flash_attn = False
        self.use_tensorrt = False
        self.torch_compile_mode: str | None = None
        self._initialized = True
        logger.info("DeviceManager инициализирован: %s", self.device)

    def _resolve_device(self) -> torch.device:
        """Определяет лучшее доступное устройство."""
        if torch.cuda.is_available():
            gpu_id = os.getenv("CUDA_VISIBLE_DEVICES", "0").split(",")[0]
            dev = torch.device(f"cuda:{gpu_id}")
            props = torch.cuda.get_device_properties(dev)
            logger.info(
                "GPU detected: %s | %.1f GB VRAM | CUDA %s",
                props.name,
                props.total_memory / 1e9,
                torch.version.cuda,
            )
            return dev
        logger.warning("CUDA недоступна, используется CPU")
        return torch.device("cpu")

    def configure(self, config: dict[str, Any]) -> None:
        """Применяет hardware-настройки из конфига."""
        hw = config.get("hardware", {})
        self.use_flash_attn = hw.get("use_flash_attention", False) and self._check_flash_attn()
        self.use_tensorrt = hw.get("use_tensorrt", False) and torch.cuda.is_available()
        self.torch_compile_mode = hw.get("torch_compile_mode")

        if self.torch_compile_mode and torch.cuda.is_available():
            logger.info("torch.compile mode=%s будет применяться к моделям", self.torch_compile_mode)

        if self.use_flash_attn:
            logger.info("FlashAttention активирован")

    def _check_flash_attn(self) -> bool:
        """Проверяет доступность FlashAttention-2/3."""
        try:
            import flash_attn  # noqa: F401
            return True
        except ImportError:
            logger.warning("flash_attn не установлен — пропускаем")
            return False

    def compile_model(self, model: torch.nn.Module) -> torch.nn.Module:
        """Оборачивает модель в torch.compile если включено в конфиге."""
        if self.torch_compile_mode and torch.cuda.is_available():
            try:
                model = torch.compile(model, mode=self.torch_compile_mode)
                logger.info("Модель скомпилирована (mode=%s)", self.torch_compile_mode)
            except Exception as e:
                logger.warning("torch.compile не удался: %s", e)
        return model

    def autocast_context(self):
        """Возвращает контекст autocast для mixed precision."""
        if self.device.type == "cuda":
            return torch.cuda.amp.autocast()
        return torch.autocast("cpu", enabled=False)

    def empty_cache(self) -> None:
        """Очищает кэш GPU."""
        if self.device.type == "cuda":
            torch.cuda.empty_cache()

    def memory_summary(self) -> str:
        """Возвращает строку с текущим потреблением VRAM."""
        if self.device.type != "cuda":
            return "N/A (CPU)"
        allocated = torch.cuda.memory_allocated(self.device) / 1e9
        reserved = torch.cuda.memory_reserved(self.device) / 1e9
        return f"VRAM: allocated={allocated:.2f} GB, reserved={reserved:.2f} GB"


# Глобальный инстанс для импорта
_device_manager: DeviceManager | None = None


def get_device_manager(config: dict[str, Any] | None = None) -> DeviceManager:
    """Получает (или создаёт) глобальный DeviceManager."""
    global _device_manager
    if _device_manager is None:
        _device_manager = DeviceManager(config)
        if config:
            _device_manager.configure(config)
    return _device_manager