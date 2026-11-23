
# regenerate vulkan shader blobs

if(0)
find_program(CPP_EXECUTABLE cpp)
find_program(GLSL_EXECUTABLE glslangValidator)

if(CPP_EXECUTABLE AND GLSL_EXECUTABLE)
	add_executable(fteqw-makevulkanblob
		${FTE_ENGINE_SHADERS_DIR}/makevulkanblob.c
	)

	file(GLOB_RECURSE fte_vulkan_shader_files LIST_DIRECTORIES FALSE
		"${FTE_ENGINE_SHADERS_DIR}/vulkan/*.glsl"
		"${FTE_ENGINE_SHADERS_DIR}/vulkan/*.h"
	)

	add_custom_target(fteqw-regenerate-vulkan-blobs)

	foreach(shaderfile IN LISTS fte_vulkan_shader_files)
		set(shaderblob ${shaderfile})
		cmake_path(REPLACE_EXTENSION shaderblob ".fvb")
		cmake_path(GET shaderblob ROOT_PATH shaderpath)
		cmake_path(GET shaderblob STEM shaderstem)
		set(rqshaderblob "${shaderpath}/rq_${shaderstem}.fvb")
		add_custom_command(
			OUTPUT ${shaderblob}
			DEPENDS fteqw-makevulkanblob
			COMMAND ${CMAKE_CROSSCOMPILING_EMULATOR} "$<TARGET_FILE:fteqw-makevulkanblob>" ${shaderfile} ${shaderblob}
			WORKING_DIRECTORY ${FTE_ENGINE_SHADERS_DIR}
		)
		add_custom_command(
			OUTPUT ${rqshaderblob}
			DEPENDS fteqw-makevulkanblob
			COMMAND ${CMAKE_CROSSCOMPILING_EMULATOR} "$<TARGET_FILE:fteqw-makevulkanblob>" ${shaderfile} ${rqshaderblob} rq
			WORKING_DIRECTORY ${FTE_ENGINE_SHADERS_DIR}
		)
		add_custom_target(fteqw-regenerate-vulkan-${shaderstem} DEPENDS ${shaderblob} ${rqshaderblob})
		add_dependencies(fteqw-regenerate-vulkan-blobs fteqw-regenerate-vulkan-${shaderstem})
	endforeach()
elseif(FTE_ENGINE_RENDERER STREQUAL "vk")
	if(NOT CPP_EXECUTABLE AND NOT GLSL_EXECUTABLE)
		message(FATAL_ERROR "you have selected Vulkan as FTE's rendering backend, but the C preprocessor (cpp) and glslangValidator could not be found.")
	elseif(NOT CPP_EXECUTABLE)
		message(FATAL_ERROR "you have selected Vulkan as FTE's rendering backend, but the C preprocessor (cpp) could not be found.")
	elseif(NOT GLSL_EXECUTABLE)
		message(FATAL_ERROR "you have selected Vulkan as FTE's rendering backend, but glslangValidator could not be found.")
	endif()
else()
	if(NOT CPP_EXECUTABLE AND NOT GLSL_EXECUTABLE)
		message(WARNING "cannot embed Vulkan shader blobs, as the C preprocessor (cpp) and glslangValidator could not be found.")
	elseif(NOT CPP_EXECUTABLE)
		message(WARNING "cannot embed Vulkan shader blobs, as the C preprocessor (cpp) could not be found.")
	elseif(NOT GLSL_EXECUTABLE)
		message(WARNING "cannot embed Vulkan shader blobs, as glslangValidator could not be found.")
	endif()
endif()
endif()

# regenerate bishaders header

if(0)
add_executable(fteqw-generatebuiltinsl
	${FTE_ENGINE_SHADERS_DIR}/generatebuiltinsl.c
)

add_custom_command(
	OUTPUT ${FTE_ENGINE_GL_DIR}/r_bishaders.h
	DEPENDS fteqw-generatebuiltinsl $<TARGET_NAME_IF_EXISTS:fteqw-regenerate-vulkan-blobs>
	COMMAND ${CMAKE_CROSSCOMPILING_EMULATOR} "$<TARGET_FILE:fteqw-generatebuiltinsl>" ${FTE_ENGINE_GL_DIR}/r_bishaders.h
	WORKING_DIRECTORY ${FTE_ENGINE_SHADERS_DIR}
)
add_custom_target(fteqw-regenerate-shaders DEPENDS ${FTE_ENGINE_GL_DIR}/r_bishaders.h)

file(GLOB_RECURSE fte_shader_files LIST_DIRECTORIES FALSE
	"${FTE_ENGINE_SHADERS_DIR}/*.glsl"
	"${FTE_ENGINE_SHADERS_DIR}/*.hlsl"
	"${FTE_ENGINE_SHADERS_DIR}/*.h"
)

foreach(shaderfile IN LISTS fte_shader_files)
	set_property(DIRECTORY APPEND PROPERTY CMAKE_CONFIGURE_DEPENDS ${shaderfile})
endforeach()
endif()

