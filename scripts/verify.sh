#!/usr/bin/env bash
set -euo pipefail

echo "=== [verify.sh] 开始执行构建前质检 ==="

# 质检 1：确保根目录存在 Dockerfile
if [ ! -f Dockerfile ]; then
  echo "❌ 错误：仓库根目录缺少 Dockerfile"
  exit 1
fi

# 质检 2：禁止使用不固定版本的 FROM alpine:latest
if grep -qE '^FROM[[:space:]]+.*:latest' Dockerfile; then
  echo "❌ 错误：生产 Dockerfile 禁止使用 :latest 基础镜像！"
  exit 1
fi

# 计算构建时间与 7 位短 Commit SHA
BUILD_TIME=$(date -u +"%Y-%m-%dT%H:%M:%SZ")
SHORT_SHA=$(git rev-parse --short=7 HEAD)

echo "✅ Dockerfile 质检通过！"
echo "   BUILD_TIME = $BUILD_TIME"
echo "   SHORT_SHA  = $SHORT_SHA"

# 如果在 GitHub Actions 环境中运行，把结果写入 $GITHUB_OUTPUT 传给后续步骤和下游 Job
if [ -n "${GITHUB_OUTPUT:-}" ]; then
  echo "build_time=$BUILD_TIME" >> "$GITHUB_OUTPUT"
  echo "short_sha=$SHORT_SHA" >> "$GITHUB_OUTPUT"
fi
