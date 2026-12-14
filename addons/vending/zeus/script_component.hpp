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

// The machine window (ui.hpp): tabs on top (IDC_TABS, a toolbox: Configure, Brands, Stock), below them one page per
// tab, all at the same place, as tall as the tallest
#define IDC_TABS 94590
#define TABS ["configure", "brands", "stock"]

// Configure page: the field group, then one per row (row N = IDC_CONFIGURE + 1 + N), in the order of
// cigs_vending_zeus_fnc_attributeConfigure (rows 0 and 6: section headings)
#define IDC_CONFIGURE 94600
#define ROWS_CONFIGURE 13
#define IDC_PRICE_VALUE 94615
// the price slider's range; a higher price set in 3DEN stretches it
#define PRICE_MAX 30       // currency units: 30.00
#define PRICE_STEP 0.5     // 0.50

// Brands page: the group, the Global Default box, the fill buttons (Regional, International, Mixed, Random, Reset),
// then a row per column (created by cigs_vending_zeus_fnc_createRows, as many as the machine with the most columns
// has): the field IDC_BRAND_COLUMNS + N, its label IDC_BRAND_LABELS + N
#define IDC_BRANDS 94620
#define IDC_BRANDS_DEFAULT 94621
#define IDC_BRANDS_BUTTONS 94622
#define IDC_BRAND_COLUMNS 94700
#define IDC_BRAND_LABELS 94800
// rows above the columns
#define ROWS_BRANDS 2

// Stock page: the group, the fill buttons (Unlimited, 10, 5, 1, Sold out), then a row per column (created by
// cigs_vending_zeus_fnc_createRows): label, slider (0 to STOCK_MAX, one more step = unlimited) and its value
#define IDC_STOCK 94640
#define IDC_STOCK_BUTTONS 94641
#define IDC_STOCK_LABELS 94900
#define IDC_STOCK_SLIDERS 95000
#define IDC_STOCK_VALUES 95100
#define ROWS_STOCK 1
#define STOCK_MAX 20
// the fill buttons' stock, left to right (-1 = unlimited)
#define STOCK_FILLS [-1, 10, 5, 1, 0]

// the entries above the brands in a column's field, the same as cigs_vending_fnc_setSlots takes
#define BRAND_REGIONAL "#regional"
#define BRAND_INTERNATIONAL "#international"
#define BRAND_RANDOM "#random"
#define BRAND_KEEP "#keep"
#define BRAND_DEFAULT "#default"
