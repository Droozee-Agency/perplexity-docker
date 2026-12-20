FROM debian:bookworm-slim

RUN apt-get update \
 && apt-get install -y --no-install-recommends \
      curl ca-certificates openssl git procps \
 && rm -rf /var/lib/apt/lists/*

ARG USERNAME=dev
RUN useradd -m -s /bin/bash ${USERNAME}
USER ${USERNAME}
ENV HOME=/home/${USERNAME}
ENV PATH="${HOME}/.local/bin:${HOME}/bin:${PATH}"
WORKDIR /workspace

RUN curl -fsSL https://releases.perplexity.ai/install.sh | sh

CMD ["bash"]
