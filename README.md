# Flowise Container

A simple set of scripts which gets you up and running with [Flowise](flowiseai.com) running inside a container.

- if the system has [podman](https://podman.io) installed then **podman** is used; if not then a [Docker](https://docker.io) container will be built
- all attempts will be made to allow for GPU resources to be passed down into the container

## Usage

### Start

Then to start the service you can run `./start` and it will use the appropriate container solution to startup the solution in daemon mode.

### Build

If you explicitly want to _re-build_ the Flowise container image you can run `./build` to:

- clone latest version of the repo
- build a new container image from **podman**(_preferred_) or **docker**

## Configuration

### State

All state which **Flowise** stores should be mounted to a local volume. By default this is "~/${HOME}/.config/flowise" but you can modify this by setting the VOLUME environment variable.

### Port

By default the service will expose port `8075` on the local machine but you can control this by setting the PORT environment variable.

### Example

Running the following:

```sh
VOLUME="/opt/flowise" PORT=5000 start
```

- will start the container (building it first if necessary)
- the container will mount the local filesystem at `/opt/flowise`
- the service will expose port `5000` to connect to the Flowise UI
