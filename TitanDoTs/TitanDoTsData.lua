-- Vanilla 1.12 Player-Cast DoTs and Debuffs Database

TITAN_DOTS_SPELLS = {
	-- Warlock DoTs
	["Corruption"] = {
		duration = 18,
		ranks = { [1] = 12, [2] = 15, [3] = 18, [4] = 18, [5] = 18, [6] = 18, [7] = 18 },
		isDot = true,
		icon = "Interface\\Icons\\Spell_Shadow_AbominationExplosion",
		color = { r = 0.58, g = 0.51, b = 0.79 },
	},
	["Curse of Agony"] = {
		duration = 24,
		isDot = true,
		icon = "Interface\\Icons\\Spell_Shadow_CurseOfSargeras",
		color = { r = 0.58, g = 0.51, b = 0.79 },
	},
	["Curse of Doom"] = {
		duration = 60,
		isDot = true,
		icon = "Interface\\Icons\\Spell_Shadow_AuraOfDarkness",
		color = { r = 0.58, g = 0.51, b = 0.79 },
	},
	["Immolate"] = {
		duration = 15,
		isDot = true,
		castTime = true,
		icon = "Interface\\Icons\\Spell_Fire_Immolation",
		color = { r = 0.90, g = 0.40, b = 0.15 },
	},
	["Siphon Life"] = {
		duration = 30,
		isDot = true,
		icon = "Interface\\Icons\\Spell_Shadow_Requiem",
		color = { r = 0.58, g = 0.51, b = 0.79 },
	},
	["Drain Life"] = {
		duration = 5,
		isDot = true,
		icon = "Interface\\Icons\\Spell_Shadow_LifeDrain02",
		color = { r = 0.58, g = 0.51, b = 0.79 },
	},
	["Drain Soul"] = {
		duration = 15,
		isDot = true,
		icon = "Interface\\Icons\\Spell_Shadow_Haunting",
		color = { r = 0.58, g = 0.51, b = 0.79 },
	},
	["Drain Mana"] = {
		duration = 5,
		isDot = true,
		icon = "Interface\\Icons\\Spell_Shadow_SiphonMana",
		color = { r = 0.58, g = 0.51, b = 0.79 },
	},
	-- Warlock Debuffs
	["Curse of Weakness"] = {
		duration = 120,
		isDot = false,
		icon = "Interface\\Icons\\Spell_Shadow_CurseOfMannoroth",
		color = { r = 0.58, g = 0.51, b = 0.79 },
	},
	["Curse of Recklessness"] = {
		duration = 120,
		isDot = false,
		icon = "Interface\\Icons\\Spell_Shadow_UnholyStrength",
		color = { r = 0.58, g = 0.51, b = 0.79 },
	},
	["Curse of the Elements"] = {
		duration = 300,
		isDot = false,
		icon = "Interface\\Icons\\Spell_Shadow_ChillTouch",
		color = { r = 0.58, g = 0.51, b = 0.79 },
	},
	["Curse of Shadow"] = {
		duration = 300,
		isDot = false,
		icon = "Interface\\Icons\\Spell_Shadow_CurseOfAchimonde",
		color = { r = 0.58, g = 0.51, b = 0.79 },
	},
	["Curse of Tongues"] = {
		duration = 30,
		isDot = false,
		icon = "Interface\\Icons\\Spell_Shadow_CurseOfTounges",
		color = { r = 0.58, g = 0.51, b = 0.79 },
	},
	["Curse of Exhaustion"] = {
		duration = 12,
		isDot = false,
		icon = "Interface\\Icons\\Spell_Shadow_GrimWard",
		color = { r = 0.58, g = 0.51, b = 0.79 },
	},
	["Fear"] = {
		duration = 20,
		ranks = { [1] = 10, [2] = 15, [3] = 20 },
		isDot = false,
		castTime = true,
		icon = "Interface\\Icons\\Spell_Shadow_Possession",
		color = { r = 0.58, g = 0.51, b = 0.79 },
	},
	["Howl of Terror"] = {
		duration = 15,
		ranks = { [1] = 10, [2] = 15 },
		isDot = false,
		castTime = true,
		icon = "Interface\\Icons\\Spell_Shadow_DeathScream",
		color = { r = 0.58, g = 0.51, b = 0.79 },
	},
	["Banish"] = {
		duration = 30,
		ranks = { [1] = 20, [2] = 30 },
		isDot = false,
		castTime = true,
		icon = "Interface\\Icons\\Spell_Shadow_Cripple",
		color = { r = 0.58, g = 0.51, b = 0.79 },
	},
	["Death Coil"] = {
		duration = 3,
		isDot = false,
		icon = "Interface\\Icons\\Spell_Shadow_DeathCoil",
		color = { r = 0.58, g = 0.51, b = 0.79 },
	},

	-- Priest DoTs
	["Shadow Word: Pain"] = {
		duration = 18,
		isDot = true,
		icon = "Interface\\Icons\\Spell_Shadow_ShadowWordPain",
		color = { r = 0.85, g = 0.85, b = 0.85 },
	},
	["Devouring Plague"] = {
		duration = 24,
		isDot = true,
		icon = "Interface\\Icons\\Spell_Shadow_BlackPlague",
		color = { r = 0.65, g = 0.45, b = 0.80 },
	},
	["Holy Fire"] = {
		duration = 10,
		isDot = true,
		castTime = true,
		icon = "Interface\\Icons\\Spell_Holy_SearingLight",
		color = { r = 1.00, g = 0.85, b = 0.35 },
	},
	["Mind Flay"] = {
		duration = 3,
		isDot = true,
		icon = "Interface\\Icons\\Spell_Shadow_SiphonMana",
		color = { r = 0.65, g = 0.45, b = 0.80 },
	},
	["Starshards"] = {
		duration = 6,
		isDot = true,
		icon = "Interface\\Icons\\Spell_Arcane_StarFire",
		color = { r = 0.60, g = 0.75, b = 1.00 },
	},
	-- Priest Debuffs
	["Vampiric Embrace"] = {
		duration = 60,
		isDot = false,
		icon = "Interface\\Icons\\Spell_Shadow_UnsummonBuilding",
		color = { r = 0.65, g = 0.45, b = 0.80 },
	},
	["Psychic Scream"] = {
		duration = 8,
		isDot = false,
		icon = "Interface\\Icons\\Spell_Shadow_PsychicScream",
		color = { r = 0.85, g = 0.85, b = 0.85 },
	},
	["Mind Soothe"] = {
		duration = 15,
		isDot = false,
		icon = "Interface\\Icons\\Spell_Holy_MindSooth",
		color = { r = 0.85, g = 0.85, b = 0.85 },
	},
	["Shackle Undead"] = {
		duration = 50,
		ranks = { [1] = 30, [2] = 40, [3] = 50 },
		isDot = false,
		castTime = true,
		icon = "Interface\\Icons\\Spell_Nature_Slow",
		color = { r = 0.85, g = 0.85, b = 0.85 },
	},
	["Silence"] = {
		duration = 5,
		isDot = false,
		icon = "Interface\\Icons\\Spell_Shadow_ImpPhaseShift",
		color = { r = 0.65, g = 0.45, b = 0.80 },
	},
	["Hex of Weakness"] = {
		duration = 120,
		isDot = false,
		icon = "Interface\\Icons\\Spell_Shadow_FingerOfDeath",
		color = { r = 0.65, g = 0.45, b = 0.80 },
	},

	-- Druid DoTs
	["Moonfire"] = {
		duration = 12,
		ranks = { [1] = 9, [2] = 12, [3] = 12, [4] = 12, [5] = 12, [6] = 12, [7] = 12, [8] = 12, [9] = 12, [10] = 12 },
		isDot = true,
		icon = "Interface\\Icons\\Spell_Nature_StarFall",
		color = { r = 1.00, g = 0.49, b = 0.04 },
	},
	["Insect Swarm"] = {
		duration = 12,
		isDot = true,
		icon = "Interface\\Icons\\Spell_Nature_InsectSwarm",
		color = { r = 0.40, g = 0.80, b = 0.25 },
	},
	["Rake"] = {
		duration = 9,
		isDot = true,
		icon = "Interface\\Icons\\Ability_Druid_Disembowel",
		color = { r = 1.00, g = 0.49, b = 0.04 },
	},
	["Rip"] = {
		duration = 12,
		isDot = true,
		icon = "Interface\\Icons\\Ability_GhoulFrenzy",
		color = { r = 1.00, g = 0.49, b = 0.04 },
	},
	["Pounce"] = {
		duration = 18,
		isDot = true,
		icon = "Interface\\Icons\\Ability_Druid_SupriseAttack",
		color = { r = 1.00, g = 0.49, b = 0.04 },
	},
	-- Druid Debuffs
	["Faerie Fire"] = {
		duration = 40,
		isDot = false,
		icon = "Interface\\Icons\\Spell_Nature_FaerieFire",
		color = { r = 0.65, g = 0.85, b = 0.40 },
	},
	["Faerie Fire (Feral)"] = {
		duration = 40,
		isDot = false,
		icon = "Interface\\Icons\\Spell_Nature_FaerieFire",
		color = { r = 0.65, g = 0.85, b = 0.40 },
	},
	["Demoralizing Roar"] = {
		duration = 30,
		isDot = false,
		icon = "Interface\\Icons\\Ability_Druid_DemoralizingRoar",
		color = { r = 1.00, g = 0.49, b = 0.04 },
	},
	["Entangling Roots"] = {
		duration = 27,
		ranks = { [1] = 12, [2] = 15, [3] = 18, [4] = 21, [5] = 24, [6] = 27 },
		isDot = false,
		castTime = true,
		icon = "Interface\\Icons\\Spell_Nature_StrangleVines",
		color = { r = 0.40, g = 0.80, b = 0.25 },
	},
	["Hibernate"] = {
		duration = 40,
		ranks = { [1] = 20, [2] = 30, [3] = 40 },
		isDot = false,
		castTime = true,
		icon = "Interface\\Icons\\Spell_Nature_Sleep",
		color = { r = 0.40, g = 0.80, b = 0.25 },
	},
	["Soothe Animal"] = {
		duration = 15,
		isDot = false,
		castTime = true,
		icon = "Interface\\Icons\\Ability_Hunter_BeastSoothe",
		color = { r = 0.40, g = 0.80, b = 0.25 },
	},
	["Feral Charge"] = {
		duration = 4,
		isDot = false,
		icon = "Interface\\Icons\\Ability_Hunter_Pet_Bear",
		color = { r = 1.00, g = 0.49, b = 0.04 },
	},
	["Bash"] = {
		duration = 4,
		ranks = { [1] = 2, [2] = 3, [3] = 4 },
		isDot = false,
		icon = "Interface\\Icons\\Ability_Druid_Bash",
		color = { r = 1.00, g = 0.49, b = 0.04 },
	},
	["Challenging Roar"] = {
		duration = 6,
		isDot = false,
		icon = "Interface\\Icons\\Ability_Druid_ChallangingRoar",
		color = { r = 1.00, g = 0.49, b = 0.04 },
	},

	-- Hunter DoTs
	["Serpent Sting"] = {
		duration = 15,
		isDot = true,
		icon = "Interface\\Icons\\Ability_Hunter_Quickshot",
		color = { r = 0.67, g = 0.83, b = 0.45 },
	},
	["Viper Sting"] = {
		duration = 8,
		isDot = true,
		icon = "Interface\\Icons\\Ability_Hunter_AimedShot",
		color = { r = 0.67, g = 0.83, b = 0.45 },
	},
	["Immolation Trap"] = {
		duration = 15,
		isDot = true,
		icon = "Interface\\Icons\\Spell_Fire_FlameShock",
		color = { r = 0.90, g = 0.40, b = 0.15 },
	},
	["Explosive Trap"] = {
		duration = 20,
		isDot = true,
		icon = "Interface\\Icons\\Spell_Fire_SelfDestruct",
		color = { r = 0.90, g = 0.40, b = 0.15 },
	},
	-- Hunter Debuffs
	["Scorpid Sting"] = {
		duration = 20,
		isDot = false,
		icon = "Interface\\Icons\\Ability_Hunter_CriticalShot",
		color = { r = 0.67, g = 0.83, b = 0.45 },
	},
	["Hunter's Mark"] = {
		duration = 120,
		isDot = false,
		icon = "Interface\\Icons\\Ability_Hunter_SniperShot",
		color = { r = 0.67, g = 0.83, b = 0.45 },
	},
	["Concussive Shot"] = {
		duration = 4,
		isDot = false,
		icon = "Interface\\Icons\\Spell_Frost_Stun",
		color = { r = 0.67, g = 0.83, b = 0.45 },
	},
	["Wing Clip"] = {
		duration = 10,
		isDot = false,
		icon = "Interface\\Icons\\Ability_Rogue_Trip",
		color = { r = 0.67, g = 0.83, b = 0.45 },
	},
	["Scatter Shot"] = {
		duration = 4,
		isDot = false,
		icon = "Interface\\Icons\\Ability_GolemStormBolt",
		color = { r = 0.67, g = 0.83, b = 0.45 },
	},
	["Wyvern Sting"] = {
		duration = 12,
		isDot = false,
		icon = "Interface\\Icons\\INV_Spear_02",
		color = { r = 0.67, g = 0.83, b = 0.45 },
	},
	["Freezing Trap"] = {
		duration = 20,
		ranks = { [1] = 10, [2] = 15, [3] = 20 },
		isDot = false,
		icon = "Interface\\Icons\\Spell_Frost_ChainsOfIce",
		color = { r = 0.41, g = 0.80, b = 0.94 },
	},
	["Scare Beast"] = {
		duration = 20,
		ranks = { [1] = 10, [2] = 15, [3] = 20 },
		isDot = false,
		castTime = true,
		icon = "Interface\\Icons\\Ability_Druid_Cower",
		color = { r = 0.67, g = 0.83, b = 0.45 },
	},

	-- Rogue DoTs
	["Rupture"] = {
		duration = 16,
		combo = { [1] = 8, [2] = 10, [3] = 12, [4] = 14, [5] = 16 },
		isDot = true,
		icon = "Interface\\Icons\\Ability_Rogue_Rupture",
		color = { r = 1.00, g = 0.96, b = 0.41 },
	},
	["Garrote"] = {
		duration = 18,
		isDot = true,
		icon = "Interface\\Icons\\Ability_Rogue_Garrote",
		color = { r = 1.00, g = 0.96, b = 0.41 },
	},
	-- Rogue Debuffs
	["Expose Armor"] = {
		duration = 30,
		isDot = false,
		icon = "Interface\\Icons\\Ability_Warrior_Riposte",
		color = { r = 1.00, g = 0.96, b = 0.41 },
	},
	["Cheap Shot"] = {
		duration = 4,
		isDot = false,
		icon = "Interface\\Icons\\Ability_CheapShot",
		color = { r = 1.00, g = 0.96, b = 0.41 },
	},
	["Kidney Shot"] = {
		duration = 6,
		combo = { [1] = 2, [2] = 3, [3] = 4, [4] = 5, [5] = 6 },
		isDot = false,
		icon = "Interface\\Icons\\Ability_Rogue_KidneyShot",
		color = { r = 1.00, g = 0.96, b = 0.41 },
	},
	["Gouge"] = {
		duration = 4,
		isDot = false,
		icon = "Interface\\Icons\\Ability_Gouge",
		color = { r = 1.00, g = 0.96, b = 0.41 },
	},
	["Blind"] = {
		duration = 10,
		isDot = false,
		icon = "Interface\\Icons\\Spell_Shadow_MindSteal",
		color = { r = 1.00, g = 0.96, b = 0.41 },
	},
	["Sap"] = {
		duration = 45,
		ranks = { [1] = 25, [2] = 35, [3] = 45 },
		isDot = false,
		icon = "Interface\\Icons\\Ability_Sap",
		color = { r = 1.00, g = 0.96, b = 0.41 },
	},
	["Hemorrhage"] = {
		duration = 15,
		isDot = false,
		icon = "Interface\\Icons\\Spell_Shadow_LifeDrain",
		color = { r = 1.00, g = 0.96, b = 0.41 },
	},
	["Riposte"] = {
		duration = 6,
		isDot = false,
		icon = "Interface\\Icons\\Ability_Warrior_Challange",
		color = { r = 1.00, g = 0.96, b = 0.41 },
	},

	-- Warrior DoTs
	["Rend"] = {
		duration = 21,
		ranks = { [1] = 9, [2] = 12, [3] = 15, [4] = 18, [5] = 21, [6] = 21, [7] = 21 },
		isDot = true,
		icon = "Interface\\Icons\\Ability_Gouge",
		color = { r = 0.78, g = 0.61, b = 0.43 },
	},
	-- Warrior Debuffs
	["Sunder Armor"] = {
		duration = 30,
		isDot = false,
		icon = "Interface\\Icons\\Ability_Warrior_Sunder",
		color = { r = 0.78, g = 0.61, b = 0.43 },
	},
	["Demoralizing Shout"] = {
		duration = 30,
		isDot = false,
		icon = "Interface\\Icons\\Ability_Warrior_WarCry",
		color = { r = 0.78, g = 0.61, b = 0.43 },
	},
	["Thunder Clap"] = {
		duration = 30,
		ranks = { [1] = 10, [2] = 14, [3] = 18, [4] = 22, [5] = 26, [6] = 30 },
		isDot = false,
		icon = "Interface\\Icons\\Spell_Nature_ThunderClap",
		color = { r = 0.78, g = 0.61, b = 0.43 },
	},
	["Hamstring"] = {
		duration = 15,
		isDot = false,
		icon = "Interface\\Icons\\Ability_ShockWave",
		color = { r = 0.78, g = 0.61, b = 0.43 },
	},
	["Piercing Howl"] = {
		duration = 6,
		isDot = false,
		icon = "Interface\\Icons\\Spell_Shadow_DeathScream",
		color = { r = 0.78, g = 0.61, b = 0.43 },
	},
	["Mortal Strike"] = {
		duration = 10,
		isDot = false,
		icon = "Interface\\Icons\\Ability_Warrior_SavageBlow",
		color = { r = 0.78, g = 0.61, b = 0.43 },
	},
	["Disarm"] = {
		duration = 10,
		isDot = false,
		icon = "Interface\\Icons\\Ability_Warrior_Disarm",
		color = { r = 0.78, g = 0.61, b = 0.43 },
	},
	["Intimidating Shout"] = {
		duration = 8,
		isDot = false,
		icon = "Interface\\Icons\\Ability_GolemThunderClap",
		color = { r = 0.78, g = 0.61, b = 0.43 },
	},
	["Concussion Blow"] = {
		duration = 5,
		isDot = false,
		icon = "Interface\\Icons\\Ability_ThunderBolt",
		color = { r = 0.78, g = 0.61, b = 0.43 },
	},
	["Mocking Blow"] = {
		duration = 6,
		isDot = false,
		icon = "Interface\\Icons\\Ability_Warrior_PunishingBlow",
		color = { r = 0.78, g = 0.61, b = 0.43 },
	},
	["Challenging Shout"] = {
		duration = 6,
		isDot = false,
		icon = "Interface\\Icons\\Ability_BullRush",
		color = { r = 0.78, g = 0.61, b = 0.43 },
	},
	["Taunt"] = {
		duration = 3,
		isDot = false,
		icon = "Interface\\Icons\\Spell_Nature_Reincarnation",
		color = { r = 0.78, g = 0.61, b = 0.43 },
	},

	-- Mage DoTs
	["Fireball"] = {
		duration = 8,
		ranks = { [1] = 4, [2] = 6, [3] = 8, [4] = 8, [5] = 8, [6] = 8, [7] = 8, [8] = 8, [9] = 8, [10] = 8, [11] = 8, [12] = 8 },
		isDot = true,
		castTime = true,
		icon = "Interface\\Icons\\Spell_Fire_FlameBolt",
		color = { r = 0.90, g = 0.40, b = 0.15 },
	},
	["Pyroblast"] = {
		duration = 12,
		isDot = true,
		castTime = true,
		icon = "Interface\\Icons\\Spell_Fire_Fireball02",
		color = { r = 0.90, g = 0.40, b = 0.15 },
	},
	["Flamestrike"] = {
		duration = 8,
		isDot = true,
		castTime = true,
		icon = "Interface\\Icons\\Spell_Fire_SelfDestruct",
		color = { r = 0.90, g = 0.40, b = 0.15 },
	},
	-- Mage Debuffs
	["Frostbolt"] = {
		duration = 9,
		ranks = { [1] = 5, [2] = 6, [3] = 6, [4] = 7, [5] = 7, [6] = 8, [7] = 8, [8] = 9, [9] = 9, [10] = 9, [11] = 9 },
		isDot = false,
		castTime = true,
		icon = "Interface\\Icons\\Spell_Frost_FrostBolt02",
		color = { r = 0.41, g = 0.80, b = 0.94 },
	},
	["Frost Nova"] = {
		duration = 8,
		isDot = false,
		icon = "Interface\\Icons\\Spell_Frost_FrostNova",
		color = { r = 0.41, g = 0.80, b = 0.94 },
	},
	["Cone of Cold"] = {
		duration = 8,
		isDot = false,
		icon = "Interface\\Icons\\Spell_Frost_Glacier",
		color = { r = 0.41, g = 0.80, b = 0.94 },
	},
	["Polymorph"] = {
		duration = 50,
		ranks = { [1] = 20, [2] = 30, [3] = 40, [4] = 50 },
		isDot = false,
		castTime = true,
		icon = "Interface\\Icons\\Spell_Nature_Polymorph",
		color = { r = 0.41, g = 0.80, b = 0.94 },
	},
	["Polymorph: Pig"] = {
		duration = 50,
		isDot = false,
		castTime = true,
		icon = "Interface\\Icons\\Spell_Magic_PolymorphPig",
		color = { r = 0.41, g = 0.80, b = 0.94 },
	},
	["Polymorph: Turtle"] = {
		duration = 50,
		isDot = false,
		castTime = true,
		icon = "Interface\\Icons\\Ability_Hunter_Pet_Turtle",
		color = { r = 0.41, g = 0.80, b = 0.94 },
	},
	["Counterspell"] = {
		duration = 10,
		isDot = false,
		icon = "Interface\\Icons\\Spell_Frost_IceShock",
		color = { r = 0.41, g = 0.80, b = 0.94 },
	},
	["Detect Magic"] = {
		duration = 120,
		isDot = false,
		icon = "Interface\\Icons\\Spell_Holy_Dizzy",
		color = { r = 0.41, g = 0.80, b = 0.94 },
	},
	["Blast Wave"] = {
		duration = 6,
		isDot = false,
		icon = "Interface\\Icons\\Spell_Holy_Excorcism_02",
		color = { r = 0.90, g = 0.40, b = 0.15 },
	},

	-- Shaman
	["Flame Shock"] = {
		duration = 12,
		isDot = true,
		icon = "Interface\\Icons\\Spell_Fire_FlameShock",
		color = { r = 0.90, g = 0.40, b = 0.15 },
	},
	["Frost Shock"] = {
		duration = 8,
		isDot = false,
		icon = "Interface\\Icons\\Spell_Frost_FrostShock",
		color = { r = 0.41, g = 0.80, b = 0.94 },
	},

	-- Paladin
	["Hammer of Justice"] = {
		duration = 6,
		ranks = { [1] = 3, [2] = 4, [3] = 5, [4] = 6 },
		isDot = false,
		icon = "Interface\\Icons\\Spell_Holy_SealOfMight",
		color = { r = 0.96, g = 0.55, b = 0.73 },
	},
	["Repentance"] = {
		duration = 6,
		isDot = false,
		icon = "Interface\\Icons\\Spell_Holy_PrayerOfHealing",
		color = { r = 0.96, g = 0.55, b = 0.73 },
	},
	["Turn Undead"] = {
		duration = 20,
		ranks = { [1] = 10, [2] = 15, [3] = 20 },
		isDot = false,
		castTime = true,
		icon = "Interface\\Icons\\Spell_Holy_TurnUndead",
		color = { r = 0.96, g = 0.55, b = 0.73 },
	},
	["Judgement of Light"] = {
		duration = 10,
		isDot = false,
		icon = "Interface\\Icons\\Spell_Holy_HealingAura",
		color = { r = 0.96, g = 0.55, b = 0.73 },
	},
	["Judgement of Wisdom"] = {
		duration = 10,
		isDot = false,
		icon = "Interface\\Icons\\Spell_Holy_RighteousnessAura",
		color = { r = 0.96, g = 0.55, b = 0.73 },
	},
	["Judgement of the Crusader"] = {
		duration = 10,
		isDot = false,
		icon = "Interface\\Icons\\Spell_Holy_HolySmite",
		color = { r = 0.96, g = 0.55, b = 0.73 },
	},
	["Judgement of Justice"] = {
		duration = 10,
		isDot = false,
		icon = "Interface\\Icons\\Spell_Holy_SealOfWrath",
		color = { r = 0.96, g = 0.55, b = 0.73 },
	},
};

TITAN_DOTS_TALENT_MODIFIERS = {
	["PRIEST"] = {
		["Improved Shadow Word: Pain"] = { spell = "Shadow Word: Pain", perRank = 3 },
	},
	["ROGUE"] = {
		["Improved Gouge"] = { spell = "Gouge", perRank = 0.5 },
	},
	["MAGE"] = {
		["Permafrost"] = { spells = { "Frostbolt", "Cone of Cold" }, perRank = 1 },
	},
};

function TitanDoTs_GetSpellDuration(spellName, rank, comboPoints, talentBonuses)
	local info = TITAN_DOTS_SPELLS[spellName];
	if (not info) then
		return 0;
	end

	local base = info.duration or 0;
	if (info.combo and comboPoints and comboPoints >= 1 and info.combo[comboPoints]) then
		base = info.combo[comboPoints];
	elseif (info.ranks and rank and info.ranks[rank]) then
		base = info.ranks[rank];
	end

	local bonus = 0;
	if (talentBonuses and talentBonuses[spellName]) then
		bonus = talentBonuses[spellName];
	end

	return base + bonus;
end
