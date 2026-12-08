// ======================================================================
// JUICY BUTTON
// Needs tween script (animate, animateUpdate, Ease*, lerpAnim).
// Paste this into a new script asset.
//
// USAGE
//   Create:  btnPlay = new Button(room_width/2, 300, 260, 70, "PLAY", {
//                onClick: method(self, function() { room_goto(rmGame); })
//            });
//   Step:    btnPlay.update(mouse_x, mouse_y);
//   Draw:    btnPlay.draw();
//
//   In the Draw GUI event, pass device_mouse_x_to_gui(0), device_mouse_y_to_gui(0)
//   to update() instead of mouse_x / mouse_y.
//
// SCALING
//   x, y, w, h are in real room pixels. Everything else that is a pixel size
//   (radius, border, shadow, bob, lift, sparks) is written at "1280x720 design
//   size" and multiplied by the button's scale.
//   Set once for the whole game:   global.uiScale = room_width / 1280;
//   or per button with the "scale" option. Default is 1.
//
// TEXT
//   The label size is automatic: it is fitted to the button's height and
//   shrunk to fit its width. textScale is just a multiplier on that (default 1).
//
// OPTIONS (all optional)
//   look:      color, hoverColor, textColor, radius, border, font, textScale, scale
//   effects:   effects (master switch; false = plain button). Every flag below defaults
//              to it, so start with effects:false and turn on only what you want:
//                grow, squash, idle, glow, shine, rings, sparks, flash, wobble, denied
//                tilt (degrees, 0 = off), wave
//   motion:
//              attention (pulses now and then to get noticed), rainbow (cycling colour)
//   callbacks: onClick, onHover, onDenied (clicked while disabled), onToggle(state)
//   behaviour: enabled
//              toggle, toggled, toggleColor        on/off switch with an LED
//              holdFrames                          hold to confirm; fills up, then fires
//              autoRepeat, repeatDelay, repeatRate fires on press, then keeps firing while held
//   extras:    badge (a number in a red bubble; 0 hides it)
//
// METHODS
//   update(mx, my)         call every Step. Returns true when the button fired.
//   draw()                 call every Draw.
//   appear()               pop-in with a bounce
//   bounce(amount)         a squash/stretch hop + wobble + flash, without clicking
//   setLabel(text)         changes the text with a little pop
//   setBadge(n)            changes the badge with a little pop
//   setToggled(state)      sets a toggle button's state
// ======================================================================


/// @desc Retargets an existing animate() struct from wherever it currently is.
/// Call it when something CHANGES (hover in/out, press, release), not every frame.
function tweenTo(_anim, _target, _duration, _ease) {
	_anim.start    = _anim.value;
	_anim.finish   = _target;
	_anim.duration = _duration;
	_anim.ease     = _ease;
	_anim.timer    = 0;
	_anim.finished = false;
	return _anim;
}

/// @desc Reads an optional setting from an options struct, with a default.
function __opt(_struct, _key, _default) {
	if (is_struct(_struct) && variable_struct_exists(_struct, _key)) return _struct[$ _key];
	return _default;
}


