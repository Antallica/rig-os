#!/bin/bash
# rig-os one-time GitHub setup
# Author: Anthony Collins
# Run on the Bazzite PC from inside the unzipped rig-os folder:
#   bash setup-rig-os.sh
#
# What it does:
#   1. Installs gh (GitHub CLI) and cosign with Homebrew if they are missing
#   2. Signs you in to GitHub in your browser
#   3. Puts your GitHub username into the config files
#   4. Makes a signing key and stores the private half as a GitHub secret
#   5. Creates the public repo <you>/rig-os and pushes the files
# GitHub then builds your image. The build takes about 20 to 30 minutes.

set -euo pipefail

repo_name="rig-os"
key_dir="${HOME}/.config/rig-os"

step() { printf '\n== %s\n' "$*"; }
fail() { printf '\nSTOPPED: %s\n' "$*" >&2; exit 1; }

[[ -f Containerfile && -f image-template.env ]] || fail "Run this from inside the rig-os folder."

step "1/5 Checking tools"
command -v git >/dev/null || fail "git is missing."
command -v brew >/dev/null || fail "Homebrew (brew) is missing. Bazzite normally includes it."
for tool in gh cosign; do
    if ! command -v "${tool}" >/dev/null; then
        echo "Installing ${tool}..."
        brew install "${tool}"
    fi
done

step "2/5 Signing in to GitHub"
# The workflow scope is required to push files under .github/workflows.
if ! gh auth status >/dev/null 2>&1; then
    gh auth login --hostname github.com --git-protocol https --web --scopes workflow
else
    gh auth refresh --hostname github.com --scopes workflow
fi
gh auth setup-git

owner="$(gh api user --jq .login)"
owner_lc="$(tr '[:upper:]' '[:lower:]' <<< "${owner}")"
echo "GitHub user: ${owner}"

if gh repo view "${owner}/${repo_name}" >/dev/null 2>&1; then
    fail "The repo ${owner}/${repo_name} already exists. Delete it on GitHub or rename it, then run this again."
fi

step "3/5 Writing your username into the config"
for f in image-template.env disk_config/iso.toml README.md; do
    sed -i "s/YOUR-GITHUB-USERNAME/${owner_lc}/g" "${f}"
done
grep -n "${owner_lc}" image-template.env disk_config/iso.toml

step "4/5 Making the signing key"
mkdir -p "${key_dir}"
chmod 700 "${key_dir}"
if [[ ! -f cosign.pub ]]; then
    COSIGN_PASSWORD="" cosign generate-key-pair
    mv cosign.key "${key_dir}/cosign.key"
    chmod 600 "${key_dir}/cosign.key"
fi
echo "Private key kept at ${key_dir}/cosign.key (not uploaded)."

step "5/5 Creating the GitHub repo and uploading"
if [[ ! -d .git ]]; then
    git init -b main
fi
user_id="$(gh api user --jq .id)"
git config user.name "${owner}"
git config user.email "${user_id}+${owner}@users.noreply.github.com"
git add -A
git status --short | grep -q 'cosign.key' && fail "cosign.key is staged. Stopping so it is not uploaded."
git commit -m "rig-os: first version" >/dev/null

gh repo create "${owner}/${repo_name}" --public --source=. --remote=origin \
    --description "rig-os: Bazzite KDE gaming image for i7-9700K + GTX 1080"
gh secret set SIGNING_SECRET --repo "${owner}/${repo_name}" < "${key_dir}/cosign.key"
git push -u origin main

cat <<EOF

DONE. GitHub is now building your image (about 20 to 30 minutes).
Watch it here: https://github.com/${owner}/${repo_name}/actions

When the build shows a green tick, run:
  sudo bootc switch ghcr.io/${owner_lc}/${repo_name}:latest
  systemctl reboot
EOF
