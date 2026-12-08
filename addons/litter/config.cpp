#include "script_component.hpp"

// Litter (#456): what's left after smoking. A finished cigarette becomes its brand's butt, a half-smoked one stays
// itself; each goes on the ground or into the pocket, as the player's settings say. The butt items themselves are
// declared by each brand (BUTT() in main\script_macros_cigs.hpp, base class in base\cigs_hmd.hpp); on the ground a
// butt is an object of its own (CfgVehicles.hpp), one of four variants of its shape. Field-stripping a butt leaves
// a filter or a papirosa tube (CfgWeapons.hpp). A unit that catches fire while smoking keeps a burned-up one in the
// slot (CfgGlasses.hpp, CfgWeapons.hpp).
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
        requiredAddons[] = { "cba_main", "cigs_main", "cigs_base", "cigs_core" };

        skipWhenMissingDependencies = 1;

        units[] = {
            QGVAR(buttObject),
            QGVAR(butt_filter_1), QGVAR(butt_filter_2), QGVAR(butt_filter_3), QGVAR(butt_filter_4),
            QGVAR(butt_slim_1), QGVAR(butt_slim_2), QGVAR(butt_slim_3), QGVAR(butt_slim_4),
            QGVAR(butt_filterless_1), QGVAR(butt_filterless_2), QGVAR(butt_filterless_3), QGVAR(butt_filterless_4),
            QGVAR(butt_papirosa_1), QGVAR(butt_papirosa_2), QGVAR(butt_papirosa_3), QGVAR(butt_papirosa_4),
            QGVAR(butt_cigar_1), QGVAR(butt_cigar_2), QGVAR(butt_cigar_3), QGVAR(butt_cigar_4)
        };
        weapons[] = { QGVAR(strippedFilter), QGVAR(strippedTube), QGVAR(burnedCig_nv), QGVAR(burnedCigar_nv) };
    };
};

#include "CfgFunctions.hpp"
#include "CfgVehicles.hpp"
#include "CfgGlasses.hpp"
#include "CfgWeapons.hpp"
#include "XEH\CfgXEH.hpp"
