#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/config.sh"

# --- Day-to-day track -----------------------------------------------------
# A long-lived, named container with stable mounts and NO remote folder.
# Create it once; re-enter it across sessions. Mounts are fixed at creation.
#
#   First run (creates it):     ./run-daily.sh [options]
#   Re-enter later:             $XPAL_RUNTIME start -ai $XPAL_CONTAINER
#   Extra shell into it:        $XPAL_RUNTIME exec -it $XPAL_CONTAINER zsh
#   Refresh after a rebuild:    ./build.sh   (offers to rm + recreate)

# Options (all optional; each overrides the .env / default value):
#   -n, --name NAME       container name   (default: $XPAL_CONTAINER)
#   -p, --ports "LIST"    space-separated host:container ports, e.g.
#                         "5042:5042 8042:8001"; use "" for no published ports
#                         (default: $XPAL_PORTS)
#   -h, --help            show this help
#
# Name and ports are only bound at CREATION time; if the container already
# exists, options have no effect until you remove and recreate it. Two running
# containers can't publish the same host port: give each its own.

usage() { sed -n '/^# Options/,/^# containers can/p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'; }

IMAGE="$XPAL_IMAGE"
CONTAINER="$XPAL_CONTAINER"
PORTS="$XPAL_PORTS"

while [ $# -gt 0 ]; do
  case "$1" in
    -n|--name)  [ $# -ge 2 ] || { echo "Error: $1 needs a value" >&2; exit 2; }; CONTAINER="$2"; shift 2 ;;
    -p|--ports) [ $# -ge 2 ] || { echo "Error: $1 needs a value" >&2; exit 2; }; PORTS="$2"; shift 2 ;;
    -h|--help)  usage; exit 0 ;;
    *)          echo "Error: unknown argument: $1" >&2; usage >&2; exit 2 ;;
  esac
done

# Rebuild the -p args from the (possibly overridden) port list.
PORT_ARGS=()
for p in $PORTS; do
  PORT_ARGS+=( -p "$p" )
done

# If it already exists, don't create a second one — restart and attach instead.
if "$XPAL_RUNTIME" container exists "$CONTAINER"; then
  echo "Container '$CONTAINER' already exists — starting and attaching."
  echo "(Name and ports were fixed at creation; to rebuild use ./build.sh.)"
  exec "$XPAL_RUNTIME" start -ai "$CONTAINER"
fi

echo "Creating day-to-day container '$CONTAINER'..."
exec "$XPAL_RUNTIME" run -it --name "$CONTAINER" \
  ${USER_ARGS[@]+"${USER_ARGS[@]}"} \
  ${PORT_ARGS[@]+"${PORT_ARGS[@]}"} \
  -v "$XPAL_HOST_SRC":/xpal-src:Z \
  -v "$XPAL_HOST_DATA":/xpal-data:Z \
  -v "$XPAL_HOST_AUTH":/xpal-auth:Z \
  "$IMAGE"
