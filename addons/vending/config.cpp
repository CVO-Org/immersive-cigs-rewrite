#include "script_component.hpp"

class CfgPatches {
    class ADDON {

        // Meta information for editor
        name = ADDON_NAME;
        author = ECSTRING(main,author);
        authors[] = {"OverlordZorn [CVO]"};

        url = ECSTRING(main,url);

        VERSION_CONFIG;

        // Addon Specific Information
        // Minimum compatible version. When the game's version is lower, pop-up warning will appear when launching the game.
        requiredVersion = REQUIRED_VERSION;

        // Required addons, used for setting load order.
        // The brands are only here for the default window textures of the placeable machines.
        requiredAddons[] = { "cba_main", "cigs_main", "cigs_core", "cigs_base", "cigs_marlboro", "cigs_camel", "cigs_matelot", "cigs_parliament", "cigs_nil", "cigs_kosmos", "cigs_ernte_23", "cigs_sobranie" };

        // Optional. If this is 1, if any of requiredAddons[] entry is missing in your game the entire config will be ignored and return no error (but in rpt) so useful to make a compat Mod (Since Arma 3 2.14)
        skipWhenMissingDependencies = 1;

        // List of objects (CfgVehicles classes) contained in the addon. Important also for Zeus content (units and groups)
        units[] = { QGVAR(machine_wall), QGVAR(machine_pole) };

        // List of weapons (CfgWeapons classes) contained in the addon.
        weapons[] = {};

    };
};

#include "CfgFunctions.hpp"
#include "CfgEditorSubcategories.hpp"
#include "CfgVehicles.hpp"
