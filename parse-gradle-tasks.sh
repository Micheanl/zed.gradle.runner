#!/bin/bash
# Gradle 任务解析器 - 自动发现项目中所有可用的 Gradle 任务
# 用法: ./parse-gradle-tasks.sh [project-dir]

set -e

PROJECT_DIR="${1:-.}"
cd "$PROJECT_DIR"

# 检测 Gradle 命令
if [ -f ./gradlew ]; then
    GRADLE_CMD="./gradlew"
elif command -v gradle &> /dev/null; then
    GRADLE_CMD="gradle"
else
    echo "错误: 找不到 Gradle" >&2
    exit 1
fi

# 获取所有任务
echo "正在解析 Gradle 任务..." >&2
TASKS_OUTPUT=$($GRADLE_CMD tasks --all --console=plain 2>/dev/null)

# 解析任务并生成 Zed tasks.json
echo "["

first=true
while IFS= read -r line; do
    # 匹配任务行格式: "taskName - description"
    if [[ $line =~ ^([a-zA-Z0-9_:]+)\ -\ (.+)$ ]]; then
        task_name="${BASH_REMATCH[1]}"
        task_desc="${BASH_REMATCH[2]}"

        # 跳过帮助任务
        if [[ $task_name == "tasks" || $task_name == "help" || $task_name == "properties" ]]; then
            continue
        fi

        # 输出 JSON
        if [ "$first" = false ]; then
            echo ","
        fi
        first=false

        cat << EOF
  {
    "label": "Gradle: $task_name",
    "command": "$GRADLE_CMD",
    "args": ["$task_name"],
    "reveal": "always",
    "tags": ["gradle-task"]
  }
EOF
    fi
done <<< "$TASKS_OUTPUT"

echo "]"
