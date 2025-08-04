# Use Ubuntu 16.04 as the base image
FROM ubuntu:16.04

# Set non-interactive mode for apt-get
ENV DEBIAN_FRONTEND=noninteractive

ARG PYTHON_VERSION=2.7
ENV HOME=/home/user

RUN apt-get update && apt-get install -y \
    openssh-server \
    passwd \
    net-tools \
    vim \
    && apt-get clean

# Install dependencies
RUN apt-get update && apt-get install -y iproute2 telnet iputils-ping \
    wget gcc make openssl libffi-dev libgdbm-dev libsqlite3-dev libssl-dev zlib1g-dev zlibc \
    fontconfig libsdl2-dev libxaw7 libqt5gui5  \
    ffmpeg x11vnc xvfb  novnc websockify \
    && apt-get clean

# Build Python from source
WORKDIR /tmp/
RUN wget https://www.python.org/ftp/python/$PYTHON_VERSION/Python-$PYTHON_VERSION.tgz \
  && tar --extract -f Python-$PYTHON_VERSION.tgz \
  && cd ./Python-$PYTHON_VERSION/ \
  && ./configure --with-ensurepip=install --enable-optimizations --prefix=/usr/local \
  && make && make install \
  && cd ../ \
  && rm -r ./Python-$PYTHON_VERSION*

ENV PYTHONPATH=/usr/local/bin/python

RUN apt-get update && apt-get install -y python-pip \
    && apt-get clean && rm -rf /var/lib/apt/lists/*

# Upgrade pip (latest compatible with Python 2.7)
RUN pip install --upgrade "pip<21.0"

# Install Python packages (compatible with Python 2.7)
RUN pip install \
    "flask<2" \
    "opencv-python==4.2.0.32"

# Set the working directory to /naoqi
WORKDIR /naoqi

# Copy the NAOqi for Python SDK
ADD pynaoqi-python2.7-2.8.6.23-linux64-20191127_152327.tar.gz /naoqi/

# Copy the boost fix
# See https://community.ald.softbankrobotics.com/en/forum/import-issue-pynaoqi-214-ubuntu-7956
COPY boost/* /naoqi/pynaoqi-python2.7-2.8.6.23-linux64-20191127_152327/

# Add Choreograph files (to be installed manually)
ADD choregraphe-suite-2.5.10.7-linux64-setup.run /choregraphe/

# Copy the samples folder
ADD ./samples /home/user/naoqi/samples

# EXPOSE 8888 6080 5000 7000

# Start all services with supervisor or script
# CMD ["bash", "start.sh"]

# Create a user
RUN useradd -m -s /bin/bash dockeruser && \
    echo "dockeruser:dockerpass" | chpasswd && \
    usermod -aG sudo dockeruser

# Give dockeruser passwordless sudo
RUN echo "dockeruser ALL=(ALL) NOPASSWD:ALL" >> /etc/sudoers

# Change ownership of all files
RUN chown -R dockeruser:dockeruser /home /naoqi /tmp /choregraphe

# Set the path to the SDK
ENV PYTHONPATH=${PYTHONPATH}:/naoqi/pynaoqi-python2.7-2.8.6.23-linux64-20191127_152327/lib/python2.7/site-packages/
ENV LD_LIBRARY_PATH="/naoqi/pynaoqi-python2.7-2.8.6.23-linux64-20191127_152327"

# For ssh sessions - these will be sourced for users when logging in via ssh
RUN echo 'PYTHONPATH=${PYTHONPATH}:/naoqi/pynaoqi-python2.7-2.8.6.23-linux64-20191127_152327/lib/python2.7/site-packages/' >> /etc/environment && \
    echo 'LD_LIBRARY_PATH="/naoqi/pynaoqi-python2.7-2.8.6.23-linux64-20191127_152327"' >> /etc/environment

# Set up SSH
RUN mkdir /var/run/sshd

# Allow password login
RUN echo "PasswordAuthentication yes" >> /etc/ssh/sshd_config && \
    echo "PermitRootLogin yes" >> /etc/ssh/sshd_config

# Expose SSH port
EXPOSE 22

# Start the SSH daemon
CMD ["/usr/sbin/sshd", "-D"]
