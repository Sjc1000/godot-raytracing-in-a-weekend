shader_type canvas_item;

#include "ray.gdshaderinc"
#include "interval.gdshaderinc"
#include "rand.gdshaderinc"
#include "world_data.gdshaderinc"
#include "colours.gdshaderinc"


const int FILTER_NONE = 0;
const int FILTER_ACES = 1;


const float RAY_POS_NORMAL_NUDGE = 0.01;
//const float ENVIRONMENT_STRENGTH = 0.33;


uniform int max_bounces = 2;
uniform int num_rays_per_pixel = 1;
uniform int filter = 0;


uniform vec3 camera_position = vec3(0.0, 0.0, 4.0);
uniform mat3 camera_rotation = mat3(1);
uniform float camera_aspect = 2.0;
uniform float camera_vfov = 30.0;
uniform float camera_focus = 2.0;
uniform float camera_exposure = 1.0;
uniform float camera_gamma = 1.0;

//uniform float camera_aperture = 0.005;
//uniform float light_quality = 0.2;


uniform float frame = 1.0;
uniform float sky_energy = 1.0;
uniform vec3 sky_bottom_colour = vec3(1.0, 1.0, 1.0);
uniform vec3 sky_top_colour = vec3(0.5, 0.7, 1.0);


uniform sampler2D SCREEN_TEXTURE : hint_screen_texture;


struct Camera {
	vec3 lookfrom;
	vec3 lookat;
	vec3 vup;
	
	float vfov;
	float aspect;
	float aperture;
	float focus;
};

struct DebugInfo {
	int aabb_intersections;
};



mat3 TBN(vec3 N) {
    float s = sign(sign(N.z) + 0.5);
    float a = -1.0 / (s + N.z);
    float b = N.x * N.y * a;
    vec3 T = vec3(1.0 + s * N.x * N.x * a, s * b, -s * N.x);
    vec3 B = vec3(b, s + N.y * N.y * a, -N.y);
    
    return mat3(T, B, N);
}

vec3 hemispheric_sampling(vec3 n, inout Random rand) {
    float ra = TAU * noise(rand);
    float rb = noise(rand);
    
    float rz = sqrt(rb);
    vec2 v = vec2(cos(ra), sin(ra));
    vec2 rxy = sqrt(1.0 - rb) * v; 
    
    return TBN(n) * vec3(rxy, rz);
}


Ray get_ray(Camera cam, vec2 uv, inout Random rand) {
	float theta = radians(cam.vfov);
	float half_height = tan(theta * 0.5);
	float half_width = cam.aspect * half_height;
	
	vec3 z = normalize(cam.lookfrom - cam.lookat);
	vec3 x = normalize(cross(cam.vup, z));
	vec3 y = cross(z, x);
	
	vec3 hwfx = half_width * cam.focus * x;
	vec3 hhfy = half_height * cam.focus * y;
	vec3 lower_left_corner = cam.lookfrom - hwfx - hhfy - cam.focus * z;
	
	vec3 horizontal = 2.0 * hwfx;
	vec3 vertical = 2.0 * hhfy;
	
	float lens_radius = cam.aperture * 0.5;
	
	vec3 ro = cam.lookfrom;
	vec3 po = lower_left_corner + uv.x * horizontal + uv.y * vertical;
	vec3 rd = normalize(po - ro);
	
	return Ray(ro, rd);
}

float length_squared(vec3 v) {
	return v.x * v.x + v.y * v.y + v.z * v.z;
}

void set_sphere_uv(inout HitRecord hit, vec3 point) {
	float theta = acos(-point.y);
	float phi = atan(-point.x, -point.z) + PI;
	hit.u = phi / (2.0 * PI);
	hit.v = theta / PI;
}

bool hit_sphere(Sphere sphere, Ray ray, Interval interval, inout HitRecord hit) {
	vec3 oc = sphere.center - ray.origin;
	float a = length_squared(ray.direction);
	float h = dot(ray.direction, oc);
	float c = length_squared(oc) - sphere.radius * sphere.radius;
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
	vec3 outward_normal = (hit.point - sphere.center) / sphere.radius;
	set_face_normal(hit, ray, outward_normal);
	set_sphere_uv(hit, outward_normal);
	return true;
}


