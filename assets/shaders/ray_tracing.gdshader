shader_type spatial;
render_mode unshaded, fog_disabled;

#include "res://assets/shaders/interval.gdshaderinc"
#include "res://assets/shaders/ray.gdshaderinc"
#include "res://assets/shaders/rand.gdshaderinc"

// (position, radius)
uniform vec4 spheres[10];

// (kind, object_index, material_index)
uniform ivec3 objects[10];
uniform vec3 colours[10];

uniform int object_count;

const int MAX_BOUNCE = 10;

const int KIND_SPHERE = 0;


float length_squared(vec3 v) {
	return v.x * v.x + v.y * v.y + v.z * v.z;
}


bool hit_sphere(vec3 center, float radius, Ray ray, Interval interval, inout HitRecord hit) {
	vec3 oc = center - ray.origin;
	float a = length_squared(ray.direction);
	float h = dot(ray.direction, oc);
	float c = length_squared(oc) - radius * radius;
	float discriminant = h * h - a * c;
	
	if (discriminant < 0.0) {
		return false;
	}
	
	float sqrtd = sqrt(discriminant);
	float root = (h - sqrtd) / a;
	if (!interval_surrounds(interval, root)) {
		root = (h + sqrtd) / a;
		if (!interval_surrounds(interval, root)) {
			return false;
		}
	}
	
	hit.t = root;
	hit.point = at(ray, hit.t);
	vec3 outward_normal = (hit.point - center) / radius;
	set_face_normal(hit, ray, outward_normal);
	return true;
}

bool hit_world(Ray ray, Interval interval, inout HitRecord hit) {
	HitRecord temp_rec;
	bool hit_anything = false;
	float closest_so_far = interval.tmax;
	
	for (int i = 0; i < object_count; i++) {
		int kind = objects[i].x;
		int data_ind = objects[i].y;
		int colour_ind = objects[i].z;
		
		if (kind == KIND_SPHERE) {
			vec3 center = spheres[data_ind].xyz;
			float radius = spheres[data_ind].w;
		
			if (hit_sphere(center, radius, ray, Interval(interval.tmin, closest_so_far), temp_rec)) {
				hit_anything = true;
				closest_so_far = temp_rec.t;
				hit = temp_rec;
				hit.colour = colours[colour_ind];
			}
		}
	}
	return hit_anything;
}

vec3 ray_colour(inout uint seed, Ray ray) {
	HitRecord hit;
	Interval interval = interval_default();

	if (hit_world(ray, interval, hit)) {
		return hit.colour;
	}
	
	vec3 normalized = normalize(ray.direction);
	float a = 0.5 * (normalized.y + 1.0);
	return (1.0 - a) * vec3(1.0, 1.0, 1.0) + a * vec3(0.5, 0.7, 1.0);
}


void vertex() {
	POSITION = vec4(VERTEX.xy, 1.0, 1.0);
}

// For later reference. The pixel index can be converted into a gradient using:
// float col = float(index) / (VIEWPORT_SIZE.x * VIEWPORT_SIZE.y);
uint pixel_index(vec2 uv, vec2 size) {
	vec2 coord = (uv.xy * size.xy);
	return uint(coord.y * size.x + coord.x);
}


void fragment() {
	vec2 uv = SCREEN_UV * 2.0 - 1.0;
	vec4 camera = INV_VIEW_MATRIX * INV_PROJECTION_MATRIX * vec4(uv, 0.0, 1.0);
	
	vec3 direction = normalize(camera.xyz);
	vec3 position = CAMERA_POSITION_WORLD;
	Ray ray = Ray(position, direction);
	uint seed = pixel_index(UV, VIEWPORT_SIZE);
	vec3 colour = ray_colour(seed, ray);
	
	ALBEDO = colour;

	//uint index = pixel_index(UV, VIEWPORT_SIZE);
	//uint seed = uint(index);
	//float r = rand(seed);
	//float g = rand(seed);
	//float b = rand(seed);
	//
	//ALBEDO = vec3(r, g, b);
	
}