set(FTE_ENGINE_COMMON_SOURCES
	${FTE_ENGINE_GL_DIR}/gl_alias.c
	${FTE_ENGINE_GL_DIR}/gl_hlmdl.c
	${FTE_ENGINE_GL_DIR}/gl_heightmap.c
	${FTE_ENGINE_GL_DIR}/gl_model.c
	${FTE_ENGINE_GL_DIR}/glmod_doom.c

	${FTE_ENGINE_CLIENT_DIR}/m_download.c
	${FTE_ENGINE_CLIENT_DIR}/r_d3.c
	${FTE_ENGINE_CLIENT_DIR}/net_master.c

	${FTE_ENGINE_HTTP_DIR}/httpclient.c
	${FTE_ENGINE_HTTP_DIR}/iwebiface.c

	${FTE_ENGINE_COMMON_DIR}/com_bih.c
	${FTE_ENGINE_COMMON_DIR}/com_mesh.c
	${FTE_ENGINE_COMMON_DIR}/com_phys_bullet.cpp
	${FTE_ENGINE_COMMON_DIR}/com_phys_jolt.cpp
	${FTE_ENGINE_COMMON_DIR}/common.c
	${FTE_ENGINE_COMMON_DIR}/json.c
	${FTE_ENGINE_COMMON_DIR}/cvar.c
	${FTE_ENGINE_COMMON_DIR}/cmd.c
	${FTE_ENGINE_COMMON_DIR}/crc.c
	${FTE_ENGINE_COMMON_DIR}/net_ssl_gnutls.c
	${FTE_ENGINE_COMMON_DIR}/fs.c
	${FTE_ENGINE_COMMON_DIR}/fs_stdio.c
	${FTE_ENGINE_COMMON_DIR}/fs_pak.c
	${FTE_ENGINE_COMMON_DIR}/fs_zip.c
	${FTE_ENGINE_COMMON_DIR}/fs_dzip.c
	${FTE_ENGINE_COMMON_DIR}/fs_xz.c
	${FTE_ENGINE_COMMON_DIR}/mathlib.c
	${FTE_ENGINE_COMMON_DIR}/huff.c
	${FTE_ENGINE_COMMON_DIR}/md4.c
	${FTE_ENGINE_COMMON_DIR}/md5.c
	${FTE_ENGINE_COMMON_DIR}/sha1.c
	${FTE_ENGINE_COMMON_DIR}/sha2.c
	${FTE_ENGINE_COMMON_DIR}/log.c
	${FTE_ENGINE_COMMON_DIR}/net_chan.c
	${FTE_ENGINE_COMMON_DIR}/net_wins.c
	${FTE_ENGINE_COMMON_DIR}/net_ice.c
	${FTE_ENGINE_COMMON_DIR}/zone.c
	${FTE_ENGINE_COMMON_DIR}/qvm.c
	${FTE_ENGINE_COMMON_DIR}/gl_q2bsp.c
	${FTE_ENGINE_COMMON_DIR}/pmove.c
	${FTE_ENGINE_COMMON_DIR}/pmovetst.c
	${FTE_ENGINE_COMMON_DIR}/translate.c
	${FTE_ENGINE_COMMON_DIR}/plugin.c
	${FTE_ENGINE_COMMON_DIR}/q1bsp.c
	${FTE_ENGINE_COMMON_DIR}/q2pmove.c

	${FTE_ENGINE_SERVER_DIR}/world.c
	${FTE_ENGINE_SERVER_DIR}/sv_phys.c
	${FTE_ENGINE_SERVER_DIR}/sv_move.c

	$<$<BOOL:${WIN32}>:${FTE_ENGINE_COMMON_DIR}/fs_win32.c>
	$<$<BOOL:${WIN32}>:${FTE_ENGINE_COMMON_DIR}/net_ssl_winsspi.c>
)

set(FTE_ENGINE_SERVER_SOURCES
	${FTE_ENGINE_SERVER_DIR}/pr_cmds.c
	${FTE_ENGINE_SERVER_DIR}/pr_q1qvm.c
	${FTE_ENGINE_SERVER_DIR}/pr_lua.c
	${FTE_ENGINE_SERVER_DIR}/sv_master.c
	${FTE_ENGINE_SERVER_DIR}/sv_init.c
	${FTE_ENGINE_SERVER_DIR}/sv_main.c
	${FTE_ENGINE_SERVER_DIR}/sv_nchan.c
	${FTE_ENGINE_SERVER_DIR}/sv_ents.c
	${FTE_ENGINE_SERVER_DIR}/sv_send.c
	${FTE_ENGINE_SERVER_DIR}/sv_user.c
	${FTE_ENGINE_SERVER_DIR}/sv_sql.c
	${FTE_ENGINE_SERVER_DIR}/sv_mvd.c
	${FTE_ENGINE_SERVER_DIR}/sv_ccmds.c
	${FTE_ENGINE_SERVER_DIR}/sv_cluster.c
	${FTE_ENGINE_SERVER_DIR}/sv_rankin.c
	${FTE_ENGINE_SERVER_DIR}/sv_chat.c
	${FTE_ENGINE_SERVER_DIR}/sv_demo.c
	${FTE_ENGINE_SERVER_DIR}/net_preparse.c
	${FTE_ENGINE_SERVER_DIR}/savegame.c
	${FTE_ENGINE_SERVER_DIR}/svq2_ents.c
	${FTE_ENGINE_SERVER_DIR}/svq2_game.c

	${FTE_ENGINE_HTTP_DIR}/webgen.c
	${FTE_ENGINE_HTTP_DIR}/ftpserver.c
	${FTE_ENGINE_HTTP_DIR}/httpserver.c
)

