class_name DialogueNode
extends Resource

# Made in GODOT 4.8.rc1
# By YouTube: @LoopDev
# For more info check:
#  https://loopdevgames.netlify.app
#  https://github.com/L00PDEV/PublicAssets

# THIS IS THE MAIN NODE. Data can be directly added to any other Node to use for Dialogue

@export_multiline var lines: Array[String] = []
@export var question: String = ""
@export var choices: Array[DialogueChoice] = []
