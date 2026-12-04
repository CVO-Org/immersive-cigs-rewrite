// CSLA Iron Curtain headgear that covers the mouth (#429), from tools\headgear-faces.ps1 (run 2026-12-01, all modset) and a
// look at every picture. Each class sits under its own parent: a wrong parent makes the engine rebase the class.
// = 0: inherits from a flagged class, but its own model leaves the mouth free.
class CfgWeapons {
    class CSLA_helmet53;
    class CSLA_helmetZSh5c: CSLA_helmet53 { PVAR(coversMouth) = 1; };
    class CSLA_helmetZSh5Ho: CSLA_helmetZSh5c { PVAR(coversMouth) = 0; };
    class CSLA_helmetZSh5Hc: CSLA_helmetZSh5Ho { PVAR(coversMouth) = 0; };
    class CSLA_helmetZSh5o: CSLA_helmetZSh5c { PVAR(coversMouth) = 0; };
    class US85_helmetM1;
    class US85_helmetDH132: US85_helmetM1 { PVAR(coversMouth) = 1; };
    class US85_helmetDH132G: US85_helmetDH132 { PVAR(coversMouth) = 1; };
    class US85_helmetDH132G_on: US85_helmetDH132G { PVAR(coversMouth) = 1; };
    class US85_helmetPlt;
    class US85_helmetHGU55P: US85_helmetPlt { PVAR(coversMouth) = 1; };
    class US85_helmetHGU55PC: US85_helmetHGU55P { PVAR(coversMouth) = 1; };
    class US85_helmetPltAttack;
    class US85_helmetPltAttackC: US85_helmetPltAttack { PVAR(coversMouth) = 1; };
};
