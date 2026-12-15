// Lighters and matches (#532: each classname says what it is; the old ones live on in cigs_legacy, scope 1)
class CfgMagazines {
    class CA_Magazine;

    // what every lighter and box of matches shares; scope 0, never in a loadout
    class PVAR(lighterBase): CA_Magazine {
        cigs_vending_price = 1;        // at the vending machines (#546): matches and simple lighters
        author = CSTRING(author);
        scope = 0;

        ammo = "";
        count = 10;
        initSpeed = 0;
        tracersEvery = 0;
        lastRoundsTracer = 0;
        mass = 1;

        ACE_asItem = 1;

        PVAR(isLighter) = 1;
    };

    // the plain box of matches (cigs_matches until #532)
    class PVAR(matches_standard): PVAR(lighterBase) {
        scope = 2;

        displayName = CSTRING(matches_standard);
        descriptionShort = CSTRING(matches_standard_desc);
        model = QPATHTOF(data\matches\matches.p3d);
        picture = QPATHTOF(data\ui\gear_matches_standard_x_ca.paa);

        count = 10;
        mass = 1;

        PVAR(LighterSound)[] = {QPVAR(matches_01),QPVAR(matches_02),QPVAR(matches_03)};     // CfgSounds Class
    };

    // Apricot_ale - Storm Matches since #464 (cigs_matches_hunting until #532, it shipped as "Hunting Matches")
    class PVAR(matches_storm): PVAR(matches_standard) {

        displayName = CSTRING(matches_storm);
        descriptionShort = CSTRING(matches_storm_desc);
        model = QPATHTOF(data\matches_storm\matches_storm.p3d);
        picture = QPATHTOF(data\ui\gear_matches_storm_x_ca.paa);

        count = 6;
        mass = 0.25;

        PVAR(LighterSound)[] = {QPVAR(matches_01)};     // CfgSounds Class
    };

    // A book of paper matches (#464): small and flat, given away with packs from the vending machine
    class PVAR(matchbook): PVAR(matches_standard) {

        displayName = CSTRING(matchbook);
        descriptionShort = CSTRING(matchbook_desc);
        model = QPATHTOF(data\matchbook\matchbook.p3d);
        picture = QPATHTOF(data\ui\gear_matchbook_x_ca.paa);

        count = 6;
        mass = 0.1;
    };

    // the refillable metal lighter (cigs_lighter until #532)
    class PVAR(lighter_zippo): PVAR(lighterBase) {
        cigs_vending_price = 20;       // at the vending machines (#546): refillable, and the raven Zippos inherit it
        scope = 2;

        displayName = CSTRING(lighter_zippo);
        descriptionShort = CSTRING(lighter_zippo_desc);
        model = QPATHTOF(data\lighter\lighter.p3d);
        picture = QPATHTOF(data\ui\gear_lighter_zippo_x_ca.paa);

        count = 50;
        mass = 2;

        PVAR(LighterSound)[] = {QPVAR(lighter_01),QPVAR(lighter_02),QPVAR(lighter_03)};     // CfgSounds Class
    };

    // Apricot_ale - the disposable lighter (cigs_lighter_cheap until #532)
    class PVAR(lighter_disposable): PVAR(lighter_zippo) {
        cigs_vending_price = 1;        // at the vending machines (#546)

        displayName = CSTRING(lighter_disposable);
        descriptionShort = CSTRING(lighter_disposable_desc);
        // the disposable lighter (#464); a magazine's model can't be retextured, so every look has its own model
        model = QPATHTOF(data\lighter_disposable\disposable.p3d);
        picture = QPATHTOF(data\ui\gear_lighter_disposable_x_ca.paa);

        count = 15;
        mass = 0.5;

        PVAR(LighterSound)[] = {QPVAR(lighter_04)};     // CfgSounds Class
    };

    // Apricot_ale
    class PVAR(lighter_cricket): PVAR(lighter_zippo) {
        cigs_vending_price = 1;        // at the vending machines (#546)

        displayName = CSTRING(lighter_cricket);
        descriptionShort = CSTRING(lighter_cricket_desc);
        model = QPATHTOF(data\lighter_disposable\disposable_cricket.p3d);
        picture = QPATHTOF(data\ui\gear_lighter_cricket_x_ca.paa);

        count = 25;
        mass = 0.5;

        PVAR(LighterSound)[] = {QPVAR(lighter_02)};     // CfgSounds Class
    };
};
