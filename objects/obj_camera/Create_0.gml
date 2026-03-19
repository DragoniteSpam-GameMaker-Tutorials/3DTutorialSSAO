vertex_format_begin();
vertex_format_add_position_3d();
vertex_format_add_normal();
vertex_format_add_texcoord();
vertex_format_add_colour();
format = vertex_format_end();

camera = camera_create();

var load = function(filename, format) {
    var b = buffer_load(filename);
    var vb = vertex_create_buffer_from_buffer(b, format);
    vertex_freeze(vb);
    buffer_delete(b);
    return vb;
};

ground = load("ground.vbuff", format);
water = load("water.vbuff", format);

ship = load("ship_large.vbuff", format);
plant = load("plant.vbuff", format);
palm_short = load("palm_short.vbuff", format);
palm_long = load("palm_long.vbuff", format);
palm_detailed_short = load("palm_detailed_short.vbuff", format);
palm_detailed_long = load("palm_detailed_long.vbuff", format);
formationlarge_stone = load("formationlarge_stone.vbuff", format);
formationlarge_rock = load("formationlarge_rock.vbuff", format);
formation_stone = load("formation_stone.vbuff", format);
formation_rock = load("formation_rock.vbuff", format);

spawns = [];

z = 300;
direction = 90;
pitch = 0;

#macro W 1600
#macro H 900
#macro NEAR 1
#macro FAR 4_000
#macro FOV 60
#macro ASPECT (window_get_width() / window_get_height())

window_set_size(W, H);
surface_resize(application_surface, W, H);
window_center();
application_surface_draw_enable(false);

view_mat = matrix_build_identity();
proj_mat = matrix_build_identity();

ssao_surf_main = surface_create(W, H);
ssao_surf_normal = surface_create(W, H);
ssao_surf = surface_create(W, H);
ssao_surf_blur = surface_create(W, H);

ssao_enabled = true;
ssao_sample_count = 50;
ssao_radius = 1;
ssao_bias = 0.01;

ssao_noise = array_create(16 * 3);

for (var i = 0; i < array_length(ssao_noise); i += 3) {
	var random_x = random_range(-1, 1);
	var random_y = random_range(-1, 1);
	var random_z = 0;
	
	var mag = point_distance_3d(0, 0, 0, random_x, random_y, random_z);
	random_x /= mag;
	random_y /= mag;
	random_z /= mag;
	
	ssao_noise[i + 0] = random_x;
	ssao_noise[i + 1] = random_y;
	ssao_noise[i + 2] = random_z;
}

#macro MAX_SSAO_SAMPLE_COUNT 128

ssao_samples = array_create(MAX_SSAO_SAMPLE_COUNT * 3);

for (var i = 0; i < array_length(ssao_samples); i += 3) {
	var random_x = random_range(-1, 1);
	var random_y = random_range(-1, 1);
	var random_z = random_range(0, 1);
	
	var mag = point_distance_3d(0, 0, 0, random_x, random_y, random_z);
	random_x /= mag;
	random_y /= mag;
	random_z /= mag;
	
	mag = random_range(0.1, 1);
	random_x *= mag;
	random_y *= mag;
	random_z *= mag;
	
	ssao_samples[i + 0] = random_x;
	ssao_samples[i + 1] = random_y;
	ssao_samples[i + 2] = random_z;
}

ssao_blur_size = 4;
ssao_blur_sample_count = 16;