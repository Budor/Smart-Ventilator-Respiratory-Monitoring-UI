cmake_minimum_required(VERSION 3.21)

project(MedicalProject LANGUAGES CXX)

include(GNUInstallDirs)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)
set(CMAKE_AUTOMOC ON)
set(CMAKE_AUTORCC ON)
set(CMAKE_EXPORT_COMPILE_COMMANDS ON)

set(APP_VERSION "$ENV{APP_VERSION}" CACHE STRING "Application version")
if(APP_VERSION STREQUAL "")
    set(APP_VERSION "0.1.0-dev")
endif()

set(BUILD_ID "$ENV{BUILD_ID}" CACHE STRING "Build identifier")
if(BUILD_ID STREQUAL "")
    set(BUILD_ID "local")
endif()

set(MEDICALPROJECT_INSTALL_DIR "${CMAKE_INSTALL_BINDIR}" CACHE STRING
    "Remote directory where Qt Creator deploys MedicalProject")

find_package(Qt6 6.8 REQUIRED COMPONENTS Quick QuickControls2 Sql Multimedia VirtualKeyboard)

add_executable(MedicalProject
    main.cpp
    src/core/AppSettings.cpp
    src/core/AppSettings.h
    src/core/DatabaseManager.cpp
    src/core/DatabaseManager.h
    src/controllers/AlarmController.cpp
    src/controllers/AlarmController.h
    src/controllers/ClockController.cpp
    src/controllers/ClockController.h
    src/controllers/EventController.cpp
    src/controllers/EventController.h
    src/controllers/UserController.cpp
    src/controllers/UserController.h
    src/controllers/PatientController.cpp
    src/controllers/PatientController.h
    src/controllers/VentilatorController.cpp
    src/controllers/VentilatorController.h
    qml.qrc
)

target_include_directories(MedicalProject PRIVATE "${CMAKE_CURRENT_SOURCE_DIR}")
target_compile_definitions(MedicalProject PRIVATE
    APP_VERSION=\"${APP_VERSION}\"
    BUILD_ID=\"${BUILD_ID}\"
)
target_link_libraries(MedicalProject PRIVATE
    Qt6::Quick
    Qt6::QuickControls2
    Qt6::Sql
    Qt6::Multimedia
    Qt6::VirtualKeyboard
)

# Expose the executable install location to Qt Creator's remote run/deploy
# configuration. The Yocto debug preset uses an absolute target-side path.
install(TARGETS MedicalProject
    RUNTIME DESTINATION "${MEDICALPROJECT_INSTALL_DIR}"
)
