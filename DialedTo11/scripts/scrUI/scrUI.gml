/// Loads the Monocraft pixel font (OFL licence) at the three sizes the game uses.
/// The fonts are sprites (sFontSmall/Main/Big: one frame per character, space to ~),
/// drawn from Monocraft at its native 9px grid and scaled x2, x3 and x5 so every
/// font pixel is a whole number of screen pixels. Sprite fonts work the same on
/// every platform, including the web build, where font_add() draws nothing.
function loadFonts() {
	var _characters = "";
	for (var i = 32; i <= 126; i++) _characters += chr(i);

	global.fontSmall = font_add_sprite_ext(sFontSmall, _characters, false, 0);
	global.fontMain  = font_add_sprite_ext(sFontMain,  _characters, false, 0);
	global.fontBig   = font_add_sprite_ext(sFontBig,   _characters, false, 0);
	global.gothic    = global.fontBig;
	draw_set_font(global.fontMain);
}

//  rounded hover tooltip: title + wrapped description, pops in with a
//  spring, shrinks away when nothing is hovered, stays on screen.
//
//  USAGE
//    Create (a controller object) : global.tooltip = uiTooltipCreate();
//    Step   (each hoverable item) : if (mouseIsOverMe) {
//                                       uiTooltipShow(global.tooltip, "Title", "Description",
//                                                     guiXAboveMe, guiYAboveMe);
//                                   }
//    End Step (controller)        : uiTooltipUpdate(global.tooltip);
//    Draw GUI (controller)        : uiTooltipDraw(global.tooltip);
//
//  "Show" must be called EVERY step the item is hovered. If nobody calls it
//  during a step, the tooltip hides itself. Positions are GUI pixels.


// Font for measuring and drawing (loaded in oGame Create).
#macro UI_TOOLTIP_FONT global.fontSmall

// Description lines wrap after this many pixels.
#macro UI_TOOLTIP_MAX_TEXT_WIDTH 190

// Space between the panel's edge and its text, in pixels.
#macro UI_TOOLTIP_PADDING_PIXELS 10

// Space between the anchor point and the bottom of the tooltip, in pixels.
#macro UI_TOOLTIP_GAP_ABOVE_ANCHOR_PIXELS 8

// How strongly the pop-in spring pulls toward its target, and how much speed
// it keeps each step (higher "kept" = bouncier).
#macro UI_TOOLTIP_SPRING_STIFFNESS 1
#macro UI_TOOLTIP_SPRING_VELOCITY_KEPT 0.25

// Speed the pop-up pops up :))
#macro UI_TOOLTIP_POPUP_SPEED 0.5


/// @desc Make the tooltip. Make one and keep it in a global.
function uiTooltipCreate() {
    return {
        titleText: "",
        descriptionText: "",
        width: 0,
        height: 0,
        titleheight: 0,

        anchorX: 0,
        anchorY: 0,

        // Pop-in spring. 0 = hidden, 1 = full size.
        scale: 0,
        scaleVelocity: 0,
        scaleTarget: 0,

        wasShownThisStep: false,

        borderColor: make_colour_rgb(0, 157, 255),
        fillColor:   make_colour_rgb(38, 50, 56)
    };
}


/// @desc Ask for the tooltip to be visible. Call every step while hovered.
function uiTooltipShow(tooltip, titleText, descriptionText, anchorX, anchorY) {
    // If it was hidden, jump straight to the anchor and pop in from there.
    if (tooltip.scale < 0.05) {
        tooltip.anchorX = anchorX;
        tooltip.anchorY = anchorY;
    }
    

    tooltip.wasShownThisStep = true;
    tooltip.scaleTarget = 1;
    tooltip.titleText = titleText;
    tooltip.descriptionText = descriptionText;

    // Measure the text so the panel can wrap around it.
    draw_set_font(UI_TOOLTIP_FONT);
    var titleWidth = string_width(titleText);
    var descriptionWidth = min(string_width(descriptionText), UI_TOOLTIP_MAX_TEXT_WIDTH);
    var descriptionHeight = string_height_ext(descriptionText, -1, UI_TOOLTIP_MAX_TEXT_WIDTH);

    tooltip.titleheight = string_height(titleText);
    tooltip.width  = max(titleWidth, descriptionWidth) + UI_TOOLTIP_PADDING_PIXELS * 2;
    tooltip.height = UI_TOOLTIP_PADDING_PIXELS * 2 + tooltip.titleheight + 4 + descriptionHeight;

    // Glide toward a moved anchor (e.g. sliding between neighbouring items).
    tooltip.anchorX = lerp(tooltip.anchorX, anchorX, UI_TOOLTIP_POPUP_SPEED);
    tooltip.anchorY = lerp(tooltip.anchorY, anchorY, UI_TOOLTIP_POPUP_SPEED);
}


