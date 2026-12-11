extends Control

@onready var icon_layer = $IconLayer
@onready var glass_layer = $GlassLayer
@onready var glass_texture_rect = $GlassLayer/Glass

var base_icon_pos = Vector2.ZERO
var base_glass_pos = Vector2.ZERO
var current_tilt = Vector2.ZERO
var glass_launcher = null

func _ready():
	base_icon_pos = icon_layer.position
	base_glass_pos = glass_layer.position
	
	if OS.get_name() == "Android":
		OS.request_permissions()
		
		# 1. محاولة تسجيل الجسر يدوياً (الطريقة المضمونة)
		if Engine.has_singleton("GlassLauncher"):
			glass_launcher = Engine.get_singleton("GlassLauncher")
		else:
			# محاولة تسجيله باستخدام اسم الحزمة الكامل
			var plugin = Engine.get_singleton("org.godotengine.plugin.android.glasslauncher.GlassLauncher")
			if plugin != null:
				glass_launcher = plugin
				Engine.register_singleton("GlassLauncher", plugin)
	
	# إعداد الزجاج
	var tex = load("res://glass_bg.jpg")
	if tex:
		glass_texture_rect.texture = tex
	
	var shader = load("res://liquid_glass.gdshader")
	if shader:
		var mat = ShaderMaterial.new()
		mat.shader = shader
		mat.set_shader_parameter("screen_size", get_viewport().get_visible_rect().size)
		mat.set_shader_parameter("layer_size", glass_texture_rect.size)
		glass_texture_rect.material = mat
	
	populate_real_apps()

func populate_real_apps():
	for child in icon_layer.get_children():
		child.queue_free()
	
	var names = []
	var packages = []
	
	if glass_launcher != null:
		names = glass_launcher.getInstalledAppNames()
		packages = glass_launcher.getInstalledPackages()
	else:
		names = ["App1", "App2", "App3", "App4", "App5", "App6", "App7", "App8"]
		packages = ["com.example.app1", "com.example.app2", "com.example.app3", "com.example.app4", "com.example.app5", "com.example.app6", "com.example.app7", "com.example.app8"]
	
	var screen_size = get_viewport().get_visible_rect().size
	var cols = 4
	var padding_x = screen_size.x / (cols + 1)
	var padding_y = 200.0
	var start_y = 200.0
	
	for i in range(names.size()):
		var r = i / cols
		var c = i % cols
		
		var button = Button.new()
		button.text = names[i]
		button.custom_minimum_size = Vector2(150, 150)
		button.size = Vector2(150, 150)
		
		var sb = StyleBoxFlat.new()
		sb.bg_color = Color(0.2, 0.6, 1, 0.8)
		sb.corner_radius_top_left = 20
		sb.corner_radius_top_right = 20
		sb.corner_radius_bottom_left = 20
		sb.corner_radius_bottom_right = 20
		button.add_theme_stylebox_override("normal", sb)
		
		var pkg = packages[i]
		button.pressed.connect(func(): 
			if glass_launcher != null:
				glass_launcher.launchApp(pkg)
		)
		
		var pos_x = padding_x * (c + 1) - 75
		var pos_y = start_y + r * padding_y
		button.position = Vector2(pos_x, pos_y)
		
		icon_layer.add_child(button)

func _process(delta):
	var gyro = Input.get_gyroscope()
	var target_tilt = Vector2(gyro.y, gyro.x)
	current_tilt = current_tilt.lerp(target_tilt, delta * 10.0)
	
	var glass_offset = current_tilt * 150.0
	var icon_offset = current_tilt * 20.0
	
	if glass_texture_rect.material is ShaderMaterial:
		glass_texture_rect.material.set_shader_parameter("tilt_offset", current_tilt)
	
	glass_layer.position = glass_layer.position.lerp(base_glass_pos + glass_offset, delta * 10.0)
	icon_layer.position = icon_layer.position.lerp(base_icon_pos + icon_offset, delta * 3.0)
