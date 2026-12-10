#define SUBCOMPONENT compat_zen
#define SUBCOMPONENT_BEAUTIFIED Zeus Enhanced

#include "..\script_component.hpp"

// This subaddon has its own functions and variables: cigs_vending_compat_zen_fnc_*, cigs_vending_compat_zen_*.
// Strings stay the vending addon's (one stringtable per PBO): LSTRING(x) = STR_cigs_vending_x
#undef GVAR
#define GVAR(var1) DOUBLES(SUBADDON,var1)
#undef FUNC
#define FUNC(var1) TRIPLES(SUBADDON,fnc,var1)
#undef PATH_TO_FUNC
#define PATH_TO_FUNC QUOTE(\MAINPREFIX\PREFIX\addons\COMPONENT\SUBCOMPONENT\functions)
