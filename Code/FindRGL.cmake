# Copyright 2020-2021, Robotec.ai sp. z o.o.
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#     http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.
set(RGL_VERSION 0.21.0)

# Build the RobotecGPULidar library from source from its develop branch (see README.md) and provide the absolute
# path to its source directory through the RGL_CUSTOM_SOURCE_DIR CMake or environment variable. The library is
# expected under <RGL_CUSTOM_SOURCE_DIR>/build/lib; a different location can be set with RGL_CUSTOM_LIBRARY_PATH.
set(RGL_CUSTOM_SOURCE_DIR "" CACHE PATH
        "Path to the source directory of RobotecGPULidar (develop branch, built with the ROS 2 extension)."
)
set(RGL_CUSTOM_LIBRARY_PATH "" CACHE FILEPATH
        "Path to the libRobotecGPULidar.so file (default: <RGL_CUSTOM_SOURCE_DIR>/build/lib/libRobotecGPULidar.so)."
)
if (NOT RGL_CUSTOM_SOURCE_DIR AND DEFINED ENV{RGL_CUSTOM_SOURCE_DIR})
    set(RGL_CUSTOM_SOURCE_DIR $ENV{RGL_CUSTOM_SOURCE_DIR})
endif ()
if (NOT RGL_CUSTOM_LIBRARY_PATH AND DEFINED ENV{RGL_CUSTOM_LIBRARY_PATH})
    set(RGL_CUSTOM_LIBRARY_PATH $ENV{RGL_CUSTOM_LIBRARY_PATH})
endif ()

if (NOT RGL_CUSTOM_SOURCE_DIR)
    message(FATAL_ERROR "The RobotecGPULidar source directory was not provided. Build RobotecGPULidar (develop"
            " branch, API ${RGL_VERSION}) with the ROS 2 extension and set RGL_CUSTOM_SOURCE_DIR (CMake or environment"
            " variable) to the absolute path of its source directory. See the README.md file of the RGL Gem for"
            " details."
    )
endif ()
if (NOT IS_ABSOLUTE "${RGL_CUSTOM_SOURCE_DIR}")
    message(FATAL_ERROR "RGL_CUSTOM_SOURCE_DIR is not an absolute path: ${RGL_CUSTOM_SOURCE_DIR}")
endif ()
if (NOT RGL_CUSTOM_LIBRARY_PATH)
    set(RGL_CUSTOM_LIBRARY_PATH "${RGL_CUSTOM_SOURCE_DIR}/build/lib/libRobotecGPULidar.so")
endif ()
if (NOT IS_ABSOLUTE "${RGL_CUSTOM_LIBRARY_PATH}")
    message(FATAL_ERROR "RGL_CUSTOM_LIBRARY_PATH is not an absolute path: ${RGL_CUSTOM_LIBRARY_PATH}")
endif ()

set(RGL_CORE_INCLUDE_DIR "${RGL_CUSTOM_SOURCE_DIR}/include")
set(RGL_ROS2_INCLUDE_DIR "${RGL_CUSTOM_SOURCE_DIR}/extensions/ros2/include")

if (NOT EXISTS "${RGL_CORE_INCLUDE_DIR}/rgl/api/core.h")
    message(FATAL_ERROR "RGL API header not found: ${RGL_CORE_INCLUDE_DIR}/rgl/api/core.h")
endif ()
if (NOT EXISTS "${RGL_ROS2_INCLUDE_DIR}/rgl/api/extensions/ros2.h")
    message(FATAL_ERROR "RGL API header not found: ${RGL_ROS2_INCLUDE_DIR}/rgl/api/extensions/ros2.h")
endif ()
if (NOT EXISTS "${RGL_CUSTOM_LIBRARY_PATH}" OR IS_DIRECTORY "${RGL_CUSTOM_LIBRARY_PATH}")
    message(FATAL_ERROR "RobotecGPULidar library not found: ${RGL_CUSTOM_LIBRARY_PATH}")
endif ()

set(CMAKE_INSTALL_RPATH_USE_LINK_PATH TRUE)

# Paths used by external targets
set(RGL_SO_DIR ${RGL_CUSTOM_LIBRARY_PATH})
set(RGL_INCLUDE_DIR ${RGL_CORE_INCLUDE_DIR} ${RGL_ROS2_INCLUDE_DIR})
