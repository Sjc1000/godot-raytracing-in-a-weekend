const int MAX_OBJECT_COUNT = 100;
const int MAX_DATA_COUNT = 20000;
const int MAX_MATERIAL_COUNT = 100;
const int MAX_TEXTURE_COUNT = 32;


// Kinds
const int OBJECT_SPHERE = 0;
const int OBJECT_PLANE = 1;
const int OBJECT_AABB = 2;
const int OBJECT_TRIANGLE_LIST = 3;
const int OBJECT_RING = 4;


uniform int object_count;

// (object_kind, data_index, data_count, material_index, albedo_texture_index)
uniform int objects[MAX_OBJECT_COUNT * 5];

// Spheres: [vec3 position, float radius, ...]
// Planes: [vec3 q, vec3 u, vec3 v, ...]
// TriangleList: [vec3 q, vec3 u, vec3 v, ...]
uniform float data[MAX_DATA_COUNT];

// [xmin, xmax, ymin, ymax, zmin, zmax, ...]
uniform float aabbs[MAX_OBJECT_COUNT * 6];


uniform vec3 colours[MAX_MATERIAL_COUNT];
uniform vec3 emission_colours[MAX_MATERIAL_COUNT];
uniform float emission_strengths[MAX_MATERIAL_COUNT];
uniform float percent_specular[MAX_MATERIAL_COUNT];
uniform float roughness[MAX_MATERIAL_COUNT];
uniform sampler2D textures[MAX_TEXTURE_COUNT] : source_color;


struct Sphere {
	vec3 center;
	float radius;
};

struct Plane {
	vec3 q;
	vec3 u;
	vec3 v;
};

struct Ring {
	float inner;
	float outer;
	Plane plane;
};

Sphere unpack_sphere(int i) {
	Sphere sphere;
	sphere.center = vec3(data[i], data[i + 1], data[i + 2]);
	sphere.radius = data[i + 3];
	return sphere;
}

Plane unpack_plane(int i) {
	Plane plane;
	plane.q = vec3(data[i], data[i + 1], data[i + 2]);
	plane.u = vec3(data[i + 3], data[i + 4], data[i + 5]);
	plane.v = vec3(data[i + 6], data[i + 7], data[i + 8]);
	return plane;
}

Ring unpack_ring(int i) {
	Ring ring;
	ring.inner = data[i];
	ring.outer = data[i + 1];
	ring.plane = unpack_plane(i + 2);
	return ring;
}