# raft-kv: verification scripts

Scripts for checking changes to raft-kv, a sharded, linearizable key-value store in Go built on a from-scratch Raft implementation with a deterministic simulator. Each script works on a clean `git archive` copy, so the working tree is never touched.

| Script | What it does |
|---|---|
| `verify.sh <repo> <label> <step>` | Full gate on `HEAD`: `make lint`, `make test`, `make race`, 1,000 simulator seeds on the standard and harsh fault profiles, and `make mutate`. Writes a summary to `verify-<step>-<label>.log` |
| `per-commit.sh <repo> <label> <base>` | Builds and runs `go test ./...` on every commit since `<base>`, retrying a failure once to separate flaky tests from real breaks |
| `plant-bug.sh <repo> <label> <name> <edit.py>` | Applies a bug from `bugs/` to a copy and runs 200 standard simulator seeds. A good simulator reports failing seeds |

## Planted bugs

| File | Bug |
|---|---|
| `bugs/drop-sessions-on-migration.py` | A shard moved to a new group arrives with an empty client session table, so a client's retried request is applied twice |
| `bugs/serve-shard-being-pulled.py` | A group accepts requests for a shard it is still pulling from another group, before the data has arrived |

Each edit replaces exact text and asserts it matched, so a bug that no longer fits the code fails loudly instead of testing nothing.

```bash
./plant-bug.sh ../raft-kv local drop-sessions "$PWD/bugs/drop-sessions-on-migration.py"
```

Pass the edit file as an absolute path: the script runs it from inside the copy. Output goes under `${TMPDIR:-/tmp}/raft-kv-checks`.
