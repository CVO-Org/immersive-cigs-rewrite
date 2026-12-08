class CfgFunctions {
    class ADDON {
        class common {
            file = PATH_TO_FUNC_SUB(common);
            class preInit { preInit = 1; };
        };

        class makeUnitSmoke {
            file = PATH_TO_FUNC_SUB(makeUnitSmoke);
            class makeUnitSmoke {};
            class makeUnitSmoke_local {};
        };

        class state {
            file = PATH_TO_FUNC_SUB(state);
            class isConsuming {};
            class getLoopData {};
            class hasLighter {};
            class getLighter {};
            class canTakeFromPack {};
            class canSmoke {};
        };
    };
};
