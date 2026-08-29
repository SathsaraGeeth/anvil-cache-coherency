cmake_minimum_required(VERSION 3.20)
project(cache_subsystem_uvm LANGUAGES C CXX)

set(DSIM_EXECUTABLE dsim CACHE FILEPATH "Path to DSim binary")
set(DSIM_TOP cache_tb_top CACHE STRING "Top-level module")
set(DSIM_FILELIST ${CMAKE_SOURCE_DIR}/filelist.f CACHE FILEPATH ".f file")
set(DSIM_UVM_VER 1.2 CACHE STRING "UVM version")
set(DSIM_HOME $ENV{DSIM_HOME} CACHE PATH "DSim root")
set(DSIM_LICENSE $ENV{DSIM_LICENSE} CACHE FILEPATH "DSim license file")
set(UVM_TESTNAME cache_test CACHE STRING "UVM test name")

if(NOT DSIM_HOME)
  message(FATAL_ERROR "DSIM_HOME is not set")
endif()
if(NOT DSIM_LICENSE AND EXISTS "$ENV{HOME}/metrics-ca/dsim-license.json")
  set(DSIM_LICENSE "$ENV{HOME}/metrics-ca/dsim-license.json")
endif()
if(NOT EXISTS "${DSIM_LICENSE}")
  message(FATAL_ERROR "DSIM_LICENSE is not set to an existing file")
endif()

set(DSIM_LD_LIBRARY_PATH "${DSIM_HOME}/llvm_small/lib:$ENV{LD_LIBRARY_PATH}")
set(DSIM_IMAGE sim_image)
set(DSIM_STAMP ${CMAKE_BINARY_DIR}/.dsim_built.stamp)
set(DSIM_REPORT_DIR ${CMAKE_SOURCE_DIR}/reports CACHE PATH "Simulation report directory")
file(MAKE_DIRECTORY ${DSIM_REPORT_DIR})

file(GLOB_RECURSE SV_SOURCES CONFIGURE_DEPENDS ${CMAKE_SOURCE_DIR}/*.sv)
set(ANVIL_GENERATED
    ${CMAKE_SOURCE_DIR}/../../../rtl_anvil/build/cache_system.sv.anvil.sv)
if(EXISTS ${ANVIL_GENERATED})
  list(APPEND SV_SOURCES ${ANVIL_GENERATED})
endif()

add_custom_command(
  OUTPUT ${DSIM_STAMP}
  COMMAND ${CMAKE_COMMAND} -E env
          "LD_LIBRARY_PATH=${DSIM_LD_LIBRARY_PATH}"
          "DSIM_LICENSE=${DSIM_LICENSE}"
          ${DSIM_EXECUTABLE} -work ${CMAKE_BINARY_DIR}
          -genimage ${DSIM_IMAGE} -top ${DSIM_TOP}
          -uvm ${DSIM_UVM_VER} +define+DUMB_COMPILER -F ${DSIM_FILELIST}
  COMMAND ${CMAKE_COMMAND} -E touch ${DSIM_STAMP}
  DEPENDS ${DSIM_FILELIST} ${SV_SOURCES}
  WORKING_DIRECTORY ${DSIM_REPORT_DIR}
)

add_custom_target(dsim_build ALL DEPENDS ${DSIM_STAMP})
add_custom_target(dsim_run
  COMMAND ${CMAKE_COMMAND} -E env
          "LD_LIBRARY_PATH=${DSIM_LD_LIBRARY_PATH}"
          "DSIM_LICENSE=${DSIM_LICENSE}"
          ${DSIM_EXECUTABLE} -image ${DSIM_IMAGE}
          -work ${CMAKE_BINARY_DIR} -uvm ${DSIM_UVM_VER}
          +UVM_TESTNAME=${UVM_TESTNAME}
  DEPENDS dsim_build
  WORKING_DIRECTORY ${DSIM_REPORT_DIR}
)
