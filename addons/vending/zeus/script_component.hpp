#define SUBCOMPONENT zeus
#define SUBCOMPONENT_BEAUTIFIED Zeus

#include "..\script_component.hpp"

// This subaddon has its own functions and variables: cigs_vending_zeus_fnc_*, cigs_vending_zeus_*.
// Strings stay the vending addon's (one stringtable per PBO): LSTRING(x) = STR_cigs_vending_x
#undef GVAR
#define GVAR(var1) DOUBLES(SUBADDON,var1)
#undef FUNC
#define FUNC(var1) TRIPLES(SUBADDON,fnc,var1)
#undef PATH_TO_FUNC
#define PATH_TO_FUNC QUOTE(\MAINPREFIX\PREFIX\addons\COMPONENT\SUBCOMPONENT\functions)

// The windows (ui.hpp): the GUI grid of Bohemia's attributes windows
#define GRID_W (((safeZoneW / safeZoneH) min 1.2) / 40)
#define GRID_H ((((safeZoneW / safeZoneH) min 1.2) / 1.2) / 25)
#define ROW_H 1.1

// IDCs of the Configure window: the field group, then one per row (row N = IDC_CONFIGURE + 1 + N), in the order of
// cigs_vending_zeus_fnc_attributeConfigure (rows 0 and 6: section headings)
#define IDC_CONFIGURE 94600
#define ROWS_CONFIGURE 12
#define IDC_PRICE_VALUE 94615
// the price slider's range; a higher price set in 3DEN stretches it
#define PRICE_MAX 20
// IDCs of the Brands window: the group, the Global Default box, the fill buttons (Regional, International, Mixed,
// Random, Reset), then a row per column (created by cigs_vending_zeus_fnc_createBrandRows, as many as the machine
// with the most columns has): the field IDC_BRAND_COLUMNS + N, its label IDC_BRAND_LABELS + N
#define IDC_BRANDS 94620
#define IDC_BRANDS_DEFAULT 94621
#define IDC_BRANDS_BUTTONS 94622
#define IDC_BRAND_COLUMNS 94700
#define IDC_BRAND_LABELS 94800
// rows above the columns
#define ROWS_BRANDS 2

// the entries above the brands in a column's field, the same as cigs_vending_fnc_setSlots takes
#define BRAND_REGIONAL "#regional"
#define BRAND_INTERNATIONAL "#international"
#define BRAND_RANDOM "#random"
#define BRAND_KEEP "#keep"
#define BRAND_DEFAULT "#default"
