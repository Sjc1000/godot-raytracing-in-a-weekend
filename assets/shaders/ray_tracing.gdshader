shader_type spatial;
render_mode unshaded, fog_disabled;

#include "res://assets/shaders/interval.gdshaderinc"
#include "res://assets/shaders/ray.gdshaderinc"
#include "res://assets/shaders/rand.gdshaderinc"

const int MAX_BOUNCE = 2;
const int NUM_RAYS_PER_PIXEL = 1;

const float RAY_POS_NORMAL_NUDGE = 0.001;

const vec3 SUN_DIRECTION = vec3(1.0, 1.0, 0.0);
//const float SUN_FOCUS = 0.5;
//const float SUN_INTENSITY = 0.5;
//const vec3 SKY_COLOUR_HORIZON = vec3(1.0, 0.0, 0.0);
//const vec3 SKY_COLOUR_ZENITH = vec3(0.0, 0.0, 1.0);

uniform bool pause = false;

const int OBJECT_SPHERE = 0;
const int OBJECT_PLANE = 1;

const int MATERIAL_LAMBERTIAN = 0;
const int MATERIAL_METAL = 1;
const int MATERIAL_EMISSIVE = 2;

const int MAX_OBJECT_COUNT = 256;


// [(position, radius), ...]
uniform vec4 spheres[MAX_OBJECT_COUNT];

// These values are packed into a flat array.
// [q, u, v, ...]
uniform vec3 planes[MAX_OBJECT_COUNT * 3];

// (object_kind, object_index, material_index, material_kind)
uniform ivec4 objects[MAX_OBJECT_COUNT];
uniform int object_count;

uniform vec3 colours[MAX_OBJECT_COUNT];
uniform vec3 emission_colours[MAX_OBJECT_COUNT];
uniform float emission_strengths[MAX_OBJECT_COUNT];

//uniform sampler2D previous;
uniform sampler2D screen : hint_screen_texture;
uniform int rendered_frames = 1;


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


bool plane_is_interior(float a, float b, inout HitRecord hit) {
	Interval unit_interval = Interval(0.0, 1.0);
	
	if (!interval_contains(unit_interval, a) || !interval_contains(unit_interval, b)) {
		return false;
	}
	
	hit.u = a;
	hit.v = b;
	return true;
}

bool hit_plane(vec3 q, vec3 u, vec3 v, vec3 w, vec3 normal, float d, Ray ray, Interval interval, inout HitRecord hit) {
	float denom = dot(normal, ray.direction);
	
	if (abs(denom) < 1e-8) {
		return false;
	}
	
	float t = (d - dot(normal, ray.origin)) / denom;
	if (!interval_contains(interval, t)) {
		return false;
	}
	
	vec3 intersection = at(ray, t);
	vec3 planar_hit_vector = intersection - q;
	float alpha = dot(w, cross(planar_hit_vector, v));
	float beta = dot(w, cross(u, planar_hit_vector));
	
	if (!plane_is_interior(alpha, beta, hit)) {
		return false;
	}
	
	hit.t = t;
	hit.point = intersection;
	set_face_normal(hit, ray, normal);
	return true;
}



Material material_from_index(int index) {
	Material material;
	material.colour = colours[index];
	material.emission_colour = emission_colours[index];
	material.emission_strength = emission_strengths[index];
	return material;
}

bool hit_world(Ray ray, Interval interval, inout HitRecord hit) {
	bool hit_anything = false;
	float closest_so_far = interval.tmax;
	HitRecord temp_rec;
	
	for (int i = 0; i < object_count; i++) {
		int kind = objects[i].x;
		int data_ind = objects[i].y;
		int material_ind = objects[i].z;
		
		switch (kind) {
			case OBJECT_SPHERE:
				vec3 center = spheres[data_ind].xyz;
				float radius = spheres[data_ind].w;
				if (hit_sphere(center, radius, ray, Interval(interval.tmin, closest_so_far), temp_rec)) {
					hit_anything = true;
					closest_so_far = temp_rec.t;
					hit = temp_rec;
					hit.material = material_from_index(material_ind);
				}
				break;
			case OBJECT_PLANE:
				vec3 q = planes[data_ind];
				vec3 u = planes[data_ind + 1];
				vec3 v = planes[data_ind + 2];
				vec3 n = cross(u, v);
				vec3 normal = normalize(n);
				vec3 w = n / dot(n, n);
				float d = dot(normal, q);
				if (hit_plane(q, u, v, w, normal, d, ray, Interval(interval.tmin, closest_so_far), temp_rec)) {
					hit_anything = true;
					closest_so_far = temp_rec.t;
					hit = temp_rec;
					hit.material = material_from_index(material_ind);
				}
				break;
		};
	}
	return hit_anything;
}


    //vec3 unit_direction = unit_vector(r.direction());
    //auto a = 0.5*(unit_direction.y() + 1.0);
    //return (1.0-a)*color(1.0, 1.0, 1.0) + a*color(0.5, 0.7, 1.0);
