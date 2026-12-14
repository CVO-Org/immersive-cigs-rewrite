#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Works out the change for an amount (#546): the pieces that pay as much of it as they can, as few as possible. Not
* greedy: with 3s and 4s, 6 is 3 + 3. When the pieces can't pay all of it (a limited coin pool), the most they can
* pay below it; what's left over isn't paid.
* Amounts in currency units (1 = 1.00), worked in whole cents.
*
* Arguments:
* 0: Amount <NUMBER> in currency units
* 1: Pieces <ARRAY> [[item class, value, count], ...], value in currency units, count -1 = as many as needed
*
* Return Value:
* The change [[item class, value], ...] <ARRAY>, the largest pieces first, [] when nothing can be paid
*
* Example:
* [5, [["coin_2", 2, -1], ["coin_1", 1, -1]]] call cigs_vending_fnc_getChange   // [["coin_2", 2], ["coin_2", 2], ["coin_1", 1]]
*
* Public: Yes
*/

params [["_amount", 0, [0]], ["_pieces", [], [[]]]];

private _target = TO_CENTS(_amount);
if (_target < 1) exitWith { [] };

// the kinds of piece that fit: [cents, item, value, how many at most]
private _kinds = [];
{
    _x params [["_item", "", [""]], ["_value", 0, [0]], ["_count", -1, [0]]];
    private _cents = TO_CENTS(_value);
    if (_item isEqualTo "" || { _cents < 1 } || { _cents > _target } || { _count == 0 }) then { continue };
    private _most = floor (_target / _cents);
    if (_count > 0) then { _most = _most min (floor _count) };
    _kinds pushBack [_cents, _item, FROM_CENTS(_cents), _most];
} forEach _pieces;
if (_kinds isEqualTo []) exitWith { [] };

// worked in steps of the pieces' greatest common divisor: coins of 0.50 and up, 50 cents a step
private _fnc_gcd = {
    params ["_a", "_b"];
    while { _b > 0 } do { private _r = _a mod _b; _a = _b; _b = _r };
    _a
};
private _step = (_kinds select 0) select 0;
{ _step = [_step, _x select 0] call _fnc_gcd } forEach _kinds;
private _steps = floor (_target / _step);

// bounded change-making as a 0/1 knapsack: up to N pieces of a kind become bundles of 1, 2, 4 ... pieces (any count
// from 0 to N is a sum of them); fewest pieces per sum, and per bundle the sums it made better, to read the answer back
private _bundles = [];  // [steps, pieces, kind index]
{
    _x params ["_cents", "", "", "_most"];
    private _size = 1;
    while { _most > 0 } do {
        private _n = _size min _most;
        _bundles pushBack [_n * _cents / _step, _n, _forEachIndex];
        _most = _most - _n;
        _size = _size * 2;
    };
} forEach _kinds;

private _none = 1e9;
private _fewest = [];
_fewest resize [_steps + 1, _none];
_fewest set [0, 0];
private _taken = [];
{
    _x params ["_weight", "_n"];
    private _better = createHashMap;
    for "_a" from _steps to _weight step -1 do {
        private _with = (_fewest select (_a - _weight)) + _n;
        if (_with < (_fewest select _a)) then {
            _fewest set [_a, _with];
            _better set [_a, true];
        };
    };
    _taken pushBack _better;
} forEach _bundles;

// the most it can pay, then back through the bundles
private _paid = _steps;
while { _paid > 0 && { (_fewest select _paid) >= _none } } do { _paid = _paid - 1 };
if (_paid == 0) exitWith { [] };

private _counts = _kinds apply { 0 };
for "_b" from (count _bundles - 1) to 0 step -1 do {
    if ((_taken select _b) getOrDefault [_paid, false]) then {
        (_bundles select _b) params ["_weight", "_n", "_kind"];
        _counts set [_kind, (_counts select _kind) + _n];
        _paid = _paid - _weight;
    };
};

private _change = [];
{
    _x params ["_cents", "_item", "_value"];
    for "_i" from 1 to (_counts select _forEachIndex) do { _change pushBack [_cents, _item, _value] };
} forEach _kinds;
_change sort false;
_change apply { [_x select 1, _x select 2] }
