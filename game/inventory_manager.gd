extends Node

## Dictionary-backed inventory (item name -> quantity). The diegetic token
## board (InventoryPanel) listens to inventory_changed; nothing here draws UI.

signal inventory_changed(items)

var items = {}

func add_item(item_name, quantity = 1):
	items[item_name] = items.get(item_name, 0) + quantity
	inventory_changed.emit(items)

func remove_item(item_name, quantity = 1):
	if items.get(item_name, 0) < quantity:
		return false
	items[item_name] -= quantity
	if items[item_name] <= 0:
		items.erase(item_name)
	inventory_changed.emit(items)
	return true

func count(item_name):
	return items.get(item_name, 0)

func replace_all(new_items):
	items = new_items.duplicate()
	inventory_changed.emit(items)
