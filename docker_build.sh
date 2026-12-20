#!/usr/bin/env bash
# --------------------------------------------------------------
# 构建并导出 photo-id-maker Docker 镜像
# 用法: ./docker_build.sh [版本号]
#   例: ./docker_build.sh 1.0.0
#       不指定版本时使用 package.json 中的 version + git commit
# --------------------------------------------------------------
set -euo pipefail

IMAGE_NAME="photo-id-maker"
IMAGE_TAG="${1:-}"
OUTPUT_DIR="$(cd "$(dirname "$0")" && pwd)"

# ---------- 确定版本号 ----------
if [[ -z "${IMAGE_TAG}" ]]; then
    # 尝试从 package.json 读取
    if command -v node >/dev/null 2>&1 && [[ -f package.json ]]; then
        PKG_VERSION="$(node -p "require('./package.json').version" 2>/dev/null || echo "0.0.0")"
    else
        PKG_VERSION="0.0.0"
    fi
    # 附加 git commit 短 hash（若可用）
    if command -v git >/dev/null 2>&1 && git rev-parse --short HEAD >/dev/null 2>&1; then
        GIT_SHORT="$(git rev-parse --short HEAD)"
        IMAGE_TAG="${PKG_VERSION}-${GIT_SHORT}"
    else
        IMAGE_TAG="${PKG_VERSION}"
    fi
fi

FULL_IMAGE="${IMAGE_NAME}:${IMAGE_TAG}"
LATEST_IMAGE="${IMAGE_NAME}:latest"
TAR_FILE="${OUTPUT_DIR}/${IMAGE_NAME}_${IMAGE_TAG}.tar"

echo "============================================"
echo "  镜像名 : ${FULL_IMAGE}"
echo "  输出文件 : ${TAR_FILE}"
echo "============================================"

# ---------- 构建 ----------
echo ""
echo "[1/3] 构建 Docker 镜像 ..."
docker build -t "${FULL_IMAGE}" -t "${LATEST_IMAGE}" .

# ---------- 导出 ----------
echo ""
echo "[2/3] 导出镜像为 tar ..."
docker save -o "${TAR_FILE}" "${FULL_IMAGE}" "${LATEST_IMAGE}"

# ---------- 信息 ----------
echo ""
echo "[3/3] 完成"
echo ""
echo "--- 部署步骤 ---"
echo "  1. 拷贝以下两个文件到服务器 /data/id_maker/ :"
echo "       ${IMAGE_NAME}_${IMAGE_TAG}.tar"
echo "       compose.yaml"
echo ""
echo "  2. 在服务器上执行:"
echo "       cd /data/id_maker"
echo "       docker load -i ${IMAGE_NAME}_${IMAGE_TAG}.tar"
echo "       docker compose up -d"
echo ""
echo "  3. 查看日志:"
echo "       docker compose logs -f"
echo ""
ls -lh "${TAR_FILE}"
