#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Puts a vending machine's local textures on: the brand names on the tags and each column's price on its sticker
* (#546; from the slots the server set, cigs_vending_slots; left alone while there are none) and the sign (cigs_vending_signText, empty = the localized
* word for cigarettes). Local effect, on every client: by the machine's init (JIP included) and by the event
* cigs_vending_EH_refresh after the server changed the slots, a payment setting or the sign. Without a machine: every
* machine (after a mission changed cigs_vending_prices or the currency, or a CBA setting changed).
*
* Arguments:
* 0: Machine <OBJECT>
*
* Return Value:
* None
*
* Example:
* cursorObject call cigs_vending_fnc_refresh
* [] call cigs_vending_fnc_refresh       // every machine
*
* Public: Yes
*/

params [["_machine", objNull, [objNull]]];

if (isNull _machine) exitWith {
    { _x call FUNC(refresh) } forEach (allMissionObjects QGVAR(machine_base));
};

private _slots = _machine getVariable VAR_SLOTS;
if (!isNil "_slots") then {
    {
        [_machine, _forEachIndex + 1, (_x call FUNC(getPackInfo)) param [2, ""]] call FUNC(setPackName);
        // the price: none on a free machine or an empty column
        private _price = ([_machine, _forEachIndex + 1] call FUNC(getPrice)) select 1;
        [_machine, _forEachIndex + 1, ["", _price call FUNC(formatMoney)] select (_price > 0 && { _x isNotEqualTo "" })] call FUNC(setPriceTag);
    } forEach _slots;
};

private _cfg = configOf _machine;
private _sign = getArray (_cfg >> "hiddenSelections") find "sign";
if (_sign >= 0) then {
    private _text = _machine getVariable [QGVAR(signText), ""];
    if (_text isEqualTo "") then { _text = (localize LSTRING(sign) splitString """") joinString "" };
    _machine setObjectTexture [_sign, format [getText (_cfg >> QGVAR(signTexture)), _text]];
};
