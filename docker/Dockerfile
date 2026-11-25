ARG PYTHON_VERSION
ARG GO_VERSION

FROM golang:${GO_VERSION}-bookworm AS go-toolchain
FROM python:${PYTHON_VERSION}-bookworm

ARG NODE_VERSION=24

ENV DEBIAN_FRONTEND=noninteractive
ENV VOLTA_HOME=/home/work/.volta
ENV GOTOOLCHAIN=local
ENV PATH=/home/work/.local/bin:/home/work/.volta/bin:/home/work/go/bin:/usr/local/go/bin:${PATH}

COPY --from=go-toolchain /usr/local/go /usr/local/go
COPY config /home/work/dotfiles/config
COPY .config /home/work/dotfiles/.config
COPY --chmod=0755 docker/codex-entrypoint.sh /usr/local/bin/codex-entrypoint.sh

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        ca-certificates \
        curl \
        file \
        git \
        procps \
        sudo \
        unzip \
        xz-utils \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/* \
    && useradd --create-home --user-group --shell /bin/bash work \
    && echo 'work ALL=(ALL) NOPASSWD:ALL' > /etc/sudoers.d/work \
    && chmod 0440 /etc/sudoers.d/work \
    && mkdir -p /workspace \
    && chown -R work:work /home/work /workspace

USER work

RUN cd "$HOME/dotfiles" \
    && ./config/install_docker.sh \
    && volta install node@${NODE_VERSION} \
    && npm install --global @openai/codex \
    && curl --compressed -fsSL https://antigravity.google/cli/install.sh | bash \
    && find /tmp -mindepth 1 -maxdepth 1 -user "$(id -un)" -exec rm -rf {} + \
    && { grep -qxF 'source ~/dotfiles/config/init.sh' "$HOME/.bashrc" \
         || echo 'source ~/dotfiles/config/init.sh' >> "$HOME/.bashrc"; }

ENTRYPOINT ["/usr/local/bin/codex-entrypoint.sh"]
CMD ["/bin/bash"]
