local addonName, addonTable = ...
VendorItemFilter = {}
VendorItemFilter.currentFilter = "ALL"
local L = addonTable.L

-- Retail 11+ y Forever ya no traen los globales antiguos; MoP Classic 5.5 trae
-- las dos formas. Se usa la de C_* si existe.
local GetItemInfo = (C_Item and C_Item.GetItemInfo) or GetItemInfo
local GetItemInfoInstant = (C_Item and C_Item.GetItemInfoInstant) or GetItemInfoInstant
local IsAddOnLoaded = (C_AddOns and C_AddOns.IsAddOnLoaded) or IsAddOnLoaded

local function SaveFilter(filterKey)
    VendorItemFilterDB = VendorItemFilterDB or {}
    VendorItemFilterDB.lastFilter = filterKey
end

local function LoadFilter()
    VendorItemFilterDB = VendorItemFilterDB or {}
    return VendorItemFilterDB.lastFilter or "ALL"
end

-- CATEGORÍAS ARMADURA
-- subclass: el tipo real del objeto (classID / subclassID), igual en todos los idiomas
local CLASS_WEAPON, CLASS_ARMOR = 2, 4
VendorItemFilter.ArmorSlots = {
    Cloth   = { subclass=1, text=L.Cloth,   slots={"HEAD","SHOULDER","CHEST","WAIST","LEGS","FEET","WRIST","HANDS"} },
    Leather = { subclass=2, text=L.Leather, slots={"HEAD","SHOULDER","CHEST","WAIST","LEGS","FEET","WRIST","HANDS"} },
    Mail    = { subclass=3, text=L.Mail,    slots={"HEAD","SHOULDER","CHEST","WAIST","LEGS","FEET","WRIST","HANDS"} },
    Plate   = { subclass=4, text=L.Plate,   slots={"HEAD","SHOULDER","CHEST","WAIST","LEGS","FEET","WRIST","HANDS"} },
}

local SlotEquipLoc = {
    HEAD={"INVTYPE_HEAD"}, SHOULDER={"INVTYPE_SHOULDER"}, CHEST={"INVTYPE_CHEST","INVTYPE_ROBE"}, WAIST={"INVTYPE_WAIST"},
    LEGS={"INVTYPE_LEGS"}, FEET={"INVTYPE_FEET"}, WRIST={"INVTYPE_WRIST"}, HANDS={"INVTYPE_HAND"},
}

local ArmorSlotText = {
    HEAD=L.Head, SHOULDER=L.Shoulder, CHEST=L.Chest, WAIST=L.Waist,
    LEGS=L.Legs, FEET=L.Feet, WRIST=L.Wrist, HANDS=L.Hands,
}

VendorItemFilter.ArmorJewelry = {
    Amulet  = { text=L.Amulets,  equipLoc={"INVTYPE_NECK"} },
    Ring    = { text=L.Rings,    equipLoc={"INVTYPE_FINGER"} },
    Trinket = { text=L.Trinkets, equipLoc={"INVTYPE_TRINKET"} },
}

VendorItemFilter.ArmorOther = {
    Cloak   = { text=L.Cloaks,   equipLoc={"INVTYPE_CLOAK"} },
    Relic   = { text=L.Relic,    isHeirloom=true },
    Shield  = { text=L.Shield,   equipLoc={"INVTYPE_SHIELD"} },
    OffHand = { text=L.OffHand,  equipLoc={"INVTYPE_HOLDABLE","INVTYPE_WEAPONOFFHAND"} },
    Shirt   = { text=L.Shirt,    equipLoc={"INVTYPE_BODY"} },
    Tabard  = { text=L.Tabard,   equipLoc={"INVTYPE_TABARD"} },
}