bool plane_is_interior(float a, float b) {
	Interval unit_interval = Interval(0.0, 1.0);
	
	if (!interval_contains(unit_interval, a) || !interval_contains(unit_interval, b)) {
		return false;
	}
	
	// TODO: Use this in another primitive
	//if ((a > 0.2 && a < 0.8) && (b > 0.2 && b < 0.8)) {
		//return false;
	//}
	

	return true;
}

bool ring_is_interior(Ring ring, float a, float b) {
	float x = (a - 0.5) * 2.0;
	float y = (b - 0.5) * 2.0;
	float s = sqrt(x*x + y*y);
	return s < ring.outer && s > ring.inner;
}

bool tri_is_interior(float a, float b) {
	return (a > 0.0 && b > 0.0 && a + b < 1.0);
}

bool hit_plane(Plane plane, Ray ray, Interval interval, inout HitRecord hit) {
	vec3 n = cross(plane.u, plane.v);
	vec3 normal = normalize(n);
	vec3 w = n / dot(n, n);
	float d = dot(normal, plane.q);
	float denom = dot(normal, ray.direction);
	
	if (abs(denom) < 1e-8) {
		return false;
	}
	
	float t = (d - dot(normal, ray.origin)) / denom;
	if (!interval_contains(interval, t)) {
		return false;
	}
	
	vec3 intersection = at(ray, t);
	vec3 planar_hit_vector = intersection - plane.q;
	float alpha = dot(w, cross(planar_hit_vector, plane.v));
	float beta = dot(w, cross(plane.u, planar_hit_vector));
	
	if (!plane_is_interior(alpha, beta)) {
		return false;
	}
	
	hit.t = t;
	hit.point = intersection;
	hit.u = alpha;
	hit.v = beta;
	set_face_normal(hit, ray, normal);
	return true;
}


bool hit_ring(Ring ring, Ray ray, Interval interval, inout HitRecord hit) {
	vec3 n = cross(ring.plane.u, ring.plane.v);
	vec3 normal = normalize(n);
	vec3 w = n / dot(n, n);
	float d = dot(normal, ring.plane.q);
	float denom = dot(normal, ray.direction);
	
	if (abs(denom) < 1e-8) {
		return false;
	}
	
	float t = (d - dot(normal, ray.origin)) / denom;
	if (!interval_contains(interval, t)) {
		return false;
	}
	
	vec3 intersection = at(ray, t);
	vec3 planar_hit_vector = intersection - ring.plane.q;
	float alpha = dot(w, cross(planar_hit_vector, ring.plane.v));
	float beta = dot(w, cross(ring.plane.u, planar_hit_vector));
	
	if (!plane_is_interior(alpha, beta)) {
		return false;
	}
	if (!ring_is_interior(ring, alpha, beta)) {
		return false;
	}
	
	hit.t = t;
	hit.point = intersection;
	hit.u = alpha;
	hit.v = beta;
	set_face_normal(hit, ray, normal);
	return true;
}


bool hit_tri(Plane plane, Ray ray, Interval interval, inout HitRecord hit) {
	vec3 n = cross(plane.u, plane.v);
	vec3 normal = normalize(n);
	vec3 w = n / dot(n, n);
	float d = dot(normal, plane.q);
	float denom = dot(normal, ray.direction);
	
	if (abs(denom) < 1e-8) {
		return false;
	}
	
	float t = (d - dot(normal, ray.origin)) / denom;
	if (!interval_contains(interval, t)) {
		return false;
	}
	
	vec3 intersection = at(ray, t);
	vec3 planar_hit_vector = intersection - plane.q;
	float alpha = dot(w, cross(planar_hit_vector, plane.v));
	float beta = dot(w, cross(plane.u, planar_hit_vector));
	
	if (!plane_is_interior(alpha, beta)) {
		return false;
	}
	if (!tri_is_interior(alpha, beta)) {
		return false;
	}
	
	hit.t = t;
	hit.u = alpha;
	hit.v = beta;
	hit.point = intersection;
	set_face_normal(hit, ray, normal);
	return true;
}

