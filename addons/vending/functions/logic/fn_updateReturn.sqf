#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Server: shows what lies in a vending machine's coin return cup (#546, cigs_vending_returnCup): one object per piece,
* up to the machine's returnShown (cigs_vending_returnShown), in the cup at the memory point return_cup. Each piece's
* object: its changeObject in cigs_vending >> payItems, else the coin (cigs_vending_coinObject). Only to look at:
* the cup's own action takes the change (cigs_vending_fnc_takeChange).
*
* Arguments:
* 0: Machine <OBJECT>
*
* Return Value:
* None
*
* Example:
* _machine call cigs_vending_fnc_updateReturn
*
* Public: No
*/

params [["_machine", objNull, [objNull]]];

if (!isServer || { isNull _machine }) exitWith {};

{ deleteVehicle _x } forEach (_machine getVariable [VAR_RETURN_OBJECTS, []]);

private _change = _machine getVariable [VAR_RETURN, []];
private _shown = (count _change) min getNumber (configOf _machine >> QGVAR(returnShown));
private _root = configFile >> QUOTE(ADDON) >> "payItems";
private _cup = _machine selectionPosition ["return_cup", "Memory"];
private _objects = [];
for "_i" from 0 to (_shown - 1) do {
    private _item = (_change select _i) select 0;
    private _class = getText (_root >> _item >> "changeObject");
    if (_class isEqualTo "" || { !isClass (configFile >> "CfgVehicles" >> _class) }) then { _class = QGVAR(coinObject) };
    private _object = createVehicle [_class, [0, 0, 0], [], 0, "CAN_COLLIDE"];
    // two side by side (the second a little further forward), the next ones on top of them, each a little turned
    private _offset = [[-0.011, 0, 0], [0.011, 0.004, 0]] select (_i mod 2);
    private _height = 0.0005 + (floor (_i / 2)) * 0.0022 - ((boundingBoxReal _object) select 0 select 2);
    _object setDir ((getDir _machine) + _i * 47);
    _object setPosWorld (_machine modelToWorldWorld (_cup vectorAdd _offset vectorAdd [0, 0, _height]));
    _objects pushBack _object;
};
_machine setVariable [VAR_RETURN_OBJECTS, _objects];