-- CATEGORÍAS ARMAS
VendorItemFilter.WeaponCategories = {
    OneHanded = {
        text = L.OneHanded,
        subs = {
            Generic  = { text=L.OneHanded,   equipLoc={"INVTYPE_WEAPON"} },
            MainHand = { text=L.MainHand,    equipLoc={"INVTYPE_WEAPONMAINHAND"} },
            OffHand  = { text=L.OffHand,     equipLoc={"INVTYPE_WEAPONOFFHAND"} },
            Fist     = { text=L.FistWeapons, subclass=13, equipLoc={"INVTYPE_WEAPON","INVTYPE_WEAPONMAINHAND","INVTYPE_WEAPONOFFHAND"} },
            Shield   = { text=L.Shield,      equipLoc={"INVTYPE_SHIELD"} },
        }
    },
    TwoHanded = {
        text = L.TwoHanded,
        subs = {
            TwoHand = { text=L.TwoHanded, equipLoc={"INVTYPE_2HWEAPON"} },
        }
    },
    Ranged = {
        text = L.Ranged,
        subs = {
            Ranged = { text=L.Ranged, equipLoc={
                "INVTYPE_RANGED",
                "INVTYPE_RANGEDRIGHT",
                "INVTYPE_THROWN"
            }},
        }
    },
    Other = {
        text = L.OtherWeapons,
        subs = {
            Fishing = { text=L.FishingPoles, subclass=20, equipLoc={"INVTYPE_2HWEAPON"} },
        }
    }
}

-- FUNCIONES DE FILTRO
-- Lo que el vendedor pinta en rojo (clase, nivel o habilidad) no se puede usar
local function IsUsable(index)
    if C_MerchantFrame and C_MerchantFrame.GetItemInfo then
        local info = C_MerchantFrame.GetItemInfo(index)
        return not info or info.isUsable
    end
    return (select(7, GetMerchantItemInfo(index)))
end

local function IsWeapon(sub, equipLoc, classID, subclassID)
    return tContains(sub.equipLoc,equipLoc)
        and (not sub.subclass or (classID==CLASS_WEAPON and subclassID==sub.subclass))
end

local function ShouldShowItem(link, index)
    if not link then return true end
    if VendorItemFilterDB and VendorItemFilterDB.usable and not IsUsable(index) then return false end
    if VendorItemFilter.currentFilter=="ALL" then return true end
    local _, _, _, itemEquipLoc, _, classID, subclassID = GetItemInfoInstant(link)
    if not itemEquipLoc then return true end
    local f = VendorItemFilter.currentFilter

    if f:find("_") then
        local typ, slot = f:match("^(%a+)_(%a+)$")
        if typ and slot and VendorItemFilter.ArmorSlots[typ] then
            return classID==CLASS_ARMOR and subclassID==VendorItemFilter.ArmorSlots[typ].subclass
                   and tContains(SlotEquipLoc[slot:upper()] or {},itemEquipLoc)
        end
    end
    for typ,data in pairs(VendorItemFilter.ArmorSlots) do
        if f==typ then return classID==CLASS_ARMOR and subclassID==data.subclass end
    end
    for cat,v in pairs(VendorItemFilter.ArmorJewelry) do
        if f==cat then return itemEquipLoc==v.equipLoc[1] end
    end
    for cat,v in pairs(VendorItemFilter.ArmorOther) do
        if f==cat then
            if v.isHeirloom then
                -- "Reliquia" es la calidad 7 en espanol y la ranura de idolos y totems en ingles
                local _, _, quality = GetItemInfo(link)
                return quality == 7 or itemEquipLoc=="INVTYPE_RELIC"
            end
            if type(v.equipLoc)=="table" then
                return tContains(v.equipLoc,itemEquipLoc)
            else
                return itemEquipLoc==v.equipLoc
            end
        end
    end

    -- ARMAS
    for mainCat,data in pairs(VendorItemFilter.WeaponCategories) do
        if f==mainCat then
            for _,sub in pairs(data.subs) do
                if IsWeapon(sub,itemEquipLoc,classID,subclassID) then return true end
            end
            return false
        elseif data.subs and data.subs[f] then
            local sub = data.subs[f]
            if IsWeapon(sub,itemEquipLoc,classID,subclassID) then return true end
            return false
        end
    end
    return true
end

