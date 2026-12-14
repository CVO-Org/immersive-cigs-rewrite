class CfgFunctions {
    class ADDON {
        class common {
            file = PATH_TO_FUNC;
            class initMachine {};
            class setBody {};
            class setPackName {};
            class setPriceTag {};
            class setPlateText {};
        };
        // not "logic": HEMTT would take it for the parent of Module_F (class Logic, CfgVehicles.hpp)
        class machine {
            file = PATH_TO_FUNC_SUB(logic);
            class initServer {};
            class getPackInfo {};
            class getPackPool {};
            class getMaxColumns {};
            class getDefaultSlots {};
            class setDefaultSlots {};
            class rerollDefaults {};
            class getPrice {};
            class getItemPrice {};
            class getPayItems {};
            class getCurrency {};
            class formatMoney {};
            class getChange {};
            class getPool {};
            class giveChange {};
            class updateReturn {};
            class returnCoins {};
            class takeChange {};
            class takeChange_server {};
            class randomLook {};
            class cvoPack {};
            class canCvoPack {};
            class getCvoColumn {};
            class setSlots {};
            class restock {};
            class updateWindows {};
            class setSignText {};
            class setSetting {};
            class refresh {};
            class insertCoin {};
            class insertCoin_server {};
            class pressButton {};
            class pressButton_server {};
            class dispense {};
            class getFreeLighter {};
            class cvoPack_server {};
            class edenEvent {};
            class edenBrand {};
            class edenDefaults {};
            class getBrandEntries {};
            class canPress {};
            class playSound {};
        };
        class view {
            file = PATH_TO_FUNC_SUB(view);
            class canUse {};
            class getText {};
            class view_open {};
            class view_onLoad {};
            class view_onUnload {};
            class view_update {};
            class view_click {};
        };
    };
};
