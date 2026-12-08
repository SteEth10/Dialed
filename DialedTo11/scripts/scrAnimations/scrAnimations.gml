function animate(_start, _end, _duration, _ease) {

    var _timer = 0;

    return {
        start: _start,
        finish: _end,
        duration: _duration,
        timer: _timer,
        ease: _ease,
        value: _start,
        finished: false
    };
}

function animateUpdate(_anim) {

    if (_anim.finished) return _anim.value;

    _anim.timer++;

    var _progress = min(_anim.timer / _anim.duration, 1);

    _anim.value = _anim.ease(
        _progress * _anim.duration,
        _anim.start,
        _anim.finish - _anim.start,
        _anim.duration
    );

    if (_progress >= 1) {
        _anim.finished = true;
    }

    return _anim.value;
}

/// @desc Moves at a constant, steady speed from start to finish with no acceleration or deceleration.
/// @param {real} _t   Time (or current input value)
/// @param {real} _b   Beginning value (output min)
/// @param {real} _c   Change in value (output max)
/// @param {real} _d   Duration (input max)
function EaseLinear(_t, _b, _c, _d) {
    return _c * _t / _d + _b;
}

/// @desc Accelerates gently from a dead stop, squaring the input time.
/// @param {real} _t   Time (or current input value)
/// @param {real} _b   Beginning value (output min)
/// @param {real} _c   Change in value (output max)
/// @param {real} _d   Duration (input max)
function EaseInQuad(_t, _b, _c, _d) {
    _t /= _d;
    return _c * _t * _t + _b;
}

/// @desc Starts fast and decelerates smoothly to a complete stop.
/// @param {real} _t   Time (or current input value)
/// @param {real} _b   Beginning value (output min)
/// @param {real} _c   Change in value (output max)
/// @param {real} _d   Duration (input max)
function EaseOutQuad(_t, _b, _c, _d) {
    _t /= _d;
    return -_c * _t * (_t - 2) + _b;
}

/// @desc Accelerates during the first half of the duration, then decelerates smoothly during the second half.
/// @param {real} _t   Time (or current input value)
/// @param {real} _b   Beginning value (output min)
/// @param {real} _c   Change in value (output max)
/// @param {real} _d   Duration (input max)
function EaseInOutQuad(_t, _b, _c, _d) {
    _t /= _d * 0.5;
    if (_t < 1) return _c * 0.5 * _t * _t + _b;
    return _c * -0.5 * (--_t * (_t - 2) - 1) + _b;
}

/// @desc Accelerates more aggressively than a quadratic curve by cubing the input time.
/// @param {real} _t   Time (or current input value)
/// @param {real} _b   Beginning value (output min)
/// @param {real} _c   Change in value (output max)
/// @param {real} _d   Duration (input max)
function EaseInCubic(_t, _b, _c, _d) {
    return _c * power(_t / _d, 3) + _b;
}

/// @desc Decelerates smoothly from a fast start using a cubic curve.
/// @param {real} _t   Time (or current input value)
/// @param {real} _b   Beginning value (output min)
/// @param {real} _c   Change in value (output max)
/// @param {real} _d   Duration (input max)
function EaseOutCubic(_t, _b, _c, _d) {
    return _c * (power(_t / _d - 1, 3) + 1) + _b;
}

/// @desc Combines cubic acceleration and deceleration across the halves of the duration.
/// @param {real} _t   Time (or current input value)
/// @param {real} _b   Beginning value (output min)
/// @param {real} _c   Change in value (output max)
/// @param {real} _d   Duration (input max)
function EaseInOutCubic(_t, _b, _c, _d) {
    _t /= _d * 0.5;
    if (_t < 1) return _c * 0.5 * power(_t, 3) + _b;
    return _c * 0.5 * (power(_t - 2, 3) + 2) + _b;
}

