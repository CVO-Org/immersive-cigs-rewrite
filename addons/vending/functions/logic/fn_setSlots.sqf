#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Sets what a vending machine sells: one pack class per column, from the viewer's left. Updates the slot contents
* (cigs_vending_slots, public), the packs behind the windows (setObjectTextureGlobal, JIP included) and the names on
* the tags (on every client). Entries that are "" or can't be sold (cigs_vending_fnc_getPackInfo) leave the column
* empty; missing entries too, extra entries are left out. Instead of a pack, an entry can be:
* - "#default": the global default for the column (cigs_vending_fnc_getDefaultSlots: the script API or the Zeus module
*   Global Defaults, the 3DEN module, the CBA settings; built-in: the terrain's packs and the global list,
*   cigs_vending_fnc_getPackPool). A machine with the old Custom packs (v4.0.1 missions not opened in 3DEN since)
*   keeps its own list.
* - "#regional": a random pack of the terrain (cigs_ai_fnc_getTerrainPacks), "#international" on a terrain without
* - "#international": a random pack of the global list (cigs_vending >> packs[])
* - "#random": a random pack of all that can be sold
* - "#keep": what the column has now
* The random ones pick a pack no other column names or got, while there are some. A machine whose entries are all
* "#default" is on the global default (cigs_vending_globalDefault, public; the 3DEN and Zeus Global Default box).
* Stock and credit stay; a machine without them yet gets its
* starting stock (3DEN "Stock per column") and no credit. Packs already lying in the tray stay there.
* Used by the machine's setup at mission start; missions and Zeus tools can call it any time.
*
* Arguments:
* 0: Machine <OBJECT>
* 1: Pack magazine classes, one per column <ARRAY of STRINGs>
*
* Return Value:
* The slots set <ARRAY of STRINGs>, [] when not called on the server
*
* Example:
* [cursorObject, ["cigs_matelot_cigpack", "cigs_camel_cigpack", "", "cigs_nil_cigpack"]] call cigs_vending_fnc_setSlots
* [cursorObject, ["#regional", "#international", "#keep", "#random"]] call cigs_vending_fnc_setSlots
*
* Public: Yes
*/

params [["_machine", objNull, [objNull]], ["_packs", [], [[]]]];

if (!isServer || { isNull _machine }) exitWith { [] };

private _columns = getNumber (configOf _machine >> QGVAR(columns));
private _old = _machine getVariable [VAR_SLOTS, []];
_packs = _packs apply { if (_x isEqualType "") then { toLower _x } else { "" } };
private _onDefault = (_packs findIf { _x isNotEqualTo "#default" }) < 0 && { _packs isNotEqualTo [] };
// "#default": what the global default says for the column; "#default" again where it leaves the column to the built-in
if ("#default" in _packs && { !((_machine getVariable [QGVAR(packSource), 0]) in [1, 2]) }) then {
    private _chain = [_columns] call FUNC(getDefaultSlots);
    { if (_x isEqualTo "#default") then { _packs set [_forEachIndex, _chain param [_forEachIndex, "#default"]] } } forEach _packs;
};
private _keywords = ["#default", "#regional", "#international", "#random", "#keep"];
private _taken = _packs - _keywords - [""];
private _default = [];
// the pools of the random entries, cigs_vending_fnc_getPackInfo has the packs that can be sold
"" call FUNC(getPackInfo);
private _sellable = keys GVAR(packInfo);
private _international = (getArray (configFile >> QUOTE(ADDON) >> "packs") apply { toLower _x }) select { _x in _sellable };
private _terrain = if (isNil QEFUNC(ai,getTerrainPacks)) then { nil } else { [] call EFUNC(ai,getTerrainPacks) };
if (isNil "_terrain") then { _terrain = [] };
private _regional = (_terrain apply { toLower _x }) select { _x in _sellable };
if (_regional isEqualTo []) then { _regional = _international };
// a pack of the pool no column has yet, while there is one
private _fnc_draw = {
    params ["_pool"];
    private _free = (_pool - _taken) call BIS_fnc_arrayShuffle;
    private _pick = if (_free isEqualTo []) then { selectRandom _pool } else { _free select 0 };
    if (isNil "_pick") exitWith { "" };
    _taken pushBack _pick;
    _pick
};
private _slots = [];
for "_i" from 0 to _columns - 1 do {
    private _pack = _packs param [_i, ""];
    switch (_pack) do {
        case "#keep": { _pack = _old param [_i, ""] };
        case "#default": {
            if (_default isEqualTo []) then { _default = _machine call FUNC(getPackPool) };
            _pack = _default param [_i, ""];
        };
        case "#regional": { _pack = [_regional] call _fnc_draw };
        case "#international": { _pack = [_international] call _fnc_draw };
        case "#random": { _pack = [_sellable] call _fnc_draw };
    };
    if ((_pack call FUNC(getPackInfo)) isEqualTo []) then { _pack = "" };
    _slots pushBack _pack;
};
_machine setVariable [VAR_SLOTS, _slots, true];
_machine setVariable [QGVAR(globalDefault), _onDefault, true];

// state the machine needs, the first time
private _stock = _machine getVariable [VAR_STOCK, []];
if (count _stock != _columns) then {
    private _start = floor (_machine getVariable [QGVAR(stockStart), STOCK_START]) max -1;
    _stock = [];
    for "_i" from 1 to _columns do { _stock pushBack _start };
    _machine setVariable [VAR_STOCK, _stock, true];
};
private _tray = _machine getVariable [VAR_TRAY, []];
if (count _tray != _columns) then {
    _tray = [];
    for "_i" from 1 to _columns do { _tray pushBack objNull };
    _machine setVariable [VAR_TRAY, _tray, true];
};
if (isNil { _machine getVariable VAR_CREDIT }) then { _machine setVariable [VAR_CREDIT, 0, true] };

_machine call FUNC(updateWindows);
[QGVAR(EH_refresh), [_machine]] call CBA_fnc_globalEvent;

_slots
