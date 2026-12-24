extends Node3D

var camera: Camera3D
var truck: Node3D
var target := Vector3(7, 0.6, -18)
var moving := false
var angle := 0.0
var zoom := 32.0
var status: Label
var alarm: Button

func _ready() -> void:
    var sun := DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-55, -35, 0)
    add_child(sun)
    _make_box("Terrain", Vector3(0, -0.3, 0), Vector3(90, 0.5, 90), Color(0.22, 0.38, 0.25))
    _make_box("Hauptstrasse", Vector3(0, 0, 0), Vector3(12, 0.08, 90), Color(0.12, 0.14, 0.16))
    _make_box("Querstrasse", Vector3(0, 0.05, 0), Vector3(90, 0.08, 10), Color(0.12, 0.14, 0.16))
    for x in [-28, -18, 18, 28]:
        for z in [-28, -16, 16, 28]:
            var h := randf_range(5.0, 12.0)
            _make_box("Gebäude", Vector3(x, h / 2.0, z), Vector3(8, h, 8), Color(0.66, 0.68, 0.65))
    _station(Vector3(-23, 0, 0), "FEUERWACHE", Color(0.85, 0.16, 0.08))
    _station(Vector3(23, 0, 0), "POLIZEI", Color(0.12, 0.32, 0.75))
    _station(Vector3(0, 0, 30), "RETTUNG", Color(0.9, 0.82, 0.12))
    _make_box("Einsatzmarker", Vector3(7, 0.35, -18), Vector3(2, 0.7, 2), Color(1, 0.55, 0.05))
    truck = _vehicle(Vector3(-23, 0.6, 4))
    camera = Camera3D.new()
    camera.current = true
    add_child(camera)
    _make_ui()
    _update_camera()

func _make_box(label: String, pos: Vector3, size: Vector3, color: Color) -> MeshInstance3D:
    var node := MeshInstance3D.new()
    node.name = label
    var mesh := BoxMesh.new()
    mesh.size = size
    node.mesh = mesh
    node.position = pos
    var mat := StandardMaterial3D.new()
    mat.albedo_color = color
    node.material_override = mat
    add_child(node)
    return node

func _station(pos: Vector3, label: String, color: Color) -> void:
    _make_box(label, pos + Vector3(0, 1.4, 0), Vector3(10, 2.8, 7), Color(0.72, 0.74, 0.76))
    _make_box(label + " Schild", pos + Vector3(0, 3.0, -3.56), Vector3(5, 0.8, 0.15), color)

func _vehicle(pos: Vector3) -> Node3D:
    var root := Node3D.new()
    root.position = pos
    add_child(root)
    var body := MeshInstance3D.new()
    var mesh := BoxMesh.new()
    mesh.size = Vector3(2.2, 1.0, 3.8)
    body.mesh = mesh
    var mat := StandardMaterial3D.new()
    mat.albedo_color = Color(0.88, 0.12, 0.06)
    body.material_override = mat
    root.add_child(body)
    return root

func _make_ui() -> void:
    var layer := CanvasLayer.new()
    add_child(layer)
    var panel := PanelContainer.new()
    panel.position = Vector2(18, 18)
    panel.custom_minimum_size = Vector2(310, 0)
    layer.add_child(panel)
    var col := VBoxContainer.new()
    panel.add_child(col)
    var heading := Label.new()
    heading.text = "LEITSTELLE 112"
    heading.add_theme_font_size_override("font_size", 24)
    col.add_child(heading)
    var incident := Label.new()
    incident.text = "EINSATZ #001\nVerkehrsunfall – Musterstraße\nPriorität: Hoch"
    col.add_child(incident)
    status = Label.new()
    status.text = "Status: Einsatz wartet auf Alarmierung"
    col.add_child(status)
    alarm = Button.new()
    alarm.text = "Feuerwehr alarmieren"
    alarm.pressed.connect(_dispatch)
    col.add_child(alarm)
    var hint := Label.new()
    hint.text = "Ziehen: Kamera drehen | Scrollen: Zoom"
    col.add_child(hint)

func _dispatch() -> void:
    moving = true
    alarm.disabled = true
    status.text = "Status: Feuerwehr ist unterwegs"

func _process(delta: float) -> void:
    if moving and truck:
        var direction := target - truck.position
        if direction.length() < 0.5:
            moving = false
            status.text = "Status: Fahrzeug eingetroffen – Einsatz läuft"
            alarm.text = "Einsatz läuft"
        else:
            truck.position += direction.normalized() * delta * 7.0
    _update_camera()

func _input(event: InputEvent) -> void:
    if event is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
        angle -= event.relative.x * 0.008
    elif event is InputEventMouseButton and event.pressed:
        if event.button_index == MOUSE_BUTTON_WHEEL_UP:
            zoom = max(12.0, zoom - 2.0)
        elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
            zoom = min(55.0, zoom + 2.0)
    elif event is InputEventScreenDrag:
        angle -= event.relative.x * 0.008
    elif event is InputEventMagnifyGesture:
        zoom = clamp(zoom / event.factor, 12.0, 55.0)

func _update_camera() -> void:
    if camera == null:
        return
    camera.position = Vector3(sin(angle) * zoom, zoom * 0.8, cos(angle) * zoom)
    camera.look_at(Vector3.ZERO, Vector3.UP)
