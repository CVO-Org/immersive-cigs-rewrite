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
        units[] = { QGVAR(machine_wall), QGVAR(machine_pole), QGVAR(moduleDefaults) };

        // List of weapons (CfgWeapons classes) contained in the addon.
        weapons[] = {};

        magazines[] = { QGVAR(coin) };

    };
};

#include "CfgFunctions.hpp"
#include "CfgEditorSubcategories.hpp"
#include "CfgVehicles.hpp"
#include "CfgMagazines.hpp"
#include "CfgSounds.hpp"
#include "Cfg3DEN.hpp"
#include "XEH\CfgXEH.hpp"
#include "ui\view.hpp"

// What the machines sell and accept (#459). Mods add to it from their own config (requiredAddons: cigs_vending).
class ADDON {
    // The global list: with the terrain's packs (cigs_terrainPacks), the pool a machine on "Terrain + global" picks
    // from at random. Packs that aren't loaded or have no pack object (cigs_base_packObject) are left out.
    packs[] = {
        "cigs_marlboro_cigpack",
        "cigs_camel_cigpack",
        "cigs_parliament_cigpack",
        "cigs_newport_cigpack",
        "cigs_lambert_butler_cigpack",
        "cigs_american_spirit_cigpack"
    };

    // Items a machine can take as payment: the choices of the CBA setting "Payment item". One class per item
    // (a CfgMagazines or CfgWeapons class), mods add theirs: class cigs_vending { class payItems { class my_coin {}; }; };
    // value: how much credit one insert gives (default 1). group: items of the same group are one currency, a machine
    // that asks for one of them takes all of them (cigs_vending_fnc_getPayItems). No group: only the item itself.
    class payItems {
        class GVAR(coin) {
            value = 1;
            group = QGVAR(coin);
        };
    };

    // What an item costs at a machine whose Price is 0 ("price of each item", cigs_vending_fnc_getItemPrice), when
    // neither the mission (cigs_vending_prices) nor the item's own cigs_vending_price says: <item> = 3;
    // Not listed: 1.
    class prices {};

    #include "names.hpp"
};
