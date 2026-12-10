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
        // When any of the addons is missing, pop-up warning will appear when launching the game.
        requiredAddons[] = { "cba_main", "cigs_main", "cigs_core", "cigs_base", "ace_tagging" };

        // Optional. If this is 1, if any of requiredAddons[] entry is missing in your game the entire config will be ignored and return no error (but in rpt) so useful to make a compat Mod (Since Arma 3 2.14)
        skipWhenMissingDependencies = 1;
        
        // List of objects (CfgVehicles classes) contained in the addon. Important also for Zeus content (units and groups)
        units[] = { "cigs_lighter_zippo_raven_brassObject", "cigs_lighter_zippo_raven_blackObject" };

        // List of weapons (CfgWeapons classes) contained in the addon.
        weapons[] = { "CVO_SpraypaintWhite", "CVO_SpraypaintBlack", "CVO_SpraypaintRed" };

        // List of magazines (CfgMagazines classes) contained in the addon.
        magazines[] = { "cigs_lighter_zippo_raven_brass", "cigs_lighter_zippo_raven_black" };

    };
};

#include "CfgFunctions.hpp"
#include "ACE_Tags.hpp"
#include "CfgSounds.hpp"
#include "CfgWeapons.hpp"
#include "CfgMagazines.hpp"
#include "CfgVehicles.hpp"
#include "CfgKits.hpp"
#include "XEH\CfgXEH.hpp"
