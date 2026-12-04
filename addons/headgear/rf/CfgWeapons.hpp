// Reaction Forces headgear that covers the mouth (#429), from tools\headgear-faces.ps1 (run 2026-12-01, all modset) and a
// look at every picture. Each class sits under its own parent: a wrong parent makes the engine rebase the class.
// = 0: inherits from a flagged class, but its own model leaves the mouth free.
class CfgWeapons {
    class H_HelmetAggressor_F;
    class H_HelmetHeavy_Black_RF: H_HelmetAggressor_F { PVAR(coversMouth) = 1; };
    class H_HelmetHeavy_GHex_RF: H_HelmetHeavy_Black_RF { PVAR(coversMouth) = 1; };
    class H_HelmetHeavy_Hex_RF: H_HelmetHeavy_Black_RF { PVAR(coversMouth) = 1; };
    class H_HelmetHeavy_Olive_RF: H_HelmetHeavy_Black_RF { PVAR(coversMouth) = 1; };
    class H_HelmetHeavy_Sand_RF: H_HelmetHeavy_Black_RF { PVAR(coversMouth) = 1; };
    class H_HelmetHeavy_Simple_Black_RF: H_HelmetHeavy_Black_RF { PVAR(coversMouth) = 0; };
    class H_HelmetHeavy_Simple_GHex_RF: H_HelmetHeavy_Simple_Black_RF { PVAR(coversMouth) = 0; };
    class H_HelmetHeavy_Simple_Hex_RF: H_HelmetHeavy_Simple_Black_RF { PVAR(coversMouth) = 0; };
    class H_HelmetHeavy_Simple_Olive_RF: H_HelmetHeavy_Simple_Black_RF { PVAR(coversMouth) = 0; };
    class H_HelmetHeavy_Simple_Sand_RF: H_HelmetHeavy_Simple_Black_RF { PVAR(coversMouth) = 0; };
    class H_HelmetHeavy_Simple_White_RF: H_HelmetHeavy_Simple_Black_RF { PVAR(coversMouth) = 0; };
    class H_HelmetHeavy_VisorUp_Black_RF: H_HelmetHeavy_Black_RF { PVAR(coversMouth) = 0; };
    class H_HelmetHeavy_VisorUp_GHex_RF: H_HelmetHeavy_VisorUp_Black_RF { PVAR(coversMouth) = 0; };
    class H_HelmetHeavy_VisorUp_Hex_RF: H_HelmetHeavy_VisorUp_Black_RF { PVAR(coversMouth) = 0; };
    class H_HelmetHeavy_VisorUp_Olive_RF: H_HelmetHeavy_VisorUp_Black_RF { PVAR(coversMouth) = 0; };
    class H_HelmetHeavy_VisorUp_Sand_RF: H_HelmetHeavy_VisorUp_Black_RF { PVAR(coversMouth) = 0; };
    class H_HelmetHeavy_VisorUp_White_RF: H_HelmetHeavy_VisorUp_Black_RF { PVAR(coversMouth) = 0; };
    class H_HelmetHeavy_White_RF: H_HelmetHeavy_Black_RF { PVAR(coversMouth) = 1; };
};
