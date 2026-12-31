# getpath-cmd
[English](README.md) · [正體中文](README.zh-Hant.md)

在命令提示符中输入 `getpath` 和文件或文件夹名称，即可**打印其绝对路径并复制到剪贴板**——粘贴时不会多出换行。

本项目概念衍生自 Will 保哥 (doggy8088) 的 [getpath](https://github.com/doggy8088/getpath)。它以纯批处理方式实现了相同的命令行行为，面向 Windows cmd.exe——不依赖 PowerShell，没有安装程序，没有运行时依赖。

## 文件

| 文件 | 说明 |
| --- | --- |
| `getpath.cmd` | CLI 本体。纯批处理 (`cmd.exe`)，从不启动 PowerShell。 |
| `gp.cmd` | `getpath.cmd` 的别名：输入 `gp` 等同于运行 `getpath`。 |

## 安装

便携版——无需安装程序：

1. 将仓库下载为 ZIP 并解压到任意位置 (例如 `C:\Tools\getpath-cmd`)。
2. 将该文件夹添加到用户 `PATH`：*设置 → 系统 → 关于 → 高级系统设置 → 环境变量*，编辑 `Path` 并添加该文件夹。
3. 重新打开一个命令提示符窗口。

或者，直接把 `getpath.cmd` 和 `gp.cmd` 复制到任何已在 `PATH` 中的文件夹。

## 用法

```bat
getpath .
getpath "會議紀錄 12 月.md"
getpath -n README.md
getpath -- "--help"
getpath --help
gp README.md
```

| 选项 | 说明 |
| --- | --- |
| `-n`、`--no-copy`、`/n`、`/no-copy` | 仅打印路径，不操作剪贴板。 |
| `--` | 将下一个参数视为字面路径 (适用于 `-n`、`--help` 之类的文件名)。 |
| `-h`、`--help`、`/?`、`/h`、`/help` | 显示用法。(`/` 形式为 cmd 风格别名。) |

每次调用只接受一个已存在的路径；选项可以放在路径前后 (`--` 仍会结束选项解析)。选项名称不区分大小写 (`-N`、`--NO-COPY`、`/H` 均有效)。包含 `*` 或 `?` 的参数会被拒绝：它们在 Windows 文件名中本就非法，且 `if exist` 会将其当作通配符处理。

### 退出码

| 代码 | 含义 |
| --- | --- |
| `0` | 已打印路径 (或帮助)。路径有效但复制失败时也返回 `0`。 |
| `1` | 路径不存在或无法解析。 |
| `2` | 缺少路径、路径为空或参数数量不符。 |

### 路径解析

使用 `pushd`/`%CD%` 进行规范化，可解析 `.` 和 `..`，并保留输入的逻辑路径。Junction 和符号链接**不会**被解析——打印的路径保留链接名称。

### cmd.exe 注意事项

- cmd.exe 本身会展开 `%`：名为 `100%.txt` 的文件必须写成 `getpath "100%%.txt"`——所有批处理工具都遵循同样的规则。
- 如果从自己的 `.bat`/`.cmd` 脚本调用 `getpath`，建议直接调用而非通过 `call`，因为 `call` 会多做一轮 `%` 展开——而且 `call getpath.cmd /?` 显示的是 `call` 自己的帮助而非 getpath 的。
- 批处理文件按系统 ANSI 代码页解析 (例如简体中文 Windows 为 GBK/代码页 936，繁体中文 Windows 为 BIG5/代码页 950)。交互式使用可正常处理 Unicode 文件名；只有在批处理文件中内嵌非 ASCII 文件名时，才需要以该代码页保存。

### 剪贴板

复制使用 `clip.exe` (Windows 内置)：`cmd /u` 以 UTF-16LE 将路径写入其 stdin，因此 Unicode 文件名可以正确粘贴。若 `clip.exe` 不可用，路径仍会打印，警告写入 stderr，退出码保持 `0`。

## 许可证

MIT——见 [LICENSE](LICENSE)。本仓库是 [getpath](https://github.com/doggy8088/getpath) 的衍生作品；原始概念与实现 © 2026 Will 保哥。
