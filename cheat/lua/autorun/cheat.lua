AddCSLuaFile()

if CLIENT then
    CreateConVar("cl_weapon_master_active",   "0",  {FCVAR_ARCHIVED, FCVAR_USERINFO})
    CreateConVar("cl_weapon_aimbot_toggle",   "0",  {FCVAR_ARCHIVED, FCVAR_USERINFO})
    CreateConVar("cl_weapon_triggerbot",      "0",  {FCVAR_ARCHIVED, FCVAR_USERINFO})
    CreateConVar("cl_weapon_infinite_ammo",   "0",  {FCVAR_ARCHIVED, FCVAR_USERINFO})
    CreateConVar("cl_weapon_wallbang",        "0",  {FCVAR_ARCHIVED, FCVAR_USERINFO})
    CreateConVar("cl_weapon_norecoil",        "0",  {FCVAR_ARCHIVED, FCVAR_USERINFO})
    CreateConVar("cl_weapon_rapidfire",       "0",  {FCVAR_ARCHIVED, FCVAR_USERINFO})
    CreateConVar("cl_weapon_wallhack",        "0",  {FCVAR_ARCHIVED, FCVAR_USERINFO})
    CreateConVar("cl_weapon_esp_3dbox",       "0",  {FCVAR_ARCHIVED, FCVAR_USERINFO})
    CreateConVar("cl_weapon_esp_rainbow",     "0",  {FCVAR_ARCHIVED, FCVAR_USERINFO})
    CreateConVar("cl_weapon_skeletons",        "0",  {FCVAR_ARCHIVED, FCVAR_USERINFO})
    CreateConVar("cl_weapon_tracers",         "0",  {FCVAR_ARCHIVED, FCVAR_USERINFO})
    CreateConVar("cl_weapon_show_fov",        "0",  {FCVAR_ARCHIVED, FCVAR_USERINFO})
    CreateConVar("cl_weapon_fov_rainbow",     "0",  {FCVAR_ARCHIVED, FCVAR_USERINFO})

    CreateConVar("cl_weapon_target_players",  "1",  {FCVAR_ARCHIVED, FCVAR_USERINFO})
    CreateConVar("cl_weapon_target_npcs",     "1",  {FCVAR_ARCHIVED, FCVAR_USERINFO})
    CreateConVar("cl_weapon_wallbang_chance", "100", {FCVAR_ARCHIVED, FCVAR_USERINFO}) 
    CreateConVar("cl_weapon_aimbot_mode",     "0",  {FCVAR_ARCHIVED, FCVAR_USERINFO})
    CreateConVar("cl_weapon_aimbot_speed",    "15", {FCVAR_ARCHIVED, FCVAR_USERINFO})
    CreateConVar("cl_weapon_aim_thru_walls",  "1",  {FCVAR_ARCHIVED, FCVAR_USERINFO})
    CreateConVar("cl_weapon_fov",             "10", {FCVAR_ARCHIVED, FCVAR_USERINFO})

    CreateConVar("cl_bhop",            "0",  {FCVAR_ARCHIVED, FCVAR_USERINFO})

    CreateConVar("cl_weapon_esp_r",           "255", {FCVAR_ARCHIVED, FCVAR_USERINFO})
    CreateConVar("cl_weapon_esp_g",           "0",   {FCVAR_ARCHIVED, FCVAR_USERINFO})
    CreateConVar("cl_weapon_esp_b",           "0",   {FCVAR_ARCHIVED, FCVAR_USERINFO})

    CreateConVar("cl_weapon_esp_width",       "40",  {FCVAR_ARCHIVED, FCVAR_USERINFO})
    CreateConVar("cl_weapon_tracer_pos",      "0",   {FCVAR_ARCHIVED, FCVAR_USERINFO})
    
    hook.Add("InitPostEntity", "cheat_welcome_hint", function()
        timer.Simple(5, function()
            chat.AddText(Color(255, 60, 60), "[Cheat] ", Color(255, 255, 255), "Мод успешно загружен! Чтобы открыть меню, напишите в консоли ", Color(0, 255, 100), "cheat")
            chat.AddText(Color(255, 60, 60), "[Cheat] ", Color(255, 255, 255), "Чтобы забиндить меню на кнопку (например, INSERT), пропишите в консоли: ", Color(0, 255, 255), 'bind ins "cheat"')
        end)
    end)
