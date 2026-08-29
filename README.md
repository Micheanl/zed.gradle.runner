# Zed Gradle Runner

自动解析 Gradle 项目任务并集成到 Zed 编辑器。

## 安装

```bash
git clone https://github.com/Micheanl/zed.gradle.runner.git ~/zed-gradle-runner
```

## 使用

在你的 Gradle 项目根目录运行：

```bash
cd /path/to/your/gradle/project
~/zed-gradle-runner/install.sh
```

脚本会自动：
- 检测项目中的所有 Gradle 任务
- 配置到 Zed
- 显示使用说明

然后在 Zed 中按 `Ctrl+Alt+G` 选择任务运行。

## 功能

- 自动发现所有 Gradle 任务（包括插件任务）
- 支持 Gradle Wrapper 和系统 Gradle
- 任务带项目名前缀（支持多项目）
- 任务保存在全局配置，不污染项目文件夹

## 示例

```bash
cd ~/my-spring-boot-app
~/zed-gradle-runner/install.sh
```

输出：
```
发现 45 个任务
已添加到 Zed 全局配置

使用方法：
  1. 打开 Zed
  2. 按 Ctrl+Alt+G
  3. 选择 [my-spring-boot-app] 开头的任务
```

## 要求

- Gradle 7.0+
- Python 3
- Zed 编辑器

## 许可证

MIT
