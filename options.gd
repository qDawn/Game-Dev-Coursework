extends Node


const CONFIG_PATH: String = "user://config.ini"
var config : ConfigFile = ConfigFile.new()
var particle_option = {}

func save_options() -> void:
	config.save(CONFIG_PATH)


func set_option(section : String, key : String, value: String) -> void:
	config.set_value(section, key, value)
	
func set_option_bool(section : String, key : String, value: bool) -> void:
	config.set_value(section, key, value)

func set_controls_option(section : String, key : String, value: Dictionary) -> void:
	config.set_value(section, key, value)	

func load_options() -> void:
	var err = config.load(CONFIG_PATH)
	if err == OK:	
		load_controls()
		load_particles()
	
func load_controls() -> void:
	if !config.has_section("controls"):return
	for action in config.get_section_keys("controls"):
		
		var event : InputEvent
		var val : Dictionary = config.get_value("controls", action)
		# keyboard and mouse inputs get assigned different inputs
		if val.get("type") == "keyboard":
			event = InputEventKey.new()
			event.physical_keycode = val.get("val")
		elif val.get("type") == "mouse":
			event = InputEventMouseButton.new()
			event.button_index = val.get("val")
			
		InputMap.action_erase_events(action)
		InputMap.action_add_event(action, event)

func load_visuals() -> void:
	load_particles()
	
func load_particles() -> void:
	if !config.has_section("particle"):return
	for particle in config.get_section_keys("particle"):
		var val = config.get_value("particle", particle)
		particle_option[particle] = val

# Returns false if particle is toggled off. True otherwise
func particle_toggled(particle : String) -> bool:
	if !particle_option.has(particle):
		return true
	return particle_option[particle]
