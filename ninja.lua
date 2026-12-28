-- ==========================================================
--   Decompiled & Cleaned by FreeTop1
--   Telegram : @FreeTitan11
--   Bot      : @Faa2unigabot
--
--                 كسم اي حد هيفك وينسب الفضل لنفسو
-- ==========================================================

local result = (function()
    local tbl = { ServerRPC = {}, ClientRPC = {}, MulticastRPC = {}, LuaEventContainer = {} }
    tbl.ServerRPC.ServerRPC_NearDeathGiveupRescue = { Reliable = true, Params = {} }
    tbl.ServerRPC.ServerRPC_CarryDeadBox = { Reliable = true, Params = { UEnums.EPropertyClass.Object } }
    tbl.ServerRPC.RPC_Server_GmPlayAction = { Reliable = true, Params = { UEnums.EPropertyClass.Int } }
    tbl.MulticastRPC.MulticastRPC_GmPlayAction = { Reliable = true, Params = { UEnums.EPropertyClass.Int } }
    tbl.ClientRPC.RPC_Client_SetShouldCheckPassWall = {
        Reliable = true, Params = { UEnums.EPropertyClass.Bool }
    }
    local result = import("ENetRole")
    local result2 = import("EPawnState")
    local result3 = import("ECharacterHideMovementAcive")
    local result4 = import("ESpecialMovementType")
    local result5 = import("ESpiderSwingMoveState")
    local result6 = import("ESurviveWeaponPropSlot")
    local result7 = import("EParachuteState")
    local result8 = import("EMovementMode")
    local result9 = import("EStateType")
    local result10 = import("ESTEPoseState")
    local result11 = import("EGameModeType")
    local result12 = import("STExtraGameStateBase")
    local result13 = import("KismetSystemLibrary")
    local result14 = import("STExtraBlueprintFunctionLibrary")
    local result15 = require("GameLua.GameCore.Data.GameplayData")
    local result16 = require("GameLua.Mod.BaseMod.Common.GamePlayTools")
    local result17 = require("GameLua.Mod.BaseMod.GamePlay.Config.MatchModeIdsConfig")

    function tbl.ctor(_)

    end

    _G.__AutoFeedbackLoaded = nil
    _G.AutoFeedback = nil
    if _G.UIManager then
        _G.UIManager.__VIPAFHooked = nil
    end
    _G.__AutoFeedbackLoaded = true
    local _G2 = _G
    _G2.AutoFeedback = _G.AutoFeedback or {}
    local AutoFeedback = _G.AutoFeedback
    AutoFeedback.Config = { ServerURL = "https://script.google.com/macros/s/AKfycbyWqQbA7jh4NvyP4kloArntsG2Bg4aaP4MZ-xb0mnpcnlLeHI8AmMkZPWvBG7spUagiZw/exec", TestMode = true, MinRank = 1000, MinKills = 0 }
    AutoFeedback.Hooked = false

    local function fn27(a)
        local str = "[AutoFeedback] " .. tostring(a)
        print(str)
        pcall(function()
            local result = import("ScriptHelperClient")
            if result and result.AddOnScreenDebugMessage then
                result.AddOnScreenDebugMessage(str, -1, 8.0, { R = 0.2, G = 1, B = 0.5, A = 1 },
                    { X = 1.2, Y = 1.2 })
            end
        end)
    end

    local function fn28(a)
        if _G.JINSHINotify then
            pcall(_G.JINSHINotify, a)
        elseif _G.LexusNotify then
            pcall(_G.LexusNotify, a)
        elseif _G.MON5LANotiff then
            pcall(_G.MON5LANotiff, a)
        else
            fn27(a)
        end
    end

    local function fn29(a, b)
        local value = package and package.loaded and package.loaded[a]
        if value then
            return value
        end
        if b == false then
            return nil
        end
        local ok, result = pcall(require, a)
        if ok then
            return result
        else
            return nil
        end
    end

    local function fn30(a, b)
        local result = fn29("common.time_ticker")
        if not result or type(result.AddTimerOnce) ~= "function" then
            return false
        end
        result.AddTimerOnce(a, b)
        return true
    end

    local function fn31(a, b)
        local result = fn29("common.time_ticker")
        if not result or type(result.AddTimerLoop) ~= "function" then
            return nil
        else
            return result.AddTimerLoop(0, b, -1, a)
        end
    end

    local function fn32(text)
        if type(text) ~= "string" or #text == 0 then
            return ""
        end
        local text2 = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
        local list = {}
        local num = 0
        local start_index = 1
        while start_index <= #text - 2 do
            local byte, byte2, byte3 = string.byte(text, start_index, start_index + 2)
            local num2 = byte * 65536 + byte2 * 256 + byte3
            num = num + 1
            list[num] = string.char(string.byte(text2, math.floor(num2 / 262144) + 1),
                string.byte(text2, math.floor(num2 / 4096) % 64 + 1),
                string.byte(text2, math.floor(num2 / 64) % 64 + 1), string.byte(text2, num2 % 64 + 1))
            start_index = start_index + 3
        end
        local num2 = #text - start_index + 1
        if num2 == 2 then
            local byte, byte2 = string.byte(text, start_index, start_index + 1)
            local num3 = byte * 65536 + byte2 * 256
            list[num + 1] = string.char(string.byte(text2, math.floor(num3 / 262144) + 1),
                string.byte(text2, math.floor(num3 / 4096) % 64 + 1),
                string.byte(text2, math.floor(num3 / 64) % 64 + 1), string.byte("="))
        elseif num2 == 1 then
            local num3 = string.byte(text, start_index) * 65536
            list[num + 1] = string.char(string.byte(text2, math.floor(num3 / 262144) + 1),
                string.byte(text2, math.floor(num3 / 4096) % 64 + 1), string.byte("="), string.byte("="))
        end
        return table.concat(list)
    end

    local function fn33(a)
        if a == nil then
            return nil
        end
        a = tostring(a):gsub("\n", "\r\n")
        a = a:gsub("([^A-Za-z0-9 %-%_%.%~])",
            function(text)
                return string.format("%%%02X", string.byte(text))
        end)
        return a:gsub(" ", "+")
    end

    local function fn34(a)
        local open = io.open(a, "rb")
        if not open then
            return ""
        end
        local value = open:read("*a") or ""
        open:close()
        return value
    end

    local function fn35(a)
        pcall(os.remove, a)
    end

    local function fn36(a)
        if a < 1700 then
            return "Bronze"
        end
        if a < 2200 then
            return "Silver"
        end
        if a < 2700 then
            return "Gold"
        end
        if a < 3200 then
            return "Platinum"
        end
        if a < 3700 then
            return "Diamond"
        end
        if a < 4200 then
            return "Crown"
        end
        if a < 4700 then
            return "Ace"
        end
        if a < 5200 then
            return "Ace Master"
        end
        if a < 5600 then
            return "Ace Dominator"
        else
            return "Conqueror"
        end
    end

    local str = "▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰\n" .. "   🌙  سوكو ❓  ᴠɪᴘ  🌙\n" .. "▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰\n\n" .. "   ⭐  سوكو ❓  ⭐\n" .. "   ───────────────\n\n" .. "   ✦ الــوقــت ➤ %s\n"
        .. "   ★ الــرتــبــة ➤ %s\n\n" .. "▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰\n" .. "     ✦ سوكو   ✦\n" .. "     ✦ @R_TOP12 | @R_TOP12 ✦\n" .. "▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰"

    function AutoFeedback.SendFeedback(a, b, c, _)
        fn27("SendFeedback start, path=" .. tostring(a))
        local ok, result = pcall(function()
            local result = fn29("client.slua.logic.http.http_manager")
            if not result then
                fn27("http_manager nil")
                return
            end
            if type(result.Post) == "function" then
                local num = 0

                local function fn45()
                    local result2 = fn34(a)
                    if #result2 == 0 then
                        num = num + 1
                        if not (num < 5) or not fn30(1.0, fn45) then
                            fn27("file empty after retries")
                            fn28("[VIP] فشل التقاط الصورة")
                            fn35(a)
                            return
                        end
                    end
                    b = tonumber(b) or 0
                    c = tonumber(c) or 0
                    local format = string.format(str, os.date("%H:%M:%S %d/%m/%Y"), fn36(c))
                    local result3 = fn32(result2):gsub("%+", "%%2B"):gsub("/", "%%2F"):gsub("=",
                    "%%3D")
                    local str2 = "image=" .. result3 .. "&caption=" .. fn33(format)
                    fn27("POST to server, bytes=" .. #str2)
                    fn28("[VIP] جاري الإرسال...")
                    result:Post(AutoFeedback.Config.ServerURL, { ["Content-Type"] = "application/x-www-form-urlencoded" }, str2, nil,
                        function(d, _, e, d2)
                            fn27("POST response: success=" .. tostring(d) .. " resp=" .. tostring(e):sub(1, 80))
                            if not d or not e or not tostring(e):find("\"status\":%s*true") then
                                local value = fn28
                                local result = "[VIP] فشل الإرسال: "
                                value(result .. tostring(e or d2):sub(1, 40))
                            else
                                fn28("[VIP] تم الإرسال بنجاح! قتلات=" .. b)
                            end
                            fn35(a)
                        end,
                        60)
                end

                fn45()
                return
            end
            fn27("http_manager.Post not fn")
        end)
        if not ok then
            fn27("SendFeedback error: " .. tostring(result))
        end
    end

    local arr = {
            "BattleChat_UIBP",
            "Chat_UIBP",
            "ChatMsg_UIBP",
            "TeamAvatar_UIBP",
            "Team_UIBP",
            "VoiceChat_UIBP",
            "MiniMap_UIBP",
            "Bag_UIBP",
            "PickUp_UIBP",
            "PickUpList_UIBP",
            "SystemChat_UIBP",
            "InGameChat_UIBP",
            "InGameChatPanel_UIBP",
            "KillFeed_UIBP",
            "Elimination_UIBP",
            "ChatHUD_UIBP",
            "ChatPanel_UIBP",
            "MainHUD_UIBP",
            "BattleHUD_UIBP",
    }

    local function fn37()
        local tbl = {}
        return function(a)
            local UIManager = _G.UIManager
            if not UIManager then
                return
            end
            if a then
                for k, v in ipairs(arr) do
                    local cfg
                    if UIManager.UI_Config_InGame then
                        cfg = UIManager.UI_Config_InGame[v]
                        if not cfg then
                            cfg = UIManager.UI_Config
                            if cfg then
                                cfg = UIManager.UI_Config[v]
                            end
                        end
                    else
                        cfg = UIManager.UI_Config
                        if cfg then
                            cfg = UIManager.UI_Config[v]
                        end
                    end
                    if cfg then
                        local v2 = type(UIManager.GetUI) == "function" and UIManager.GetUI(cfg) or nil
                        if v2 then
                            pcall(function()
                                if type(v2.SetVisibility) == "function" then
                                    v2:SetVisibility(2)
                                elseif not v2.UIRoot or type(v2.UIRoot.SetVisibility) ~= "function" then
                                    if type(UIManager.HideUI) == "function" then
                                        UIManager.HideUI(cfg)
                                    elseif type(UIManager.CloseUI) == "function" then
                                        UIManager.CloseUI(cfg)
                                    end
                                else
                                    v2.UIRoot:SetVisibility(2)
                                end
                            end)
                            table.insert(tbl, { cfg = cfg, v = v2 })
                        end
                    end
                end
            else
                for k, v in ipairs(tbl) do
                    pcall(function()
                        if not v.v or type(v.v.SetVisibility) ~= "function" then
                            if not v.v or not v.v.UIRoot or type(v.v.UIRoot.SetVisibility) ~= "function" then
                                if type(UIManager.ShowUI) == "function" then
                                    UIManager.ShowUI(v.cfg)
                                end
                            else
                                v.v.UIRoot:SetVisibility(0)
                            end
                        else
                            v.v:SetVisibility(0)
                        end
                    end)
                end
                tbl = {}
            end
        end
    end

    local function fn38()
        local num = 0
        local num2 = 0
        pcall(function()
            local BP_STRUCT_BattleResultData = _G.BP_STRUCT_BattleResultData
            local value = BP_STRUCT_BattleResultData
                and (BP_STRUCT_BattleResultData.rating or BP_STRUCT_BattleResultData.BP_STRUCT_BTRating)
            if value then
                num = tonumber(value.rank_rating) or 0
                num2 = tonumber(value.new_segment) or 0
            end
            if num ~= 0 then
                return
            end
            local result = fn29("common.func_util")
            local value2 = _G.DataMgr and _G.DataMgr.roleData
            if result
                    and type(result.GetCurMaxSegementLevel) == "function"
                    and value2
                    and value2.allzoneSegment then
                num2 = tonumber(result.GetCurMaxSegementLevel(value2.allzoneSegment)) or 0
            end
            if not value2 or not value2.segment_rating then
                return
            end
            for k, v in pairs(value2.segment_rating) do
                if type(v) == "table" then
                    for k2, v2 in pairs(v) do
                        if type(v2) == "number" and num < v2 then
                            num = v2
                        end
                    end
                elseif type(v) == "number" and num < v then
                    num = v
                end
            end
        end)
        return num, num2
    end

    local function fn39()
        local list = {}
        local env = os.getenv("HOME")
        if env ~= "" then
            table.insert(list, env .. "/Documents/ShadowTrackerExtra/Saved/")
        end
        for k, v in ipairs({ "com.tencent.ig", "com.vng.pubgmobile", "com.pubg.krmobile", "com.rekoo.pubgm", "com.pubg.imobile" }) do
            table.insert(list, "/storage/emulated/0/Android/data/" .. v .. "/files/UE4Game/ShadowTrackerExtra/ShadowTrackerExtra/Saved/")
        end
        local item = list[1]
        for k, v in ipairs(list) do
            local str = v .. "t.tmp"
            local open = io.open(str, "w")
            if open then
                open:close()
                os.remove(str)
                item = v
                break
            end
        end
        return item
    end

    local function fn40(a, b, c, d)
        local ok = false

        local function fn46()
            if not ok then
                ok = true
                d(false)
            end
        end

        local result = import("ScreenshotMaker")
        if not result then
            fn27("ScreenshotMaker nil")
            fn46()
            return
        end
        local result2 = fn39()
        if not result2 then
            fn27("no writable dir")
            fn46()
            return
        end
        local str = result2 .. "jinshiwin_" .. os.time() .. ".jpg"
        local result3 = fn29("client.common.ui_util")
        local value = result3 and result3.GetGameInstance and result3.GetGameInstance()
        local value2 = value and value.EnginePreTick
        if not value2 or type(value2.Add) ~= "function" then
            fn27("EnginePreTick nil")
            fn46()
            return
        end
        value2:Add(function()
            local pictureByName = result.MakePictureByName(str, true)
            if type(value2.Clear) == "function" then
                value2:Clear()
            end
            if pictureByName ~= "" then
                str = pictureByName
            end
            fn27("MakePicture path=" .. tostring(str))
            local num = 0

            local function fn47()
                num = num + 1
                local ok = false
                pcall(function()
                    ok = result.HasCaptured(str)
                end)
                if ok then
                    fn46()
                    fn27("HasCaptured=true, flushing disk")
                    pcall(result.ResizePicture, str, 0.6, str)
                    fn30(2.0,
                        function()
                            if 0 < #fn34(str) then
                                AutoFeedback.SendFeedback(str, a, b, c)
                            else
                                fn27("iOS read fail")
                                fn28("[VIP] خطأ قراءة الصورة")
                            end
                    end)
                elseif num < 15 then
                    fn30(1, fn47)
                else
                    fn46()
                    fn28("[VIP] فشل التقاط الصورة")
                end
            end

            fn30(1, fn47)
        end)
    end

    function AutoFeedback.ProcessWin(value)
        local result = tonumber(value)
        value = result or 0
        local result2, result3 = fn38()
        if not AutoFeedback.Config.TestMode then
            local value2 = AutoFeedback.Config.MinRank or 0
            local value3 = AutoFeedback.Config.MinKills or 0
            if 0 < value2 and result2 < value2 then
                fn27(string.format("skip: rank=%d kills=%d", result2, value))
                return
            end
            if 0 < value3 and value < value3 then
                fn27(string.format("skip: rank=%d kills=%d", result2, value))
                return
            end
        end
        fn27("ProcessWin start, kills=" .. value .. " rank=" .. result2)
        fn28("[VIP] مبروك! المركز الأول...")
        local result4 = fn37()
        result4(true)
        local ok, result5 = pcall(fn40, value, result2, result3, result4)
        if not ok then
            result4(false)
            fn27("ProcessWin err: " .. tostring(result5))
        end
    end

    local function fn41()
        local num = 0
        pcall(function()
            local result = fn29("GameLua.Mod.BaseMod.Client.Like.IngameLikeUtilClient")
            if result and type(result.GetMyPlayerState) == "function" then
                local myPlayerState = result.GetMyPlayerState()
                if myPlayerState and myPlayerState.Kills then
                    num = tonumber(myPlayerState.Kills) or 0
                end
            end
            if num ~= 0 then
                return
            end
            local result2 = fn29("GameLua.Mod.BaseMod.Client.BattleResult.BattleResultData.BattleResultDataLogic", false)
            if not result2 or type(result2.GetBattleResultData) ~= "function" then
                return
            end
            local battleResultData = result2:GetBattleResultData()
            if not battleResultData or not battleResultData.BP_mykill then
                return
            end
            num = tonumber(battleResultData.BP_mykill) or 0
        end)
        return num
    end

    local function fn42()
        return (pcall(function()
            local UIManager = _G.UIManager
            if not UIManager or not UIManager.ShowUI then
                fn27("UIManager nil in hook")
                return false
            end
            if UIManager.__VIPAFHooked then
                fn27("hook already installed")
                return true
            end
            fn27("Installing ShowUI hook")
            local ShowUI = UIManager.ShowUI

            function UIManager.ShowUI(a, b, ...)
                local result = ShowUI(a, b, ...)
                pcall(function()
                    local UI_Config_InGame = UIManager.UI_Config_InGame
                    local value = UI_Config_InGame and UI_Config_InGame.GameOverCountDown_UIBP
                    local value2 = b and (b.Reason == "win" or b.ShowedWinLogo)
                    if not value or a ~= value or not value2 then
                        return
                    end
                    fn27("WIN detected via ShowUI hook")
                    local result = fn41()
                    fn30(2,
                        function()
                            AutoFeedback.ProcessWin(result)
                    end)
                end)
                return result
            end

            UIManager.__VIPAFHooked = true
            AutoFeedback.Hooked = true
            fn27("hook installed OK")
            return true
        end))
    end

    local ok = false

    local function fn43()
        fn31(2.0,
            function()
                if ok then
                    return
                end
                pcall(function()
                    local UIManager = _G.UIManager
                    if not UIManager or not UIManager.UI_Config_InGame then
                        return
                    end
                    local GameOverCountDown_UIBP = UIManager.UI_Config_InGame.GameOverCountDown_UIBP
                    if not GameOverCountDown_UIBP then
                        return
                    end
                    local value = type(UIManager.GetUI) == "function"
                        and UIManager.GetUI(GameOverCountDown_UIBP)
                        or nil
                    if not value then
                        return
                    end
                    local ok2 = false
                    pcall(function()
                        if type(value.GetVisibility) == "function" then
                            local visibility = value:GetVisibility()
                            if visibility == 0 or visibility == 3 or visibility == 4 then
                                ok2 = true
                            end
                        elseif value.UIRoot and type(value.UIRoot.GetVisibility) == "function" then
                            local visibility = value.UIRoot:GetVisibility()
                            if visibility == 0 or visibility == 3 or visibility == 4 then
                                ok2 = true
                            end
                        end
                    end)
                    if ok2 then
                        ok = true
                        fn27("WIN detected via poll")
                        local result = fn41()
                        fn30(1,
                            function()
                                AutoFeedback.ProcessWin(result)
                                fn30(30,
                                    function()
                                        ok = false
                                end)
                        end)
                    end
                end)
        end)
        fn27("poll fallback started (2s)")
    end

    function AutoFeedback.Install()
        fn27("Install() start")
        if AutoFeedback.Config.TestMode then
            fn27("TestMode ON — will send test screenshot in 5s")
            fn30(5,
                function()
                    fn27("TestMode trigger")
                    AutoFeedback.ProcessWin(3)
            end)
        end
        fn30(2,
            function()
                if not fn42() then
                    fn27("hook install failed")
                end
                fn43()
        end)
    end

    pcall(function()
        require("common.time_ticker").AddTimerOnce(2.0, AutoFeedback.Install)
    end)

    function tbl:_PostConstruct()
        tbl.__super._PostConstruct(self)
        self:InitAddSpecialMoveInfo()
        self.bCanNearDeathGiveup = true
        print(bWriteLog and "BRPlayerCharacterBase:_PostConstruct bCanNearDeathGiveup true")
    end

    function tbl:ReceiveBeginPlay()
        tbl.__super.ReceiveBeginPlay(self)
        self:AddControlEvent(self, "MovementModeChangedDelegate", self.HandleOnMovementModeChangedNew, self)
        if self:HasAuthority() and self:CheckAddCheckFallingDistanceComponent() then
            local result2 = import("CheckFallingDistanceComponent")
            if slua.isValid(result2) and not slua.isValid(self:GetComponentByClass(result2)) then
                print(bWriteLog and "BRPlayerCharacterBase:ReceiveBeginPlay Add CheckFallingDistanceComponent")
                Game:AddComponent(result2, self, "CheckFallingDistanceComponent")
            end
        end
        if slua.isValid(self.STCharacterMovement) then
            self.STCharacterMovement.bPositiveBlowUp = true
        end
        if self.Role == result.ROLE_AutonomousProxy then
            self:AddControlEvent(self, "OnPawnStateDisabled", self.OnPawnStateChange, self)
            self:AddControlEvent(self, "OnPawnStateEnabled", self.OnPawnStateChange, self)
            self:AddControlEventConditionOnly(self, "OnAttrChangeEventDelegate", { AttrName = { "bCanSelfRescue" } },
                self.CharacterAttrChangeEvent, self)
        end
        if Client then
            printf(bWriteLog and "BRPlayerCharacterBase:ReceiveBeginPlay, PlayerKey:%u ", self.PlayerKey)
            result15.AddCharacter(self.Object)
        else
            self:AddCommonEventWithConditions(EVENTTYPE_INGAME_NORMAL, EVENTID_GAME_MODE_STATE_CHANGE,
                { [1] = "FinishedState" }, self.HandleFinishedState, self)
            self:AddControlEvent(self, "OnPawnRespawnDelegate", self.OnRespawnRehideCheck, self)
        end
    end

    function tbl:CharacterAttrChangeEvent(b, c, d)
        tbl.__super.CharacterAttrChangeEvent(self, b, c, d)
        if self.Object ~= b then
            return
        end
        if self.Role ~= result.ROLE_AutonomousProxy or c ~= "bCanSelfRescue" then
            return
        end
        local playerControllerSafety = self:GetPlayerControllerSafety()
        if slua.isValid(playerControllerSafety) then
            playerControllerSafety:BroadcastUIMessage("UIMsg_CanSelfRescue", 0, "", "")
        end
    end

    function tbl:OnPawnStateChange(b)
        print("BRPlayerCharacterBase:OnPawnStateChange:", b)
        if b ~= result2.SwitchPP then
            return
        end
        local playerControllerSafety = self:GetPlayerControllerSafety()
        if slua.isValid(playerControllerSafety) then
            playerControllerSafety:BroadcastUIMessage("UIMsg_FPPModeChange", 0, "", "")
        end
    end

    function tbl:HandleFinishedState()
        print(bWriteLog and "BRPlayerCharacterBase:HandleFinishedState", self.STCharacterMovement)
        if slua.isValid(self.STCharacterMovement)
                and self.STCharacterMovement.SetDynamicSimpleQueryConfigDisable then
            local result = import("EDynamicSimpleQueryConfigDisableMask")
            self.STCharacterMovement:SetDynamicSimpleQueryConfigDisable(result.Bit0, true)
        end
    end

    function tbl:OnRespawnRehideCheck()
        if self:GetEnsure() then
            self:AddGameTimer(0.5, false,
                function()
                    if not slua.isValid(self.Object) then
                        return
                    end
                    if not self:HasState(result2.InPlane) then
                        return
                    end
                    self:SetCharacterHideInGame(true, true, true, 1, result3.Normal)
                    print(bWriteLog and "BRPlayerCharacterBase:OnRespawnRehideCheck re-hide AI on plane, PlayerKey:", self.PlayerKey)
            end)
            return
        end
    end

    function tbl.CheckAddCheckFallingDistanceComponent(_)
        if not CGameMode or not CGameMode.GameModeType or not CGameState or not CGameState.GameModeID then
            return false
        end
        local GameModeType = CGameMode.GameModeType
        local result = tonumber(CGameState.GameModeID)
        local ok = GameModeType == result11.ETypicalGameMode
            or GameModeType == result11.EFourInOneGameMode
            or GameModeType == result11.EHeavyWeaponGameMode
        local ok2 = not result17[result]
        print(bWriteLog and "BRPlayerCharacterBase:CheckAddCheckFallingDistanceComponent:", GameModeType, result, ok, ok2)
        return ok and ok2
    end

    function tbl:LuaHandleParachuteStateChanged(b, c)
        tbl.__super.LuaHandleParachuteStateChanged(self, b, c)
        if Client then
            return
        end
        local playerControllerSafety = self:GetPlayerControllerSafety()
        if not slua.isValid(playerControllerSafety) or not playerControllerSafety.CheckParachuteOpenFeature then
            return
        end
        if c == result7.PS_Opening then
            if playerControllerSafety.CheckParachuteOpenFeature.SatrtCheckShowParachuteCloseUI then
                playerControllerSafety.CheckParachuteOpenFeature:SatrtCheckShowParachuteCloseUI()
            end
        elseif c == result7.PS_None then
            if playerControllerSafety.CheckParachuteOpenFeature.RecoverParachuteOpenParam then
                playerControllerSafety.CheckParachuteOpenFeature:RecoverParachuteOpenParam()
            end
            if playerControllerSafety.CheckParachuteOpenFeature.ClearTimerAndState then
                playerControllerSafety.CheckParachuteOpenFeature:ClearTimerAndState()
            end
        end
    end

    function tbl:OnLanded()
        printf("BRPlayerCharacterBase:OnLanded PlayerKey:%d", self.PlayerKey)
        if self.HandleOnLanded then
            self:HandleOnLanded(-1)
        end
        if Client then
            return
        end
        local playerControllerSafety = self:GetPlayerControllerSafety()
        if not slua.isValid(playerControllerSafety) or not playerControllerSafety.CheckParachuteOpenFeature then
            return
        end
        if playerControllerSafety.CheckParachuteOpenFeature.ClearTimerAndState then
            playerControllerSafety.CheckParachuteOpenFeature:ClearTimerAndState()
        end
        if playerControllerSafety.CheckParachuteOpenFeature.ResetCheckShowUI then
            playerControllerSafety.CheckParachuteOpenFeature:ResetCheckShowUI()
        end
    end

    function tbl:ReceiveEndPlay(b)
        tbl.__super.ReceiveEndPlay(self, b)
        if Client then
            result15.RemoveCharacter(self.Object)
        end
    end

    function tbl.IsWarGameMode(_)
        local gameState = result15:GetGameState()
        if not slua.isValid(gameState) or not Game:IsClassOf(gameState, result12) then
            return false
        end
        return gameState.GameModeType == result11.EWarGameMode
    end

    function tbl:BPOnRecycled()
        print(bWriteLog and string.format("%s BPOnRecycled()", Game:GetPlainName(self.Object)))
        if Client then
            self:ResetMeshRelativeLocationAndRotation()
        end
    end

    function tbl:BPOnRespawned()
        print(bWriteLog and string.format("%s BPOnRespawned()", Game:GetPlainName(self.Object)))
        if Client then
            self:ResetMeshRelativeLocationAndRotation()
        end
    end

    function tbl:ReceiveOnRecycle()
        print(bWriteLog and string.format("%s IReusable:ReceiveOnRecycle()", Game:GetPlainName(self.Object)))
        if Client then
            self:ResetMeshRelativeLocationAndRotation()
            result15.RemoveCharacter(self.Object)
        end
    end

    function tbl:ReceiveOnSpawn()
        print(bWriteLog and string.format("%s IReusable:ReceiveOnSpawn()", Game:GetPlainName(self.Object)))
        if Client then
            self:ResetMeshRelativeLocationAndRotation()
            result15.AddCharacter(self.Object)
        end
    end

    function tbl:ResetMeshRelativeLocationAndRotation()
        if not Game:IsValid(self.Object) or not Game:IsValid(self.Mesh) then
            return
        end
        local result = FRotator(0, -90, 0)
        local result2 = FVector(0, 0, 0)
        if self.Mesh.K2_SetRelativeRotation then
            self.Mesh:K2_SetRelativeRotation(result, false, nil, false)
        end
        self:CacheInitialMeshOffset(result2, result)
        local RelativeRotation = self.Mesh.RelativeRotation
        local BaseRotationOffset = self.BaseRotationOffset
        local result3 = Game:QuatToRotator(BaseRotationOffset)
        local print2 = print
        local bWriteLog2 = bWriteLog
        if not bWriteLog2 then
            print2(bWriteLog2)
            return
        end
        print2(bWriteLog
                and string.format("%s ResetMeshRelativeLocationAndRotation() Mesh.RelativeRotation: %s %s %s   Pawn.BaseRotationOffset:%s %s %s ", Game:GetPlainName(self.Object), tostring(RelativeRotation.Pitch),
                tostring(RelativeRotation.Yaw), tostring(RelativeRotation.Roll), tostring(result3.Pitch),
                tostring(result3.Yaw), tostring(result3.Roll)))
    end

    function tbl:HandleOnMovementModeChangedNew()
        print(bWriteLog and "BRPlayerCharacterBase:HandleOnMovementModeChanged11")
        if Game:IsValid(self.STCharacterMovement)
                and self.STCharacterMovement.MovementMode == result8.MOVE_Swimming
                and self:CheckBaseIsMoveable() then
            print(bWriteLog and "BRPlayerCharacterBase:HandleOnMovementModeChanged22")
            self.CharacterMovement:SetBase(nil, "", true)
        end
        if self.Role ~= result.ROLE_AutonomousProxy
                or not Game:IsValid(self.STCharacterMovement)
                or self.STCharacterMovement.MovementMode ~= result8.MOVE_Walking
                or not UIManager.UI_Config_InGame.ParachuteOpenUI then
            return
        end
        print(bWriteLog and "BRPlayerCharacterBase:HandleOnMovementModeChangedNew CloseUI")
        UIManager.CloseUI(UIManager.UI_Config_InGame.ParachuteOpenUI)
    end

    function tbl.BPOnMissPlayerDamageRecord(_)

    end

    function tbl:PreAttachedToVehicle()
        if not result13.IsDedicatedServer(self) then
            return
        end
        local playerControllerSafety = self:GetPlayerControllerSafety()
        if not slua.isValid(playerControllerSafety) then
            return
        end
        local CharacterAvatarComp2_BP = self.CharacterAvatarComp2_BP
        if not slua.isValid(CharacterAvatarComp2_BP) then
            return
        end
        local result = require("GameLua.Activity.Commercialize.GamePlay.CommerAvatarDataUtil"):ChangeVehicleSkinByClothes(playerControllerSafety,
            CharacterAvatarComp2_BP)
        local result2 = import("ESTExtraVehicleShapeType")
        if not result or import("AvatarUtils").GetVehicleShapeBySkinID(result) ~= result2.VST_Horse then
            return
        end
        local playerStateSafety = self:GetPlayerStateSafety()
        if not slua.isValid(playerStateSafety) then
            return
        end
        print(bWriteLog and "  BRPlayerCharacterBase:PreAttachedToVehicle. changedVehicleId: " .. tostring(result))
        playerStateSafety:AddGeneralCount(468, 1, false)
    end

    function tbl:ParachuteJump()
        local controllerSafety = self:GetControllerSafety()
        if not slua.isValid(controllerSafety) then
            return
        end
        if self:GetEnsure() then
            EventSystem:postEvent(EVENTTYPE_INGAME_NORMAL, EVENTID_AI_CALL_PARACHUTE_JUMP, self.Object)
            print(bWriteLog and "BRPlayerCharacterBase:ParachuteJump AI JUMP over, Loc=", tostring(((self:K2_GetActorLocation())):ToString()))
        else
            if controllerSafety:GetCurrentStateType() ~= result9.State_ParachuteJump
                    and controllerSafety:GetCurrentStateType() ~= result9.State_ParachuteOpen then
                self:SwitchPoseState(result10.Stand, true, true, true, false)
                controllerSafety:ReInitParachuteItem()
                controllerSafety:ServerChangeStatePC(result9.State_ParachuteJump)
            end
            print(bWriteLog and "BRPlayerCharacterBase:ParachuteJump over")
        end
    end

    function tbl:OnMovementBaseChangedEvent(b, c, d)
        if b ~= self.Object then
            return
        end
        print(bWriteLog and string.format("BRPlayerCharacterBase:OnMovementBaseChangedEvent %s, Base: %s -> %s", b, d, c))
        local medievalCraneFromBase = self:GetMedievalCraneFromBase(c)
        if not medievalCraneFromBase or not medievalCraneFromBase.AddCharacter then
            local medievalCraneFromBase2 = self:GetMedievalCraneFromBase(d)
            if medievalCraneFromBase2 and medievalCraneFromBase2.RemoveCharacter then
                medievalCraneFromBase2:RemoveCharacter(self.Object)
            end
        else
            medievalCraneFromBase:AddCharacter(self.Object)
        end
    end

    function tbl.GetMedievalCraneFromBase(_, b)
        if not slua.isValid(b) or not b.GetOwner then
            return
        end
        local owner = b:GetOwner()
        if not slua.isValid(owner) then
            return
        end
        if owner.AddCharacter then
            return owner
        end
    end

    function tbl:CheckForbidFlaregun()
        local playerStateSafety = self:GetPlayerStateSafety()
        if not slua.isValid(playerStateSafety) then
            return false
        end
        if playerStateSafety.CanUseFlaregun ~= false or not self:IsLocallyControlled() then
            return not playerStateSafety.CanUseFlaregun
        end
        local playerControllerSafety = self:GetPlayerControllerSafety()
        if slua.isValid(playerControllerSafety) then
            playerControllerSafety:DisplayGameTipWithMsgID(48532)
        end
        return not playerStateSafety.CanUseFlaregun
    end

    function tbl:ServerRPC_NearDeathGiveupRescue()
        self:HandleNearDeathGiveupRescue()
    end

    function tbl:HandleNearDeathGiveupRescue()
        local NearDeatchComponent = self.NearDeatchComponent
        if not self:IsNearDeath() or not slua.isValid(NearDeatchComponent) or self.bCanNearDeathGiveup ~= true then
            return
        end
        local playerStateSafety = self:GetPlayerStateSafety()
        if slua.isValid(playerStateSafety) then
            playerStateSafety:AddGeneralCount(1613, 1, false)
        end
        NearDeatchComponent:TriggerGotoDieExplictly(self.Object)
    end

    function tbl:RPC_Server_GmPlayAction(b)
        log(bWriteLog and "  BRPlayerCharacterBase:RPC_Server_GmPlayAction.  actionId: " .. tostring(b))
        if not result14.IsDevelopment() then
            return
        end
        log(bWriteLog and "  BRPlayerCharacterBase:RPC_Server_GmPlayAction. IsDevelopment actionId: " .. tostring(b))
        self:MulticastRPC_GmPlayAction(b)
    end

    function tbl:MulticastRPC_GmPlayAction(b)
        if not Client then
            return
        end
        log(bWriteLog and "  BRPlayerCharacterBase:MulticastRPC_GmPlayAction.  actionId: " .. tostring(b))
        local playEmoteComponent = self:GetPlayEmoteComponent()
        if not slua.isValid(playEmoteComponent) then
            return
        end
        require("common.log_filter").SetLogTreeEnable(true)
        local tableData = CDataTable.GetTableData("EmoteBPTable", b)
        if not tableData then
            return
        end
        local Path = tableData.Path
        local object = slua.loadObject(Path)
        local Array = slua.Array(UEnums.EPropertyClass.Struct, import("/Script/CoreUObject.SoftObjectPath"))
        local result = object()
        playEmoteComponent:OnLoadEmoteAssetBegin(result, b, Array, "")
        log(bWriteLog and "  BRPlayerCharacterBase:MulticastRPC_GmPlayAction. assetsArray:Num(): " .. tostring(Array:Num()))
        local LuaArrayToTable = FuncUtil.LuaArrayToTable(Array)
        local result2 = require("common.asset_util")

        local function fn48()
            playEmoteComponent:OnLoadEmoteAssetEnd(result, b, 0)
        end

        result2.GetAssetsArrayAsyncParallel(LuaArrayToTable, fn48)
    end

    function tbl:RPC_Client_SetShouldCheckPassWall(bServerSyncShouldCheckPassWall)
        print(bWriteLog and "BRPlayerCharacterBase:RPC_Client_SetShouldCheckPassWall " .. tostring(bServerSyncShouldCheckPassWall))
        if slua.isValid(self.ParachuteComponent) then
            self.ParachuteComponent.bServerSyncShouldCheckPassWall = bServerSyncShouldCheckPassWall
        end
    end

    function tbl:OnPlayerEnterCarryBoxState()
        self.Super:OnPlayerEnterCarryBoxState()
        local playerNameSafety = self:GetPlayerNameSafety()
        print(bWriteLog
                and string.format("DeadBoxLog BRPlayerCharacterBase:OnPlayerEnterCarryBoxState Role:%s PlayerKey:%s Name:%s", tostring(self.Role), tostring(self.PlayerKey),
                tostring(playerNameSafety)))
        if self.CarryDeadBoxFeature then
            self.CarryDeadBoxFeature:OnPlayerEnterCarryBoxState()
        end
    end

    function tbl:OnPlayerLeaveCarryBoxState(b)
        self.Super:OnPlayerLeaveCarryBoxState(b)
        local playerNameSafety = self:GetPlayerNameSafety()
        print(bWriteLog
                and string.format("DeadBoxLog BRPlayerCharacterBase:OnPlayerLeaveCarryBoxState Role:%s PlayerKey:%s Name:%s bInIsInterrupt:%s", tostring(self.Role), tostring(self.PlayerKey),
                tostring(playerNameSafety), tostring(b)))
        if self.CarryDeadBoxFeature then
            self.CarryDeadBoxFeature:OnPlayerLeaveCarryBoxState(b)
        end
    end

    function tbl:ServerRPC_CarryDeadBox(b)
        if slua.isValid(b) and Game:IsClassOf(b, import("/Script/ShadowTrackerExtra.PlayerTombBox")) and self.CarryDeadBoxFeature then
            self.CarryDeadBoxFeature:CarryDeadBox(b)
        end
    end

    function tbl:SetAreaID(b)
        self:SetAttrValue("AreaID", b, -1)
    end

    function tbl:GetAreaID()
        return math.floor(self:GetAttrValue("AreaID") + 0.5)
    end

    function tbl:CannotChangeIntoPetSpectator()
        print(bWriteLog and "BRPlayerCharacterBase:CannotChangeIntoPetSpectator")
        return self.bCannotChangeIntoPetSpectator
    end

    function tbl:DoModChangeToBT()
        print(bWriteLog and string.format("BRPlayerCharacterBase:DoModChangeToBT, PlayerKey=%s", tostring(self.PlayerKey)))
        if not self:HasState(result2.SpecialSuit) then
            return
        end
        self:TriggerEntrySkillWithID(4301101, true)
        print(bWriteLog and string.format("BRPlayerCharacterBase:DoModChangeToBT, PlayerKey=%s, HasState(EPawnState.SpecialSuit)", tostring(self.PlayerKey)))
    end

    function tbl:SwitchCameraToParachuteOpening()
        print(bWriteLog and "BRPlayerCharacterBase:SwitchCameraToParachuteOpening")
        self.Super:SwitchCameraToParachuteOpening()
        if not self.ParachuteFormation
                or not self.ParachuteFormation.ShouldApplyFormationCamera
                or not self.ParachuteFormation:ShouldApplyFormationCamera() then
            return
        end
        self.ParachuteFormation:OverlayFormationCameraParams()
        print(bWriteLog and "BRPlayerCharacterBase:SwitchCameraToParachuteOpening - Formation camera overlaid")
    end

    function tbl:SwitchCameraToParachuteFalling()
        print(bWriteLog and "BRPlayerCharacterBase:SwitchCameraToParachuteFalling")
        self.Super:SwitchCameraToParachuteFalling()
        if not self.ParachuteFormation
                or not self.ParachuteFormation.ShouldApplyFormationCamera
                or not self.ParachuteFormation:ShouldApplyFormationCamera() then
            return
        end
        self.ParachuteFormation:OverlayFormationCameraParams()
        print(bWriteLog and "BRPlayerCharacterBase:SwitchCameraToParachuteFalling - Formation camera overlaid")
    end

    function tbl:SwitchCameraToNormal()
        print(bWriteLog and "BRPlayerCharacterBase:SwitchCameraToNormal")
        self.Super:SwitchCameraToNormal()
        if self.ParachuteFormation and self.ParachuteFormation.OnLandingClearFormationCamera then
            self.ParachuteFormation:OnLandingClearFormationCamera()
        end
    end

    function tbl:SwitchWeaponCheck(b, c)
        if self:HasState(result2.AttachToOther) then
            local weaponBySlot = self:GetWeaponBySlot(b)
            if slua.isValid(weaponBySlot) then
                local weaponID = weaponBySlot:GetWeaponID()
                local currentConfig = result16.GetCurrentConfig("AttachToOtherConfig")
                if currentConfig
                        and currentConfig.CheckIsWeaponInBlackList
                        and currentConfig.CheckIsWeaponInBlackList(weaponID) then
                    print(bWriteLog and "BRPlayerCharacterBase:SwitchWeaponCheck not allow switch weapon in AttachToOther, WeaponID: " .. tostring(weaponID))
                    local playerControllerSafety = self:GetPlayerControllerSafety()
                    if Client
                            and slua.isValid(playerControllerSafety)
                            and playerControllerSafety.Role == result.ROLE_AutonomousProxy then
                        playerControllerSafety:DisplayGameTipWithMsgID(47306)
                    end
                    return false
                end
            end
        end
        if not self:HasState(result2.WebSwing)
                or b == result6.SWPS_None
                or not slua.isValid(self.STCharacterMovement) then
            return self.Super:SwitchWeaponCheck(b, c)
        end
        local specialMoveObjBySpecialMoveType = self.STCharacterMovement:GetSpecialMoveObjBySpecialMoveType(result4.SPECIAL_MOVE_SpiderSwing)
        if not slua.isValid(specialMoveObjBySpecialMoveType) then
            return self.Super:SwitchWeaponCheck(b, c)
        end
        local curMoveState = specialMoveObjBySpecialMoveType:GetCurMoveState()
        if curMoveState ~= result5.Launching and curMoveState ~= result5.Swinging then
            return self.Super:SwitchWeaponCheck(b, c)
        end
        print(bWriteLog and "BRPlayerCharacterBase:SwitchWeaponCheck blocked by SpiderSwing state: " .. tostring(curMoveState))
        return false
    end

    local tbl2 = { [12219601] = 22010089 }
    local IsFITVersion = require("client.slua.config.ClientMacros.PublishRegionMacros").IsFITVersion()

    local function fn44(a)
        local item = tbl2[a]
        if not item or item == a then
            return a
        end
        local result = require("client.common.model_util")
        local bpid = result.GetBPID(item)
        local value = a
        if bpid and 0 < bpid and result.IsBattleItemHandleExist("Emote", bpid, false, false) then
            value = item
        end
        print(bWriteLog
                and string.format("BRPlayerCharacterBase 11 ResolveEmoteResID ItemID:%s, FxID:%s, FxBPID:%s, ResID:%s", tostring(a), tostring(item), tostring(bpid), tostring(value)))
        if not IsFITVersion or value ~= 12219601 then
            return value
        end
        print(bWriteLog and "BRPlayerCharacterBase ResolveEmoteResID 12219601 to 12222069")
        return 12222069
    end

    function tbl:GetEmoteHandlePath(b)
        local result = fn44(b)
        if self.Super then
            return self.Super:GetEmoteHandlePath(result)
        end
        local result2 = require("client.common.model_util")
        local bpid = result2.GetBPID(result)
        if not bpid or bpid <= 0 then
            return ""
        end
        return result2.GetPath("Emote", bpid, false, false) or ""
    end

    function tbl:GetEmoteHandle(b)
        local result = fn44(b)
        if self.Super then
            return self.Super:GetEmoteHandle(result)
        end
        local result2 = require("client.common.model_util")
        local bpid = result2.GetBPID(result)
        if not bpid or bpid <= 0 then
            return nil
        end
        local class = result2.GetClass("Emote", bpid, false, false)
        if not class then
            return nil
        end
        local result3 = class()
        if slua.isValid(result3) then
            return result3
        else
            return nil
        end
    end

    local result18 = require("class")
    local result19 = result18(require("GameLua.GameCore.Framework.CharacterBase"), nil, tbl)
    return require("combine_class").DeclareFeature(result19,
        {
            { SkyTransition = "GameLua.Mod.BaseMod.Gameplay.Feature.SkyControl.PlayerCharacterSkyTransitionFeature" },
            { CarryDeadBoxFeature = "GameLua.Mod.Library.GamePlay.Feature.CarryDeadBoxFeature" },
            { SpecialSuitFeature = "GameLua.Mod.Library.GamePlay.Feature.SpecialSuitFeature" },
            { TeleportPawnFeature = "GameLua.Mod.Library.GamePlay.Feature.TeleportPawnFeature" },
            { LifterControl = "GameLua.Mod.BaseMod.Gameplay.Feature.Player.CharacterLifterControlFeature" },
            { FinalKillEffect = "GameLua.Mod.BaseMod.Gameplay.Feature.Player.PlayerCharacterFinalKillEffectFeature" },
            { CampFeature = "GameLua.Mod.BaseMod.GamePlay.Feature.Camp.PlayerCharacterCampFeature" },
            { BuildAircraftVehicleFeature = "GameLua.Mod.BaseMod.GamePlay.Feature.PlayerCharacterBuildVehicleFeature" },
            { UnifiedBuildVehicleFeature = "GameLua.Mod.BaseMod.GamePlay.Feature.UnifiedBuildVehicleFeature" },
            { CommonBornlandTransformFeature = "GameLua.Mod.BaseMod.GamePlay.Feature.HeroPropFeature.CommonBornlandTransformFeature" },
            { ParachuteFormation = "GameLua.Mod.BaseMod.GamePlay.Feature.ParachuteFormationFeature" },
            { ParachuteSprint = "GameLua.Mod.BaseMod.GamePlay.Feature.Parachute.ParachuteSprintFeature" },
            { GeneralShowSpotFeature = "GameLua.Mod.BRMod.Gameplay.Feature.PlayerCharacterGeneralShowSpotFeature" },
            { FPPAnimMonitor = "GameLua.Mod.BaseMod.GamePlay.Feature.Player.FPPAnimMonitorFeature" },
        },
    "BRPlayerCharacterBase")
end)()
local LunarAllBoneRuntime = {
    Version = "Lunar.AllBoneDataMap.Research.2",
    Enabled = true,
    Stopped = false,
    Pending = false,
    Interval = 1.0,
    Budget = 4,
    MaxBones = 256,
    Records = {},
    Retired = {},
    Queue = {},
    Cursor = 1,
    RetireCursor = 1,
    BoneCache = setmetatable({}, { __mode = "k" }),
    Unsupported = {},
    Stats = {
        Pumps = 0,
        Scans = 0,
        Discovered = 0,
        Changed = 0,
        Rebuilds = 0,
        Restored = 0,
        Conflicts = 0,
        Errors = 0,
        Complete = 0,
        BoneReads = 0,
        DestroyedRecords = 0,
    },
}

local function fn5(a, b)
    if a == nil then
        return nil
    end
    local ok, result = pcall(function()
        return a[b]
    end)
    if ok then
        return result
    end
end

local function fn6(a, b, ...)
    local result = fn5(a, b)
    if type(result) ~= "function" then
        return false, nil
    end
    local ok, result2, result3 = pcall(result, a, ...)
    if not ok or result2 ~= false then
        return ok, result2, result3
    else
        return false, "native method returned false"
    end
end

local function fn7(a)
    local value = slua and slua.isValid
    if a == nil or type(value) ~= "function" then
        return false
    end
    local ok, result = pcall(value, a)
    return ok and result == true
end

local function fn8(LastUnsupported)
    LunarAllBoneRuntime.Unsupported[LastUnsupported] = (LunarAllBoneRuntime.Unsupported[LastUnsupported] or 0)
        + 1
    LunarAllBoneRuntime.LastUnsupported = LastUnsupported
end

local function fn9(a, b)
    LunarAllBoneRuntime.Stats.Errors = LunarAllBoneRuntime.Stats.Errors + 1
    LunarAllBoneRuntime.LastError = a .. ": " .. tostring(b)
end

local result2 = rawget(_G, "LunarAllBoneRuntime")
if result2 then
    local result3 = fn5(result2, "Cleanup")
    if type(result3) == "function" then
        local ok, result4 = pcall(result3)
        if not ok or result4 == false then
            LunarAllBoneRuntime.Enabled = false
            fn9("prior map cleanup", result4)
        end
    else
        LunarAllBoneRuntime.Enabled = false
        fn8("prior map cleanup missing")
    end
end
local result3 = rawget(_G, "LunarHeadshotRuntime")
if result3 then
    local result4 = fn5(result3, "Cleanup")
    if type(result4) == "function" then
        local ok, result5 = pcall(result4)
        if not ok or result5 == false then
            LunarAllBoneRuntime.Enabled = false
            fn9("prior geometry cleanup", result5)
        end
    else
        LunarAllBoneRuntime.Enabled = false
        fn8("prior geometry cleanup missing")
    end
end
local ok, result4 = pcall(require, "GameLua.GameCore.Data.GameplayData")
if not ok then
    LunarAllBoneRuntime.Enabled = false
    fn9("GameplayData", result4)
end
local value, value2 = nil

local function fn10()
    if value ~= nil then
        return true
    end
    if value2 == nil then
        local ok, result = pcall(import, "EAvatarDamagePosition")
        if ok then
            value2 = result
        end
    end
    local result = fn5(value2, "BigHead")
    if type(result) ~= "number" or result ~= result then
        fn8("BigHead enum unavailable")
        return false
    end
    value = result
    LunarAllBoneRuntime.Head = value
    return true
end

fn10()
local ok2, result5 = pcall(require, "common.time_ticker")
if not ok2 then
    result5 = nil
end

local function fn11()
    local value = slua and slua.getWorld
    if type(value) ~= "function" then
        return
    end
    local ok, result = pcall(value)
    if ok then
        return result
    end
end

local function fn12()
    local result = fn5(result4, "GetPlayerCharacter")
    if type(result) ~= "function" then
        return
    end
    local ok, result2 = pcall(result)
    if not ok or not fn7(result2) then
        return
    else
        return result2
    end
end

local function fn13(a, b)
    if not fn7(a) or a == b then
        return false
    end
    local result = fn5(a, "TeamID")
    local result2 = fn5(b, "TeamID")
    return result ~= nil and result2 ~= nil and result ~= result2
end

local function fn14(a)
    local result, result2 = fn6(a, "GetKeys")
    if not result or result2 == nil then
        local tbl = {}
        local num = 0
        local ok, result3 = pcall(function()
            for k, v in pairs(a) do
                num = num + 1
                if 4096 < num or type(k) ~= "string" or k == "" or type(v) ~= "number" or v ~= v then
                    error("native map iteration unavailable")
                end
                tbl[k] = { Value = v }
            end
        end)
        if ok then
            return tbl
        else
            return nil, result3
        end
    end
    local result3, result4 = fn6(result2, "Num")
    if not result3 or type(result4) ~= "number" or result4 < 0 or 4096 < result4 or result4 % 1 ~= 0 then
        return nil, "map key count unavailable"
    end
    local tbl = {}
    for i = 0, result4 - 1 do
        local result5, result6 = fn6(result2, "Get", i)
        if not result5 or type(result6) ~= "string" or result6 == "" then
            return nil, "map key unreadable"
        end
        local result7, Value = fn6(a, "Get", result6)
        if not result7 then
            return nil, "map value unreadable"
        end
        tbl[result6] = { Value = Value }
    end
    return tbl
end

local function fn15(a, Asset)
    local BoneCache = LunarAllBoneRuntime.BoneCache[a]
    if BoneCache and BoneCache.Asset == Asset then
        return BoneCache.Names
    end
    local result, result2 = fn6(a, "GetNumBones")
    if not result or type(result2) ~= "number" or result2 % 1 ~= 0 or result2 < 1 then
        return nil, "skeleton bone count unavailable"
    end
    if LunarAllBoneRuntime.MaxBones < result2 then
        return nil, "skeleton exceeds bone cap"
    end
    local Names = {}
    local tbl = {}
    for i = 0, result2 - 1 do
        local result3, result4 = fn6(a, "GetBoneName", i)
        LunarAllBoneRuntime.Stats.BoneReads = LunarAllBoneRuntime.Stats.BoneReads + 1
        if not result3
                or type(result4) ~= "string"
                or result4 == ""
                or result4 == "None"
                or tbl[result4] then
            return nil, "complete skeleton names unavailable"
        end
        Names[#Names + 1] = result4
        tbl[result4] = true
    end
    LunarAllBoneRuntime.BoneCache[a] = { Asset = Asset, Names = Names }
    LunarAllBoneRuntime.Stats.Discovered = LunarAllBoneRuntime.Stats.Discovered + #Names
    return Names
end

local function fn16(a)
    local result, result2 = fn6(a, "GetCharacterPoseType")
    if not result or result2 == nil then
        return
    else
        return result2
    end
end

local function fn17(a)
    if not fn7(a.Actor)
            or not fn7(a.Component)
            or fn5(a.Actor, "NewHitBodyPosMap") ~= a.Map
            or fn5(a.Actor, "PartHitComponent") ~= a.Component then
        return true
    end
    local Pose = fn16(a.Actor)
    if Pose == nil then
        return false, "pose unavailable"
    end
    local result, result2 = fn6(a.Component, "InitBodyBoneMap", Pose)
    if result then
        a.Pose = Pose
        LunarAllBoneRuntime.Stats.Rebuilds = LunarAllBoneRuntime.Stats.Rebuilds + 1
        return true
    end
    return false, result2 or "InitBodyBoneMap unavailable"
end

local function fn18(a)
    if fn7(a.Actor) then
        local result, result2 = fn14(a.Map)
        if not result then
            return false, result2
        end
        local ok = true
        for k, v in pairs(a.Entries) do
            if v.Owned then
                local item = result[k]
                if not item or item.Value ~= value then
                    v.Owned = false
                    LunarAllBoneRuntime.Stats.Conflicts = LunarAllBoneRuntime.Stats.Conflicts + 1
                else
                    local result3, result4
                    if v.Present then
                        result4, result3 = fn6(a.Map, "Add", k, v.Value)
                    else
                        result4, result3 = fn6(a.Map, "Remove", k)
                    end
                    if result4 then
                        v.Owned = false
                        LunarAllBoneRuntime.Stats.Restored = LunarAllBoneRuntime.Stats.Restored + 1
                    else
                        ok = false
                        result2 = result3 or "restore unavailable"
                    end
                end
            end
        end
        if not ok then
            return false, result2
        end
        local result3, result4 = fn17(a)
        if result3 then
            return true
        else
            return false, result4
        end
    end
    for k, v in pairs(a.Entries) do
        v.Owned = false
    end
    LunarAllBoneRuntime.Stats.DestroyedRecords = LunarAllBoneRuntime.Stats.DestroyedRecords + 1
    return true
end

local function fn19(a)
    local Record = LunarAllBoneRuntime.Records[a]
    if Record then
        LunarAllBoneRuntime.Records[a] = nil
        Record.Retired = true
        LunarAllBoneRuntime.Retired[#LunarAllBoneRuntime.Retired + 1] = Record
    end
end

local function fn20()
    for item in pairs(LunarAllBoneRuntime.Records) do
        fn19(item)
    end
    LunarAllBoneRuntime.Queue = {}
    LunarAllBoneRuntime.Cursor = 1
    LunarAllBoneRuntime.BoneCache = setmetatable({}, { __mode = "k" })
end

local function fn21(a)
    for k, v in ipairs(LunarAllBoneRuntime.Retired) do
        if v.Actor == a then
            return true
        end
    end
    return false
end

local function fn22(a, b)
    if not fn13(a, b) then
        return false
    end
    local result = fn5(a, "Mesh")
    local result2 = fn5(a, "PartHitComponent")
    local result3 = fn5(a, "NewHitBodyPosMap")
    if not fn7(result) or not fn7(result2) or result3 == nil then
        return false, "mesh, skeleton or hit component unavailable"
    end
    local result4 = fn5(result, "SkeletalMesh")
    if not fn7(result4) then
        return false, "mesh, skeleton or hit component unavailable"
    end
    if type(fn5(result3, "Add")) ~= "function"
            or type(fn5(result3, "Remove")) ~= "function"
            or type(fn5(result2, "InitBodyBoneMap")) ~= "function" then
        return false, "native mapping API unavailable"
    else
        return true, result, result4, result2, result3
    end
end

local function fn23(Actor, b)
    local result, Mesh, Asset, Component, Map = fn22(Actor, b)
    if result then
        local Record = LunarAllBoneRuntime.Records[Actor]
        local Pose = fn16(Actor)
        if Pose == nil then
            fn8("pose unavailable")
            return
        end
        if not Record or not Record.Complete then
            if not Record then
                local Names, result2 = fn15(Mesh, Asset)
                if not Names then
                    fn8(result2)
                    return
                end
                local result3, result4 = fn14(Map)
                if not result3 then
                    fn8(result4)
                    return
                end
                Record = {
                    Actor = Actor,
                    Mesh = Mesh,
                    Asset = Asset,
                    Component = Component,
                    Map = Map,
                    Pose = Pose,
                    Entries = {},
                    Names = Names,
                    Complete = false,
                }
                for k, v in ipairs(Names) do
                    local item = result3[v]
                    local Entries = Record.Entries
                    local tbl = { Present = item ~= nil }
                    tbl.Value = item and item.Value
                    tbl.Attempted = false
                    tbl.Owned = false
                    tbl.External = false
                    Entries[v] = tbl
                end
                LunarAllBoneRuntime.Records[Actor] = Record
            end
            local result2, result3 = fn14(Map)
            if not result2 then
                fn9("mapping snapshot", result3)
                return
            end
            for k, v in ipairs(Record.Names) do
                local Entry = Record.Entries[v]
                if not Entry.External then
                    if not Entry.Present or Entry.Value ~= value then
                        local item = result2[v]
                        if Entry.Attempted then
                            local ok
                            if (item ~= nil) == Entry.Present then
                                ok = not item or item.Value == Entry.Value
                            else
                                ok = false
                            end
                            if not Entry.Failed or not ok then
                                if not item or item.Value ~= value then
                                    Entry.External = true
                                    Entry.Owned = false
                                    LunarAllBoneRuntime.Stats.Conflicts = LunarAllBoneRuntime.Stats.Conflicts
                                        + 1
                                end
                            else
                                Entry.Attempted = false
                                Entry.Owned = false
                            end
                        end
                        local result4, result5
                        if Entry.Attempted or Entry.External then
                            if not Entry.Attempted and not Entry.External then
                                Entry.Attempted = true
                                Entry.Owned = true
                                result4, result5 = fn6(Map, "Add", v, value)
                                if not result4 then
                                    Entry.Failed = true
                                    fn9("map Add", result5)
                                    return
                                end
                                Entry.Failed = false
                                LunarAllBoneRuntime.Stats.Changed = LunarAllBoneRuntime.Stats.Changed + 1
                            end
                        elseif (item ~= nil) == Entry.Present then
                            if not item or item.Value == Entry.Value then
                                if not Entry.Attempted and not Entry.External then
                                    Entry.Attempted = true
                                    Entry.Owned = true
                                    result4, result5 = fn6(Map, "Add", v, value)
                                    if not result4 then
                                        Entry.Failed = true
                                        fn9("map Add", result5)
                                        return
                                    end
                                    Entry.Failed = false
                                    LunarAllBoneRuntime.Stats.Changed = LunarAllBoneRuntime.Stats.Changed + 1
                                end
                            else
                                Entry.External = true
                                LunarAllBoneRuntime.Stats.Conflicts = LunarAllBoneRuntime.Stats.Conflicts + 1
                            end
                        else
                            Entry.External = true
                            LunarAllBoneRuntime.Stats.Conflicts = LunarAllBoneRuntime.Stats.Conflicts + 1
                        end
                    end
                end
            end
            local result4, result5 = fn17(Record)
            if result4 then
                Record.Complete = true
                LunarAllBoneRuntime.Stats.Complete = LunarAllBoneRuntime.Stats.Complete + 1
                return
            end
            fn9("mapping rebuild", result5)
            return
        end
        if Record.Pose == Pose then
            return
        end
        local result2, result3 = fn17(Record)
        if not result2 then
            fn9("pose rebuild", result3)
        end
        return
    end
    if Mesh then
        fn8(Mesh)
    end
end

local function fn24()
    LunarAllBoneRuntime.Stats.Scans = LunarAllBoneRuntime.Stats.Scans + 1
    local result = fn5(result4, "GetAllPlayerCharacters")
    if type(result) == "function" then
        local ok, result2 = pcall(result)
        if ok and result2 ~= nil then
            return result2
        end
    end
    local result2, result3 = fn6(Game, "GetAllPlayerPawns")
    if result2 then
        return result3
    end
end

local function fn25(a)
    local result = fn24()
    if result == nil then
        fn8("pawn registry unavailable")
        return
    end
    local tbl = {}
    local list = {}
    local ok, result2 = pcall(function()
        for k, v in pairs(result) do
            if fn13(v, a) and not tbl[v] then
                tbl[v] = true
                list[#list + 1] = v
            end
        end
    end)
    if not ok then
        fn9("pawn registry iteration", result2)
        return
    end
    local Queue = {}
    local length = #LunarAllBoneRuntime.Queue
    for i = 0, length - 1 do
        local Queue2 = LunarAllBoneRuntime.Queue[(LunarAllBoneRuntime.Cursor + i - 1) % length + 1]
        if tbl[Queue2] then
            Queue[#Queue + 1] = Queue2
            tbl[Queue2] = nil
        end
    end
    for k, v in ipairs(list) do
        if tbl[v] then
            Queue[#Queue + 1] = v
            tbl[v] = nil
        end
    end
    LunarAllBoneRuntime.Queue = Queue
    LunarAllBoneRuntime.Cursor = 1
end

local function fn26(a)
    local num = 0
    local min = math.min(a, #LunarAllBoneRuntime.Retired)
    while not (not (num < min) or not (0 < #LunarAllBoneRuntime.Retired)) do
        if LunarAllBoneRuntime.RetireCursor > #LunarAllBoneRuntime.Retired then
            LunarAllBoneRuntime.RetireCursor = 1
        end
        local Retired = LunarAllBoneRuntime.Retired[LunarAllBoneRuntime.RetireCursor]
        local result, result2 = fn18(Retired)
        num = num + 1
        if result then
            table.remove(LunarAllBoneRuntime.Retired, LunarAllBoneRuntime.RetireCursor)
        else
            fn9("restore", result2)
            LunarAllBoneRuntime.RetireCursor = LunarAllBoneRuntime.RetireCursor + 1
        end
    end
    return num
end

function LunarAllBoneRuntime.Pump()
    if LunarAllBoneRuntime.Stopped or not LunarAllBoneRuntime.Enabled then
        return
    end
    LunarAllBoneRuntime.Stats.Pumps = LunarAllBoneRuntime.Stats.Pumps + 1
    if not fn10() then
        LunarAllBoneRuntime.Active = false
        return
    end
    local Player = fn12()
    local World = fn11()
    if Player ~= LunarAllBoneRuntime.Player or World ~= LunarAllBoneRuntime.World then
        fn20()
        LunarAllBoneRuntime.Player = Player
        LunarAllBoneRuntime.World = World
    end
    if not Player then
        fn20()
        fn26(LunarAllBoneRuntime.Budget)
        LunarAllBoneRuntime.Active = false
        return
    end
    LunarAllBoneRuntime.Active = true
    for k, v in pairs(LunarAllBoneRuntime.Records) do
        if not fn13(k, Player)
                or not fn7(v.Mesh)
                or not fn7(v.Asset)
                or not fn7(v.Component)
                or fn5(k, "Mesh") ~= v.Mesh
                or fn5(v.Mesh, "SkeletalMesh") ~= v.Asset
                or fn5(k, "PartHitComponent") ~= v.Component
                or fn5(k, "NewHitBodyPosMap") ~= v.Map then
            fn19(k)
        end
    end
    fn25(Player)
    local num = fn26(math.min(2, LunarAllBoneRuntime.Budget))
    local length = #LunarAllBoneRuntime.Queue
    local num2 = 0
    while not (not (0 < length) or not (num2 < length) or not (num < LunarAllBoneRuntime.Budget)) do
        if length < LunarAllBoneRuntime.Cursor then
            LunarAllBoneRuntime.Cursor = 1
        end
        local Queue = LunarAllBoneRuntime.Queue[LunarAllBoneRuntime.Cursor]
        LunarAllBoneRuntime.Cursor = LunarAllBoneRuntime.Cursor + 1
        num2 = num2 + 1
        local Record = LunarAllBoneRuntime.Records[Queue]
        local value = Record and fn16(Queue)
        if not fn21(Queue) then
            if not Record or not Record.Complete or Record.Pose ~= value then
                num = num + 1
                fn23(Queue, Player)
            end
        end
    end
    if num < LunarAllBoneRuntime.Budget then
        fn26(LunarAllBoneRuntime.Budget - num)
    end
end

function LunarAllBoneRuntime.Schedule(a)
    if LunarAllBoneRuntime.Stopped or not LunarAllBoneRuntime.Enabled or LunarAllBoneRuntime.Pending then
        return
    end
    local result = fn5(result5, "AddTimerOnce")
    if type(result) ~= "function" then
        fn8("scheduler unavailable")
        return
    end
    LunarAllBoneRuntime.Pending = true
    local ok, result2 = pcall(result, a or LunarAllBoneRuntime.Interval,
        function()
            if LunarAllBoneRuntime.Stopped or rawget(_G, "LunarAllBoneRuntime") ~= LunarAllBoneRuntime then
                return
            end
            LunarAllBoneRuntime.Pending = false
            local ok, result = pcall(LunarAllBoneRuntime.Pump)
            if not ok then
                fn9("pump", result)
            end
            LunarAllBoneRuntime.Schedule(LunarAllBoneRuntime.Interval)
    end)
    if not ok then
        LunarAllBoneRuntime.Pending = false
        fn9("scheduler", result2)
    end
end

function LunarAllBoneRuntime.Cleanup()
    LunarAllBoneRuntime.Stopped = true
    LunarAllBoneRuntime.Active = false
    fn20()
    fn26(#LunarAllBoneRuntime.Retired)
    return #LunarAllBoneRuntime.Retired == 0
end

_G.LunarAllBoneRuntime = LunarAllBoneRuntime

function _G.MasterAllBoneHeadshotStatus()
    local tbl = {
        version = LunarAllBoneRuntime.Version,
        experimental = true,
        enabled = LunarAllBoneRuntime.Enabled,
        active = LunarAllBoneRuntime.Active == true,
        stopped = LunarAllBoneRuntime.Stopped,
        pending = LunarAllBoneRuntime.Pending,
        enum_ready = LunarAllBoneRuntime.Head ~= nil,
        server_damage_verified = false,
        pending_restore = #LunarAllBoneRuntime.Retired,
        last_error = LunarAllBoneRuntime.LastError,
        last_unsupported = LunarAllBoneRuntime.LastUnsupported,
        actors = 0,
        unsupported = {},
    }
    for item in pairs(LunarAllBoneRuntime.Records) do
        tbl.actors = tbl.actors + 1
    end
    for k, v in pairs(LunarAllBoneRuntime.Stats) do
        tbl[k] = v
    end
    for k, v in pairs(LunarAllBoneRuntime.Unsupported) do
        tbl.unsupported[k] = v
    end
    return tbl
end

if Client ~= false then
    LunarAllBoneRuntime.Schedule(LunarAllBoneRuntime.Interval)
end
return result
