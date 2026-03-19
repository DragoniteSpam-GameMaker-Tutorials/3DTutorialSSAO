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

ssao_blur_size = 4;
ssao_blur_sample_count = 16;