#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")"
mkdir -p litellm-auth
# LiteLLM runs as uid 65532 in its official image. Keep the shared directory
# writable across host/container UID mappings; sticky bit and umask protect auth.json.
chmod 1777 litellm-auth

echo "Connecte-toi avec le code affiché sur https://auth.openai.com/codex/device"
docker run --rm -it \
  -e CHATGPT_TOKEN_DIR=/app/litellm-auth \
  -e HOME=/app \
  -e PYTHONUNBUFFERED=1 \
  -v "$PWD/litellm-auth:/app/litellm-auth" \
  --entrypoint sh ghcr.io/berriai/litellm:main-stable -c \
  'umask 077; exec python -c '\''from litellm.llms.chatgpt.authenticator import Authenticator; Authenticator().get_access_token()'\'''
