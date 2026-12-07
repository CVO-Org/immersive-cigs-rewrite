#include "..\..\script_component.hpp"

/*
* Author: Zorn
* FNC to handle the SlotItemChanged Event Handler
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

params ["_unit"];

// One handler per unit: the previous one stays when the loop was stopped another way (put out, chain lighting)
private _oldId = _unit getVariable QPVAR(SlotItemChanged_EH_ID);
if (!isNil "_oldId") then { _unit removeEventHandler ["SlotItemChanged", _oldId]; };

private _id = _unit addEventHandler [
    "SlotItemChanged",
    {
        params ["_unit", "_name", "_slot", "_assigned", "_weapon"];

        // Define Remove Eventhandler Codeblock
        private _rm_eh = { _unit removeEventHandler [_thisEvent, _thisEventHandler]; _unit setVariable [QPVAR(SlotItemChanged_EH_ID), nil]; };

        // Check if unit is not consuming
        if ( _unit getVariable [QPVAR(isConsuming), false] isEqualTo false ) exitWith _rm_eh;

        private _loopData = _unit getVariable QPVAR(loopData);

        // Translate Slot Number, Exit if not relevant
        _slot = switch (_slot) do {
            case 603: { "GOGGLES" };
            case 616: { "HMD" };
            default { nil };
        };
        if (isNil "_slot") exitWith {};

        // Get Data
        private _itemType  = _loopData get "itemType";
        private _itemClass = _loopData get "itemClass";

        // Check if the player removed the smoking item. The event can come a frame late: after a cigarette was put out
        // and the next one of the same class lit (chain lighting), the slot holds the smoked item again - keep going.
        private _inSlotNow = [hmd _unit, goggles _unit] select (_slot isEqualTo "GOGGLES");
        private _stopConsuming = _slot isEqualTo _itemType && { _inSlotNow isNotEqualTo _itemClass } && {
            [_name isEqualTo _itemClass, _name isNotEqualTo _itemClass] select _assigned
        };

        if (_stopConsuming) then {
            _unit setVariable [QPVAR(isConsuming), false, true];    // drop_cig sees the item is no longer in its slot and leaves it where the player put it
            call _rm_eh;
        };
    }
];

_unit setVariable [QPVAR(SlotItemChanged_EH_ID), _id];