/// @desc Accelerates steeply using a power of 4 for a heavier sense of momentum.
/// @param {real} _t   Time (or current input value)
/// @param {real} _b   Beginning value (output min)
/// @param {real} _c   Change in value (output max)
/// @param {real} _d   Duration (input max)
function EaseInQuart(_t, _b, _c, _d) {
    return _c * power(_t / _d, 4) + _b;
}

/// @desc Starts very fast and slows down sharply as it reaches the target.
/// @param {real} _t   Time (or current input value)
/// @param {real} _b   Beginning value (output min)
/// @param {real} _c   Change in value (output max)
/// @param {real} _d   Duration (input max)
function EaseOutQuart(_t, _b, _c, _d) {
    return -_c * (power(_t / _d - 1, 4) - 1) + _b;
}

/// @desc Smoothly blends a steep quartic acceleration and deceleration.
/// @param {real} _t   Time (or current input value)
/// @param {real} _b   Beginning value (output min)
/// @param {real} _c   Change in value (output max)
/// @param {real} _d   Duration (input max)
function EaseInOutQuart(_t, _b, _c, _d) {
    _t /= _d * 0.5;
    if (_t < 1) return _c * 0.5 * power(_t, 4) + _b;
    return _c * -0.5 * (power(_t - 2, 4) - 2) + _b;
}

/// @desc Highly exaggerated acceleration using a power of 5.
/// @param {real} _t   Time (or current input value)
/// @param {real} _b   Beginning value (output min)
/// @param {real} _c   Change in value (output max)
/// @param {real} _d   Duration (input max)
function EaseInQuint(_t, _b, _c, _d) {
    return _c * power(_t / _d, 5) + _b;
}

/// @desc Extremely rapid start that brakes heavily into the endpoint.
/// @param {real} _t   Time (or current input value)
/// @param {real} _b   Beginning value (output min)
/// @param {real} _c   Change in value (output max)
/// @param {real} _d   Duration (input max)
function EaseOutQuint(_t, _b, _c, _d) {
    return _c * (power(_t / _d - 1, 5) + 1) + _b;
}

/// @desc Combines the powerful ramp-up and braking of a quintic curve.
/// @param {real} _t   Time (or current input value)
/// @param {real} _b   Beginning value (output min)
/// @param {real} _c   Change in value (output max)
/// @param {real} _d   Duration (input max)
function EaseInOutQuint(_t, _b, _c, _d) {
    _t /= _d * 0.5;
    if (_t < 1) return _c * 0.5 * power(_t, 5) + _b;
    return _c * 0.5 * (power(_t - 2, 5) + 2) + _b;
}

/// @desc A very subtle, organic acceleration based on a sine wave.
/// @param {real} _t   Time (or current input value)
/// @param {real} _b   Beginning value (output min)
/// @param {real} _c   Change in value (output max)
/// @param {real} _d   Duration (input max)
function EaseInSine(_t, _b, _c, _d) {
    return _c * (1 - cos(_t / _d * (pi / 2))) + _b;
}

/// @desc A very gentle, natural deceleration into the target value.
/// @param {real} _t   Time (or current input value)
/// @param {real} _b   Beginning value (output min)
/// @param {real} _c   Change in value (output max)
/// @param {real} _d   Duration (input max)
function EaseOutSine(_t, _b, _c, _d) {
    return _c * sin(_t / _d * (pi / 2)) + _b;
}

/// @desc Smooth, subtle sine wave transition for both acceleration and deceleration.
/// @param {real} _t   Time (or current input value)
/// @param {real} _b   Beginning value (output min)
/// @param {real} _c   Change in value (output max)
/// @param {real} _d   Duration (input max)
function EaseInOutSine(_t, _b, _c, _d) {
    return _c * 0.5 * (1 - cos(pi * _t / _d)) + _b;
}