/// @desc Call once per step, after every item has had its chance to call Show.
function uiTooltipUpdate(tooltip) {
    // Nobody asked this step: shrink away.
    if (!tooltip.wasShownThisStep) tooltip.scaleTarget = 0;
    tooltip.wasShownThisStep = false;

    // Spring: pull toward target, lose some speed, move.
    tooltip.scaleVelocity += (tooltip.scaleTarget - tooltip.scale) * UI_TOOLTIP_SPRING_STIFFNESS;
    tooltip.scaleVelocity *= UI_TOOLTIP_SPRING_VELOCITY_KEPT;
    tooltip.scale         += tooltip.scaleVelocity;
}


/// @desc Call from a Draw GUI event.
function uiTooltipDraw(tooltip) {
    var scale = tooltip.scale;
    if (scale < 0.02) exit;   // hidden (also skips the tiny negative overshoot)

    var halfWidth  = tooltip.width / 2 +5; //buffer for the sides (+5)
    var halfHeight = tooltip.height / 2;

    // Centered above the anchor, then kept fully on screen.
    var centerX = clamp(tooltip.anchorX, halfWidth + 4, display_get_gui_width() - halfWidth - 4);
    var centerY = clamp(tooltip.anchorY - UI_TOOLTIP_GAP_ABOVE_ANCHOR_PIXELS - halfHeight,
                        halfHeight + 4, display_get_gui_height() - halfHeight - 4);

    var scaledHalfWidth  = halfWidth * scale;
    var scaledHalfHeight = halfHeight * scale;
    var borderThickness  = 3;
	
	
    draw_set_alpha(min(scale, 1));

    // Border = a slightly bigger rounded rect under the fill.
    draw_set_colour(tooltip.borderColor);
    draw_roundrect_ext(centerX - scaledHalfWidth, centerY - scaledHalfHeight,
                       centerX + scaledHalfWidth, centerY + scaledHalfHeight, 14, 14, false);
    draw_set_colour(tooltip.fillColor);
    draw_roundrect_ext(centerX - scaledHalfWidth + borderThickness, centerY - scaledHalfHeight + borderThickness,
                       centerX + scaledHalfWidth - borderThickness, centerY + scaledHalfHeight - borderThickness, 11, 11, false);

    // Text: both lines centered horizontally, anchored at their top edge.
	 // Title
	draw_set_font(UI_TOOLTIP_FONT);
	draw_set_halign(fa_center);
	draw_set_valign(fa_top);

	var titleTopY    = centerY - scaledHalfHeight + UI_TOOLTIP_PADDING_PIXELS * scale;
	var titlePillHalf = (string_width(tooltip.titleText) / 2 + 5) * scale; // panel is sized to the full title, so the pill can be too
	var titlePillH    = string_height(tooltip.titleText) * scale;

	draw_set_colour(c_white);
	draw_roundrect_ext(centerX - titlePillHalf, titleTopY,
	                   centerX + titlePillHalf, titleTopY + titlePillH,
	                   20 * scale, 20 * scale, false);
	draw_set_colour(c_black);
	draw_text_transformed(centerX, titleTopY, tooltip.titleText, scale, scale, 0);

	// Description
	var descriptionTopY = titleTopY + (tooltip.titleheight + 4) * scale;
	var descPillHalf    = (min(UI_TOOLTIP_MAX_TEXT_WIDTH, string_width(tooltip.descriptionText)) / 2 + 5) * scale;
	var descPillH       = string_height_ext(tooltip.descriptionText, -1, UI_TOOLTIP_MAX_TEXT_WIDTH) * scale;

	draw_set_colour(c_white);
	draw_roundrect_ext(centerX - descPillHalf, descriptionTopY,
	                   centerX + descPillHalf, descriptionTopY + descPillH,
	                   10 * scale, 10 * scale, false);
	draw_set_colour(c_black);
	draw_text_ext_transformed(centerX, descriptionTopY, tooltip.descriptionText,
	                          -1, UI_TOOLTIP_MAX_TEXT_WIDTH, scale, scale, 0);
    // Put the drawing settings back the way we found them.
    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
    draw_set_colour(c_white);
    draw_set_alpha(1);
}


/// Draws "$price" in a small rounded tag centred on (_x, _y).
/// The tag is gold when you can afford it and red when you can't.
function drawPriceTag(_x, _y, _price, _canAfford) {
	var _text = "$" + string(_price);
	draw_set_font(global.fontSmall);
	_x = round(_x); // whole pixels keep the pixel font sharp
	_y = round(_y);

	var _halfWidth  = string_width(_text) / 2 + 8;
	var _halfHeight = string_height(_text) / 2 + 1;
	var _left   = _x - _halfWidth;
	var _top    = _y - _halfHeight;
	var _right  = _x + _halfWidth;
	var _bottom = _y + _halfHeight;

	// tag
	draw_set_colour(_canAfford ? make_colour_rgb(255, 205, 60) : make_colour_rgb(225, 60, 60));
	draw_roundrect_ext(_left, _top, _right, _bottom, 10, 10, false);
	draw_set_colour(c_black);
	draw_roundrect_ext(_left, _top, _right, _bottom, 10, 10, true);

	// price
	draw_set_halign(fa_center);
	draw_set_valign(fa_middle);
	draw_text(_x, _y, _text);

	draw_set_halign(fa_left);
	draw_set_valign(fa_top);
	draw_set_colour(c_white);
}

