extends "res://Scripts/Camera/LandscapeFlight.gd"

const Ground = preload("res://Scripts/World/RandomLandscapeGround.gd")
const Flora = preload("res://Scripts/Vegetation/RandomLandscapeFlora.gd")
const PanelUI = preload("res://Scripts/UI/RandomLandscapePanel.gd")
const LIGHTS := [
    [Vector3(-23,-124,0),"ffcf91","abc5e9","ffdca3","86beda",0.99],
    [Vector3(-46,-36,0),"ffe7ba","b2cbf2","f5f0d9","369de5",0.89],
    [Vector3(-12,-152,0),"ffac61","aa9bdb","ffb179","865a94",1.18]]
var land := Ground.new()
var flora: Flora
var recipe := {}
var env := Environment.new()
var sky := ShaderMaterial.new()
var orbit := Vector2(0.32,0.49)
var distance := 88.0
var generation_ms := 0.0
var stats_since := 0
var stats_frames := 0
@onready var panel: PanelUI = $Panel

func _ready():
    $World.environment = env
    env.background_mode = Environment.BG_SKY
    env.sky = Sky.new()
    sky.shader = preload("res://Shaders/Sky/ForestSky.gdshader")
    env.sky.sky_material = sky
    env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    env.ambient_light_energy = 0.48
    env.fog_enabled = true
    env.fog_mode = Environment.FOG_MODE_DEPTH
    env.fog_depth_begin = 20
    env.fog_depth_end = 285
    env.fog_depth_curve = 1.7
    env.fog_density = 0.94
    env.fog_sky_affect = 0.0
    add_child(land)
    panel.generate.connect(generate)
    generate(panel.values())

func generate(next: Dictionary):
    var started := Time.get_ticks_usec()
    var rebuild := false
    for key in ["version","seed","terrain","relief","water","biome","roughness"]:
        if recipe.get(key)!=next[key]: rebuild = true
    if next.terrain==Ground.Terrain.MIXED:
        for key in PanelUI.MIX_DEFAULTS:
            if recipe.get(key)!=next[key]: rebuild = true
    if rebuild: land.build(next)
    var scatter := rebuild
    for key in ["trees","forest_width","density","flora_seed","grass","cluster","rocks",
            "coverage","patch_size","crown","variation","shrubs"]:
        if recipe.get(key)!=next[key]: scatter = true
    if scatter:
        if flora: flora.free()
        flora = Flora.new()
        add_child(flora)
        flora.build(land,next)
    recipe = next.duplicate()
    var label: String = Ground.NAMES[land.layout]
    if land.mixed and next.crossing:
        label += " · 已建渡口" if land.crossing else " · 无合适渡口"
    panel.report(flora.sites.size(),flora.tree_target,label)
    var light: Array = LIGHTS[recipe.time]
    $Sun.rotation_degrees = light[0]
    $Sun.light_color = Color(light[1])
    $Sun.light_energy = light[5]
    env.ambient_light_color = Color(light[2])
    env.fog_light_color = Color(light[3]).lerp(Color(light[2]),0.68).darkened(0.08)
    sky.set_shader_parameter("high",Color(light[4]))
    sky.set_shader_parameter("low",Color(light[3]))
    sky.set_shader_parameter("ivory",Color(light[3]).lightened(0.3))
    land.set_sky(Color(light[4]).lerp(Color(light[3]),0.4))
    frame()
    flora.update_view(camera.position)
    if scatter:
        generation_ms = (Time.get_ticks_usec()-started)*0.001
        reset_stats()

func frame():
    if flying: return
    var focus := Vector3(0,maxf(land.site(0,0).y,land.water_at(0))+2.5,0)
    var eye := focus+Vector3(0,sin(orbit.y),cos(orbit.y)).rotated(Vector3.UP,orbit.x)*distance
    eye.y = maxf(eye.y,maxf(land.site(eye.x,eye.z).y,land.water_at(eye.z))+1.5)
    camera.look_at_from_position(eye,focus)

func _process(delta: float):
    if flying and not panel.editing(): super._process(delta)
    flora.update_view(camera.position)
    if not $Performance.visible: return
    stats_frames += 1
    var elapsed := Time.get_ticks_usec()-stats_since
    if elapsed<350000: return
    var ms := elapsed*0.001/stats_frames
    $Performance/Stats.text = ("%.0f FPS     %.2f ms / 帧\n绘制调用  %d    图元  %.2f M\n" +
        "树木  %d    近景  %d    投影  %d\n地被  %d    林地  %d 米\n上次重建  %.1f ms") % [
        1000.0/ms,ms,RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME),
        RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)/1000000.0,
        flora.sites.size(),flora.near_count,flora.shadow_count,flora.cover_count,recipe.forest_width,generation_ms]
    reset_stats()

func reset_stats():
    stats_since = Time.get_ticks_usec()
    stats_frames = 0

func help_text():
    $Help.visible = flying and panel.visible
    $Help.text = "飞行 %.1f 米/秒   ·   右键转向   中键平移   滚轮调速\nWASD 移动   Q/E 降升   Shift 加速   C/Esc 返回" % fly_speed

func _unhandled_input(event: InputEvent):
    if event is InputEventKey and event.pressed and not event.echo:
        if panel.editing(): return
        match event.keycode:
            KEY_F3:
                $Performance.visible = not $Performance.visible
                reset_stats()
                return
            KEY_N: panel.reroll()
            KEY_H: panel.visible = not panel.visible
            KEY_C: flying = not flying
            KEY_ESCAPE: flying = false
            KEY_R:
                flying = false
                orbit = Vector2(0.32,0.49)
                distance = 88.0
            _: return
        if not flying: release_look()
        help_text()
        frame()
    elif flying: fly_input(event)
    elif event is InputEventMouseMotion and event.button_mask & MOUSE_BUTTON_MASK_LEFT:
        orbit.x -= event.relative.x*0.006
        orbit.y = clampf(orbit.y+event.relative.y*0.005,0.06,1.49)
        frame()
    elif event is InputEventMouseButton and event.pressed:
        if event.button_index not in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]: return
        distance = clampf(distance*(0.9 if event.button_index==MOUSE_BUTTON_WHEEL_UP else 1.1),9,210)
        frame()