bool hit_aabb(Interval axis[3], Ray ray, Interval interval, inout HitRecord hit) {
	vec3 origin = ray.origin;
	vec3 dir = ray.direction;
	
	for (int i = 0; i < 3; i++) {
		Interval axi = axis[i];
		float adinv = 1.0 / dir[i];
		
		float t0 = (axi.tmin - origin[i]) * adinv;
		float t1 = (axi.tmax - origin[i]) * adinv;
		
		if (t0 < t1) {
			if (t0 > interval.tmin) { interval.tmin = t0; }
			if (t1 < interval.tmax) { interval.tmax = t1; }
		} else {
			if (t1 > interval.tmin) { interval.tmin = t1; }
			if (t0 < interval.tmax) { interval.tmax = t0; }
		}
		
		if (interval.tmax <= interval.tmin) {
			return false;
		}
	}
	return true;
}


bool hit_triangle_list(int index, int count, Ray ray, Interval interval, inout HitRecord hit) {
	bool hit_anything = false;
	float closest_so_far = interval.tmax;
	HitRecord temp_rec;
	
	for (int i = 0; i < count; i++) {
		Plane triplane = unpack_plane(index);
		Interval closest = Interval(interval.tmin, closest_so_far);
		if (hit_tri(triplane, ray, closest, temp_rec)) {
			hit_anything = true;
			closest_so_far = temp_rec.t;
			hit = temp_rec;
		}
		index += 9;
	}
	return hit_anything;
}


Material material_from_index(int index, int albedo_texture) {
	Material material;
	material.colour = colours[index];
	material.emission_colour = emission_colours[index];
	material.emission_strength = emission_strengths[index];
	material.percent_specular = percent_specular[index];
	material.roughness = roughness[index];
	
	Texture tex = Texture(false, -1);
	
	tex.use_albedo = albedo_texture != -1;
	tex.albedo_index = albedo_texture;
	
	material.tex = tex;
	return material;
}


