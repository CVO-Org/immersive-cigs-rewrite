#define COMPONENT propaganda

// This is being used for the Addon's Name and can be "My Addon Template Framework"
#define COMPONENT_BEAUTIFIED CVO Propaganda


#include "\zrn\cigs\addons\main\script_mod.hpp"
#include "\zrn\cigs\addons\main\script_macros.hpp"

// Membership (cigs_propaganda_fnc_checkMember): the CVO squad XML's Arma 3 Units id, and the profile date that
// CVO Auxiliary writes while it is loaded, valid for MEMBER_DAYS days
#define CVO_SQUAD_ID "183649"
#define PROFILE_MEMBER "CVO-Member"
#define MEMBER_DAYS 180

// Kits (cigs_propaganda_fnc_fillKit): seconds after the mission start or a respawn, and between tries without a container
#define FILL_DELAY 60
#define RETRY_DELAY 30
