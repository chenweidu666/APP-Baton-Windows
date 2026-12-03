from __future__ import annotations

import json
import tempfile
import unittest
from pathlib import Path
from unittest.mock import MagicMock, patch

import numpy as np

from engine import deepseek_asr as ds


class DeepSeekAsrTests(unittest.TestCase):
    def test_load_api_key_env(self) -> None:
        with patch.dict("os.environ", {"DEEPSEEK_API_KEY": "sk-test"}):
            self.assertEqual(ds.load_api_key({}), "sk-test")

    def test_pcm_to_wav(self) -> None:
        samples = np.zeros(1600, dtype=np.int16)
        wav = ds.pcm_to_wav_bytes(samples, 16000)
        self.assertGreater(len(wav), 44)

    def test_transcribe_mock(self) -> None:
        cfg = {
            "provider": "deepseek",
            "base_url": "https://api.deepseek.com",
            "asr_url": "https://api.deepseek.com/v1/tools/asr",
            "chat_base_url": "https://api.deepseek.com/v1",
            "api_key": "sk-test",
            "_config_path": "/tmp/x",
        }
        samples = np.zeros(3200, dtype=np.int16)

        with tempfile.TemporaryDirectory() as tmp:
            path = Path(tmp) / "cloud-asr.json"
            path.write_text(json.dumps(cfg), encoding="utf-8")
            with patch.dict("os.environ", {"BATON_ASR_CONFIG": str(path)}):
                with patch.object(
                    ds,
                    "_multipart_asr_post",
                    return_value={"text": "hello world", "duration_ms": 200},
                ):
                    text = ds.transcribe_pcm(samples, 16000)
        self.assertEqual(text, "hello world")

    def test_probe_health_mock(self) -> None:
        cfg = {
            "provider": "deepseek",
            "chat_base_url": "https://api.deepseek.com/v1",
            "api_key": "sk-test",
            "_config_path": "/tmp/x",
        }
        with tempfile.TemporaryDirectory() as tmp:
            path = Path(tmp) / "cloud-asr.json"
            path.write_text(json.dumps(cfg), encoding="utf-8")
            body = json.dumps({"data": [{"id": "deepseek-chat"}]}).encode()
            response = MagicMock()
            response.status = 200
            response.read.return_value = body
            response.__enter__ = lambda s: s
            response.__exit__ = MagicMock(return_value=False)
            with patch.dict("os.environ", {"BATON_ASR_CONFIG": str(path)}):
                with patch("urllib.request.urlopen", return_value=response):
                    self.assertTrue(ds.probe_health())


if __name__ == "__main__":
    unittest.main()