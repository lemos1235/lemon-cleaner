![Lemon](Resource/lemon_banner.png)

## 项目简介
基于[腾讯柠檬清理](https://github.com/Tencent/lemon-cleaner)裁剪的个人自用版：只保留清理相关功能，不联网、无后台常驻界面，构建和运行都不需要开发者证书。仅支持 Apple 芯片，macOS 12.0 及以上。

## 功能
1. 深度扫描清理：针对 Xcode、Sketch 等常见应用逐一定制扫描方案。
2. 大文件清理：查找占用超过 50M 的大文件。
3. 重复文件清理：比对重复内容，支持自定义扫描文件夹。
4. 相似照片清理：筛选相似照片，支持自定义扫描文件夹。
5. 浏览器隐私清理：支持 Safari/Chrome 等多款浏览器。
6. 磁盘空间分析：可视化查看空间占用。

## 构建
```
make build      # 构建 Release 版到 build 目录
make run        # 构建并启动 Debug 版
make install    # 构建并启动 Release 版，首次启动时安装到 /Applications
make dmg        # 构建 Release 版并打包成 build/Lemon-版本号.dmg
```
执行 `make` 查看全部命令。Pods 已随仓库提交，修改 `Podfile` 或增删 `localPod` 中的文件后需要重新执行 `make pods`。

首次启动 Release 版时会要求输入管理员密码，把自身安装到 `/Applications` 并注册守护进程 `LemonDaemon`（用于清理需要 root 权限的文件）。守护进程只接受安装时登记的那一份 App 的连接，因此重新编译后首次启动需要再次输入密码。安装后的 App 归 root 所有，防止其他程序改动；从别处（如 dmg 或 `build` 目录）启动时，会自动切换到 `/Applications` 里的那一份。Debug 版不会安装守护进程。

Release 版通过 mergeable libraries 把所有框架的代码并入主程序，内嵌的框架只提供资源。这样可以保留系统的 library validation，防止其他程序替换框架后冒充本 App 连接守护进程，因此不要给 Release 版加上 `disable-library-validation` 权限。

## 技术模块
- Lemon：主工程。
- LemonClener：垃圾扫描与清理。
- LemonDaemon：以 root 运行的守护进程。
- LemonBigOldFile：大文件清理。
- LemonDuplicateFile：重复文件清理。
- LemonPhotoClean：相似照片清理。
- LemonPrivacyClean：浏览器隐私清理。
- LemonSpaceAnalyse：磁盘空间分析。
- QMCoreFunction、QMUICommon、LemonFileManager：公共基础库。


## 贡献
### Issue
如果您发现新的Bug、想要新功能或提出建议，您可以在GitHub上Issue，请按照Issue模板中的准则进行操作。提交问题之前，请确保满足以下条件：

- 必须是错误或新功能。
- 已在问题中不存在类似的问题或解决方案。
- 创建新问题时，请提供详细说明。

### Pull Requests
欢迎大家贡献代码，代码团队将监控所有pull请求，我们将进行相应的代码检查和测试。请在完成PR之前确认以下几点：

- 请在修改代码后修改相应的文档和注释
- 请在新创建的文件中添加许可证和版权声明。
- 进行充分的测试。
- 请遵循相关的代码编写规范。


## License
Lemon Cleaner uses 2 different licenses :

- the files in the LemonDaemon module use a GPL v2 license
- all other files in the Lemon Monitor and Lemon Cleaner use a GPL v3 license, unless explicitly stated otherwise

The files in LemonDaemon module is licensed under the GNU General Public License, version 2 except for the third-party components as listed in the license text for LemonDaemon.

The files in modules Lemon Monitor and Lemon Cleaner are licensed under the GNU General Public License, version 3 except for the third-party components as listed in the license text for Lemon Monitor and Lemon Cleaner.


## 官网
[腾讯柠檬清理](https://lemon.qq.com)

