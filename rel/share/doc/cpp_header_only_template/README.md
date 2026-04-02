# Project Documentation

This directory contains project-level runtime and release documentation.
It is copied by `hppod deploy` and also staged/installed by CMake distribution rules.

## Intended Audience

- Developers building or extending the project
- Test and release engineers packaging deliverables
- Operators deploying binaries in offline environments

## Recommended Structure

- `README.md`: High-level usage and quick operational notes
- `CHANGELOG.md`: Versioned change history for releases

## Runtime Notes Template

Use this section for project-specific runtime guidance:

- Binary name: `<app_name>`
- Config path: `./etc/<app>.toml`
- Log path: `./logs/<app>.log`
- PID path: `./run/<app>.pid`
- Exit codes: `0` success, non-zero failure

## Build and Run (Template)

```bash
cmake -S . -B build -DPROJECT_CXX_STANDARD=17
cmake --build build -j
./build/bin/<app_name>
```

## Cross-Compile (Template)

```bash
cmake -S . -B build-arm \
  -DCMAKE_TOOLCHAIN_FILE=toolchains/arm-linux-gnueabihf.cmake \
  -DARM_GNUEABIHF_GCC=/path/to/arm-linux-gnueabihf-gcc \
  -DARM_GNUEABIHF_GXX=/path/to/arm-linux-gnueabihf-g++ \
  -DARM_GNUEABIHF_SYSROOT=/path/to/arm-sysroot
cmake --build build-arm -j
```

## Distribution

Recommended release flow:

```bash
cmake -S . -B build -DPROJECT_CXX_STANDARD=17
cmake --build build -j
cmake --install build --prefix /tmp/<project>-stage
```

Then package `/tmp/<project>-stage`.

## Checklist Before Release

- Update `CHANGELOG.md`
- Validate default configuration in `etc/`
- Verify at least one native build and one cross build
- Confirm startup, shutdown, and log behavior
