FROM ros:humble-ros-base

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get install -y --no-install-recommends \
      ros-humble-foxglove-bridge \
      ros-humble-foxglove-msgs \
      ros-humble-tf2-ros \
      ros-humble-diagnostic-msgs \
      ros-humble-gazebo-ros-pkgs \
      ros-humble-robot-state-publisher \
      ros-humble-rviz2 \
      ros-humble-xacro \
      python3-colcon-common-extensions \
      python3-pip \
      python3-numpy \
      python3-yaml \
    && rm -rf /var/lib/apt/lists/*

# paho-mqtt 2.x + cryptography (TLS mutuel, signatures Ed25519)
RUN pip3 install --no-cache-dir "paho-mqtt>=2.1,<3" "cryptography>=42"

WORKDIR /app
COPY ros2/ /app/
COPY pycommon/ /app/pycommon/
COPY living_map_ws/ /app/living_map_ws/
COPY config/ /app/config/

RUN . /opt/ros/humble/setup.sh && \
    cd /app/living_map_ws && \
    colcon build --symlink-install --packages-up-to living_map && \
    sed -i 's/\r$//' /app/entrypoint.sh && chmod +x /app/entrypoint.sh

EXPOSE 8765
ENTRYPOINT ["/app/entrypoint.sh"]
