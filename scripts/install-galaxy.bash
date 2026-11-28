#!/usr/bin/env bash
# Install the current Galaxy versions of every odem.* collection into the
# local collections path — consumer mode. Counterpart of
# install-collections.bash (`just install-repo`: force build + install the
# sibling repos); both target the path every inventories/<name>/ansible.cfg
# picks up via collections_path. Called from the Justfile
# (`just install-galaxy`).
set -uo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/git.bash"

path="${1:-$REPO_ROOT/../.ansible/ansible_collections}"
names=()
for repo in "${COLLECTIONS[@]}"; do
    n=$(basename "$repo")
    names+=("odem.${n#odem-}")
done

echo "==> Installing from Galaxy: ${names[*]}"
# --force: repo builds of the same version are replaced deterministically,
# so switching between install-repo and install-galaxy always converges.
ansible-galaxy collection install "${names[@]}" --force -p "$path"