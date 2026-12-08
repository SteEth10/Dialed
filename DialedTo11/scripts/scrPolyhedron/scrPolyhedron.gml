// ======================================================================
// WIREFRAME CUBE VFX
// The same maths as oMatrix:
//   1. build a rotation matrix
//   2. transform every vertex by it
//   3. perspective divide  (screen = centre + xy * depth / (z + depth))
//   4. draw the edges as lines
//
// USAGE
//   Create:  fx = new WireVFX(x, y, 64, { colour: c_aqua, style: "turntable", speed: 1 });
//   Step:    fx.update();
//   Draw:    fx.draw();
//
//   fx.kick(0.35, c_orange);     squash & stretch hop, fading to a new colour
//   fx.setColour(c_red);         fade to a new colour
//   fx.setSpeed(-2);             degrees per frame, eases there; negative = reverse
//   fx.setStyle("tick");         change how it rotates, carries on from the current pose
//   fx.solid = !fx.solid;        toggle hiding the edges behind the cube's faces
//
// OPTIONS (all optional)
//   colour        line colour (default c_white)
//   width         line width in pixels (default 2)
//   fade          0..1, how much darker the back edges are (default 0.5)
//   depth         camera distance in cube radii, smaller = more perspective (default 4)
//   solid         true = only draw the edges you'd see if the cube had faces (default false)
//   ax, ay, az    starting angles in degrees (default 0)
//   style         rotation style, see below (default "tumble")
//   speed         degrees per frame, negative = reverse (default 1)
//   plus the style settings listed below
//
// ROTATION STYLES
//   Straight, one direction forever:
//     "turntable"  round the vertical (Y) axis
//     "roll"       over the horizontal (X) axis
//     "wheel"      flat in the screen (Z axis)
//     "diagonal"   round the line through two opposite corners
//     "axis"       round any axis:                        { axis: [1, 0.5, 0] }
//     "tick"       snaps round in steps, easing into each: { axis: [0, 1, 0], step: 90 }
//   Busier:
//     "tumble"     all three axes at once:                { spinX: 1, spinY: 1, spinZ: 1 }
//     "precess"    spinning top, its axis circles:        { tilt: 30 }
//     "wander"     keeps turning while nodding:           { nod: 25 }
//     "swing"      rocks back and forth:                  { axis: [0, 1, 0], amount: 50 }
//   WIRE_STYLES holds every name, for picking one at random.
// ======================================================================

#macro WIRE_STYLES ["turntable", "roll", "wheel", "diagonal", "axis", "tick", "tumble", "precess", "wander", "swing"]


/// @desc Reads an optional setting from an options struct, with a default.
function __wireOpt(_struct, _key, _default) {
	if (is_struct(_struct) && variable_struct_exists(_struct, _key)) return _struct[$ _key];
	return _default;
}

/// @desc X, Y and Z rotation matrices (degrees) multiplied together, like oMatrix.
function wireRotation(_ax, _ay, _az) {
	var _x = [
		1, 0,          0,          0,
		0, dcos(_ax),  -dsin(_ax), 0,
		0, dsin(_ax),  dcos(_ax),  0,
		0, 0,          0,          1
	];
	var _y = [
		dcos(_ay),  0, dsin(_ay), 0,
		0,          1, 0,         0,
		-dsin(_ay), 0, dcos(_ay), 0,
		0,          0, 0,         1
	];
	var _z = [
		dcos(_az), -dsin(_az), 0, 0,
		dsin(_az), dcos(_az),  0, 0,
		0,         0,          1, 0,
		0,         0,          0, 1
	];
	return matrix_multiply(matrix_multiply(_z, _y), _x);
}

/// @desc A rotation of _angle degrees round any axis [x, y, z] (Rodrigues' formula).
function wireAxisRotation(_axis, _angle) {
	var _ux = _axis[0], _uy = _axis[1], _uz = _axis[2];
	var _len = sqrt(_ux * _ux + _uy * _uy + _uz * _uz);
	if (_len <= 0) return matrix_build_identity();
	_ux /= _len; _uy /= _len; _uz /= _len;

	var _c = dcos(_angle);
	var _s = dsin(_angle);
	var _t = 1 - _c;

	return [
		_c + _ux * _ux * _t,         _uy * _ux * _t + _uz * _s,   _uz * _ux * _t - _uy * _s,   0,
		_ux * _uy * _t - _uz * _s,   _c + _uy * _uy * _t,         _uz * _uy * _t + _ux * _s,   0,
		_ux * _uz * _t + _uy * _s,   _uy * _uz * _t - _ux * _s,   _c + _uz * _uz * _t,         0,
		0,                           0,                           0,                           1
	];
}


