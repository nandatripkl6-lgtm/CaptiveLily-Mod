extends Control

@onready var eased_bar: TextureProgressBar = $EasedBar
@onready var bar: TextureProgressBar = $Bar

var current_boss: Boss = null
var _mob: Node = null
var _tracked_stats: Stats = null
var _tracking := false

func show_boss_hp(boss: Boss) -> void:
    hide_boss_hp()
    if not is_instance_valid(boss):
        return
    current_boss = boss
    _tracked_stats = boss.stats
    if is_instance_valid(_tracked_stats):
        if not _tracked_stats.health_changed.is_connected(update_health):
            _tracked_stats.health_changed.connect(update_health)
        update_health(_tracked_stats.health, _tracked_stats.max_health)
    show()

func update_health(current, max_health) -> void:
    var percentage: float = clampf(float(current) / maxf(1.0, float(max_health)), 0.0, 1.0)
    bar.value = percentage
    create_tween().tween_property(eased_bar, "value", percentage, 0.3)

func hide_boss_hp() -> void:
    _tracking = false
    _mob = null
    if is_instance_valid(_tracked_stats) and _tracked_stats.health_changed.is_connected(update_health):
        _tracked_stats.health_changed.disconnect(update_health)
    _tracked_stats = null
    current_boss = null
    hide()

func track_mob(unit: Node) -> void:
    hide_boss_hp()
    if not is_instance_valid(unit):
        return
    var st: Stats = unit.get("stats") as Stats
    if st == null:
        return
    _mob = unit
    _tracked_stats = st
    _tracking = true
    if not _tracked_stats.health_changed.is_connected(update_health):
        _tracked_stats.health_changed.connect(update_health)
    update_health(st.health, st.max_health)
    show()

func _process(_delta: float) -> void:
    if not _tracking:
        return
    if not is_instance_valid(_mob) or not is_instance_valid(_tracked_stats) or _tracked_stats.health <= 0:
        hide_boss_hp()
