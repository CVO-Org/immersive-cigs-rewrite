#define COMPONENT vending

// This is being used for the Addon's Name and can be "My Addon Template Framework"
#define COMPONENT_BEAUTIFIED Vending Machine


#include "\zrn\cigs\addons\main\script_mod.hpp"
#include "\zrn\cigs\addons\main\script_macros.hpp"

// Close-up view dialog (ui\view.hpp)
#define IDD_VIEW 94590

// Machine state (#459), public variables on the machine, set by the server
#define VAR_SLOTS QGVAR(slots)      // pack magazine class per column, "" = empty
// packs per column at mission start unless the 3DEN attribute says otherwise
#define STOCK_START 10
#define VAR_STOCK QGVAR(stock)      // packs left per column, -1 = unlimited
#define VAR_CREDIT QGVAR(credit)    // coins inserted and not spent yet
#define VAR_TRAY QGVAR(tray)        // pack object lying in the tray spot per column, objNull = free