/// Side-to-side offset for a "can't afford that" wobble.
/// Set the timer to 1 on a failed buy and count it down to 0.
function denyShake(_timer) {
	return sin(_timer * 40) * 8 * _timer;
}



//  EFFECT POP-UPS
//  Short lines of text in the top-left corner that float up and fade out.
//  Call showEffectPopup("Apple: +5") whenever an effect happens.

global.effectPopups = [];

/// Adds a line of pop-up text.
function showEffectPopup(_text, _colour = c_white) {
	array_push(global.effectPopups, { text: _text, colour: _colour, life: 1 });
}

/// Draws the pop-ups (Draw GUI) and fades each one out over about 1.5 seconds.
function drawEffectPopups() {
	draw_set_font(global.fontSmall);
	draw_set_halign(fa_left);
	draw_set_valign(fa_top);

	var _lineHeight = string_height("A") + 4;

	for (var i = array_length(global.effectPopups) - 1; i >= 0; i--) {
		var _popup = global.effectPopups[i];

		_popup.life -= 1 / 90;
		if (_popup.life <= 0) {
			array_delete(global.effectPopups, i, 1);
			continue;
		}

		var _x = 20;
		var _y = 30 + i * _lineHeight - (1 - _popup.life) * 24; // drifts upwards as it fades

		draw_set_alpha(_popup.life);
		draw_set_colour(c_black);
		draw_text(_x + 2, _y + 2, _popup.text); // shadow
		draw_set_colour(_popup.colour);
		draw_text(_x, _y, _popup.text);
	}

	draw_set_alpha(1);
	draw_set_colour(c_white);
}


//==============================================================================
//  SOUND CLIPS
//  The sound files start with silence (and sndButtonClick holds 4 clicks),
//  so each sound plays just its useful slice, found from the waveforms:
//  start = seconds into the file, length = seconds to play.
//
//  Ear fatigue: volumes are matched from measured loudness (the click was
//  ~10 dB louder than the rest), sounds fade out instead of cutting off,
//  pitches stay in a narrow range, and repeats get a slight random pitch.
//==============================================================================

global.soundClips = [];
global.lastClickTime = 0;

#macro SOUND_FADE_MS 120 // every clip fades out over this long instead of cutting off

/// Plays _length seconds of _sound starting _start seconds in, then fades it out.
function playSoundClip(_sound, _start, _length, _gain = 1, _pitch = 1) {
	var _voice = audio_play_sound(_sound, 5, false, _gain, _start, _pitch);
	var _endTime = current_time + (_length / _pitch) * 1000;
	array_push(global.soundClips, { voice: _voice, fadeAt: _endTime - SOUND_FADE_MS, stopAt: _endTime, fading: false });
	return _voice;
}

/// Fades a playing clip out early (used when a new charge interrupts the old one).
function fadeOutSoundClip(_voice, _fadeMs = 60) {
	for (var i = 0; i < array_length(global.soundClips); i++) {
		var _clip = global.soundClips[i];
		if (_clip.voice != _voice) continue;
		audio_sound_gain(_voice, 0, _fadeMs);
		_clip.fading = true;
		_clip.stopAt = min(_clip.stopAt, current_time + _fadeMs);
	}
}

/// Fades and stops clips once their slice has played. Call every step.
function updateSoundClips() {
	for (var i = array_length(global.soundClips) - 1; i >= 0; i--) {
		var _clip = global.soundClips[i];
		if (!_clip.fading && current_time >= _clip.fadeAt) {
			audio_sound_gain(_clip.voice, 0, SOUND_FADE_MS);
			_clip.fading = true;
		}
		if (current_time >= _clip.stopAt) {
			audio_stop_sound(_clip.voice);
			array_delete(global.soundClips, i, 1);
		}
	}
}

/// A tiny random pitch change so repeated sounds don't feel mechanical.
function pitchVariety(_amount = 0.04) {
	return 1 + random_range(-_amount, _amount);
}

// gains bring every sound's loud part to about the same level (click a bit under, it plays the most)
function playClickSound() {
	if (current_time - global.lastClickTime < 60) return; // no stacked clicks
	global.lastClickTime = current_time;
	playSoundClip(sndButtonClick, 1.82, 0.12, 0.18, pitchVariety());
}
function playSwooshInSound()  { playSoundClip(sndSwoosh1, 0.60, 0.70, 0.65, pitchVariety()); }
function playSwooshOutSound() { playSoundClip(sndSwoosh2, 0.60, 0.78, 0.65, pitchVariety()); }

/// Polyhedron charge-up: pitch rises gently with the number; above 7 it's the big charge.
function playChargeSound(_number) {
	var _pitch = 0.85 + _number * 0.03; // 0.88 at 1 up to 1.18 at 11
	if (_number > 7) return playSoundClip(sndCharge3, 0.75, 1.80, 0.45, _pitch); // bright and loud, so quieter and shorter
	return playSoundClip(sndCharge, 1.22, 0.96, 0.75, _pitch);
}
