# shellcheck shell=bash
# Source this file to prepare a bash or zsh terminal for Sawyer ROS 2 work.
# Usage: source activate.sh   (or via the sawyer_msgs alias)

if [[ -n "${ZSH_VERSION:-}" ]]; then
    _ros_ext="zsh"
    _act_file="$(eval 'printf "%s" "${(%):-%x}"')"
    _act_dir="$(cd "$(dirname "$_act_file")" && pwd)"
    unset _act_file
else
    _ros_ext="bash"
    _act_dir="$(cd "$(dirname "${BASH_SOURCE[0]:-$0}")" && pwd)"
fi

if [[ -z "${ROS_DISTRO:-}" ]]; then
    for _d in lyrical kilted jazzy; do
        if [[ -f "/opt/ros/${_d}/setup.${_ros_ext}" ]]; then
            ROS_DISTRO="$_d"
            break
        fi
    done
    unset _d
fi
if [[ -z "${ROS_DISTRO:-}" || ! -f "/opt/ros/${ROS_DISTRO}/setup.${_ros_ext}" ]]; then
    echo "ERROR: No supported ROS 2 distro (jazzy, kilted, lyrical) found in /opt/ros" >&2
    unset _ros_ext _act_dir
    # shellcheck disable=SC2317
    return 1 2>/dev/null || exit 1
fi
# shellcheck source=/dev/null
source "/opt/ros/${ROS_DISTRO}/setup.${_ros_ext}"

if [[ -z "${SAWYER_SDK:-}" ]]; then
    for _sdk in \
        "$(realpath -m "${_act_dir}/../sawyer_sdk")" \
        "$HOME/SawyerSDK" \
        "$HOME/FinalProject/_clean_ws/sawyer_sdk" \
        "$HOME/FinalProject/sawyer_sdk"; do
        if [[ -f "${_sdk}/install/setup.${_ros_ext}" ]]; then
            SAWYER_SDK="$_sdk"
            break
        fi
    done
    unset _sdk
    SAWYER_SDK="${SAWYER_SDK:-$HOME/SawyerSDK}"
fi
if [[ -f "$SAWYER_SDK/install/setup.${_ros_ext}" ]]; then
    # shellcheck source=/dev/null
    source "$SAWYER_SDK/install/setup.${_ros_ext}"
else
    echo "Note: Sawyer message types unavailable. Build SawyerSDK (see README) or set SAWYER_SDK."
fi
unset _ros_ext _act_dir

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
if docker ps --format '{{.Command}}' 2>/dev/null | grep -q 'run_bridge\.sh'; then
    echo "  Bridge: running"
else
    echo "  Bridge: not running. Open a new terminal and run sawyer_start."
fi
echo ""
