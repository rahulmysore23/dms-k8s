# Changelog

All notable changes to the Kube Context & Namespace plugin will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [1.2.0] - 2026-02-03

### Changed
- **Better Icons**: Replaced generic icons with more meaningful Kubernetes-themed icons
  - Context icon: `cloud` → `hub` (represents cluster/network connectivity)
  - Namespace icon: `folder` → `layers` (represents organization/stacks)
  - Plugin icon: `cloud` → `hub`
- **Improved Separator**: Changed separator from `/` to `•` (bullet) for cleaner appearance
- **Icon Sizing**: Slightly larger icons in bar (iconSize - 2 instead of - 4) for better visibility

### Improved
- More intuitive visual representation of Kubernetes concepts
- Better visual distinction between context and namespace
- Cleaner, more modern appearance in the bar

## [1.1.0] - 2026-02-03

### Added
- Modern UI design with glassmorphism effects
- Gradient backgrounds on header section
- Smooth animations for hover states (scale and color transitions)
- Visual accent bars for section headers
- Badge-style count indicators for contexts and namespaces
- Enhanced loading spinner with modern styling
- Icon glow effects on header

### Changed
- Redesigned popup layout with better spacing (increased margins)
- Improved typography with larger, bolder section headers
- Enhanced list items with subtle borders and transparency
- Better color coding: primary for contexts, secondary for namespaces
- Increased popup size to 520x640 for better visibility
- List items now scale on hover (1.02x) for better feedback
- Rounded corners increased for softer appearance
- Active items now use semi-transparent backgrounds instead of solid colors

### Improved
- Visual hierarchy with accent bars and improved spacing
- User feedback with smooth color and scale transitions
- Overall polish and premium feel
- Accessibility with better contrast and larger touch targets

## [1.0.1] - 2026-02-03

### Fixed
- Fixed flickering issue caused by loading state being triggered on every refresh
- Optimized context and namespace switching to update UI immediately without loading indicators
- Separated initial load from periodic refreshes to prevent unnecessary re-renders

### Changed
- Loading indicator now only shows on initial plugin load, not on periodic refreshes
- Context switches now update the display immediately for better UX
- Namespace switches now update the display immediately for better UX

## [1.0.0] - 2026-02-03

### Added
- Initial release of Kube Context & Namespace plugin
- Display current Kubernetes context in DankBar
- Display current namespace in DankBar
- Quick context switching via popup menu
- Quick namespace switching via popup menu
- Configurable refresh interval (5-300 seconds)
- Custom kubeconfig path support
- Toggle icons for context and namespace
- Visual indicators for active context and namespace
- Auto-close popup after selection
- Error handling and display
- Loading indicators
- Horizontal and vertical bar layouts
- Comprehensive settings interface
- Installation script
- Full documentation

### Features
- Uses native kubectl commands for compatibility
- Respects custom kubeconfig paths
- Scrollable lists for contexts and namespaces
- Color-coded UI elements (primary for context, secondary for namespace)
- Hover effects on selectable items
- Real-time updates based on refresh interval

### Requirements
- kubectl CLI tool
- Valid kubeconfig file
- DMS (Dank Material Shell)
