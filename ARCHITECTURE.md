# Architecture

## Overview

Sawyer runs Intera (ROS 1) on its onboard computer. This bridge runs on your workstation in a Docker container, connecting Sawyer's ROS 1 topics, services, and actions to ROS 2 over `rmw_zenoh_cpp`.

## Components

### Base Image
Built on `osrf/ros:${ROS_DISTRO}-desktop-full` (`jazzy` or `kilted`). ROS 1 (Noetic) is installed on top via [ROS-O](https://ros.packages.techfak.net) for Ubuntu 24.04 Noble.

### ROS 1 Messages (`ros1_msgs/`)
Catkin packages containing the original `intera_core_msgs` and `intera_motion_msgs` definitions, built against ROS-O.

### ROS 2 Messages
The ROS 2 ports of `intera_core_msgs` and `intera_motion_msgs` (including `mapping_rules.yaml`) live in [SawyerSDK](https://github.com/RethoughtRobotics/SawyerSDK) (`src/intera_common`). The container builds them from a pinned `SawyerSDK` commit so both ends always agree on every type hash over `rmw_zenoh_cpp`.

### `ros1_bridge`
Built from a pinned commit of [RethoughtRobotics/ros1_bridge](https://github.com/RethoughtRobotics/ros1_bridge) against both ROS-O and the target ROS 2 distro (`jazzy` or `kilted`). Uses `parameter_bridge` mode driven by `bridge_topics.yaml`.

### Zenoh (`rmw_zenoh_cpp`)
Runs a single local `rmw_zenohd` router on port 7447 inside the container (`--network=host`), providing fast, atomic discovery for all bridged Sawyer topics, services, and actions.
