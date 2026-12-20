#!/bin/sh
# The home volume can hide a CLI installed by a newer image build.
# Re-run the official installer when the image build id changed.
set -eu

IMAGE_ID_FILE=/opt/pplx/build-id
STATE_FILE="${HOME}/.pplx-build-id"

if [ ! -f "$STATE_FILE" ] || [ "$(cat "$IMAGE_ID_FILE")" != "$(cat "$STATE_FILE")" ]; then
    echo "perplexity-docker: refreshing Perplexity CLI in the home volume..."
    if curl -fsSL https://releases.perplexity.ai/install.sh | sh; then
        cp "$IMAGE_ID_FILE" "$STATE_FILE"
    else
        echo "perplexity-docker: CLI refresh failed, continuing with the existing install" >&2
    fi
fi

exec "$@"
