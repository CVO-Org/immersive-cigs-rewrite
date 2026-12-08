#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Returns the butt item (CfgWeapons) a smokable leaves: its cigs_butt config entry, otherwise the brand's butt by
* class name (cigs_<brand>_cig4, cigs_<brand>_cigar4_nv -> cigs_<brand>_butt). "" when there is none, e.g. a brand
* from another mod that has no butt: the old behaviour applies then.
*
* Arguments:
* 0: Smokable class name (CfgGlasses or CfgWeapons) <STRING>
*
* Return Value:
* Butt class name, or "" <STRING>
*
* Example:
* "cigs_marlboro_cig4" call cigs_litter_fnc_getButt  // "cigs_marlboro_butt"
*
* Public: Yes
*/

params [["_class", "", [""]]];

private _cfg = configFile >> "CfgGlasses" >> _class;
if (!isClass _cfg) then { _cfg = configFile >> "CfgWeapons" >> _class };
if (!isClass _cfg) exitWith { "" };

private _isButt = { getNumber (configFile >> "CfgWeapons" >> _this >> QPVAR(isButt)) == 1 };

private _butt = getText (_cfg >> QPVAR(butt));
if (_butt call _isButt) exitWith { _butt };

_butt = _class regexReplace ["_ciga?r?[0-9]+(_nv)?$", "_butt"];
if (_butt isNotEqualTo _class && { _butt call _isButt }) exitWith { _butt };

""
