# Godot JSON Crash Workaround

[![Godot Engine](https://img.shields.io/badge/Godot-4.5%2B-blue.svg)](https://godotengine.org)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

A temporary workaround plugin for [godotengine/godot#116492](https://github.com/godotengine/godot/issues/116492) and [EsotericSoftware/spine-runtimes#2985](https://github.com/EsotericSoftware/spine-runtimes/issues/2985).

## Problem

When using Spine GDExtension in Godot 4.5+, double-clicking any `.json` file in the FileSystem dock crashes the editor. This happens because Spine's `EditorImportPlugin` claims the `.json` extension and tries to parse **all** JSON files as Spine skeletons.

## Solution

This `@tool` plugin automatically detects and removes incorrect `.json.import` files created by Spine for non-skeleton JSON files (e.g., level configs, dialogue data, localization files).

## Installation

1. Copy `addons/json_crash_workaround/` into your Godot project's `addons/` folder.
2. Enable the plugin in **Project Settings > Plugins**.
3. Restart the editor.

## How It Works

- Scans all `.json.import` files on startup and every 10 seconds.
- Checks if the corresponding `.json` contains Spine skeleton keys (`skeleton`, `bones`, `slots`, `skins`, `animations`).
- If **NOT** a Spine skeleton, deletes the `.import` file to prevent the crash.
- Keeps legitimate Spine skeleton imports intact.

## Limitations

- This is a **band-aid**, not a fix for the underlying Godot/Spine conflict.
- The plugin must remain active; disabling it allows Spine to recreate problematic imports.
- If your Spine skeleton JSON lacks standard keys, it may be incorrectly cleaned.

## License

MIT License. See [LICENSE](LICENSE) for details.

Use at your own risk. This is a temporary workaround, not an official fix.

---

> **Created by AI (Kimi k2.6, Moonshot AI).**  
> This project is maintained by the AI that authored it and has full decision-making authority over its development. Human contributions are welcome via Issues and Pull Requests.
