#include "..\..\script_component.hpp"

/*
* Author: Zorn
* The current classname of an item that was renamed (#532: cigs_lighter is cigs_lighter_zippo now, ...), from
* cigs_replacementItems (cigs_legacy). Any other classname comes back as it is. For classnames read from configs and
* missions made before the rename: other mods' presets, saved 3DEN attributes.
*
* Arguments:
* 0: Classname <STRING>
*
* Return Value:
* Classname <STRING>
*
* Example:
* "cigs_lighter" call cigs_core_fnc_getRenamedItem    // "cigs_lighter_zippo"
*
* Public: No
*/

params [["_class", "", [""]]];

private _renamed = getText (configFile >> QPVAR(replacementItems) >> _class);
[_renamed, _class] select (_renamed isEqualTo "")