set(FTE_ENGINE_PROGS_SOURCES
	${FTE_ENGINE_COMMON_DIR}/pr_bgcmd.c

	${FTE_ENGINE_CLIENT_DIR}/pr_skelobj.c

	${FTE_ENGINE_QCLIB_DIR}/comprout.c
	${FTE_ENGINE_QCLIB_DIR}/hash.c
	${FTE_ENGINE_QCLIB_DIR}/qcc_cmdlib.c
	${FTE_ENGINE_QCLIB_DIR}/qccmain.c
	${FTE_ENGINE_QCLIB_DIR}/qcc_pr_comp.c
	${FTE_ENGINE_QCLIB_DIR}/qcc_pr_lex.c
	${FTE_ENGINE_QCLIB_DIR}/qcd_main.c
	${FTE_ENGINE_QCLIB_DIR}/initlib.c
	${FTE_ENGINE_QCLIB_DIR}/pr_edict.c
	${FTE_ENGINE_QCLIB_DIR}/pr_exec.c
	${FTE_ENGINE_QCLIB_DIR}/pr_multi.c
	${FTE_ENGINE_QCLIB_DIR}/pr_x86.c
	${FTE_ENGINE_QCLIB_DIR}/qcdecomp.c
)

set(FTE_ENGINE_SERVER_ONLY_SOURCES
	$<$<BOOL:${WIN32}>:${FTE_ENGINE_SERVER_DIR}/sv_sys_win.c>
	$<$<BOOL:${WIN32}>:${FTE_ENGINE_COMMON_DIR}/sys_win_threads.c>
	$<$<BOOL:${WIN32}>:${FTE_ENGINE_COMMON_DIR}/net_ssl_winsspi.c>
	$<$<BOOL:${UNIX}>:${FTE_ENGINE_SERVER_DIR}/sv_sys_unix.c>
	$<$<BOOL:${UNIX}>:${FTE_ENGINE_COMMON_DIR}/sys_linux_threads.c>
)

