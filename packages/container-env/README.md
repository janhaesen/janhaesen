# `container-env`

Python-first runtime abstraction for local Docker and Colima workflows.

## Layout

- `src/container_env/` — library source
- `tests/` — standard-library test suite
- `examples/` — Compose and Kubernetes usage examples
- `docs/` — package-specific template, architecture, and usage notes

## Run locally

Run these commands from the `packages/container-env` directory.

```bash
PYTHONPATH=src python3 -m unittest discover -s tests -t .
PYTHONPATH=src python3 -m container_env doctor
PYTHONPATH=src python3 -m container_env build --image demo-app --context .
```

## Scope

The first slice provides:

- a programmatic Python facade
- a CLI available through `python3 -m container_env` or the installed `container-env` script
- Docker and Colima adapters
- local registry automation for insecure local development
- Compose/Kubernetes-oriented deployment references
