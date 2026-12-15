FROM ubuntu:22.04

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get install -y --no-install-recommends \
        build-essential \
        cmake \
        python3 \
        python3-pip \
        binutils \
        file \
        ca-certificates \
    && python3 -m pip install --no-cache-dir "conan>=2,<3" \
    && rm -rf /var/lib/apt/lists/*

RUN conan profile show >/dev/null 2>&1 || conan profile detect

WORKDIR /src

COPY conanfile.txt CMakeLists.txt build.sh ./
COPY src ./src

RUN chmod +x build.sh && ./build.sh
