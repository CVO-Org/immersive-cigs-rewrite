#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Works out what a vending machine sells, one pack class per column, from its 3DEN attributes:
* - Pack source "Terrain + global" (0): the terrain's packs (cigs_ai_fnc_getTerrainPacks) and the global list
*   (cigs_vending >> packs[]), at random. A terrain without an entry: the global list only.
* - "Custom" (1): the custom list (cigs_vending_customPacks, classnames separated by commas, spaces or new lines),
*   in order. A shorter list repeats, extra entries are left out. An empty or unusable list falls back to 0.
* - "Custom + terrain + global" (2): at random from all of them.
* Packs that aren't loaded or can't be sold (cigs_vending_fnc_getPackInfo) are left out. A random pick uses every
* pack of the pool once before it repeats one.
*
* Arguments:
* 0: Machine <OBJECT>
*
* Return Value:
* Pack classes (lower case), one per column <ARRAY of STRINGs>, all "" when there is nothing to sell
*
* Example:
* cursorObject call cigs_vending_fnc_getPackPool
*
* Public: No
*/

params [["_machine", objNull, [objNull]]];

private _columns = getNumber (configOf _machine >> QGVAR(columns));
private _usable = { (_this apply { toLower _x }) select { (_x call FUNC(getPackInfo)) isNotEqualTo [] } };

private _separators = ", ;""'" + toString [9, 10, 13];
private _custom = ((_machine getVariable [QGVAR(customPacks), ""]) splitString _separators) call _usable;

private _source = _machine getVariable [QGVAR(packSource), 0];
if (_source == 1 && { _custom isNotEqualTo [] }) exitWith {
    private _packs = [];
    for "_i" from 0 to _columns - 1 do { _packs pushBack (_custom select (_i mod count _custom)) };
    _packs
};

private _terrain = if (isNil QEFUNC(ai,getTerrainPacks)) then { nil } else { [] call EFUNC(ai,getTerrainPacks) };
if (isNil "_terrain") then { _terrain = [] };
private _pool = _terrain + getArray (configFile >> QUOTE(ADDON) >> "packs");
if (_source == 2) then { _pool = _custom + _pool };
_pool = _pool call _usable;
_pool = _pool arrayIntersect _pool;

private _packs = [];
if (_pool isEqualTo []) exitWith {
    for "_i" from 1 to _columns do { _packs pushBack "" };
    _packs
};

private _bag = [];
for "_i" from 1 to _columns do {
    if (_bag isEqualTo []) then { _bag = (+_pool) call BIS_fnc_arrayShuffle };
    _packs pushBack (_bag deleteAt 0);
};
_packs