vec3 environment_light(Ray ray) {
	vec3 unit_direction = normalize(ray.direction);
	float a = 0.5 * (unit_direction.y + 1.0);
	return vec3(0.5, 0.7, 1.0);
}

bool near_zero(vec3 v) {
	float s = 1e-8;
	return (abs(v.x) < s) && (abs(v.y) < s) && (abs(v.z) < s);
}



vec3 ray_colour(inout uint seed, Ray ray) {
	vec3 colour = vec3(0.0);
	vec3 throughput = vec3(1.0);
	
	for (int i = 0; i <= MAX_BOUNCE; i++) {
		HitRecord hit;
		Interval interval = interval_default();
		
		if (!hit_world(ray, interval, hit)) {
			colour += environment_light(ray) * throughput;
			break;
		}
		
		ray.origin = at(ray, hit.t) + hit.normal * RAY_POS_NORMAL_NUDGE;
		//ray.direction = normalize(hit.normal + rand_unit_vector_wang(seed));
		ray.direction = rand_hemisphere_direction(seed, hit.normal);
		
		Material material = hit.material;
		
		vec3 emission = material.emission_colour * material.emission_strength;
		colour += emission * throughput;
		throughput *= material.colour;
		
		//float p = max(throughput.r, max(throughput.g, throughput.b));
		//throughput *= 1.0 / p;
		//return material.colour;
	}
	
	return colour;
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

// Paniq's ACES fitted from https://github.com/TheRealMJP/BakingLab/blob/master/BakingLab/ACES.hlsl
vec3 ACESFitted(vec3 color) {
	// sRGB => XYZ => D65_2_D60 => AP1 => RRT_SAT
    color *= mat3(
       vec3( 0.59719, 0.35458, 0.04823),
       vec3( 0.07600, 0.90834, 0.01566),
       vec3( 0.02840, 0.13383, 0.83777)
    );
    // Apply RRT and ODT
    vec3 a = color * (color + 0.0245786) - 0.000090537;
    vec3 b = color * (0.983729 * color + 0.4329510) + 0.238081;
    color  = a / b;
	// ODT_SAT => XYZ => D60_2_D65 => sRGB
    color *= mat3(
        vec3( 1.60475, -0.53108, -0.07367),
        vec3(-0.10208,  1.10813, -0.00605),
        vec3(-0.00327, -0.07276,  1.07602)
    );
    // Clamp to [0, 1]
    return clamp(color, 0.0, 1.0);
}

void fragment() {
	
		vec2 uv = SCREEN_UV * 2.0 - 1.0;

		mat4 projection = INV_PROJECTION_MATRIX;
		mat4 view = INV_VIEW_MATRIX;
		
		uint seed = pixel_index(UV, VIEWPORT_SIZE) + uint(rendered_frames) * uint(719393);
		
		vec3 total_light = vec3(0.0);
		float sample_scale = 1.0 / float(NUM_RAYS_PER_PIXEL);
		
		for (int i = 0; i < NUM_RAYS_PER_PIXEL; i++) {
			mat4 jittered_projection = add_jitter_offset(projection, rand_sample_square(seed) * 0.002);
			//mat4 jittered_view = add_jitter_offset(view, rand_sample_square(seed));
			//vec4 camera = jittered_view * projection * vec4(uv, 0.0, 1.0);
			vec4 camera = view * projection * vec4(uv, 0.0, 1.0);
			vec3 direction = normalize(camera.xyz);
			vec3 position = CAMERA_POSITION_WORLD;
			
			Ray ray = Ray(position, direction, vec3(1.0));
			
			total_light += ray_colour(seed, ray) * sample_scale;
			//total_light = min(total_light, vec3(1.0));
		}
		
		
		vec3 new = ACESFitted(total_light);
		vec3 old = texture(screen, SCREEN_UV).rgb;

		vec3 avg = mix(old, new, 1.0 / float(rendered_frames));
		ALBEDO = avg;
		//ALPHA = 1.0;

		
		//float weight = 1.0 / float(rendered_frames + 1);
		//vec3 average = old * (1.0 - weight) + new * weight;
		//ALBEDO = clamp(average, vec3(0.0), vec3(1.0));
		//ALPHA = 1.0;

}