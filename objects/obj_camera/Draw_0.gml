if (!surface_exists(ssao_surf_main)) {
	ssao_surf_main = surface_create(W, H);
}

if (!surface_exists(ssao_surf_normal)) {
	ssao_surf_normal = surface_create(W, H);
}

if (!surface_exists(ssao_surf)) {
	ssao_surf = surface_create(W, H);
}

if (!surface_exists(ssao_surf_blur)) {
	ssao_surf_blur = surface_create(W, H);
}

gpu_set_cullmode(cull_counterclockwise);
surface_set_target(ssao_surf_main);
surface_set_target_ext(1, ssao_surf_normal);

    draw_clear(c_black);

    var to_x = x + dcos(direction) * dcos(pitch);
    var to_y = y - dsin(direction) * dcos(pitch);
    var to_z = z - dsin(pitch);

    view_mat = matrix_build_lookat(x, y, z, to_x, to_y, to_z, 0, 0, 1);
    proj_mat = matrix_build_projection_perspective_fov(-FOV, -ASPECT, NEAR, FAR);
    camera_set_view_mat(camera, view_mat);
    camera_set_proj_mat(camera, proj_mat);
    camera_apply(camera);

    gpu_set_ztestenable(true);
    gpu_set_zwriteenable(true);

    shader_set(shd_3d_stuff);
    var light_direction_vs = matrix_transform_vertex(view_mat, -1, -1, -1, 0);
    array_resize(light_direction_vs, 3);
    shader_set_uniform_f_array(shader_get_uniform(shd_3d_stuff, "u_light_direction"), light_direction_vs);
    
    vertex_submit(ground, pr_trianglelist, -1);

    matrix_set(matrix_world, matrix_build(0, 0, -64, 0, 0, 0, 1, 1, 1));
    vertex_submit(ship, pr_trianglelist, sprite_get_texture(spr_ship_colormap, 0));

    for (var i = 0; i < array_length(spawns); i++) {
        matrix_set(matrix_world, spawns[i].matrix);
        vertex_submit(spawns[i].mesh, pr_trianglelist, -1);
    }
	
    // water needs to be transparent! draw it after everything else
    matrix_set(matrix_world, matrix_build_identity());

    vertex_submit(water, pr_trianglelist, -1);
    
surface_reset_target();
shader_reset();

gpu_set_ztestenable(false);
gpu_set_zwriteenable(false);
gpu_set_cullmode(cull_noculling);