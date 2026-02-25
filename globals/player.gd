extends Node

const MAX_MONEY = 9999

const STARTING_MONEY = {
	1: 20,
	2: 20
}

var player_id_num: int

var player_money := STARTING_MONEY.duplicate()

var money_multiplier := {
	1: 1,
	2: 1
}

var first_multiplier: bool = true

func can_afford(player_id: int, amount: int) -> bool:
	return player_money[player_id] >= amount

func deduct_money(player_id: int, amount: int) -> void:
	if can_afford(player_id, amount):
		player_money[player_id] -= amount

func add_money(player_id: int, amount: int) -> int:
	var adjusted_amount = int(amount * money_multiplier[player_id])
	player_money[player_id] += adjusted_amount
	player_money[player_id] = min(player_money[player_id], MAX_MONEY)
	return player_money[player_id]

func apply_multiplier(player_id: int, multiplier: int) -> void:
	if first_multiplier:
		money_multiplier[player_id] = multiplier
		first_multiplier = false
	elif first_multiplier == false:
		money_multiplier[player_id] += multiplier

func reset():
	for id in player_money.keys():
		player_money[id] = STARTING_MONEY.get(id, 0)
		money_multiplier[id] = 1
		first_multiplier = true
