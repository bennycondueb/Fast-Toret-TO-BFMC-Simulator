FROM osrf/ros:noetic-desktop-full

ENV DEBIAN_FRONTEND=noninteractive

# Install build tools and Python and ROS dependencies for the BFMC simulator.
RUN apt-get update && apt-get install -y \
    git \
    vim \
    python3-catkin-tools \
    python3-pip \
    python3-opencv \
    python3-evdev \
    ros-noetic-rosserial \
    ros-noetic-rosserial-python \
    && rm -rf /var/lib/apt/lists/*

RUN python3 -m pip install --no-cache-dir pynput==1.8.1

# Configure the ROS 1 environment and Gazebo paths when Bash starts.
RUN echo "source /opt/ros/noetic/setup.bash" >> /root/.bashrc \
    && echo "if [ -f /root/Simulator/devel/setup.bash ]; then source /root/Simulator/devel/setup.bash; fi" >> /root/.bashrc \
    && echo 'export GAZEBO_MODEL_PATH="/root/Simulator/src/models_pkg:$GAZEBO_MODEL_PATH"' >> /root/.bashrc \
    && echo 'export ROS_PACKAGE_PATH="/root/Simulator/src:$ROS_PACKAGE_PATH"' >> /root/.bashrc \
    && printf '%s\n' \
        'if [[ $- == *i* ]]; then' \
        '    printf "\n%s\n%s\n\n" "Welcome to the BFMC simulator (ROS Noetic)." "Start the simulator with roslaunch sim_pkg map_with_all_objects.launch"' \
        'fi' >> /root/.bashrc

WORKDIR /root/Simulator