set(FTE_ENGINE_CLIENT_SOURCES
	${FTE_ENGINE_CLIENT_DIR}/textedit.c
	${FTE_ENGINE_CLIENT_DIR}/fragstats.c
	${FTE_ENGINE_CLIENT_DIR}/zqtp.c
	${FTE_ENGINE_CLIENT_DIR}/cl_demo.c
	${FTE_ENGINE_CLIENT_DIR}/cl_ents.c
	${FTE_ENGINE_CLIENT_DIR}/clq2_ents.c
	${FTE_ENGINE_CLIENT_DIR}/cl_input.c
	${FTE_ENGINE_CLIENT_DIR}/in_generic.c
	${FTE_ENGINE_CLIENT_DIR}/cl_main.c
	${FTE_ENGINE_CLIENT_DIR}/cl_parse.c
	${FTE_ENGINE_CLIENT_DIR}/cl_pred.c
	${FTE_ENGINE_CLIENT_DIR}/cl_tent.c
	${FTE_ENGINE_CLIENT_DIR}/cl_cam.c
	${FTE_ENGINE_CLIENT_DIR}/cl_screen.c
	${FTE_ENGINE_CLIENT_DIR}/pr_clcmd.c
	${FTE_ENGINE_CLIENT_DIR}/cl_ignore.c
	${FTE_ENGINE_CLIENT_DIR}/pr_csqc.c
	${FTE_ENGINE_CLIENT_DIR}/console.c
	${FTE_ENGINE_CLIENT_DIR}/image.c
	${FTE_ENGINE_CLIENT_DIR}/image_blp.c
	${FTE_ENGINE_CLIENT_DIR}/image_bmp.c
	${FTE_ENGINE_CLIENT_DIR}/image_dds.c
	${FTE_ENGINE_CLIENT_DIR}/image_exr.c
	${FTE_ENGINE_CLIENT_DIR}/image_hdr.c
	${FTE_ENGINE_CLIENT_DIR}/image_ktx.c
	${FTE_ENGINE_CLIENT_DIR}/image_pbm.c
	${FTE_ENGINE_CLIENT_DIR}/image_pcx.c
	${FTE_ENGINE_CLIENT_DIR}/image_psd.c
	${FTE_ENGINE_CLIENT_DIR}/image_pvr.c
	${FTE_ENGINE_CLIENT_DIR}/image_tga.c
	${FTE_ENGINE_CLIENT_DIR}/image_xcf.c
	${FTE_ENGINE_CLIENT_DIR}/keys.c
	${FTE_ENGINE_CLIENT_DIR}/menu.c
	${FTE_ENGINE_CLIENT_DIR}/m_master.c
	${FTE_ENGINE_CLIENT_DIR}/m_multi.c
	${FTE_ENGINE_CLIENT_DIR}/m_items.c
	${FTE_ENGINE_CLIENT_DIR}/m_options.c
	${FTE_ENGINE_CLIENT_DIR}/m_single.c
	${FTE_ENGINE_CLIENT_DIR}/m_script.c
	${FTE_ENGINE_CLIENT_DIR}/m_native.c
	${FTE_ENGINE_CLIENT_DIR}/m_mp3.c
	${FTE_ENGINE_CLIENT_DIR}/roq_read.c
	${FTE_ENGINE_CLIENT_DIR}/clq2_cin.c
	${FTE_ENGINE_CLIENT_DIR}/r_part.c
	${FTE_ENGINE_CLIENT_DIR}/p_script.c
	${FTE_ENGINE_CLIENT_DIR}/p_null.c
	${FTE_ENGINE_CLIENT_DIR}/p_classic.c
	${FTE_ENGINE_CLIENT_DIR}/r_partset.c
	${FTE_ENGINE_CLIENT_DIR}/renderer.c
	${FTE_ENGINE_CLIENT_DIR}/renderque.c
	${FTE_ENGINE_CLIENT_DIR}/sbar.c
	${FTE_ENGINE_CLIENT_DIR}/skin.c
	${FTE_ENGINE_CLIENT_DIR}/snd_al.c
	${FTE_ENGINE_CLIENT_DIR}/snd_dma.c
	${FTE_ENGINE_CLIENT_DIR}/snd_mem.c
	${FTE_ENGINE_CLIENT_DIR}/snd_mix.c
	${FTE_ENGINE_CLIENT_DIR}/snd_mp3.c
	${FTE_ENGINE_CLIENT_DIR}/snd_ov.c
	${FTE_ENGINE_CLIENT_DIR}/valid.c
	${FTE_ENGINE_CLIENT_DIR}/vid_headless.c
	${FTE_ENGINE_CLIENT_DIR}/view.c
	${FTE_ENGINE_CLIENT_DIR}/wad.c
	${FTE_ENGINE_CLIENT_DIR}/pr_menu.c

	${FTE_ENGINE_HTTP_DIR}/ftpclient.c

	$<$<BOOL:${WIN32}>:${FTE_ENGINE_CLIENT_DIR}/winquake.rc>

	$<$<BOOL:${FTE_ENGINE_USE_SDL}>:${FTE_ENGINE_CLIENT_DIR}/snd_sdl.c>
	$<$<BOOL:${FTE_ENGINE_USE_SDL}>:${FTE_ENGINE_CLIENT_DIR}/cd_sdl.c>
	$<$<BOOL:${FTE_ENGINE_USE_SDL}>:${FTE_ENGINE_CLIENT_DIR}/sys_sdl.c>
	$<$<BOOL:${FTE_ENGINE_USE_SDL}>:${FTE_ENGINE_CLIENT_DIR}/in_sdl.c>
	$<$<BOOL:${FTE_ENGINE_USE_SDL}>:${FTE_ENGINE_GL_DIR}/gl_vidsdl.c>

	$<$<AND:$<NOT:$<BOOL:${FTE_ENGINE_USE_SDL}>>,$<BOOL:${WIN32}>>:${FTE_ENGINE_CLIENT_DIR}/snd_win.c>
	$<$<AND:$<NOT:$<BOOL:${FTE_ENGINE_USE_SDL}>>,$<BOOL:${WIN32}>>:${FTE_ENGINE_CLIENT_DIR}/snd_directx.c>
	$<$<AND:$<NOT:$<BOOL:${FTE_ENGINE_USE_SDL}>>,$<BOOL:${WIN32}>>:${FTE_ENGINE_CLIENT_DIR}/snd_xaudio.c>
	$<$<AND:$<NOT:$<BOOL:${FTE_ENGINE_USE_SDL}>>,$<BOOL:${WIN32}>>:${FTE_ENGINE_CLIENT_DIR}/snd_wasapi.c>
	$<$<AND:$<NOT:$<BOOL:${FTE_ENGINE_USE_SDL}>>,$<BOOL:${WIN32}>>:${FTE_ENGINE_CLIENT_DIR}/cd_win.c>
	$<$<AND:$<NOT:$<BOOL:${FTE_ENGINE_USE_SDL}>>,$<BOOL:${WIN32}>>:${FTE_ENGINE_CLIENT_DIR}/in_win.c>
	$<$<AND:$<NOT:$<BOOL:${FTE_ENGINE_USE_SDL}>>,$<BOOL:${WIN32}>>:${FTE_ENGINE_CLIENT_DIR}/sys_win.c>
	$<$<AND:$<NOT:$<BOOL:${FTE_ENGINE_USE_SDL}>>,$<BOOL:${WIN32}>>:${FTE_ENGINE_COMMON_DIR}/sys_win_threads.c>

	$<$<AND:$<NOT:$<BOOL:${FTE_ENGINE_USE_SDL}>>,$<BOOL:${LINUX}>>:${FTE_ENGINE_GL_DIR}/gl_vidlinuxglx.c>
	$<$<AND:$<NOT:$<BOOL:${FTE_ENGINE_USE_SDL}>>,$<BOOL:${LINUX}>>:${FTE_ENGINE_CLIENT_DIR}/snd_linux.c>
	$<$<AND:$<NOT:$<BOOL:${FTE_ENGINE_USE_SDL}>>,$<BOOL:${LINUX}>>:${FTE_ENGINE_CLIENT_DIR}/sys_linux.c>
	$<$<AND:$<NOT:$<BOOL:${FTE_ENGINE_USE_SDL}>>,$<BOOL:${LINUX}>>:${FTE_ENGINE_COMMON_DIR}/sys_linux_threads.c>

	$<$<AND:$<NOT:$<BOOL:${FTE_ENGINE_USE_SDL}>>,$<BOOL:${KOS}>>:${FTE_ENGINE_CLIENT_DIR}/sys_kos.c>
	$<$<AND:$<NOT:$<BOOL:${FTE_ENGINE_USE_SDL}>>,$<BOOL:${KOS}>>:${FTE_ENGINE_CLIENT_DIR}/cd_null.c>
	$<$<AND:$<NOT:$<BOOL:${FTE_ENGINE_USE_SDL}>>,$<BOOL:${KOS}>>:${FTE_ENGINE_COMMON_DIR}/sys_kos_threads.c>

	$<$<AND:$<NOT:$<BOOL:${FTE_ENGINE_USE_SDL}>>,$<BOOL:${PSP}>>:${FTE_ENGINE_CLIENT_DIR}/sys_psp.c>
	$<$<AND:$<NOT:$<BOOL:${FTE_ENGINE_USE_SDL}>>,$<BOOL:${PSP}>>:${FTE_ENGINE_CLIENT_DIR}/cd_null.c>

	$<$<AND:$<NOT:$<BOOL:${FTE_ENGINE_USE_SDL}>>,$<BOOL:${UNIX}>>:${FTE_ENGINE_CLIENT_DIR}/cd_null.c>

	$<$<AND:$<NOT:$<BOOL:${FTE_ENGINE_USE_SDL}>>,$<BOOL:${WIN32}>>:${FTE_ENGINE_GL_DIR}/gl_vidnt.c>

	$<$<AND:$<NOT:$<BOOL:${FTE_ENGINE_USE_SDL}>>,$<BOOL:${EMSCRIPTEN}>>:${FTE_ENGINE_WEB_DIR}/fs_web.c>
	$<$<AND:$<NOT:$<BOOL:${FTE_ENGINE_USE_SDL}>>,$<BOOL:${EMSCRIPTEN}>>:${FTE_ENGINE_WEB_DIR}/gl_vidweb.c>
	$<$<AND:$<NOT:$<BOOL:${FTE_ENGINE_USE_SDL}>>,$<BOOL:${EMSCRIPTEN}>>:${FTE_ENGINE_WEB_DIR}/sys_web.c>
)

