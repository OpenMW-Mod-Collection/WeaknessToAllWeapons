---@omw-context global
local I = require('openmw.interfaces')

I.Settings.registerGroup {
    key = 'SettingsWeaknessToAllWeapons',
    page = 'WeaknessToAllWeapons',
    l10n = 'WeaknessToAllWeapons',
    name = 'group_name',
    permanentStorage = true,
    settings = {
        {
            key = 'enableSpecialWeapons',
            name = 'enableSpecialWeapons_name',
            description = 'enableSpecialWeapons_desc',
            renderer = 'checkbox',
            default = false,
        },
        {
            key = 'ignoreImmunity',
            name = 'ignoreImmunity_name',
            description = 'ignoreImmunity_desc',
            renderer = 'checkbox',
            default = true,
        },
        {
            key = 'maxWeakness',
            name = 'maxWeakness_name',
            description = 'maxWeakness_desc',
            renderer = 'number',
            default = 75,
            argument = {
                min = 0,
            }
        },
    },
}
