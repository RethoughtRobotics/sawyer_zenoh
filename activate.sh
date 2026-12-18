# shellcheck shell=bash
# Source this file to prepare a terminal for Sawyer ROS 2 work.
# Usage: source activate.sh   (or via the sawyer_msgs alias)

if [[ -z "${ROS_DISTRO:-}" ]]; then
    for _d in lyrical kilted jazzy; do
        if [[ -f "/opt/ros/${_d}/setup.bash" ]]; then
            ROS_DISTRO="$_d"
            break
        fi
    done
    unset _d
fi
if [[ -z "${ROS_DISTRO:-}" || ! -f "/opt/ros/${ROS_DISTRO}/setup.bash" ]]; then
    echo "ERROR: No supported ROS 2 distro (jazzy, kilted, lyrical) found in /opt/ros" >&2
    # shellcheck disable=SC2317
    return 1 2>/dev/null || exit 1
fi
# shellcheck source=/dev/null
source "/opt/ros/${ROS_DISTRO}/setup.bash"

if [[ -z "${SAWYER_SDK:-}" ]]; then
    for _sdk in "$HOME/SawyerSDK" "$HOME/FinalProject/sawyer_sdk"; do
        if [[ -f "${_sdk}/install/setup.bash" ]]; then
            SAWYER_SDK="$_sdk"
            break
        fi
    done
    unset _sdk
    SAWYER_SDK="${SAWYER_SDK:-$HOME/SawyerSDK}"
fi
if [[ -f "$SAWYER_SDK/install/setup.bash" ]]; then
    # shellcheck source=/dev/null
    source "$SAWYER_SDK/install/setup.bash"
else
    echo "Note: Sawyer message types unavailable. Build SawyerSDK (see README) or set SAWYER_SDK."
fi

unset ROS_DOMAIN_ID
export RMW_IMPLEMENTATION=rmw_zenoh_cpp

echo ""
echo "  Sawyer ROS 2 environment ready"
echo "  --------------------------------"
echo "  ROS:  ${ROS_DISTRO}"
echo "  RMW:  ${RMW_IMPLEMENTATION}"
if [[ -f "$SAWYER_SDK/install/setup.bash" ]]; then
    echo "  Msgs: $SAWYER_SDK"
fi
if docker ps --filter name=sawyer --format "{{.ID}}" 2>/dev/null | grep -q . \
    || docker ps --format "{{.Image}}" 2>/dev/null | grep -q "sawyer-zenoh"; then
    echo "  Bridge: running"
else
    echo "  Bridge: not running. Open a new terminal and run sawyer_start."
fi
echo ""
