# CI on a Mac (self-hosted runner)

Free of Actions minutes. The runner lives in a Linux virtual machine (Colima), so jobs behave as on `ubuntu-latest`.
Needs an Apple Silicon Mac with about 24 GB of memory and 60 GB of free disk that stays on, awake and plugged in.

## Install
```bash
brew install colima docker docker-compose docker-buildx
```
```bash
colima start --vm-type vz --vz-rosetta --arch aarch64 --cpu 6 --memory 10 --disk 60 --runtime docker
```
```bash
brew services start colima
```

Tools that `ubuntu-latest` has and the virtual machine does not:
```bash
colima ssh -- sudo apt-get install -y age jq git curl unzip zip build-essential shellcheck python3-venv ruby ruby-dev libicu-dev
```

Runner, inside the virtual machine (`colima ssh`). Take the current `linux-arm64` archive **and its SHA-256** from
https://github.com/actions/runner/releases and check it with `sha256sum`. The token expires after an hour; do not save it:
create it on the Mac with `gh api -X POST repos/<owner>/<repo>/actions/runners/registration-token --jq .token`.

```
mkdir -p ~/runner && cd ~/runner && tar xzf <archive>
./config.sh --unattended --url https://github.com/<owner>/<repo> --token <token> --name mac-linux --labels __PROJECT_SLUG__ --replace
printf 'LANG=C.UTF-8\nDOCKER_DEFAULT_PLATFORM=linux/amd64\n' > .env
sudo ./svc.sh install "$USER" && sudo ./svc.sh start
```

Then send the jobs there (delete the variable to return to GitHub's runners):
```bash
gh variable set RUNNER_LABELS --body '["self-hosted","__PROJECT_SLUG__"]'
```

## Traps already met
- **Two Linux runners on one Mac** overload it and fight over ports. Keep one.
- **amd64 images** run through Rosetta because of `DOCKER_DEFAULT_PLATFORM`; several images have no arm64 build.
- **Files stay between jobs:** every workflow cleans keys, containers and registry logins with `if: always()`.
- **Disk:** the virtual machine's disk only grows. Weekly, inside it: `docker system prune -af --filter until=168h`, then
  `sudo fstrim -v /var/lib/docker`; without `fstrim` the Mac gets no space back.
- **`pkill node` or `killall`** on the Mac also stops what CI is running.
- **Android emulator tests** need a second runner directly on macOS: the emulator cannot run inside this virtual machine.
- **Sleep:** set "Prevent automatic sleeping when the display is off", or run `caffeinate -is`.

## Remove
Inside the virtual machine: `sudo ./svc.sh uninstall`, then `./config.sh remove`. On the Mac: delete `RUNNER_LABELS`.
