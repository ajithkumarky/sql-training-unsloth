# Local Llama/Unsloth Workspace

This repository contains local notebooks and model tooling for working with Llama-style models (examples: fine-tuning with Unsloth and exporting to GGUF). The workspace includes notebooks, gguf model output directories, and build tooling. This README gives quick setup notes, WSL memory/swap tips, and git-ignore guidance so you don't accidentally commit multi-gigabyte model files or build artifacts.

## Quick contents
- `a.ipynb` — Main end-to-end Text-to-SQL fine-tuning notebook (has a Part 1 cell to install system deps).
- `gguf/` — Intended place for GGUF model artifacts (this folder is ignored by `.gitignore`).
- `unsloth_compiled_cache/` — compiled cache directory produced by Unsloth (ignored).

## WSL memory & swap (short)
- If you run this under WSL2 and want to raise WSL RAM, create/edit `C:\Users\<YourUser>\.wslconfig` on Windows and set something like:

```ini
[wsl2]
memory=24GB        # max RAM for WSL2 VM
processors=6       # CPU cores for WSL2
swap=6GB           # swap size
localhostForwarding=true
```

- Swap recommendations:
  - Light dev: 1–2 GB
  - General development: 2–4 GB
  - Heavy inference / large builds: 4–8 GB (swap is slow; prefer increasing `memory`)

After saving `.wslconfig`, apply with:

```powershell
wsl --shutdown
# then re-open your distro
```

Inside WSL you can verify with:

```bash
free -h
swapon --show
cat /proc/meminfo | egrep 'MemTotal|SwapTotal'
```

## Install system dependencies (notebook)
Open `a.ipynb` and run the code cell under "Part 1: System Dependencies". That cell will attempt to detect your Linux package manager and install `cmake`, `libcurl` dev packages and `curl`, and will try an Ollama installer if `curl` exists.

The cell uses `sudo` for package installs and will prompt for your password. Review the cell before running if you prefer manual installs or if you are on an unusual distro.

## Git & .gitignore
- The repository includes a `.gitignore` that intentionally ignores:
  - OS files (`.DS_Store`, `Thumbs.db`)
  - Python caches and virtualenvs
  - Jupyter checkpoints
  - Build/CMake artifacts
  - Large model files (`*.safetensors`, `*.gguf`, `gguf/**`) and the `unsloth_compiled_cache/` directory

- If a large model file (for example `llama3-8b.gguf`) is already committed to Git, `.gitignore` will not remove it automatically. To stop tracking the file but keep it on disk:

```bash
git rm --cached path/to/large-model.gguf
git commit -m "Stop tracking large model file"
```

To test whether Git will ignore a file:

```bash
git check-ignore -v path/to/file
git status --ignored
```

## Recommended workflow for models
- Keep multi-gigabyte model files outside the Git repository (for example, in a separate data directory or external drive). Use the `gguf/` folder for local model outputs — it's ignored by Git by default.

## Troubleshooting / common commands
- Show what .gitignore will ignore:

```bash
git check-ignore -v gguf/llama3-8b-sql-tuned-new.gguf
```

- If you need to remove the local Git metadata and reinitialize (you previously removed `.git`), reinitialize with:

```bash
git init
git add .
git commit -m "Initial commit"
```

## Notes
- The notebook may attempt to run an external installer for Ollama; if you prefer not to run remote install scripts from the notebook, install Ollama manually following official docs: https://ollama.com/docs
- Keep backups of important models before moving or removing files.

If you'd like, I can:
- Add a short verification cell to the notebook that prints `cmake --version`, `curl --version`, and `ollama --version` after installs.
- Adjust `.gitignore` to be more/less strict for `.gguf` files (for example, ignore only `gguf/` directory but not root `.gguf` files).
