#!/usr/bin/env python3
"""
============================================================
review_diff.py — 论文修改痕迹查看工具
============================================================
用途：导师直接修改 .qmd 文件后，学生可以用此脚本查看修改痕迹。
      生成一个 HTML 文件，绿色 = 新增内容，红色 = 删除内容。

工作方式：
  1. 比较当前版本与 Git 中的某个历史版本
  2. 对每个 .qmd 文件生成逐字差异
  3. 输出到一个 HTML 报告，在浏览器中即可查看

使用方法：
  # 查看和上一个 commit 的差异
  python review_diff.py

  # 查看和指定 commit 的差异
  python review_diff.py --ref HEAD~2

  # 查看和 main 分支的差异
  python review_diff.py --ref main

  # 对比两个 .qmd 文件（不依赖 Git）
  python review_diff.py --old old_version.qmd --new new_version.qmd

依赖：Python 3.7+（标准库，无需额外安装包）
============================================================
"""

import argparse
import difflib
import html
import os
import subprocess
import sys
from datetime import datetime
from pathlib import Path


def run_git(cmd):
    """运行 Git 命令并返回输出。"""
    try:
        result = subprocess.run(
            cmd, capture_output=True, text=True, check=True, cwd=SCRIPT_DIR
        )
        return result.stdout
    except subprocess.CalledProcessError as e:
        print(f"Git 命令失败: {' '.join(cmd)}")
        print(f"错误: {e.stderr}")
        return None
    except FileNotFoundError:
        print("错误: 未找到 Git，请确保已安装 Git。")
        print("或者使用 --old 和 --new 参数直接对比两个文件。")
        sys.exit(1)


def get_git_diff(revision="HEAD~1"):
    """获取与指定版本之间的差异。"""
    cmd = ["git", "diff", revision, "--", "*.qmd"]
    return run_git(cmd)


def parse_git_diff(diff_text):
    """将 Git diff 解析为按文件分组的块。"""
    if not diff_text:
        return {}

    files = {}
    current_file = None
    current_lines = []

    for line in diff_text.split("\n"):
        if line.startswith("diff --git"):
            # 保存前一个文件
            if current_file and current_lines:
                files[current_file] = current_lines
            # 提取文件名
            parts = line.split(" b/")
            if len(parts) > 1:
                current_file = parts[1].strip()
            else:
                current_file = None
            current_lines = [line]
        else:
            if current_file is not None:
                current_lines.append(line)

    # 保存最后一个文件
    if current_file and current_lines:
        files[current_file] = current_lines

    return files


def create_unified_diff(old_lines, new_lines, file_name):
    """创建统一格式的 diff 文本。"""
    return list(
        difflib.unified_diff(
            old_lines,
            new_lines,
            fromfile=file_name,
            tofile=file_name,
            lineterm="",
        )
    )


def diff_qmd_files(file_path, ref_content=None, new_content=None):
    """
    对单个 .qmd 文件创建 HTML diff。
    如果提供了 ref_content，则使用它作为旧版本。
    """
    if ref_content is not None and new_content is not None:
        old_text = ref_content
        new_text = new_content
    else:
        return None

    old_lines = old_text.splitlines(keepends=True)
    new_lines = new_text.splitlines(keepends=True)

    diff = difflib.HtmlDiff(tabsize=2, wrapcolumn=100)
    html_diff = diff.make_table(
        old_lines,
        new_lines,
        fromdesc="修改前",
        todesc="修改后",
        context=True,
        numlines=3,
    )

    return html_diff


def read_file_content(file_path):
    """读取文件内容。"""
    try:
        with open(file_path, "r", encoding="utf-8") as f:
            return f.read()
    except FileNotFoundError:
        return None
    except Exception as e:
        print(f"  读取 {file_path} 失败: {e}")
        return None


def get_git_file_content(file_path, revision):
    """从 Git 历史中获取文件内容。"""
    cmd = ["git", "show", f"{revision}:{file_path}"]
    return run_git(cmd)


