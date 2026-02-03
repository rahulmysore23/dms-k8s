import QtQuick
import Quickshell
import qs.Common
import qs.Services
import qs.Widgets
import qs.Modules.Plugins

PluginComponent {
    id: root

    layerNamespacePlugin: "kube-context-namespace"

    // Current state
    property string currentContext: "..."
    property string currentNamespace: "..."
    property var availableContexts: []
    property var availableNamespaces: []
    property bool loading: true
    property bool initialLoad: true
    property bool hasError: false
    property string errorMessage: ""

    // Settings
    property string kubeconfigPath: pluginData.kubeconfigPath || "~/.kube/config"
    property int refreshInterval: pluginData.refreshInterval || 15
    property bool showContextIcon: pluginData.showContextIcon !== undefined ? pluginData.showContextIcon : true
    property bool showNamespaceIcon: pluginData.showNamespaceIcon !== undefined ? pluginData.showNamespaceIcon : true

    Timer {
        interval: root.refreshInterval * 1000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            fetchCurrentContext()
            fetchCurrentNamespace()
        }
    }

    function fetchCurrentContext() {
        // Only show loading on initial load, not on refreshes
        if (root.initialLoad) {
            root.loading = true
        }
        const expandedPath = root.kubeconfigPath.replace(/^~/, Quickshell.env("HOME"))

        Proc.runCommand("kube.currentContext", ["kubectl", "--kubeconfig", expandedPath, "config", "current-context"], (stdout, exitCode) => {
            if (exitCode === 0) {
                root.currentContext = stdout.trim()
                root.hasError = false
                fetchAllContexts()
            } else {
                root.hasError = true
                root.errorMessage = "Error: kubectl not found or invalid config"
                root.currentContext = "N/A"
            }
            if (root.initialLoad) {
                root.loading = false
                root.initialLoad = false
            }
        }, 100)
    }

    function fetchCurrentNamespace() {
        const expandedPath = root.kubeconfigPath.replace(/^~/, Quickshell.env("HOME"))

        Proc.runCommand("kube.currentNamespace", ["kubectl", "--kubeconfig", expandedPath, "config", "view", "--minify", "--output", "jsonpath={..namespace}"], (stdout, exitCode) => {
            if (exitCode === 0) {
                const ns = stdout.trim()
                root.currentNamespace = ns.length > 0 ? ns : "default"
                fetchAllNamespaces()
            } else {
                root.currentNamespace = "default"
            }
        }, 100)
    }

    function fetchAllContexts() {
        const expandedPath = root.kubeconfigPath.replace(/^~/, Quickshell.env("HOME"))

        Proc.runCommand("kube.allContexts", ["kubectl", "--kubeconfig", expandedPath, "config", "get-contexts", "-o", "name"], (stdout, exitCode) => {
            if (exitCode === 0) {
                root.availableContexts = stdout.trim().split("\n").filter(ctx => ctx.length > 0)
            } else {
                root.availableContexts = []
            }
        }, 100)
    }

    function fetchAllNamespaces() {
        const expandedPath = root.kubeconfigPath.replace(/^~/, Quickshell.env("HOME"))

        Proc.runCommand("kube.allNamespaces", ["kubectl", "--kubeconfig", expandedPath, "get", "namespaces", "-o", "jsonpath={.items[*].metadata.name}"], (stdout, exitCode) => {
            if (exitCode === 0) {
                root.availableNamespaces = stdout.trim().split(/\s+/).filter(ns => ns.length > 0)
            } else {
                root.availableNamespaces = []
            }
        }, 100)
    }

    function switchContext(contextName) {
        const expandedPath = root.kubeconfigPath.replace(/^~/, Quickshell.env("HOME"))

        Proc.runCommand("kube.switchContext", ["kubectl", "--kubeconfig", expandedPath, "config", "use-context", contextName], (stdout, exitCode) => {
            if (exitCode === 0) {
                // Update context immediately without triggering loading state
                root.currentContext = contextName
                // Refresh namespace for the new context
                fetchCurrentNamespace()
                // Refresh lists in background
                fetchAllContexts()
            }
        }, 100)
    }

    function switchNamespace(namespaceName) {
        const expandedPath = root.kubeconfigPath.replace(/^~/, Quickshell.env("HOME"))

        Proc.runCommand("kube.switchNamespace", ["kubectl", "--kubeconfig", expandedPath, "config", "set-context", "--current", "--namespace=" + namespaceName], (stdout, exitCode) => {
            if (exitCode === 0) {
                // Update namespace immediately without triggering loading state
                root.currentNamespace = namespaceName
            }
        }, 100)
    }

    horizontalBarPill: Component {
        Row {
            spacing: Theme.spacingS

            // Context section
            Row {
                spacing: Theme.spacingXS

                DankIcon {
                    name: root.hasError ? "error" : "hub"
                    size: Theme.iconSize - 2
                    color: root.hasError ? Theme.error : Theme.primary
                    anchors.verticalCenter: parent.verticalCenter
                    visible: root.showContextIcon
                }

                StyledText {
                    text: root.hasError
                          ? "Error"
                          : (root.currentContext !== "..." && root.currentContext.length > 0
                              ? root.currentContext
                              : "...")
                    color: root.hasError ? Theme.error : Theme.surfaceText
                    anchors.verticalCenter: parent.verticalCenter
                    font.weight: Font.Medium
                }
            }

            // Separator
            StyledText {
                text: "•"
                color: Theme.surfaceVariantText
                anchors.verticalCenter: parent.verticalCenter
                visible: !root.hasError
                font.weight: Font.Bold
            }

            // Namespace section
            Row {
                spacing: Theme.spacingXS
                visible: !root.hasError

                DankIcon {
                    name: "layers"
                    size: Theme.iconSize - 2
                    color: Theme.secondary
                    anchors.verticalCenter: parent.verticalCenter
                    visible: root.showNamespaceIcon
                }

                StyledText {
                    text: root.currentNamespace !== "..." && root.currentNamespace.length > 0
                          ? root.currentNamespace
                          : "..."
                    color: Theme.surfaceText
                    anchors.verticalCenter: parent.verticalCenter
                    font.weight: Font.Medium
                }
            }
        }
    }

    verticalBarPill: Component {
        Column {
            spacing: Theme.spacingXS

            // Context section
            Row {
                spacing: Theme.spacingXS
                anchors.horizontalCenter: parent.horizontalCenter

                DankIcon {
                    name: root.hasError ? "error" : "hub"
                    size: 18
                    color: root.hasError ? Theme.error : Theme.primary
                    anchors.verticalCenter: parent.verticalCenter
                    visible: root.showContextIcon
                }

                StyledText {
                    text: root.hasError
                          ? "Err"
                          : (root.currentContext !== "..." && root.currentContext.length > 0
                              ? root.currentContext
                              : "...")
                    color: root.hasError ? Theme.error : Theme.surfaceText
                    anchors.verticalCenter: parent.verticalCenter
                    font.pixelSize: Theme.fontSizeSmall
                    font.weight: Font.Medium
                }
            }

            // Namespace section
            Row {
                spacing: Theme.spacingXS
                anchors.horizontalCenter: parent.horizontalCenter
                visible: !root.hasError

                DankIcon {
                    name: "layers"
                    size: 16
                    color: Theme.secondary
                    anchors.verticalCenter: parent.verticalCenter
                    visible: root.showNamespaceIcon
                }

                StyledText {
                    text: root.currentNamespace !== "..." && root.currentNamespace.length > 0
                          ? root.currentNamespace
                          : "..."
                    color: Theme.surfaceText
                    anchors.verticalCenter: parent.verticalCenter
                    font.pixelSize: Theme.fontSizeSmall
                }
            }
        }
    }

    popoutContent: Component {
        Column {
            id: popoutColumn
            anchors.fill: parent
            anchors.margins: Theme.spacingL
            spacing: Theme.spacingL

            // Modern Header with gradient accent
            Item {
                id: headerRow
                width: parent.width
                height: 80

                // Gradient background
                Rectangle {
                    anchors.fill: parent
                    radius: Theme.cornerRadius * 1.5
                    gradient: Gradient {
                        GradientStop { position: 0.0; color: Qt.rgba(Theme.primary.r, Theme.primary.g, Theme.primary.b, 0.15) }
                        GradientStop { position: 1.0; color: Qt.rgba(Theme.secondary.r, Theme.secondary.g, Theme.secondary.b, 0.1) }
                    }
                    border.width: 1
                    border.color: Qt.rgba(Theme.primary.r, Theme.primary.g, Theme.primary.b, 0.3)
                }

                Row {
                    anchors.fill: parent
                    anchors.margins: Theme.spacingM
                    spacing: Theme.spacingM

                    // Icon with glow effect
                    Item {
                        width: 48
                        height: 48
                        anchors.verticalCenter: parent.verticalCenter

                        Rectangle {
                            anchors.centerIn: parent
                            width: 48
                            height: 48
                            radius: 24
                            color: Qt.rgba(Theme.primary.r, Theme.primary.g, Theme.primary.b, 0.2)
                        }

                        DankIcon {
                            name: "hub"
                            size: 28
                            color: Theme.primary
                            anchors.centerIn: parent
                        }
                    }

                    Column {
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 4

                        StyledText {
                            text: "Kubernetes"
                            font.bold: true
                            font.pixelSize: Theme.fontSizeLarge + 2
                            color: Theme.surfaceText
                        }

                        Row {
                            spacing: Theme.spacingXS

                            StyledText {
                                text: root.hasError
                                      ? "Error"
                                      : (root.currentContext !== "..." && root.currentContext.length > 0
                                          ? root.currentContext
                                          : "Loading...")
                                font.pixelSize: Theme.fontSizeSmall
                                font.weight: Font.Medium
                                color: root.hasError ? Theme.error : Theme.primary
                            }

                            StyledText {
                                text: "•"
                                font.pixelSize: Theme.fontSizeSmall
                                color: Theme.surfaceVariantText
                                visible: !root.hasError && root.currentNamespace !== "..."
                            }

                            StyledText {
                                text: root.currentNamespace
                                font.pixelSize: Theme.fontSizeSmall
                                font.weight: Font.Medium
                                color: Theme.secondary
                                visible: !root.hasError && root.currentNamespace !== "..."
                            }
                        }
                    }
                }
            }

            // Error message with modern styling
            StyledRect {
                id: errorRect
                width: parent.width
                height: 70
                radius: Theme.cornerRadius * 1.5
                color: Qt.rgba(Theme.error.r, Theme.error.g, Theme.error.b, 0.1)
                border.width: 1
                border.color: Qt.rgba(Theme.error.r, Theme.error.g, Theme.error.b, 0.3)
                visible: root.hasError

                Row {
                    anchors.centerIn: parent
                    spacing: Theme.spacingM

                    DankIcon {
                        name: "error"
                        size: 24
                        color: Theme.error
                        anchors.verticalCenter: parent.verticalCenter
                    }

                    StyledText {
                        text: root.errorMessage
                        color: Theme.error
                        font.pixelSize: Theme.fontSizeMedium
                        font.weight: Font.Medium
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }
            }

            // Contexts section with modern design
            Column {
                width: parent.width
                spacing: Theme.spacingM
                visible: !root.hasError && !root.loading

                // Section header
                Row {
                    width: parent.width
                    spacing: Theme.spacingS

                    Rectangle {
                        width: 4
                        height: 24
                        radius: 2
                        color: Theme.primary
                        anchors.verticalCenter: parent.verticalCenter
                    }

                    DankIcon {
                        name: "hub"
                        size: 22
                        color: Theme.primary
                        anchors.verticalCenter: parent.verticalCenter
                    }

                    StyledText {
                        text: "Contexts"
                        font.pixelSize: Theme.fontSizeMedium + 1
                        font.weight: Font.Bold
                        color: Theme.surfaceText
                        anchors.verticalCenter: parent.verticalCenter
                    }

                    Rectangle {
                        width: countText.width + 16
                        height: 22
                        radius: 11
                        color: Qt.rgba(Theme.primary.r, Theme.primary.g, Theme.primary.b, 0.15)
                        anchors.verticalCenter: parent.verticalCenter

                        StyledText {
                            id: countText
                            text: root.availableContexts.length.toString()
                            font.pixelSize: Theme.fontSizeSmall
                            font.weight: Font.Bold
                            color: Theme.primary
                            anchors.centerIn: parent
                        }
                    }
                }

                // Modern scrollable list
                StyledRect {
                    width: parent.width
                    height: 200
                    radius: Theme.cornerRadius * 1.5
                    color: Qt.rgba(Theme.surfaceContainer.r, Theme.surfaceContainer.g, Theme.surfaceContainer.b, 0.5)
                    border.width: 1
                    border.color: Qt.rgba(Theme.primary.r, Theme.primary.g, Theme.primary.b, 0.1)

                    ListView {
                        id: contextListView
                        anchors.fill: parent
                        anchors.margins: Theme.spacingS
                        clip: true
                        model: root.availableContexts
                        spacing: Theme.spacingXS

                        delegate: StyledRect {
                            id: contextDelegate
                            width: ListView.view.width
                            height: 44
                            radius: Theme.cornerRadius
                            
                            property bool isActive: modelData === root.currentContext
                            property bool isHovered: false
                            
                            color: isActive 
                                ? Qt.rgba(Theme.primary.r, Theme.primary.g, Theme.primary.b, 0.2)
                                : (isHovered ? Qt.rgba(Theme.surfaceContainerHighest.r, Theme.surfaceContainerHighest.g, Theme.surfaceContainerHighest.b, 0.8) : "transparent")
                            
                            border.width: isActive ? 2 : 1
                            border.color: isActive 
                                ? Theme.primary 
                                : Qt.rgba(Theme.surfaceVariantText.r, Theme.surfaceVariantText.g, Theme.surfaceVariantText.b, 0.1)

                            Behavior on color { ColorAnimation { duration: 150 } }
                            Behavior on scale { NumberAnimation { duration: 100 } }

                            scale: isHovered ? 1.02 : 1.0

                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                hoverEnabled: true
                                onClicked: {
                                    if (!contextDelegate.isActive) {
                                        root.switchContext(modelData)
                                    }
                                }
                                onEntered: contextDelegate.isHovered = true
                                onExited: contextDelegate.isHovered = false
                            }

                            Row {
                                anchors.left: parent.left
                                anchors.leftMargin: Theme.spacingM
                                anchors.verticalCenter: parent.verticalCenter
                                spacing: Theme.spacingM

                                DankIcon {
                                    name: contextDelegate.isActive ? "check_circle" : "radio_button_unchecked"
                                    size: 22
                                    color: contextDelegate.isActive ? Theme.primary : Theme.surfaceVariantText
                                    anchors.verticalCenter: parent.verticalCenter
                                }

                                StyledText {
                                    text: modelData
                                    font.pixelSize: Theme.fontSizeMedium
                                    font.weight: contextDelegate.isActive ? Font.Bold : Font.Normal
                                    color: contextDelegate.isActive ? Theme.primary : Theme.surfaceText
                                    anchors.verticalCenter: parent.verticalCenter
                                }
                            }
                        }
                    }
                }
            }

            // Namespaces section with modern design
            Column {
                width: parent.width
                spacing: Theme.spacingM
                visible: !root.hasError && !root.loading

                // Section header
                Row {
                    width: parent.width
                    spacing: Theme.spacingS

                    Rectangle {
                        width: 4
                        height: 24
                        radius: 2
                        color: Theme.secondary
                        anchors.verticalCenter: parent.verticalCenter
                    }

                    DankIcon {
                        name: "layers"
                        size: 22
                        color: Theme.secondary
                        anchors.verticalCenter: parent.verticalCenter
                    }

                    StyledText {
                        text: "Namespaces"
                        font.pixelSize: Theme.fontSizeMedium + 1
                        font.weight: Font.Bold
                        color: Theme.surfaceText
                        anchors.verticalCenter: parent.verticalCenter
                    }

                    Rectangle {
                        width: nsCountText.width + 16
                        height: 22
                        radius: 11
                        color: Qt.rgba(Theme.secondary.r, Theme.secondary.g, Theme.secondary.b, 0.15)
                        anchors.verticalCenter: parent.verticalCenter

                        StyledText {
                            id: nsCountText
                            text: root.availableNamespaces.length.toString()
                            font.pixelSize: Theme.fontSizeSmall
                            font.weight: Font.Bold
                            color: Theme.secondary
                            anchors.centerIn: parent
                        }
                    }
                }

                // Modern scrollable list
                StyledRect {
                    width: parent.width
                    height: 200
                    radius: Theme.cornerRadius * 1.5
                    color: Qt.rgba(Theme.surfaceContainer.r, Theme.surfaceContainer.g, Theme.surfaceContainer.b, 0.5)
                    border.width: 1
                    border.color: Qt.rgba(Theme.secondary.r, Theme.secondary.g, Theme.secondary.b, 0.1)

                    ListView {
                        id: namespaceListView
                        anchors.fill: parent
                        anchors.margins: Theme.spacingS
                        clip: true
                        model: root.availableNamespaces
                        spacing: Theme.spacingXS

                        delegate: StyledRect {
                            id: namespaceDelegate
                            width: ListView.view.width
                            height: 44
                            radius: Theme.cornerRadius
                            
                            property bool isActive: modelData === root.currentNamespace
                            property bool isHovered: false
                            
                            color: isActive 
                                ? Qt.rgba(Theme.secondary.r, Theme.secondary.g, Theme.secondary.b, 0.2)
                                : (isHovered ? Qt.rgba(Theme.surfaceContainerHighest.r, Theme.surfaceContainerHighest.g, Theme.surfaceContainerHighest.b, 0.8) : "transparent")
                            
                            border.width: isActive ? 2 : 1
                            border.color: isActive 
                                ? Theme.secondary 
                                : Qt.rgba(Theme.surfaceVariantText.r, Theme.surfaceVariantText.g, Theme.surfaceVariantText.b, 0.1)

                            Behavior on color { ColorAnimation { duration: 150 } }
                            Behavior on scale { NumberAnimation { duration: 100 } }

                            scale: isHovered ? 1.02 : 1.0

                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                hoverEnabled: true
                                onClicked: {
                                    if (!namespaceDelegate.isActive) {
                                        root.switchNamespace(modelData)
                                    }
                                }
                                onEntered: namespaceDelegate.isHovered = true
                                onExited: namespaceDelegate.isHovered = false
                            }

                            Row {
                                anchors.left: parent.left
                                anchors.leftMargin: Theme.spacingM
                                anchors.verticalCenter: parent.verticalCenter
                                spacing: Theme.spacingM

                                DankIcon {
                                    name: namespaceDelegate.isActive ? "check_circle" : "radio_button_unchecked"
                                    size: 22
                                    color: namespaceDelegate.isActive ? Theme.secondary : Theme.surfaceVariantText
                                    anchors.verticalCenter: parent.verticalCenter
                                }

                                StyledText {
                                    text: modelData
                                    font.pixelSize: Theme.fontSizeMedium
                                    font.weight: namespaceDelegate.isActive ? Font.Bold : Font.Normal
                                    color: namespaceDelegate.isActive ? Theme.secondary : Theme.surfaceText
                                    anchors.verticalCenter: parent.verticalCenter
                                }
                            }
                        }
                    }
                }
            }

            // Modern loading indicator
            Item {
                width: parent.width
                height: 80
                visible: root.loading

                Column {
                    anchors.centerIn: parent
                    spacing: Theme.spacingM

                    Rectangle {
                        id: spinner
                        width: 40
                        height: 40
                        radius: 20
                        color: "transparent"
                        border.width: 4
                        border.color: Qt.rgba(Theme.primary.r, Theme.primary.g, Theme.primary.b, 0.3)
                        anchors.horizontalCenter: parent.horizontalCenter

                        Rectangle {
                            width: 40
                            height: 40
                            radius: 20
                            color: "transparent"
                            border.width: 4
                            border.color: "transparent"
                            
                            Rectangle {
                                width: 4
                                height: 16
                                radius: 2
                                color: Theme.primary
                                anchors.top: parent.top
                                anchors.horizontalCenter: parent.horizontalCenter
                            }
                        }

                        RotationAnimation {
                            target: spinner
                            from: 0
                            to: 360
                            duration: 1200
                            loops: Animation.Infinite
                            running: root.loading
                        }
                    }

                    StyledText {
                        text: "Loading..."
                        font.pixelSize: Theme.fontSizeSmall
                        color: Theme.surfaceVariantText
                        anchors.horizontalCenter: parent.horizontalCenter
                    }
                }
            }
        }
    }

    popoutWidth: 520
    popoutHeight: 640
}
