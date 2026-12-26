# openxla_bundle

OpenXLAのビルド済みバイナリをまとめた非公式のバンドルを提供します。

[OpenXLA](https://github.com/openxla/xla) のバイナリは公式に配布されていないので自分でビルドする必要があります。

このリポジトリはビルド済みのバイナリとヘッダファイル、関連ソースをまとめた `tar.gz`ファイルを提供します。

## バンドルに含まれるもの

### 1. PJRT CPU Plugin

```
pjrt_c_api_cpu_plugin.tar.gz
    ├─ include/
    │  └─ xla/pjrt/c/pjrt_c_api.h
    └─ lib/
        └─ pjrt_c_api_cpu_plugin.so
```

### 2. StableHLO C API

```
stablehlo_unified_capi.tar.gz
    ├─ include/
    │   ├─ stablehlo
    │   ├─ mlir
    │   └─ mlir-c
    └─ lib/
        └─ libstablehlo_unified_capi.a
```

### 3. ソースファイルの抜粋

```
openxla_bundle_src.tar.gz
    └─ src/
        ├─ xla
        ├─ stablehlo
        └─ llvm-project
```

これらは、以下のフォルダをコピーしたものです。

- xla:
`~/.cache/bazel/_bazel_$USER/cache/repos/v1/contents/*/*/xla`
- stablehlo:
`~/.cache/bazel/_bazel_$USER/*/external/xla++third_party_ext+stablehlo`
- llvm-project:
`~/.cache/bazel/_bazel_$USER/*//external/xla++llvm_extension+llvm-project`



## 参考
### ビルド手順（Debian / Linux x86_64）


#### 1. 必要なビルドツールのインストール

Bazel のバージョン管理ツールである bazelisk と、コンパイラ類を用意します。

```bash
sudo apt update
sudo apt install -y git curl clang lld python3 python3-numpy

curl -Lo bazelisk https://github.com/bazelbuild/bazelisk/releases/download/v1.31.0/bazelisk-linux-amd64
chmod +x bazelisk
sudo mv bazelisk /usr/local/bin/bazel
```

#### 2. ビルド

```bash
bazel build //:pjrt_c_api_cpu_plugin
bazel build //:stablehlo_unified_capi
./package_src.sh
```


### クリーン手順

完全なゼロからのクリーン

```bash
bazel clean --expunge
rm -f MODULE.bazel.lock
```
