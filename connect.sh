#!/usr/bin/env bash
# Connect to Sawyer and run the bridge (the robot's ROS 1 graph on ROS 2).
# Usage: bash connect.sh   (alias: sawyer_start)

if [[ " $* " =~ \ (-h|--help)\  ]]; then sed -n '2,/^$/{/^#/s/^# \{0,1\}//p}' "$0"; exit 0; fi
set -e

if [[ -z "${ROS_DISTRO:-}" ]]; then
    for _d in lyrical kilted jazzy; do
        if [[ -f "/opt/ros/${_d}/setup.bash" ]]; then
            ROS_DISTRO="$_d"
            break
        fi
    done
    unset _d
fi

TAG="${SAWYER_BRIDGE_TAG:-}"
if [[ -z "$TAG" ]]; then
    case "${ROS_DISTRO:-}" in
        jazzy) TAG="jazzy" ;;
        kilted|lyrical) TAG="kilted" ;;
        *) TAG="latest" ;;
    esac
fi
IMAGE="ghcr.io/rethoughtrobotics/sawyer-zenoh:${TAG}"

RUNNING=$(docker ps --format '{{.ID}} {{.Command}}' 2>/dev/null | awk '/run_bridge\.sh/{print $1}')
if [ -n "$RUNNING" ]; then
    # shellcheck disable=SC2086
    echo "ERROR: Sawyer bridge already running. Stop it first: docker stop" $RUNNING >&2
    exit 1
fi

if ss -ltnH 'sport = :7447' | grep -q .; then
    echo "ERROR: a Zenoh router already listens on port 7447. Stop it first, then start the bridge." >&2
    exit 1
fi

echo "Bringing up Ethernet connection..."
nmcli connection up Rethink

echo "Verifying connectivity..."
if ! ping -c1 -W2 10.42.0.2 &>/dev/null; then
    echo "ERROR: Cannot reach 10.42.0.2: is the robot on and the cable plugged in?" >&2
    exit 1
fi
echo "Robot is reachable."

echo "Starting bridge ($IMAGE)..."
docker run --rm --network=host "$IMAGE"
