-- oink.industries
-- lua source: mw2tfa/atts/mw_base/base/att_conversion.lua
 
 


ATTACHMENT.Base = "att_base"
ATTACHMENT.Name = "Default"
ATTACHMENT.Category = "Conversions"











































local function getSlotAndIndex(cust, originalClass)
    for slot, atts in pairs(cust) do
        for index, attClass in pairs(atts) do
            if (attClass == originalClass) then
                return slot, index
            end
        end
    end

    return -1000, -1000
end

local function stripUnknownAttachments(atts)
    for i = #atts, 1, -1 do
        if (MW2TFA.Atts[atts[i]] == nil) then
            table.remove(atts, i)
        end
    end
end

local BaseClass = MW2TFA.GetAttachmentBaseClass(ATTACHMENT.Base)
function ATTACHMENT:Stats(weapon)
    BaseClass.Stats(self, weapon)

    if (self.Conversion != nil) then
        for slot, atts in pairs(self.Conversion) do
            if (slot <= SLOT_CONVERSIONS) then
                continue
            end

            if (table.IsEmpty(atts)) then
                weapon.Customization[slot] = nil
                continue
            end

            local strippedAtts = table.Copy(atts)
            stripUnknownAttachments(strippedAtts)

            weapon.Customization[slot] = strippedAtts
        end
    end

    if (self.Replacements != nil) then
        for originalClass, newClass in pairs(self.Replacements) do
            local rSlot, rIndex = getSlotAndIndex(weapon.Customization, originalClass)

            if (rSlot > SLOT_CONVERSIONS && rIndex > SLOT_CONVERSIONS && MW2TFA.Atts[newClass] != nil) then
                weapon.Customization[rSlot][rIndex] = newClass
            end
        end
    end
end
