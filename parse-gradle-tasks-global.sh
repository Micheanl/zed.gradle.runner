#!/bin/bash
# Gradle 任务解析器 - 生成全局 Zed 任务配置
# 用法: ./parse-gradle-tasks-global.sh [project-dir]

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

PROJECT_NAME=$(basename "$PWD")
PROJECT_PATH="$PWD"
GLOBAL_CONFIG="$HOME/.config/zed/tasks.json"
TEMP_FILE="/tmp/gradle-tasks-$$.json"

# 获取所有任务
echo "正在解析 $PROJECT_NAME 的 Gradle 任务..." >&2
TASKS_OUTPUT=$($GRADLE_CMD tasks --all --console=plain 2>/dev/null)

# 生成新任务的 JSON
echo "[" > "$TEMP_FILE"
first=true

while IFS= read -r line; do
    if [[ $line =~ ^([a-zA-Z0-9_:]+)\ -\ (.+)$ ]]; then
        task_name="${BASH_REMATCH[1]}"
        task_desc="${BASH_REMATCH[2]}"

        # 跳过帮助任务
        if [[ $task_name == "tasks" || $task_name == "help" || $task_name == "properties" ]]; then
            continue
        fi

        if [ "$first" = false ]; then
            echo "," >> "$TEMP_FILE"
        fi
        first=false

        cat >> "$TEMP_FILE" << EOF
  {
    "label": "[$PROJECT_NAME] $task_name",
    "command": "$GRADLE_CMD",
    "args": ["$task_name"],
    "cwd": "$PROJECT_PATH",
    "reveal": "always",
    "tags": ["gradle-task", "project-$PROJECT_NAME"]
  }
EOF
    fi
done <<< "$TASKS_OUTPUT"

echo "]" >> "$TEMP_FILE"

# 合并到全局配置
export TEMP_FILE PROJECT_NAME GLOBAL_CONFIG
python3 << 'PYTHON_SCRIPT'
import json
import sys
import os

temp_file = os.environ['TEMP_FILE']
global_config = os.environ['GLOBAL_CONFIG']
project_name = os.environ['PROJECT_NAME']

# 读取新任务
with open(temp_file) as f:
    new_tasks = json.load(f)

# 读取现有配置
if os.path.exists(global_config):
    with open(global_config) as f:
        data = json.load(f)
    existing_tasks = data.get('task_templates', [])

    # 过滤掉这个项目的旧任务
    filtered_tasks = [
        t for t in existing_tasks
        if f'project-{project_name}' not in t.get('tags', [])
    ]
else:
    filtered_tasks = []

# 合并
filtered_tasks.extend(new_tasks)

# 写入
result = {'task_templates': filtered_tasks}
with open(global_config, 'w') as f:
    json.dump(result, f, indent=2)

print(f"✓ 已添加 {project_name} 的 {len(new_tasks)} 个任务到全局配置", file=sys.stderr)
PYTHON_SCRIPT

rm -f "$TEMP_FILE"
