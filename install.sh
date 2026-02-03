#!/bin/bash

# Installation script for Kube Context & Namespace DMS Plugin

set -e

PLUGIN_NAME="kube-context-namespace"
DMS_PLUGINS_DIR="${HOME}/.config/DankMaterialShell/plugins"
PLUGIN_DIR="${DMS_PLUGINS_DIR}/${PLUGIN_NAME}"
SOURCE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "🚀 Installing Kube Context & Namespace Plugin for DMS..."

# Check if kubectl is installed
if ! command -v kubectl &> /dev/null; then
    echo "⚠️  Warning: kubectl is not installed or not in PATH"
    echo "   The plugin requires kubectl to function properly"
    read -p "   Continue anyway? (y/N) " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        exit 1
    fi
fi

# Check if kubeconfig exists
if [ ! -f "${HOME}/.kube/config" ]; then
    echo "⚠️  Warning: No kubeconfig found at ~/.kube/config"
    echo "   You can configure a custom path in the plugin settings"
fi

# Create plugins directory if it doesn't exist
if [ ! -d "$DMS_PLUGINS_DIR" ]; then
    echo "📁 Creating DMS plugins directory..."
    mkdir -p "$DMS_PLUGINS_DIR"
fi

# Check if plugin already exists
if [ -d "$PLUGIN_DIR" ]; then
    echo "⚠️  Plugin directory already exists at: $PLUGIN_DIR"
    read -p "   Overwrite? (y/N) " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        echo "🗑️  Removing existing plugin..."
        rm -rf "$PLUGIN_DIR"
    else
        echo "❌ Installation cancelled"
        exit 1
    fi
fi

# Copy plugin files
echo "📦 Copying plugin files..."
mkdir -p "$PLUGIN_DIR"
cp "$SOURCE_DIR/plugin.json" "$PLUGIN_DIR/"
cp "$SOURCE_DIR/KubeWidget.qml" "$PLUGIN_DIR/"
cp "$SOURCE_DIR/KubeSettings.qml" "$PLUGIN_DIR/"
cp "$SOURCE_DIR/README.md" "$PLUGIN_DIR/"

echo "✅ Plugin installed successfully!"
echo ""
echo "📝 Next steps:"
echo "   1. Open DMS Settings (Super + ,)"
echo "   2. Go to the 'Plugins' tab"
echo "   3. Enable 'Kube Context & Namespace'"
echo "   4. Configure settings if needed"
echo "   5. Add 'kube-context-namespace' widget to your DankBar"
echo ""
echo "📖 For more information, see: $PLUGIN_DIR/README.md"