def generate_html_report(files_diff):
    """生成完整的 HTML 报告。"""
    now = datetime.now().strftime("%Y-%m-%d %H:%M")

    # 收集所有有差异的文件
    diff_blocks = []
    for file_name in sorted(files_diff.keys()):
        if files_diff[file_name] is not None:
            diff_blocks.append((file_name, files_diff[file_name]))

    if not diff_blocks:
        return """
        <!DOCTYPE html>
        <html lang="zh-CN">
        <head><meta charset="utf-8"><title>修改痕迹 - 无差异</title></head>
        <body style="font-family: sans-serif; padding: 2em;">
            <h1>📝 修改痕迹报告</h1>
            <p>没有检测到任何差异。</p>
        </body>
        </html>
        """

    # 构建每个文件的 diff 块
    file_sections = []
    for file_name, diff_table in diff_blocks:
        file_sections.append(
            f"""
        <div class="file-section">
            <h2 class="file-name" onclick="toggleFile(this)">📄 {html.escape(file_name)}</h2>
            <div class="diff-content">
                {diff_table}
            </div>
        </div>
        """
        )

    files_html = "\n".join(file_sections)

    html_report = f"""<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>论文修改痕迹报告</title>
    <style>
        * {{ margin: 0; padding: 0; box-sizing: border-box; }}
        body {{
            font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, sans-serif;
            background: #f5f5f5;
            color: #333;
            padding: 20px;
            max-width: 1200px;
            margin: 0 auto;
        }}
        .header {{
            background: #fff;
            border-radius: 12px;
            padding: 24px 32px;
            margin-bottom: 20px;
            box-shadow: 0 1px 3px rgba(0,0,0,0.1);
        }}
        .header h1 {{ font-size: 24px; margin-bottom: 8px; }}
        .header p {{ color: #666; font-size: 14px; }}
        .legend {{
            display: flex;
            gap: 20px;
            margin-top: 12px;
            font-size: 13px;
        }}
        .legend-item {{ display: flex; align-items: center; gap: 6px; }}
        .legend-add {{
            display: inline-block; width: 16px; height: 16px;
            background: #e6ffec; border: 1px solid #34d058; border-radius: 3px;
        }}
        .legend-del {{
            display: inline-block; width: 16px; height: 16px;
            background: #ffeef0; border: 1px solid #d73a49; border-radius: 3px;
        }}
        .file-section {{
            background: #fff;
            border-radius: 12px;
            margin-bottom: 12px;
            box-shadow: 0 1px 3px rgba(0,0,0,0.1);
            overflow: hidden;
        }}
        .file-name {{
            font-size: 16px;
            padding: 14px 24px;
            cursor: pointer;
            user-select: none;
            background: #fafafa;
            border-bottom: 1px solid #eee;
            transition: background 0.2s;
        }}
        .file-name:hover {{ background: #f0f0f0; }}
        .diff-content {{
            padding: 16px 24px;
            display: none;
        }}
        .file-section.expanded .diff-content {{ display: block; }}
        /* 差异表格样式 */
        table.diff {{ 
            width: 100%;
            border-collapse: collapse;
            font-family: "SF Mono", "Fira Code", "Consolas", monospace;
            font-size: 13px;
            line-height: 1.6;
        }}
        table.diff td {{
            padding: 1px 8px;
            vertical-align: top;
        }}
        table.diff .diff_header {{
            background: #f6f8fa;
            color: #666;
            font-size: 11px;
            text-align: right;
            width: 40px;
            user-select: none;
        }}
        table.diff .diff_next {{
            display: none;
        }}
        table.diff .diff_add {{
            background: #e6ffec;
        }}
        table.diff .diff_chg {{
            background: #fff8c5;
        }}
        table.diff .diff_sub {{
            background: #ffeef0;
        }}
        .no-diff {{
            padding: 24px;
            text-align: center;
            color: #999;
        }}
        .summary {{
            background: #fff;
            border-radius: 12px;
            padding: 16px 24px;
            margin-bottom: 12px;
            box-shadow: 0 1px 3px rgba(0,0,0,0.1);
            display: flex;
            gap: 24px;
            font-size: 14px;
        }}
        .summary-item {{ display: flex; align-items: center; gap: 6px; }}
        .summary-num {{ font-weight: bold; font-size: 18px; }}
        .summary-num.add {{ color: #28a745; }}
        .summary-num.del {{ color: #d73a49; }}
    </style>
    <script>
        function toggleFile(header) {{
            var section = header.parentElement;
            section.classList.toggle("expanded");
        }}
        // 默认展开第一个文件
        window.onload = function() {{
            var sections = document.querySelectorAll(".file-section");
            if (sections.length > 0) {{
                sections[0].classList.add("expanded");
            }}
        }};
    </script>
</head>
<body>
    <div class="header">
        <h1>📝 论文修改痕迹报告</h1>
        <p>生成时间: {now} | 共 {len(diff_blocks)} 个文件被修改</p>
        <div class="legend">
            <span class="legend-item"><span class="legend-add"></span> 新增内容</span>
            <span class="legend-item"><span class="legend-del"></span> 删除内容</span>
            <span class="legend-item">💡 点击文件名展开/折叠</span>
        </div>
    </div>
    {files_html}
    <div class="header" style="text-align: center; color: #999; font-size: 13px;">
        提示：在 Positron 中也可以直接查看 Git 修改痕迹（Source Control 面板）
    </div>
</body>
</html>"""

    return html_report


