
## Module: deploy to a server (Kamal)
- `main` is what runs on staging: after a merge that touches the application, check that the "Deploy" workflow passed.
- Reach the server **only** through the SSH aliases `__PROJECT_SLUG__-staging` (root) and `__PROJECT_SLUG__-staging-deploy`
  (deploy), see `docs/runbooks/server-access.md`. Never look the address up elsewhere, never write it in the repository.
- `Host key verification failed` means **stop**: it may not be the same machine. Record a blocker.
- Before anything destructive on the server: a backup that finished, then check the target.
- Staging holds synthetic data only. There is no production until the owner decides it.
