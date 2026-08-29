# Zed Gradle 任务运行器

Zed 的 Gradle 任务配置，提供类似 IntelliJ IDEA 的任务运行体验。

## 使用

### 快速启动

按 `Ctrl+Alt+G` 打开任务列表，选择要运行的 Gradle 任务。

或者：
1. `Ctrl+Shift+P` 打开命令面板
2. 输入 "task spawn"
3. 选择 Gradle 任务

### 可用任务

**构建**
- Gradle: build
- Gradle: clean
- Gradle: clean build
- Gradle: assemble

**测试**
- Gradle: test
- Gradle: check

**运行**
- Gradle: run
- Gradle: bootRun (Spring Boot)

**信息**
- Gradle: tasks
- Gradle: dependencies

## 工作原理

配置文件 `~/.config/zed/tasks.json` 定义了任务模板。每个任务：
- 自动检测 Gradle Wrapper (`./gradlew`)
- 如果没有 wrapper，使用系统 `gradle`
- 在项目根目录执行

## 添加自定义任务

编辑 `~/.config/zed/tasks.json`：

```json
{
  "label": "Gradle: yourTask",
  "command": "sh",
  "args": ["-c", "if [ -f ./gradlew ]; then ./gradlew yourTask; else gradle yourTask; fi"],
  "reveal": "always",
  "hide": "never"
}
```

## 项目级配置

在项目根目录创建 `.zed/tasks.json`：

```json
{
  "task_templates": [
    {
      "label": "Custom Build",
      "command": "./gradlew",
      "args": ["customTask", "--some-flag"],
      "reveal": "always"
    }
  ]
}
```

项目级任务会合并到全局任务列表中。

## 要求

- Gradle 7.0+ 或 Gradle Wrapper
- Java 17+ (现代 Gradle 版本需要)

## 故障排除

**任务列表为空**

检查是否在 Gradle 项目根目录（包含 `build.gradle` 或 `build.gradle.kts` 的目录）。

**Gradle 命令找不到**

```bash
# 检查 Gradle
gradle --version

# 或使用 wrapper
./gradlew --version

# 给 wrapper 添加执行权限
chmod +x gradlew
```

**Java 版本不兼容**

```bash
java -version
# 如果版本低，设置 JAVA_HOME
export JAVA_HOME=/usr/lib/jvm/java-17-openjdk
```

## 配置文件位置

- 全局任务: `~/.config/zed/tasks.json`
- 快捷键: `~/.config/zed/keymap.json`
- 项目任务: `<project>/.zed/tasks.json`
