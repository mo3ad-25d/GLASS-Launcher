shader_type canvas_item;

uniform float distortion_strength : hint_range(0.0, 0.1) = 0.04;
uniform vec2 tilt_offset = vec2(0.0, 0.0);
uniform vec2 screen_size = vec2(1080.0, 2400.0); // حجم الشاشة التقريبي
uniform vec2 layer_size = vec2(2080.0, 3400.0); // حجم الطبقة المكبرة

void fragment() {
    // تصحيح الإحداثيات: نجعل الصورة تتمدد على كامل الشاشة رغم أن الطبقة أكبر
    vec2 corrected_uv = (UV * layer_size - (layer_size - screen_size) * 0.5) / screen_size;
    
    // إضافة الموجة
    float wave_x = sin(corrected_uv.y * 20.0 + tilt_offset.x * 10.0) * distortion_strength;
    float wave_y = cos(corrected_uv.x * 20.0 + tilt_offset.y * 10.0) * distortion_strength;
    
    vec2 distorted_uv = corrected_uv + vec2(wave_x, wave_y);
    
    vec4 color = texture(TEXTURE, distorted_uv);
    COLOR = color;
    COLOR.a = 0.7;
}
