shader_type spatial;
render_mode unshaded, fog_disabled;

#include "res://assets/shaders/interval.gdshaderinc"
#include "res://assets/shaders/ray.gdshaderinc"
#include "res://assets/shaders/rand.gdshaderinc"

const int MAX_BOUNCE = 2;
const int NUM_RAYS_PER_PIXEL = 2;

const vec3 SUN_DIRECTION = vec3(1.0, 1.0, 0.0);
//const float SUN_FOCUS = 0.5;
//const float SUN_INTENSITY = 0.5;
//const vec3 SKY_COLOUR_HORIZON = vec3(1.0, 0.0, 0.0);
//const vec3 SKY_COLOUR_ZENITH = vec3(0.0, 0.0, 1.0);


const int OBJECT_SPHERE = 0;

const int MATERIAL_LAMBERTIAN = 0;

// (position, radius)
uniform vec4 spheres[10];

// (kind, object_index, material_index, material_kind)
uniform ivec3 objects[10];
uniform int object_count;

uniform vec3 colours[10];
uniform vec3 emission_colours[10];
uniform float emission_strengths[10];

uniform sampler2D previous;
uniform int rendered_frames;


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
		int material_ind = objects[i].z;
		int material_kind = MATERIAL_LAMBERTIAN;
		// int material_kind = objects[i].w;
		
		if (kind == OBJECT_SPHERE) {
			vec3 center = spheres[data_ind].xyz;
			float radius = spheres[data_ind].w;
		
			if (hit_sphere(center, radius, ray, Interval(interval.tmin, closest_so_far), temp_rec)) {
				hit_anything = true;
				closest_so_far = temp_rec.t;
				hit = temp_rec;
				hit.material_kind = material_kind;
				hit.material_index = material_ind;
			}
		}
	}
	return hit_anything;
}

vec3 environment_light(Ray ray) {
	return vec3(1.0, 1.0, 1.0);
}

bool near_zero(vec3 v) {
	float s = 1e-8;
	return (abs(v.x) < s) && (abs(v.y) < s) && (abs(v.z) < s);
}

bool scatter_lambertian(inout Ray ray, inout Ray scatter, inout HitRecord hit, inout vec3 attenutation, inout vec3 emitted, inout uint seed) {
	scatter.origin = hit.point;
	scatter.direction = hit.normal + rand_direction(seed);
	//scatter.direction = rand_hemisphere_direction(seed, hit.normal);
	if (near_zero(scatter.direction)) {
		scatter.direction = hit.normal;
	}
	attenutation = colours[hit.material_index];
	emitted = emission_colours[hit.material_index] * emission_strengths[hit.material_index];
	return true;
}

bool scatter_ray(inout Ray ray, inout Ray scatter, inout HitRecord hit, inout vec3 attenuation, inout vec3 emitted, uint seed) {
	switch (hit.material_kind) {
		case MATERIAL_LAMBERTIAN:
			return scatter_lambertian(ray, scatter, hit, attenuation, emitted, seed);
	}
}

vec3 ray_colour(inout uint seed, Ray ray) {
	vec3 ray_colour = vec3(1.0);
	vec3 incoming_light = vec3(0.0);
	
	for (int i = 0; i <= MAX_BOUNCE; i++) {
		HitRecord hit;
		Interval interval = interval_default();
		
		if (hit_world(ray, interval, hit)) {
			vec3 attenuation;
			vec3 emitted;
			Ray scatter;
			scatter_ray(ray, scatter, hit, attenuation, emitted, seed);
			
			ray = scatter;
			incoming_light += emitted * ray_colour;
			ray_colour *= attenuation;
		} else {
			break;
		}
	}

	return incoming_light;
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

	
	// From godot docs
	//void Projection::add_jitter_offset(const Vector2 &p_offset) {
	//columns[3][0] += p_offset.x;
	//columns[3][1] += p_offset.y;
//}
mat4 add_jitter_offset(mat4 matrix, vec2 offset) {
	matrix[3][0] += offset.x;
	matrix[3][1] += offset.y;
	return matrix;
}


void fragment() {
	vec2 uv = SCREEN_UV * 2.0 - 1.0;

	mat4 projection = INV_PROJECTION_MATRIX;
	mat4 view = INV_VIEW_MATRIX;
	
	uint seed = pixel_index(UV, VIEWPORT_SIZE) + uint(rendered_frames) * uint(TIME * 100.0);
	
	vec3 total_light = vec3(0.0);
	float sample_scale = 1.0 / float(NUM_RAYS_PER_PIXEL);
	
	for (int i = 0; i < NUM_RAYS_PER_PIXEL; i++) {
		mat4 jittered_projection = add_jitter_offset(projection, rand_sample_square(seed) * 0.002);
		//mat4 jittered_view = add_jitter_offset(view, rand_sample_square(seed));
		//vec4 camera = jittered_view * projection * vec4(uv, 0.0, 1.0);
		vec4 camera = view * jittered_projection * vec4(uv, 0.0, 1.0);
		vec3 direction = normalize(camera.xyz);
		vec3 position = CAMERA_POSITION_WORLD;
		
		Ray ray = Ray(position, direction);
		
		total_light += ray_colour(seed, ray) * sample_scale;
	}
	
	vec4 new = vec4(total_light, 1.0);
	vec4 old = texture(previous, SCREEN_UV.xy);
	
	float weight = 200.0 / float(rendered_frames);
	vec4 average = old * (200.0 - weight) + new * weight;
	
	//ALBEDO = new.rgb;
	ALBEDO = average.rgb;
	//ALPHA = average.a;
}