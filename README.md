# PCOM - DU - Code Server

**Development utility: code-server** — VS Code in the browser for the Nubo Native
Platform (NNP), with Java 21, Node.js 20, Python 3, Ansible, kubectl, Helm,
Maven, Go and a set of extensions.

## Image

```
docker.io/nubonativesolution/pcom-du-code-server:4.108.2-v4
```

Architecture: `linux/amd64`.

## Run

```bash
docker run -d -p 8443:8443 -e PASSWORD='<choose-a-password>' \
  -v code-server-config:/config \
  docker.io/nubonativesolution/pcom-du-code-server:4.108.2-v4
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

## NNP Codegen extension

`nnp-codegen-extn` (command **NNP Codegen**) is preinstalled from the public
[PCOM-DEV-NNP-Codegen-Extension](https://github.com/NNP-Platform-Components-PCOM/PCOM-DEV-NNP-Codegen-Extension)
release. No API key is shipped. Run **NNP Codegen: Set API Key** from the
Command Palette (stored securely, never shown again), or set the environment variables:

Choose the **provider** (`anthropic`, `openai` or `ollama`), URL and model in the editor settings
(NNP Codegen). For Open WebUI use provider `ollama` and `http://<host>/ollama/api/chat`.

| Variable | Purpose |
| --- | --- |
| `NNP_CODEGEN_API_KEY` | LLM API key (used when none is stored) |
| `NNP_MCP_BASE_URL` | MCP endpoint (default `http://localhost:8000/comp/mcp`) |
| `NNP_RAG_URL` | Optional RAG endpoint; RAG is skipped when unset |

## Credits and license

Based on [linuxserver/docker-code-server](https://github.com/linuxserver/docker-code-server)
and [coder/code-server](https://github.com/coder/code-server).
Licensed under GPL-3.0; see `LICENSE`.
