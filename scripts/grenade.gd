
extends Area2D

@export var fuse_time: float = 1.5
@export var damage: int = 100
@export var explosion_radius: float = 110.0

var velocity := Vector2.ZERO
var gravity_strength: float = 900.0
var landed := false

func setup(direction: Vector2, _source: Node2D = null) -> void:
    velocity = direction.normalized() * 420.0
    velocity.y -= 180.0

func _ready() -> void:
    body_entered.connect(_on_body_entered)
    queue_redraw()

    await get_tree().create_timer(fuse_time).timeout

    if is_inside_tree():
        explode()

func _physics_process(delta: float) -> void:
    if landed:
        return

    velocity.y += gravity_strength * delta
    global_position += velocity * delta
    rotation += 4.0 * delta

func _draw() -> void:
    draw_circle(Vector2.ZERO, 9.0, Color(0.25, 0.32, 0.20))
    draw_circle(Vector2(-2, -2), 3.0, Color(0.55, 0.62, 0.40))

func _on_body_entered(_body: Node2D) -> void:
    landed = true
    velocity = Vector2.ZERO

func explode() -> void:
    var explosion := Polygon2D.new()
    explosion.name = "Explosion"
    explosion.color = Color(1.0, 0.42, 0.08, 0.8)
    var points := PackedVector2Array()
    for i in range(32):
        var angle := TAU * float(i) / 32.0
        points.append(Vector2(cos(angle), sin(angle)) * explosion_radius)
    explosion.polygon = points
    explosion.global_position = global_position
    get_tree().current_scene.add_child(explosion)

    var tween := explosion.create_tween()
    tween.tween_property(explosion, "modulate:a", 0.0, 0.35)
    tween.tween_callback(explosion.queue_free)

    var circle := CircleShape2D.new()
    circle.radius = explosion_radius

    var query := PhysicsShapeQueryParameters2D.new()
    query.shape = circle
    query.transform = Transform2D(0.0, global_position)
    query.collision_mask = collision_mask

    var results := get_world_2d().direct_space_state.intersect_shape(query)

    for result in results:
        var body: Object = result.get("collider")

        if body != null and body.has_method("take_damage"):
            body.take_damage(damage)

    queue_free()
