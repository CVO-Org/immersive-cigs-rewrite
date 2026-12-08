#include "script_component.hpp"

// Scripting API: thin public functions (cigs_api_fnc_*) around the internal ones, so the internals can keep changing.
// Documented in docs\api.md. The unit variables cigs_api_block* and the cigs_api_* events carry the same prefix.
class CfgPatches {
    class ADDON {

        // Meta information for editor
        name = ADDON_NAME;
        author = ECSTRING(main,author);
        authors[] = { "OverlordZorn [CVO]" };

        url = ECSTRING(main,url);

        VERSION_CONFIG;

        // Minimum compatible version. When the game's version is lower, pop-up warning will appear when launching the game.
        requiredVersion = REQUIRED_VERSION;

        // Required addons, used for setting load order.
        requiredAddons[] = { "cba_main", "cigs_main", "cigs_core", "cigs_ai" };

        skipWhenMissingDependencies = 1;

        units[] = {};
        weapons[] = {};
    };
};

#include "CfgFunctions.hpp"
