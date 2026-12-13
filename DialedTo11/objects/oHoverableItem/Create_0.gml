array_push(global.physicalCardIDs, id);

// Have a fallback if struct does not pass through
if (!variable_instance_exists(id, "card")) card = undefined;

if (card != undefined) {
    activeSprite        = card.sprite;
    activeSubimage      = card.frameIndex;
    itemTitleText       = card.name;
    itemDescriptionText = card.desc;
} else {
    activeSprite        = Sprite1;
    activeSubimage      = 0;
    itemTitleText       = "Title";
    itemDescriptionText = "Description...";
}

baseWidth  = sprite_get_width(activeSprite);
baseHeight = sprite_get_height(activeSprite);
itemWidth  = baseWidth;
itemHeight = baseHeight;

drawKillSprite = false;

//hand layout, layoutHand overwrites these
cardScale   = 1;
targetScale = 1;
targetX     = x;
handDepth   = -999;

//hover pop, multiplied on top of the layout scale
hoverScale    = 1;
hoverScaleMax = 1.2; //how big the hovered card gets



//Visual Vertex shifting

rotX = 0;
rotY = 0;
rotZ = 0;

cameraZ = 2000;
fov = 40

maxTilt = 25;
tiltSpeed = 0.12;

mouseInCard   = false; //mouse is inside this card's hover area
mouseOverCard = false; //this card won the hover, only one card at a time

//Position of card in 3D world
posX = 0;
posY = 0;
posZ = 0;

nearClip = 1;
farClip = 5000;

function rotatePoint3D(_x, _y, _z, _rotX, _rotY, _rotZ){
	var radianX = degtorad(_rotX);
	var radianY = degtorad(_rotY);
	var radianZ = degtorad(_rotZ);
	
	//Rotate around X
	var cosX = cos(radianX);
	var sinX = sin(radianX);

    var y1 =
        _y * cosX -
        _z * sinX;

    var z1 =
        _y * sinX +
        _z * cosX;

    _y = y1;
    _z = z1;


    // Rotate around Y
    var cosY = cos(radianY);
    var sinY = sin(radianY);

    var x2 =
        _x * cosY +
        _z * sinY;

    var z2 =
        -_x * sinY +
        _z * cosY;


    _x = x2;
    _z = z2;

    // ROTATION AROUND Z
    var cosZ = cos(radianZ);
    var sinZ = sin(radianZ);

    var x3 =
        _x * cosZ -
        _y * sinZ;

    var y3 =
        _x * sinZ +
        _y * cosZ;


    _x = x3;
    _y = y3;


    return [_x, _y, _z];
}
	
function convert3Dto2D(_x, _y, _z, _cameraZ, _fov) {
	var _depth = _cameraZ - _z;
	
	_depth = max(_depth, 0.001);
	
	//Focal length
	var focal = 
		(display_get_width() * 0.5 /
		tan(degtorad(_fov) * 0.5));
		
	//Perspective
	var scale =
		focal / _depth;
		
	//Project
	var screenX = _x * scale;
	var screenY = _y * scale;
	
	return[
		screenX,
		screenY,
		_depth
	];
}
	
//hardcoded anim to move up into room view
moveUp = 300;
animUp = animate(y, y - moveUp, 60, EaseOutCubic);

