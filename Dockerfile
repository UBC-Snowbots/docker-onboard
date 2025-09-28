# Use the official Ubuntu base image
FROM ubuntu:22.04

# Set environment variables for non-interactive installation and ROS locale
ENV DEBIAN_FRONTEND=noninteractive
ENV LANG=C.UTF-8

# Uncompress the Ubuntu image
RUN yes | unminimize

# Install dependencies
RUN apt update && apt install -y \
    locales \
    curl \
    gnupg2 \
    lsb-release \
    software-properties-common \
    apt-utils \
    wget \
    sudo \
    ssh \
    git \
    x11-apps \
    python3 \
    pip \
    && locale-gen en_US en_US.UTF-8 && update-locale LC_ALL=en_US.UTF-8 LANG=en_US.UTF-8

# Install GUI-related dependencies
RUN apt-get update && apt-get install -y \
    libx11-dev \
    xauth \
    xterm \
    && apt-get clean && rm -rf /var/lib/apt/lists/*

# Add a new user
RUN useradd -m -s /bin/bash -G sudo swag

# Set the password for the new user to '1'
RUN echo 'swag:1' | chpasswd

# Add a shared direcotry for automounting
RUN mkdir /mnt/shared \
    && chown swag:swag /mnt/shared

# Generate a new SSH key for the new user
RUN mkdir /home/swag/.ssh \
    && ssh-keygen -t rsa -b 4096 -C "swag@swag" -f /home/swag/.ssh/id_rsa \
    && cp /home/swag/.ssh/id_rsa.pub /home/swag/ssh-key.pub \
    && chown -R swag:swag /home/swag/.ssh

# Add a git clone script to the new user's home directory
RUN echo "echo 'Cloning the RoverFlake2 repository and running install scripts'" > /home/swag/quickstart.sh \
    && echo "yes | git clone --recurse-submodules git@github.com:UBC-Snowbots/RoverFlake2.git" >> /home/swag/quickstart.sh \
    && echo "./RoverFlake2/setup_scripts/setup_everything_common.sh" >> /home/swag/quickstart.sh \
    # && echo "./RoverFlake2/setup_scripts/install-dependencies.sh" >> /home/swag/quickstart.sh \
    # && echo "./RoverFlake2/setup_scripts/install-libgtkmm.sh" >> /home/swag/quickstart.sh \
    echo "echo 'Part 2/2 of the installation complete.'" >> /home/swag/quickstart.sh \
    && chmod +x /home/swag/quickstart.sh \
    && chown swag:swag /home/swag/quickstart.sh

# Set environment variable for ROS 2 GUI
ENV DISPLAY=host.docker.internal:0
ENV QT_X11_NO_MITSHM=1

# Default command to run when starting the container
CMD ["/bin/bash"]