bool hit_world(Ray ray, Interval interval, inout HitRecord hit) {
	bool hit_anything = false;
	float closest_so_far = interval.tmax;
	HitRecord temp_rec;
	
	for (int i = 0; i < object_count; i += 5) {
		int kind = objects[i];
		int data_ind = objects[i + 1];
		int data_count = objects[i + 2];
		int material_ind = objects[i + 3];
		int albedo_texture_ind = objects[i + 4];
		
		switch (kind) {
			case OBJECT_AABB:
				Interval axis[3] = {
					Interval(aabbs[data_ind], aabbs[data_ind + 1]),
					Interval(aabbs[data_ind + 2], aabbs[data_ind + 3]),
					Interval(aabbs[data_ind + 4], aabbs[data_ind + 5])
				};
				int children_count = material_ind;
				if (!hit_aabb(axis, ray, Interval(interval.tmin, closest_so_far), temp_rec)) {
					i += material_ind * 5;
				}
				break;
			case OBJECT_SPHERE:
				Sphere sphere = unpack_sphere(data_ind);
				if (hit_sphere(sphere, ray, Interval(interval.tmin, closest_so_far), temp_rec)) {
					hit_anything = true;
					closest_so_far = temp_rec.t;
					hit = temp_rec;
					hit.material = material_from_index(material_ind, albedo_texture_ind);
				}
				break;
			case OBJECT_PLANE:
				Plane plane = unpack_plane(data_ind);
				if (hit_plane(plane, ray, Interval(interval.tmin, closest_so_far), temp_rec)) {
					hit_anything = true;
					closest_so_far = temp_rec.t;
					hit = temp_rec;
					hit.material = material_from_index(material_ind, albedo_texture_ind);
				}
				break;
			case OBJECT_RING:
				Ring ring = unpack_ring(data_ind);
				if (hit_ring(ring, ray, Interval(interval.tmin, closest_so_far), temp_rec)) {
					hit_anything = true;
					closest_so_far = temp_rec.t;
					hit = temp_rec;
					hit.material = material_from_index(material_ind, albedo_texture_ind);
				}
				break;
			case OBJECT_TRIANGLE_LIST:
				Interval closest = Interval(interval.tmin, closest_so_far);
				if (hit_triangle_list(data_ind, data_count, ray, closest, temp_rec)) {
					hit_anything = true;
					closest_so_far = temp_rec.t;
					hit = temp_rec;
					hit.material = material_from_index(material_ind, albedo_texture_ind);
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
	return (1.0 - a) * sky_bottom_colour + a * sky_top_colour;
}

vec3 ray_colour(inout Random rand, Ray ray) {
	vec3 colour = vec3(0.0);
	vec3 throughput = vec3(1.0);
	
	for (int i = 0; i <= max_bounces; i++) {
		HitRecord hit;
		Interval interval = interval_default();
		
		if (!hit_world(ray, interval, hit)) {
			colour += environment_light(ray) * throughput * sky_energy;
			break;
		}
		
		ray.origin = at(ray, hit.t) + hit.normal * RAY_POS_NORMAL_NUDGE;
		
		Material material = hit.material;
		float do_specular = noise(rand) < material.percent_specular ? 1.0 : 0.0;
		
		vec3 diffuse_dir = hemispheric_sampling(hit.normal, rand);
		vec3 specular_dir = reflect(ray.direction, hit.normal);
		specular_dir = normalize(mix(specular_dir, diffuse_dir, material.roughness));
		
		ray.direction = mix(diffuse_dir, specular_dir, do_specular);
		//ray.direction = normalize(hit.normal + rand_unit_vector_wang(seed));
		//ray.direction = rand_hemisphere_direction(seed, hit.normal);
		
		
		vec3 emission = material.emission_colour * material.emission_strength;
		colour += emission * throughput;
		
		if (material.tex.use_albedo) {
			vec4 texture_colour = texture(textures[material.tex.albedo_index], vec2(hit.u, 1.0 - hit.v));
			throughput *= texture_colour.rgb * material.colour;
		} else {
			throughput *= material.colour; // mix(material.colour, material.specular_colour, do_specular);
		}
		
		// Russian Roulette exit early chance
		float p = max(throughput.r, max(throughput.g, throughput.b));
		if (noise(rand) > p) {
			break;
		}
		
		throughput *= 1.0 / p;
	}
	
	return colour;
}



vec3 sample(Camera cam, vec2 uv, float pixradius, inout Random rand) {
	vec3 output = vec3(0.0);
	float strength = 1.0 / float(num_rays_per_pixel);
	for (int i = 0; i < num_rays_per_pixel; i++) {
		Ray ray = get_ray(cam, uv, rand);
		output += ray_colour(rand, ray) * strength;
	}
	return output;
}


void fragment() {
	vec2 uv = vec2(UV.x, 1.0 - UV.y);
	
	vec3 lookfrom = camera_position;
	vec3 direction = camera_rotation * vec3(0, 0, -1);
	vec3 lookat = lookfrom + direction;
	
	Camera cam;
	cam.lookfrom = lookfrom;
	cam.lookat = lookat;
	cam.aspect = camera_aspect;
	cam.vfov = camera_vfov;
	cam.vup = vec3(0, 1, 0);
	cam.focus = camera_focus;
	
	Random rand;
	rand.seed = hash(vec3(uv, TIME));
	
	float pixradius = 0.5 * min(SCREEN_PIXEL_SIZE.x, SCREEN_PIXEL_SIZE.y);

	vec3 colour = sample(cam, uv, pixradius, rand);
	colour *= camera_exposure;
	colour = pow(colour, vec3(1.0 / camera_gamma));
	
	switch (filter) {
		case FILTER_NONE:
			colour = clamp(colour, 0.0, 1.0);
			break;
		case FILTER_ACES:
			colour = ACESFilm(colour);
			break;
	}
	
	vec3 old = srgb_to_linear(texture(SCREEN_TEXTURE, SCREEN_UV).rgb);
	vec3 mixed = linear_to_srgb(mix(old, colour, 1.0 / max(1.0, frame)));

	COLOR = vec4(mixed, 1.0);
}
