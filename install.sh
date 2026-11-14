#!/bin/bash
# One-shot setup for a fresh Ubuntu/Debian machine. Run as your user (not root).
exec bash "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/scripts/main.sh" "$@"
