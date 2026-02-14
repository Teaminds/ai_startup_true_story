shader_type canvas_item;

uniform float pixel_size = 2096.0;
uniform sampler2D SCREEN_TEXTURE : hint_screen_texture, filter_linear_mipmap;

void fragment() {
    vec2 screen_pixel = SCREEN_UV / SCREEN_PIXEL_SIZE;
    screen_pixel = floor(screen_pixel / pixel_size) * pixel_size;
    vec2 snapped_uv = screen_pixel * SCREEN_PIXEL_SIZE;
    COLOR = texture(SCREEN_TEXTURE, snapped_uv);
}

void vertex() {
	// Called for every vertex the material is visible on.
}

//void fragment() {
	//// Called for every pixel the material is visible on.
//}

//void light() {
//	// Called for every pixel for every light affecting the CanvasItem.
//	// Uncomment to replace the default light processing function with this one.
//}
