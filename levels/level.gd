extends Node

class_name Level

static var Instance

## Each index of the array describes a wave.
## Use the dictionary to describe what is in that wave.
## Format: [{"enemies": [{"enemy": Resource, "count": x}, ]}]
var waves: Array[Dictionary] = []