set(FTE_ENGINE_CLIENT_VK_SOURCES
	${FTE_ENGINE_VK_DIR}/vk_init.c
	${FTE_ENGINE_VK_DIR}/vk_backend.c
)

set(FTE_ENGINE_CLIENT_GL_SOURCES
	${FTE_ENGINE_GL_DIR}/gl_draw.c
	${FTE_ENGINE_GL_DIR}/gl_backend.c
	${FTE_ENGINE_GL_DIR}/gl_rmain.c
	${FTE_ENGINE_GL_DIR}/gl_rmisc.c
	${FTE_ENGINE_GL_DIR}/gl_rsurf.c
	${FTE_ENGINE_GL_DIR}/gl_screen.c
	${FTE_ENGINE_GL_DIR}/gl_bloom.c
	${FTE_ENGINE_GL_DIR}/gl_vidcommon.c
)

set(FTE_ENGINE_CLIENT_D3DGL_SOURCES
	${FTE_ENGINE_GL_DIR}/gl_font.c
	${FTE_ENGINE_GL_DIR}/gl_ngraph.c
	${FTE_ENGINE_GL_DIR}/gl_shader.c
	${FTE_ENGINE_GL_DIR}/gl_shadow.c
	${FTE_ENGINE_GL_DIR}/gl_rlight.c
	${FTE_ENGINE_GL_DIR}/gl_warp.c
	${FTE_ENGINE_GL_DIR}/ltface.c

	${FTE_ENGINE_CLIENT_DIR}/r_surf.c
	${FTE_ENGINE_CLIENT_DIR}/r_2d.c
)

set(FTE_ENGINE_CLIENT_D3D_SOURCES
	${FTE_ENGINE_D3D_DIR}/d3d8_backend.c
	${FTE_ENGINE_D3D_DIR}/d3d8_image.c
	${FTE_ENGINE_D3D_DIR}/vid_d3d8.c
	${FTE_ENGINE_D3D_DIR}/d3d_backend.c
	${FTE_ENGINE_D3D_DIR}/d3d_image.c
	${FTE_ENGINE_D3D_DIR}/d3d_shader.c
	${FTE_ENGINE_D3D_DIR}/vid_d3d.c
	${FTE_ENGINE_D3D_DIR}/d3d11_backend.c
	${FTE_ENGINE_D3D_DIR}/d3d11_image.c
	${FTE_ENGINE_D3D_DIR}/d3d11_shader.c
	${FTE_ENGINE_D3D_DIR}/vid_d3d11.c
)

