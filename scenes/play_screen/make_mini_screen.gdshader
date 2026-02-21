shader_type canvas_item;

uniform sampler2D SCREEN_TEXTURE : hint_screen_texture, filter_linear_mipmap;
uniform float downscale = 1.0;
uniform float pixel_size = 1.0;
uniform vec2 viewport_size;

void fragment() {

    vec2 uv = UV;
    vec2 screen_uv = uv;
    vec2 pixel_step = pixel_size / viewport_size;
    screen_uv = floor(screen_uv / pixel_step) * pixel_step;
    COLOR = texture(SCREEN_TEXTURE, screen_uv);
}