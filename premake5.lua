-- RecastNavigation as two static libraries, mirroring the upstream CMake targets with default options
-- (32-bit dtPolyRef, no DT_VIRTUAL_QUERYFILTER):
--   "Detour" = Detour + DetourCrowd + DetourTileCache: navmesh queries, crowds, obstacles. The runtime links it.
--   "Recast" = Recast: voxelisation and navmesh building. Only the editor baker (and the tests) link it.
-- DebugUtils, RecastDemo and Tests are not built.
--
-- Projects call UseDetour() (runtime) and/or UseRecast() (bake code) for include folders and libraries.

local root = _SCRIPT_DIR

DetourIncludeDirs =
{
    root .. "/Detour/Include",
    root .. "/DetourCrowd/Include",
    root .. "/DetourTileCache/Include",
}
RecastIncludeDir = root .. "/Recast/Include"

function UseDetour()
    includedirs(DetourIncludeDirs)
    links { "Detour" }
end

function UseRecast()
    includedirs { RecastIncludeDir }
    links { "Recast" }
end

local function RecastProjectSettings()
    kind "StaticLib"
    language "C++"
    cppdialect "C++17"
    staticruntime "on"

    targetdir("%{wks.location}/bin/" .. outputdir .. "/%{prj.name}")
    objdir("%{wks.location}/bin-int/" .. outputdir .. "/%{prj.name}")

    filter "system:windows"
        systemversion "latest"

    filter "configurations:Debug"
        runtime "Debug"
        symbols "on"

    filter "configurations:Release or configurations:Dist"
        runtime "Release"
        optimize "on"
        defines { "NDEBUG" } -- turns rcAssert/dtAssert off, as CMake's Release does
    filter {}
end

project "Detour"
    RecastProjectSettings()

    files
    {
        root .. "/Detour/Include/*.h",
        root .. "/Detour/Source/*.cpp",
        root .. "/DetourCrowd/Include/*.h",
        root .. "/DetourCrowd/Source/*.cpp",
        root .. "/DetourTileCache/Include/*.h",
        root .. "/DetourTileCache/Source/*.cpp",
    }
    includedirs(DetourIncludeDirs)

project "Recast"
    RecastProjectSettings()

    files
    {
        root .. "/Recast/Include/*.h",
        root .. "/Recast/Source/*.cpp",
    }
    includedirs { RecastIncludeDir }
