#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BUILD="$ROOT/build"

echo "== PxSerialization Linux build =="
echo "ROOT=$ROOT"

for cmd in conan cmake g++ nm file; do
    if ! command -v "$cmd" >/dev/null 2>&1; then
        echo "ERROR: missing tool: $cmd"
        exit 1
    fi
done

if ! conan profile show >/dev/null 2>&1; then
    conan profile detect
fi

mkdir -p "$BUILD/conan"

echo "== conan install physx/4.1.2 (static, release) =="
conan install "$ROOT" \
    --output-folder "$BUILD/conan" \
    -s build_type=Release \
    -s arch=x86_64 \
    --build=missing

echo "== cmake configure =="
cmake -S "$ROOT" -B "$BUILD/cmake" \
    -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_TOOLCHAIN_FILE="$BUILD/conan/conan_toolchain.cmake" \
    -DCMAKE_PREFIX_PATH="$BUILD/conan"

echo "== cmake build =="
cmake --build "$BUILD/cmake" --parallel "$(nproc)"

SO="$BUILD/cmake/libPxSerialization.so"
if [ ! -f "$SO" ]; then
    echo "ERROR: $SO not produced"
    exit 1
fi
chmod 755 "$SO"

echo "== artifact =="
file "$SO"
ldd "$SO" || true

EXPECTED=(
    initPhysics cleanupPhysics createCollection addCollectionObject
    createMaterial createShape setOwnerClient setName createMeshShape
    CreateHeightField attachShape detachShape setShapeFlag setLocalPose
    createStatic createDynamic createRigidStatic createRigidDynamic
    complete serializeCollection release setShapeName
    setShapeContactOffset setShapeQueryFilterData setShapeSimulationFilterData
)

nm -D --defined-only "$SO" | awk '{print $3}' > "$BUILD/exports.txt"
missing=0
for f in "${EXPECTED[@]}"; do
    if ! grep -qx "$f" "$BUILD/exports.txt"; then
        echo "ERROR: missing export: $f"
        missing=1
    fi
done
if [ "$missing" -ne 0 ]; then
    exit 1
fi

echo "OK: all ${#EXPECTED[@]} exports present"
echo "OUTPUT: $SO"
