#!/bin/bash
#
# Copyright (C) 2026 The AviumUI Project
# SPDX-License-Identifier: Apache-2.0
#

apply_ishtar_patch_series() {
    local project="$1"
    local series_dir="$2"
    local patch subject

    for patch in "${series_dir}"/*.patch; do
        [ -f "${patch}" ] || continue

        subject="$(sed -n 's/^Subject: \[PATCH[^]]*\] //p' "${patch}")"
        if [ -z "${subject}" ]; then
            echo "ishtar: Unable to read subject from ${patch}" >&2
            return 1
        fi

        if [ "$(git -C "${project}" log -1 --format='%s' --fixed-strings \
                --grep="${subject}")" = "${subject}" ]; then
            echo "ishtar: Skipping already applied patch: ${subject}"
            continue
        fi

        echo "ishtar: Applying patch: ${subject}"
        if ! git -C "${project}" am --3way "${patch}"; then
            git -C "${project}" am --abort >/dev/null 2>&1 || true
            echo "ishtar: Failed to apply ${patch}" >&2
            return 1
        fi
    done
}

apply_ishtar_source_patches() {
    local top patch_path

    top="${ANDROID_BUILD_TOP:-$(gettop)}"
    patch_path="${top}/patches"

    apply_ishtar_patch_series \
        "${top}/frameworks/base" \
        "${patch_path}/frameworks_base" || return 1
    apply_ishtar_patch_series \
        "${top}/frameworks/av" \
        "${patch_path}/frameworks_av" || return 1
    apply_ishtar_patch_series \
        "${top}/packages/apps/Aperture" \
        "${patch_path}/packages_apps_Aperture" || return 1
}

apply_ishtar_source_patches || return 1