/// @desc Circular acceleration that mimics the curve of a circle's edge.
/// @param {real} _t   Time (or current input value)
/// @param {real} _b   Beginning value (output min)
/// @param {real} _c   Change in value (output max)
/// @param {real} _d   Duration (input max)
function EaseInCirc(_t, _b, _c, _d) {
    _t /= _d;
    return _c * (1 - sqrt(1 - _t * _t)) + _b;
}

/// @desc Circular deceleration that snaps sharply into place.
/// @param {real} _t   Time (or current input value)
/// @param {real} _b   Beginning value (output min)
/// @param {real} _c   Change in value (output max)
/// @param {real} _d   Duration (input max)
function EaseOutCirc(_t, _b, _c, _d) {
    _t = _t / _d - 1;
    return _c * sqrt(1 - _t * _t) + _b;
}

/// @desc Combines steep circular curves for a dramatic, mechanical feel.
/// @param {real} _t   Time (or current input value)
/// @param {real} _b   Beginning value (output min)
/// @param {real} _c   Change in value (output max)
/// @param {real} _d   Duration (input max)
function EaseInOutCirc(_t, _b, _c, _d) {
    _t /= _d * 0.5;
    if (_t < 1) return _c * 0.5 * (1 - sqrt(1 - _t * _t)) + _b;
    _t -= 2;
    return _c * 0.5 * (sqrt(1 - _t * _t) + 1) + _b;
}

/// @desc Exponential acceleration starting almost imperceptibly slow before rocketing forward.
/// @param {real} _t   Time (or current input value)
/// @param {real} _b   Beginning value (output min)
/// @param {real} _c   Change in value (output max)
/// @param {real} _d   Duration (input max)
function EaseInExpo(_t, _b, _c, _d) {
    return _c * power(2, 10 * (_t / _d - 1)) + _b;
}

/// @desc Instant snap start that glides smoothly into a complete stop.
/// @param {real} _t   Time (or current input value)
/// @param {real} _b   Beginning value (output min)
/// @param {real} _c   Change in value (output max)
/// @param {real} _d   Duration (input max)
function EaseOutExpo(_t, _b, _c, _d) {
    return _c * (-power(2, -10 * _t / _d) + 1) + _b;
}

/// @desc Extreme exponential curves for both acceleration and deceleration.
/// @param {real} _t   Time (or current input value)
/// @param {real} _b   Beginning value (output min)
/// @param {real} _c   Change in value (output max)
/// @param {real} _d   Duration (input max)
function EaseInOutExpo(_t, _b, _c, _d) {
    _t /= _d * 0.5;
    if (_t < 1) return _c * 0.5 * power(2, 10 * --_t) + _b;
    return _c * 0.5 * (-power(2, -10 * --_t) + 2) + _b;
}

/// @desc Winds up backward like a spring before launching forward toward the target.
/// @param {real} _t   Time (or current input value)
/// @param {real} _b   Beginning value (output min)
/// @param {real} _c   Change in value (output max)
/// @param {real} _d   Duration (input max)
function EaseInElastic(_t, _b, _c, _d) {
    var _s = 1.70158;
    var _p = 0;
    var _a = _c;
    if (_t == 0 || _a == 0) return _b;
    _t /= _d;
    if (_t == 1) return _b + _c;
    if (_p == 0) _p = _d * 0.3;
    if (_a < abs(_c)) {
        _a = _c;
        _s = _p * 0.25;
    } else {
        _s = _p / (2 * pi) * arcsin(_c / _a);
    }
    return -(_a * power(2, 10 * (--_t)) * sin((_t * _d - _s) * (2 * pi) / _p)) + _b;
}