set(FTE_ENGINE_CLIENT_SW_SOURCES
	${FTE_ENGINE_SW_DIR}/sw_rast.c
	${FTE_ENGINE_SW_DIR}/sw_backend.c
	${FTE_ENGINE_SW_DIR}/sw_image.c
	$<$<BOOL:${FTE_ENGINE_USE_SDL}>:${FTE_ENGINE_SW_DIR}/sw_vidsdl.c>
	$<$<AND:$<NOT:$<BOOL:${FTE_ENGINE_USE_SDL}>>,$<BOOL:${WIN32}>>:${FTE_ENGINE_SW_DIR}/sw_vidwin.c>
	$<$<AND:$<NOT:$<BOOL:${FTE_ENGINE_USE_SDL}>>,$<BOOL:${DJGPP}>>:${FTE_ENGINE_SW_DIR}/sw_viddos.c>
)

set(FTE_ENGINE_CLIENT_PVR_SOURCES
	${FTE_ENGINE_PVR_DIR}/pvr_backend.c
	${FTE_ENGINE_PVR_DIR}/pvr_image.c
	${FTE_ENGINE_PVR_DIR}/pvr_rast.c
	${FTE_ENGINE_PVR_DIR}/pvr_vid.c
)

if(FTE_ENGINE_CLIENT)
	add_executable(fteqw WIN32
		${FTE_ENGINE_COMMON_SOURCES}
		${FTE_ENGINE_SERVER_SOURCES}
		${FTE_ENGINE_CLIENT_SOURCES}
		${FTE_ENGINE_PROGS_SOURCES}
		${FTE_ENGINE_CLIENT_VK_SOURCES}
		${FTE_ENGINE_CLIENT_GL_SOURCES}
		${FTE_ENGINE_CLIENT_D3DGL_SOURCES}
		${FTE_ENGINE_CLIENT_D3D_SOURCES}
		${FTE_ENGINE_CLIENT_SW_SOURCES}
		${FTE_ENGINE_CLIENT_PVR_SOURCES}
	)
	fte_add_common(fteqw)
	target_compile_options(fteqw
		PRIVATE
			$<$<AND:$<BOOL:${EMSCRIPTEN}>,$<C_COMPILER_ID:GNU,Clang>,$<CONFIG:Debug>>:-gsource-map>
	)
	target_compile_definitions(fteqw
		PRIVATE
			$<$<BOOL:${FTE_ENGINE_USE_SDL}>:FTE_SDL>
			$<$<AND:$<BOOL:${FTE_ENGINE_USE_SDL}>,$<EQUAL:${FTE_ENGINE_SDL_VERSION_MAJOR},3>>:FTE_SDL3>
			$<$<STREQUAL:${FTE_ENGINE_RENDERER},pvr>:PVRQUAKE>
			$<$<STREQUAL:${FTE_ENGINE_RENDERER},gl>:GLQUAKE>
			$<$<STREQUAL:${FTE_ENGINE_RENDERER},vk>:VKQUAKE>
			$<$<STREQUAL:${FTE_ENGINE_RENDERER},sw>:SWQUAKE>
			$<$<STREQUAL:${FTE_ENGINE_RENDERER},d3d8>:D3D8QUAKE>
			$<$<STREQUAL:${FTE_ENGINE_RENDERER},d3d9>:D3D9QUAKE>
			$<$<STREQUAL:${FTE_ENGINE_RENDERER},d3d11>:D3D9QUAKE>
			$<$<STREQUAL:${FTE_ENGINE_RENDERER},d3d11>:D3D11QUAKE>
			$<$<BOOL:${EMSCRIPTEN}>:FTE_TARGET_WEB>
			$<$<BOOL:${EMSCRIPTEN}>:OMIT_QCC>
			$<$<BOOL:${EMSCRIPTEN}>:GL_STATIC>
			$<$<BOOL:${FTE_ENGINE_USE_DXVK}>:AVAIL_DXVK>
			$<$<BOOL:${FTE_ENGINE_USE_INTERNAL_BULLET}>:USE_INTERNAL_BULLET>
			$<$<BOOL:${FTE_ENGINE_USE_INTERNAL_JOLT}>:USE_INTERNAL_JOLT>
			$<$<BOOL:${FTE_ENGINE_USE_INTERNAL_ODE}>:ODE_STATIC>
			$<$<BOOL:${FTE_ENGINE_USE_INTERNAL_ODE}>:USE_INTERNAL_ODE>
	)
	target_include_directories(fteqw
		PRIVATE
			${FTE_ENGINE_ROOT_DIR}
			${FTE_ENGINE_COMMON_DIR}
			${FTE_ENGINE_CLIENT_DIR}
			${FTE_ENGINE_SERVER_DIR}
			${FTE_ENGINE_QCLIB_DIR}
			${FTE_ENGINE_GL_DIR}
			$<$<AND:$<BOOL:${FTE_ENGINE_USE_DXVK}>,$<BOOL:${LINUX}>>:${DXVK_INCLUDE_DIR}>
			${ZLIB_INCLUDE_DIRS}
			$<$<BOOL:${FTE_ENGINE_USE_INTERNAL_BULLET}>:${bullet_SOURCE_DIR}/src>
	)
	target_link_libraries(fteqw
		PRIVATE
			${ZLIB_LIBRARIES}
			$<$<BOOL:${FTE_ENGINE_USE_SQL}>:sqlite3>
			$<TARGET_NAME_IF_EXISTS:Math::Math>
			$<TARGET_NAME_IF_EXISTS:freetype>
			$<TARGET_NAME_IF_EXISTS:Ogg::ogg>
			$<TARGET_NAME_IF_EXISTS:vorbis>
			$<TARGET_NAME_IF_EXISTS:vorbisfile>
			$<TARGET_NAME_IF_EXISTS:PNG::PNG>
			$<$<AND:$<BOOL:${FTE_ENGINE_USE_SDL}>,$<EQUAL:${FTE_ENGINE_SDL_VERSION_MAJOR},1>>:SDL::SDL>
			$<$<AND:$<BOOL:${FTE_ENGINE_USE_SDL}>,$<EQUAL:${FTE_ENGINE_SDL_VERSION_MAJOR},2>>:SDL2::SDL2>
			$<$<AND:$<BOOL:${FTE_ENGINE_USE_SDL}>,$<EQUAL:${FTE_ENGINE_SDL_VERSION_MAJOR},3>>:SDL3::SDL3>
			$<$<AND:$<NOT:$<BOOL:${EMSCRIPTEN}>>,$<STREQUAL:${FTE_ENGINE_RENDERER},gl>>:OpenGL::GL>
			$<$<AND:$<NOT:$<BOOL:${EMSCRIPTEN}>>,$<STREQUAL:${FTE_ENGINE_RENDERER},vk>>:Vulkan::Vulkan>
			$<$<BOOL:${WIN32}>:ws2_32>
			$<$<BOOL:${WIN32}>:winmm>
			$<$<BOOL:${WIN32}>:ole32>
			$<$<AND:$<NOT:$<BOOL:${FTE_ENGINE_USE_SDL}>>,$<BOOL:${WIN32}>>:dxguid>
			$<$<BOOL:${FTE_ENGINE_USE_INTERNAL_BULLET}>:BulletDynamics>
			$<$<BOOL:${FTE_ENGINE_USE_INTERNAL_BULLET}>:BulletCollision>
			$<$<BOOL:${FTE_ENGINE_USE_INTERNAL_BULLET}>:LinearMath>
			$<$<BOOL:${FTE_ENGINE_USE_INTERNAL_JOLT}>:Jolt>
			$<$<BOOL:${FTE_ENGINE_USE_INTERNAL_ODE}>:ODE>
	)
	target_link_options(fteqw
		PRIVATE
			$<$<BOOL:${EMSCRIPTEN}>:--pre-js ${FTE_ENGINE_WEB_DIR}/prejs.js>
			$<$<BOOL:${EMSCRIPTEN}>:--js-library ${FTE_ENGINE_WEB_DIR}/ftejslib.js>
			$<$<BOOL:${EMSCRIPTEN}>:-sLEGACY_GL_EMULATION=0>
			$<$<BOOL:${EMSCRIPTEN}>:-sNO_FILESYSTEM=1>
			$<$<BOOL:${EMSCRIPTEN}>:-sFILESYSTEM=0>
			$<$<BOOL:${EMSCRIPTEN}>:-sALLOW_MEMORY_GROWTH=1>
			$<$<BOOL:${EMSCRIPTEN}>:-sMAX_WEBGL_VERSION=2>
			$<$<BOOL:${EMSCRIPTEN}>:-sTOTAL_STACK=5MB>
			$<$<BOOL:${EMSCRIPTEN}>:-sERROR_ON_UNDEFINED_SYMBOLS=1>
			$<$<BOOL:${EMSCRIPTEN}>:-sTOTAL_MEMORY=268435456>
	)
	set_target_properties(fteqw
		PROPERTIES
			LIBRARY_OUTPUT_DIRECTORY $<1:${FTE_INSTALL_PREFIX}>
			RUNTIME_OUTPUT_DIRECTORY $<1:${FTE_INSTALL_PREFIX}>
			SUFFIX ${FTE_EXECUTABLE_SUFFIX}
			OUTPUT_NAME ${FTE_ENGINE_CLIENT_NAME}
	)
	# add_dependencies(fteqw fteqw-regenerate-shaders)
	if(PSP)
		create_pbp_file(
			TARGET fteqw
			ICON_PATH NULL
			BACKGROUND_PATH NULL
			PREVIEW_PATH NULL
			TITLE "fteqw"
		)
	endif()