/// @desc x, y are the CENTER of the button.
function Button(_x, _y, _w, _h, _label, _opts = undefined) constructor {

	x = _x;
	y = _y;
	w = _w;
	h = _h;
	label = _label;

	// ---- scale: option, else global.uiScale, else 1 ----
	uiScale = __opt(_opts, "scale", variable_global_exists("uiScale") ? global.uiScale : 1);

	// ---- look (radius / border are given at design size) ----
	baseCol   = __opt(_opts, "color",      make_color_rgb(220, 60, 60));
	hoverCol  = __opt(_opts, "hoverColor", make_color_rgb(255, 110, 90));
	textCol   = __opt(_opts, "textColor",  c_white);
	radius    = __opt(_opts, "radius",     12) * uiScale;
	border    = __opt(_opts, "border",     3)  * uiScale;
	font      = __opt(_opts, "font",       -1);
	textScale = __opt(_opts, "textScale",  1);     // multiplier on the auto-fitted text size
	tiltMax   = __opt(_opts, "tilt",       8);     // degrees of lean toward the mouse
	wave      = __opt(_opts, "wave",       true);
	rainbow   = __opt(_opts, "rainbow",    false);
	attention = __opt(_opts, "attention",  false);
	shadow = __opt(_opts, "shadow", true);
	gloss = __opt(_opts, "gloss", true);

	// ---- effects: one master switch, plus a flag for each effect ----
	// "effects" sets the default for every flag below. Any flag can then be
	// overridden on its own:  { effects: false, glow: true, sparks: true }
	effects  = __opt(_opts, "effects", true);
	fxGrow   = __opt(_opts, "grow",    effects);   // grows + lifts on hover, shrinks on press
	fxSquash = __opt(_opts, "squash",  effects);   // squash & stretch (jelly hover, pop on click)
	fxIdle   = __opt(_opts, "idle",    effects);   // gentle bob, breathing and sway when untouched
	fxGlow   = __opt(_opts, "glow",    effects);   // pulsing halo on hover
	fxShine  = __opt(_opts, "shine",   effects);   // white bar sweeping across on hover
	fxRings  = __opt(_opts, "rings",   effects);   // shockwave outlines on click
	fxSparks = __opt(_opts, "sparks",  effects);   // particles on click
	fxFlash  = __opt(_opts, "flash",   effects);   // white flash on click
	fxWobble = __opt(_opts, "wobble",  effects);   // click wobble, text/badge pop, hold tremble
	fxDenied = __opt(_opts, "denied",  effects);   // shake + red flash when a disabled button is clicked
	tiltMax  = __opt(_opts, "tilt",    effects ? 8 : 0);   // degrees of lean toward the mouse (0 = off)
	wave     = __opt(_opts, "wave",    effects);   // letters ripple on hover

	// ---- behaviour ----
	enabled     = __opt(_opts, "enabled",     true);
	toggle      = __opt(_opts, "toggle",      false);
	toggled     = __opt(_opts, "toggled",     false);
	toggleCol   = __opt(_opts, "toggleColor", make_color_rgb(60, 180, 100));
	holdFrames  = __opt(_opts, "holdFrames",  0);
	autoRepeat  = __opt(_opts, "autoRepeat",  false);
	repeatDelay = __opt(_opts, "repeatDelay", 24);
	repeatRate  = __opt(_opts, "repeatRate",  5);
	badge       = __opt(_opts, "badge",       0);

	// ---- callbacks ----
	onClick  = __opt(_opts, "onClick",  undefined);
	onHover  = __opt(_opts, "onHover",  undefined);
	onDenied = __opt(_opts, "onDenied", undefined);
	onToggle = __opt(_opts, "onToggle", undefined);

	// ---- state ----
	hovered      = false;
	wasHovered   = false;
	pressed      = false;
	holdProgress = 0;
	holdDone     = false;
	repeatTimer  = 0;
	attentionTimer = 60 + random(60);

	// ---- tweens (animate() structs; tweenTo retargets them) ----
	scaleAnim  = animate(1, 1, 1, EaseLinear);   // body scale
	squashAnim = animate(0, 0, 1, EaseLinear);   // squash (+) / stretch (-), volume-preserving
	liftAnim   = animate(0, 0, 1, EaseLinear);   // 0 = resting, 1 = lifted (shadow grows)
	hoverAnim  = animate(0, 0, 1, EaseLinear);   // 0..1 colour blend + fades idle motion
	shineAnim  = animate(1, 1, 1, EaseLinear);   // 0..1 sweep position, 1 = off
	toggleAnim = animate(toggled ? 1 : 0, toggled ? 1 : 0, 1, EaseLinear);
	scaleAnim.finished  = true;
	squashAnim.finished = true;
	liftAnim.finished   = true;
	hoverAnim.finished  = true;
	shineAnim.finished  = true;
	toggleAnim.finished = true;

	// ---- one-shot effects (impulses that decay) ----
	angle       = 0;              // current tilt (eased with lerpAnim)
	juice       = 0;              // wobble impulse
	flash       = 0;              // white flash
	shake       = 0;              // sideways shake (denied)
	deniedFlash = 0;              // red tint (denied)
	textPop     = 0;              // label pop
	badgePop    = 0;              // badge pop
	phase       = random(360);    // so several buttons don't sway in sync
	sparks      = [];
	rings       = [];             // expanding shockwave outlines


	/// @desc A stretch-then-settle hop. Used by clicks, attention pulses, appear(), etc.
	bounce = function(_amount = 0.22) {
		squashAnim.value = -_amount;
		tweenTo(squashAnim, 0, 40, EaseOutElastic);
		juice = max(juice, 0.7);
		flash = max(flash, 0.5);
	};

	/// @desc Pop-in with a bounce.
	appear = function() {
		scaleAnim.value = 0;
		tweenTo(scaleAnim, 1, 26, EaseOutBack);
		squashAnim.value = -0.3;
		tweenTo(squashAnim, 0, 40, EaseOutElastic);
		juice = max(juice, 0.5);
	};

	/// @desc Changes the text with a little pop.
	setLabel = function(_text) {
		label = _text;
		textPop = 1;
	};

	/// @desc Changes the badge number with a little pop.
	setBadge = function(_n) {
		if (_n != badge) badgePop = 1;
		badge = _n;
	};

	/// @desc Sets a toggle button's state (fires onToggle unless _silent).
	setToggled = function(_state, _silent = false) {
		toggled = _state;
		tweenTo(toggleAnim, toggled ? 1 : 0, 10, EaseOutQuad);
		if (!_silent && is_callable(onToggle)) onToggle(toggled);
	};


	/// @desc The button "goes off": effects + toggle + onClick. _light = smaller version for repeats.
	fire = function(_mx, _my, _light) {

		if (toggle) setToggled(!toggled);

		juice = max(juice, _light ? 0.5 : 1);
		flash = max(flash, _light ? 0.5 : 1);

		repeat (_light ? 4 : 14) {
			var _dir = random(360);
			var _spd = random_range(2, 6) * uiScale;
			array_push(sparks, {
				x: _mx, y: _my,
				vx: lengthdir_x(_spd, _dir),
				vy: lengthdir_y(_spd, _dir) - 1 * uiScale,
				life: 24, maxLife: 24,
				size: random_range(2, 5) * uiScale
			});
		}

		if (!_light) {
			array_push(rings, { t: 0, dur: 28 });
			tweenTo(scaleAnim, 1.1, 36, EaseOutElastic);
			tweenTo(liftAnim,  1,   10, EaseOutCubic);
			squashAnim.value = -0.22;                      // pop UP (stretch tall)...
			tweenTo(squashAnim, 0, 40, EaseOutElastic);    // ...and wobble back to normal
		}

		if (is_callable(onClick)) onClick();
	};


	/// @desc Call once per frame. Returns true when the button fired this frame.
	update = function(_mx, _my) {

		var _clicked = false;

		// hover test uses the UN-transformed rectangle, so scaling and tilting
		// can't make the button flicker on and off at its edges
		var _over = point_in_rectangle(_mx, _my, x - w / 2, y - h / 2, x + w / 2, y + h / 2);
		hovered = enabled && _over;

		// clicking a disabled button: shake + red flash
		if (!enabled && _over && mouse_check_button_pressed(mb_left)) {
			shake = 1;
			deniedFlash = 1;
			squashAnim.value = 0.1;
			tweenTo(squashAnim, 0, 30, EaseOutElastic);
			if (is_callable(onDenied)) onDenied();
		}

		// ---- state changes: retarget the tweens only when something changes ----
		if (hovered && !wasHovered) {
			tweenTo(scaleAnim, 1.1, 14, EaseOutBack);
			tweenTo(liftAnim,  1,   10, EaseOutCubic);
			tweenTo(hoverAnim, 1,   8,  EaseOutQuad);
			shineAnim.value = 0;
			tweenTo(shineAnim, 1,   22, EaseInOutQuad);
			squashAnim.value = -0.1;                       // jelly: a little stretch on enter
			tweenTo(squashAnim, 0, 30, EaseOutElastic);
			juice = max(juice, 0.35);
			if (is_callable(onHover)) onHover();
		}

		if (!hovered && wasHovered) {
			tweenTo(scaleAnim, 1, 18, EaseOutQuad);
			tweenTo(liftAnim,  0, 14, EaseOutQuad);
			tweenTo(hoverAnim, 0, 14, EaseOutQuad);
			squashAnim.value = 0.06;                       // ...and a little squash on leave
			tweenTo(squashAnim, 0, 24, EaseOutElastic);
			pressed = false;
		}
		wasHovered = hovered;

		// press: squash down fast
		if (hovered && mouse_check_button_pressed(mb_left)) {
			pressed  = true;
			holdDone = false;
			tweenTo(scaleAnim,  0.92, 6, EaseOutQuad);
			tweenTo(liftAnim,   0,    5, EaseOutQuad);
			tweenTo(squashAnim, 0.18, 5, EaseOutQuad);

			if (autoRepeat) {                              // auto-repeat fires right away
				fire(_mx, _my, true);
				_clicked = true;
				repeatTimer = repeatDelay;
			}
		}

		// while held: hold-to-confirm fills up, auto-repeat keeps firing
		if (pressed && hovered) {
			if (holdFrames > 0 && !holdDone) {
				holdProgress += 1 / holdFrames;
				juice = max(juice, holdProgress * 0.4);    // shakes harder as it fills
				if (holdProgress >= 1) {
					holdProgress = 1;
					holdDone = true;
					_clicked = true;
					fire(_mx, _my, false);
				}
			}
			if (autoRepeat) {
				repeatTimer--;
				if (repeatTimer <= 0) {
					fire(_mx, _my, true);
					_clicked = true;
					repeatTimer = repeatRate;
				}
			}
		}

		// release
		if (pressed && mouse_check_button_released(mb_left)) {
			pressed = false;
			if (hovered) {
				if (holdFrames <= 0 && !autoRepeat) {
					// normal button: release over it = click
					_clicked = true;
					fire(_mx, _my, false);
				} else {
					// hold / repeat buttons already fired: just spring back
					tweenTo(scaleAnim, 1.1, 24, EaseOutElastic);
					squashAnim.value = -0.1;
					tweenTo(squashAnim, 0, 30, EaseOutElastic);
				}
			}
		}

		// hold progress drains when you let go
		if (!pressed || !hovered) holdProgress = lerpAnim(holdProgress, 0, 0.25, 0.01);

		// attention pulse: the button hops and sends out a ring now and then
		if (attention && enabled && !hovered) {
			attentionTimer--;
			if (attentionTimer <= 0) {
				attentionTimer = 150 + random(60);
				bounce(0.2);
				array_push(rings, { t: 0, dur: 36 });
			}
		}

		// ---- tick every tween once per frame ----
		animateUpdate(scaleAnim);
		animateUpdate(squashAnim);
		animateUpdate(liftAnim);
		animateUpdate(hoverAnim);
		animateUpdate(shineAnim);
		animateUpdate(toggleAnim);

		// lean toward the mouse while hovered, settle back to level otherwise
		var _tiltTarget = hovered ? clamp((_mx - x) / (w / 2), -1, 1) * tiltMax : 0;
		angle = lerpAnim(angle, _tiltTarget, 0.2, 0.05);

		// decay the one-shot effects
		juice *= 0.9;
		if (juice < 0.01) juice = 0;
		flash       = max(0, flash - 0.08);
		deniedFlash = max(0, deniedFlash - 0.05);
		shake      *= 0.88;
		if (shake < 0.01) shake = 0;
		textPop    *= 0.85;
		badgePop   *= 0.85;

		// rings
		for (var _ri = array_length(rings) - 1; _ri >= 0; _ri--) {
			rings[_ri].t++;
			if (rings[_ri].t >= rings[_ri].dur) array_delete(rings, _ri, 1);
		}

		// sparks: simple gravity + drag, remove when dead
		for (var _si = array_length(sparks) - 1; _si >= 0; _si--) {
			var _s = sparks[_si];
			_s.x += _s.vx;
			_s.y += _s.vy;
			_s.vy += 0.25 * uiScale;
			_s.vx *= 0.96;
			_s.life--;
			if (_s.life <= 0) array_delete(sparks, _si, 1);
		}

		// plain mode: pin every effect back to neutral, so the button never moves,
		// squashes, glows, shakes, flashes or throws sparks. Clicks still work.
		if (!fxGrow)   { scaleAnim.value = 1; liftAnim.value = 0; }
		if (!fxSquash) { squashAnim.value = 0; }
		if (!fxShine)  { shineAnim.value = 1; }
		if (!fxFlash)  { flash = 0; }
		if (!fxWobble) { juice = 0; textPop = 0; badgePop = 0; }
		if (!fxDenied) { shake = 0; deniedFlash = 0; }
		if (!fxSparks) { array_resize(sparks, 0); }
		if (!fxRings)  { array_resize(rings, 0); }

		return _clicked;
	};


	/// @desc Call from a Draw (or Draw GUI) event.
	draw = function() {

		var _t = current_time / 1000;
		var _u = uiScale;

		// idle motion (like the title letters), fading out while hovered
		var _idle = fxIdle ? 1 - hoverAnim.value : 0;
		var _bob  = dsin(_t * 120 + phase) * 2 * _u * _idle;

		// squash & stretch. One number: positive = wide and short, negative = tall and thin.
		// Using x * (1 + s) and y / (1 + s) keeps the area (volume) the same, which is what sells it.
		var _wob = dsin(_t * 1400) * juice;
		var _sq  = squashAnim.value
		         + _wob * 0.08                                    // click wobble
		         + dsin(_t * 150 + phase + 90) * 0.025 * _idle;   // idle breathing
		_sq = clamp(_sq, -0.6, 0.6);
		var _sx = scaleAnim.value * (1 + _sq);
		var _sy = scaleAnim.value / (1 + _sq);

		var _ang = angle + _wob * 10 + dsin(_t * 90 + phase) * 1.5 * _idle;
		var _shx = dsin(_t * 4000) * shake * 10 * _u              // denied shake
		         + dsin(_t * 3000) * holdProgress * 3 * _u * (fxWobble ? 1 : 0);       // hold tremble
		var _lift = liftAnim.value;

		// ---- colour ----
		var _col = merge_colour(baseCol, hoverCol, hoverAnim.value);
		if (rainbow) _col = merge_colour(make_color_hsv(((_t * 70) + phase) mod 255, 170, 235), c_white, hoverAnim.value * 0.35);
		if (toggle)  _col = merge_colour(_col, toggleCol, toggleAnim.value);
		_col = merge_colour(_col, c_red, deniedFlash * 0.7);
		var _a = 1;
		if (!enabled) {
			_col = merge_colour(_col, c_gray, 0.6);
			_a   = 0.55;
		}
		var _dark = merge_colour(_col, c_black, 0.45);

		// remember draw state, restore it at the end
		var _prevFont   = draw_get_font();
		var _prevColour = draw_get_colour();
		var _prevAlpha  = draw_get_alpha();
		var _prevHalign = draw_get_halign();
		var _prevValign = draw_get_valign();

		var _hw = w / 2;
		var _hh = h / 2;
		var _r  = radius;
		var _b  = border;

		matrix_set(matrix_world, matrix_build(x + _shx, y + _bob - _lift * 4 * _u, 0, 0, 0, -_ang, _sx, _sy, 1));

		// hover glow: a few soft halos that pulse
		if (fxGlow && hoverAnim.value > 0.01) {
			for (var _gi = 1; _gi <= 3; _gi++) {
				var _ge = _gi * 4 * _u;
				draw_set_alpha(hoverAnim.value * (0.10 + 0.04 * dsin(_t * 300)) * _a);
				draw_roundrect_colour_ext(-_hw - _ge, -_hh - _ge, _hw + _ge, _hh + _ge, _r + _ge, _r + _ge, hoverCol, hoverCol, false);
			}
		}

		// shockwave rings: outlines that expand and fade behind the button
		var _rc = merge_colour(hoverCol, c_white, 0.3);
		draw_set_colour(_rc);
		for (var _rn = 0; _rn < array_length(rings); _rn++) {
			var _rp = rings[_rn].t / rings[_rn].dur;
			var _ex = EaseOutCubic(_rp, 0, 1, 1) * 36 * _u;
			draw_set_alpha((1 - _rp) * 0.7 * _a);
			for (var _k = 0; _k < max(1, round(2 * _u)); _k++) {
				var _e = _ex + _k;
				draw_roundrect_colour_ext(-_hw - _e, -_hh - _e, _hw + _e, _hh + _e, _r + _e, _r + _e, _rc, _rc, true);
			}
		}

		// shadow: drifts further away as the button lifts
		if shadow {
			var _so = lerp(3, 9, _lift) * _u;
			draw_set_colour(c_black);
			draw_set_alpha(0.35 * _a);
			draw_roundrect_colour_ext(-_hw + 2 * _u, -_hh + _so, _hw + 2 * _u, _hh + _so, _r, _r, c_black, c_black, false);
		}

		// dark border, then the body inside it
		draw_set_alpha(_a);
		draw_roundrect_colour_ext(-_hw, -_hh, _hw, _hh, _r, _r, _dark, _dark, false);
		draw_roundrect_colour_ext(-_hw + _b, -_hh + _b, _hw - _b, _hh - _b, max(0, _r - 2 * _u), max(0, _r - 2 * _u), _col, _col, false);

		// gloss across the top half
		if (gloss) {
		    draw_set_alpha(0.18 * _a);
		    draw_roundrect_colour_ext(-_hw + _b + 2 * _u, -_hh + _b + 2 * _u, _hw - _b - 2 * _u, 0, max(0, _r - 4 * _u), max(0, _r - 4 * _u), c_white, c_white, false);
		}

		// hold-to-confirm fill
		if (holdProgress > 0.01) {
			var _fx = lerp(-_hw + _b, _hw - _b, holdProgress);
			draw_set_alpha(0.35 * _a);
			draw_roundrect_colour_ext(-_hw + _b, -_hh + _b, _fx, _hh - _b, max(0, _r - 2 * _u), max(0, _r - 2 * _u), c_white, c_white, false);
		}

		// shine sweep: a soft white bar that crosses the button when hover starts
		var _p = shineAnim.value;
		if (_p > 0 && _p < 1) {
			var _barW = w * 0.25;
			var _bc   = lerp(-_hw - _barW, _hw + _barW, _p);
			var _lo   = -_hw + _b;
			var _hi   =  _hw - _b;
			var _x1   = clamp(_bc - _barW, _lo, _hi);
			var _xm   = clamp(_bc,         _lo, _hi);
			var _x2   = clamp(_bc + _barW, _lo, _hi);
			var _top  = -_hh + _b;
			var _bot  =  _hh - _b;
			var _peak = 0.5 * _a;

			draw_primitive_begin(pr_trianglestrip);
			draw_vertex_colour(_x1, _top, c_white, 0);
			draw_vertex_colour(_x1, _bot, c_white, 0);
			draw_vertex_colour(_xm, _top, c_white, _peak);
			draw_vertex_colour(_xm, _bot, c_white, _peak);
			draw_vertex_colour(_x2, _top, c_white, 0);
			draw_vertex_colour(_x2, _bot, c_white, 0);
			draw_primitive_end();
		}

		// click flash
		if (flash > 0) {
			draw_set_alpha(flash * 0.6 * _a);
			draw_roundrect_colour_ext(-_hw + _b, -_hh + _b, _hw - _b, _hh - _b, max(0, _r - 2 * _u), max(0, _r - 2 * _u), c_white, c_white, false);
		}

		// toggle LED, on the left
		var _tx = 0;     // text shifts right a little to make room for the LED
		if (toggle) {
			_tx = h * 0.12;
			var _lx = -_hw + _b + h * 0.28;
			var _lr = h * 0.09;
			var _ledOff = make_color_rgb(40, 40, 48);
			var _ledOn  = merge_colour(toggleCol, c_white, 0.55);
			var _led    = merge_colour(_ledOff, _ledOn, toggleAnim.value);
			draw_set_alpha(_a);
			draw_circle_colour(_lx, 0, _lr + 2 * _u, c_black, c_black, false);
			draw_circle_colour(_lx, 0, _lr, _led, _led, false);
			if (toggleAnim.value > 0.01) {
				draw_set_alpha(0.25 * toggleAnim.value * _a);
				draw_circle_colour(_lx, 0, _lr * 2, _ledOn, _ledOn, false);
			}
		}

		// ---- label ----
		// The size comes from the button itself, so it always scales with it:
		//  1) line height ~42% of the button height (times textScale)
		//  2) shrink if wider than the button's inner width
		//  3) a little pop when setLabel() changes it
		if (font != -1) draw_set_font(font);
		var _ts   = (h * 0.42) / max(1, string_height("M")) * textScale;
		var _maxW = (w - _b * 2 - _tx * 2) * 0.9;
		var _tw   = string_width(label) * _ts;
		if (_tw > _maxW) _ts *= _maxW / _tw;
		_ts *= 1 + textPop * 0.25;
		_tw = string_width(label) * _ts;

		var _waveAmt = wave ? hoverAnim.value : 0;
		draw_set_valign(fa_middle);

		// pass 0 = soft drop shadow, pass 1 = the text itself
		for (var _pass = 0; _pass < 2; _pass++) {
			var _ox = (_pass == 0) ? 1 * _u : 0;
			var _oy = (_pass == 0) ? 2 * _u : 0;
			draw_set_colour(_pass == 0 ? c_black : textCol);
			draw_set_alpha((_pass == 0 ? 0.3 : 1) * _a);

			if (_waveAmt < 0.02) {
				draw_set_halign(fa_center);
				draw_text_transformed(_tx + _ox, _oy, label, _ts, _ts, 0);
			} else {
				// wavy: draw letter by letter, each on its own sine phase
				draw_set_halign(fa_left);
				var _lcx = _tx - _tw / 2;
				for (var _ci = 1; _ci <= string_length(label); _ci++) {
					var _ch = string_char_at(label, _ci);
					var _wy = dsin(_t * 500 + _ci * 50) * _waveAmt * h * 0.05;
					draw_text_transformed(_lcx + _ox, _oy + _wy, _ch, _ts, _ts, 0);
					_lcx += string_width(_ch) * _ts;
				}
			}
		}

		// badge: red bubble in the top-right corner
		if (badge > 0) {
			var _bx = _hw - h * 0.1;
			var _by = -_hh + h * 0.1;
			var _br = h * 0.24 * (1 + badgePop * 0.35);
			var _bs = (_br * 1.05) / max(1, string_height("M"));
			var _red = make_color_rgb(230, 50, 60);
			draw_set_alpha(_a);
			draw_circle_colour(_bx, _by, _br + 2 * _u, c_white, c_white, false);
			draw_circle_colour(_bx, _by, _br, _red, _red, false);
			draw_set_halign(fa_center);
			draw_set_colour(c_white);
			draw_text_transformed(_bx, _by, (badge > 9) ? "9+" : string(badge), _bs, _bs, 0);
		}

		matrix_set(matrix_world, matrix_build_identity());

		// sparks live in screen space, outside the button's transform
		draw_set_colour(merge_colour(hoverCol, c_white, 0.5));
		for (var _i = 0; _i < array_length(sparks); _i++) {
			var _sp = sparks[_i];
			draw_set_alpha(_sp.life / _sp.maxLife);
			draw_rectangle(_sp.x - _sp.size / 2, _sp.y - _sp.size / 2, _sp.x + _sp.size / 2, _sp.y + _sp.size / 2, false);
		}

		draw_set_font(_prevFont);
		draw_set_colour(_prevColour);
		draw_set_alpha(_prevAlpha);
		draw_set_halign(_prevHalign);
		draw_set_valign(_prevValign);
	};
}
