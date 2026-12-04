#include "script_component.hpp"

// Headgear that covers the mouth (#429): cigs_coversMouth = 1 on the headgear (CfgWeapons) and facewear (CfgGlasses)
// classes of a mod or CDLC. With it on, nothing goes into the mouth and nothing can be smoked (cigs_core_fnc_isMouthCovered).
// One subaddon per mod or CDLC (a subfolder with its own config.cpp and CfgPatches class, as ACE does with its compats):
// each one requires its mod and is skipped without an error when the mod isn't loaded (skipWhenMissingDependencies).
// The classes come from tools\headgear-faces.ps1, which writes the config from in-game pictures. This root addon has
// no content of its own.

class CfgPatches {
    class ADDON {

        // Meta information for editor
        name = ADDON_NAME;
        author = ECSTRING(main,author);
        authors[] = { "OverlordZorn [CVO]" };

        url = ECSTRING(main,url);

        VERSION_CONFIG;

        // Addon Specific Information
        // Minimum compatible version. When the game's version is lower, pop-up warning will appear when launching the game.
        requiredVersion = REQUIRED_VERSION;

        // Required addons, used for setting load order.
        requiredAddons[] = { "cigs_main" };

        // List of objects (CfgVehicles classes) contained in the addon. Important also for Zeus content (units and groups)
        units[] = {};

        // List of weapons (CfgWeapons classes) contained in the addon.
        weapons[] = {};

    };
};
