# Codex on Apple Container

Run [Codex CLI](https://github.com/openai/codex) from your Mac’s terminal in a disposable Linux container. Each session shares one directory with your Mac and starts with a fresh login.

## Problem

A coding agent needs to read files, edit code, and run shell commands. For a single project, that work rarely requires access to your other repositories, personal documents, or SSH keys.

## Solution

Run `agent` from the project directory. The [Zsh launcher](./agent.zsh) starts a fresh [Apple Container](https://github.com/apple/container) instance and mounts the current directory at `/workspace`. It refuses to run from your home directory or the filesystem root.

The [Dockerfile](./Dockerfile) builds a reusable Debian image for Apple Silicon. Codex runs as a non-root user with Bash, curl, Git, and ripgrep available. Type `/exit` to stop Codex. Apple Container then removes the container and its local login data. Your project changes stay on your Mac.

## Installation

Use an Apple Silicon Mac with macOS 26 or later and Zsh. Install the signed `.pkg` from [Apple Container releases](https://github.com/apple/container/releases). Download or clone this repository and open its root directory in Terminal.

### Build and check the image

```zsh
container system start
container build \
    --build-arg HOST_UID="$(id -u)" \
    --build-arg HOST_GID="$(id -g)" \
    -t codex-agent .
container run --rm codex-agent codex --version
```

The version output should include `0.180.0`. The build checks the [OpenAI release](https://github.com/openai/codex/releases/tag/rust-v0.180.0) archive against the pinned SHA-256 digest before extraction. A mismatch stops the build.

### Load the launcher

```zsh
source ./agent.zsh
```

To make `agent` available in future terminals, add `source "/absolute/path/to/agent.zsh"` to `~/.zshrc`. Replace the example path with the output of `realpath ./agent.zsh`.

### Start a session

```zsh
cd ~/Projects/my-app && agent
```

Replace the example path with the project you want to share. Select **Sign in with Device Code** and enter the code in your Mac’s browser. If needed, enable [device code login](https://developers.openai.com/codex/auth/) in ChatGPT security settings. Use `/new` for another conversation or `/exit` to remove the container.

### Update Codex

Change `CODEX_VERSION` and `CODEX_SHA256` together in the Dockerfile, then rebuild. Use the digest for the exact `codex-package-aarch64-unknown-linux-musl.tar.gz` archive. The current pin comes from the [Homebrew Codex cask](https://github.com/Homebrew/homebrew-cask/blob/master/Casks/c/codex.rb) under `arm64_linux`. Check the version and filename before copying a new digest.

## Architecture

```mermaid
flowchart TB
    subgraph Mac["macOS · Apple Silicon"]
        T["Terminal · agent"]
        P["Current directory"]
        subgraph VM["Apple Container · Linux VM"]
            C["Codex CLI"]
            S["Bash, curl, Git, ripgrep"]
            W["/workspace"]
            C -->|Runs| S
            S <-->|Reads and writes| W
        end
        T <-->|Interactive terminal| C
        P <-->|Read/write mount| W
    end
    C <-->|HTTPS| O["OpenAI"]
```

> **Important**
>
> The mount is live. Edits and deletions affect your Mac immediately. Network access stays enabled, so keep secrets such as production `.env` files outside the shared directory.

## Installing tools for one session

When a task requires an extra tool, Codex can download a compatible Linux ARM64 executable and install it in `~/.local/bin` without root privileges. The directory is already on `PATH`, so Codex can use the tool immediately.

You don’t need to run installation commands yourself. Codex may ask you to approve a download or a write outside `/workspace`.

Tools installed in `~/.local/bin` disappear when you exit. If a tool requires system-wide dependencies, you may need to add them to the Dockerfile and rebuild the image.
