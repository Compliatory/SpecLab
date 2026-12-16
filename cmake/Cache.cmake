# Compiler cache for SpecLab's own builds.
#
# The default is cppmcache (https://github.com/ambroise-leclerc/cppmcache), which caches named
# modules: the BMI an interface produces is restored with its object, and the content of every
# imported BMI is part of an importer's key. ccache does not support C++20 named modules, so it is
# used only when asked for with CACHE_OPTION.

# A subproject keeps whatever its host configured. These option names are not SpecLab's alone: MduX
# defines the same ones, and reading its values here would replace its launcher for SpecLab's targets.
if(NOT PROJECT_IS_TOP_LEVEL)
  return()
endif()

option(ENABLE_CACHE "Use a compiler cache if one is found" ON)
if(NOT ENABLE_CACHE)
  return()
endif()

# -DCMAKE_CXX_COMPILER_LAUNCHER, or the environment variable of the same name, wins, including an
# empty value given to ask for no launcher.
if(DEFINED CMAKE_CXX_COMPILER_LAUNCHER)
  message(STATUS "Compiler launcher already set, leaving it: [${CMAKE_CXX_COMPILER_LAUNCHER}]")
  return()
endif()

set(CACHE_OPTION "cppmcache" CACHE STRING "Compiler cache to use")
set_property(CACHE CACHE_OPTION PROPERTY STRINGS "cppmcache" "ccache" "sccache")

find_program(SPECLAB_CACHE_BINARY_${CACHE_OPTION} NAMES "${CACHE_OPTION}")
set(_speclab_cache_binary "${SPECLAB_CACHE_BINARY_${CACHE_OPTION}}")
if(NOT _speclab_cache_binary)
  # Not having a cache installed is normal; asking for another one that is missing is not.
  if(CACHE_OPTION STREQUAL "cppmcache")
    message(STATUS "cppmcache not found, building without a compiler cache")
  else()
    message(WARNING "CACHE_OPTION=${CACHE_OPTION}, but it was not found. Not using a compiler cache")
  endif()
  return()
endif()

if(CACHE_OPTION STREQUAL "cppmcache")
  # Before 0.1.3 cppmcache could serve an object compiled against the wrong header
  # (ambroise-leclerc/cppmcache#24 and #33).
  execute_process(
    COMMAND "${_speclab_cache_binary}" --version
    OUTPUT_VARIABLE _speclab_cache_banner
    ERROR_VARIABLE _speclab_cache_banner)
  if(NOT _speclab_cache_banner MATCHES "cppmcache version ([0-9]+(\\.[0-9]+)+)"
     OR CMAKE_MATCH_1 VERSION_LESS "0.1.3")
    message(WARNING
      "${_speclab_cache_binary} is not cppmcache 0.1.3 or later. Not using a compiler cache")
    return()
  endif()
endif()

message(STATUS "Compiler cache: ${_speclab_cache_binary}")
set(CMAKE_CXX_COMPILER_LAUNCHER "${_speclab_cache_binary}")
