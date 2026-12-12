---@omw-context local
local self = require('openmw.self')
local core = require('openmw.core')
local types = require('openmw.types')
local storage = require('openmw.storage')
local I = require('openmw.interfaces')

local EFFECT_TYPE = core.magic.EFFECT_TYPE
local SOURCE = I.Combat.ATTACK_SOURCE_TYPES
local settings = storage.globalSection('SettingsWeaknessToAllWeapons')
local effects
local spells

local function isNormalWeaponAttack(weaponRecord, ammoRecord)
    -- unarmed / creature attack
    if not weaponRecord and not ammoRecord then return false end

    return not (weaponRecord and (weaponRecord.isMagical or weaponRecord.isSilver))
        and not (ammoRecord and (ammoRecord.isMagical or ammoRecord.isSilver))
end

local function isSpecialWeapon(record)
    if not record then return false end

    local name = record.name:lower()
    return name:find('silver', 1, true) ~= nil
        or name:find('adamantium', 1, true) ~= nil
end

local function skipAttack(attack)
    return not attack.successful
        or (
            attack.sourceType ~= SOURCE.Melee
            and attack.sourceType ~= SOURCE.Ranged
        )
end

local function getMultiplier(weaponRecord, ammoRecord)
    if not effects then
        effects = types.Actor.activeEffects(self)
    end
    if not spells then
        spells = types.Actor.spells(self)
    end

    local weakness = effects:getEffect(EFFECT_TYPE.WeaknessToNormalWeapons)
    local resist = effects:getEffect(EFFECT_TYPE.ResistNormalWeapons)
    local net = -weakness.magnitude

    local skipResist = settings:get('enableSpecialWeapons')
        and (isSpecialWeapon(weaponRecord) or isSpecialWeapon(ammoRecord))
    local skipImmunity = settings:get('ignoreImmunity')

    if not skipResist then
        local maxWeakness = settings:get('maxWeakness')
        net = net + math.min(maxWeakness, resist.magnitude)
    end

    if not skipImmunity and spells["immune to normal weapons"] then
        net = net + 100
    end

    if net == 0 then return 1 end
    return math.max(0, 1 - net / 100)
end

I.Combat.addOnHitHandler(function(attack)
    if skipAttack(attack) then return end

    local weaponRecord = attack.weapon and types.Weapon.record(attack.weapon)
    local ammoRecord = attack.ammo and types.Weapon.record(attack.ammo)
    if isNormalWeaponAttack(weaponRecord, ammoRecord) then return end

    local damage = attack.damage
    if not damage or not damage.health then return end

    local mult = getMultiplier(weaponRecord, ammoRecord)
    damage.health = damage.health * mult
end)
