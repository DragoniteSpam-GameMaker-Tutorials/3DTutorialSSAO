if (mouse_check_button(mb_middle)) {
    window_mouse_set_locked(true);
    // move the camera
    var mspd = keyboard_check(vk_shift) ? 8 : 4;
    var xspeed = 0;
    var yspeed = 0;
    var zspeed = 0;
        
    if (keyboard_check(vk_up) || keyboard_check(ord("W"))) {
        xspeed += dcos(direction) * mspd;
        yspeed -= dsin(direction) * mspd;
        zspeed -= dsin(pitch) * mspd;
    }
        
    if (keyboard_check(vk_down) || keyboard_check(ord("S"))) {
        xspeed -= dcos(direction) * mspd;
        yspeed += dsin(direction) * mspd;
        zspeed += dsin(pitch) * mspd;
    }
        
    if (keyboard_check(vk_left) || keyboard_check(ord("A"))) {
        xspeed -= dsin(direction) * mspd;
        yspeed -= dcos(direction) * mspd;
    }
        
    if (keyboard_check(vk_right) || keyboard_check(ord("D"))) {
        xspeed += dsin(direction) * mspd;
        yspeed += dcos(direction) * mspd;
    }
    
    var dx = window_mouse_get_delta_x() / 10;
    var dy = window_mouse_get_delta_y() / 10;
    direction = direction - dx;
    pitch = clamp(pitch + dy, -89, 89);
    
    x += xspeed;
    y += yspeed;
    z += zspeed;
} else {
    window_mouse_set_locked(false);
}