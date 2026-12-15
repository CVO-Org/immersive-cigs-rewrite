#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Step 1 at a vending machine: insert a coin. Where the unit is local: takes one of the items the machine accepts
* (cigs_vending_fnc_getPayItems) from the unit's inventory, the given one or else the one of the smallest value the
* unit carries, and asks the server to add its value to the machine's credit (cigs_vending_fnc_insertCoin_server).
* Nothing happens on a free machine.
*
* Hook: cigs_vending_onPayment <CODE>, when defined, replaces taking the item (for money systems). It runs here,
* where the unit is local, with [unit, machine, item]; return true when the unit paid (the credit goes up by the item's
* value), a number to add that much credit instead, anything else when not (nothing happens; tell the player why from
* the hook). Without a given item the hook gets the accepted item of the smallest value.
*
* Arguments:
* 0: Unit <OBJECT>
* 1: Machine <OBJECT>
* 2: Item class <STRING> (default: "" = the smallest accepted item the unit carries)
*
* Return Value:
* Paid <BOOL>
*
* Example:
* [player, cursorObject] call cigs_vending_fnc_insertCoin
*
* Public: Yes
*/

params [["_unit", objNull, [objNull]], ["_machine", objNull, [objNull]], ["_item", "", [""]]];

if (isNull _machine || { !local _unit } || { !alive _unit }) exitWith { false };

private _accepted = _machine call FUNC(getPayItems);
if (_accepted isEqualTo []) exitWith { false };

private _hook = missionNamespace getVariable QGVAR(onPayment);
if (!isNil "_hook") exitWith {
    if (_item isEqualTo "") then { _item = _accepted select 0 select 0 };
    private _paid = [_unit, _machine, _item] call _hook;
    private _value = switch (true) do {
        case (_paid isEqualTo true): { ((_accepted select { (_x select 0) == _item }) param [0, ["", 1]]) select 1 };
        case (_paid isEqualType 0): { _paid };
        default { 0 };
    };
    if (TO_CENTS(_value) < 1) exitWith { false };
    // the item goes into the machine's coin pool only when the unit paid with it
    [QGVAR(EH_insert), [_machine, _unit, _value, ["", _item] select (_paid isEqualTo true)]] call CBA_fnc_serverEvent;
    true
};

// what the unit carries of the accepted items; without a choice the smallest one
private _carried = (items _unit) + (magazines _unit);
private _usable = _accepted select { (_x select 0) in _carried && { _item isEqualTo "" || { (_x select 0) == _item } } };
if (_usable isEqualTo []) exitWith {
    private _name = _machine call FUNC(getCurrency);
    [QEGVAR(core,EH_notify), [format [LLSTRING(noItem), _name], 1]] call CBA_fnc_localEvent;
    false
};

(_usable select 0) params ["_class", "_value"];
if (isClass (configFile >> "CfgMagazines" >> _class)) then { _unit removeMagazine _class } else { _unit removeItem _class };
[QGVAR(EH_insert), [_machine, _unit, _value, _class]] call CBA_fnc_serverEvent;
true
