#include "script_component.hpp"

class CfgPatches {
    class ADDON {

        // Meta information for editor
        name = ADDON_NAME;
        author = ECSTRING(main,author);
        authors[] = {"Rebel", "Facel", "Panimala", "OverlordZorn [CVO]", "prisonerMO", "Apricot_ale"};
        
        url = ECSTRING(main,url);

        VERSION_CONFIG;

        // Addon Specific Information
        // Minimum compatible version. When the game's version is lower, pop-up warning will appear when launching the game.
        requiredVersion = REQUIRED_VERSION;

        // Required addons, used for setting load order.
        // When any of the addons is missing, pop-up warning will appear when launching the game.
        requiredAddons[] = {"cigs_main", "cba_main", "cba_common"};

        // Optional. If this is 1, if any of requiredAddons[] entry is missing in your game the entire config will be ignored and return no error (but in rpt) so useful to make a compat Mod (Since Arma 3 2.14)
        skipWhenMissingDependencies = 1;
        
        // List of objects (CfgVehicles classes) contained in the addon. Important also for Zeus content (units and groups)
        units[] = { QPVAR(matchesItem), QPVAR(lighterItem), QPVAR(matches_huntingItem), QPVAR(matchbookItem), QPVAR(lighter_cheapItem), QPVAR(lighter_cricketItem) };

        // List of weapons (CfgWeapons classes) contained in the addon.
        weapons[] = {};

    };
};

#include "CfgFunctions.hpp"
#include "XEH\CfgXEH.hpp"

#include "CfgSounds.hpp"
#include "CfgVehicles.hpp"

#include "CfgMagazines.hpp"

#include "CfgEditorCategories.hpp"
#include "CfgEditorSubcategories.hpp"

#include "ui\inspect.hpp"
