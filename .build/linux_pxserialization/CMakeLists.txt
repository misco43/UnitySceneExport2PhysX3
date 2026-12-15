cmake_minimum_required(VERSION 3.15)
project(PxSerialization LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 14)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_POSITION_INDEPENDENT_CODE ON)

add_library(PxSerialization SHARED
    src/PxSerialization.cpp
)

target_compile_definitions(PxSerialization PRIVATE
    NDEBUG
    PXSERIALIZATION_EXPORTS
)

target_compile_options(PxSerialization PRIVATE
    -fvisibility=hidden
)

target_link_options(PxSerialization PRIVATE
    -Wl,--no-undefined
)

find_package(PhysX CONFIG REQUIRED)

target_link_libraries(PxSerialization PRIVATE
    PhysX::PhysXExtensions
    PhysX::PhysXVehicle
    PhysX::PhysXCooking
    PhysX::PhysX
    PhysX::PhysXPvdSDK
    PhysX::PhysXCommon
    PhysX::PhysXFoundation
    m
    pthread
    rt
    dl
)

set_target_properties(PxSerialization PROPERTIES
    OUTPUT_NAME PxSerialization
)
