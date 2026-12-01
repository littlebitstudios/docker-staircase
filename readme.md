# Staircase for Docker

This repository packages [Staircase](https://code.relay.tools/opensauce/staircase), a private group messaging app built on Cordn (MLS over Nostr), into a container using LinuxServer.io's Selkies base image. Staircase runs inside the container and is streamed to your browser, so no local X or Wayland server is needed.

This repository is replicated on:
- GitWorkshop: https://gitworkshop.dev/littlebitstudios.com/docker-staircase
- GitHub: https://github.com/littlebitstudios/docker-staircase

**This repository is managed by ngit. The only reason the `.agents` and `.claude` folders exist is to contain the ngit skill in case coding agents come across this repository.** If you want to contribute, you can send your PR or issue to GitHub anyway; I will sync any changes with ngit so they appear on GitWorkshop.

## Run with SealSkin

This container is built on the Selkies base image, including compatibility with SealSkin (https://sealskin.app), a multi-session manager that runs Selkies containers.

At https://github.com/littlebitstudios/sealskin-apps is a SealSkin app registry containing all Selkies apps packaged by LittleBit Studios.

SealSkin handles authentication using its root key and various SSO providers, so security is not a concern beyond making sure your server (where the files are stored) is secure.

## Running the image

The published image is available at `ghcr.io/littlebitstudios/docker-staircase:main`. Image tags follow source branches, so `:main` tracks the current image built from this repository and may change over time. A scheduled GitHub Actions workflow checks Staircase's latest release. When a new version appears it records the version in `staircase-version`, commits it, and dispatches a rebuild.

```sh
# podman works too; add :Z to the volume on an SELinux host
docker run -d \
  --name staircase \
  --hostname staircase \
  --shm-size=1gb \
  -p 3001:3001 \
  -e PUID=1000 -e PGID=1000 -e TZ=Etc/UTC \
  -v ./config:/config \
  --restart unless-stopped \
  ghcr.io/littlebitstudios/docker-staircase:main
```

Open <https://localhost:3001> and accept the self-signed certificate warning. Port 3001 is the TLS listener; the container also serves plain HTTP on port 3000 if you prefer to publish that port instead. The `./config` mount persists Staircase's account, keys, chats and settings across container re-creations (a named volume works too). `PUID`/`PGID` set the owner of files in `/config` (the default is `911`). Pin the image by digest if you need a fixed build rather than the moving `:main` tag.

### Security

This image serves an interactive desktop and, by default, the Selkies endpoint has no authentication. Staircase is a private messenger with local keys and chat data: do not publish the port to the internet. Put it behind a VPN or a reverse proxy, or turn on the built-in basic authentication:

```sh
-e SELKIES_ENABLE_BASIC_AUTH=true \
-e CUSTOM_USER=staircase \
-e PASSWORD='choose-a-long-password'
```

Staircase also lets you set an app lock passphrase on first run, which encrypts stored secrets. You should still secure access to the Selkies web interface and protect the `/config` volume.

The `/config` directory contains app data and keys. Treat it like a private account: back it up somewhere safe and never share it.

### GPU

For GPU-accelerated rendering on a Linux host with a DRM device, add `--device /dev/dri:/dev/dri`. It is optional.

## Build

```sh
docker build -t localhost/staircase .
# or podman
```

The build needs network access. The version is pinned in `staircase-version`; the Dockerfile downloads that exact release's official Linux `.deb` package from the Staircase GitLab package registry:

- `staircase_<version>_amd64.deb` on `amd64`

Staircase currently publishes Linux desktop packages for amd64. Override the pin for a one-off build with `--build-arg STAIRCASE_VERSION=<version>`.

The image is based on Ubuntu Resolute from `ghcr.io/linuxserver/baseimage-selkies`. The upstream Staircase package bundles its own Java runtime (JetBrains Runtime), so no separate JDK is needed at runtime.

Updates are delivered by pulling a new image. Use the image tag instead of any in-app update mechanism.

## Run a locally built image

Substitute `localhost/staircase` for the `ghcr.io` image in the run command above. The application starts automatically. If you close it, right-click the desktop for the menu and choose Staircase to reopen it, or open a terminal from the same menu.

## Credits and licensing

- The Dockerfile and the scaffolding under `root/defaults/` are based on LinuxServer.io's [Selkies developer guide](https://docs.linuxserver.io/selkies/developer-guide/building-images/). Because of that, this repository is licensed under the GNU GPL 3.0, following the convention of [linuxserver/docker-baseimage-selkies](https://github.com/linuxserver/docker-baseimage-selkies). See `LICENSE`.
- Staircase is MIT-licensed. This image downloads its official release package at build time. The desktop entry and icons are derived from that release and remain under the MIT license. See `THIRD_PARTY_LICENSES.md`.
