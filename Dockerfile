FROM debian:bookworm-slim

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update \
 && apt-get install -y --no-install-recommends \
      bash coreutils findutils gawk grep sed tar gzip unzip xz-utils \
      curl wget ca-certificates openssl gnupg \
      git openssh-client \
      build-essential pkg-config \
      python3 python3-pip python3-venv \
      nodejs npm \
      jq ripgrep less nano vim-tiny procps locales tzdata \
 && rm -rf /var/lib/apt/lists/*

ENV LANG=C.UTF-8 LC_ALL=C.UTF-8

ARG USERNAME=dev
RUN useradd -m -s /bin/bash ${USERNAME}
USER ${USERNAME}
ENV HOME=/home/${USERNAME}
ENV PATH="${HOME}/.local/bin:${HOME}/bin:${PATH}"
WORKDIR /workspace

RUN curl -fsSL https://releases.perplexity.ai/install.sh | sh

CMD ["bash"]
