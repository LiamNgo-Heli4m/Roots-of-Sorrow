extends Control

const gridSize = 48
var activeColor = Color(1, 0, 0)
var isPainting = false

signal paintingFinished

@onready var grid = $GridContainer
@onready var modelSprite = $ModelBannerSprite

@onready var totalCellsPainted = 0
@onready var targetPaintCells = 1500
@onready var usingPaint = totalCellsPainted < targetPaintCells

@onready var root = $".."

@onready var redBanner = load("res://Assets/Sewing/red_banner.png")
@onready var blueBanner = load("res://Assets/Sewing/blue_banner.png")
@onready var greenBanner = load("res://Assets/Sewing/green_banner.png")

@onready var redBlueprint = load("res://Assets/Sewing/red_banner_blueprint.png")
@onready var blueBlueprint = load("res://Assets/Sewing/blue_banner_blueprint.png")
@onready var greenBlueprint = load("res://Assets/Sewing/green_banner_blueprint.png")

@onready var bannerToBlueprintDict: Dictionary = {redBanner: redBlueprint, blueBanner: blueBlueprint, greenBanner: greenBlueprint}
@onready var currentBanner;
@onready var currentBlueprint;

@onready var lastTool = root.tools.NONE
@onready var lastPos = Vector2(0, 0)
@onready var isDragging = false

# called when the node enters the scene tree for the first time.
func _ready() -> void:
	generateGrid()
	currentBanner = modelSprite.bannerTexture
	currentBlueprint = bannerToBlueprintDict.get(currentBanner)
	updateTargetPaintCells()
	
func _process(delta: float) -> void:
	if totalCellsPainted >= targetPaintCells and usingPaint:
		usingPaint = false
		paintingFinished.emit()
	
	if isDragging:
		moveTowardsPosition(get_viewport().get_mouse_position() + Vector2(-192, 20))

func getBaseClothColor() -> Color:
	if currentBanner == blueBanner:
		return Color(0, 0, 1)
	elif currentBanner == greenBanner:
		return Color(0, 1, 0)
	return Color(1, 0, 0)

func updateTargetPaintCells() -> void:
	var bp = currentBlueprint if currentBlueprint else currentBanner
	if not bp: return
	var img = bp.get_image()
	var targetCol = getBaseClothColor()
	var count = 0
	for y in range(min(img.get_height(), 120)):
		for x in range(min(img.get_width(), gridSize)):
			var px = img.get_pixel(x, y)
			if px.a > 0.1 and customIsEqualApprox(px, targetCol, 0.25):
				count += 1
	targetPaintCells = max(int(count * 0.9), 1)
	usingPaint = totalCellsPainted < targetPaintCells
		
func generateGrid() -> void:
	grid.columns = gridSize
	
	for i in range(gridSize * 120):
		var cell = ColorRect.new()
		
		cell.color = Color(0.5, 0.5, 0.5)
		cell.custom_minimum_size = Vector2(8, 8)
		cell.set_meta("is_painted", false)
		cell.set_meta("is_correct_color", false)
		
		grid.add_child(cell)
		
func _input(event: InputEvent) -> void:
	if not root.isPlayingBannerGame:
		isPainting = false
		return
	
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.is_pressed():
			isPainting = true
			if not isDragging and root.currentTool == root.tools.PAINTBRUSH:
				var cellIndex = getCellUnderMouse()
				if cellIndex != -1:
					floodFill(cellIndex)
		if event.button_index == MOUSE_BUTTON_LEFT and !event.is_pressed():
			isPainting = false
			
	if isPainting and not isDragging:
		var cells = grid.get_children()
		if cells.is_empty(): return
		if root.currentTool == root.tools.NEEDLE:
			var bpImg: Image = currentBlueprint.get_image() if currentBlueprint else currentBanner.get_image()
			var baseClothCol: Color = getBaseClothColor()
			var cellsUnderArea = getCellsUnderArea(8)
			for i in range(cellsUnderArea.size()):
				var idx: int = cellsUnderArea[i]
				var x: int = idx % gridSize
				var y: int = int(idx / gridSize)
				if bpImg:
					if x >= bpImg.get_width() or y >= bpImg.get_height():
						continue
					var bpCol: Color = bpImg.get_pixel(x, y)
					if bpCol.a < 0.1 or customIsEqualApprox(bpCol, baseClothCol, 0.25):
						continue
				var currentcell = cells[idx]
				currentcell.modulate.a = 1
				currentcell.color = activeColor
		if root.currentTool == root.tools.SCISSORS:
			var cellIndex = getCellUnderMouse()
			if cellIndex != -1:
				var cellUnderMouse = cells[cellIndex]
				if cellUnderMouse:
					cellUnderMouse.modulate.a = 0
			
func getCellUnderMouse() -> int:
	var cells = grid.get_children()
	var mousePos = grid.get_local_mouse_position()
	for i in range(cells.size()):
		var cell = cells[i]
		var cellSize = cell.size
		var cellPos = cell.position
		
		if cellPos.x <= mousePos.x and mousePos.x <= cellPos.x + cellSize.x and cellPos.y <= mousePos.y and mousePos.y <= cellPos.y + cellSize.y:
			return i
		
	return -1

