shader_type canvas_item;
// Passe le sprite en niveaux de gris, puis le teinte avec la couleur des gènes.

// Une valeur par lièvre (« instance ») : ils partagent tous le même matériau.
// En vec3 et non en couleur : Godot convertirait une Color et assombrirait les gènes.
instance uniform vec3 fur_color = vec3(1.0);
// Force du dessin (contours, ombres) : 0 = silhouette unie, 1 = très contrasté.
uniform float contrast : hint_range(0.0, 1.0) = 0.6;

void fragment() {
	vec4 pixel = texture(TEXTURE, UV);
	float light = dot(pixel.rgb, vec3(0.299, 0.587, 0.114));
	float shade = mix(1.0, min(light * 1.6, 1.0), contrast);
	COLOR = vec4(fur_color * shade, pixel.a);
}
