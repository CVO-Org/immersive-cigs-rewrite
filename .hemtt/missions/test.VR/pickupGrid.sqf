/*
* Author: Zorn
* Lays out every placeable Immersive Cigs object next to the player, read from config, so a new brand shows up
* without editing the mission:
*   row 1+: the pickup objects (cigs_base_pickupObject children: the packs), 8 per row
*   then:   the cigar boxes (cigs_cigars_boxObject and children), more room for the open lid
*   then:   every cigs weapon holder still in the editor lists (crayons, Savage with S.O.G.)
* Deprecated classes (isDepricated = 1) are left out.
* Runs at mission start (init.sqf), on the server; the objects are not part of the mission.
*
* Arguments:
* 0: Start position ATL <ARRAY> (default: [1700.38, 5182.12, 0])
* 1: Distance between two objects in metres <NUMBER> (default: 0.125)
*
* Return Value:
* Created objects <ARRAY>
*
* Example:
* [] call compileScript ["pickupGrid.sqf"];
*/

params [["_start", [1700.38, 5182.12, 0], [[]], 3], ["_step", 0.125, [0]]];

if (!isServer) exitWith { [] };

private _cfgVehicles = configFile >> "CfgVehicles";
// scope 2 only, and never the legacy classes (addons/legacy: isDepricated = 1, scope 2 in debug builds)
private _placeable = { getNumber (_this >> "scope") == 2 && { getNumber (_this >> "isDepricated") != 1 } };

private _pickups = ("configName _x isKindOf ['cigs_base_pickupObject', configFile >> 'CfgVehicles']" configClasses _cfgVehicles) select { _x call _placeable } apply { configName _x };
private _boxes = _pickups select { _x isKindOf ["cigs_cigars_boxObject", _cfgVehicles] };
private _packs = _pickups - _boxes;
private _holders = ("getText (_x >> 'editorCategory') == 'cigs_category_main'" configClasses _cfgVehicles) select { _x call _placeable } apply { configName _x };
_holders = _holders - _pickups;
_packs sort true;
_boxes sort true;
_holders sort true;

private _created = [];
private _place = {
    params ["_class", "_dx", "_dy"];
    private _obj = createVehicle [_class, [0, 0, 0], [], 0, "CAN_COLLIDE"];
    _obj setDir 0;
    _obj setPosATL (_start vectorAdd [_dx, _dy, 0]);
    _created pushBack _obj;
};

// packs: 8 per row
private _columns = 8;
{ [_x, _step * (_forEachIndex mod _columns), _step * floor (_forEachIndex / _columns)] call _place } forEach _packs;
private _row = _step * ceil (count _packs / _columns) + 0.1;

// cigar boxes: 81 x 185 mm with the open lid
{ [_x, 2 * _step * _forEachIndex, _row] call _place } forEach _boxes;
_row = _row + 0.3;

// everything that still uses a weapon holder
{ [_x, _step * (_forEachIndex mod _columns), _row + _step * floor (_forEachIndex / _columns)] call _place } forEach _holders;

diag_log text format ["[cigs][test] pickup grid: %1 packs, %2 cigar boxes, %3 holders", count _packs, count _boxes, count _holders];
_created
