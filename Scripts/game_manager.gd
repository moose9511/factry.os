extends Node

var probes_dict = {}

func add_probe(id: String, probe: Probe):
	probes_dict[id] = probe

func search_for_probes():
	pass

func connect_probe(probe: Probe):
	pass

func move_probe(id, String, pos: Vector2):
	probes_dict[id].move_to(pos)
	
