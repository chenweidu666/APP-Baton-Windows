#!/usr/bin/env python3
"""探测 DeepSeek ASR / Chat 配置是否可用（不打印 Key）。"""
from __future__ import annotations

import argparse
import sys
from pathlib import Path

_ROOT = Path(__file__).resolve().parents[1]
if str(_ROOT) not in sys.path:
    sys.path.insert(0, str(_ROOT))

from engine.deepseek_asr import probe_health


def main() -> int:
    parser = argparse.ArgumentParser(description="Baton Windows · DeepSeek 语音配置自检")
    parser.add_argument("--notify", action="store_true", help="失败时弹 Windows 通知")
    args = parser.parse_args()
    return 0 if probe_health(notify=args.notify) else 1


if __name__ == "__main__":
    raise SystemExit(main())