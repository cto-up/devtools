# Local dev env files, read the same way in every consumer. A consumer includes
# it first thing in its Makefile:
#
#   -include devtools/env.mk
#
# .env.dev (committed, every non-secret dev default), then .env and .env.local
# (untracked, personal overrides and secrets): each file overrides the one before
# and a missing one is skipped. Every variable they set is exported to recipes.
# The backend reads the same files but lets the process environment win over
# .env.dev, so a deployment's APP_ENV and secrets are never overridden.

-include .env.dev
-include .env
-include .env.local
export $(shell sed -n 's/^[[:space:]]*\([A-Za-z_][A-Za-z0-9_]*\)[[:space:]]*=.*/\1/p' .env.dev .env .env.local 2>/dev/null)
