extends Node
# Add this script to any NODE


# Made in GODOT 4.8.rc1
# By YouTube: @LoopDev
# For more info check:
#  https://loopdevgames.netlify.app
#  https://github.com/L00PDEV/PublicAssets

# Import Label node from self.child | This is the main DialogueText Label2D.
@onready var label:Label = $CanvasLayer/Control/Label

# DIALOGUE: Nothing will be shown if dialogue = []
# Formation of Dialogue:
# DialogueNode
# |-Array of Paragraph (String)
# |-Question(Single string)
# |-Array of Choices[DialogueChoice]
# |x|-Choice(String)
# |x|-Next Node[DialogueNode]
# |x|x|-Array of Paragraph (String)
# |x|x|-Questi... 
# Infinite Loop: DialogueNode creates DialogueChoice which creates DialogueNode
var dialogue:Array[DialogueNode] = []


## Current Dialogue Index | This is the shown {Index}'th Line of first Dialogue
var dialogue_index : int = 0 # MUST BE 0

# IMPORT BOTH OPTION BUTTONS UI
@onready var Option1:Button = $CanvasLayer/Control/Option1
@onready var Option2:Button = $CanvasLayer/Control/Option2

## Time(seconds) when the Paragraph was first created. Used to determine LifeTime of current Paragraph
var paragraph_timer:float = 0.0

## the Control to set alpha
@onready var control : Control = $CanvasLayer/Control
## Set the fade in and out speed weight of Background ColorRect
@export var fade_speed : float = 5.0

## Run once: At the end after Fading Out | Deactivator |
func dialogue_just_deactivated() -> void:
	# Make invisible
	$CanvasLayer.visible = false
	# UNFREEZE GAME
	WorldGlobals.frozen = false
	
	# CUTSCENE = FALSE
	WorldGlobals.in_cutscene = false
	
	# Hide mouse
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	
	print("simple_dialogue_controller.gd: End of Dialogue")

## RESET.  Runs when Player first interacts/activates a new Dialogue
func reset():
	# Reset Paragraph_timer to current time in seconds
	paragraph_timer = Time.get_unix_time_from_system()
	# set Dialogue_Index to 0 :> It'll show the first Dialogue Line
	dialogue_index = 0
	# HIDE OPTIONS UI
	Option1.visible = false
	Option2.visible = false

## Always: All in one script
func dialogue_active(delta:float) -> void:
	# If there's Dialogue to show
	if dialogue:
		# Make MOUSE Visible
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		# CUTSCENE = TRUE [ Just a custom Global condition. When active, player can't open Inventory or other UI like Pause Menu ]
		WorldGlobals.in_cutscene = true
		# FREEZE GAME [ Just a custom Global condition. When active, player nor other pausable functions stop working ]
		WorldGlobals.frozen = true
		
		# FADE IN: Control [ Only Control is capable of setting Alpha to all Child ]
		control.modulate.a = lerpf(control.modulate.a,1.0,delta*fade_speed)
		# Make UI visible [every frame]
		$CanvasLayer.visible = true # This layer just contains all the UI Elements for easier Layering & Hiding
		
		# IF theres line left to show:
		if dialogue_index<len(dialogue[0].lines):
			label.text = dialogue[0].lines[dialogue_index]
			# HIDE OPTIONS UI
			Option1.visible = false
			Option2.visible = false
		
		# If out of lines and there's a question
		elif dialogue[0].question: 
			# - Show the question -
			label.text = dialogue[0].question
			
			# - Show choices -
			Option1.visible = true # SHOW OPTION1 BUTTON
			Option1.text = dialogue[0].choices[0].choice_text # SET OPTION1 TEXTS
			# IF THERE ARE 2 OPTIONS:
			if len(dialogue[0].choices)==2:
				Option2.text = dialogue[0].choices[1].choice_text # SHOW OPTION2 BUTTON
				Option2.visible = true  # SET OPTION2 TEXTS
		
		else: # There's No lines or question left. [CLEAR ALL]
			dialogue = []
			# HIDE OPTIONS
			Option1.visible = false
			Option2.visible = false
			
		# Go to next line if pressed and been over 300ms activetime of Current Paragraph
		if Input.is_action_just_pressed("interact") and Time.get_unix_time_from_system() - paragraph_timer > .3:
			# Increate Dialogue_Index:> Show the next line or ask the question
			if dialogue_index<len(dialogue[0].lines):
				dialogue_index+=1
			# Save the time(Seconds) when the Paragraph was created. | e.g: 1795921200.0 |
			paragraph_timer = Time.get_unix_time_from_system()
	
	# If dialogue is empty(Done showing) BUT VISIBLE | dialogue = [] |
	elif control.modulate.a:
		control.modulate.a = lerpf(control.modulate.a,0,delta*fade_speed) # FADE OUT: Control
		if control.modulate.a < 0.05: # If it's nearly invisible: Make invisible and run deactivate()
			control.modulate.a = 0
			dialogue_just_deactivated()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	dialogue_active(delta)


# This input is a <SIGNAL> as pressed() of the button Option1
func _on_option_1_pressed() -> void:
	dialogue = [dialogue[0].choices[0].next_node]
	dialogue_index = 0

# This input is a <SIGNAL> as pressed() of the button Option2
func _on_option_2_pressed() -> void:
	dialogue = [dialogue[0].choices[1].next_node]
	dialogue_index = 0
