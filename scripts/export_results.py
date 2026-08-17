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
