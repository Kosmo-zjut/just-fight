#!/usr/bin/env python3
"""创建 TensorArt 生成任务
用法:
  python create_task.py <toolName> '<inputs_json>'
  python create_task.py <toolName> --file <inputs_json_file>
输出: JSON {"taskId": "...", "status": "..."}
"""
import json
import os
import sys
sys.path.insert(0, os.path.dirname(__file__))
from _api import api_post

if len(sys.argv) < 3:
    print("用法: python create_task.py <toolName> '<inputs_json>'", file=sys.stderr)
    print("  或: python create_task.py <toolName> --file <json_file>", file=sys.stderr)
    sys.exit(1)

tool_name = sys.argv[1]

if sys.argv[2] == "--file":
    if len(sys.argv) < 4:
        print("错误: --file 需要指定 JSON 文件路径", file=sys.stderr)
        sys.exit(1)
    with open(sys.argv[3], "r", encoding="utf-8-sig") as f:
        inputs = json.load(f)
else:
    inputs = json.loads(sys.argv[2])

resp = api_post("task", {"toolName": tool_name, "inputs": inputs})
if resp.get("code") != "0":
    print(f"创建任务失败: {json.dumps(resp, ensure_ascii=False)}", file=sys.stderr)
    sys.exit(1)
task = resp["data"]["task"]
result = {"taskId": task["id"], "status": task["status"]}
print(json.dumps(result, ensure_ascii=False))
