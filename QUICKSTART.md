# Quick Start Guide

## Installation (3 steps)

1. **Run the installer:**
   ```bash
   cd /home/rmysore/projects/test_plugin_dms_bar
   ./install.sh
   ```

2. **Enable the plugin:**
   - Press `Super + ,` to open DMS Settings
   - Go to "Plugins" tab
   - Find "Kube Context & Namespace"
   - Toggle it ON

3. **Add to your bar:**
   - Add `kube-context-namespace` widget to your DankBar configuration

## Usage

### View Current Status
Look at your DankBar to see:
```
☁️ production-cluster / default
```

### Switch Context
1. Click on the widget in the bar
2. Scroll to "Contexts" section
3. Click on the context you want to switch to
4. The popup closes automatically

### Switch Namespace
1. Click on the widget in the bar
2. Scroll to "Namespaces" section
3. Click on the namespace you want to switch to
4. The popup closes automatically

## Common Settings

### Change Refresh Rate
1. Open DMS Settings (`Super + ,`)
2. Go to "Plugins" → "Kube Context & Namespace"
3. Adjust "Refresh Interval" slider
4. Default: 15 seconds, Range: 5-300 seconds

### Use Custom Kubeconfig
1. Open DMS Settings (`Super + ,`)
2. Go to "Plugins" → "Kube Context & Namespace"
3. Update "Kubeconfig Path" field
4. Example: `/path/to/my/kubeconfig`

### Hide Icons
1. Open DMS Settings (`Super + ,`)
2. Go to "Plugins" → "Kube Context & Namespace"
3. Toggle "Show Context Icon" or "Show Namespace Icon"

## Troubleshooting

### Not showing anything?
```bash
# Check kubectl is installed
which kubectl

# Check kubeconfig exists
ls -la ~/.kube/config

# Test kubectl manually
kubectl config current-context
```

### Shows "Error"?
- Check DMS logs for details
- Verify kubeconfig path in settings
- Ensure cluster is accessible

### Namespaces not loading?
```bash
# Test namespace access
kubectl get namespaces
```

## Tips

- **Fast switching**: Keep the popup open and click multiple times to test different contexts/namespaces
- **Monitor changes**: The widget refreshes automatically based on your interval setting
- **Multiple clusters**: All contexts from your kubeconfig are available in the dropdown
- **Default namespace**: If no namespace is set, it shows "default"

## Keyboard Shortcuts

While the popup is open:
- `Esc` - Close popup
- `Click outside` - Close popup
- `Click item` - Switch and close

## What's Displayed

**Bar Display:**
- Left side: Current context (with cloud icon ☁️)
- Separator: `/`
- Right side: Current namespace (with folder icon 📁)

**Popup Display:**
- Header: Plugin name and current status
- Contexts section: Scrollable list of all contexts
- Namespaces section: Scrollable list of all namespaces
- Active items are highlighted with checkmarks

## Advanced

### Manual Installation
If the install script doesn't work:
```bash
mkdir -p ~/.config/DankMaterialShell/plugins/kube-context-namespace
cp plugin.json KubeWidget.qml KubeSettings.qml README.md \
   ~/.config/DankMaterialShell/plugins/kube-context-namespace/
```

### Uninstallation
```bash
rm -rf ~/.config/DankMaterialShell/plugins/kube-context-namespace
```
Then disable the plugin in DMS Settings.

## Need Help?

1. Check the full [README.md](README.md)
2. Review [CHANGELOG.md](CHANGELOG.md) for version info
3. Check DMS documentation
4. Verify kubectl is working: `kubectl version`