-- APLICAR FILTRO
function VendorItemFilter:ApplyFilter()
    local numItems = GetMerchantNumItems()
    for i=1,MERCHANT_ITEMS_PER_PAGE do
        local index = ((MerchantFrame.page-1)*MERCHANT_ITEMS_PER_PAGE)+i
        local itemButton=_G["MerchantItem"..i]
        if index<=numItems then
            local link = GetMerchantItemLink(index)
            if link and not ShouldShowItem(link, index) then
                itemButton:Hide()
            else
                itemButton:Show()
            end
        else
            itemButton:Hide()
        end
    end
end

-- CREAR DROPDOWN
local function CreateDropdown()
    if VendorItemFilterDropdown then return end
    local dropdown = CreateFrame("Frame", "VendorItemFilterDropdown", MerchantFrame, "UIDropDownMenuTemplate")

    if IsAddOnLoaded("ElvUI") then
        dropdown:SetPoint("BOTTOMLEFT", MerchantFrame, "BOTTOMLEFT", -19, 80)
    else
        dropdown:SetPoint("TOPLEFT", MerchantFrame, "TOPLEFT", 60, -30)
    end


    UIDropDownMenu_SetWidth(dropdown, 180)
    UIDropDownMenu_SetText(dropdown, L.ALL)
end

-- CAMBIAR FILTRO
function VendorItemFilter:SetFilter(filterKey)
    self.currentFilter = filterKey or "ALL"
    SaveFilter(self.currentFilter)  -- Guardamos el último filtro

    local displayText = L.ALL
    if filterKey and filterKey:find("_") then
        local typ, slot = filterKey:match("^(%a+)_(%a+)$")
        if typ and slot and VendorItemFilter.ArmorSlots[typ] then
            displayText = VendorItemFilter.ArmorSlots[typ].text .. " - " .. (ArmorSlotText[slot] or slot)
        end
    elseif VendorItemFilter.ArmorSlots[filterKey] then
        displayText = VendorItemFilter.ArmorSlots[filterKey].text
    elseif VendorItemFilter.ArmorJewelry[filterKey] then
        displayText = VendorItemFilter.ArmorJewelry[filterKey].text
    elseif VendorItemFilter.ArmorOther[filterKey] then
        displayText = VendorItemFilter.ArmorOther[filterKey].text
    else
        for cat,data in pairs(VendorItemFilter.WeaponCategories) do
            if filterKey == cat then
                displayText = data.text
            elseif data.subs[filterKey] then
                displayText = data.subs[filterKey].text
            end
        end
    end

    UIDropDownMenu_SetText(VendorItemFilterDropdown, displayText)
    self:ApplyFilter()
end

