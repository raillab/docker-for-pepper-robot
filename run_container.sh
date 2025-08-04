#!/bin/bash

# Before running, run this to allow connections to X server
# xhost +local:docker
# When complete, run:
# xhost -local:docker

# Change to 'run -d' to run in detached mode.
docker run -d \
  -v pwd/src:/home/user/src \
#   --mount type=bind,source="$(pwd)"/src,target=/home/user/src \
  -e DISPLAY=$DISPLAY \
  -v /tmp/.X11-unix:/tmp/.X11-unix \
  --gpus all \
  --name wits_pepper_ssh \
  -w /home/user \
  -p 2222:22 \
  wits-pepper-ssh


# ============== NOTES ================
# On Mac -v does not work so well. Try --mount instead. 
#   --mount type=bind,source="$(pwd)"/src,target=/home/user/src \
