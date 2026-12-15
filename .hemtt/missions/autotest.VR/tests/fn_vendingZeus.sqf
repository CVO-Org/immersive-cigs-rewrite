/*
* Author: Zorn
* The vending machines' Zeus windows, opened the way Zeus opens them (BIS_fnc_showCuratorAttributes: a double-click on a
* machine, a module just placed) - the only way in without ZEN. Opens the Zeus interface, reads the machine window's
* three tabs, changes the price and the stock and confirms with OK; then both modules. Ends back in the player's view.
*
* Arguments:
* None
*
* Return Value:
* Tests <ARRAY>
*
* Example:
* [["vendingZeus"]] spawn autotest_fnc_runAll;
*
* Public: No
*/

// cigs_vending_zeus script_component.hpp and defaults_defines.hpp
#define IDC_TABS 94590
#define IDC_CONFIGURE 94600
#define IDC_BRANDS 94620
#define IDC_STOCK 94640
#define IDC_STOCK_SLIDERS 95000
#define IDC_DEFAULTS 95300
#define ROW_PRICE 9

// the open window that has this control
#define WINDOW(IDC) (allDisplays select { !isNull (_x displayCtrl IDC) } param [0, displayNull])

[
    ["Zeus opens, with or without ZEN", {
        params ["_ctx"];
        private _zen = isClass (configFile >> "CfgPatches" >> "zen_context_menu");
        [format ["ZEN loaded: %1", _zen]] call autotest_fnc_log;
        ["the ZEN part is only there with ZEN", isClass (configFile >> "CfgPatches" >> "cigs_vending_compat_zen"), _zen] call autotest_fnc_checkEqual;

        private _curator = allCurators param [0, objNull];
        ["the mission has a Zeus module", !isNull _curator] call autotest_fnc_check;
        if (isNull (getAssignedCuratorLogic player)) then { player assignCurator _curator };
        ["the player is Zeus", [{ !isNull (getAssignedCuratorLogic player) }, 5] call autotest_fnc_waitFor] call autotest_fnc_check;

        openCuratorInterface;
        ["the interface opens", [{ !isNull findDisplay 312 }, 10] call autotest_fnc_waitFor] call autotest_fnc_check;

        private _machine = createVehicle ["cigs_vending_machine_pole", player getPos [12, 90], [], 0, "CAN_COLLIDE"];
        _ctx set ["machine", _machine];
        ["the machine is set up", [{ _machine getVariable ["cigs_vending_slots", []] isNotEqualTo [] }, 10] call autotest_fnc_waitFor] call autotest_fnc_check;
    }],

    ["Double-click on a machine: the window, its tabs, OK applies price and stock", {
        params ["_ctx"];
        private _machine = _ctx getOrDefault ["machine", objNull];
        // the entity itself, not [entity] as on the wiki: the function takes an array for a waypoint
        _machine call BIS_fnc_showCuratorAttributes;
        private _open = [{ !isNull WINDOW(IDC_TABS) }, 5] call autotest_fnc_waitFor;
        ["the window opens", _open] call autotest_fnc_check;
        if !(_open) exitWith {};
        uiSleep 0.5;

        private _display = WINDOW(IDC_TABS);
        private _pages = [IDC_CONFIGURE, IDC_BRANDS, IDC_STOCK] apply { _display displayCtrl _x };
        ["Configure comes first", _pages apply { ctrlShown _x }, [true, false, false]] call autotest_fnc_checkEqual;
        {
            ["tab", [_display, _x]] call cigs_vending_zeus_fnc_initWindow;
            private _tab = _x;
            [format ["tab %1 shows its page", _x], _pages apply { ctrlShown _x }, [0, 1, 2] apply { _x == _tab }] call autotest_fnc_checkEqual;
        } forEach [1, 2, 0];

        (_display displayCtrl (IDC_CONFIGURE + 1 + ROW_PRICE)) sliderSetPosition 2.5;
        (_display displayCtrl IDC_STOCK_SLIDERS) sliderSetPosition 3;
        // true = a full click: without it the window closes, but the button's ButtonClick (it saves the values) never runs
        (_display displayCtrl 1) ctrlActivate true;
        ["OK closes the window", [{ isNull WINDOW(IDC_TABS) }, 5] call autotest_fnc_waitFor] call autotest_fnc_check;
        [{ _machine getVariable ["cigs_vending_price", 0] == 2.5 && { (_machine getVariable ["cigs_vending_stock", []]) param [0, -9] == 3 } }, 3] call autotest_fnc_waitFor;
        ["the price is set", _machine getVariable ["cigs_vending_price", 0], 2.5] call autotest_fnc_checkEqual;
        ["column 1 has 3 packs", (_machine getVariable ["cigs_vending_stock", []]) param [0, -9], 3] call autotest_fnc_checkEqual;
        ["column 2 keeps its stock", (_machine getVariable ["cigs_vending_stock", []]) param [1, -9], 10] call autotest_fnc_checkEqual;
    }],

    ["Modules: Configure Vending Machine on a machine, Global Defaults", {
        params ["_ctx"];
        private _machine = _ctx getOrDefault ["machine", objNull];
        private _group = createGroup sideLogic;

        private _module = _group createUnit ["cigs_vending_zeus_moduleMachine", getPosATL _machine, [], 0, "CAN_COLLIDE"];
        // what Zeus sets when a module is placed on an object (curatorCanAttach)
        _module setVariable ["bis_fnc_curatorAttachObject_object", _machine, true];
        _module call BIS_fnc_showCuratorAttributes;
        ["Configure Vending Machine opens the same window", [{ !isNull WINDOW(IDC_TABS) }, 5] call autotest_fnc_waitFor] call autotest_fnc_check;
        uiSleep 0.5;
        WINDOW(IDC_TABS) closeDisplay 2;
        ["its module deletes itself", [{ isNull _module }, 5] call autotest_fnc_waitFor] call autotest_fnc_check;

        private _class = configName (("getText (_x >> 'curatorInfoType') == 'cigs_vending_zeus_RscDisplayDefaults'" configClasses (configFile >> "CfgVehicles")) param [0, configNull]);
        private _defaults = _group createUnit [_class, getPosATL player, [], 0, "CAN_COLLIDE"];
        _defaults call BIS_fnc_showCuratorAttributes;
        ["Global Defaults opens its window", [{ !isNull WINDOW(IDC_DEFAULTS) }, 5] call autotest_fnc_waitFor, _class] call autotest_fnc_check;
        uiSleep 0.5;
        WINDOW(IDC_DEFAULTS) closeDisplay 2;
        [{ isNull _defaults }, 3] call autotest_fnc_waitFor;
        deleteVehicle _defaults;
        deleteGroup _group;
    }],

    ["Clean up", {
        params ["_ctx"];
        deleteVehicle (_ctx getOrDefault ["machine", objNull]);
        (findDisplay 312) closeDisplay 2;
        ["back in the player's view", [{ isNull findDisplay 312 }, 5] call autotest_fnc_waitFor] call autotest_fnc_check;
    }]
]
