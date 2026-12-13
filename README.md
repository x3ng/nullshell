# nullshell

Quickshell 的辅助工具与 QML 界面配置。helper 只补充原生能力缺口，不替代或接管 Quickshell。
界面以按需出现的 command panel 为中心，不提供常驻任务栏。

基于 Quickshell / Qt Quick，当前支持 Hyprland。Nix 是可选的打包和部署入口。

## 日常使用

Nix 默认包包含 nullshell 命令、运行依赖和同版本的 QML。启动和 IPC 都使用包内
资源，用户目录里的同名 Quickshell 配置不会覆盖它。无需移动旧配置。安装不会改写
用户文件或启动进程。切换版本前先退出旧图形会话，避免不同版本的实例同时运行。

按[部署指南](docs/DEPLOYMENT.md)配置会话启动。桌面、锁屏和认证代理分别使用
`nullshell desktop`、`nullshell locker` 和 `nullshell polkit`。快捷键通过
`nullshell ipc call launcher toggle` 调用启动器。不要重复启动已有的桌面。

开发目录放在配置搜索路径之外。使用 `./bin/nullshell preview-panel` 等独立预览
测试改动。更新部署版本后，在新会话中使用已验证的快照。
`packages.runtime` 仍可单独提供命令与依赖，`packages.greeter` 独立部署。
偏好和运行状态保留在用户 XDG 目录。

## 桌面设置

在命令面板搜索 **Appearance settings**、**Display settings** 或 **Idle and lock settings**：

- [外观](docs/APPEARANCE.md)：深浅色和日出日落，默认可离线按时区估算。
- [显示器](docs/DISPLAYS.md)：排列、模式、缩放与镜像。需要显式启用 Hyprland 加载入口；确认过的布局由 Hyprland 独立恢复。
- [空闲计时](docs/CONFIGURATION.md)：调暗、锁屏、息屏以及暂停计时；不改变合盖或系统挂起策略。

## 开发

先读 [架构规范](docs/SPEC.md)，再从 [开发与预览](docs/DEVELOPMENT.md) 进入。
构建和打包见 [BUILDING.md](docs/BUILDING.md)。

采用 [MIT 许可证](LICENSE)。引入第三方代码前核实对应版本和文件的许可。