func floodFill(startIndex: int) -> void:
	var cells = grid.get_children()
	if startIndex < 0 or startIndex >= cells.size():
		return
	
	var blueprintImg: Image = currentBlueprint.get_image() if currentBlueprint else currentBanner.get_image()
	var startCell: ColorRect = cells[startIndex]
	var targetCellColor: Color = startCell.color
	var startX: int = startIndex % gridSize
	var startY: int = int(startIndex / gridSize)
	if startX >= blueprintImg.get_width() or startY >= blueprintImg.get_height():
		return
	
	var targetBpColor: Color = blueprintImg.get_pixel(startX, startY)
	if targetBpColor.a < 0.1:
		return
	if targetCellColor.is_equal_approx(activeColor):
		return
	
	var queue: Array[int] = [startIndex]
	var visited: Dictionary = {startIndex: true}
	var rows: int = int(cells.size() / gridSize)
	
	while queue.size() > 0:
		var idx: int = queue.pop_front()
		var cell: ColorRect = cells[idx]
		cell.color = activeColor
		modelSprite.checkCellForCorrectColor(cell)
		
		var x: int = idx % gridSize
		var y: int = int(idx / gridSize)
		
		var neighbors: Array[int] = []
		if x > 0: neighbors.append(idx - 1)
		if x < gridSize - 1: neighbors.append(idx + 1)
		if y > 0: neighbors.append(idx - gridSize)
		if y < rows - 1: neighbors.append(idx + gridSize)
		
		for nIdx in neighbors:
			if visited.has(nIdx):
				continue
			var nCell: ColorRect = cells[nIdx]
			if not nCell.color.is_equal_approx(targetCellColor):
				continue
			var nx: int = nIdx % gridSize
			var ny: int = int(nIdx / gridSize)
			if nx >= blueprintImg.get_width() or ny >= blueprintImg.get_height():
				continue
			var nBpColor: Color = blueprintImg.get_pixel(nx, ny)
			if nBpColor.a >= 0.1 and customIsEqualApprox(nBpColor, targetBpColor, 0.20):
				visited[nIdx] = true
				queue.append(nIdx)
		
func getCellsUnderArea(size: int) -> Array: # problem here is that area2d requires a collision shape to detect
	var cells = grid.get_children()
	var cellsList = []
	for i in range(cells.size()):
		var cell = cells[i]
		var isIn = checkCellInArea(cell, size)
		if isIn:
			cellsList.append(i)
			
	return cellsList

func checkCellInArea(cell: ColorRect, size: int) -> bool:
	var mousePos = get_local_mouse_position()
	var mpLeft = mousePos.x - size
	var mpRight = mousePos.x + size
	var mpUp = mousePos.y - size
	var mpDown = mousePos.y + size
	var cellPos = cell.position
	
	if mpLeft < cellPos.x and cellPos.x < mpRight:
		if mpUp < cellPos.y and cellPos.y < mpDown:
			return true

	return false

func checkAllCells() -> void:
	var cells = grid.get_children()
	var image = currentBlueprint.get_image()
	for i in range(cells.size()):
		var y: int = int(i / 48)
		var x = i % 48
		var color = image.get_pixel(x, y)
		
		if customIsEqualApprox(color, cells[i].color, 0.30):
			cells[i].set_meta("is_correct_color", true)
			
func customIsEqualApprox(color1: Color, color2: Color, threshold: float) -> bool:
	var col1Vec = Vector3(color1.r, color1.g, color1.b)
	var col2Vec = Vector3(color2.r, color2.g, color2.b)
	
	return col1Vec.distance_to(col2Vec) < threshold

func onDragDown() -> void:
	lastPos = self.position
	root.currentTool = root.tools.HANDCLOSE
	isDragging = true

func onDragUp() -> void:
	var mouse = get_viewport().get_mouse_position()
	if mouse.x > 1000 and mouse.y < 300:
		checkAllCells()
		refreshBanner(true)
		return
	elif mouse.x > 1000 and mouse.y > 500:
		refreshBanner(false)
		return
		
	isDragging = false
	root.currentTool = root.tools.HANDOPEN
	self.position = lastPos

func onDragEnter() -> void:
	lastTool = root.currentTool
	root.currentTool = root.tools.HANDOPEN

func onDragExit() -> void:
	if isDragging: return
	root.currentTool = lastTool

func onDragPressed() -> void:
	pass

func onBannerRackMouseEnter() -> void:
	pass

func onBannerRackMouseExit() -> void:
	pass

func onPaintingFinished() -> void:
	pass
	
func moveTowardsPosition(targetPos: Vector2) -> void:
	var delta = get_process_delta_time()
	self.position = self.position.lerp(targetPos, 10.0 * delta)
	
func refreshBanner(isSubmit: bool) -> void:
	var total = 0
	var cells = grid.get_children()
	for i in range(cells.size()):
		if isSubmit and cells[i].get_meta("is_correct_color") == true:
			total += 1
		cells[i].queue_free()
	
	if isSubmit:
		Global.sanity += 15 if total >= targetPaintCells * 0.5 else 5
	
	isDragging = false
	root.currentTool = root.tools.HANDOPEN
	generateGrid()
	totalCellsPainted = 0
	modelSprite.newTexture()
	currentBanner = modelSprite.bannerTexture
	currentBlueprint = bannerToBlueprintDict.get(currentBanner)
	updateTargetPaintCells()
	
	self.position = lastPos + Vector2(0, 1000)
	var bannertween = create_tween()
	bannertween.tween_property(self, "position", lastPos, 2.0)\
		.set_trans(Tween.TRANS_CUBIC)\
		.set_ease(Tween.EASE_OUT)
