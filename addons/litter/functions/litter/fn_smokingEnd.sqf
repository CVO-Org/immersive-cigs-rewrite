#include "..\..\script_component.hpp"

/*
* Author: Zorn
* What's left when a unit stops smoking (#456). Called by cigs_core_fnc_smoking_stop in place of the old
* drop-or-vanish coin toss.
* - Smoked down to the last stage: the brand's butt. Stopped earlier: the half-smoked cigarette itself, it can be lit again.
* - Players: on the ground or into the pocket, as their settings say (cigs_litter_set_finished / _halfSmoked).
*   No room in the pocket: on the ground, with a message.
* - AI and unconscious or dead units: on the ground. AI of a faction or unit class with cigs_keepButts = 1 put it
*   into the pocket instead (cigs_litter_fnc_keepsButts).
* - Burning (ACE Fire, e.g. spontaneous combustion): a burned-up cigarette or cigar stays in the slot (cigs_litter_fnc_burnUp).
* - _vanish (underwater, paying respect): nothing is left, as before.
*
* Arguments:
* 0: Unit <OBJECT>
* 1: Loop data <HASHMAP>
* 2: Vanish - nothing is left <BOOL>
* 3: Unit is awake <BOOL>
* 4: Unit is burning <BOOL> (default: false)
*
* Return Value:
* Handled - false: the caller drops it the old way (a brand without a butt, e.g. from another mod) <BOOL>
*
* Example:
* [player, _loopData, false, true, false] call cigs_litter_fnc_smokingEnd
*
* Public: No
*/

params ["_unit", "_loopData", ["_vanish", false, [false]], ["_isAwake", true, [true]], ["_isBurning", false, [false]]];

private _itemClass = _loopData get "itemClass";
private _isFinished = (_loopData get "curStage") >= (_loopData get "endStage");
private _butt = [_itemClass] call FUNC(getButt);

// A finished cigarette of a brand without a butt: the old drop
if (_isFinished && { _butt isEqualTo "" }) exitWith { false };

// The player moved the cigarette out of its slot (#295), or nothing should be left: cigs_core_fnc_drop_cig handles both
// - it leaves a moved item where it is, and only removes it from the slot
private _itemType = _loopData get "itemType";
private _inSlot = switch (_itemType) do {
    case ("GOGGLES"): { goggles _unit isEqualTo _itemClass };
    case ("HMD"):     { hmd _unit isEqualTo _itemClass };
    default { false };
};
// On fire: a burned-up one in the slot
if (_isBurning && { !_vanish } && { _inSlot }) exitWith {
    private _burned = [_unit, _loopData] call FUNC(burnUp);
    [QGVAR(smokingEnded), [_unit, _burned, "SLOT", _isFinished]] call CBA_fnc_localEvent;
    true
};
if (_vanish || _isBurning || { !_inSlot }) exitWith {
    [_unit, _loopData, true] call EFUNC(core,drop_cig);
    true
};

private _item = [_itemClass, _butt] select _isFinished;
private _where = switch (true) do {
    case (!_isAwake): { "GROUND" };
    case !(_unit call EFUNC(core,isPlayer)): { ["GROUND", "POCKET"] select (_unit call FUNC(keepsButts)) };
    case (_isFinished): { SET(finished) };
    default { SET(halfSmoked) };
};

// Out of the slot first, so the pocket check counts the room it leaves
[_unit, _loopData, true] call EFUNC(core,drop_cig);

if (_where isEqualTo "POCKET") then {
    if (_unit canAdd _item) then {
        _unit addItem _item;
    } else {
        _where = "GROUND";
        private _cfg = configFile >> "CfgWeapons" >> _item;
        if (!isClass _cfg) then { _cfg = configFile >> "CfgGlasses" >> _item };
        private _name = getText (_cfg >> "displayName");
        if (_unit call EFUNC(core,isPlayer)) then {
            [QEGVAR(core,EH_notify), [format [LLSTRING(noRoom), _name], 1]] call CBA_fnc_localEvent;
        };
    };
};

if (_where isEqualTo "GROUND") then { [_unit, _item] call FUNC(dropOnGround) };

[QGVAR(smokingEnded), [_unit, _item, _where, _isFinished]] call CBA_fnc_localEvent;

true
