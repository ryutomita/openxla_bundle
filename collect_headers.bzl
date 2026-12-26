load("@rules_cc//cc/common:cc_info.bzl", "CcInfo")
load("@rules_pkg//pkg:providers.bzl", "PackageFilesInfo")

def _collect_inc_package_files_impl(ctx):
    dest_src_map = {}
    for dep in ctx.attr.deps:
        if CcInfo not in dep:
            continue
        for f in dep[CcInfo].compilation_context.headers.to_list():
            if not f.path.endswith(".inc"):
                continue

            p = f.path
            rel_path = None

            # 1. MLIR の生成ヘッダ: ".../mlir/include/" より後ろを切り出す
            if "xla++llvm_extension+llvm-project/mlir/include/" in p:
                rel_path = p.split("xla++llvm_extension+llvm-project/mlir/include/", 1)[1]

            # 2. StableHLO の生成ヘッダ
            elif "xla++third_party_ext+stablehlo/" in p:
                sub = p.split("xla++third_party_ext+stablehlo/", 1)[1]
                # "_virtual_includes/<target_name>/" が挟まっている場合はそれを除去
                if sub.startswith("_virtual_includes/"):
                    parts = sub.split("/", 2)
                    if len(parts) == 3:
                        rel_path = parts[2]
                else:
                    rel_path = sub

            if rel_path:
                dest = "include/" + rel_path
                dest_src_map[dest] = f

    return [
        DefaultInfo(files = depset(dest_src_map.values())),
        PackageFilesInfo(
            dest_src_map = dest_src_map,
            attributes = {},
        ),
    ]

collect_inc_package_files = rule(
    implementation = _collect_inc_package_files_impl,
    attrs = {
        "deps": attr.label_list(providers = [CcInfo]),
    },
)
