// Pickup sounds (#458): one is picked at random when a pickup object is taken (cigs_pickupSounds[] on cigs_base_pickupObject,
// played by cigs_core_fnc_pickup_take_server with playSound3D). Quiet, heard by players within a few metres.
// Source: Freesound 534357 "Pickup_item.mp3" by Defaultv, CC0 - see license.md
#define PICKUP_SOUND(name)\
class PVAR(name) {\
    sound[] = {QPATHTOF(data\sounds\name##.ogg), 1, 1, 8};\
    titles[] = {};\
}

class CfgSounds {
    sounds[] = {};

    PICKUP_SOUND(pickup_01);
    PICKUP_SOUND(pickup_02);
    PICKUP_SOUND(pickup_03);
    PICKUP_SOUND(pickup_04);
    PICKUP_SOUND(pickup_05);
    PICKUP_SOUND(pickup_06);
    PICKUP_SOUND(pickup_07);
    PICKUP_SOUND(pickup_08);
    PICKUP_SOUND(pickup_09);
    PICKUP_SOUND(pickup_10);
};
