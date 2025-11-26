Config = {}

Config.CoreName = 'qb-core' 
Config.Inventory = 'qb' -- qb or ox

Config.ItemName = 'special_drug' -- اسم الايتم المتخدم

Config.Animation = {  -- اذا منت فاهم لا تلعب فيه
    dict = 'mp_suicide',  --- من هنا خذ   https://forge.plebmasters.de/animations
    anim = 'pill',
    duration = 2000,
    canMoveWhileEating = true -- يمديك تخذها و انت تتحرك اول ا
}

Config.Effects = {
    armor = 100,  -- كم الدرع الي تعبيه
    speed = 1.49,  -- سرعه الاعب لما ياخذ الحبة
    duration = 10000,  -- مدتها
    screenEffect = 'DrugsMichaelAliensFight',  -- افكت بس تاخذها   --- https://wiki.rage.mp/wiki/Screen_FX   ذا الموقع في الافكتات
    infiniteStamina = true
}

Config.Cooldown = {
    enabled = false,  -- تأخير بين كل حبه لو تبي تفعلها فعلها
    time = 120000
}

Config.Overdose = { -- جلطه
    enabled = true,-- الشخص تجي جلطه لو استخدمه اكثر من مره
    chance = 50,  -- النسبه
    damage = 50,  -- كم يدمج
    killPlayer = true,  -- تذبح الاعب او لا
    minUsageForOverdose = 3,  -- اقل استخدام عشان جلطه
    resetTime = 300000  
}

