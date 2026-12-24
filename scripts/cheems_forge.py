#!/usr/bin/env python3
"""CheemsForge · 创建 COLA 六模块 Java 工程、添加 DDD 业务域、查看源码索引。"""
import argparse
import re
import xml.etree.ElementTree as ET
from pathlib import Path

ASSETS = Path(__file__).resolve().parents[1] / "assets"
MODULES = ("client", "adapter", "app", "domain", "infrastructure")
KEYWORDS = set("""
abstract assert boolean break byte case catch char class const continue default do
double else enum extends final finally float for goto if implements import instanceof
int interface long native new package private protected public return short static
strictfp super switch synchronized this throw throws transient try void volatile
while true false null _
""".split())


def validate_package(package):
    for part in package.split("."):
        if not re.fullmatch("[a-z][a-z0-9_]*", part) or part in KEYWORDS:
            raise ValueError(f"无效的 Java 包名片段 {part!r}")
    if package.split(".")[0] in {"java", "javax"}:
        raise ValueError("请使用自己的业务包名")


def validate_slug(name):
    if not re.fullmatch("[a-z][a-z0-9]*(-[a-z][a-z0-9]*)*", name):
        raise ValueError(f"{name!r} 应使用小写字母开头的英文单词，可带数字，用短横线分词")


def domain_values(domain):
    validate_slug(domain)
    key = domain.replace("-", "")
    validate_package(key)
    entity = "".join(part.capitalize() for part in domain.split("-"))
    return {"domain": key, "route": domain, "Entity": entity, "code": domain.upper().replace("-", "_")}


def render(template, values):
    def substitute(match):
        return values[match.group(1)]

    return re.sub(r"__([A-Za-z]+)__", substitute, template)


def templates(kind, values):
    folder = ASSETS / kind
    files = {}
    for source in sorted(folder.rglob("*.tpl")):
        relative = source.relative_to(folder).with_suffix("")
        target = Path(render(str(relative), values))
        files[target] = render(source.read_text(encoding="utf-8"), values)
    if not files:
        raise ValueError(f"缺少模板 {folder}")
    return files


def install(root, files, new_project):
    # Preflight the whole set, then create files exclusively. A retry cannot clobber user edits.
    if new_project and (root.exists() or root.is_symlink()):
        raise ValueError(f"项目目录已存在 {root}")
    for path in files:
        target = root / path
        if not target.resolve().is_relative_to(root.resolve()):
            raise ValueError(f"文件路径超出项目目录 {path}")
        if target.exists() or target.is_symlink():
            raise ValueError(f"目标文件已存在 {target}")
    created_files = []
    created_dirs = []
    try:
        if new_project:
            root.mkdir()
            created_dirs.append(root)
        for path, content in files.items():
            target = root / path
            for parent in reversed(path.parents):
                directory = root / parent
                if not directory.is_dir():
                    directory.mkdir()
                    created_dirs.append(directory)
            with target.open("x", encoding="utf-8") as output:
                created_files.append(target)
                output.write(content)
    except BaseException:
        for file in reversed(created_files):
            file.unlink(missing_ok=True)
        for directory in reversed(created_dirs):
            if directory.is_dir() and not any(directory.iterdir()):
                directory.rmdir()
        raise
    print(f"已创建 {len(files)} 个文件，项目位于 {root.resolve()}")


def detect(root):
    pom = ET.parse(root / "pom.xml").getroot()
    modules = [item.text for item in pom.findall("{*}modules/{*}module")]
    names = [module[:-7] for module in modules if module and module.endswith("-client")]
    if len(names) != 1:
        raise ValueError("需要一个以 -client 结尾的契约模块")
    project = names[0]
    validate_slug(project)
    expected = [f"{project}-{m}" for m in MODULES] + ["start"]
    for module in expected:
        if module not in modules or not (root / module / "pom.xml").is_file():
            raise ValueError(f"未找到兼容的 Maven 模块 {module}")
    java = root / "start/src/main/java"
    entries = list(java.rglob("Application.java"))
    if len(entries) != 1:
        raise ValueError("需要 start 下唯一的 Application.java 以确定基础包")
    package = ".".join(entries[0].relative_to(java).parent.parts)
    validate_package(package)
    if f"package {package};" not in entries[0].read_text(encoding="utf-8"):
        raise ValueError("启动类包名与源码路径不一致")
    return project, package


def context(root, project, package, domain):
    print(f"{project}  |  {package}")
    focus = domain_values(domain)["domain"] if domain else ""
    for guide in sorted((root / "docs/domains").glob("*.md")):
        if focus in guide.stem.replace("-", ""):
            print(guide.relative_to(root))
    for module in [f"{project}-{m}" for m in MODULES] + ["start"]:
        folder = root / module
        print(f"\n{module}")
        if (folder / "AGENTS.md").is_file():
            print("  AGENTS.md")
        for source_set in ("main", "test"):
            base = folder / "src" / source_set / "java" / package.replace(".", "/")
            for source in sorted(base.rglob("*.java")):
                relative = source.relative_to(base)
                if focus in str(relative).lower() or source.name == "ArchitectureTest.java":
                    print(f"  {source_set}  {relative}")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    commands = parser.add_subparsers(dest="action", required=True)
    new = commands.add_parser("new", help="生成一个带首个领域的独立工程")
    new.add_argument("root", type=Path, help="新项目路径，目录名用作 artifact 前缀")
    new.add_argument("--package", required=True)
    new.add_argument("--group", help="Maven groupId，默认与包名一致")
    new.add_argument("--domain", required=True, help="例如 order 或 teaching-task")
    add = commands.add_parser("add-domain", help="在 CheemsForge 工程中新增独立业务域")
    add.add_argument("root", type=Path)
    add.add_argument("--domain", required=True)
    show = commands.add_parser("context", help="只读列出源码、测试和模块指南")
    show.add_argument("root", type=Path, nargs="?", default=Path.cwd())
    show.add_argument("--domain", help="按业务域名筛选源码路径和业务说明")
    args = parser.parse_args()
    root = args.root.expanduser()
    try:
        if args.action == "new":
            project, package = root.name, args.package
            validate_slug(project)
            validate_package(package)
            group = args.group or package
            if not re.fullmatch(r"[A-Za-z0-9]+(?:[._-][A-Za-z0-9]+)*", group):
                raise ValueError("无效的 Maven groupId")
        else:
            project, package = detect(root)
            if args.action == "context":
                context(root, project, package, args.domain)
                return
        values = domain_values(args.domain)
        values.update(project=project, package=package, path=package.replace(".", "/"))
        files = {}
        if args.action == "new":
            files.update(templates("project", dict(values, group=group)))
        else:
            for module in ("domain", "app", "infrastructure"):
                base = root / f"{project}-{module}" / "src/main/java" / values["path"]
                if (base / module / values["domain"]).exists():
                    raise ValueError(f"业务域 {args.domain} 已存在，请在现有代码中扩展用例")
        files.update(templates("domain", values))
        install(root, files, args.action == "new")
    except (ValueError, ET.ParseError, OSError) as error:
        parser.error(str(error))


if __name__ == "__main__":
    main()
