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

# Match the host user so files in /workspace stay writable
ARG USERNAME=dev
ARG HOST_UID=1000
ARG HOST_GID=1000
RUN groupadd -o -g ${HOST_GID} ${USERNAME} \
 && useradd -o -m -u ${HOST_UID} -g ${HOST_GID} -s /bin/bash ${USERNAME} \
 && mkdir -p /opt/pplx /workspace \
 && chown ${USERNAME}:${USERNAME} /opt/pplx /workspace

COPY --chmod=755 entrypoint.sh /usr/local/bin/pplx-entrypoint

USER ${USERNAME}
ENV HOME=/home/${USERNAME}
ENV PATH="${HOME}/.local/bin:${HOME}/bin:${PATH}"
WORKDIR /workspace

# Install the CLI, fail the build if it is not on PATH, and record the build id
RUN curl -fsSL https://releases.perplexity.ai/install.sh | sh \
 && command -v perplexity \
 && date +%s > /opt/pplx/build-id \
 && cp /opt/pplx/build-id "${HOME}/.pplx-build-id"

ENTRYPOINT ["/usr/local/bin/pplx-entrypoint"]
CMD ["bash"]