end

local function cv_bool(name)
    local c = GetConVar(name)
    return c and c:GetBool() or false
end
local function cv_int(name, def)
    local c = GetConVar(name)
    return c and c:GetInt() or (def or 0)
end
local function cv_float(name, def)
    local c = GetConVar(name)
    return c and c:GetFloat() or (def or 0)
end

local function get_esp_color()
    if cv_bool("cl_weapon_esp_rainbow") then
        return HSVToColor((CurTime() * 50) % 360, 1, 1)
    end
    return Color(cv_int("cl_weapon_esp_r", 255), cv_int("cl_weapon_esp_g", 0), cv_int("cl_weapon_esp_b", 0), 220)
end

local function get_head_pos(ent)
    local bone_id = ent:LookupBone("ValveBiped.Bip01_Head1")
    if bone_id then
        local pos = ent:GetBonePosition(bone_id)
        if pos then return pos + Vector(0, 0, 3) end
    end
    return ent:WorldSpaceCenter()
end

if SERVER then
    util.AddNetworkString("weapon_sync_settings")
    wm_player_cfg = wm_player_cfg or {}

    net.Receive("weapon_sync_settings", function(_, ply)
        wm_player_cfg[ply] = { 
            master_active   = net.ReadBool(),
            aimbot_toggle   = net.ReadBool(),
            aimbot_mode     = net.ReadUInt(4),
            aimbot_speed    = net.ReadFloat(),
            fov             = net.ReadFloat(),
            aim_thru_walls  = net.ReadBool(),
            target_players  = net.ReadBool(),
            target_npcs     = net.ReadBool(),
            norecoil        = net.ReadBool(),
            rapidfire       = net.ReadBool(),
            infinite_ammo   = net.ReadBool(),
            wallbang        = net.ReadBool(),
            wallbang_chance = net.ReadUInt(7),
            triggerbot      = net.ReadBool(),
            bhop            = net.ReadBool(),
        }
    end)
    hook.Add("PlayerDisconnected", "weapon_cleanup", function(ply) wm_player_cfg[ply] = nil end)
end

local function get_cfg(ply)
    if game.SinglePlayer() or (SERVER and ply == player.GetAll()[1] and listen ~= false) then
        return {
            master_active   = cv_bool("cl_weapon_master_active"),
            aimbot_toggle   = cv_bool("cl_weapon_aimbot_toggle"),
            aimbot_mode     = cv_int("cl_weapon_aimbot_mode"),
            aimbot_speed    = cv_float("cl_weapon_aimbot_speed", 15),
            fov             = cv_float("cl_weapon_fov", 10),
            aim_thru_walls  = cv_bool("cl_weapon_aim_thru_walls"),
            target_players  = cv_bool("cl_weapon_target_players"),
            target_npcs     = cv_bool("cl_weapon_target_npcs"),
            norecoil        = cv_bool("cl_weapon_norecoil"),
            rapidfire       = cv_bool("cl_weapon_rapidfire"),
            infinite_ammo   = cv_bool("cl_weapon_infinite_ammo"),
            wallbang        = cv_bool("cl_weapon_wallbang"),
            wallbang_chance = cv_int("cl_weapon_wallbang_chance", 100),
            triggerbot      = cv_bool("cl_weapon_triggerbot"),
            bhop            = cv_bool("cl_bhop"),
        }
    end
    return wm_player_cfg and wm_player_cfg[ply] or { master_active = false }
end

local function get_aim_target(ply, cfg)
    if not cfg.aimbot_toggle then return nil, false, nil end
    local target_pos, target_ent = nil, nil
    local is_target_vis = false
    local closest_delta = cfg.fov
    local shoot_pos     = ply:GetShootPos()
    local aim_vec       = ply:GetAimVector()

    for _, ent in ipairs(ents.GetAll()) do
        if not IsValid(ent) or ent == ply or ent:Health() <= 0 or ent:GetNoDraw() then continue end
        if not (ent:IsPlayer() or ent:IsNPC()) then continue end
        if not ((ent:IsPlayer() and cfg.target_players) or (ent:IsNPC() and cfg.target_npcs)) then continue end

        local check_pos = get_head_pos(ent)
        local dot       = aim_vec:Dot((check_pos - shoot_pos):GetNormalized())
        local angle     = math.deg(math.acos(math.Clamp(dot, -1, 1)))

        if angle <= cfg.fov and angle < closest_delta then
            local tr     = util.TraceLine({ start = shoot_pos, endpos = check_pos, filter = ply, mask = MASK_SHOT })
            local is_vis = tr.Entity == ent or not tr.Hit
            if is_vis or cfg.aim_thru_walls then
                target_pos      = check_pos
                target_ent      = ent
                closest_delta   = angle
                is_target_vis   = is_vis
            end
        end
    end
    return target_pos, is_target_vis, target_ent
