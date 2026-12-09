#include "..\..\script_component.hpp"

/*
* Author: Zorn
* PostInit Function for the Eating of cigarettes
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

// Start Smoking
[
    "#All"                      // item - Classname or itemType or wildcard
    ,["GOGGLES", "HMD"]         // Slots - STRING or ARRAY of Strings
    ,[LLSTRING(eat_cig), LLSTRING(eat_cig_desc)]    // Display Name - STRING or ARRAY of Strings - [displayName, Tooltip]
    ,[]                         // Text Color
    ,QPATHTOF(data\ui\eat_cig.paa)                        // Icon path
    ,[                          // condition - CODE or ARRAY of Code [_conditionEnable, _conditionShow] - Arguments: params ["_unit", "_container", "_item", "_slot", "_params"];
        {
            params ["_unit", "_container", "_item", "_slot", "_params"];
            [_unit] call FUNC(canEat)
        },{
            params ["_unit", "_container", "_item", "_slot", "_params"];
            private _hasCig = switch (_slot) do {
                case "GOGGLES": { getNumber (configFile >> "CfgGlasses" >> _item >> QPVAR(isSmokable)) == 1 || { getNumber (configFile >> "CfgGlasses" >> _item >> QPVAR(isSuckable)) == 1 } };
                case "HMD":     { getNumber (configFile >> "CfgWeapons" >> _item >> QPVAR(isSmokable)) == 1 || { getNumber (configFile >> "CfgWeapons" >> _item >> QPVAR(isSuckable)) == 1 } };
                default { false };
            };
            _hasCig && { [_unit] call FUNC(canEat) };
        }
    ],
    {
        // statement - CODE or ARRAY of Code [_conditionEnable, _conditionShow] - Arguments: params ["_unit", "_container", "_item", "_slot", "_params"];
        params ["_unit", "_container", "_item", "_slot", "_params"];

        // CBA removes the item itself (consume, below)
        [_unit, _item, _slot, false] call FUNC(eatCig);
    },
    true    // Consumes Item on Action
] call CBA_fnc_addItemContextMenuOption;
