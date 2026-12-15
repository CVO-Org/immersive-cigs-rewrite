#define COMPONENT core
#define COMPONENT_BEAUTIFIED Core


#include "\zrn\cigs\addons\main\script_mod.hpp"
#include "\zrn\cigs\addons\main\script_macros.hpp"

// Inspect view (#571)
#define IDD_INSPECT 94591
#define INSPECT_FLAGS [QPVAR(isPack), QPVAR(isLighter), QPVAR(isSmokable), QPVAR(isSuckable), QPVAR(isButt), QPVAR(isLeftover), QPVAR(isBurned)]
#define INSPECT_HEIGHT 60           // m above the unit
#define INSPECT_BOX_RADIUS 5        // m, half of UserTexture10m_F
#define INSPECT_BOX_TEXTURE "#(rgb,8,8,3)color(0.05,0.05,0.06,1)"
#define INSPECT_DISTANCE 3          // m, camera to item
#define INSPECT_FOV_START 0.4
#define INSPECT_FOV_MIN 0.06
#define INSPECT_FOV_MAX 0.6
#define INSPECT_ZOOM_STEP 0.85      // FOV factor per step of the mouse wheel
#define INSPECT_TURN_SPEED 270      // degrees per screen height