end

if CLIENT then
    local cvar_list = {
        { name = "cl_weapon_master_active",   type = "bool" }, { name = "cl_weapon_aimbot_toggle",   type = "bool" },
        { name = "cl_weapon_aimbot_mode",      type = "int"  }, { name = "cl_weapon_aimbot_speed",     type = "float"},
        { name = "cl_weapon_fov",              type = "float"}, { name = "cl_weapon_aim_thru_walls",   type = "bool" },
        { name = "cl_weapon_target_players",   type = "bool" }, { name = "cl_weapon_target_npcs",      type = "bool" },
        { name = "cl_weapon_norecoil",         type = "bool" }, { name = "cl_weapon_rapidfire",        type = "bool" },
        { name = "cl_weapon_infinite_ammo",    type = "bool" }, { name = "cl_weapon_wallbang",         type = "bool" },
        { name = "cl_weapon_wallbang_chance",  type = "int"  }, { name = "cl_weapon_triggerbot",       type = "bool" },
        { name = "cl_weapon_show_fov",         type = "bool" }, { name = "cl_weapon_wallhack",         type = "bool" },
        { name = "cl_weapon_skeletons",        type = "bool" }, { name = "cl_weapon_tracers",          type = "bool" },
        { name = "cl_weapon_esp_width",        type = "int"  }, { name = "cl_weapon_esp_3dbox",        type = "bool" },
        { name = "cl_weapon_esp_rainbow",      type = "bool" }, { name = "cl_weapon_fov_rainbow",      type = "bool" },
        { name = "cl_weapon_tracer_pos",      type = "int"  }, { name = "cl_bhop",                  type = "bool" },
    }

    local function send_settings()
        net.Start("weapon_sync_settings")
            net.WriteBool(  cv_bool("cl_weapon_master_active"))
            net.WriteBool(  cv_bool("cl_weapon_aimbot_toggle"))
            net.WriteUInt(  cv_int("cl_weapon_aimbot_mode"), 4)
            net.WriteFloat( cv_float("cl_weapon_aimbot_speed", 15))
            net.WriteFloat( cv_float("cl_weapon_fov", 10))
            net.WriteBool(  cv_bool("cl_weapon_aim_thru_walls"))
            net.WriteBool(  cv_bool("cl_weapon_target_players"))
            net.WriteBool(  cv_bool("cl_weapon_target_npcs"))
            net.WriteBool(  cv_bool("cl_weapon_norecoil"))
            net.WriteBool(  cv_bool("cl_weapon_rapidfire"))
            net.WriteBool(  cv_bool("cl_weapon_infinite_ammo"))
            net.WriteBool(  cv_bool("cl_weapon_wallbang"))
            net.WriteUInt(  cv_int("cl_weapon_wallbang_chance", 100), 7)
            net.WriteBool(  cv_bool("cl_weapon_triggerbot"))
            net.WriteBool(  cv_bool("cl_bhop"))
        net.SendToServer()
    end

    for _, entry in ipairs(cvar_list) do
        cvars.AddChangeCallback(entry.name, function() timer.Create("weapon_sync_debounce", 0.1, 1, send_settings) end, "dg_sc_" .. entry.name)
    end

    surface.CreateFont("dg_esp_small",  { font = "Tahoma", size = 11, weight = 600, antialias = true })
    surface.CreateFont("dg_esp_medium", { font = "Tahoma", size = 14, weight = 700, antialias = true })
    surface.CreateFont("dg_esp_large",  { font = "Tahoma", size = 18, weight = 800, antialias = true })

    local function draw_custom_line(x1, y1, x2, y2, col)
        surface.SetDrawColor(col.r, col.g, col.b, col.a)
        surface.DrawLine(x1, y1, x2, y2)
    end

    local skeleton_map = {
        {"ValveBiped.Bip01_Head1",      "ValveBiped.Bip01_Spine4"}, {"ValveBiped.Bip01_Spine4",     "ValveBiped.Bip01_Spine2"},
        {"ValveBiped.Bip01_Spine2",     "ValveBiped.Bip01_Spine"},  {"ValveBiped.Bip01_Spine",      "ValveBiped.Bip01_Pelvis"},
        {"ValveBiped.Bip01_Spine4",     "ValveBiped.Bip01_L_UpperArm"}, {"ValveBiped.Bip01_L_UpperArm", "ValveBiped.Bip01_L_Forearm"},
        {"ValveBiped.Bip01_L_Forearm",  "ValveBiped.Bip01_L_Hand"}, {"ValveBiped.Bip01_Spine4",     "ValveBiped.Bip01_R_UpperArm"},
        {"ValveBiped.Bip01_R_UpperArm", "ValveBiped.Bip01_R_Forearm"}, {"ValveBiped.Bip01_R_Forearm",  "ValveBiped.Bip01_R_Hand"},
        {"ValveBiped.Bip01_Pelvis",     "ValveBiped.Bip01_L_Thigh"}, {"ValveBiped.Bip01_L_Thigh",    "ValveBiped.Bip01_L_Calf"},
        {"ValveBiped.Bip01_L_Calf",     "ValveBiped.Bip01_L_Foot"}, {"ValveBiped.Bip01_Pelvis",     "ValveBiped.Bip01_R_Thigh"},
        {"ValveBiped.Bip01_R_Thigh",    "ValveBiped.Bip01_R_Calf"}, {"ValveBiped.Bip01_R_Calf",     "ValveBiped.Bip01_R_Foot"},
    }

    local function draw_skeleton(ent, col)
        if not IsValid(ent) then return end
        for _, bones in ipairs(skeleton_map) do
            local b1, b2 = ent:LookupBone(bones[1]), ent:LookupBone(bones[2])
            if b1 and b2 then
                local p1, p2 = ent:GetBonePosition(b1), ent:GetBonePosition(b2)
                if p1 and p2 then
                    local s1, s2 = p1:ToScreen(), p2:ToScreen()
                    if s1.visible and s2.visible then
                        draw_custom_line(s1.x, s1.y, s2.x, s2.y, col)
                    end
                end
            end
        end
    end

    hook.Add("PostDrawTranslucentRenderables", "weapon_3dbox_render", function()
        if not cv_bool("cl_weapon_master_active") or not cv_bool("cl_weapon_esp_3dbox") then return end
        local ply = LocalPlayer()
        local col = get_esp_color()

        render.SetColorMaterial()
        for _, ent in ipairs(ents.GetAll()) do
            if not IsValid(ent) or ent == ply or ent:Health() <= 0 or ent:GetNoDraw() then continue end
            if not (ent:IsPlayer() or ent:IsNPC()) then continue end

            local mins, maxs = ent:GetCollisionBounds()
            local pos = ent:GetPos()

            cam.Start3D()
                render.DrawWireframeBox(pos, ent:GetAngles(), mins, maxs, col, false)
            cam.End3D()
        end
    end)

    hook.Add("HUDPaint", "weapon_global_hud", function()
        if not cv_bool("cl_weapon_master_active") then return end
        local ply = LocalPlayer()
        local scr_w, scr_h = ScrW(), ScrH()

        local esp_col = get_esp_color()
        local esp_width_pct = cv_int("cl_weapon_esp_width", 40) / 100
        local t_pos_mode = cv_int("cl_weapon_tracer_pos", 0)

        local start_x, start_y = scr_w / 2, scr_h
        if t_pos_mode == 1 then start_y = scr_h / 2
        elseif t_pos_mode == 2 then start_y = 0 end

        for _, ent in ipairs(ents.GetAll()) do
            if not IsValid(ent) or ent == ply or ent:Health() <= 0 or ent:GetNoDraw() then continue end
            if not (ent:IsPlayer() or ent:IsNPC()) then continue end

            local dist = ply:GetPos():Distance(ent:GetPos())
            local current_font = "dg_esp_medium"
            if dist > 1500 then current_font = "dg_esp_small"
            elseif dist < 400 then current_font = "dg_esp_large" end

            if cv_bool("cl_weapon_tracers") then
                local sp = ent:WorldSpaceCenter():ToScreen()
                draw_custom_line(start_x, start_y, sp.x, sp.y, esp_col)
            end

            local s_head = (get_head_pos(ent) + Vector(0,0,10)):ToScreen()
            local s_feet = (ent:GetPos() + Vector(0,0,2)):ToScreen()

            if cv_bool("cl_weapon_wallhack") and s_feet.visible and s_head.visible then
                local box_h = math.abs(s_feet.y - s_head.y)
                local box_w = box_h * esp_width_pct
                local box_x = s_head.x - box_w / 2
                
                surface.SetDrawColor(esp_col.r, esp_col.g, esp_col.b, esp_col.a)
                surface.DrawOutlinedRect(box_x, s_head.y, box_w, box_h)
            end

            if (cv_bool("cl_weapon_wallhack") or cv_bool("cl_weapon_esp_3dbox")) and s_head.visible then
                local name = ent:IsPlayer() and ent:Nick() or ent:GetClass()
                draw.SimpleTextOutlined(name:lower() .. " [" .. ent:Health() .. "hp]", current_font, s_head.x, s_head.y - 16, Color(255,255,255), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 1, Color(0,0,0))
            end

            if cv_bool("cl_weapon_skeletons") then draw_skeleton(ent, esp_col) end
        end

        if cv_bool("cl_weapon_aimbot_toggle") and cv_bool("cl_weapon_show_fov") then
            local radius = math.tan(math.rad(cv_float("cl_weapon_fov"))) / math.tan(math.rad(ply:GetFOV() / 2)) * (ScrH() / 2)
            local fov_col = cv_bool("cl_weapon_fov_rainbow") and HSVToColor((CurTime() * 50) % 360, 1, 1) or Color(255, 255, 255, 120)
            
            surface.SetDrawColor(fov_col.r, fov_col.g, fov_col.b, fov_col.a)
            local steps = 40
            for i = 1, steps do
                local a1, a2 = math.rad((i - 1) * (360/steps)), math.rad(i * (360/steps))
                surface.DrawLine((scr_w/2) + math.cos(a1)*radius, (scr_h/2) + math.sin(a1)*radius, (scr_w/2) + math.cos(a2)*radius, (scr_h/2) + math.sin(a2)*radius)
            end
        end
    end)

    hook.Add("CalcView", "weapon_misc_thirdperson", function(ply, pos, angles, fov)
        if not cv_bool("cl_weapon_master_active") then return end
        
        if cv_bool("cl_weapon_norecoil") then
            local punch = ply:GetViewPunchAngles()
            angles.p, angles.y, angles.r = angles.p - punch.p, angles.y - punch.y, angles.r - punch.r
        end
    end)

    hook.Add("Think", "weapon_global_normal_aim", function()
        local ply = LocalPlayer()
        if not IsValid(ply) or not cv_bool("cl_weapon_master_active") then return end
        if not cv_bool("cl_weapon_aimbot_toggle") or cv_int("cl_weapon_aimbot_mode") ~= 1 then return end

        local cfg = get_cfg(ply)
        local target_pos = get_aim_target(ply, cfg)
        if target_pos then
            local cur_ang = ply:EyeAngles()
            local new_ang = (target_pos - ply:GetShootPos()):GetNormalized():Angle()
            ply:SetEyeAngles(LerpAngle(FrameTime() * cfg.aimbot_speed, cur_ang, new_ang))
        end
    end)

    hook.Add("CreateMove", "weapon_misc_createmove", function(cmd)
        local ply = LocalPlayer()
        if not IsValid(ply) or not cv_bool("cl_weapon_master_active") then return end
        
        if cv_bool("cl_weapon_norecoil") then ply:SetViewPunchAngles(Angle(0, 0, 0)) end

        if cv_bool("cl_weapon_triggerbot") then
            local ent = ply:GetEyeTrace().Entity
            if IsValid(ent) and ent:Health() > 0 and (ent:IsPlayer() or ent:IsNPC()) then
                cmd:AddKey(IN_ATTACK)
            end
        end

        if cv_bool("cl_bhop") and cmd:KeyDown(IN_JUMP) then
            if not ply:IsOnGround() then
                cmd:RemoveKey(IN_JUMP)
            end
        end
    end)

    -- GUI
    local MainFrame = nil

    local function OpenCheatMenu()
        if IsValid(MainFrame) then MainFrame:Close() MainFrame = nil return end

        MainFrame = vgui.Create("DFrame")
        MainFrame:SetSize(620, 480)
        MainFrame:Center()
        MainFrame:SetTitle("Krutoy cheat")
        MainFrame:MakePopup()

        MainFrame.Paint = function(self, w, h)
            draw.RoundedBox(6, 0, 0, w, h, Color(24, 24, 29, 255))
            draw.RoundedBox(0, 0, 0, w, 24, Color(16, 16, 20, 255))
        end

        local PropertySheet = vgui.Create("DPropertySheet", MainFrame)
        PropertySheet:Dock(FILL)
        PropertySheet:DockMargin(4, 4, 4, 4)
        PropertySheet.Paint = function(self, w, h) draw.RoundedBox(4, 0, 0, w, h, Color(32, 32, 38, 255)) end

        local function AddCheck(parent, label, cvar)
            local cb = vgui.Create("DCheckBoxLabel", parent)
            cb:SetText(label)
            cb:SetConVar(cvar)
            cb:SetTextColor(Color(240, 240, 240))
            cb:Dock(TOP)
            cb:DockMargin(12, 5, 12, 5)
            return cb
        end

        local function AddSlider(parent, label, cvar, min, max, dec)
            local sl = vgui.Create("DNumSlider", parent)
            sl:SetText(label)
            sl:SetMin(min)
            sl:SetMax(max)
            sl:SetDecimals(dec or 0)
            sl:SetConVar(cvar)
            sl.Label:SetTextColor(Color(240, 240, 240))
            sl:Dock(TOP)
            sl:DockMargin(12, 2, 12, 2)
            return sl
        end

        -- Вкладка 1
        local AimPanel = vgui.Create("DScrollPanel", PropertySheet)
        AddCheck(AimPanel, "Enable cheat", "cl_weapon_master_active")
        AddCheck(AimPanel, "Aimbot", "cl_weapon_aimbot_toggle")
        AddCheck(AimPanel, "Show FOV", "cl_weapon_show_fov")
        AddCheck(AimPanel, "Rainbow FOV ", "cl_weapon_fov_rainbow")
        AddCheck(AimPanel, "Наведение через стены", "cl_weapon_aim_thru_walls")
        AddSlider(AimPanel, "Режим работы аима (0-Silent | 1-Normal)", "cl_weapon_aimbot_mode", 0, 1)
        AddSlider(AimPanel, "FOV radius", "cl_weapon_fov", 1, 90)
        AddSlider(AimPanel, "Скорость доводки (Aimbot)", "cl_weapon_aimbot_speed", 1, 60)
        AddCheck(AimPanel, "Захватывать Игроков", "cl_weapon_target_players")
        AddCheck(AimPanel, "Захватывать NPC", "cl_weapon_target_npcs")

        -- Вкладка 2
        local WepPanel = vgui.Create("DScrollPanel", PropertySheet)
        AddCheck(WepPanel, "NoRecoil", "cl_weapon_norecoil")
        AddCheck(WepPanel, "RapidFire", "cl_weapon_rapidfire")
        AddCheck(WepPanel, "Triggerbot", "cl_weapon_triggerbot")
        AddCheck(WepPanel, "Infinite Ammo", "cl_weapon_infinite_ammo")
        AddCheck(WepPanel, "Wallshot", "cl_weapon_wallbang")
        AddSlider(WepPanel, "Шанс прострела стены (%)", "cl_weapon_wallbang_chance", 0, 100)

        --Вкладка 3
        local VisPanel = vgui.Create("DScrollPanel", PropertySheet)
        AddCheck(VisPanel, "RGB esp", "cl_weapon_esp_rainbow")
        AddCheck(VisPanel, "2D Box", "cl_weapon_wallhack")
        AddCheck(VisPanel, "3D Box", "cl_weapon_esp_3dbox")
        AddCheck(VisPanel, "Skeletons", "cl_weapon_skeletons")
        AddCheck(VisPanel, "Tracers", "cl_weapon_tracers")
        AddSlider(VisPanel, "Tracers", "cl_weapon_tracer_pos", 0, 2)

        local ColorsCategory = vgui.Create("DCollapsibleCategory", VisPanel)
        ColorsCategory:SetLabel("Цветовая Палитра ESP")
        ColorsCategory:Dock(TOP)
        ColorsCategory:DockMargin(12, 10, 12, 5)
        
        local ColorsList = vgui.Create("DListLayout", ColorsCategory)
        local ESPColorMixer = ColorsList:Add("DColorMixer")
        ESPColorMixer:SetTall(100)
        ESPColorMixer:SetPalette(false)
        ESPColorMixer:SetAlphaBar(false)
        ESPColorMixer:SetColor(Color(cv_int("cl_weapon_esp_r", 255), cv_int("cl_weapon_esp_g", 0), cv_int("cl_weapon_esp_b", 0)))
        function ESPColorMixer:ValueChanged(col)
            RunConsoleCommand("cl_weapon_esp_r", tostring(col.r))
            RunConsoleCommand("cl_weapon_esp_g", tostring(col.g))
            RunConsoleCommand("cl_weapon_esp_b", tostring(col.b))
        end
        ColorsCategory:SetContents(ColorsList)

        local MiscPanel = vgui.Create("DScrollPanel", PropertySheet)
        AddCheck(MiscPanel, "BunnyHop", "cl_bhop")

        PropertySheet:AddSheet("Aimbot", AimPanel, "icon16/cross.png")
        PropertySheet:AddSheet("Weapon", WepPanel, "icon16/gun.png")
        PropertySheet:AddSheet("Visuals", VisPanel, "icon16/eye.png")
        PropertySheet:AddSheet("Misc", MiscPanel, "icon16/cog.png")
    end

    concommand.Add("cheat", OpenCheatMenu)
