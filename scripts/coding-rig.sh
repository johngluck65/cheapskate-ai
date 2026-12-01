#!/usr/bin/env bash

set -euo pipefail

# Configuration
MODEL_NAME="qwen2.5-coder:14b"
OLLAMA_HOME="${OLLAMA_HOME:-~/.ollama}"

# Check for macOS
if [[ "$(uname -s)" != "Darwin" ]]; then
    echo "This installer is for macOS only."
    exit 1
fi

# Install Homebrew if necessary
if ! command -v brew >/dev/null 2>&1; then
    echo "Installing Homebrew..."
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

    if [[ -x /opt/homebrew/bin/brew ]]; then
        eval "$(/opt/homebrew/bin/brew shellenv)"
    elif [[ -x /usr/local/bin/brew ]]; then
        eval "$(/usr/local/bin/brew shellenv)"
    else
        echo "Homebrew installation could not be located."
        exit 1
    fi
fi

# Install Git if necessary
if ! command -v git >/dev/null 2>&1; then
    echo "Installing Git..."
    brew install git
fi

# Install Ollama if necessary
if ! command -v ollama >/dev/null 2>&1; then
    echo "Installing Ollama..."
    brew install ollama
else
    echo "Ollama is already installed."
fi

# Start Ollama service if not running
if ! pgrep -x "ollama" > /dev/null; then
    echo "Starting Ollama service..."
    # On macOS with Homebrew, we typically launch the service via launchctl or just run it in the background
    # For a simple script, we can just ensure the binary is there and run the pull command, 
    # which will start the server if it's not running (in newer versions) or run it directly.
    # A safer bet for a script:
    ollama serve &
    OLLAMA_PID=$!
    sleep 5 # Give it time to start
    # Check if it started successfully
    if ! pgrep -x "ollama" > /dev/null; then
        echo "Failed to start Ollama service."
        exit 1
    fi
    echo "Ollama service started."
else
    echo "Ollama service is already running."
fi

# Pull the model
echo "Pulling model: $MODEL_NAME"
ollama pull "$MODEL_NAME"

echo ""
echo "Setup complete."
echo "Model '$MODEL_NAME' is ready."
echo ""
echo "To use it, ensure your AI agent (Zed, VS Code, etc.) is pointed to:"
echo "  Endpoint: http://localhost:11434"
echo "  Model: $MODEL_NAME"