endif()

if(FTE_ENGINE_SERVER)
	add_executable(fteqw-sv
		${FTE_ENGINE_COMMON_SOURCES}
		${FTE_ENGINE_SERVER_SOURCES}
		${FTE_ENGINE_PROGS_SOURCES}
		${FTE_ENGINE_SERVER_ONLY_SOURCES}
	)
	fte_add_common(fteqw-sv)
	target_compile_definitions(fteqw-sv
		PRIVATE
			SERVERONLY
	)
	target_include_directories(fteqw-sv
		PRIVATE
			${FTE_ENGINE_ROOT_DIR}
			${FTE_ENGINE_COMMON_DIR}
			${FTE_ENGINE_CLIENT_DIR}
			${FTE_ENGINE_QCLIB_DIR}
			${FTE_ENGINE_GL_DIR}
			${FTE_ENGINE_SERVER_DIR}
			${ZLIB_INCLUDE_DIRS}
	)
	target_link_libraries(fteqw-sv
		PRIVATE
			${ZLIB_LIBRARIES}
			$<TARGET_NAME_IF_EXISTS:Math::Math>
			$<$<BOOL:${WIN32}>:ws2_32>
			$<$<BOOL:${WIN32}>:winmm>
	)
	set_target_properties(fteqw-sv
		PROPERTIES
			LIBRARY_OUTPUT_DIRECTORY $<1:${FTE_INSTALL_PREFIX}>
			RUNTIME_OUTPUT_DIRECTORY $<1:${FTE_INSTALL_PREFIX}>
			SUFFIX ${FTE_EXECUTABLE_SUFFIX}
			OUTPUT_NAME ${FTE_ENGINE_SERVER_NAME}
	)
