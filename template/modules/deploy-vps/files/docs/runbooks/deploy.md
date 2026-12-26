# Deploy, rollback, restore

## First time
1. [OWNER] Rent a server (Debian or Ubuntu, x86-64) and point a DNS record to it.
2. Create keys on your machine: `ssh-keygen -t ed25519` for `root` and `deploy`, `age-keygen` for backups. Keep a second copy
   of the age private key offline: without it the backups are useless.
3. Configure the aliases (`server-access.md`), then run the command in the header of `infra/scripts/server-setup.sh`.
4. `bash scripts/repo/secrets.sh generate staging`, then `set` the ones that `check` still reports.
5. `gh variable set STAGING_DOMAIN --body <domain>`; if needed `gh variable set MIGRATE_COMMAND --body "<command>"`.
6. The application needs a `Dockerfile`, port 3000 and `GET /health`. Then `gh variable set DEPLOY_ENABLED --body true`.

## Every merge
Build → Trivy → backup → migrations → deploy → smoke test. A failed deploy or smoke test rolls back by itself. Migrations
are not rolled back: that is why they only expand first and contract in a later release.

## Roll back by hand
`gh workflow run deploy.yml -f version=<full SHA of a good commit>`

## Restore for real
1. Stop the application and take one more backup of the broken state.
2. Decrypt on your machine: `age -d -i <identity> -o latest.dump <file>`.
3. Prove it first: `bash infra/scripts/pg-restore-test.sh latest.dump`.
4. Restore into a **new** database, compare, then switch `DATABASE_URL`. Do not overwrite the old one.
