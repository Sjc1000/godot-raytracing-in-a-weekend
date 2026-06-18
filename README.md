# Godot Ray Tracing in a Weekend

A Godot based ray tracer that uses scenes for objects / camera / environment / etc.

![Screenshot_2026-06-16_08-47-43.png](https://cdn.imgtree.co/images/-33a53m6.png)


# Scene support

A list of things the ray tracer loads from scenes.

Not every property is / will be supported, I am not aiming for 100% support.


- `Camera3D` with `current` will use `global_transform.origin`, `global_transform.basis` and `fov`.

- `MeshInstance3D` support:
    - `SphereMesh` as spheres. `SphereMesh.radius` is used as radius.
    - `PlaneMesh` as planes. Supports all `PlaneMesh.Orientation`s. Uses `PlaneMesh.size` to calculate corner positions.
    - `PlaneMesh` based 2D primitives:
        - `RaytraceRing` creates a ring based on `RaytraceRing.inner` and `RaytraceRing.outer` properties.
    - `BoxMesh` are converted to 6 planes.
    - All other `Mesh` are converted to triangles via `Mesh.get_faces()`.

- `StandardMaterial3D` support:
    - `StandardMaterial3D.albedo_color` is colour.
    - `StandardMaterial3D.emission` is emissive colour.
    - `StandardMaterial3D.emission_energy_multiplier` is emissive colour strength.
    - `StandardMaterial3D.metallic` is percent specular.
    - `StandardMaterial3D.roughness` is roughness.
    - `StandardMaterial3D.albedo_texture` is colour from texture. (Though this needs some work.)

- `WorldEnvironment` support is very basic:
    - `ProceduralSkyMaterial.energy_multiplier` is sky colour strength.
    - `ProceduralSkyMaterial.sky_top_color` is the top gradient colour.
    - `ProceduralSkyMaterial.ground_bottom_color` is the bottom gradient colour.




# Sources

- <https://raytracing.github.io/>
The main series.

- <https://github.com/HK-SHAO/Godot-RayTracing-Demo>
Used a fair amount of structural ideas and shader camera setup code from this one. 

- <https://blog.demofox.org/2020/05/25/casual-shadertoy-path-tracing-1-basic-camera-diffuse-emissive/>
A lot of good implementation for shader code.

- <https://github.com/SebLague/Ray-Tracing>
