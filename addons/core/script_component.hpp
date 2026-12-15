#define COMPONENT core
#define COMPONENT_BEAUTIFIED Core


#include "\zrn\cigs\addons\main\script_mod.hpp"
#include "\zrn\cigs\addons\main\script_macros.hpp"

// Inspect view (#571)
#define IDD_INSPECT 94591
#define IDC_INSPECT_BACKGROUND 10
#define IDC_INSPECT_OBJECT 11
#define INSPECT_FLAGS [QPVAR(isPack), QPVAR(isLighter), QPVAR(isSmokable), QPVAR(isSuckable), QPVAR(isButt), QPVAR(isLeftover), QPVAR(isBurned)]
#define INSPECT_POS [0, 0, 2000]     // ASL, a corner of the map and far up: out of everyone's sight
#define INSPECT_R2T "cigs_inspect"   // render to texture surface, no capital letters
#define INSPECT_GRID_W (((safeZoneW / safeZoneH) min 1.2) / 40)          // the grid the inventory dialog is laid out in
#define INSPECT_GRID_H (((safeZoneW / safeZoneH) min 1.2) / 1.2 / 25)
#define INSPECT_COLUMNS 38           // as wide and, with the name and the controls, as high as the inventory
#define INSPECT_ROWS 20
#define INSPECT_BOX_RADIUS 5        // m, half of UserTexture10m_F
#define INSPECT_BOX_TEXTURE "#(rgb,8,8,3)color(0.15,0.15,0.16,1)"    // not too dark: the camera adapts to it and the item would burn out
#define INSPECT_DISTANCE 3          // m, camera to item
#define INSPECT_FOV_START 0.35
#define INSPECT_FOV_MIN 0.1
#define INSPECT_FOV_FULL (1 / (1.5 * INSPECT_DISTANCE * 0.88))    // the item (1 m) nearly as high as the picture (2 * distance * 0.75 * FOV), with room for its corners
#define INSPECT_START_TURN 35        // degrees: seen straight on, the light of 3D controls burns out metal
#define INSPECT_START_PITCH 25
#define INSPECT_CONTROL_DEPTH 2
#define INSPECT_CONTROL_SIZE 1.34    // measured: 1 m at scale 1 and depth 1 in UI units of height
#define INSPECT_FOV_MAX 0.6
#define INSPECT_ZOOM_STEP 0.85      // FOV factor per step of the mouse wheel
#define INSPECT_TURN_SPEED 270      // degrees per height of the picture
