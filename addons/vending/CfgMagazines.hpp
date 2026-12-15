// The coin a vending machine takes (#459): a plain coin, one per insert. Small and light, in the arsenal.
// A magazine like the packs and the matches; ACE_asItem puts it with the items in the ACE arsenal.
class CfgMagazines {
    class CA_Magazine;

    class GVAR(coin): CA_Magazine {
        author = ECSTRING(core,author);
        scope = 2;
        scopeArsenal = 2;

        displayName = CSTRING(coin);
        descriptionShort = CSTRING(coin_desc);
        picture = QPATHTOF(ui\gear_coin_x_ca.paa);
        model = QPATHTOF(data\coin.p3d);

        PVAR(canInspect) = 1;   // inspect view (#571)

        ammo = "";
        count = 1;
        initSpeed = 0;
        tracersEvery = 0;
        lastRoundsTracer = 0;
        mass = 0.1;

        ACE_asItem = 1;
    };
};
