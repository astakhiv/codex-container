FROM debian:bookworm-slim

RUN apt-get update && apt-get install -y --no-install-recommends bubblewrap ca-certificates curl git ripgrep && \
    rm -rf /var/lib/apt/lists/*

# Homebrew's arm64_linux digest for the OpenAI codex-package archive.
ARG CODEX_VERSION=0.180.0
ARG CODEX_SHA256=bb96fb69894e0047233cb116a231cb14048c48245dd3a78cc4133925e5c580d8
RUN curl -fsSL "https://github.com/openai/codex/releases/download/rust-v${CODEX_VERSION}/codex-package-aarch64-unknown-linux-musl.tar.gz" -o /tmp/codex.tar.gz && \
    printf '%s  %s\n' "$CODEX_SHA256" /tmp/codex.tar.gz | sha256sum --check --strict - && \
    mkdir -p /opt/codex && \
    tar -xzf /tmp/codex.tar.gz -C /opt/codex && \
    rm -f /tmp/codex.tar.gz

ARG HOST_UID=1000
ARG HOST_GID=1000
RUN groupadd -o -g "$HOST_GID" agent && \
    useradd -m -u "$HOST_UID" -g agent -s /bin/bash agent
ENV HOME=/home/agent
ENV PATH="/opt/codex/bin:${PATH}:${HOME}/.local/bin"
USER agent
RUN mkdir -p "$HOME/.local/bin" && test -w "$HOME/.local/bin"
WORKDIR /workspace
RUN codex --version
CMD ["codex"]
