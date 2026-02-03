import QtQuick
import qs.Common
import qs.Widgets
import qs.Modules.Plugins

PluginSettings {
    id: root
    pluginId: "kube-context-namespace"

    StyledText {
        width: parent.width
        text: "Kubernetes Context & Namespace"
        font.pixelSize: Theme.fontSizeLarge
        font.weight: Font.Bold
        color: Theme.surfaceText
    }

    StyledText {
        width: parent.width
        text: "Configure the kubeconfig path and refresh interval for context and namespace display."
        font.pixelSize: Theme.fontSizeSmall
        color: Theme.surfaceVariantText
        wrapMode: Text.WordWrap
    }

    StringSetting {
        settingKey: "kubeconfigPath"
        label: "Kubeconfig Path"
        description: "Path to the Kubernetes configuration file"
        defaultValue: "~/.kube/config"
        placeholder: "~/.kube/config"
    }

    SliderSetting {
        settingKey: "refreshInterval"
        label: "Refresh Interval"
        description: "Context and namespace refresh interval (in seconds)."
        defaultValue: 15
        minimum: 5
        maximum: 300
        unit: "sec"
        leftIcon: "schedule"
    }

    BoolSetting {
        settingKey: "showContextIcon"
        label: "Show Context Icon"
        description: "Display an icon next to the context name"
        defaultValue: true
    }

    BoolSetting {
        settingKey: "showNamespaceIcon"
        label: "Show Namespace Icon"
        description: "Display an icon next to the namespace name"
        defaultValue: true
    }
}
