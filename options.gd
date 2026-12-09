extends Node

const CONFIG_PATH: String = "user://config.ini"
var config : ConfigFile = ConfigFile.new()
var particle_option = {}
var audio_option = {}

func save_options() -> void:
	config.save(CONFIG_PATH)

func set_option_float(section : String, key : String, value: float) -> void:
	config.set_value(section, key, value)
	
#Saves options that has boolean values
func set_option_bool(section : String, key : String, value: bool) -> void:
	config.set_value(section, key, value)

#Saves controls keybind to config
func set_controls_option(section : String, key : String, value: Dictionary) -> void:
	config.set_value(section, key, value)	

#Loads all options
func load_options() -> void:
	var err = config.load(CONFIG_PATH)
	if err == OK:	
		load_controls()
		load_visuals()
		load_audio()
	
#Loads the controls keybind that is stored in config. Input mappings are changed to the keybind stored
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
			
		#Remove old input mapping and add new input mapping
		InputMap.action_erase_events(action)
		InputMap.action_add_event(action, event)

#Loads all visuals related config data
func load_visuals() -> void:
	load_particles()
	
#Loads and stores the particle config in particle_option
func load_particles() -> void:
	if !config.has_section("particle"):return
	for particle in config.get_section_keys("particle"):
		var val = config.get_value("particle", particle)
		particle_option[particle] = val

#Loads and stores the audio config in audio_option
func load_audio() -> void:
	if !config.has_section("audio"):return
	for audio in config.get_section_keys("audio"):
		var val : float = config.get_value("audio", audio)
		audio_option[audio] = val	
		var bus_index = AudioServer.get_bus_index(audio)
		
		if bus_index >= 0: 
			#change audio volume if valid index
			AudioServer.set_bus_volume_db(AudioServer.get_bus_index(audio), linear_to_db(val))
		
# Returns false if particle is toggled off. True otherwise
func particle_toggled(particle : String) -> bool:
	if !particle_option.has(particle):
		return true
	return particle_option[particle]

# Returns false if audio is toggled off. True otherwise
func audio_toggled(audio: String) -> bool:
	if !audio_option.has(audio):
		return true
	return audio_option[audio]
