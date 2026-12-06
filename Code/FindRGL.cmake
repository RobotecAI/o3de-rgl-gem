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
set(RGL_TAG v${RGL_VERSION})

# Build the RobotecGPULidar library from source (see README.md) and provide the absolute path
# to the libRobotecGPULidar.so file through the RGL_CUSTOM_LIBRARY_PATH CMake or environment variable.
set(RGL_CUSTOM_LIBRARY_PATH "" CACHE FILEPATH
        "Path to the libRobotecGPULidar.so file (RobotecGPULidar ${RGL_VERSION} built with the ROS 2 extension)."
)
if (NOT RGL_CUSTOM_LIBRARY_PATH AND DEFINED ENV{RGL_CUSTOM_LIBRARY_PATH})
    set(RGL_CUSTOM_LIBRARY_PATH $ENV{RGL_CUSTOM_LIBRARY_PATH})
endif ()
if (NOT RGL_CUSTOM_LIBRARY_PATH)
    message(FATAL_ERROR "The RobotecGPULidar library was not provided. Build RobotecGPULidar ${RGL_VERSION} with the"
            " ROS 2 extension and set RGL_CUSTOM_LIBRARY_PATH (CMake or environment variable) to the absolute path"
            " of the libRobotecGPULidar.so file. See the README.md file of the RGL Gem for details."
    )
endif ()
if (NOT IS_ABSOLUTE "${RGL_CUSTOM_LIBRARY_PATH}")
    message(FATAL_ERROR "RGL_CUSTOM_LIBRARY_PATH is not an absolute path: ${RGL_CUSTOM_LIBRARY_PATH}")
endif ()
if (NOT EXISTS "${RGL_CUSTOM_LIBRARY_PATH}" OR IS_DIRECTORY "${RGL_CUSTOM_LIBRARY_PATH}")
    message(FATAL_ERROR "RGL_CUSTOM_LIBRARY_PATH does not point to a file: ${RGL_CUSTOM_LIBRARY_PATH}")
endif ()

# Metadata file used to determine if the RGL API headers download is required
set(RGL_VERSION_METADATA_FILE ${CMAKE_CURRENT_BINARY_DIR}/RGL_VERSION)

set(RGL_SRC_ROOT_URL https://raw.githubusercontent.com/RobotecAI/RobotecGPULidar/${RGL_TAG})

set(DEST_RGL_DIR ${CMAKE_CURRENT_BINARY_DIR}/3rdParty/RobotecGPULidar)
set(DEST_API_DIR ${DEST_RGL_DIR}/include/rgl/api)

set(CMAKE_INSTALL_RPATH_USE_LINK_PATH TRUE)

# Downloads a single RGL API header. Stops the configuration if the download fails.
function(rgl_download_api_header HEADER_URL HEADER_DEST)
    file(DOWNLOAD ${HEADER_URL} ${HEADER_DEST} STATUS RGL_DOWNLOAD_STATUS)
    list(GET RGL_DOWNLOAD_STATUS 0 RGL_DOWNLOAD_STATUS_CODE)
    if (NOT RGL_DOWNLOAD_STATUS_CODE EQUAL 0)
        list(GET RGL_DOWNLOAD_STATUS 1 RGL_DOWNLOAD_STATUS_MESSAGE)
        file(REMOVE ${HEADER_DEST})
        file(REMOVE ${RGL_DOWNLOAD_IN_PROGRESS_FILE})
        message(FATAL_ERROR "Failed to download ${HEADER_URL}: ${RGL_DOWNLOAD_STATUS_MESSAGE}")
    endif ()
endfunction()

# This check is performed to mitigate Clion multi-profile project reload issues
# (each profile would execute the file download without it).
# Note: This check does not provide a full assurance (not atomic) but is good enough
#       since this is a Clion-specific issue.
set(RGL_DOWNLOAD_IN_PROGRESS_FILE ${CMAKE_CURRENT_BINARY_DIR}/RGL_DOWNLOAD_IN_PROGRESS)
if (NOT EXISTS ${RGL_DOWNLOAD_IN_PROGRESS_FILE})
    FILE(TOUCH ${RGL_DOWNLOAD_IN_PROGRESS_FILE})

    # Read metadata
    set(RGL_VERSION_METADATA " ")
    if (EXISTS ${RGL_VERSION_METADATA_FILE})
        file(READ ${RGL_VERSION_METADATA_FILE} RGL_VERSION_METADATA)
    endif ()

    # If metadata does not match or the headers are missing, download the RGL API headers
    if ((NOT ${RGL_VERSION_METADATA} STREQUAL ${RGL_VERSION})
            OR (NOT EXISTS ${DEST_API_DIR}/core.h) OR (NOT EXISTS ${DEST_API_DIR}/extensions/ros2.h))
        message("Downloading RGL " ${RGL_VERSION} " API headers...")

        # Download API headers
        rgl_download_api_header(
                ${RGL_SRC_ROOT_URL}/include/rgl/api/core.h
                ${DEST_API_DIR}/core.h
        )
        rgl_download_api_header(
                ${RGL_SRC_ROOT_URL}/extensions/ros2/include/rgl/api/extensions/ros2.h
                ${DEST_API_DIR}/extensions/ros2.h
        )

        # Save current metadata
        file(WRITE ${RGL_VERSION_METADATA_FILE} ${RGL_VERSION})
    endif ()

    # Remove the unwanted byproducts
    file(REMOVE ${RGL_DOWNLOAD_IN_PROGRESS_FILE})
else ()
    message(WARNING "Omitting the RobotecGPULidar API headers download. This is intended when using the Clion"
            " multi-profile project reload. This may also happen due to interruption of previous project"
            " configurations. If you have any issues related to the RGL API headers please clear cmake cache before"
            " next build attempt."
    )
endif ()

# Paths used by external targets
set(RGL_SO_DIR ${RGL_CUSTOM_LIBRARY_PATH})
set(RGL_INCLUDE_DIR ${DEST_RGL_DIR}/include)
