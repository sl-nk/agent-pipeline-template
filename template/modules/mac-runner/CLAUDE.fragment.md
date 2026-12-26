
## Module: CI on the owner's Mac
- CI jobs run on a self-hosted runner on the owner's Mac (`docs/runbooks/mac-runner.md`). **The repository stays private**
  while the runner is registered: anyone who can open a PR can run code on that machine.
- One Linux job at a time. Push rarely, with everything green locally; no heavy local builds while CI runs.
- At the start of each step check power and disk: `pmset -g batt`, `df -h /` (at least 30 GB free).
- Jobs stuck in "queued" usually mean the Mac sleeps or the virtual machine stopped, not a code problem.
