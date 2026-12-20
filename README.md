# 英雄无敌 III · 死亡阴影 | VCMI 中文版

[下载 Windows x64 单文件版](https://github.com/zdfb/Heroes3_VCMI/releases/latest/download/Heroes3-VCMI-CN.exe) · [查看发行版与 SHA-256](https://github.com/zdfb/Heroes3_VCMI/releases)

基于 VCMI 1.7.5。发行包内含中文数据、158 张地图、教程、背景音乐和 Noto Sans SC 字体，无需安装原版程序或 HD Mod。

## 开始游戏

1. 在 Windows 10 或 11 x64 上下载 **Heroes3-VCMI-CN.exe**（约 423 MiB）。Code 菜单中的 Download ZIP 只有源码。
2. 关闭已打开的 VCMI，双击 EXE。首次会自动解压，请预留 1 GB 空间。下次双击同一个文件即可直接启动。
3. 选择 **新游戏 → 单人游戏**，选中地图并点击 **开始**。推荐先试小地图「傲气冲天」。

需要 .NET Framework 4.8。程序未签名，可用 PowerShell 的 Get-FileHash 核对发行页所附 SHA256SUMS.txt。

## 画面、存档与卸载

- 游戏目录位于 `%LOCALAPPDATA%\Heroes3_VCMI\<版本标识>`。要调整画面，运行其中的 VCMI_launcher.exe。
- 每个新版本首次启动会备份已有设置，切换中文界面和数据语言，跳过片头，保留已有分辨率。新配置按主屏分辨率启动，2560 × 1440 及以上默认使用 200% 缩放。
- 在系统「文档」下打开 `My Games\vcmi`。Saves 存放进度，config 存放配置，logs 存放故障日志。它们与当前用户的其他 VCMI 安装共享。原版和 HD Mod 的旧存档可能不兼容。
- 出现乱码时请确认界面和数据语言都为中文。解压不完整时请关闭游戏，重命名对应版本目录，再双击发行包。
- 卸载时删除 EXE 和对应解压目录即可。建议保留存档。

## 从源码构建

在 Windows x64 上准备 .NET Framework 4.8 和 PowerShell，创建 dist 文件夹并放入四个文件。

- [VCMI 1.7.5](https://github.com/vcmi/vcmi/releases/tag/1.7.5) 的 VCMI-Windows.zip 和 VCMI-Sources.tar.gz。
- [Google Fonts](https://github.com/google/fonts/tree/main/ofl/notosanssc) 的 NotoSansSC[wght].ttf（重命名为 NotoSansSC.ttf）和 OFL.txt。

在仓库根目录运行以下命令，路径改为有使用权的中文游戏目录。

```powershell
.\build.ps1 -GameDir 'D:\Games\Heroes3'
```

脚本校验依赖哈希，打包 Data 下指定的八个资源文件、Maps 的 h3m 和 tut、MP3 的 mp3。请检查自定义地图和音乐的授权。输出文件和构建临时目录保存在 dist 中。运行 EXE 时可附加 `--verify` 仅检查解压和关键文件，成功返回 0。

## 许可

启动器和构建脚本采用 [MIT](LICENSE) 许可。VCMI 对应源码随发行版提供，游戏资源单独授权。详见[组件及许可](NOTICE.md)。
