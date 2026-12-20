//draw_set_colour(make_colour_rgb(30, 40, 45));
//draw_rectangle(x - itemWidth / 2, y - itemHeight / 2, x + itemWidth / 2, y + itemHeight / 2, false);
draw_set_colour(c_white);

var halfWidth = itemWidth/2;
var halfHeight = itemHeight/2;

// Texture coordinates:
//
// Top Left = (0,0)
// Top Right = (1,0)
// Bottom Right = (1,1)
// Bottom Left = (0,1)

var vertices = [
    [-halfWidth, -halfHeight, 0],
    [ halfWidth, -halfHeight, 0],
    [ halfWidth,  halfHeight, 0],
    [-halfWidth,  halfHeight, 0]
];

//Rotate vertices using the vertices matrix array ;)
var points = array_create(4);

for (var i = 0; i < 4; i++)
{
    points[i] = rotatePoint3D(
        vertices[i][0],
        vertices[i][1],
        vertices[i][2],

        rotX,
        rotY,
        rotZ 
    );
}

//Transfer points from local to global space
for (var i = 0; i < 4; i++){
    points[i][0] += posX;
    points[i][1] += posY;
    points[i][2] += posZ;
}

//Project into 2D 
var screen = array_create(4);

for (var i = 0; i < 4; i++){
	screen[i] = convert3Dto2D(
        points[i][0],
        points[i][1],
        points[i][2],
        cameraZ,
        fov
    );
}


//Get sprite texture
var _tex = sprite_get_texture(activeSprite, activeSubimage);

#region DRAW 3D QUAD
draw_primitive_begin_texture(pr_trianglelist, _tex);

// TRIANGLE 1
// Top-left
draw_vertex_texture(x + screen[0][0], y + screen[0][1], 0, 0);

// Top-right
draw_vertex_texture(x + screen[1][0], y + screen[1][1], 1, 0);

// Bottom-right
draw_vertex_texture(x + screen[2][0], y + screen[2][1], 1, 1);

// TRIANGLE 2
// Top-left
draw_vertex_texture(x + screen[0][0], y + screen[0][1], 0, 0);

// Bottom-right
draw_vertex_texture(x + screen[2][0], y + screen[2][1], 1, 1);

// Bottom-left
draw_vertex_texture(x + screen[3][0], y + screen[3][1], 0, 1);

draw_primitive_end();
#endregion


if drawKillSprite {
var _tex2 = sprite_get_texture(sKill, 0);
#region DRAW 3D QUAD
draw_primitive_begin_texture(pr_trianglelist, _tex2);

// TRIANGLE 1
// Top-left
draw_vertex_texture(x + screen[0][0], y + screen[0][1], 0, 0);

// Top-right
draw_vertex_texture(x + screen[1][0], y + screen[1][1], 1, 0);

// Bottom-right
draw_vertex_texture(x + screen[2][0], y + screen[2][1], 1, 1);

// TRIANGLE 2
// Top-left
draw_vertex_texture(x + screen[0][0], y + screen[0][1], 0, 0);

// Bottom-right
draw_vertex_texture(x + screen[2][0], y + screen[2][1], 1, 1);

// Bottom-left
draw_vertex_texture(x + screen[3][0], y + screen[3][1], 0, 1);

draw_primitive_end();
#endregion
}


