# Laya AI Model (Mirror)

This repository is an **unmodified mirror** of the **Laya** non-autoregressive System 1 decision model by **Convai Innovations**, licensed under **Apache 2.0**.

- Original Hugging Face page: [convaiinnovations/laya](https://huggingface.co/convaiinnovations/laya)

It includes the cross-platform PyTorch/Safetensors checkpoints (English/root, `multilingual/`, and `typed-decisions/`), which run on Windows, Linux, and macOS (and also support ONNX Runtime via `pip install laya[onnx]`). Large weight files (> 90 MB) are split into binary chunks under `chunks/` so the repository stays under Git's 100 MB per-file limit.

## Rebuild Instructions

### Linux / macOS (bash)

```bash
git clone <repo-url>
cd laya-ai-model
./rebuild.sh
```

### Windows (PowerShell)

```powershell
git clone <repo-url>
cd laya-ai-model
.\rebuild.ps1
```

Both scripts reassemble `model.safetensors`, `multilingual/model.safetensors`, and `typed-decisions/model.safetensors` from `chunks/` and verify all files against `SHA256SUMS`.

## Running Locally (Cross-Platform)

```bash
pip install laya          # PyTorch (Windows / Linux / macOS)
pip install laya[onnx]    # Optional ONNX Runtime backend
```

```python
import laya

agent = laya.Agent(".")   # Load the reconstructed local mirror
```
