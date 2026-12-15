#define COMPONENT core
#define COMPONENT_BEAUTIFIED Core


#include "\zrn\cigs\addons\main\script_mod.hpp"
#include "\zrn\cigs\addons\main\script_macros.hpp"

// Inspect view (#571)
#define IDD_INSPECT 94591
#define IDC_INSPECT_BACKGROUND 10
#define INSPECT_FLAGS [QPVAR(isPack), QPVAR(isLighter), QPVAR(isSmokable), QPVAR(isSuckable), QPVAR(isButt), QPVAR(isLeftover), QPVAR(isBurned)]
#define INSPECT_POS [0, 0, 2000]     // ASL, a corner of the map and far up: out of everyone's sight
#define INSPECT_R2T "cigs_inspect"   // render to texture surface, no capital letters
#define INSPECT_GRID_W (((safeZoneW / safeZoneH) min 1.2) / 40)          // the grid the inventory dialog is laid out in
#define INSPECT_GRID_H (((safeZoneW / safeZoneH) min 1.2) / 1.2 / 25)
#define INSPECT_COLUMNS 28           // three quarters of the inventory's size: the game draws the picture with 512 x 512 pixels at most
#define INSPECT_ROWS 15
#define INSPECT_BOX_RADIUS 5        // m, half of UserTexture10m_F
#define INSPECT_BOX_TEXTURE "#(rgb,8,8,3)color(0.15,0.15,0.16,1)"    // not too dark: the camera adapts to it and the item would burn out
#define INSPECT_DISTANCE 3          // m, camera to item
#define INSPECT_FOV_START 0.35
#define INSPECT_FOV_MIN 0.03         // the window shows 13 cm of the 1 m copy
#define INSPECT_START_TURN 35        // degrees
#define INSPECT_START_PITCH 25
#define INSPECT_PITCH_MAX 85
#define INSPECT_FOV_MAX 0.6
#define INSPECT_ZOOM_STEP 0.85      // FOV factor per step of the mouse wheel
#define INSPECT_TURN_SPEED 270      // degrees per height of the picture
