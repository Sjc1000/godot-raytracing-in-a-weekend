// Based on Sebastian Lagues video on ray tracing.
// https://www.youtube.com/watch?v=Qz0KTGYJtUk
float rand(inout uint seed) {
	seed = seed * uint(747796405) + uint(2891336453);
	uint result = ((seed >> ((seed >> uint(28)) + uint(4))) ^ seed) * uint(277803737);
	result = (result >> uint(22)) ^ result;
	return float(result) / 4294967295.0;
}


uint wang_hash(inout uint seed)
{
    seed = uint(seed ^ uint(61)) ^ uint(seed >> uint(16));
    seed *= uint(9);
    seed = seed ^ (seed >> uint(4));
    seed *= uint(0x27d4eb2d);
    seed = seed ^ (seed >> uint(15));
    return seed;
}
 
float rand_wang(inout uint seed)
{
    return float(wang_hash(seed)) / 4294967296.0;
}

vec3 rand_unit_vector_wang(inout uint seed)
{
    float z = rand_wang(seed) * 2.0f - 1.0f;
    float a = rand_wang(seed) * PI * 2.0;
    float r = sqrt(1.0f - z * z);
    float x = r * cos(a);
    float y = r * sin(a);
    return vec3(x, y, z);
}


float rand_normal_dist(inout uint seed) {
	float theta = 2.0 * PI * rand_wang(seed);
	float rho = sqrt(-2.0 * log(rand_wang(seed)));
	return rho * cos(theta);
}

vec3 rand_unit_vector(inout uint seed) {
	float x = rand_normal_dist(seed);
	float y = rand_normal_dist(seed);
	float z = rand_normal_dist(seed);
	return normalize(vec3(x, y, z));
}

struct Random {
	float seed;
	float value;
};

float hash(vec3 x) {
    uvec3 p = floatBitsToUint(x);
    p = 1103515245U * ((p.xyz >> 1U) ^ (p.yzx));
    uint h32 = 1103515245U * ((p.x ^ p.z) ^ (p.y >> 3U));
    uint n = h32 ^ (h32 >> 16U);
    return float(n) * (1.0 / float(0x7fffffff));
}


float noise(inout Random r) {
    r.value = fract(sin(r.seed++)*43758.5453123);
    return r.value;
}

vec3 rand_unit_vector(inout Random seed) {
	float x = noise(seed);
	float y = noise(seed);
	float z = noise(seed);
	return normalize(vec3(x, y, z));
}

vec3 rand_hemisphere_direction(inout uint seed, vec3 normal) {
	vec3 dir = rand_unit_vector(seed);
	if (dot(dir, normal) > 0.0) {
		return dir;
	} else {
		return -dir;
	}
	//return dir * sign(dot(normal, dir));
}

float rand_range(inout uint seed, float min, float max) {
	return min + (max - min) * rand(seed);
}


vec2 rand_sample_square(inout uint seed) {
	return vec2(rand(seed) - 0.5, rand(seed) - 0.5);
}

vec3 rand_vec(inout uint seed, float min, float max) {
	return vec3(
		rand_range(seed, min, max),
		rand_range(seed, min, max),
		rand_range(seed, min, max)
		);
}



// Gold Noise ©2015 dcerisano@standard3d.com
// - based on the Golden Ratio
// - uniform normalized distribution
// - fastest static noise generator function (also runs at low precision)
// - use with indicated fractional seeding method. 

const float PHI = 1.61803398874989484820459;  // Φ = Golden Ratio   

float gold_noise(in vec2 xy, in float seed){
       return fract(tan(distance(xy*PHI, xy)*seed)*xy.x);
}



// https://thebookofshaders.com/10/
float random (vec2 st) {
    return fract(sin(dot(st.xy, vec2(12.9898,78.233)))* 43758.5453123);
}
