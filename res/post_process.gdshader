shader_type canvas_item;

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_nearest;

uniform vec4 in_colour1;
uniform vec4 in_colour2;
uniform vec4 in_colour3;
uniform vec4 in_colour4;

uniform vec4 out_colour1;
uniform vec4 out_colour2;
uniform vec4 out_colour3;
uniform vec4 out_colour4;

void fragment() {

	vec4 in_col = textureLod(screen_texture, SCREEN_UV, 0.0);
	int in_col_i = 0;


	float[4] diffs = {
		length(in_col-in_colour1),
		length(in_col-in_colour2),
		length(in_col-in_colour3),
		length(in_col-in_colour4)
		};

	int min_diff_i;
	lowp float min_diff = 99.0;
	for (int i=0; i<4; i++){
		if (diffs[i] < min_diff){
			min_diff = diffs[i];
			min_diff_i = i;
		}
	}

	switch (min_diff_i){
		case 0:
			COLOR = out_colour1;
			break;
		case 1:
			COLOR = out_colour2;
			break;
		case 2:
			COLOR = out_colour3;
			break;
		case 3:
			COLOR = out_colour4;
			break;
	};

	/*
	float r = (FRAGCOORD.x) * SCREEN_PIXEL_SIZE.x;
	float g = (FRAGCOORD.y) * SCREEN_PIXEL_SIZE.y;
	float b = -r;
	COLOR = vec4(r, g, b, 1.0);
	*/
	//COLOR.rgb = in_col.rgb;
	//COLOR.a = 1.0;


}

//void light() {
//	// Called for every pixel for every light affecting the CanvasItem.
//	// Uncomment to replace the default light processing function with this one.
//}
