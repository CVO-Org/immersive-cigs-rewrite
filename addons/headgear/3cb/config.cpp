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
        // The addons that define the headgear classes below and their parents (3CB Factions).
        requiredAddons[] = { "cigs_main", "A3_Characters_F", "UK3CB_Factions_ANP_B", "UK3CB_Factions_APD_B", "UK3CB_Factions_APD_I", "UK3CB_Factions_APD_O", "UK3CB_Factions_ARD_B", "UK3CB_Factions_ARD_I", "UK3CB_Factions_ARD_O", "UK3CB_Factions_CSAT_A_O", "UK3CB_Factions_Headgear", "UK3CB_Factions_KRG_B", "UK3CB_Factions_KRG_I", "UK3CB_Factions_KRG_O", "UK3CB_Factions_TKA_I", "UK3CB_Factions_TKA_O", "UK3CB_Factions_TPD_B", "UK3CB_Factions_TPD_I", "UK3CB_Factions_TPD_O", "rhs_c_troops", "rhsusf_c_troops" };

        // Skip this addon without an error when the mod isn't loaded.
        skipWhenMissingDependencies = 1;

        // List of objects (CfgVehicles classes) contained in the addon. Important also for Zeus content (units and groups)
        units[] = {};

        // List of weapons (CfgWeapons classes) contained in the addon.
        weapons[] = {};

    };
};

#include "CfgWeapons.hpp"
