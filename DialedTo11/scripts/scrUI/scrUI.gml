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


// Font for measuring and drawing. -1 = GameMaker's default font.
#macro UI_TOOLTIP_FONT -1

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
	var titlePillHalf = (min(UI_TOOLTIP_MAX_TEXT_WIDTH, string_width(tooltip.titleText)) / 2 + 5) * scale;
	var titlePillH    = string_height_ext(tooltip.titleText, -1, UI_TOOLTIP_MAX_TEXT_WIDTH) * scale;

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
