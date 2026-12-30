# Linux test program for the Alice port. stage.py puts this file at the top of local/, which is the
# source tree; linux-app/build.sh configures and builds it in a container.
cmake_minimum_required(VERSION 3.25)
project(alice LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 23)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)

find_package(rexglue 0.13.1 REQUIRED CONFIG)
rexglue_project(alice OUTPUT_DIR generated/default)

# alice_register.cpp is left out. It is one function with a call for each of about 100,000
# translated functions, which takes a compiler very long, and nothing calls it: the runtime fills
# its function table from the list in alice_init.cpp (kPPCFuncMappings). The file would only
# matter if the game imported functions from other translated modules, and this game has none.
list(FILTER REXGLUE_ENTRYPOINT_GENERATED_SOURCES EXCLUDE REGEX "/alice_register\\.cpp$")

add_executable(
  alice src/main.cpp src/game_fixes.cpp src/input_script.cpp src/test_stats.cpp
)
rexglue_setup_target(alice)

# input_script.cpp talks to SDL itself. It has to be the copy the runtime's modules load.
target_link_libraries(alice PRIVATE SDL3::SDL3-shared)
