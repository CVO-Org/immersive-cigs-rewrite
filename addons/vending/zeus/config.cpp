#include "script_component.hpp"

// Vending machines in Zeus, with or without ZEN: two modules (category Immersive Cigs - Vending Machines), placed on
// a machine, open a window for it.
// - "Configure": its appearance and payment settings and a Restock field
// - "Brands": what each column sells (Global Default, Regional, International, Random, Empty, a brand)
// The same windows open from ZEN's context menu (cigs_vending_compat_zen), and double-clicking a machine opens Configure
// (with ZEN too: ZEN opens a class's own window when it has one).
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

        // Required addons, used for setting load order. A3_Ui_F_Curator: Bohemia's attributes window the windows build
        // on. A3_Modules_F_Curator: the modules' base class.
        requiredAddons[] = { QUOTE(ADDON), "A3_Ui_F_Curator", "A3_Modules_F_Curator" };

        // List of objects (CfgVehicles classes) contained in the addon. Important also for Zeus content (units and groups)
        units[] = { QGVAR(moduleConfigure), QGVAR(moduleBrands) };

        // List of weapons (CfgWeapons classes) contained in the addon.
        weapons[] = {};

    };
};

#include "CfgFunctions.hpp"

// Where Bohemia's attribute framework finds the windows' and the field groups' scripts (ui\*.sqf)
class CfgScriptPaths {
    SUBADDON = QUOTE(\MAINPREFIX\PREFIX\addons\COMPONENT\SUBCOMPONENT\ui\);
};

// the Zeus module category, the same name as the CBA settings' (Immersive Cigs - Vending Machines)
class CfgFactionClasses {
    class NO_CATEGORY;
    class GVAR(category): NO_CATEGORY {
        displayName = CSTRING(set_cat);
        side = 7;
        priority = 2;
    };
};

class CfgVehicles {
    // An empty object's double-click window is its curatorInfoTypeEmpty. curatorInfoType stays: Zeus would open that
    // window (filterAttributes = 0) every time a machine is placed.
    class Static;
    class EGVAR(vending,machine_base): Static {
        curatorInfoTypeEmpty = QGVAR(RscDisplayConfigure);
    };

    class Logic;
    class Module_F: Logic {};
    // A module only carries the window: placed on a machine, it attaches to it (curatorCanAttach) and Zeus opens its
    // window (curatorInfoType, filterAttributes = 0). It deletes itself when the window closes. Zeus only (scope = 1):
    // 3DEN has the machine's own attributes.
    class GVAR(module): Module_F {
        scope = 1;
        scopeCurator = 1;
        side = 7;
        category = QGVAR(category);
        icon = QPATHTOEF(core,data\UI\light_cig.paa);
        portrait = QPATHTOEF(core,data\UI\light_cig.paa);
        function = "";
        isGlobal = 0;
        isTriggerActivated = 0;
        is3DEN = 0;
        curatorCanAttach = 1;
    };
    class GVAR(moduleConfigure): GVAR(module) {
        scopeCurator = 2;
        displayName = CSTRING(zeus_configure);
        curatorInfoType = QGVAR(RscDisplayConfigure);
    };
    class GVAR(moduleBrands): GVAR(module) {
        scopeCurator = 2;
        displayName = CSTRING(zeus_brands);
        curatorInfoType = QGVAR(RscDisplayBrands);
    };
};

#include "ui.hpp"
