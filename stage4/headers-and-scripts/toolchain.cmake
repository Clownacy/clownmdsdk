get_property(CLOWNMDSDK_TOOLCHAIN_INCLUDE_GUARD GLOBAL PROPERTY CLOWNMDSDK_TOOLCHAIN_INCLUDE_GUARD_PROPERTY)
if(NOT CLOWNMDSDK_TOOLCHAIN_INCLUDE_GUARD)
	set_property(GLOBAL PROPERTY CLOWNMDSDK_TOOLCHAIN_INCLUDE_GUARD_PROPERTY TRUE)

	set(CMAKE_SYSTEM_NAME Generic)
	set(CMAKE_SYSTEM_PROCESSOR m68k)

	set(MEGA_DRIVE 1)
	set(CLOWNMDSDK 1)

	# Semantic versioning: major version changes are backwards-incompatible.
	set(CLOWNMDSDK_VERSION_MAJOR 4)
	set(CLOWNMDSDK_VERSION_MINOR 0)
	set(CLOWNMDSDK_VERSION_PATCH 0)

	set(CLOWNMDSDK_LOCATION "${CMAKE_CURRENT_LIST_DIR}")
	set(CMAKE_SYSROOT "${CLOWNMDSDK_LOCATION}")
	set(CMAKE_STAGING_PREFIX "${CLOWNMDSDK_LOCATION}/stage")

	set(CMAKE_C_COMPILER "${CLOWNMDSDK_LOCATION}/bin/m68k-elf-gcc${CMAKE_HOST_EXECUTABLE_SUFFIX}")
	set(CMAKE_CXX_COMPILER "${CLOWNMDSDK_LOCATION}/bin/m68k-elf-g++${CMAKE_HOST_EXECUTABLE_SUFFIX}")

	# GCC by default uses `-fuse-cxa-atexit`, which requires that the C
	# standard library support `__cxa_atexit`. Since ClownMDSDK does not
	# support `__cxa_atexit`, this setting causes errors. To mitigate this,
	# use `-fno-use-cxa-atexit` to disable this requirement. Static
	# destructors are stripped-out by the linker anyway (since Mega Drive
	# games never exit), so it doesn't matter what they do so long as they
	# don't produce errors.
	# Visibility is set to hidden to assist compiler optimisations, since
	# visible symbols cannot be inlined.
	add_compile_definitions(__MEGA_DRIVE__=1 __CLOWNMDSDK__=1)
	add_compile_options(-mshort -ffreestanding -nodefaultlibs -fno-ident -fvisibility=hidden)
	add_compile_options($<$<COMPILE_LANGUAGE:CXX>:-fno-exceptions> $<$<COMPILE_LANGUAGE:CXX>:-fno-rtti> $<$<COMPILE_LANGUAGE:CXX>:-fno-use-cxa-atexit>)

	macro(clownmdsdk_do_language_flags language)
		set(CMAKE_${language}_STANDARD_INCLUDE_DIRECTORIES "${CLOWNMDSDK_LOCATION}/m68k-elf/include")
		set(CMAKE_${language}_STANDARD_LINK_DIRECTORIES "${CLOWNMDSDK_LOCATION}/m68k-elf/lib")
		set(CMAKE_EXECUTABLE_SUFFIX_${language} ".bin")
	endmacro()

	clownmdsdk_do_language_flags(C)
	clownmdsdk_do_language_flags(CXX)

	set(CMAKE_FIND_ROOT_PATH_MODE_PROGRAM NEVER)
	set(CMAKE_FIND_ROOT_PATH_MODE_LIBRARY ONLY)
	set(CMAKE_FIND_ROOT_PATH_MODE_INCLUDE ONLY)
	set(CMAKE_FIND_ROOT_PATH_MODE_PACKAGE ONLY)

	# Enable link-time optimisations for Release builds, because the
	# Mega Drive sure does need it...
	set(CMAKE_INTERPROCEDURAL_OPTIMIZATION_RELEASE ON)
	set(CMAKE_POLICY_DEFAULT_CMP0069 NEW)

	# Disable modules; they seem to be broken right now, and prevent Ninja
	# builds from working.
	set(CMAKE_CXX_SCAN_FOR_MODULES OFF)

	function(add_executable name)
		# Select which type of executable to build from the arguments.
		set(MODE UNDEFINED)

		foreach(arg IN LISTS ARGN)
			set(CURRENT_MODE UNDEFINED)

			if(${arg} STREQUAL CARTRIDGE)
				set(CURRENT_MODE CARTRIDGE)
			elseif(${arg} STREQUAL IP)
				set(CURRENT_MODE IP)
			elseif(${arg} STREQUAL SP)
				set(CURRENT_MODE SP)
			elseif(${arg} STREQUAL GENERIC)
				set(CURRENT_MODE GENERIC)
			endif()

			if(NOT ${CURRENT_MODE} STREQUAL UNDEFINED)
				if(NOT ${MODE} STREQUAL UNDEFINED)
					message(FATAL_ERROR "'CARTRIDGE', 'IP', 'SP', and 'GENERIC' are mutually-exclusive.")
				endif()

				set(MODE ${CURRENT_MODE})
			else()
				set(NORMAL_ARGS ${NORMAL_ARGS} ${arg})
			endif()
		endforeach()

		# Default to cartridge.
		if(${MODE} STREQUAL UNDEFINED)
			set(MODE CARTRIDGE)
		endif()

		_add_executable(${name} ${NORMAL_ARGS})

		# CMake rejects target_link_options on IMPORTED targets.
		get_property(_clownmdsdk_imported TARGET ${name} PROPERTY IMPORTED)
		if(_clownmdsdk_imported)
			return()
		endif()

		# So we can study the generated assembly.
		target_link_options(${name} PUBLIC -save-temps=obj -fverbose-asm "LINKER:-Map=${CMAKE_CURRENT_BINARY_DIR}/${name}.map")

		if(${MODE} STREQUAL CARTRIDGE)
			target_compile_definitions(${name} PRIVATE __CLOWNMDSDK_CARTRIDGE__=1)
			target_link_options(${name} PUBLIC "-T${CLOWNMDSDK_LOCATION}/cartridge.ld")
			target_link_libraries(${name} PUBLIC stubs-cartridge)
		elseif(${MODE} STREQUAL IP)
			target_compile_definitions(${name} PRIVATE __CLOWNMDSDK_IP__=1)
			target_link_options(${name} PUBLIC "-T${CLOWNMDSDK_LOCATION}/ip.ld")
		elseif(${MODE} STREQUAL SP)
			target_compile_definitions(${name} PRIVATE __CLOWNMDSDK_SP__=1)
			target_link_options(${name} PUBLIC "-T${CLOWNMDSDK_LOCATION}/sp.ld")
		elseif(${MODE} STREQUAL GENERIC)
			# Naked; user code handles this manually instead.
		endif()
	endfunction()

	function(add_iso_stub name ip sp)
		add_custom_command(
			OUTPUT "${name}.s"
			COMMAND "${CLOWNMDSDK_LOCATION}/bin/m68k-elf-cpp" "${CLOWNMDSDK_LOCATION}/iso-stub.s" -o "${name}.s" -DIP_FILENAME=\\"${ip}.bin\\" -DSP_FILENAME=\\"${sp}.bin\\"
		)

		add_custom_command(
			OUTPUT "${name}.o"
			COMMAND "${CLOWNMDSDK_LOCATION}/bin/m68k-elf-as" "${name}.s" -o "${name}.o"
			DEPENDS ${name}.s ${ip} ${sp}
		)

		add_custom_command(
			OUTPUT "${name}.iso"
			COMMAND "${CLOWNMDSDK_LOCATION}/bin/m68k-elf-ld" -shared "${name}.o" -o "${name}.iso" --oformat=binary
			DEPENDS ${name}.o
		)

		add_library(${name} INTERFACE ${name}.iso)
	endfunction()
endif()