/// @desc Overshoots the target value slightly and oscillates back and forth until it settles.
/// @param {real} _t   Time (or current input value)
/// @param {real} _b   Beginning value (output min)
/// @param {real} _c   Change in value (output max)
/// @param {real} _d   Duration (input max)
function EaseOutElastic(_t, _b, _c, _d) {
    var _s = 1.70158;
    var _p = 0;
    var _a = _c;
    if (_t == 0 || _a == 0) return _b;
    _t /= _d;
    if (_t == 1) return _b + _c;
    if (_p == 0) _p = _d * 0.3;
    if (_a < abs(_c)) {
        _a = _c;
        _s = _p * 0.25;
    } else {
        _s = _p / (2 * pi) * arcsin(_c / _a);
    }
    return _a * power(2, -10 * _t) * sin((_t * _d - _s) * (2 * pi) / _p) + _c + _b;
}

/// @desc Combines spring-like wind-up at the start and oscillation at the end.
/// @param {real} _t   Time (or current input value)
/// @param {real} _b   Beginning value (output min)
/// @param {real} _c   Change in value (output max)
/// @param {real} _d   Duration (input max)
function EaseInOutElastic(_t, _b, _c, _d) {
    var _s = 1.70158;
    var _p = 0;
    var _a = _c;
    if (_t == 0 || _a == 0) return _b;
    _t /= _d * 0.5;
    if (_t == 2) return _b + _c;
    if (_p == 0) _p = _d * (0.3 * 1.5);
    if (_a < abs(_c)) {
        _a = _c;
        _s = _p * 0.25;
    } else {
        _s = _p / (2 * pi) * arcsin(_c / _a);
    }
    if (_t < 1) return -0.5 * (_a * power(2, 10 * (--_t)) * sin((_t * _d - _s) * (2 * pi) / _p)) + _b;
    return _a * power(2, -10 * (--_t)) * sin((_t * _d - _s) * (2 * pi) / _p) * 0.5 + _c + _b;
}

/// @desc Pulls back slightly in the opposite direction before moving forward.
/// @param {real} _t   Time (or current input value)
/// @param {real} _b   Beginning value (output min)
/// @param {real} _c   Change in value (output max)
/// @param {real} _d   Duration (input max)
function EaseInBack(_t, _b, _c, _d) {
    var _s = 1.70158;
    _t /= _d;
    return _c * _t * _t * ((_s + 1) * _t - _s) + _b;
}

/// @desc Overshoots the destination slightly before pulling back to settle.
/// @param {real} _t   Time (or current input value)
/// @param {real} _b   Beginning value (output min)
/// @param {real} _c   Change in value (output max)
/// @param {real} _d   Duration (input max)
function EaseOutBack(_t, _b, _c, _d) {
    var _s = 1.70158;
    _t = _t / _d - 1;
    return _c * (_t * _t * ((_s + 1) * _t + _s) + 1) + _b;
}

/// @desc Pulls back at the start and overshoots slightly at the end.
/// @param {real} _t   Time (or current input value)
/// @param {real} _b   Beginning value (output min)
/// @param {real} _c   Change in value (output max)
/// @param {real} _d   Duration (input max)
function EaseInOutBack(_t, _b, _c, _d) {
    var _s = 1.70158;
    _t = _t / _d * 2;
    if (_t < 1) {
        _s *= 1.525;
        return _c * 0.5 * (_t * _t * ((_s + 1) * _t - _s)) + _b;
    }
    _t -= 2;
    _s *= 1.525;
    return _c * 0.5 * (_t * _t * ((_s + 1) * _t + _s) + 2) + _b;
}

/// @desc Bounces like a dropped ball building up speed in reverse.
/// @param {real} _t   Time (or current input value)
/// @param {real} _b   Beginning value (output min)
/// @param {real} _c   Change in value (output max)
/// @param {real} _d   Duration (input max)
function EaseInBounce(_t, _b, _c, _d) {
    return _c - EaseOutBounce(_d - _t, 0, _c, _d) + _b;
}

