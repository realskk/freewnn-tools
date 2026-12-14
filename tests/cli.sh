#!/bin/sh
# SPDX-License-Identifier: GPL-2.0-or-later
# Copyright (C) 2026 realskk
# サーバへ接続せず、全コマンドのヘルプと引数不足時の終了を確認する。
set -eu
build=${1:-build}
for name in wnn-dic-search wnn-dic-add wnn-dic-delete wnn-dic-save; do
    "$build/$name" -h >/dev/null
    status=0
    "$build/$name" -Z >/dev/null 2>&1 || status=$?
    if [ "$status" -ne 2 ]; then
        printf '%s\n' "$name: unexpected invalid-option status $status" >&2
        exit 1
    fi
done
for name in wnn-dic-search wnn-dic-add wnn-dic-delete; do
    status=0
    "$build/$name" >/dev/null 2>&1 || status=$?
    if [ "$status" -ne 2 ]; then
        printf '%s\n' "$name: unexpected missing-argument status $status" >&2
        exit 1
    fi
done
printf '%s\n' 'CLI checks passed (no jserver connection).'
