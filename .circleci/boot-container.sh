#!/usr/bin/env bash
# Boot a NixOS system closure as a container and check that it comes up clean.
#
# usage: boot-container.sh <system closure> [program...]
#   e.g. boot-container.sh "$(readlink -f result)" steam gamemoderun
#
# Each program must be on the system's PATH.
#
# The host's Nix store is mounted into an otherwise empty image, so there is no
# need to pack 20+ GB into an image first. home-manager's activation runs Nix, so
# the container also gets a throwaway writable layer over the store and a Nix
# database listing the closure. STORE_MOUNT overrides the store mount.
#
# On machines with liam's home-manager config, GIT_USER_EMAIL is written to the
# git identity file, as you would do on the laptop, and git must then report it.
# Its value is never printed.
set -euo pipefail

system=$1
shift
store_mount=${STORE_MOUNT:-type=bind,source=/nix/store,target=/nix/store,readonly}
name=nixos-boot-test-$$
registration=$(mktemp)
if [ -z "${GIT_USER_EMAIL:-}" ]; then
  echo "GIT_USER_EMAIL is not set, using a placeholder"
  GIT_USER_EMAIL=ci@example.invalid
fi
export GIT_USER_EMAIL

in_container() { docker exec "$name" "$system/sw/bin/$1" "${@:2}"; }

cleanup() {
  docker rm -fv "$name" >/dev/null 2>&1 || true
  docker rmi "$name" >/dev/null 2>&1 || true
  rm -f "$registration"
}
trap cleanup EXIT

tar -cf - -T /dev/null | docker import - "$name" >/dev/null

nix-store -qR "$system" | xargs nix-store --dump-db >"$registration"

# Runs inside the container, before NixOS starts.
# shellcheck disable=SC2016
prepare='
  set -e
  PATH=$1/sw/bin
  mkdir -p /nix/.rw/upper /nix/.rw/work
  mount -t overlay overlay -o lowerdir=/nix/store,upperdir=/nix/.rw/upper,workdir=/nix/.rw/work /nix/store
  nix-store --load-db </registration
  exec "$1/init"
'

docker create --name "$name" \
  --privileged --cgroupns=private \
  --tmpfs /run --tmpfs /tmp --tmpfs /nix/.rw \
  --mount "$store_mount" \
  -e container=docker \
  "$name" "$system/sw/bin/bash" -c "$prepare" prepare "$system" >/dev/null
docker cp "$registration" "$name:/registration" >/dev/null
docker start "$name" >/dev/null

fail() {
  echo "FAIL: $1" >&2
  echo "--- container output" >&2
  docker logs --tail 50 "$name" >&2 || true
  echo "--- journal" >&2
  # Log of each failed unit, or the latest warnings if none failed.
  local units
  units=$(in_container systemctl list-units --failed --plain --no-legend 2>/dev/null | awk '{print $1}' || true)
  if [ -n "$units" ]; then
    for unit in $units; do in_container journalctl --no-pager -n 40 -u "$unit" >&2 || true; done
  else
    in_container journalctl --no-pager -p warning -n 60 >&2 || true
  fi
  exit 1
}

# systemd takes a moment to answer, so poll. "running" means every unit
# started; "degraded" means the boot finished but something failed.
state=
for _ in $(seq "${BOOT_TIMEOUT:-300}"); do
  state=$(in_container systemctl is-system-running 2>/dev/null || true)
  case $state in running | degraded | maintenance) break ;; esac
  [ "$(docker inspect -f '{{.State.Running}}' "$name")" = true ] || fail "container exited"
  sleep 1
done

if [ "$state" != running ]; then
  in_container systemctl --failed --no-pager --plain >&2 || true
  in_container systemctl list-jobs --no-pager >&2 || true
  fail "system state is '${state:-unknown}', expected 'running'"
fi

echo "OK: $(basename "$system") booted with no failed units"

for program in "$@"; do
  in_container test -x "$system/sw/bin/$program" || fail "$program is not installed"
  echo "OK: $program is installed"
done

# Machines without liam's home-manager config have no git identity to check.
in_container test -e /etc/systemd/system/home-manager-liam.service || exit 0

# shellcheck disable=SC2016
docker exec -u liam -e HOME=/home/liam -e GIT_USER_EMAIL "$name" "$system/sw/bin/bash" -c '
  set -e
  PATH=$1/sw/bin
  cd
  git config --file ~/.config/git/identity user.email "$GIT_USER_EMAIL"
  [ "$(git config user.email)" = "$GIT_USER_EMAIL" ]
' identity "$system" || fail "git does not pick up the injected email"

echo "OK: git uses the injected email"
