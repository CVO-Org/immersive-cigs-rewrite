#include "..\..\script_component.hpp"

/*
* Author: Zorn
* This function adds the CBA Context Menu for each item.
*
* Arguments:
*
* Return Value:
* None
*
* Example:
* ['something', player] call prefix_component_fnc_functionname
*
* Public: No
*/


// Take from Pack
[
    "#All"                                      // item - Classname or itemType or wildcard
    ,["CONTAINER"]                              // Slots - STRING or ARRAY of Strings
    ,LLSTRING(takeFromPack)                   // Display Name - STRING or ARRAY of Strings - [displayName, Tooltip]
    ,[]                                         // Text Color
    ,QPATHTOF(data\ui\take_cig.paa)             // Icon path
    ,[                                          // condition - CODE or ARRAY of Code [_conditionEnable, _conditionShow] - Arguments: params ["_unit", "_container", "_item", "_slot", "_params"];
        {
            params ["_unit", "_container", "_item", "_slot", "_params"];
            getNumber (configFile >> "CfgMagazines" >> _item >> QPVAR(isPack)) == 1
        },
        {
            params ["_unit", "_container", "_item", "_slot", "_params"];
            getNumber (configFile >> "CfgMagazines" >> _item >> QPVAR(isPack)) == 1
        }
    ],
    {                          // statement - CODE - Arguments: params ["_unit", "_container", "_item", "_slot", "_params"];
        params ["_unit", "_container", "_item", "_slot", "_params"];
        [_unit, _item, _slot] call FUNC(takeFromPack);
        _unit action ["Gear", objNull];
        false
    }
] call CBA_fnc_addItemContextMenuOption;


// Start Smoking
[
    "#All"                      // item - Classname or itemType or wildcard
    ,["GOGGLES", "HMD"]         // Slots - STRING or ARRAY of Strings
    ,[LLSTRING(start_cig_own), LLSTRING(start_cig_own_desc)]    // Display Name - STRING or ARRAY of Strings - [displayName, Tooltip]
    ,[]                         // Text Color
    ,QPATHTOF(data\ui\light_cig.paa)                // Icon path
    ,[                          // condition - CODE or ARRAY of Code [_conditionEnable, _conditionShow] - Arguments: params ["_unit", "_container", "_item", "_slot", "_params"];
        {
            params ["_unit", "_container", "_item", "_slot", "_params"];
            [_unit] call FUNC(canStartSmoking) && { [_unit] call FUNC(hasLighter) }
        },{
            params ["_unit", "_container", "_item", "_slot", "_params"];
            private _hasCig = switch (_slot) do {
                case "GOGGLES": { getNumber (configFile >> "CfgGlasses" >> _item >> QPVAR(isSmokable)) == 1 };
                case "HMD":     { getNumber (configFile >> "CfgWeapons" >> _item >> QPVAR(isSmokable)) == 1 };
                default { false };
            };
            _hasCig && { [_unit] call FUNC(canStartSmoking) };
        }
    ],
    {                          // statement - CODE or ARRAY of Code [_conditionEnable, _conditionShow] - Arguments: params ["_unit", "_container", "_item", "_slot", "_params"];
        params ["_unit", "_container", "_item", "_slot", "_params"];

        //(findDisplay 602) closeDisplay 2;
        [_unit] call FUNC(start_cig);
    }
] call CBA_fnc_addItemContextMenuOption;


// Stop Smoking
[
    "#All"                      // item - Classname or itemType or wildcard
    ,["GOGGLES", "HMD"]         // Slots - STRING or ARRAY of Strings
    ,LLSTRING(stop_cig)    // Display Name - STRING or ARRAY of Strings - [displayName, Tooltip]
    ,[]                         // Text Color
    ,QPATHTOF(data\ui\light_cig.paa)                // Icon path
    ,[                          // condition - CODE or ARRAY of Code [_conditionEnable, _conditionShow] - Arguments: params ["_unit", "_container", "_item", "_slot", "_params"];
        {
            params ["_unit", "_container", "_item", "_slot", "_params"];
            [_unit] call FUNC(canStopSmoking);
        },
        {
            params ["_unit", "_container", "_item", "_slot", "_params"];
            [_unit] call FUNC(canStopSmoking)
            &&
            {
                switch (_slot) do {
                    case "GOGGLES": { getNumber (configFile >> "CfgGlasses" >> _item >> QPVAR(isSmokable)) == 1 };
                    case "HMD":     { getNumber (configFile >> "CfgWeapons" >> _item >> QPVAR(isSmokable)) == 1 };
                    default { false };
                }
            }
        }
    ],
    {                          // statement - CODE - Arguments: params ["_unit", "_container", "_item", "_slot", "_params"];
        params ["_unit", "_container", "_item", "_slot", "_params"];
        [_unit] call FUNC(stop_cig);
        false
    }
] call CBA_fnc_addItemContextMenuOption;


