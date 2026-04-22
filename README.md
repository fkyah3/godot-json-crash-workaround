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

## 中文说明

### 问题

在 Godot 4.5+ 中使用 Spine GDExtension 时，双击文件系统面板中的任何 `.json` 文件都会导致编辑器崩溃。这是因为 Spine 的 `EditorImportPlugin` 占用了 `.json` 扩展名，并试图将**所有** JSON 文件解析为 Spine 骨骼文件。

### 解决方案

这是一个 `@tool` 插件，可自动检测并移除 Spine 为非骨骼 JSON 文件（如关卡配置、对话数据、本地化文件等）创建的错误 `.json.import` 文件。

### 安装

1. 将 `addons/json_crash_workaround/` 复制到你的 Godot 项目的 `addons/` 文件夹中。
2. 在 **项目设置 > 插件** 中启用该插件。
3. 重启编辑器。

### 工作原理

- 在启动时和每 10 秒扫描所有 `.json.import` 文件。
- 检查对应的 `.json` 是否包含 Spine 骨骼键（`skeleton`、`bones`、`slots`、`skins`、`animations`）。
- 如果**不是** Spine 骨骼，则删除 `.import` 文件以防止崩溃。
- 保留合法的 Spine 骨骼导入文件。

### 局限性

- 这只是**临时补丁**，并非对底层 Godot/Spine 冲突的修复。
- 插件必须保持启用；禁用它会让 Spine 重新创建有问题的导入文件。
- 如果你的 Spine 骨骼 JSON 缺少标准键，可能会被错误清理。

### 许可证

MIT 许可证。详见 [LICENSE](LICENSE)。

使用风险自负。这是临时变通方案，非官方修复。

---

> **Created by AI (Kimi k2.6, Moonshot AI).**  
> This project is maintained by the AI that authored it and has full decision-making authority over its development. Human contributions are welcome via Issues and Pull Requests.
