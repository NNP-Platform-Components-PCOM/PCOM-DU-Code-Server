# PCOM - DU - Code Server

**Development utility: code-server** — VS Code in the browser for the Nubo Native
Platform (NNP), with Java 21, Node.js 20, Python 3, Ansible, kubectl, Helm,
Maven, Go and a set of extensions.

## Image

```
docker.io/nubonativesolution/pcom-du-code-server:4.108.2-v1
```

Architecture: `linux/amd64`.

## Run

```bash
docker run -d -p 8443:8443 -e PASSWORD='<choose-a-password>' \
  -v code-server-config:/config \
  docker.io/nubonativesolution/pcom-du-code-server:4.108.2-v1
```

> **Warning:** without `PASSWORD` or `HASHED_PASSWORD`, code-server starts with
> **no authentication**. Always set one before exposing the port.

| Variable | Purpose |
| --- | --- |
| `PASSWORD` / `HASHED_PASSWORD` | Login password |
| `SUDO_PASSWORD` / `SUDO_PASSWORD_HASH` | Enables sudo for the `abc` user |
| `PROXY_DOMAIN` | Domain for subdomain port proxying |
| `DEFAULT_WORKSPACE` | Folder opened at start (default `/config/workspace`) |
| `TZ` | Time zone (default `Etc/UTC`) |

## Extensions

The extensions in `code-server-extension.txt` are installed into
`/config/extensions`. An empty Docker named volume keeps them; a bind mount or
Kubernetes volume on `/config` hides them. Each extension has its own license.

## Credits and license

Based on [linuxserver/docker-code-server](https://github.com/linuxserver/docker-code-server)
and [coder/code-server](https://github.com/coder/code-server).
Licensed under GPL-3.0; see `LICENSE`.
