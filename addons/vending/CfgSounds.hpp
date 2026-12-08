// Vending machine sounds (#464), played at the machine for everyone near it (cigs_vending_fnc_playSound, say3D).
// The machine's soundInsert[], soundButton[], soundDrop[], soundRefused[] and soundKnock[] pick one at random.
// sound[] = {file, volume, pitch, max distance}. The clips are peak-normalized; the volumes set them against each
// other: the coin quieter than the knob, the pack landing in the metal tray loudest. Sources: see license.md.
#define VENDING_SOUND(NAME,VOLUME,DISTANCE) class GVAR(NAME) { \
    name = QGVAR(NAME); \
    sound[] = { QPATHTOF(data\sounds\NAME.ogg), VOLUME, 1, DISTANCE }; \
    titles[] = {}; \
}

class CfgSounds {
    sounds[] = {};

    // a coin drops through the mechanism
    VENDING_SOUND(coin_insert_01,0.4,10);
    VENDING_SOUND(coin_insert_02,0.4,10);
    VENDING_SOUND(coin_insert_03,0.4,10);
    VENDING_SOUND(coin_insert_04,0.4,10);
    VENDING_SOUND(coin_insert_05,0.4,10);
    // a knob is pulled and springs back (knob_01 is louder in the recording)
    VENDING_SOUND(knob_01,0.5,12);
    VENDING_SOUND(knob_02,0.8,12);
    // a knob pulled without enough credit: a short clunk, nothing happens
    VENDING_SOUND(knob_short_01,0.5,10);
    // a pack lands in the metal tray
    VENDING_SOUND(drop_01,0.8,15);
    VENDING_SOUND(drop_02,0.8,15);
    // a flat hand slaps the machine's side (the CVO raven easter egg)
    VENDING_SOUND(slap_01,0.9,15);
    VENDING_SOUND(slap_02,0.9,15);
};
