# Changing this template

- **Before every push:** `./tests/run.sh && ./scripts/check-leaks.sh`. Create `.leak-denylist` (ignored by git) with the
  names of your clients, products, domains and people, one pattern per line.
- **A lesson from a project** comes back as a general rule, without the project's name, numbers or history.
- **New check:** a script in `template/base/scripts/ci/checks.d/` (all projects) or in a module. Do not add CI jobs: the
  required checks would have to change in every project.
- **New module:** `template/modules/<name>/files/` is copied into the project, `CLAUDE.fragment.md` is added to its rules.
  Add it to the list in `tests/run.sh`.
- **Placeholders:** `__PROJECT_NAME__` only in Markdown (it can contain any character); `__PROJECT_SLUG__` and
  `__PROJECT_DB__` anywhere.
- **Existing projects do not update by themselves.** Copy the changed file, or ask an agent to compare the two.