-- INICIAR DROPDOWN
function VendorItemFilter:InitDropdown()
    local function OnClick(selfArg) VendorItemFilter:SetFilter(selfArg.value) end

    UIDropDownMenu_Initialize(VendorItemFilterDropdown,function(selfArg,level,menuList)
        local info = UIDropDownMenu_CreateInfo()
        if level==1 then
            info.text,info.value,info.func=L.ALL,"ALL",OnClick
            UIDropDownMenu_AddButton(info,level)

            local uinfo=UIDropDownMenu_CreateInfo()
            uinfo.text,uinfo.isNotRadio,uinfo.keepShownOnClick=L.Usable,true,true
            uinfo.checked=VendorItemFilterDB.usable
            uinfo.func=function()
                VendorItemFilterDB.usable = not VendorItemFilterDB.usable
                VendorItemFilter:ApplyFilter()
            end
            UIDropDownMenu_AddButton(uinfo,level)

            info.text,info.hasArrow,info.menuList,info.notCheckable=L.Armors,true,"ARMOR",true
            UIDropDownMenu_AddButton(info,level)

            info.text,info.hasArrow,info.menuList,info.notCheckable=L.Weapons,true,"WEAPONS",true
            UIDropDownMenu_AddButton(info,level)

        elseif menuList=="ARMOR" then
            local ainfo=UIDropDownMenu_CreateInfo()
            ainfo.text=L.Types
            ainfo.hasArrow=true
            ainfo.menuList="ARMOR_TYPES"
            ainfo.notCheckable=true
            UIDropDownMenu_AddButton(ainfo,level)

            local jinfo=UIDropDownMenu_CreateInfo()
            jinfo.text=L.Jewelry
            jinfo.hasArrow=true
            jinfo.menuList="ARMOR_JEWELRY"
            jinfo.notCheckable=true
            UIDropDownMenu_AddButton(jinfo,level)

            local oinfo=UIDropDownMenu_CreateInfo()
            oinfo.text=L.Other
            oinfo.hasArrow=true
            oinfo.menuList="ARMOR_OTHER"
            oinfo.notCheckable=true
            UIDropDownMenu_AddButton(oinfo,level)

        elseif menuList=="ARMOR_TYPES" then
            for typ,data in pairs(VendorItemFilter.ArmorSlots) do
                local ainfo=UIDropDownMenu_CreateInfo()
                ainfo.text=data.text
                ainfo.hasArrow=true
                ainfo.menuList=typ
                ainfo.notCheckable=true
                ainfo.func=function(self) VendorItemFilter:SetFilter(typ) end
                UIDropDownMenu_AddButton(ainfo,level)
            end
        elseif VendorItemFilter.ArmorSlots[menuList] then
            for _,slot in ipairs(VendorItemFilter.ArmorSlots[menuList].slots) do
                local sinfo=UIDropDownMenu_CreateInfo()
                sinfo.text=ArmorSlotText[slot] or slot
                sinfo.value=menuList.."_"..slot
                sinfo.func=OnClick
                UIDropDownMenu_AddButton(sinfo,level)
            end
        elseif menuList=="ARMOR_JEWELRY" then
            for cat,v in pairs(VendorItemFilter.ArmorJewelry) do
                local jinfo=UIDropDownMenu_CreateInfo()
                jinfo.text=v.text
                jinfo.value=cat
                jinfo.func=OnClick
                UIDropDownMenu_AddButton(jinfo,level)
            end
        elseif menuList=="ARMOR_OTHER" then
            for cat,v in pairs(VendorItemFilter.ArmorOther) do
                local oinfo=UIDropDownMenu_CreateInfo()
                oinfo.text=v.text
                oinfo.value=cat
                oinfo.func=OnClick
                UIDropDownMenu_AddButton(oinfo,level)
            end
        elseif menuList=="WEAPONS" then
            for cat,data in pairs(VendorItemFilter.WeaponCategories) do
                local winfo=UIDropDownMenu_CreateInfo()
                winfo.text=data.text
                winfo.hasArrow=true
                winfo.menuList=cat
                winfo.notCheckable=true
                winfo.func=function(self) VendorItemFilter:SetFilter(cat) end
                UIDropDownMenu_AddButton(winfo,level)
            end
        elseif VendorItemFilter.WeaponCategories[menuList] then
            for sub,subdata in pairs(VendorItemFilter.WeaponCategories[menuList].subs) do
                local sinfo=UIDropDownMenu_CreateInfo()
                sinfo.text=subdata.text
                sinfo.value=sub
                sinfo.func=OnClick
                UIDropDownMenu_AddButton(sinfo,level)
            end
        end
    end)

    if IsAddOnLoaded("ElvUI") then
        UIDropDownMenu_SetWidth(VendorItemFilterDropdown,140)
    else
        UIDropDownMenu_SetWidth(VendorItemFilterDropdown,180)
    end
    
    UIDropDownMenu_SetText(VendorItemFilterDropdown,L.ALL)
end

-- EVENTOS
local f=CreateFrame("Frame")
f:RegisterEvent("MERCHANT_SHOW")
f:SetScript("OnEvent", function(self,event)
    if event=="MERCHANT_SHOW" then
        VendorItemFilterDB = VendorItemFilterDB or {}
        CreateDropdown()
        VendorItemFilter:InitDropdown()
        local lastFilter = LoadFilter()
        VendorItemFilter:SetFilter(lastFilter)
    end
end)

hooksecurefunc("MerchantFrame_Update",function() VendorItemFilter:ApplyFilter() end)
hooksecurefunc("MerchantFrame_UpdateMerchantInfo",function() VendorItemFilter:ApplyFilter() end)
