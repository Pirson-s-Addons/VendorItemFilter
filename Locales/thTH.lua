local ADDON_NAME, addonTable = ...

-- ==========================================
-- ไทย (thTH)
-- ==========================================
local locale = GetLocale()
if locale ~= "thTH" then return end
local L = addonTable.L

L["ALL"] = "ทั้งหมด"
L["Usable"] = "เฉพาะที่ฉันใช้ได้"
L["Armors"] = "เกราะ"
L["Weapons"] = "อาวุธ"
L["Types"] = "ประเภท"
L["Jewelry"] = "เครื่องประดับ"
L["Other"] = "อื่นๆ"
L["Cloth"] = "ผ้า"
L["Leather"] = "หนัง"
L["Mail"] = "โซ่"
L["Plate"] = "แผ่นเหล็ก"
L["Head"] = "ศีรษะ"
L["Shoulder"] = "ไหล่"
L["Chest"] = "หน้าอก"
L["Waist"] = "เอว"
L["Legs"] = "ขา"
L["Feet"] = "เท้า"
L["Wrist"] = "ข้อมือ"
L["Hands"] = "มือ"
L["Amulets"] = "คอ"
L["Rings"] = "แหวน"
L["Trinkets"] = "เครื่องราง"
L["Relic"] = "วัตถุโบราณ"
L["Cloaks"] = "ผ้าคลุม"
L["OffHand"] = "มือรอง"
L["Shirt"] = "เสื้อ"
L["Tabard"] = "ทาบาร์ด"
L["OneHanded"] = "มือเดียว"
L["TwoHanded"] = "สองมือ"
L["Ranged"] = "ระยะไกล"
L["OtherWeapons"] = "อื่นๆ"
L["MainHand"] = "มือหลัก"
L["FistWeapons"] = "อาวุธกำปั้น"
L["Shield"] = "โล่"
L["FishingPoles"] = "คันเบ็ด"
