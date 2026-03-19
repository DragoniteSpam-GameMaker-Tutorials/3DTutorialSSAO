shader_set(shd_ssao);
surface_set_target(ssao_surf);

	shader_set_uniform_f(shader_get_uniform(shd_ssao, "u_znear"), NEAR);
	shader_set_uniform_f(shader_get_uniform(shd_ssao, "u_zfar"), FAR);
	shader_set_uniform_f(shader_get_uniform(shd_ssao, "u_fov_scale"), dtan(FOV / 2) * ASPECT, dtan(-FOV / 2));
	
	shader_set_uniform_f_array(shader_get_uniform(shd_ssao, "u_ssao_proj_mat"), proj_mat);
	shader_set_uniform_f(shader_get_uniform(shd_ssao, "u_ssao_radius"), ssao_radius);
	shader_set_uniform_f(shader_get_uniform(shd_ssao, "u_ssao_bias"), ssao_bias);
	shader_set_uniform_i(shader_get_uniform(shd_ssao, "u_ssao_sample_count"), ssao_sample_count);
	
	shader_set_uniform_f_array(shader_get_uniform(shd_ssao, "u_ssao_samples"), ssao_samples);
	shader_set_uniform_f_array(shader_get_uniform(shd_ssao, "u_ssao_noise"), ssao_noise);
	
	texture_set_stage(shader_get_sampler_index(shd_ssao, "samp_depth"), surface_get_texture_depth(ssao_surf_main));
	texture_set_stage(shader_get_sampler_index(shd_ssao, "samp_normal"), surface_get_texture(ssao_surf_normal));

	draw_surface(ssao_surf_main, 0, 0);

surface_reset_target();
shader_reset();



draw_surface(ssao_surf_main, 0, 0);

gpu_set_blendmode_ext(bm_dest_colour, bm_zero);
draw_surface(ssao_surf, 0, 0);
gpu_set_blendmode(bm_normal);



draw_surface_stretched(ssao_surf_main, 0, 0, 320, 180);
draw_surface_stretched(ssao_surf_normal, 320, 0, 320, 180);
draw_surface_stretched(ssao_surf, 640, 0, 320, 180);
draw_surface_stretched(ssao_surf_blur, 960, 0, 320, 180);

draw_primitive_begin_texture(pr_trianglelist, surface_get_texture_depth(ssao_surf_main));

draw_vertex_texture(1280, 0, 0, 0);
draw_vertex_texture(1280 + 320, 0, 1, 0);
draw_vertex_texture(1280 + 320, 180, 1, 1);
draw_vertex_texture(1280 + 320, 180, 1, 1);
draw_vertex_texture(1280, 180, 0, 1);
draw_vertex_texture(1280, 0, 0, 0);

draw_primitive_end();