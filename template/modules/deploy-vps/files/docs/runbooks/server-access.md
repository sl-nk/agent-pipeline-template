# Server access

Agents and scripts reach the server only through two SSH aliases. The address, keys and `user@host` are never committed.

| Alias | User | For |
|---|---|---|
| `__PROJECT_SLUG__-staging` | root | server setup, systemd, `/etc/__PROJECT_SLUG__` |
| `__PROJECT_SLUG__-staging-deploy` | deploy | Docker, Kamal, backups |

## Set up once per machine
Keys and the pinned host key live in `~/__PROJECT_SLUG__-secrets/ssh/` (back this folder up; it is not in git).

```
Host __PROJECT_SLUG__-staging __PROJECT_SLUG__-staging-deploy
  HostName <server address>
  IdentitiesOnly yes
  UserKnownHostsFile ~/__PROJECT_SLUG__-secrets/ssh/known_hosts
  StrictHostKeyChecking yes
  BatchMode yes
Host __PROJECT_SLUG__-staging
  User root
  IdentityFile ~/__PROJECT_SLUG__-secrets/ssh/root
Host __PROJECT_SLUG__-staging-deploy
  User deploy
  IdentityFile ~/__PROJECT_SLUG__-secrets/ssh/deploy
```

Check: `ssh __PROJECT_SLUG__-staging whoami` prints `root`.
If you see `Host key verification failed`, stop: it may be another machine. Do not delete the known key; ask the owner.
