#!/bin/bash
# Zed Gradle Runner - 自动安装脚本
# 自动为当前目录的 Gradle 项目配置 Zed 任务

set -e

echo "Zed Gradle Runner - Installation"
echo ""

# 检查是否在 Gradle 项目中
if [ ! -f "build.gradle" ] && [ ! -f "build.gradle.kts" ] && [ ! -f "settings.gradle" ] && [ ! -f "settings.gradle.kts" ]; then
    echo "Error: 当前目录不是 Gradle 项目"
    echo "请在包含 build.gradle 或 build.gradle.kts 的目录中运行此脚本"
    exit 1
fi

PROJECT_NAME=$(basename "$PWD")
echo "检测到 Gradle 项目: $PROJECT_NAME"
echo ""

# 检测 Gradle
if [ -f ./gradlew ]; then
    GRADLE_CMD="./gradlew"
    echo "✓ 使用 Gradle Wrapper"
elif command -v gradle &> /dev/null; then
    GRADLE_CMD="gradle"
    echo "✓ 使用系统 Gradle"
else
    echo "Error: 找不到 Gradle"
    exit 1
fi

echo ""
echo "Parsing解析项目任务..."
TASKS_OUTPUT=$($GRADLE_CMD tasks --all --console=plain 2>/dev/null)

# 统计任务数量
TASK_COUNT=$(echo "$TASKS_OUTPUT" | grep -c " - " || true)
echo "✓ 发现 $TASK_COUNT 个任务"

echo ""
echo "Parsing生成 Zed 配置..."

# 生成全局配置
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
"$SCRIPT_DIR/parse-gradle-tasks-global.sh" > /dev/null 2>&1

echo "✓ 已添加到 Zed 全局配置"
echo ""
echo "   安装完成   "
echo ""
echo "使用方法："
echo "  1. 打开 Zed"
echo "  2. 打开此项目: $PWD"
echo "  3. 按 Ctrl+Alt+G"
echo "  4. 选择 [$PROJECT_NAME] 开头的任务"
echo ""
echo "常用任务："
echo "$TASKS_OUTPUT" | grep " - " | head -10 | sed 's/^/  /'
