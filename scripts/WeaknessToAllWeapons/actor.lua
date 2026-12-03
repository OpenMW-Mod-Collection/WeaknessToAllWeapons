---@omw-context local
local self = require('openmw.self')
local core = require('openmw.core')
local types = require('openmw.types')
local I = require('openmw.interfaces')

local EFFECT_TYPE = core.magic.EFFECT_TYPE
local SOURCE = I.Combat.ATTACK_SOURCE_TYPES
local effects
local spells

local function isNormalWeaponAttack(attack)
    local weaponRecord = attack.weapon and types.Weapon.record(attack.weapon)
    local ammoRecord = attack.ammo and types.Weapon.record(attack.ammo)

    -- unarmed / creature attack
    if not weaponRecord and not ammoRecord then return false end

    return not (weaponRecord and (weaponRecord.isMagical or weaponRecord.isSilver))
        and not (ammoRecord and (ammoRecord.isMagical or ammoRecord.isSilver))
end

local function getMultiplier()
    if not effects then
        effects = types.Actor.activeEffects(self)
    end
    if not spells then
        spells = types.Actor.spells(self)
    end

    local weakness = effects:getEffect(EFFECT_TYPE.WeaknessToNormalWeapons)
    local resist = effects:getEffect(EFFECT_TYPE.ResistNormalWeapons)

    if spells["immune to normal weapons"] then
        resist = resist - 100
    end

    local net = resist.magnitude - weakness.magnitude
    if net == 0 then return 1 end
    return math.max(0, 1 - net / 100)
end

I.Combat.addOnHitHandler(function(attack)
    if not attack.successful
        or (attack.sourceType ~= SOURCE.Melee and attack.sourceType ~= SOURCE.Ranged)
        or isNormalWeaponAttack(attack)
    then
        return
    end

    local damage = attack.damage
    if not damage then return end

    local mult = getMultiplier()
    if mult == 1 then return end

    print(mult)
    damage.health = damage.health * mult
end)
