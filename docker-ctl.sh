#!/bin/bash

# Method for printing the support message in the end
print_support() {
    echo "Running Docker container"
    sleep 0.4
    echo "You can access the shared directory at /mnt/shared"
    sleep 0.4
    echo "Your password is '1'"
    sleep 0.4
    echo "This container supports X11 passthrough using XQuartz for Mac or VcXsrv for Windows, see README.md"
    sleep 0.4
    echo "An SSH key has been generated and saved in /home/swag/ssh-keys"
    sleep 0.4
    echo "Add this key to your GitHub account to clone the RoverFlake2 repository and install ROS"
    sleep 0.4
    echo "https://docs.github.com/en/authentication/connecting-to-github-with-ssh/adding-a-new-ssh-key-to-your-github-account"
    sleep 0.4
    echo "After adding the key, run the script located at /home/swag/quickstart.sh to complete the install"
    sleep 0.4
    echo "To start the container again, run the following command:"
    sleep 0.4
    echo "docker start -i ubcrover-ros2-dev"
    sleep 0.4
    echo "Part 1/2 of the installation complete."
    sleep 0.4
}


# Function to display usage
usage() {
    echo "Usage: $0 [-i install] [-s start] [-t stop] [-r restart] [-a attach] [-p purge] [-l reinstall] [-h help]"
    exit 1
}

# Parse command line arguments
while getopts ":istraplh" opt; do
    case ${opt} in
        i )
            echo "Installing the Docker image..."
            mkdir -p shared
            docker build -t ubcrover-ros2 .
            print_support
            docker run -it \
                --name ubcrover-ros2-dev \
                -e DISPLAY=host.docker.internal:0 \
                -v /tmp/.X11-unix:/tmp/.X11-unix \
                -v $(pwd)/shared:/mnt/shared \
                #-v /dev/tty.usbmodem1103:/mnt/share/RoverFlake2/serial \
		--user swag \
                ubcrover-ros2 
            ;;
        s )
            echo "Starting the Docker container..."
            docker start -i ubcrover-ros2-dev
            ;;
        t )
            echo "Stopping the docker container..."
            docker stop ubcrover-ros2-dev
            ;;
        r )
            echo "Restarting the docker container..."
            docker restart ubcrover-ros2-dev
            ;;
        a )
            echo "Attach the Docker container..."
            docker attach ubcrover-ros2-dev
            ;;
        p )
            echo "Purging the docker container "
            docker stop ubcrover-ros2-dev
            docker container rm ubcrover-ros2-dev
            docker image rm ubcrover-ros2
            ;;    
        l )
            echo "Reinstalling the Docker container..."
            ./docker-ctl.sh -p # Purge the container
            ./docker-ctl.sh -i # Instsall the container
            ;;
        h )
            usage
            ;;
        \? )
            echo "Invalid option: -$OPTARG" 1>&2
            usage
            ;;
        : )
            echo "Invalid option: -$OPTARG requires an argument" 1>&2
            usage
            ;;
    esac
done
shift $((OPTIND -1))

# If no arguments were passed, show usage
if [ "$#" -eq 0 ]; then
    usage
fi