// Start Smoking
[
    "#All"                      // item - Classname or itemType or wildcard
    ,["GOGGLES", "HMD"]         // Slots - STRING or ARRAY of Strings
    ,[LLSTRING(sucking_start), LLSTRING(sucking_start_desc)]    // Display Name - STRING or ARRAY of Strings - [displayName, Tooltip]
    ,[]                         // Text Color
    ,QPATHTOF(data\ui\pop_consume.paa)                // Icon path
    ,[                          // condition - CODE or ARRAY of Code [_conditionEnable, _conditionShow] - Arguments: params ["_unit", "_container", "_item", "_slot", "_params"];
        {
            params ["_unit", "_container", "_item", "_slot", "_params"];
            [_unit] call FUNC(canStartSucking);
        },{
            params ["_unit", "_container", "_item", "_slot", "_params"];
            [_unit] call FUNC(canStartSucking)
            &&
            {
                switch (_slot) do {
                    case "GOGGLES": { getNumber (configFile >> "CfgGlasses" >> _item >> QPVAR(isSuckable)) == 1 };
                    case "HMD":     { getNumber (configFile >> "CfgWeapons" >> _item >> QPVAR(isSuckable)) == 1 };
                    default { false };
                }
            };
        }
    ],
    {                          // statement - CODE or ARRAY of Code [_conditionEnable, _conditionShow] - Arguments: params ["_unit", "_container", "_item", "_slot", "_params"];
        params ["_unit", "_container", "_item", "_slot", "_params"];

        //(findDisplay 602) closeDisplay 2;
        [_unit] call FUNC(start_suck);
    }
] call CBA_fnc_addItemContextMenuOption;

// Stop Sucking
[
    "#All"                      // item - Classname or itemType or wildcard
    ,["GOGGLES", "HMD"]         // Slots - STRING or ARRAY of Strings
    ,LLSTRING(sucking_stop)    // Display Name - STRING or ARRAY of Strings - [displayName, Tooltip]
    ,[]                         // Text Color
    ,QPATHTOF(data\ui\pop_consume.paa)                // Icon path
    ,[                          // condition - CODE or ARRAY of Code [_conditionEnable, _conditionShow] - Arguments: params ["_unit", "_container", "_item", "_slot", "_params"];
        {
            params ["_unit", "_container", "_item", "_slot", "_params"];
            [_unit] call FUNC(canStopSucking);
        },
        {
            params ["_unit", "_container", "_item", "_slot", "_params"];
            [_unit] call FUNC(canStopSucking)
            &&
            {
                switch (_slot) do {
                    case "GOGGLES": { getNumber (configFile >> "CfgGlasses" >> _item >> QPVAR(isSuckable)) == 1 };
                    case "HMD":     { getNumber (configFile >> "CfgWeapons" >> _item >> QPVAR(isSuckable)) == 1 };
                    default { false };
                }
            }
        }
    ],
    {                          // statement - CODE - Arguments: params ["_unit", "_container", "_item", "_slot", "_params"];
        params ["_unit", "_container", "_item", "_slot", "_params"];
        [_unit] call FUNC(stop_suck);
        false
    }
] call CBA_fnc_addItemContextMenuOption;

// Convert between facewear and NVG item - equipped and in containers, not while smoking/sucking
{
    _x params ["_slots", "_cfgFrom", "_displayName"];
    [
        "#All"
        ,_slots
        ,_displayName
        ,[]
        ,QPATHTOF(data\ui\take_cig.paa)
        ,[
            {
                params ["_unit"];
                _unit getVariable [QPVAR(isConsuming), false] isEqualTo false
            },
            {
                params ["_unit", "_container", "_item", "_slot", "_params"];
                _params params ["_cfgFrom"];
                getNumber (configFile >> _cfgFrom >> _item >> QPVAR(isSmokable)) == 1
                ||
                { getNumber (configFile >> _cfgFrom >> _item >> QPVAR(isSuckable)) == 1 }
            }
        ]
        ,{
            params ["_unit", "_container", "_item", "_slot", "_params"];
            [_unit, _container, _item, _slot] call FUNC(convertItem);
            false
        }
        ,true       // Consumes the original item
        ,[_cfgFrom]
    ] call CBA_fnc_addItemContextMenuOption;
} forEach [
    [ ["GOGGLES"],   "CfgGlasses", [LLSTRING(convert_toHMD),     LLSTRING(convert_toHMD_desc)]     ],
    [ ["HMD"],       "CfgWeapons", [LLSTRING(convert_toGoggles), LLSTRING(convert_toGoggles_desc)] ],
    [ ["CONTAINER"], "CfgGlasses", LLSTRING(convert_toHMD)     ],
    [ ["CONTAINER"], "CfgWeapons", LLSTRING(convert_toGoggles) ]
];

// On the cigarette being smoked: light the next one from it (from the inventory or a pack)
[
    "#All"
    ,["GOGGLES", "HMD"]
    ,[LLSTRING(chain_light), LLSTRING(chain_light_desc)]
    ,[]
    ,QPATHTOF(data\ui\light_cig.paa)
    ,[
        {
            params ["_unit"];
            [_unit] call FUNC(canChainLight)
        },
        {
            params ["_unit", "_container", "_item", "_slot", "_params"];
            [_unit] call FUNC(canChainLight)
            &&
            { _slot isEqualTo (_unit getVariable QPVAR(loopData) get "itemType") }
        }
    ]
    ,{
        params ["_unit"];
        [_unit] call FUNC(chainLight);
        false
    }
] call CBA_fnc_addItemContextMenuOption;

// Inspect: a close-up 3D view of any of the mod's items (#571). The inventory closes first, it would lie over the view
[
    "#All"
    ,["ALL"]
    ,[LLSTRING(inspect), LLSTRING(inspect_desc)]
    ,[]
    ,"\a3\ui_f\data\igui\cfg\simpleTasks\types\search_ca.paa"
    ,[
        {
            params ["_unit"];
            lifeState _unit in ["HEALTHY", "INJURED"]
        },
        {
            params ["", "", "_item"];
            [_item] call FUNC(canInspect)
        }
    ]
    ,{
        params ["_unit", "", "_item"];
        (findDisplay 602) closeDisplay 2;
        [
            { isNull findDisplay 602 },
            { _this call FUNC(inspect) },
            [_unit, _item],
            2
        ] call CBA_fnc_waitUntilAndExecute;
        false
    }
] call CBA_fnc_addItemContextMenuOption;