end

if SERVER then
    hook.Add("StartCommand", "weapon_server_mechanics", function(ply, cmd)
        if not IsValid(ply) or not ply:Alive() then return end
        local cfg = get_cfg(ply)
        if not cfg.master_active then return end

        local wep = ply:GetActiveWeapon()
        if not IsValid(wep) then return end

        if cfg.infinite_ammo and wep:Clip1() >= 0 then
            local max_clip = wep:GetMaxClip1() > 0 and wep:GetMaxClip1() or 30
            if wep:Clip1() < max_clip then wep:SetClip1(max_clip) end
        end

        if cfg.rapidfire and cmd:KeyDown(IN_ATTACK) then
            if wep.GetNextPrimaryFire and wep:GetNextPrimaryFire() > CurTime() then
                wep:SetNextPrimaryFire(CurTime())
            end
        end

        if cfg.bhop and cmd:KeyDown(IN_JUMP) then
            if not ply:IsOnGround() then
                cmd:RemoveKey(IN_JUMP)
            end
        end

        
        if cfg.wallbang and cmd:KeyDown(IN_ATTACK) and (wep.GetNextPrimaryFire and wep:GetNextPrimaryFire() <= CurTime()) then
            local target_pos, is_vis, target_ent = get_aim_target(ply, cfg)
            
            
            if IsValid(target_ent) and not is_vis and math.random(1, 100) <= cfg.wallbang_chance then
                cmd:RemoveKey(IN_ATTACK) 
                
                
                local target_head = get_head_pos(target_ent)
                local fake_src = target_head - (ply:GetAimVector() * 5) 
                
                local bullet = {}
                bullet.Num = 1
                bullet.Src = fake_src
                bullet.Dir = ply:GetAimVector()
                bullet.Spread = Vector(0, 0, 0)
                bullet.Tracer = 1
                bullet.Force = 5
                bullet.Damage = wep.Primary and wep.Primary.Damage or 25
                bullet.Attacker = ply
                
                
                ply:FireBullets(bullet)
                wep:SetNextPrimaryFire(CurTime() + (wep.Primary and wep.Primary.Delay or 0.1))
            end
        end
    end)

    hook.Add("EntityFireBullets", "weapon_global_bullet_hook", function(ply, data)
        if not IsValid(ply) or not ply:IsPlayer() then return end
        local cfg = get_cfg(ply)
        if not cfg.master_active then return end

        local target_pos, is_vis, target_ent = get_aim_target(ply, cfg)
        if cfg.aimbot_toggle and cfg.aimbot_mode == 0 and target_pos and is_vis then
            data.Dir = (target_pos - data.Src):GetNormalized()
            if cfg.norecoil then data.Spread = Vector(0,0,0) end
            return true
        end
        if cfg.norecoil then data.Spread = Vector(0,0,0) return true end
    end)
end