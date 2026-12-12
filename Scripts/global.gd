extends Node

signal change_room(scene: PackedScene, playerPos: Vector2, cameraPos: Vector2, yMovement: bool, xMovement: bool)
signal jumpscare

enum rooms {throne, hallway, hall, steps_left, kitchen}

var currentScene = "room"
var currentRoom = rooms.throne
var player: CharacterBody2D
var playerInCamlockXArea: bool = false
var playerInCamlockYArea: bool = false
var inMomMinigame: bool = false

var eyeAmount = 0

var sanity = 90.0
var showMouseSprite = true

var reopen = null
signal reopenSignal(minigame: String)

func resetState() -> void:
	currentScene = "room"
	currentRoom = rooms.hallway
	player = null
	playerInCamlockXArea = false
	playerInCamlockYArea = false
	inMomMinigame = false
	eyeAmount = 0
	sanity = 90.0
	showMouseSprite = true
	reopen = null
