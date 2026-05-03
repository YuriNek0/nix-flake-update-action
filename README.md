# nix-flake-update-action

GitHub Action to:

1. Checkout the repository
2. Run `nix flake update`
3. Build Nix package outputs (optionally specified via input)
4. Commit and push `flake.lock` when build succeeds
5. Fail workflow when build fails

## Inputs

- `packages` (optional): Space/comma/newline separated package outputs to build.
  - Examples: `app`, `app,devShell`, `#app #other`
  - If empty, action runs `nix build .#`
- `working-directory` (optional, default `.`): Directory containing `flake.nix`
- `commit-message` (optional): Commit message used for `flake.lock` updates
- `git-user-name` (optional): Commit author name
- `git-user-email` (optional): Commit author email

## Requirements

- Nix must already be installed on the runner.
- Workflow needs `contents: write` permission to push commit.

## Example workflow

```yaml
name: Update flake

on:
  workflow_dispatch:
  schedule:
    - cron: "0 3 * * 1"

permissions:
  contents: write

jobs:
  update-flake:
    runs-on: ubuntu-latest
    steps:
      - name: Install Nix
        uses: DeterminateSystems/nix-installer-action@main

      - name: Update flake and build
        uses: your-org/nix-flake-update-action@v1
        with:
          packages: "default"
```

## Notes

- If `flake.lock` does not change, no commit is created.
- Build failure exits non-zero and fails the job.
