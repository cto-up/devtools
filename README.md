# devtools

Development tooling shared by several application repos that pin the same
`*-fe-lib` frontend libraries. Each consumer pins this repo as a submodule at
`devtools/`, so a fix here reaches every consumer by moving a pointer, the
same way a library fix does.

| File | What it does |
| --- | --- |
| `fe-libs.sh` | Keeps the shared library submodules moving forward in every consumer: `status`, `drift`, `attach`, `work`, `ship`, `publish`, `bump`, `verify`, and `guard` for the pre-commit hook. See its header. |
| `libs.mk` | The `make libs-*` targets that call it. |
| `test-it.sh` | DB-backed tests on a throwaway clone of the local dev database. See its header. |
| `gen-docs-site.py` | Regenerates a consumer's MkDocs stub trees and navs from `docs/`, including pages owned by a library in `docs/platform-docs/libs/`. What each site publishes comes from the consumer's `docs-site/sites.json`. See its header. |
| `gen-docs-brand.py` | Gives a consumer's docs sites the product's identity, read from its frontend: the colour tokens (contrast-checked for links), the logo and the favicon, for every site and the landing and error pages. Where to read them comes from the `brand` entry of `docs-site/sites.json`. See its header. |
| `deploy.mk` | `deploy_branch`: merges main into an environment branch and pushes it with the consumer's `_PUSH_FLAGS`; when the branch is already level with main (an empty push starts no pipeline), it starts the pipeline through the API with the same variables. See its header. |
| `env.mk` | Reads the local dev env files `.env.dev`, `.env`, `.env.local` in that order and exports their variables to recipes. See [Env files](#env-files). |
| `mailpit.mk`, `dev-mail-cert.sh` | Local dev mail: creates the localhost certificate of the consumer's `mailpit` service and makes `runbackdev` trust it. The consumer declares the service in `infra/dev/` and ignores `infra/dev/certs/`. See the header. |
| `docs.mk` | The `make docs-lint` / `docs-stale` / `docs-site-links` targets that call `docs-check.py` and Vale. See its header. |
| `secrets-check.sh` | Checks a consumer's `infra/secrets.list` against its compose files and the platform's secrets template (`lint`), and that the secrets the backend cannot boot without are set before a deploy (`set`). See its header. |
| `grafana-mcp-token.sh` | Run on the server by a backend deploy: gives the `mcp-grafana` sidecar a fresh Grafana Viewer token (creating the `mcp-grafana` service account if needed) and revokes the older ones, so `GRAFANA_MCP_TOKEN` is never a CI/CD variable. See its header. |
| `docs-check.py` | Checks for a `docs/` tree: front matter, stale pages, relative and cross-site links, forbidden words, env vars the Go code reads but the docs never name. See its header. |

## Using it in a consumer

```make
FE_LIB_CONSUMERS := app-a app-b app-c   # sibling directories that pin the same libraries
-include devtools/libs.mk

test-it:
	@MIGRATION_ENV=APP_MIGRATION_TEST_DSN PG_CONTAINER=my-postgres ./devtools/test-it.sh
```

Nothing repo-specific lives here: consumer names, DSN variables and container
names come from the consumer.

## Env files

1. Commit `.env.dev` with every non-secret dev default; keep `.env` and
   `.env.local` untracked (`/.env` and `.env.local` in `.gitignore`).
2. Put `-include devtools/env.mk` first in the Makefile, in place of any
   `include .env` line. Check: `make -p | grep '^NAME '` shows `.env.local`'s
   value when all three files set `NAME`.

| Order | File | Tracked | Holds |
| --- | --- | --- | --- |
| 1 | `.env.dev` | committed | every non-secret dev default |
| 2 | `.env` | untracked, optional | personal overrides |
| 3 | `.env.local` | untracked | generated keys and provider keys |

Each file overrides the one before; a missing one is skipped.

> Note: the backend reads `.env`, then `.env.local`, then fills only what is
> still unset from `.env.dev`, so a deployment's environment always wins over a
> stray `.env.dev`. Never put a secret in `.env.dev`.

## Changing it

Edit it inside a consumer, try it there, then ship it like any library:

```bash
make libs-ship LIB=devtools M="what changed" FILES="fe-libs.sh"
```

`ship` pushes this repo first and then moves the `devtools` pointer in every
consumer, forward only.