/// @desc A spinning wireframe cube centred on (_x, _y), _size pixels from centre to corner.
function WireVFX(_x, _y, _size, _opts = undefined) constructor {

	x    = _x;
	y    = _y;
	size = _size;

	width = __wireOpt(_opts, "width", 2);
	fade  = __wireOpt(_opts, "fade",  0.5);
	camDepth = max(1.1, __wireOpt(_opts, "depth", 4));
	solid    = __wireOpt(_opts, "solid", false);

	// cube corners at distance 1 from the centre, and the 12 edges between them
	var _k = 1 / sqrt(3);
	verts = [
		[-_k, -_k, -_k], [_k, -_k, -_k], [_k, _k, -_k], [-_k, _k, -_k],
		[-_k, -_k,  _k], [_k, -_k,  _k], [_k, _k,  _k], [-_k, _k,  _k]
	];
	edges = [
		[0, 1], [1, 2], [2, 3], [3, 0],   // front
		[4, 5], [5, 6], [6, 7], [7, 4],   // back
		[0, 4], [1, 5], [2, 6], [3, 7]    // joining
	];
	// the 6 faces (corner indices), and which 2 faces meet at each edge
	faces = [
		[0, 1, 2, 3], [4, 5, 6, 7],   // front, back
		[0, 1, 5, 4], [3, 2, 6, 7],   // top, bottom
		[0, 3, 7, 4], [1, 2, 6, 5]    // left, right
	];
	edgeFaces = array_create(12);
	for (var e = 0; e < 12; e++) {
		edgeFaces[e] = [];
		for (var f = 0; f < 6; f++) {
			if (array_contains(faces[f], edges[e][0]) && array_contains(faces[f], edges[e][1])) {
				array_push(edgeFaces[e], f);
			}
		}
	}

	screenX     = array_create(8, 0);
	screenY     = array_create(8, 0);
	screenZ     = array_create(8, 0);
	faceVisible = array_create(6, true);
	edgeZ       = array_create(12, 0);
	edgeOrder   = array_create(12, 0);

	// colour, blended by setColour / kick
	colour     = __wireOpt(_opts, "colour", c_white);
	colourFrom = colour;
	colourTo   = colour;
	colourT    = 1;

	// squash & stretch spring (0 = resting)
	squash    = 0;
	squashVel = 0;

	// speed in degrees per frame, eased by setSpeed
	spinSpeed       = __wireOpt(_opts, "speed", 1);
	spinSpeedTarget = spinSpeed;

	// starting pose. Each style rotates on top of this, and changing
	// style folds the current pose into it, so nothing ever jumps.
	baseMatrix    = wireRotation(__wireOpt(_opts, "ax", 0), __wireOpt(_opts, "ay", 0), __wireOpt(_opts, "az", 0));
	currentMatrix = baseMatrix;


	/// @desc Fades to a new colour.
	setColour = function(_colour) {
		colourFrom = colour;
		colourTo   = _colour;
		colourT    = 0;
	};

	/// @desc Squash & stretch hop: stretches tall, springs through a squash, settles.
	/// _amount about 0.2 (soft) to 0.5 (big). _colour optional.
	kick = function(_amount = 0.35, _colour = undefined) {
		squash    = -_amount;
		squashVel = 0;
		if (_colour != undefined) setColour(_colour);
	};

	/// @desc Degrees per frame, negative = reverse. Eases there.
	setSpeed = function(_speed) {
		spinSpeedTarget = _speed;
	};

	/// @desc Changes the rotation style (see ROTATION STYLES at the top).
	setStyle = function(_style, _opts = undefined) {
		baseMatrix = currentMatrix;
		style = _style;

		switch (_style) {
			case "turntable": axis = [0, 1, 0]; break;
			case "roll":      axis = [1, 0, 0]; break;
			case "wheel":     axis = [0, 0, 1]; break;
			case "diagonal":  axis = [1, 1, 1]; break;
			default:          axis = __wireOpt(_opts, "axis", [0, 1, 0]); break;
		}
		step   = __wireOpt(_opts, "step",   90);
		tilt   = __wireOpt(_opts, "tilt",   30);
		nod    = __wireOpt(_opts, "nod",    25);
		amount = __wireOpt(_opts, "amount", 50);
		spinX  = __wireOpt(_opts, "spinX",  1);
		spinY  = __wireOpt(_opts, "spinY",  1);
		spinZ  = __wireOpt(_opts, "spinZ",  1);

		// every style starts at "no extra rotation"
		angle      = 0;
		tickTimer  = 0;
		tickTarget = 0;
		tickLag    = 0;
	};

	/// @desc The rotation the current style adds on top of the base pose.
	styleMatrix = function() {
		switch (style) {
			case "tumble":
				return wireRotation(angle * spinX, angle * spinY, angle * spinZ);

			case "precess":
				// spin round Y, tip over, circle slowly round Y, tip back
				var _m = matrix_multiply(wireAxisRotation([0, 1, 0], angle), wireRotation(tilt, 0, 0));
				_m = matrix_multiply(_m, wireRotation(0, angle * 0.2, 0));
				return matrix_multiply(_m, wireRotation(-tilt, 0, 0));

			case "wander":
				return wireRotation(dsin(angle * 0.7) * nod, angle, dsin(angle * 0.45) * nod);

			case "swing":
				return wireAxisRotation(axis, dsin(angle) * amount);

			case "tick":
				return wireAxisRotation(axis, tickTarget - tickLag);

			default:   // turntable, roll, wheel, diagonal, axis
				return wireAxisRotation(axis, angle);
		}
	};

	/// @desc Call every Step.
	update = function() {
		spinSpeed = lerp(spinSpeed, spinSpeedTarget, 0.08);
		angle    += spinSpeed;

		// tick: every "step" degrees of travel, move the target on a step.
		// tickLag is how far behind the target the cube is; it shrinks each frame.
		tickTimer += abs(spinSpeed);
		if (tickTimer >= step) {
			tickTimer  -= step;
			tickTarget += step * sign(spinSpeed);
			tickLag    += step * sign(spinSpeed);
		}
		tickLag *= 0.8;

		currentMatrix = matrix_multiply(baseMatrix, styleMatrix());

		// squash springs back to 0
		squashVel += -squash * 0.25;
		squashVel *= 0.82;
		squash    += squashVel;

		// colour fade
		if (colourT < 1) {
			colourT = min(1, colourT + 0.12);
			colour  = merge_colour(colourFrom, colourTo, colourT);
		}
	};

	/// @desc Call every Draw.
	draw = function() {
		var _m  = currentMatrix;
		var _sq = clamp(squash, -0.8, 0.8);
		var _w  = size * (1 + _sq);   // x * (1 + s) and y / (1 + s) keeps the area the same
		var _h  = size / (1 + _sq);

		// rotate + perspective-divide every corner
		for (var i = 0; i < 8; i++) {
			var _vx = verts[i][0], _vy = verts[i][1], _vz = verts[i][2];
			var _rx = _m[0] * _vx + _m[4] * _vy + _m[8]  * _vz;
			var _ry = _m[1] * _vx + _m[5] * _vy + _m[9]  * _vz;
			var _rz = _m[2] * _vx + _m[6] * _vy + _m[10] * _vz;   // -1 = nearest, 1 = furthest
			var _p  = camDepth / (_rz + camDepth);
			screenX[i] = x + _rx * _p * _w;
			screenY[i] = y + _ry * _p * _h;
			screenZ[i] = _rz;
		}

		// solid: a face can be seen when it faces the camera. For a cube centred on
		// the origin, the face centre is also its outward direction, so with the camera
		// at z = -camDepth it faces us when  centreZ < -(centre distance squared) / camDepth.
		// An edge is drawn if either of the two faces it joins can be seen.
		if (solid) {
			for (var f = 0; f < 6; f++) {
				var _fz = (screenZ[faces[f][0]] + screenZ[faces[f][1]] + screenZ[faces[f][2]] + screenZ[faces[f][3]]) / 4;
				faceVisible[f] = _fz < -(1 / 3) / camDepth;
			}
		}

		// depth sort: furthest edges first, so nearer ones draw on top
		for (var i = 0; i < 12; i++) {
			edgeZ[i]     = screenZ[edges[i][0]] + screenZ[edges[i][1]];
			edgeOrder[i] = i;
		}
		for (var i = 1; i < 12; i++) {           // insertion sort, 12 items
			var _e = edgeOrder[i];
			var j  = i - 1;
			while (j >= 0 && edgeZ[edgeOrder[j]] < edgeZ[_e]) {
				edgeOrder[j + 1] = edgeOrder[j];
				j--;
			}
			edgeOrder[j + 1] = _e;
		}

		// edges, darker toward the back
		var _back = merge_colour(colour, c_black, fade);
		for (var k = 0; k < 12; k++) {
			var _i = edgeOrder[k];
			if (solid && !faceVisible[edgeFaces[_i][0]] && !faceVisible[edgeFaces[_i][1]]) continue;

			var _a = edges[_i][0];
			var _b = edges[_i][1];
			draw_line_width_colour(
				screenX[_a], screenY[_a], screenX[_b], screenY[_b], width,
				merge_colour(colour, _back, (screenZ[_a] + 1) / 2),
				merge_colour(colour, _back, (screenZ[_b] + 1) / 2)
			);
		}
	};

	setStyle(__wireOpt(_opts, "style", "tick"), _opts);
}
