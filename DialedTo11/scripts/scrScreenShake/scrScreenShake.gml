global.shake = 0;
global.shake      = 0;   // current strength
global.shakeX     = 0;   // current camera offset
global.shakeY     = 0;
global.shakeSmooth = 0.75; // 0..1: lower = smoother, floatier; 1 = old jittery shake

/// Call whenever something should shake. Bigger number = stronger shake. Only fire once
/// screenShakeUpdate() handles in end step event
function screenShake(_amount) {
    global.shake = max(global.shake, _amount);
}

/// Call once per frame (oGame End Step).
function screenShakeUpdate() {
    global.shake *= 0.9;                        // decay; lower = shorter shake
    if (global.shake < 0.1) global.shake = 0;   // snap to rest

    // pick a new random spot inside the current strength...
    var _targetX = random_range(-global.shake, global.shake);
    var _targetY = random_range(-global.shake, global.shake);

    // ...and glide part of the way there instead of teleporting
    global.shakeX = lerp(global.shakeX, _targetX, global.shakeSmooth);
    global.shakeY = lerp(global.shakeY, _targetY, global.shakeSmooth);

    camera_set_view_pos(view_camera[0], global.shakeX, global.shakeY);
}