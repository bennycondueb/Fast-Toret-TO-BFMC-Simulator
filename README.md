<img src="https://github.com/ECC-BFMC/Simulator/blob/main/Picture1.png" width=30% height=30%>

# BFMC Simulator Project

The project contains the entire Gazebo simulator. 
- It can also be used to get a better overview of how the competition is environment looks like
- It can be used in to develop the vehicle state machine
- It can be used to simulate the path planning
- It can be used to set-up a configuration procedure for the real track
- Not suggested for image processing
- Try not to fall in the "continuous simulator developing" trap

## Run with Docker

On a Linux host with Docker installed, run these commands from the repository root. Launch the container from a desktop session with an X11 display to use the Gazebo GUI.

```bash
bash docker_scripts/docker_build.bash
bash docker_scripts/docker_run.bash
```

The build creates the `bfmc-simulator:latest` image. The launch script mounts the repository at `/root/Simulator` and opens a shell in the `bfmc_sim` container.

Inside the container, build the Catkin workspace on the first run.

```bash
cd /root/Simulator
catkin_make --pkg utils && catkin_make
```

Source the workspace and launch the simulator.

```bash
source devel/setup.bash
roslaunch sim_pkg map_with_all_objects.launch
```

Run `bash docker_scripts/docker_run.bash` again from another host terminal to open a second shell in the running container.

The launch script uses `/dev/dri` when available and falls back to software rendering. Set `BFMC_GPU=software` to force software rendering or `BFMC_GPU=nvidia` if NVIDIA Container Toolkit is configured on the host. GPU settings apply when the container is created. To try a different setting or start a container from a rebuilt image alongside the existing one, set `BFMC_CONTAINER_NAME` to a new name.


## The documentation is available in details here:
[Documentation](https://bosch-future-mobility-challenge-documentation.readthedocs-hosted.com/data/useful/simulator.html)
