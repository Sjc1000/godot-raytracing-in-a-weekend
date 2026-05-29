struct Ray {
	vec3 origin;
	vec3 direction;
	vec3 colour;
};


vec3 at(Ray ray, float t) {
	return ray.origin + t * ray.direction;
}

//Ray get_ray(ivec2 coords) {
	//vec3 direction = normalize(camera.xyz);
	//vec3 position = CAMERA_POSITION_WORLD;
	//Ray ray = Ray(position, direction);
//}

struct Texture {
	bool use_albedo;
	int albedo_index;
};

struct Material {
	vec3 colour;
	vec3 emission_colour;
	float emission_strength;
	float percent_specular;
	float roughness;
	vec3 specular_colour;
	
	Texture tex;
};

struct HitRecord {
	vec3 point;
	vec3 normal;
	Material material;
	float t;
	bool front_face;
	
	float u;
	float v;
};

// outward_normal is assumed to be normalized / have unit length
void set_face_normal(inout HitRecord hit, Ray ray, vec3 outward_normal) {
	hit.front_face = dot(ray.direction, outward_normal) < 0.0;
	hit.normal = hit.front_face ? outward_normal : -outward_normal;
}
