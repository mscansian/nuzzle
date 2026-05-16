# Nuzzle

Desktop app for running Hugging Face LLMs and diffusion models locally. Includes a chat UI, a completion playground, an image generation UI, and an OpenAI-compatible API server.

Like LM Studio, but built on `transformers` and `diffusers` instead of `llama.cpp` — so it covers image generation alongside text.

Linux + NVIDIA CUDA only.

## Quickstart

### Prerequisites
- Linux with an NVIDIA GPU and a working CUDA driver
- [Node.js](https://nodejs.org/) and `npm`
- [Rust toolchain](https://www.rust-lang.org/tools/install) (for Tauri)
- [uv](https://docs.astral.sh/uv/) (Python package manager)
- System packages required by Tauri 2 on Linux — see the [Tauri prerequisites](https://v2.tauri.app/start/prerequisites/#linux)

### Install
```sh
make install
```

Installs the frontend (`npm`) and backend (`uv sync`) dependencies.

### Run in dev mode
```sh
make dev
```

Starts the FastAPI backend (on `127.0.0.1:8000`) and the Tauri desktop shell in parallel. `Ctrl-C` stops both.

To run them separately:
```sh
make dev-backend   # FastAPI with autoreload
make dev-app       # Tauri desktop shell
make dev-frontend  # Vite only, browser preview (no Tauri)
```

### Build
```sh
make build         # frontend + backend + Tauri bundle
make run           # launch the built desktop bundle
```

### Other targets
```sh
make help          # list all targets
make test          # type-check frontend + run backend pytest
make lint          # prettier + vue-tsc + ruff
make format        # apply formatters in place
```

## Project layout
- `app/` — Tauri 2 desktop shell + Vue 3 / Vite frontend
- `backend/` — FastAPI sidecar managed by `uv`

See [`DESIGN.md`](DESIGN.md) for the product spec and [`ENGINEERING.md`](ENGINEERING.md) for the technical design.
