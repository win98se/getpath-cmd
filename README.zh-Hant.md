# getpath-cmd
[English](README.md) · [简体中文](README.zh-Hans.md)

在命令提示字元中輸入 `getpath` 和檔案或資料夾名稱，即可**印出其絕對路徑並複製到剪貼簿**——貼上時不會多一個換行。

本專案概念衍生自 Will 保哥 (doggy8088) 的 [getpath](https://github.com/doggy8088/getpath)。它以純批次方式實作了相同的命令列行為，面向 Windows cmd.exe——不依賴 PowerShell，沒有安裝程式，沒有執行階段相依性。

## 檔案

| 檔案 | 說明 |
| --- | --- |
| `getpath.cmd` | CLI 本體。純批次 (`cmd.exe`)，從不啟動 PowerShell。 |
| `gp.cmd` | `getpath.cmd` 的別名：輸入 `gp` 等同於執行 `getpath`。 |

## 安裝

便攜版——不需要安裝程式：

1. 將儲存庫下載為 ZIP 並解壓縮到任意位置 (例如 `C:\Tools\getpath-cmd`)。
2. 將該資料夾加入使用者 `PATH`：*設定 → 系統 → 關於 → 進階系統設定 → 環境變數*，編輯 `Path` 並加入該資料夾。
3. 重新開啟一個命令提示字元視窗。

或者，直接把 `getpath.cmd` 和 `gp.cmd` 複製到任何已在 `PATH` 中的資料夾。

## 用法

```bat
getpath .
getpath "會議紀錄 12 月.md"
getpath -n README.md
getpath -- "--help"
getpath --help
gp README.md
```

| 選項 | 說明 |
| --- | --- |
| `-n`、`--no-copy`、`/n`、`/no-copy` | 僅印出路徑，不操作剪貼簿。 |
| `--` | 將下一個引數視為字面路徑 (適用於 `-n`、`--help` 之類的檔名)。 |
| `-h`、`--help`、`/?`、`/h`、`/help` | 顯示用法。(`/` 形式為 cmd 風格別名。) |

每次呼叫只接受一個已存在的路徑；選項可以放在路徑前後 (`--` 仍會結束選項解析)。選項名稱不區分大小寫 (`-N`、`--NO-COPY`、`/H` 皆有效)。包含 `*` 或 `?` 的引數會被拒絕：它們在 Windows 檔名中本就非法，且 `if exist` 會將其當作萬用字元處理。

### 結束碼

| 代碼 | 意義 |
| --- | --- |
| `0` | 已印出路徑 (或使用說明)。路徑有效但複製失敗時也回傳 `0`。 |
| `1` | 找不到路徑或無法解析。 |
| `2` | 未提供路徑、路徑為空字串或引數數量不符。 |

### 路徑解析

使用 `pushd`/`%CD%` 進行正規化，可解析 `.` 和 `..`，並保留輸入的邏輯路徑。Junction 和符號連結**不會**被解析——印出的路徑保留連結名稱。

### cmd.exe 注意事項

- cmd.exe 本身會展開 `%`：名為 `100%.txt` 的檔案必須寫成 `getpath "100%%.txt"`——所有批次工具都遵循同樣的規則。
- 如果從自己的 `.bat`/`.cmd` 程式呼叫 `getpath`，建議直接呼叫而非透過 `call`，因為 `call` 會多做一輪 `%` 展開——而且 `call getpath.cmd /?` 顯示的是 `call` 自己的說明而非 getpath 的。
- 批次檔依系統 ANSI 字碼頁解析 (例如簡體中文 Windows 為 GBK/字碼頁 936，正體中文 Windows 為 BIG5/字碼頁 950)。互動式使用可正常處理 Unicode 檔名；只有在批次檔中內嵌非 ASCII 檔名時，才需要以該字碼頁儲存。

### 剪貼簿

複製使用 `clip.exe` (Windows 內建)：`cmd /u` 以 UTF-16LE 將路徑寫入其 stdin，因此 Unicode 檔名可以正確貼上。若 `clip.exe` 不可用，路徑仍會印出，警告寫入 stderr，結束碼保持 `0`。

## 授權

MIT——見 [LICENSE](LICENSE)。本儲存庫是 [getpath](https://github.com/doggy8088/getpath) 的衍生作品；原始概念與實作 © 2026 Will 保哥。