def count_changes(diff_table_html):
    """统计增删行数（粗略）。"""
    add_count = diff_table_html.count('class="diff_add"')
    del_count = diff_table_html.count('class="diff_sub"')
    return add_count, del_count


def compare_git_revision(revision="HEAD~1"):
    """与 Git 历史版本对比。"""
    print(f"🔍 正在对比当前版本与 {revision} ...")

    # 获取所有 .qmd 文件的 Git diff
    diff_output = get_git_diff(revision)
    if diff_output is None:
        return None

    # 解析 diff
    parsed = parse_git_diff(diff_output)

    # 获取修改过的文件列表
    changed_files = []
    for line in diff_output.split("\n"):
        if line.startswith("diff --git a/"):
            parts = line.split(" b/")
            if len(parts) > 1:
                changed_files.append(parts[1].strip())

    # 如果没有变化
    if not changed_files:
        print("✅ 没有检测到任何修改。")
        return generate_html_report({})

    print(f"📋 发现 {len(changed_files)} 个文件被修改")

    # 对每个修改过的文件，获取新旧内容并生成 HTML diff
    files_diff = {}
    for file_path in changed_files:
        # 获取旧版本内容（来自 Git）
        print(f"  处理: {file_path}")
        old_content = get_git_file_content(file_path, revision)

        # 获取新版本内容（当前工作区）
        abs_path = Path(SCRIPT_DIR) / file_path
        new_content = read_file_content(str(abs_path))

        if old_content is not None and new_content is not None:
            diff_html = diff_qmd_files(file_path, old_content, new_content)
            files_diff[file_path] = diff_html
        elif old_content is None and new_content is not None:
            print(f"  ⚠️  {file_path} 是新增文件")
            # 新文件视为全部新增
            diff_html = diff_qmd_files(
                file_path, ref_content="", new_content=new_content
            )
            files_diff[file_path] = diff_html
        else:
            files_diff[file_path] = None

    report = generate_html_report(files_diff)
    return report


def compare_files(old_file, new_file):
    """直接对比两个 .qmd 文件。"""
    print(f"🔍 正在对比文件:")
    print(f"   旧: {old_file}")
    print(f"   新: {new_file}")

    old_content = read_file_content(old_file)
    new_content = read_file_content(new_file)

    if old_content is None:
        print(f"❌ 无法读取旧文件: {old_file}")
        return None
    if new_content is None:
        print(f"❌ 无法读取新文件: {new_file}")
        return None

    filename = os.path.basename(new_file)
    diff_html = diff_qmd_files(filename, old_content, new_content)
    report = generate_html_report({filename: diff_html})
    return report


def main():
    parser = argparse.ArgumentParser(
        description="论文修改痕迹查看工具 — 对比 .qmd 文件差异"
    )
    parser.add_argument(
        "--ref",
        default="HEAD~1",
        help="Git 参考版本（默认: HEAD~1，即上一个 commit）",
    )
    parser.add_argument(
        "--old",
        help="旧文件路径（与 --new 配合，直接对比两个文件）",
    )
    parser.add_argument(
        "--new",
        help="新文件路径（与 --old 配合，直接对比两个文件）",
    )
    parser.add_argument(
        "-o",
        "--output",
        default=None,
        help="输出 HTML 文件路径（默认: review_diff_YYYYMMDD_HHMM.html）",
    )

    args = parser.parse_args()

    # 生成报告
    if args.old and args.new:
        report = compare_files(args.old, args.new)
    else:
        report = compare_git_revision(args.ref)

    if report is None:
        print("❌ 生成报告失败。")
        sys.exit(1)

    # 确定输出路径
    if args.output:
        output_path = args.output
    else:
        now = datetime.now().strftime("%Y%m%d_%H%M")
        output_path = f"review_diff_{now}.html"

    # 写入文件
    with open(output_path, "w", encoding="utf-8") as f:
        f.write(report)

    print(f"\n✅ 修改痕迹报告已生成: {output_path}")
    print(f"   用浏览器打开该文件即可查看修改痕迹。")


if __name__ == "__main__":
    # 脚本所在目录
    SCRIPT_DIR = Path(__file__).resolve().parent

    # 检查是否在 Git 仓库中
    if not (SCRIPT_DIR / ".git").exists():
        print("⚠️  当前不是在 Git 仓库中。")
        print("   请使用 --old 和 --new 参数直接对比两个文件。")
        print("   例如: python review_diff.py --old 旧版.qmd --new 新版.qmd")
        print()

    main()
