#!/bin/zsh
set -euo pipefail

project_path_confuse="$(cd "$(dirname "$0")" && pwd)"
cd "$project_path_confuse"

template_source_path_confuse="${CONFUSE_SWIFT_TEMPLATE_PATH:-$project_path_confuse/../Swift_One_Work/base_one}"
template_destination_path_confuse="$project_path_confuse/Sources/ConfuseDesktop_confuse/Resources/SwiftTemplate_confuse"
if [[ -d "$template_source_path_confuse/base_one" && -d "$template_source_path_confuse/base_one.xcodeproj" ]]; then
    if ! diff -qr \
        -x '.DS_Store' \
        -x '.git' \
        -x 'Pods' \
        -x 'xcuserdata' \
        "$template_source_path_confuse" "$template_destination_path_confuse" >/dev/null 2>&1; then
        template_backup_root_confuse="$project_path_confuse/.build/template-backups"
        mkdir -p "$template_backup_root_confuse"
        template_stage_root_confuse="$(mktemp -d "$project_path_confuse/.build/template-stage.XXXXXX")"
        template_stage_path_confuse="$template_stage_root_confuse/SwiftTemplate_confuse"
        template_backup_path_confuse="$template_backup_root_confuse/SwiftTemplate_confuse-$(date '+%Y%m%d-%H%M%S')-$RANDOM"
        mkdir -p "$template_stage_path_confuse"
        rsync -a \
            --exclude '.DS_Store' \
            --exclude '.git' \
            --exclude 'Pods' \
            --exclude 'xcuserdata' \
            "$template_source_path_confuse/" "$template_stage_path_confuse/"
        mv "$template_destination_path_confuse" "$template_backup_path_confuse"
        mv "$template_stage_path_confuse" "$template_destination_path_confuse"
        rmdir "$template_stage_root_confuse"
        echo "已同步 Swift 初始化模板：$template_source_path_confuse"
        echo "旧模板备份：$template_backup_path_confuse"
    fi
fi

swift build -c release
bin_path_confuse="$(swift build -c release --show-bin-path)"
executable_path_confuse="${bin_path_confuse}/ConfuseDesktop_confuse"
resource_bundle_path_confuse="$bin_path_confuse/ConfuseDesktop_confuse_ConfuseDesktop_confuse.bundle"
application_path_confuse="$project_path_confuse/dist/Confuse.app"
mapping_directory_confuse="$project_path_confuse/dist/JSON"
profile_directory_confuse="$project_path_confuse/dist/PROFILE"
package_directory_confuse="$project_path_confuse/dist/PACKAGE"
monitoring_directory_confuse="$project_path_confuse/dist/AppMonitorData"

if [[ ! -x "$executable_path_confuse" ]]; then
    echo "未生成 Release 可执行文件。"
    exit 1
fi
if [[ ! -d "$resource_bundle_path_confuse" ]]; then
    echo "未生成资源包。"
    exit 1
fi

# 在替换应用前，确认各业务使用的脚本都已打进资源包。
required_scripts_confuse=(
    confuse_engine.py
    agreement_automation_confuse.py
    material_automation_confuse.py
    material_native_host_confuse.py
    codemagic_automation_confuse.py
    backend_configuration_confuse.py
)
for script_confuse in "${required_scripts_confuse[@]}"; do
    script_found_confuse=false
    for resource_root_confuse in "$resource_bundle_path_confuse/Contents/Resources" "$resource_bundle_path_confuse"; do
        if [[ -f "$resource_root_confuse/Resources/$script_confuse" && -r "$resource_root_confuse/Resources/$script_confuse" ]] ||
           [[ -f "$resource_root_confuse/$script_confuse" && -r "$resource_root_confuse/$script_confuse" ]]; then
            script_found_confuse=true
            break
        fi
    done
    if [[ "$script_found_confuse" != true ]]; then
        echo "资源包缺少可读取的脚本 $script_confuse，已停止打包。"
        exit 1
    fi
done

rm -rf "$application_path_confuse"
mkdir -p "$application_path_confuse/Contents/MacOS" "$application_path_confuse/Contents/Resources"
mkdir -p "$mapping_directory_confuse"
mkdir -p "$profile_directory_confuse"
mkdir -p \
    "$package_directory_confuse/Swift/Video 2.0" \
    "$package_directory_confuse/Swift/Social 2.0" \
    "$package_directory_confuse/Swift/Social 4.0" \
    "$package_directory_confuse/Flutter/Video 2.0" \
    "$package_directory_confuse/Flutter/Social 2.0" \
    "$package_directory_confuse/Flutter/Social 4.0"
mkdir -p "$monitoring_directory_confuse/keys" "$monitoring_directory_confuse/logs" "$monitoring_directory_confuse/backups"
chmod 700 "$profile_directory_confuse"
chmod 700 "$monitoring_directory_confuse" "$monitoring_directory_confuse/keys" "$monitoring_directory_confuse/logs" "$monitoring_directory_confuse/backups"
cp "$executable_path_confuse" "$application_path_confuse/Contents/MacOS/ConfuseDesktop_confuse"
cp -R "$resource_bundle_path_confuse" "$application_path_confuse/Contents/Resources/"
cp "$project_path_confuse/Sources/ConfuseDesktop_confuse/Resources/Confuse_confuse.icns" "$application_path_confuse/Contents/Resources/Confuse_confuse.icns"
cp "$project_path_confuse/Info_confuse.plist" "$application_path_confuse/Contents/Info.plist"

/usr/libexec/PlistBuddy -c "Set :CFBundleShortVersionString 1.0.0" "$application_path_confuse/Contents/Info.plist"
/usr/libexec/PlistBuddy -c "Add :CFBundleVersion string 1" "$application_path_confuse/Contents/Info.plist" 2>/dev/null || \
    /usr/libexec/PlistBuddy -c "Set :CFBundleVersion 1" "$application_path_confuse/Contents/Info.plist"
codesign --force --deep --sign - "$application_path_confuse"

echo "已生成应用：$application_path_confuse"
echo "已准备映射目录：$mapping_directory_confuse"
echo "已准备 Profile 目录：$profile_directory_confuse"
echo "已准备合包代码目录：$package_directory_confuse"
echo "已准备监控目录：$monitoring_directory_confuse"
