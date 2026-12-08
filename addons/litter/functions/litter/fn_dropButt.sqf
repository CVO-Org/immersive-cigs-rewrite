#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Lays a butt on the ground in front of the unit, as an object of its own: one of the four ground objects of the
* butt's shape (cigs_litter_butt_<shape>_<n>, the shape from the item's model butt_<shape>_1.p3d), turned at random,
* flat on the floor or ground under it, with the brand's texture. Taking it (ACE or the scroll wheel, #458) gives the
* brand's butt back.
*
* Arguments:
* 0: Unit <OBJECT>
* 1: Butt item class name <STRING>
*
* Return Value:
* The object, or objNull when the item has no ground object (not a butt model) or the unit is in a vehicle <OBJECT>
*
* Example:
* [player, "cigs_marlboro_butt"] call cigs_litter_fnc_dropButt
*
* Public: No
*/

params ["_unit", "_item"];

if (!isNull objectParent _unit) exitWith { objNull };

private _cfg = configFile >> "CfgWeapons" >> _item;
private _parts = toLower getText (_cfg >> "model") splitString "\";
if (_parts isEqualTo []) exitWith { objNull };
private _file = _parts select -1;
private _shape = _file regexReplace ["^butt_(.+)_[0-9]+\.p3d$", "$1"];
if (_shape isEqualTo _file) exitWith { objNull };

// how many ground objects the shape has (cigs_litter_butt_<shape>_1 .. _n), counted once per shape
if (isNil QGVAR(variants)) then { GVAR(variants) = createHashMap };
private _count = GVAR(variants) getOrDefault [_shape, -1];
if (_count < 0) then {
    _count = 0;
    while { isClass (configFile >> "CfgVehicles" >> format [QGVAR(butt_%1_%2), _shape, _count + 1]) } do { _count = _count + 1 };
    GVAR(variants) set [_shape, _count];
};
if (_count == 0) exitWith { objNull };

// in front of the unit, a bit to either side; on the floor or ground under that spot
private _spot = _unit getRelPos [0.25 + random 0.35, -60 + random 120];
private _from = [_spot select 0, _spot select 1, (getPosASL _unit select 2) + 0.5];
private _hit = lineIntersectsSurfaces [_from, _from vectorAdd [0, 0, -3], _unit, objNull, true, 1, "GEOM", "NONE"];
private _posASL = AGLToASL [_spot select 0, _spot select 1, 0];
private _up = surfaceNormal _spot;
if (_hit isNotEqualTo []) then {
    _posASL = (_hit select 0) select 0;
    _up = (_hit select 0) select 1;
};

private _object = createVehicle [format [QGVAR(butt_%1_%2), _shape, 1 + floor random _count], [0, 0, 0], [], 0, "CAN_COLLIDE"];
private _angle = random 360;
private _right = [sin _angle, cos _angle, 0] vectorCrossProduct _up;
_object setVectorDirAndUp [vectorNormalized (_up vectorCrossProduct _right), _up];
_object setPosASL _posASL;

{ _object setObjectTextureGlobal [_forEachIndex, _x] } forEach getArray (_cfg >> "hiddenSelectionsTextures");
{ _object setObjectMaterialGlobal [_forEachIndex, _x] } forEach getArray (_cfg >> "hiddenSelectionsMaterials");

_object setVariable [QPVAR(item), _item, true];
// when it was dropped, for a later "investigate" action (#456)
_object setVariable [QGVAR(droppedAt), serverTime, true];
// the server keeps it under the cap and the lifetime
[QGVAR(buttDropped), [_object]] call CBA_fnc_serverEvent;
_object
