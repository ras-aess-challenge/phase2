#!/bin/bash
set -e
source /opt/ros/humble/setup.bash
if [ -f /app/living_map_ws/install/setup.bash ]; then
  source /app/living_map_ws/install/setup.bash
fi
cd /app

# 1. Pont Foxglove (debug) : wss://<hote>:8765, TLS + lecture seule + liste blanche (FOXGLOVE_TLS=0 pour ws:// sans TLS)
if [ "${FOXGLOVE_TLS:-1}" = "1" ] && [ -f /app/broker/certs/server.crt ]; then
  ros2 run foxglove_bridge foxglove_bridge --ros-args --params-file /app/foxglove_bridge.yaml &
else
  echo "ATTENTION : Foxglove sans TLS (ws://)"
  ros2 launch foxglove_bridge foxglove_bridge_launch.xml port:=8765 &
fi

# 2. Simulation Living Map complète (Gazebo, Writers, Executor, ONA et tags RFID).
# Set LIVMAP_SIM=0 to use the lightweight phase-1 ROS mocks instead.
if [ "${LIVMAP_SIM:-1}" = "1" ]; then
  ros2 launch living_map sim.launch.py \
    gui:="${LIVMAP_GUI:-false}" rviz:="${LIVMAP_RVIZ:-false}" \
    detector:="${LIVMAP_DETECTOR:-sim}" &
else
  # Lightweight mocks for bridge-only debugging.
  python3 /app/writer_sim_node.py &
  if [ "${SIM_ONA:-1}" = "1" ]; then
    python3 /app/parsed_targets_sim.py &
  fi
  python3 /app/executor_sim_node.py &
fi

# 3. Visualisation Foxglove (carte GeoJSON, diagnostics par cible)
python3 /app/foxglove_viz.py &

# 4. Pont ROS 2 <-> MQTT securise (TLS mutuel + signatures) <-> poste de commandement
python3 /app/ros_mqtt_bridge.py &

# Si un processus s'arrete, le conteneur s'arrete (et redemarre)
wait -n
exit $?
