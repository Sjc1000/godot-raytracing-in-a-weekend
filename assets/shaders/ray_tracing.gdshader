shader_type spatial;
render_mode unshaded, fog_disabled;


struct Ray {
	vec3 origin;
	vec3 direction;
};


vec3 at(Ray ray, float t) {
	return ray.origin + t * ray.direction;
}

float length_squared(vec3 v) {
	return v.x * v.x + v.y * v.y + v.z * v.z;
}


float hit_sphere(vec3 center, float radius, Ray ray) {
	vec3 oc = center - ray.origin;
	float a = length_squared(ray.direction);
	float h = dot(ray.direction, oc);
	float c = length_squared(oc) - radius * radius;
	float discriminant = h * h - a * c;
	
	if (discriminant < 0.0) {
		return -1.0;
	} else {
		return (h - sqrt(discriminant)) / a;
	}
}


vec3 ray_colour(Ray ray) {
    float t = hit_sphere(vec3(0,0,-1), 0.5, ray);
    if (t > 0.0) {
        vec3 normal = normalize(at(ray, t) - vec3(0,0,-1));
		return 0.5 * vec3(normal.x + 1.0, normal.y + 1.0, normal.z + 1.0);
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