// this doesnt want to work in the create event for some annoying reason
with (obj_spawner) {
    var scale = random_range(0.5, 0.75);
    array_push(other.spawns, {
        matrix: matrix_build(x - 800, y - 800, 0, 0, 0, random(360), scale, scale, scale),
        mesh: choose(
            other.plant,
            other.palm_short,
            other.palm_long,
            other.palm_detailed_short,
            other.palm_detailed_long,
            other.formationlarge_stone,
            other.formationlarge_rock,
            other.formation_stone,
            other.formation_rock
        )
    });
    
    instance_destroy();
}
