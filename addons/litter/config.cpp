#include "script_component.hpp"

// Litter (#456): what's left after smoking. A finished cigarette becomes its brand's butt, a half-smoked one stays
// itself; each goes on the ground or into the pocket, as the player's settings say. The butt items themselves are
// declared by each brand (BUTT() in main\script_macros_cigs.hpp, base class in base\cigs_hmd.hpp).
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
        requiredAddons[] = { "cba_main", "cigs_main", "cigs_core" };

        skipWhenMissingDependencies = 1;

        units[] = {};
        weapons[] = {};
    };
};

#include "CfgFunctions.hpp"
#include "XEH\CfgXEH.hpp"
