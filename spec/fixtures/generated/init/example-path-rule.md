---
paths: ["src/**"]
lint: ignore
---

# Source files

Keep modules small and single-purpose. This is an example path-scoped rule: it
is injected whenever a file under `src/` is written. Replace it with a real
convention or delete it.

`lint: ignore` is here because this placeholder may point at a directory your
repo does not have — `agent-apropos lint` errors on a `paths` glob that matches
no tracked file. Drop the key once the globs are real.

## Verify

- The change keeps one concern per file.