/// @desc Bounces against the floor as it arrives at the target destination.
/// @param {real} _t   Time (or current input value)
/// @param {real} _b   Beginning value (output min)
/// @param {real} _c   Change in value (output max)
/// @param {real} _d   Duration (input max)
function EaseOutBounce(_t, _b, _c, _d) {
    _t /= _d;
    if (_t < 1 / 2.75) {
        return _c * 7.5625 * _t * _t + _b;
    } else if (_t < 2 / 2.75) {
        _t -= 1.5 / 2.75;
        return _c * (7.5625 * _t * _t + 0.75) + _b;
    } else if (_t < 2.5 / 2.75) {
        _t -= 2.25 / 2.75;
        return _c * (7.5625 * _t * _t + 0.9375) + _b;
    } else {
        _t -= 2.625 / 2.75;
        return _c * (7.5625 * _t * _t + 0.984375) + _b;
    }
}

/// @desc Bounces both at the start of the movement and upon arrival.
/// @param {real} _t   Time (or current input value)
/// @param {real} _b   Beginning value (output min)
/// @param {real} _c   Change in value (output max)
/// @param {real} _d   Duration (input max)
function EaseInOutBounce(_t, _b, _c, _d) {
    if (_t < _d * 0.5) {
        return (EaseInBounce(_t * 2, 0, _c, _d) * 0.5 + _b);
    }
    return (EaseOutBounce(_t * 2 - _d, 0, _c, _d) * 0.5 + _c * 0.5 + _b);
}

/// @desc Eased move toward a target: fast at first, slowing as it closes in, then snaps exactly once close enough.
/// A plain lerp never truly arrives (it keeps halving the distance forever), so the snap finishes the job and stops the sub-pixel jitter.
/// @param {real} _current        the current value
/// @param {real} _target         the value to move toward
/// @param {real} _speed          0 to 1, fraction of the remaining distance covered per frame (0.2 is a good start)
/// @param {real} _snapThreshold  snap exactly to the target when closer than this (default 0.5, in the value's own units)
/// @returns {real} the new value
function lerpAnim(_current, _target, _speed = 0.2, _snapThreshold = 0.5) {
	// close enough: land exactly on the target
	if (abs(_target - _current) <= _snapThreshold) return _target;

	// otherwise ease toward it
	return lerp(_current, _target, _speed);
}


function animateExternalSprite(_sprite) {
    var _speed = sprite_get_speed(_sprite);
    var _seconds = current_time / 1000;

    if (sprite_get_speed_type(_sprite) == spritespeed_framespersecond) {
        var _frames = _seconds * _speed;
    } else {
        // frames per game frame -> convert using the game's fps
        var _frames = _seconds * game_get_speed(gamespeed_fps) * _speed;
    }

    return floor(_frames) mod sprite_get_number(_sprite);
}

/// @desc Size of the spaced-out title. Returns [width, height] at total scale _s.
/// _spacing, _padX, _padY are UNscaled; _s is applied once at the end (pass pop scale * global.textScale when drawing).
/// _spacing = gap between the white letter boxes (negative makes them overlap)
function spacedTitleSize(_text, _spacing, _padX, _padY, _s = global.textScale) {
	var _prevFont = draw_get_font();
	draw_set_font(global.gothic);

	var _w = 0;
	var _n = string_length(_text);
	for (var i = 1; i <= _n; i++) {
		var _ch = string_char_at(_text, i);
		var _cw = string_width(_ch);
		_w += ((_ch == " ") ? _cw : _cw + _padX * 2) + _spacing;
	}
	_w -= _spacing; // no gap after the last letter

	var _h = string_height("M") + _padY * 2;
	draw_set_font(_prevFont);
	return [_w * _s, _h * _s];
}

