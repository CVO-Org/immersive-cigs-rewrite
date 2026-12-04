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
        // The Spearhead 1944 factions are defined in WW2_SPE_Core_c_Core_c.
        requiredAddons[] = { "cigs_main", "WW2_SPE_Core_c_Core_c", "WW2_SPE_Assets_c_Characters_Americans_U1_c_US_Army", "WW2_SPE_Assets_c_Characters_Americans_c_US_Airforce", "WW2_SPE_Assets_c_Characters_Americans_c_US_Army", "WW2_SPE_Assets_c_Characters_Core_c", "WW2_SPE_Assets_c_Characters_Frenchs_c_FR_FFI", "WW2_SPE_Assets_c_Characters_Frenchs_c_FR_Late", "WW2_SPE_Assets_c_Characters_Germans_U1_c_GER_FSJ", "WW2_SPE_Assets_c_Characters_Germans_U1_c_GER_Sturmtroopers", "WW2_SPE_Assets_c_Characters_Germans_U1_c_GER_Wehrmacht", "WW2_SPE_Assets_c_Characters_Germans_c_GER_Sturmtroopers", "WW2_SPE_Assets_c_Characters_Germans_c_GER_Wehrmacht", "WW2_SPE_Assets_c_Characters_Americans_U1_c_US_Airborne", "WW2_SPE_Assets_c_Characters_Americans_c_US_Rangers" };

        // Skip this addon without an error when the CDLC isn't loaded.
        skipWhenMissingDependencies = 1;

        // List of objects (CfgVehicles classes) contained in the addon. Important also for Zeus content (units and groups)
        units[] = {};

        // List of weapons (CfgWeapons classes) contained in the addon.
        weapons[] = {};

    };
};

#include "CfgFactionClasses.hpp"
#include "CfgVehicles.hpp"
