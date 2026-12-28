#include "script_component.hpp"

class CfgPatches {
    class SUBADDON {
        addonRootClass = QUOTE(ADDON);

        // Meta information for editor
        name = SUBADDON_NAME;
        author = ECSTRING(main,author);
        authors[] = { "OverlordZorn [CVO]" };

        url = ECSTRING(main,url);

        VERSION_CONFIG;

        // Addon Specific Information
        // Minimum compatible version. When the game's version is lower, pop-up warning will appear when launching the game.
        requiredVersion = REQUIRED_VERSION;

        // Required addons, used for setting load order.
        // The Antistasi faction templates (configFile >> "A3A" >> "Templates") are defined in A3A_core.
        requiredAddons[] = { "cigs_main", "A3A_core" };

        // Skip this addon without an error when the mod isn't loaded.
        skipWhenMissingDependencies = 1;

        // Antistasi Ultimate: the Ultimate version { major, minor } this addon is declared compatible with.
        // Ultimate lists every addon that requires one of its addons as an "extender" and shows a warning at mission start,
        // unless this matches its own major and minor version (A3A_fnc_validateExtenderCompat). Antistasi itself ignores it.
        // Has to be raised with every major or minor release of Ultimate, see #578.
        A3A_compatibility[] = { 12, 4 };

        // List of objects (CfgVehicles classes) contained in the addon. Important also for Zeus content (units and groups)
        units[] = {};

        // List of weapons (CfgWeapons classes) contained in the addon.
        weapons[] = {};

    };
};

#include "CfgFunctions.hpp"
#include "cigs_ai_compats.hpp"
#include "CfgA3A.hpp"
