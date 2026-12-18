# Sawyer Bridge (`sawyer_zenoh`)

![ROS2 Jazzy](https://img.shields.io/badge/ROS2_Jazzy-compatible-brightgreen?logo=ros&logoColor=white)
![ROS2 Kilted](https://img.shields.io/badge/ROS2_Kilted-compatible-brightgreen?logo=ros&logoColor=white)
![ROS2 Lyrical](https://img.shields.io/badge/ROS2_Lyrical-compatible-brightgreen?logo=ros&logoColor=white)

Dockerized ROS 1 to ROS 2 bridge for the Rethink Robotics Sawyer robot using `ros1_bridge` and `rmw_zenoh_cpp`.
Looking for Baxter? See [baxter-zenoh](https://github.com/RethoughtRobotics/baxter-zenoh).
Publishes prebuilt multi-distro container images to GitHub Container Registry:

- `ghcr.io/rethoughtrobotics/sawyer-zenoh:jazzy` (ROS 2 Jazzy)
- `ghcr.io/rethoughtrobotics/sawyer-zenoh:kilted` (ROS 2 Kilted)
- `ghcr.io/rethoughtrobotics/sawyer-zenoh:latest` (alias for Kilted)

## Quick start

### 1. One-time host setup

```bash
git clone https://github.com/RethoughtRobotics/sawyer_zenoh.git ~/sawyer_zenoh
source /opt/ros/${ROS_DISTRO}/setup.bash
bash ~/sawyer_zenoh/setup.sh
source ~/.bashrc
```

### 2. Build SawyerSDK

ROS 2 message packages (`intera_core_msgs` and `intera_motion_msgs`) live in [SawyerSDK](https://github.com/RethoughtRobotics/SawyerSDK) so the host workspace and bridge container always share identical message hashes over `rmw_zenoh_cpp`:

```bash
git clone https://github.com/RethoughtRobotics/SawyerSDK.git ~/SawyerSDK
cd ~/SawyerSDK
source /opt/ros/${ROS_DISTRO}/setup.bash
colcon build --base-paths src --symlink-install
```

### 3. Connect and run

In terminal 1 (starts Ethernet profile, verifies `10.42.0.2`, and launches the bridge container):

```bash
sawyer_start
```

In terminal 2 (sources ROS 2, `SawyerSDK`, and `rmw_zenoh_cpp`):

```bash
sawyer_msgs
ros2 topic echo /robot/state --once
```

## Architecture

See [ARCHITECTURE.md](ARCHITECTURE.md) for details on ROS-O, `ros1_bridge`, `rmw_zenohd`, and message mapping rules.
