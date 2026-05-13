shader_type spatial;
render_mode unshaded, fog_disabled;

// (position, radius)
uniform vec4 spheres[10];

uniform int object_count;


struct Ray {
	vec3 origin;
	vec3 direction;
};

struct HitRecord {
	vec3 point;
	vec3 normal;
	float t;
	bool front_face;
};

// outward_normal is assumed to be normalized / have unit length
void set_face_normal(inout HitRecord hit, Ray ray, vec3 outward_normal) {
	hit.front_face = dot(ray.direction, outward_normal) < 0.0;
	hit.normal = hit.front_face ? outward_normal : -outward_normal;
}


vec3 at(Ray ray, float t) {
	return ray.origin + t * ray.direction;
}

float length_squared(vec3 v) {
	return v.x * v.x + v.y * v.y + v.z * v.z;
}


bool hit_sphere(vec3 center, float radius, Ray ray, float tmin, float tmax, inout HitRecord hit) {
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
	if (root <= tmin || tmax <= root) {
		root = (h + sqrtd) / a;
		if (root <= tmin || tmax <= root) {
			return false;
		}
	}
	
	hit.t = root;
	hit.point = at(ray, hit.t);
	vec3 outward_normal = (hit.point - center) / radius;
	set_face_normal(hit, ray, outward_normal);
	return true;
}

bool hit_world(Ray ray, float tmin, float tmax, inout HitRecord hit) {
	HitRecord temp_rec;
	bool hit_anything = false;
	float closest_so_far = tmax;
	
	for (int i = 0; i < object_count; i++) {
		vec3 center = spheres[i].xyz;
		float radius = spheres[i].w;
		
		if (hit_sphere(center, radius, ray, tmin, closest_so_far, temp_rec)) {
			hit_anything = true;
			closest_so_far = temp_rec.t;
			hit = temp_rec;
		}
	}
	return hit_anything;
}

vec3 ray_colour(Ray ray) {
	HitRecord hit;
	float tmin = 0.0;
	float tmax = 1000.0;
	if (hit_world(ray, tmin, tmax, hit)) {
		return 0.5 * (hit.normal + vec3(1.0, 1.0, 1.0));
	}
	
	vec3 normalized = normalize(ray.direction);
	float a = 0.5 * (normalized.y + 1.0);
	return (1.0 - a) * vec3(1.0, 1.0, 1.0) + a * vec3(0.5, 0.7, 1.0);
}


void vertex() {
	POSITION = vec4(VERTEX.xy, 1.0, 1.0);
}


void fragment() {
	
	vec2 uv = SCREEN_UV * 2.0 - 1.0;
	vec4 camera = INV_VIEW_MATRIX * INV_PROJECTION_MATRIX * vec4(uv, 0.0, 1.0);
	
	vec3 direction = normalize(camera.xyz);
	vec3 position = CAMERA_POSITION_WORLD;
	Ray ray = Ray(position, direction);
	vec3 colour = ray_colour(ray);
	
	ALBEDO = colour;
}