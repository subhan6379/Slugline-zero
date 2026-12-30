
extends Area2D

@export var fuse_time: float = 2.0
@export var damage: int = 100
@export var explosion_radius: float = 110.0

var velocity := Vector2.ZERO
var gravity := 900.0
var shooter: Node2D = null

func setup(direction: Vector2, source: Node2D = null) -> void:
    shooter = source
    velocity = direction.normalized() * 420.0
    velocity.y -= 180.0

func _ready() -> void:
    body_entered.connect(_on_body_entered)
    queue_redraw()

    await get_tree().create_timer(fuse_time).timeout

    if is_inside_tree():
        explode()

func _physics_process(delta: float) -> void:
    velocity.y += gravity * delta
    global_position += velocity * delta
    rotation += 4.0 * delta

func _draw() -> void:
    draw_circle(Vector2.ZERO, 9.0, Color(0.25, 0.32, 0.20))
    draw_circle(Vector2(-2, -2), 3.0, Color(0.55, 0.62, 0.40))

func _on_body_entered(_body: Node2D) -> void:
    velocity.y = minf(velocity.y, -100.0)
    velocity.x *= 0.65

func explode() -> void:
    var circle := CircleShape2D.new()
    circle.radius = explosion_radius

    var query := PhysicsShapeQueryParameters2D.new()
    query.shape = circle
    query.transform = Transform2D(0.0, global_position)
    query.collision_mask = collision_mask

    if shooter != null and is_instance_valid(shooter):
        query.exclude = [shooter.get_rid()]

    var results := get_world_2d().direct_space_state.intersect_shape(query)

    for result in results:
        var body = result.get("collider")

        if body != null and body.has_method("take_damage"):
            body.take_damage(damage)

    queue_free()
