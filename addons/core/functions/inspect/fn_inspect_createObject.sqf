#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Creates the enlarged copy of an item for the inspect view (#571), only on this machine: its longest side about 1 m,
* its middle at the given position, standing upright with its front to the south (worn items: pointing north).
* Models many brands share take their look from the item's hiddenSelectionsTextures. A simple object only takes textures
* when it's made from a class, so these models have one: cigs_inspect_<model file name> (addons\base\inspect.hpp).
*
* Arguments:
* 0: Item <STRING>
* 1: Position of the middle <ARRAY> (ASL)
*
* Return Value:
* The object, objNull when the model has no size <OBJECT>
*
* Example:
* ["cigs_marlboro_cig0", getPosASL player vectorAdd [0, 0, 60]] call cigs_core_fnc_inspect_createObject
*
* Public: No
*/

params [ ["_item", "", [""]], ["_centre", [0, 0, 0], [[]], 3] ];

private _cfg = _item call CBA_fnc_getItemConfig;
private _model = getText (_cfg >> "model");
private _file = (_model splitString "\/") select -1;
private _class = format [QPVAR(inspect_%1), (_file splitString ".") param [0, ""]];
private _hasClass = isClass (configFile >> "CfgVehicles" >> _class);

private _object = createSimpleObject [[_model, _class] select _hasClass, _centre, true];
if (_hasClass) then {
    { _object setObjectTexture  [_forEachIndex, _x] } forEach getArray (_cfg >> "hiddenSelectionsTextures");
    { _object setObjectMaterial [_forEachIndex, _x] } forEach getArray (_cfg >> "hiddenSelectionsMaterials");
};

(0 boundingBoxReal _object) params ["_min", "_max"];
private _longest = selectMax (_max vectorDiff _min);
if (_longest < 0.001) exitWith {
    deleteVehicle _object;
    objNull
};
private _scale = 1 / _longest;
private _middle = ((_min vectorAdd _max) vectorMultiply 0.5) vectorMultiply _scale;

([ [[0, 0, 1], [0, -1, 0]], [[0, 1, 0], [0, 0, 1]] ] select ([_item] call FUNC(inspect_isWorn))) params ["_dir", "_up"];
private _side = _dir vectorCrossProduct _up;
private _offset = (_side vectorMultiply (_middle select 0)) vectorAdd (_dir vectorMultiply (_middle select 1)) vectorAdd (_up vectorMultiply (_middle select 2));

// the scale last: turning or moving the object resets it
_object setVectorDirAndUp [_dir, _up];
_object setPosWorld (_centre vectorDiff _offset);
_object setObjectScale _scale;

_object
