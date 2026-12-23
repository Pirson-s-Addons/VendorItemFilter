local ADDON_NAME, addonTable = ...

-- ==========================================
-- РУССКИЙ (ruRU)
-- ==========================================
local locale = GetLocale()
if locale ~= "ruRU" then return end
local L = addonTable.L

L["ALL"] = "Все"
L["Usable"] = "Только то, что я могу использовать"
L["Armors"] = "Броня"
L["Weapons"] = "Оружие"
L["Types"] = "Типы"
L["Jewelry"] = "Украшения"
L["Other"] = "Другое"
L["Cloth"] = "Ткань"
L["Leather"] = "Кожа"
L["Mail"] = "Кольчуга"
L["Plate"] = "Латы"
L["Head"] = "Голова"
L["Shoulder"] = "Плечи"
L["Chest"] = "Грудь"
L["Waist"] = "Пояс"
L["Legs"] = "Ноги"
L["Feet"] = "Ступни"
L["Wrist"] = "Запястья"
L["Hands"] = "Кисти рук"
L["Amulets"] = "Шея"
L["Rings"] = "Кольца"
L["Trinkets"] = "Аксессуары"
L["Relic"] = "Реликвии"
L["Cloaks"] = "Плащи"
L["OffHand"] = "Левая рука"
L["Shirt"] = "Рубашки"
L["Tabard"] = "Табарды"
L["OneHanded"] = "Одноручное"
L["TwoHanded"] = "Двуручное"
L["Ranged"] = "Дальний бой"
L["OtherWeapons"] = "Другое"
L["MainHand"] = "Правая рука"
L["FistWeapons"] = "Кистевое оружие"
L["Shield"] = "Щиты"
L["FishingPoles"] = "Удочки"
