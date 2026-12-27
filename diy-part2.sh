#!/bin/bash
#
# Copyright (c) 2019-2020 P3TERX <https://p3terx.com>
#
# This is free software, licensed under the MIT License.
# See /LICENSE for more information.
#
# https://github.com/P3TERX/Actions-OpenWrt
# File name: diy-part2.sh
# Description: OpenWrt DIY script part 2 (After Update feeds)
#

# Modify default IP
#sed -i 's/192.168.1.1/192.168.50.5/g' package/base-files/files/bin/config_generate

# ---------------------------------------------------------------------------
# 兜底：确认 mmdvm-op.patch 的改动在 feeds install 之后依然生效
# 正常情况下 feeds/mmdvm 通过软链接进入 package/feeds/mmdvm，
# 补丁在 “Apply mmdvm-op patch” 步骤已打好，这里会自动跳过；
# 若使用拷贝模式安装 feeds，则对 package/feeds/mmdvm 再打一次补丁。
# ---------------------------------------------------------------------------
PATCH_FILE="$GITHUB_WORKSPACE/mmdvm-op.patch"
if [ -f "$PATCH_FILE" ] && [ -d package/feeds/mmdvm ]; then
	if grep -q 'findCallsignByUID' package/feeds/mmdvm/libmmdvm/src/DMRId.cpp 2>/dev/null; then
		echo "==> package/feeds/mmdvm 已包含 mmdvm-op.patch 的改动，跳过"
	else
		echo "==> 拷贝模式安装，向 package/feeds/mmdvm 补打 mmdvm-op.patch"
		sed -i 's/\r$//' "$PATCH_FILE"
		patch -p1 --forward --batch -d package/feeds/mmdvm < "$PATCH_FILE"
		grep -q 'findCallsignByUID' package/feeds/mmdvm/libmmdvm/src/DMRId.cpp \
			|| { echo "::error::package/feeds/mmdvm 补丁应用失败"; exit 1; }
	fi
fi
