class_name EnemyData
extends Resource

const bosses: Array[Dictionary] = [#{"resource": "res://enemies/bosses/summoner_boss.tscn", "first_appearance": 7}, 
									#{"resource": "res://enemies/bosses/hero_party.tscn", "first_appearance": 14}, 
									{"resource": "res://enemies/bosses/grand_priest.tscn", "first_appearance": 22}]

const enemies: Array[Dictionary] = [{"resource": "res://enemies/ranged/shooters/basic_shooter.tscn", "endless_appearance": 1, "first_appearance": 1},
									{"resource": "res://enemies/ranged/shooters/spread_shooter.tscn", "endless_appearance": 1, "first_appearance": 2},
									{"resource": "res://enemies/ranged/shooters/sniper_shooter.tscn", "endless_appearance": 3, "first_appearance": 3},
									{"resource": "res://enemies/special/suicide_bomber.tscn", "endless_appearance": 3, "first_appearance": 4},
									{"resource": "res://enemies/melee/jump_melee.tscn", "endless_appearance": 5, "first_appearance": 6},
									{"resource": "res://enemies/ranged/shooters/burst_shooter.tscn", "endless_appearance": 8, "first_appearance": 8},
									{"resource": "res://enemies/ranged/shooters/smite_shooter.tscn", "endless_appearance": 7, "first_appearance": 9},
									{"resource": "res://enemies/ranged/bomber.tscn", "endless_appearance": 7, "first_appearance": 10},
									{"resource": "res://enemies/melee/katana_enemy.tscn", "endless_appearance": 9, "first_appearance": 12},
									{"resource": "res://enemies/ranged/aoe_dot_shooter.tscn", "endless_appearance": 9, "first_appearance": 13},
									{"resource": "res://enemies/ranged/summoner_enemy.tscn", "endless_appearance": 11, "first_appearance": 15},
									{"resource": "res://enemies/melee/spike_enemy.tscn", "endless_appearance": 11, "first_appearance": 16},
									{"resource": "res://enemies/ranged/shooters/reflection_shooter.tscn", "endless_appearance": 13, "first_appearance": 17},
									{"resource": "res://enemies/ranged/boulder_enemy.tscn", "endless_appearance": 13, "first_appearance": 19},
									{"resource": "res://enemies/melee/paladin_enemy.tscn", "endless_appearance": 15, "first_appearance": 20},
									{"resource": "res://enemies/melee/hammer_enemy.tscn", "endless_appearance": 15, "first_appearance": 21},
									]
