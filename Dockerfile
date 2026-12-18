ARG ROS_DISTRO=kilted
FROM osrf/ros:${ROS_DISTRO}-desktop-full
ARG ROS_DISTRO=kilted

# ROS-O: Noetic on Ubuntu 24.04 Noble (https://ros.packages.techfak.net)
RUN apt-get update && apt-get install -y --no-install-recommends curl gnupg && \
    curl -sSL https://ros.packages.techfak.net/gpg.key \
        -o /etc/apt/keyrings/ros-one-keyring.gpg && \
    echo "deb [arch=amd64 signed-by=/etc/apt/keyrings/ros-one-keyring.gpg] \
https://ros.packages.techfak.net noble main" \
        > /etc/apt/sources.list.d/ros1.list && \
    apt-get update && \
    apt-get install -y --no-install-recommends \
        ros-one-desktop=1.5.0-1noble.20250602.0114 \
        python3-catkin-tools \
        python3-rosdep && \
    rm -rf /var/lib/apt/lists/*

# ROS 1 Sawyer messages (catkin, built against ROS-O)
COPY ros1_msgs/ /ros1_ws/src/

RUN bash -c "\
    source /opt/ros/one/setup.bash && \
    cd /ros1_ws && \
    catkin_make"

# ROS 2 Sawyer messages from SawyerSDK so host and bridge always match type hashes over Zenoh.
ARG SAWYER_SDK_COMMIT=671607bdcb9989befdd28398e584e54eb537cf59
RUN git clone https://github.com/RethoughtRobotics/SawyerSDK /tmp/sdk && \
    git -C /tmp/sdk checkout --detach "$SAWYER_SDK_COMMIT" && \
    mkdir -p /ros2_ws/src && \
    mv /tmp/sdk/src/intera_common/intera_core_msgs /tmp/sdk/src/intera_common/intera_motion_msgs \
        /ros2_ws/src/ && \
    rm -rf /tmp/sdk

RUN bash -c "\
    source /opt/ros/${ROS_DISTRO}/setup.bash && \
    cd /ros2_ws && \
    colcon build --packages-select intera_core_msgs intera_motion_msgs"

# ros1_bridge fork with Kilted build and executor fixes, pinned for reproducibility.
ARG ROS1_BRIDGE_COMMIT=9ca710713c371966916405de5acd5afd282d420b
RUN git clone https://github.com/RethoughtRobotics/ros1_bridge /bridge_ws/src/ros1_bridge && \
    git -C /bridge_ws/src/ros1_bridge checkout --detach "$ROS1_BRIDGE_COMMIT"

RUN bash -c "\
    source /opt/ros/one/setup.bash && \
    source /ros1_ws/devel/setup.bash && \
    source /opt/ros/${ROS_DISTRO}/setup.bash && \
    source /ros2_ws/install/setup.bash && \
    cd /bridge_ws && \
    colcon build --packages-select ros1_bridge --cmake-force-configure"

# rmw_zenoh_cpp
RUN apt-get update && apt-get install -y --no-install-recommends \
    "ros-${ROS_DISTRO}-rmw-zenoh-cpp" \
    && rm -rf /var/lib/apt/lists/*
ENV ROS_DISTRO=${ROS_DISTRO}

COPY bridge_topics.yaml /bridge_topics.yaml
COPY run_bridge.sh /run_bridge.sh
RUN chmod +x /run_bridge.sh
ENTRYPOINT ["/run_bridge.sh"]