/// @desc Draws the title letter by letter in fGothic, each on a white "card" with Balatro-style idle motion. (_x, _y) = top-left.
/// _spacing, _padX, _padY are UNscaled. _s = total scale (pop scale * global.textScale), applied once to everything, including the shadow and bob distances.
/// _juice = 0..1 pop impulse (e.g. set to 1 when the pop-up opens and let the caller decay it) for a quick squash-and-wobble
function drawSpacedTitle(_x, _y, _text, _spacing, _padX, _padY, _s = global.textScale, _juice = 0) {
	var _prevFont = draw_get_font();
	var _prevColour = draw_get_colour();
	var _prevAlpha = draw_get_alpha();
	var _prevHalign = draw_get_halign();
	var _prevValign = draw_get_valign();

	draw_set_font(global.gothic);
	draw_set_halign(fa_left);
	draw_set_valign(fa_top);
	var _prevFilter = gpu_get_texfilter();
	uiFilterFor(_s);

	// feel settings (pixel distances are unscaled here and multiplied by _s where used)
	var _tiltAmp   = 7 * (1 + global.madness);     // idle sway in degrees: it gets worse
	var _bobAmp    = 3;     // vertical float in pixels
	var _breathAmp = 0.04;  // scale pulse (4%)
	var _waveStep  = 35;    // phase offset per letter, so the motion ripples along the word
	var _shadowX   = 3;     // shadow offset
	var _shadowY   = 5;

	var _boxH = (string_height("M") + _padY * 2) * _s;
	var _cx = _x;
	var _n = string_length(_text);
	var _t = current_time / 1000;   // seconds

	for (var i = 1; i <= _n; i++) {
		var _ch = string_char_at(_text, i);
		var _cw = string_width(_ch) * _s;

		if (_ch == " ") {
			_cx += _cw + _spacing * _s;
			continue;
		}

		var _bw = _cw + _padX * 2 * _s;
		var _mx = _cx + _bw / 2;
		var _my = _y + _boxH / 2;

		// two sines at different speeds so it never looks like a simple loop
		var _ph = i * _waveStep;
		var _angle = dsin(_t * 90  + _ph) * _tiltAmp
		           + dsin(_t * 210 + _ph * 1.7) * _tiltAmp * 0.25;
		var _bob   = dsin(_t * 120 + _ph) * _bobAmp * _s;
		var _breath = 1 + dsin(_t * 150 + _ph + 90) * _breathAmp;

		// juice: a decaying wobble and squash-stretch on top of the idle motion
		if (_juice > 0) {
			var _wob = dsin(_t * 900 + _ph) * _juice;
			_angle += _wob * 14;
			_breath += _wob * 0.12 + _juice * 0.1;
		}

		var _sx = _breath;
		var _sy = _breath + (_breath - 1) * -0.5;   // slight squash-stretch

		var _hw = _bw / 2;
		var _hh = _boxH / 2;
		var _py = _my + _bob;

		// shadow: same transform, shifted, tilting pushes it further out
		matrix_set(matrix_world, matrix_build(_mx + _shadowX * _s - _angle * 0.3, _py + _shadowY * _s, 0, 0, 0, -_angle, _sx, _sy, 1));
		draw_set_alpha(0.35);
		draw_rectangle_colour(-_hw, -_hh, _hw, _hh, c_black, c_black, c_black, c_black, false);
		draw_set_alpha(1);

		// the card: rectangle and letter share one matrix
		matrix_set(matrix_world, matrix_build(_mx, _py, 0, 0, 0, -_angle, _sx, _sy, 1));
		draw_rectangle_colour(-_hw, -_hh, _hw, _hh, c_white, c_white, c_white, c_white, false);

		draw_set_colour(c_black);
		draw_text_transformed(-_hw + _padX * _s, -_hh + _padY * _s, _ch, _s, _s, 0);

		matrix_set(matrix_world, matrix_build_identity());

		_cx += _bw + _spacing * _s;
	}

	gpu_set_texfilter(_prevFilter);
	draw_set_font(_prevFont);
	draw_set_colour(_prevColour);
	draw_set_alpha(_prevAlpha);
	draw_set_halign(_prevHalign);
	draw_set_valign(_prevValign);
}