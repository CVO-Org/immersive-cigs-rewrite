#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Server: the coins a vending machine has for change (#546). Setting changePool (3DEN and Zeus "Coins for change",
* default: the machine config's cigs_vending_changePool, 20): -1 = as many as needed; 0 and up = the machine starts
* with that many of each piece it pays change in
* (every item of its currency, cigs_vending_fnc_getPayItems), and what is inserted goes into the pool. Filled the
* first time it's asked for; a script can set its own: _machine setVariable ["cigs_vending_pool",
* createHashMapFromArray [["cigs_vending_coin", 5]]] on the server.
*
* Arguments:
* 0: Machine <OBJECT>
*
* Return Value:
* [limited, pool] <ARRAY> - limited <BOOL>, pool <HASHMAP> item class -> count (empty when unlimited)
*
* Example:
* (cursorObject call cigs_vending_fnc_getPool) params ["_limited", "_pool"];
*
* Public: No
*/

params [["_machine", objNull, [objNull]]];

private _start = _machine getVariable [QGVAR(changePool), getNumber (configOf _machine >> QGVAR(changePool))];
if (_start < 0) exitWith { [false, createHashMap] };

private _pool = _machine getVariable VAR_POOL;
if (isNil "_pool") then {
    _pool = createHashMapFromArray ((_machine call FUNC(getPayItems)) apply { [_x select 0, floor _start] });
    _machine setVariable [VAR_POOL, _pool];
};
[true, _pool]
