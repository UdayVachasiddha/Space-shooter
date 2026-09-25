class_name RadialProjection25D
extends RefCounted

## True 2.5D Pseudo-3D Perspective Radial Projection System
## Projects virtual 3D coordinates Vector3(x, y, z) onto 2D canvas without 3D nodes.

const VANISHING_POINT: Vector2 = Vector2(640.0, 240.0)
const FOCAL_LENGTH: float = 240.0
const Z_HORIZON: float = 1200.0
const Z_PLAYER: float = 0.0
const Z_CLIP_NEAR: float = -120.0

## Projects a 3D virtual coordinate to 2D screen coordinate & scale
static func project(v_pos: Vector3) -> Dictionary:
	var z = maxf(v_pos.z, -FOCAL_LENGTH + 15.0)
	var scale_factor: float = FOCAL_LENGTH / (FOCAL_LENGTH + z)
	
	var sx: float = VANISHING_POINT.x + (v_pos.x * scale_factor)
	var sy: float = VANISHING_POINT.y + (v_pos.y * scale_factor)
	
	var depth_norm: float = clampf(1.0 - (v_pos.z / Z_HORIZON), 0.0, 1.0)
	
	return {
		"screen_pos": Vector2(sx, sy),
		"scale": scale_factor,
		"depth_factor": depth_norm,
		"is_visible": (v_pos.z > Z_CLIP_NEAR and v_pos.z <= Z_HORIZON + 200.0)
	}

## Reverse projection: Maps a 2D screen position at a given Z plane to 3D virtual position
static func screen_to_virtual(screen_pos: Vector2, target_z: float = 0.0) -> Vector3:
	var z = maxf(target_z, -FOCAL_LENGTH + 15.0)
	var scale_factor: float = FOCAL_LENGTH / (FOCAL_LENGTH + z)
	if scale_factor <= 0.0001:
		return Vector3.ZERO
	var vx: float = (screen_pos.x - VANISHING_POINT.x) / scale_factor
	var vy: float = (screen_pos.y - VANISHING_POINT.y) / scale_factor
	return Vector3(vx, vy, target_z)

## Calculates whether a 3D entity collides with another 3D entity based on depth slice and 2D projected radius
static func check_depth_collision(v1: Vector3, r1: float, v2: Vector3, r2: float, max_depth_delta: float = 75.0) -> bool:
	if absf(v1.z - v2.z) > max_depth_delta:
		return false
	var p1 = project(v1)
	var p2 = project(v2)
	var screen_dist = p1.screen_pos.distance_to(p2.screen_pos)
	var hit_radius = (r1 * p1.scale) + (r2 * p2.scale)
	return screen_dist <= hit_radius