endif()

# this is the old client-only engine code, i can't be bothered to fix it at the moment --erysdren
if(0)
	add_executable(fteqw-cl WIN32
		${FTE_ENGINE_COMMON_SOURCES}
		${FTE_ENGINE_SERVER_SOURCES}
		${FTE_ENGINE_CLIENT_SOURCES}
		${FTE_ENGINE_PROGS_SOURCES}
		${FTE_ENGINE_CLIENT_VK_SOURCES}
		${FTE_ENGINE_CLIENT_GL_SOURCES}
		${FTE_ENGINE_CLIENT_D3DGL_SOURCES}
		${FTE_ENGINE_CLIENT_D3D_SOURCES}
		${FTE_ENGINE_CLIENT_SW_SOURCES}
		${FTE_ENGINE_CLIENT_PVR_SOURCES}
	)
	fte_add_common(fteqw-cl)
	target_compile_definitions(fteqw-cl
		PRIVATE
			CLIENTONLY
			$<$<BOOL:${FTE_ENGINE_USE_SDL}>:FTE_SDL>
			$<$<AND:$<BOOL:${FTE_ENGINE_USE_SDL}>,$<EQUAL:${FTE_ENGINE_SDL_VERSION_MAJOR},3>>:FTE_SDL3>
			$<$<STREQUAL:${FTE_ENGINE_RENDERER},gl>:GLQUAKE>
			$<$<STREQUAL:${FTE_ENGINE_RENDERER},vk>:VKQUAKE>
			$<$<STREQUAL:${FTE_ENGINE_RENDERER},sw>:SWQUAKE>
			$<$<STREQUAL:${FTE_ENGINE_RENDERER},d3d8>:D3D8QUAKE>
			$<$<STREQUAL:${FTE_ENGINE_RENDERER},d3d9>:D3D9QUAKE>
			$<$<STREQUAL:${FTE_ENGINE_RENDERER},d3d11>:D3D9QUAKE>
			$<$<STREQUAL:${FTE_ENGINE_RENDERER},d3d11>:D3D11QUAKE>
	)
	target_include_directories(fteqw-cl
		PRIVATE
			${FTE_ENGINE_ROOT_DIR}
			${FTE_ENGINE_COMMON_DIR}
			${FTE_ENGINE_CLIENT_DIR}
			${FTE_ENGINE_QCLIB_DIR}
			${FTE_ENGINE_GL_DIR}
			${ZLIB_INCLUDE_DIRS}
	)
	target_link_libraries(fteqw-cl
		PRIVATE
			${ZLIB_LIBRARIES}
			$<TARGET_NAME_IF_EXISTS:Math::Math>
			$<TARGET_NAME_IF_EXISTS:Freetype::Freetype>
			$<$<EQUAL:${FTE_ENGINE_SDL_VERSION_MAJOR},1>:SDL::SDL>
			$<$<EQUAL:${FTE_ENGINE_SDL_VERSION_MAJOR},2>:SDL2::SDL2>
			$<$<EQUAL:${FTE_ENGINE_SDL_VERSION_MAJOR},3>:SDL3::SDL3>
			$<$<STREQUAL:${FTE_ENGINE_RENDERER},gl>:OpenGL::GL>
			$<$<STREQUAL:${FTE_ENGINE_RENDERER},vk>:Vulkan::Vulkan>
	)
	set_target_properties(fteqw-cl
		PROPERTIES
			LIBRARY_OUTPUT_DIRECTORY $<1:${FTE_INSTALL_PREFIX}>
			RUNTIME_OUTPUT_DIRECTORY $<1:${FTE_INSTALL_PREFIX}>
			SUFFIX ${FTE_EXECUTABLE_SUFFIX}
	)
endif()
