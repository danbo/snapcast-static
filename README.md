# snapcast-static

## Purpose:
- Create stand alone binaries of snapclient or snapserver that can be dropped on any linux system matching the build target architecture
- Support binaries for other architectures such as arm v7, not just amd64

## Tests platforms:
1. linux-amd64
2. linux-arm-v7 (ie some raspberry pi's like pi 2 and some routers)

## Prerequisites:

1. Ensure docker (or Docker desktop is installed) is installed (tested with Docker linux version 28.4.0)

## Usage:

1. Clone this repo: ```git clone https://github.com:danbo/snapcast-static.git```
2. Review / edit ```./build-config.sh``` - you will probably only need to consider the SNAP versions.
3. Review / edit ```./build-$YOUR_TARGET-static.sh``` to see if you want to change any other build parameters.
5. Execute ```./build-$YOUR_TARGET-static.sh```
6. Get a coffee
7. You will find the binaries and other artifacts in in ./dist:

    | artifact | description |
    |---|---|
    | snapclient | The snapcast client binary |
    | snapserver | The snapcast server binary |
    | snapweb | The snapweb ui to be used with the snapserver configuration file and binary |
    | snapserver.conf | A sample snapserver configuration file from the snapserver build |    
  
8. Depending on your use case, copy the snapclient binary or the other 3 snapserver artifacts to your target system and execute (setting them up or having start scripts is system dependant and out of scope)

    > NOTE: in the snapserver.conf - you can specify where it should look for the snapweb artifact folder: ```doc_root = /usr/share/snapserver/snapweb```

9. After the build completes, a slim alpine ready to go docker image remains to use snapserver in dockerized setups for the target architecture. A sample ```docker-compose.yml``` is included. If you do not need it, you can remove it via ```docker rmi $IMAGE```.

10. To fully clean up the build:
- Remove the dist folder with binaries: ```rm -rf dist```
- Remove the final produced image: ```docker rmi danbo/snapcast-static:...```
- Clean the builder: ```docker builder prune```

## How it works:

1. Docker compiles for amd64 and cross compiles to other targets using dockcross.

2. Docker creates two intermediary containers to create the final image - one for snapcast, one for snapweb and executes the builds in parallel

3. Once the builds are complete, docker creates the final slim alpine image which only contains the OS, binaries, ui assets and configuration file (which can be mounted/replaced). You can see in the ``` deployment_image``` stage no dependencies are installed to run the binaries.

4. Docker is asked to copy the artifacts out of the produced image into dist subfolder: ./dist so you can use them directly on another host / device.

## Notes:

1. Snapclient and Snapserver are compiled with the current defaults as described in their [build.md](https://github.com/snapcast/snapcast/blob/develop/doc/build.md). Be sure to look at the correct version based on the version of snapcast being built.

## Credits:

1. [@badaix](https://www.github.com/badaix) (and team) - thank you for creating such an amazing tool!

2. My original containerized build inspiration came from [@Saiyato](https://www.github.com/Saiyato)'s [snapserver_docker repo](https://github.com/Saiyato/snapserver_docker.git)

3. Static building inspiration came from [@wader](https://www.github.com/wader)'s [static-ffmpeg repo](https://github.com/wader/static-ffmpeg)

4. Cross compilation tools from [dockcross](https://github.com/dockcross/dockcross)

5. Technical Support was provided by [Google Gemini](https://gemini.google.com) and [DeepSeek](https://www.deepseek.com)

## References:

1. [Official snapcast repo](https://github.com/snapcast/snapcast)
2. [Official snapweb repo](https://github.com/snapcast/snapweb)
