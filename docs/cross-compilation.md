# 交叉编译使用

模板提供：
- `toolchains/arm-linux-gnueabihf.cmake`
- `toolchains/aarch64-linux-gnu.cmake`

## ARM (arm-linux-gnueabihf)

```bash
cmake -S . -B build-arm \
  -DCMAKE_TOOLCHAIN_FILE=toolchains/arm-linux-gnueabihf.cmake \
  -DARM_GNUEABIHF_GCC=/path/to/arm-linux-gnueabihf-gcc \
  -DARM_GNUEABIHF_GXX=/path/to/arm-linux-gnueabihf-g++
cmake --build build-arm
```

## AArch64 (aarch64-linux-gnu)

```bash
cmake -S . -B build-aarch64 \
  -DCMAKE_TOOLCHAIN_FILE=toolchains/aarch64-linux-gnu.cmake \
  -DAARCH64_LINUX_GNU_GCC=/path/to/aarch64-linux-gnu-gcc \
  -DAARCH64_LINUX_GNU_GXX=/path/to/aarch64-linux-gnu-g++
cmake --build build-aarch64
```

可选：如果你有 sysroot，可再传入 `*_SYSROOT=/path/to/sysroot`。
