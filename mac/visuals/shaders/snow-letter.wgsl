const table_0: array<vec4<f32>, 9> = array<vec4<f32>, 9>(vec4<f32>(0.12f, 0f, 0.34f, 0.42f), vec4<f32>(-0.38f, 0.3f, 0.26f, 0.3f), vec4<f32>(0.64f, 0.29f, 0.24f, 0.9f), vec4<f32>(0.62f, -0.29f, 0.21f, 0.5f), vec4<f32>(-0.64f, -0.33f, 0.4f, 0.75f), vec4<f32>(-0.19f, -0.42f, 0.075f, 0.1f), vec4<f32>(0.3f, 0.43f, 0.07f, 0.7f), vec4<f32>(-0.83f, 0.17f, 0.1f, 0.2f), vec4<f32>(0.9f, 0f, 0.08f, 0.5f));
const table_1: array<vec4<f32>, 9> = array<vec4<f32>, 9>(vec4<f32>(0.9f, 0.86f, 0f, -1f), vec4<f32>(0.3f, 0.74f, 0.0042f, 2f), vec4<f32>(-0.5f, 0.8f, 0.005f, 1f), vec4<f32>(1.2f, 0.8f, 0.0028f, 3f), vec4<f32>(0.2f, 0.78f, 0.011f, 0f), vec4<f32>(0.6f, 0.7f, 0.0035f, 3f), vec4<f32>(0.1f, 0.8f, 0.004f, 0f), vec4<f32>(0.4f, 0.65f, 0.004f, 1f), vec4<f32>(0.4f, 0.7f, 0.002f, 2f));
const table_2: array<vec4<f32>, 9> = array<vec4<f32>, 9>(vec4<f32>(-1f, 0f, 0f, 0f), vec4<f32>(0f, 1f, 0.97f, 0.22f), vec4<f32>(1f, 0f, 0.95f, 0.34f), vec4<f32>(0.3f, 0.7f, 0.9f, 0.2f), vec4<f32>(1f, 0.35f, 0.95f, 0.42f), vec4<f32>(0f, 0.3f, 0.9f, 0.3f), vec4<f32>(0f, 0f, 0.75f, 0.6f), vec4<f32>(1f, 0f, 0.9f, 0.4f), vec4<f32>(0f, 0.9f, 0.9f, 0.3f));
struct U {
uRes: vec2<f32>,
uTime: f32,
uLoop: f32,
uTravel: f32,
uLevel: f32,
uLow: f32,
uMid: f32,
uHigh: f32,
uDrone: f32,
uPad: f32,
uTexture: f32,
uPhrase: f32,
uHits: f32,
uCue: f32,
uKeys: f32,
uMic: f32,
uEnergy: f32,
uSpace: f32,
uTone: f32,
uSize: f32,
uHue: f32,
uCalm: f32,
uPull: f32,
uArcMid: f32,
uArcWide: f32,
uVar: f32,
uBands: array<f32, 16>,
uKind: array<vec3<f32>, 5>,
uOwn: array<f32, 8>,
uWorld: f32,
uStand: vec4<f32>,
uBend: vec3<f32>,
uTones: array<vec3<f32>, 3>,
uToned: f32,
uMistFrom: f32,
uEdge: f32,
uTouch: vec4<f32>,
uMist: vec4<f32>,
}
@group(0) @binding(0)
var<storage> given: U;
@group(0) @binding(1)
var uMapT: texture_2d<f32>;
@group(0) @binding(2)
var uMapS: sampler;
var<private> snPlates: vec2<f32>;
var<private> snBare: f32;
var<private> snD: f32;
var<private> snK: f32;
var<private> snG: vec2<f32>;
var<private> snFront: vec4<f32>;
var<private> snBack: vec4<f32>;
var<private> snPart: f32;
var<private> snU: f32;
var<private> snHeart: f32;
var<private> snRim: f32;
var<private> snTip: f32;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e436 = (*p);
(*p) = fract((_e436 * vec2<f32>(105.354f, 406.228f)));
let _e439 = (*p);
let _e440 = (*p);
let _e443 = (*p);
(*p) = (_e443 + vec2(dot(_e439, (_e440 + vec2<f32>(47.04f, 47.04f)))));
let _e447 = (*p)[0u];
let _e449 = (*p)[1u];
return fract((_e447 * _e449));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e436 = (*c);
let _e444 = (*c)[2u];
let _e448 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e436.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e448)) * _e444);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e438 = (*c_1);
let _e443 = (*c_1);
let _e449 = (*c_1)[2u];
let _e451 = (*c_1)[1u];
let _e454 = mix(vec4<f32>(_e438.z, _e438.y, -1f, 0.6666667f), vec4<f32>(_e443.y, _e443.z, 0f, -0.33333334f), vec4(step(_e449, _e451)));
q = _e454;
let _e457 = (*c_1)[0u];
let _e462 = (*c_1)[0u];
let _e467 = q[0u];
let _e468 = (*c_1)[0u];
r = mix(vec4<f32>(_e454.x, _e454.y, _e454.w, _e457), vec4<f32>(_e462, _e454.y, _e454.z, _e454.x), vec4(step(_e467, _e468)));
let _e473 = r[0u];
let _e475 = r[3u];
let _e477 = r[1u];
let _e479 = (_e473 - min(_e475, _e477));
let _e481 = r[2u];
let _e482 = r[3u];
let _e483 = r[1u];
let _e490 = r[0u];
let _e493 = r[0u];
return vec3<f32>(abs((_e481 + ((_e482 - _e483) / ((6f * _e479) + 0.000001f)))), (_e479 / (_e490 + 0.000001f)), _e493);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_4604_: bool;
let _e440 = given.uCalm;
let _e441 = (_e440 <= 0f);
phi_4604_ = _e441;
if _e441 {
let _e443 = given.uPull;
phi_4604_ = (_e443 <= 0f);
}
let _e446 = phi_4604_;
if _e446 {
let _e447 = (*c_2);
return _e447;
}
let _e448 = (*c_2);
param = _e448;
let _e449 = gradeToHsv_f((&param));
h = _e449;
let _e451 = given.uArcMid;
let _e453 = given.uArcWide;
let _e455 = h[0u];
let _e463 = h[1u];
let _e466 = h[2u];
param_1 = vec3<f32>(fract((_e451 + (_e453 * sin((6.2831855f * (_e455 - 0.32f)))))), (_e463 * 0.9f), _e466);
let _e468 = gradeToRgb_f((&param_1));
let _e469 = (*c_2);
let _e471 = given.uPull;
(*c_2) = mix(_e469, _e468, vec3(_e471));
let _e474 = (*c_2);
let _e476 = (*c_2);
(*c_2) = mix(_e476, vec3(dot(_e474, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e440));
let _e480 = min(_e440, 0.5f);
let _e481 = (*c_2);
return ((_e481 * (1f - (0.2f * _e480))) + vec3((0.024f * _e480)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e437 = (*turn);
let _e438 = (_e437 * 6.2831855f);
let _e439 = cos(_e438);
let _e440 = (*c_3);
let _e442 = (*c_3);
let _e447 = (*c_3);
return (((_e440 * _e439) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e442) * sin(_e438))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e447)) * (1f - _e439)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e436 = (*c_4);
return dot(_e436, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_5197_: f32;
var phi_5198_: vec3<f32>;
var phi_5199_: f32;
let _e440 = (*c_5);
let _e444 = given.uTouch[0u];
(*c_5) = (min(_e440, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e444)));
let _e448 = (*c_5);
let _e451 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e448, vec3((1f + (select(1.1f, 0.7f, (_e451 < 0f)) * _e451)))), vec3<f32>(0f, 0f, 0f));
let _e459 = (*c_5);
param_2 = _e459;
let _e460 = worldLight_f((&param_2));
let _e463 = given.uTouch[3u];
phi_5197_ = _e460;
if (_e463 > 0f) {
let _e465 = (*c_5);
(*c_5) = max((_e465 + vec3((_e463 * (1f - (2f * min(_e460, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e473 = (*c_5);
param_3 = _e473;
let _e474 = worldLight_f((&param_3));
phi_5197_ = _e474;
}
let _e476 = phi_5197_;
let _e478 = given.uToned;
if (_e478 > 0f) {
let _e480 = clamp(_e476, 0f, 1f);
if (_e480 < 0.5f) {
let _e484 = given.uTones[0i];
let _e487 = given.uTones[1i];
phi_5198_ = mix(_e484, _e487, vec3(smoothstep(0f, 0.5f, _e480)));
} else {
let _e493 = given.uTones[1i];
let _e496 = given.uTones[2i];
phi_5198_ = mix(_e493, _e496, vec3(smoothstep(0.5f, 1f, _e480)));
}
let _e501 = phi_5198_;
let _e502 = (*c_5);
(*c_5) = mix(_e502, _e501, vec3(_e478));
}
let _e505 = (*c_5);
param_4 = _e505;
let _e506 = worldLight_f((&param_4));
let _e508 = (*c_5);
let _e511 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e506), _e508, vec3((1f + (select(1.2f, 1f, (_e511 < 0f)) * _e511)))), vec3<f32>(0f, 0f, 0f));
let _e521 = given.uMist[3u];
if (_e521 > 0f) {
let _e524 = (*p_1)[1u];
let _e526 = clamp((0.5f + _e524), 0f, 1f);
let _e528 = given.uMistFrom;
if (_e528 < 0f) {
phi_5199_ = mix(1f, (1f - _e526), -(_e528));
} else {
phi_5199_ = mix(1f, _e526, _e528);
}
let _e535 = phi_5199_;
let _e536 = (*c_5);
let _e538 = given.uMist;
(*c_5) = mix(_e536, _e538.xyz, vec3(clamp((_e521 * mix(1f, (1.4f * _e535), abs(_e528))), 0f, 1f)));
}
let _e547 = (*c_5);
let _e549 = given.uEdge;
let _e550 = (*p_1);
return (_e547 * (1f - (_e549 * smoothstep(0.3f, 1.05f, length((_e550 * vec2<f32>(0.8f, 1.1f)))))));
}
fn snLoud_f(k: ptr<function, i32>) -> f32 {
var phi_4807_: f32;
var phi_4808_: f32;
var phi_4809_: f32;
let _e436 = (*k);
if (_e436 == 0i) {
let _e439 = given.uDrone;
phi_4809_ = _e439;
} else {
let _e440 = (*k);
if (_e440 == 1i) {
let _e443 = given.uPad;
phi_4808_ = _e443;
} else {
let _e444 = (*k);
if (_e444 == 2i) {
let _e447 = given.uTexture;
phi_4807_ = _e447;
} else {
let _e449 = given.uPhrase;
phi_4807_ = _e449;
}
let _e451 = phi_4807_;
phi_4808_ = _e451;
}
let _e453 = phi_4808_;
phi_4809_ = _e453;
}
let _e455 = phi_4809_;
return _e455;
}
fn snStain_f(c_6: ptr<function, vec3<f32>>, k_1: ptr<function, f32>) -> vec3<f32> {
let _e437 = (*k_1);
(*k_1) = min(_e437, 0.5f);
let _e439 = (*c_6);
let _e441 = (*c_6)[0u];
let _e443 = (*c_6)[1u];
let _e445 = (*c_6)[2u];
let _e451 = (*k_1);
let _e454 = (*k_1);
return (mix(vec3<f32>(1f, 1f, 1f), (_e439 / vec3(max(max(_e441, max(_e443, _e445)), 0.02f))), vec3(_e451)) * (1f + (0.16f * _e454)));
}
fn noise_f(p_2: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_5: vec2<f32>;
var param_6: vec2<f32>;
var param_7: vec2<f32>;
var param_8: vec2<f32>;
let _e441 = (*p_2);
let _e442 = floor(_e441);
let _e443 = (*p_2);
let _e444 = fract(_e443);
f = ((_e444 * _e444) * (vec2<f32>(3f, 3f) - (_e444 * 2f)));
param_5 = _e442;
let _e449 = hash21_f((&param_5));
param_6 = (_e442 + vec2<f32>(1f, 0f));
let _e451 = hash21_f((&param_6));
let _e453 = f[0u];
param_7 = (_e442 + vec2<f32>(0f, 1f));
let _e456 = hash21_f((&param_7));
param_8 = (_e442 + vec2<f32>(1f, 1f));
let _e458 = hash21_f((&param_8));
let _e459 = f[0u];
let _e462 = f[1u];
return mix(mix(_e449, _e451, _e453), mix(_e456, _e458, _e459), _e462);
}
fn band_f(x: ptr<function, f32>) -> f32 {
let _e436 = (*x);
let _e438 = (clamp(_e436, 0f, 1f) * 15f);
let _e440 = i32(floor(_e438));
let _e443 = given.uBands[_e440];
let _e448 = given.uBands[min((_e440 + 1i), 15i)];
return mix(_e443, _e448, fract(_e438));
}
fn hash11_f(n: ptr<function, f32>) -> f32 {
let _e436 = (*n);
return fract((sin((_e436 * 127.1f)) * 43758.547f));
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_353_: bool;
var phi_360_: bool;
var phi_367_: bool;
let _e437 = (*uv)[0u];
let _e438 = (_e437 < 0f);
phi_353_ = _e438;
if !(_e438) {
let _e440 = (*uv)[0u];
phi_353_ = (_e440 > 1f);
}
let _e443 = phi_353_;
phi_360_ = _e443;
if !(_e443) {
let _e446 = (*uv)[1u];
phi_360_ = (_e446 < 0f);
}
let _e449 = phi_360_;
phi_367_ = _e449;
if !(_e449) {
let _e452 = (*uv)[1u];
phi_367_ = (_e452 > 1f);
}
let _e455 = phi_367_;
if _e455 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e456 = (*uv);
let _e457 = textureSample(uMapT, uMapS, _e456);
return _e457;
}
fn snHere_f(a: ptr<function, f32>) -> f32 {
let _e436 = (*a);
return smoothstep(0.01f, 0.08f, _e436);
}
fn snAt_f(u: ptr<function, f32>) -> vec2<f32> {
var param_9: vec2<f32>;
var param_10: vec2<f32>;
var param_11: f32;
var param_12: vec2<f32>;
var param_13: f32;
let _e441 = (*u);
(*u) = clamp(_e441, 0f, 1f);
let _e443 = (*u);
param_9 = vec2<f32>(_e443, 0.8f);
let _e445 = piece_f((&param_9));
let _e447 = (*u);
param_10 = vec2<f32>(_e447, 0.55f);
let _e449 = piece_f((&param_10));
param_11 = max(_e445.w, _e449.w);
let _e452 = snHere_f((&param_11));
let _e453 = (*u);
param_12 = vec2<f32>(_e453, 0.28f);
let _e455 = piece_f((&param_12));
param_13 = _e455.w;
let _e457 = snHere_f((&param_13));
return vec2<f32>(_e452, _e457);
}
fn snNow_f(u_1: ptr<function, f32>) -> f32 {
let _e436 = (*u_1);
let _e438 = given.uLoop;
let _e439 = (_e436 - _e438);
let _e440 = (_e439 * 5f);
return (exp(((((_e439 * -5f) * _e440) * _e440) * _e440)) * smoothstep(0f, 0.08f, min(_e438, (1f - _e438))));
}
fn snStill_f(u_2: ptr<function, f32>) -> vec2<f32> {
var param_14: f32;
var param_15: f32;
var param_16: f32;
var param_17: f32;
var phi_4780_: vec2<f32>;
let _e440 = (*u_2);
param_14 = _e440;
let _e441 = snNow_f((&param_14));
let _e442 = (*u_2);
param_15 = _e442;
let _e443 = snAt_f((&param_15));
if (_e441 < 0.01f) {
phi_4780_ = _e443;
} else {
let _e445 = (*u_2);
param_16 = (_e445 - 0.06f);
let _e447 = snAt_f((&param_16));
let _e448 = (*u_2);
param_17 = (_e448 + 0.06f);
let _e450 = snAt_f((&param_17));
phi_4780_ = mix(_e443, min(_e443, min(_e447, _e450)), vec2(_e441));
}
let _e456 = phi_4780_;
return _e456;
}
fn snAdd_f(d: ptr<function, f32>, g: ptr<function, vec2<f32>>) {
let _e437 = (*d);
let _e438 = snD;
let _e441 = snK;
let _e444 = clamp((0.5f + ((0.5f * (_e437 - _e438)) / _e441)), 0f, 1f);
let _e445 = snG;
let _e446 = (*g);
snG = mix(_e445, _e446, vec2(_e444));
let _e449 = snD;
let _e450 = (*d);
let _e452 = snK;
snD = (mix(_e449, _e450, _e444) + ((_e452 * _e444) * (1f - _e444)));
return;
}
fn snFlake6_f(p_3: ptr<function, vec2<f32>>, b: ptr<function, f32>, form: ptr<function, vec4<f32>>) {
var q_1: vec2<f32>;
var param_18: f32;
var param_19: vec2<f32>;
var param_20: f32;
var param_21: vec2<f32>;
var param_22: f32;
var param_23: vec2<f32>;
var param_24: f32;
var param_25: vec2<f32>;
var param_26: f32;
var param_27: vec2<f32>;
var param_28: f32;
var param_29: vec2<f32>;
var param_30: f32;
var param_31: vec2<f32>;
var f_1: vec2<f32>;
var param_32: f32;
var param_33: vec2<f32>;
var param_34: vec2<f32>;
var param_35: f32;
var param_36: vec2<f32>;
var param_37: f32;
var param_38: vec2<f32>;
var param_39: f32;
var param_40: vec2<f32>;
var param_41: f32;
var param_42: f32;
var param_43: vec2<f32>;
var param_44: f32;
var param_45: vec2<f32>;
var slope: vec2<f32>;
var param_46: f32;
var b1_: vec2<f32>;
var b2_: vec2<f32>;
var phi_4784_: f32;
var phi_4785_: f32;
var phi_4786_: f32;
var phi_4790_: f32;
var phi_4787_: f32;
var phi_4788_: f32;
var phi_4792_: f32;
var phi_4791_: f32;
var phi_4794_: f32;
var phi_4793_: f32;
var phi_4799_: f32;
var phi_4797_: f32;
var phi_4795_: f32;
var phi_4800_: f32;
var phi_4805_: vec2<f32>;
snD = -1f;
snG = vec2<f32>(0f, 0f);
let _e472 = (*b);
snK = (_e472 * 1.2f);
snBack = vec4<f32>(0f, 0f, 0f, 0f);
snFront = vec4<f32>(0f, 0f, 0f, 0f);
snPart = 0f;
snU = 0f;
snHeart = 0f;
snRim = 1f;
snTip = 0f;
let _e474 = (*p_3);
let _e475 = length(_e474);
if ((_e475 > 1.06f) || (_e475 < 0.00001f)) {
return;
}
let _e480 = (*p_3)[1u];
let _e482 = (*p_3)[0u];
let _e486 = floor(((atan2(_e480, _e482) * 0.95492965f) + 0.5f));
let _e487 = (*p_3);
let _e489 = (_e486 * 1.0471976f);
let _e490 = cos(_e489);
let _e491 = sin(_e489);
let _e494 = (*p_3);
q_1 = vec2<f32>(dot(_e487, vec2<f32>(_e490, _e491)), dot(_e494, vec2<f32>(-(_e491), _e490)));
let _e500 = q_1[1u];
let _e502 = select(1f, -1f, (_e500 < 0f));
let _e504 = q_1[0u];
let _e505 = q_1[1u];
let _e506 = abs(_e505);
let _e508 = (*b);
let _e509 = (*b);
let _e513 = sqrt(((_e506 * _e506) + ((_e508 * _e509) * 0.6f)));
let _e514 = (_e506 * 0.577f);
let _e515 = (_e504 + _e514);
let _e517 = (*form)[3u];
let _e519 = (*form)[0u];
let _e520 = (_e519 < 0f);
let _e522 = (*form)[2u];
let _e523 = (_e517 - _e515);
let _e524 = (_e523 * 0.866f);
param_18 = _e524;
param_19 = vec2<f32>(-0.866f, -0.5f);
snAdd_f((&param_18), (&param_19));
let _e525 = (_e517 * 0.8f);
let _e527 = (1f - _e525);
let _e529 = clamp(((_e504 - _e525) / _e527), 0f, 1f);
snU = clamp(((_e515 - _e525) / _e527), 0f, 1f);
if _e520 {
phi_4784_ = 0f;
} else {
let _e534 = (*b);
phi_4784_ = (_e534 * 0.5f);
}
let _e537 = phi_4784_;
let _e541 = (((_e522 - _e504) - (_e513 * 0.577f)) * 0.866f);
let _e544 = vec2<f32>(0f, (-(_e506) / _e513));
let _e545 = (mix(0.034f, 0.018f, _e529) - _e513);
if (_e545 < _e541) {
param_20 = _e545;
param_21 = _e544;
snAdd_f((&param_20), (&param_21));
} else {
param_22 = _e541;
param_23 = vec2<f32>(-0.866f, ((-0.5f * _e506) / _e513));
snAdd_f((&param_22), (&param_23));
}
if _e520 {
let _e551 = snPlates[0u];
phi_4785_ = _e551;
} else {
let _e552 = (*form)[0u];
phi_4785_ = _e552;
}
let _e554 = phi_4785_;
if _e520 {
let _e556 = snPlates[1u];
phi_4786_ = _e556;
} else {
let _e558 = (*form)[1u];
phi_4786_ = _e558;
}
let _e560 = phi_4786_;
let _e563 = (mix(_e517, 0.7f, _e554) * _e522);
let _e565 = (_e554 * mix(0.15f, 0.06f, _e560));
phi_4790_ = _e563;
phi_4787_ = _e565;
if _e520 {
let _e566 = snBare;
let _e570 = snBare;
phi_4790_ = max(_e563, (_e517 + (0.17f * _e566)));
phi_4787_ = max(_e565, (0.085f * _e570));
}
let _e574 = phi_4790_;
let _e576 = phi_4787_;
let _e579 = given.uOwn[1i];
let _e580 = (_e579 < 0f);
phi_4788_ = _e576;
if _e580 {
phi_4788_ = (_e576 * (1f + _e579));
}
let _e584 = phi_4788_;
let _e589 = ((_e584 * (1f - ((0.8f * _e560) * _e529))) - _e506);
let _e592 = (((_e574 - _e504) - _e514) * 0.866f);
let _e596 = ((((_e504 - (_e517 - 0.05f)) - _e514) * 0.866f) + 0.02f);
if (_e584 > 0.002f) {
let _e598 = min(_e592, _e596);
snPart = smoothstep(0f, 0.01f, min(_e589, _e598));
if (_e589 < _e598) {
param_24 = _e589;
param_25 = vec2<f32>(0f, -1f);
snAdd_f((&param_24), (&param_25));
} else {
if (_e592 < _e596) {
param_26 = _e592;
param_27 = vec2<f32>(-0.866f, -0.5f);
snAdd_f((&param_26), (&param_27));
} else {
param_28 = _e596;
param_29 = vec2<f32>(0.866f, -0.5f);
snAdd_f((&param_28), (&param_29));
}
}
}
let _e603 = (_e579 > 0f);
if _e603 {
let _e604 = (_e517 * 0.55f);
let _e607 = (0.5f * ((_e522 * 0.98f) - _e604));
let _e608 = (0.29f * _e522);
let _e612 = vec2<f32>(_e607, _e608);
let _e613 = (vec2<f32>(((_e504 - _e604) - _e607), _e506) / _e612);
let _e614 = length(_e613);
let _e617 = (0.8f * min(_e607, _e608));
param_30 = (((0.9999f - _e614) * _e617) - (0.3f * (1f - _e579)));
param_31 = (((-(_e613) / _e612) / vec2((_e614 + 0.0001f))) * _e617);
snAdd_f((&param_30), (&param_31));
}
let _e628 = (_e504 - _e514);
let _e631 = (24.639944f * (_e628 - 0.215f));
let _e635 = ((_e628 - 0.1725f) + (0.026f * sin((_e631 + 3.1415927f))));
let _e638 = (1f - (0.64063853f * cos(_e631)));
let _e640 = floor((_e635 * 11.764706f));
let _e642 = ((_e640 + 0.5f) * 0.085f);
let _e643 = (_e506 * 1.1547f);
let _e646 = (((_e635 - _e642) * 0.866f) / _e638);
let _e650 = (_e640 - (floor((_e640 / 3f)) * 3f));
let _e651 = (_e650 == 0f);
let _e654 = (1f - (0.64063853f * select(-0.4f, 0.95f, _e651)));
let _e661 = (_e642 + (0.1725f + (0.026f * sin((24.639944f * (_e642 - 0.0425f))))));
let _e665 = (*form)[0u];
let _e667 = (*form)[1u];
phi_4792_ = _e667;
phi_4791_ = _e665;
if _e520 {
param_32 = clamp(((_e661 - _e525) / _e527), 0f, 1f);
let _e668 = snStill_f((&param_32));
f_1 = _e668;
let _e670 = f_1[0u];
let _e672 = f_1[1u];
let _e673 = snU;
param_33 = vec2<f32>(_e673, 0.78f);
let _e675 = piece_f((&param_33));
snFront = _e675;
let _e676 = snU;
param_34 = vec2<f32>(_e676, 0.32f);
let _e678 = piece_f((&param_34));
snBack = _e678;
phi_4792_ = _e672;
phi_4791_ = _e670;
}
let _e680 = phi_4792_;
let _e682 = phi_4791_;
phi_4794_ = _e680;
phi_4793_ = _e682;
if _e603 {
phi_4794_ = (_e680 * (1f - _e579));
phi_4793_ = mix(_e682, 0.5f, _e579);
}
let _e687 = phi_4794_;
let _e689 = phi_4793_;
phi_4799_ = _e687;
phi_4797_ = _e689;
if _e580 {
phi_4799_ = mix(_e687, max(_e687, 0.75f), -(_e579));
phi_4797_ = (_e689 * (1f + _e579));
}
let _e696 = phi_4799_;
let _e698 = phi_4797_;
param_35 = (_e640 + 3f);
let _e700 = hash11_f((&param_35));
param_36 = vec2<f32>((_e640 + 9f), (((_e486 * 2f) + _e502) + 20f));
let _e706 = hash21_f((&param_36));
if _e651 {
phi_4795_ = 1f;
} else {
phi_4795_ = select(0.66f, 0.42f, (_e650 == 1f));
}
let _e714 = phi_4795_;
let _e717 = (0.6f * _e696);
phi_4800_ = ((min((0.8f * _e661), ((_e522 - _e661) * 1.1f)) * clamp(((((0.1f + (0.5f * _e698)) + _e717) * mix(0.75f, 1f, _e700)) * _e714), 0f, 1f)) * (0.9f + (0.1f * _e706)));
if (_e661 < _e517) {
phi_4800_ = 0f;
}
let _e729 = phi_4800_;
let _e731 = (*b);
let _e732 = (*b);
let _e736 = sqrt(((_e646 * _e646) + ((_e731 * _e732) * 0.4f)));
let _e737 = (_e646 / _e736);
let _e740 = clamp((_e643 / max(_e729, 0.001f)), 0f, 1f);
let _e754 = (_e729 * smoothstep(0.02f, 0.06f, _e729));
snTip = (smoothstep(0.75f, 1f, (_e643 / max(_e754, 0.02f))) * step(0.02f, _e754));
let _e772 = (*b);
let _e773 = (((0.036805f / _e638) - abs(_e646)) - _e772);
let _e775 = min((min((((((min(0.085f, (0.085f / _e654)) * 0.433f) * mix(0.42f, 0.94f, (_e698 * (1f - (0.7f * _e696))))) * (1f - ((0.5f * _e696) * _e740))) + _e537) * (1f + (((0.7f * _e698) * (1f - _e717)) * (_e740 - 0.75f)))), (_e754 * 0.5f)) - _e736), _e773);
let _e777 = (_e736 * 0.577f);
let _e779 = (((_e754 - _e643) - _e777) * 0.866f);
if (_e754 > 0.01f) {
if (_e775 < _e779) {
param_37 = _e775;
param_38 = (vec2<f32>(0.866f, -0.5f) * -(_e737));
snAdd_f((&param_37), (&param_38));
} else {
param_39 = _e779;
param_40 = (vec2<f32>(-0.433f, -0.749956f) - ((vec2<f32>(0.866f, -0.5f) * _e737) * 0.5f));
snAdd_f((&param_39), (&param_40));
}
let _e787 = snPart;
let _e791 = snPart;
snPart = max(_e787, ((2f * step(0f, min(_e775, _e779))) * step(_e791, 0.5f)));
let _e795 = (_e643 - _e777);
let _e797 = floor((_e795 * 27.777779f));
let _e799 = ((_e797 + 0.5f) * 0.036f);
let _e800 = (_e795 - _e799);
let _e801 = (_e800 * 0.866f);
let _e804 = (*b);
let _e805 = (*b);
let _e809 = sqrt(((_e801 * _e801) + ((_e804 * _e805) * 0.3f)));
param_41 = (_e797 + (_e640 * 7f));
let _e821 = hash11_f((&param_41));
let _e824 = ((((min((0.039950002f / _e654), ((_e754 - _e799) * 0.7f)) * smoothstep(-0.01f, 0.11f, _e799)) * _e696) * smoothstep(0.08f, 0.14f, _e754)) * (0.65f + (0.35f * _e821)));
let _e834 = (*b);
let _e837 = min(min((((0.0125f * (1f - (0.65f * clamp((_e736 * 15.396f), 0f, 1f)))) + _e537) - _e809), ((0.0155879995f - abs(_e801)) - _e834)), _e773);
let _e841 = (((_e824 - (_e736 * 1.1547f)) - (_e809 * 0.577f)) * 0.866f);
let _e843 = (vec2<f32>(0.866f, -0.5f) * (0.866f * _e737));
let _e847 = (vec2<f32>(0.433f, 0.749956f) - (vec2<f32>(0.866f, -0.5f) * (0.5f * _e737)));
if ((_e797 >= 0f) && (_e824 > 0f)) {
let _e851 = snPart;
if (_e851 < 0.5f) {
snPart = 3f;
}
if (_e837 < _e841) {
param_42 = _e837;
param_43 = (_e847 * ((_e800 * -0.866f) / _e809));
snAdd_f((&param_42), (&param_43));
} else {
param_44 = _e841;
param_45 = (((vec2<f32>(-0.25f, -0.433f) - _e843) * 0.866f) - ((_e847 * (_e801 / _e809)) * 0.5f));
snAdd_f((&param_44), (&param_45));
}
}
}
let _e863 = (*b);
let _e865 = (*b);
let _e866 = snD;
let _e868 = (*b);
let _e870 = snD;
let _e874 = snG;
let _e877 = snD;
let _e878 = (_e877 - 0.038f);
let _e879 = (_e878 * 200f);
let _e880 = snG;
let _e887 = (*b);
let _e893 = (*b);
let _e895 = snD;
let _e896 = smoothstep(0.0192f, (0.0312f + _e893), _e895);
let _e897 = (*b);
let _e900 = clamp((1f - (_e897 * 60f)), 0f, 1f);
let _e901 = (*b);
let _e904 = smoothstep(0f, ((_e901 * 2f) + 0.01f), _e524);
snHeart = _e904;
let _e905 = (_e515 / _e517);
snRim = clamp(_e905, 0f, 1f);
let _e907 = (_e513 - 0.013f);
let _e908 = (_e907 * 166.66667f);
let _e915 = snD;
let _e922 = (_e646 * 166.66667f);
let _e929 = given.uMid;
slope = ((((-(_e874) * (smoothstep(-(_e863), _e865, _e866) * (1f - smoothstep(0.018f, (0.024f + _e868), _e870)))) + ((((_e880 * _e879) * exp(((_e878 * -200f) * _e879))) * 0.55f) * clamp((1f - (_e887 * 60f)), 0f, 1f))) + ((((((_e544 * _e908) * exp(((_e907 * -166.66667f) * _e908))) * 0.9f) * smoothstep(0f, 0.01f, _e915)) * smoothstep(0.12f, 0.2f, _e504)) * _e900)) + ((((((vec2<f32>(0.866f, -0.5f) * _e922) * exp(((_e646 * -166.66667f) * _e922))) * (0.3f + (0.5f * _e929))) * _e896) * (1f - _e904)) * _e900));
let _e943 = (((_e523 / _e517) * 6f) + (0.15f * sin((_e515 * 60f))));
let _e946 = (fract(_e943) - 0.5f);
let _e947 = (_e946 * 7.142857f);
param_46 = (0.08f + (0.15f * floor(_e943)));
let _e960 = band_f((&param_46));
let _e965 = slope;
let _e975 = given.uHigh;
slope = ((_e965 + (((((((vec2<f32>(0.866f, 0.5f) * _e947) * exp(((_e946 * -7.142857f) * _e947))) * _e904) * smoothstep(0.02f, 0.08f, _e515)) * step(0.5f, _e943)) * (0.28f + (1.2f * _e960))) * _e900)) + (((vec2<f32>(-0.5f, 0.866f) * (((sin((_e506 * 330f)) * smoothstep(0.35f, 0.8f, _e905)) * _e904) * _e896)) * (0.08f + (0.3f * _e975))) * _e900));
b1_ = vec2<f32>(((_e504 - 0.112f) - (0.25f * _e506)), (_e506 * 1.9f));
let _e986 = vec2<f32>(_e504, _e506);
let _e992 = b1_[0u];
b1_[0u] = (_e992 * 0.55f);
let _e994 = (vec2<f32>((dot(_e986, vec2<f32>(0.866f, 0.5f)) - 0.135f), dot(_e986, vec2<f32>(-0.5f, 0.866f))) * vec2<f32>(0.32f, 1.6f));
b2_ = _e994;
let _e995 = b1_;
let _e997 = (length(_e995) - 0.014f);
let _e999 = (length(_e994) - 0.011f);
if (_e997 < _e999) {
let _e1001 = b1_;
phi_4805_ = _e1001;
} else {
let _e1003 = b2_[0u];
let _e1006 = b2_[1u];
let _e1009 = b2_[0u];
let _e1011 = b2_[1u];
phi_4805_ = vec2<f32>(((0.866f * _e1003) - (0.5f * _e1006)), ((0.5f * _e1009) + (0.866f * _e1011)));
}
let _e1016 = phi_4805_;
let _e1018 = (*b);
let _e1020 = (min(_e997, _e999) / max(0.0045f, _e1018));
let _e1031 = slope;
slope = (_e1031 - ((((_e1016 / vec2((length(_e1016) + 0.0001f))) * exp((-(_e1020) * _e1020))) * _e904) * _e900));
let _e1034 = slope[1u];
slope[1u] = (_e1034 * _e502);
let _e1037 = slope[0u];
let _e1039 = slope[1u];
let _e1042 = slope[0u];
let _e1044 = slope[1u];
snG = vec2<f32>(((_e490 * _e1037) - (_e491 * _e1039)), ((_e491 * _e1042) + (_e490 * _e1044)));
return;
}
fn snFlake_f(p_4: ptr<function, vec2<f32>>, b_1: ptr<function, f32>, form_1: ptr<function, vec4<f32>>) {
var param_47: vec2<f32>;
var param_48: f32;
var param_49: vec4<f32>;
var er: vec2<f32>;
var param_50: vec2<f32>;
var param_51: f32;
var param_52: vec4<f32>;
var g_1: vec2<f32>;
var param_53: vec2<f32>;
var param_54: vec2<f32>;
var param_55: vec2<f32>;
var param_56: vec2<f32>;
var phi_4806_: f32;
let _e452 = given.uOwn[0i];
let _e455 = (select(3f, 6f, (_e452 > 0f)) * _e452);
let _e459 = (floor((_e455 + 6.5f)) * 0.16666667f);
let _e462 = given.uOwn[7i];
let _e463 = (_e462 > 0f);
if _e463 {
let _e465 = (*b_1);
(*b_1) = (_e465 + (0.045f * _e462));
}
if (_e452 == 0f) {
let _e468 = (*p_4);
param_47 = _e468;
let _e469 = (*b_1);
param_48 = _e469;
let _e470 = (*form_1);
param_49 = _e470;
snFlake6_f((&param_47), (&param_48), (&param_49));
} else {
let _e471 = (*p_4);
let _e472 = length(_e471);
if (_e472 > 0.00001f) {
let _e475 = (*p_4)[1u];
let _e477 = (*p_4)[0u];
phi_4806_ = atan2(_e475, _e477);
} else {
phi_4806_ = 0f;
}
let _e480 = phi_4806_;
let _e481 = (_e480 * _e459);
let _e484 = vec2<f32>(cos(_e481), sin(_e481));
er = _e484;
param_50 = (_e484 * _e472);
let _e486 = (*b_1);
param_51 = _e486;
let _e487 = (*form_1);
param_52 = _e487;
snFlake6_f((&param_50), (&param_51), (&param_52));
let _e488 = snG;
let _e490 = snG;
let _e492 = er[1u];
let _e495 = er[0u];
g_1 = vec2<f32>(dot(_e488, _e484), (dot(_e490, vec2<f32>(-(_e492), _e495)) * _e459));
let _e501 = g_1[0u];
let _e502 = cos(_e480);
let _e503 = sin(_e480);
let _e507 = g_1[1u];
snG = ((vec2<f32>(_e502, _e503) * _e501) + (vec2<f32>(-(_e503), _e502) * _e507));
}
if _e463 {
let _e513 = snD;
snD = (_e513 + (0.02f * _e462));
let _e517 = snG;
snG = (_e517 * (1f - (0.3f * _e462)));
}
if (_e462 < 0f) {
let _e520 = (*p_4);
param_53 = ((_e520 * 19f) + vec2<f32>(3f, 3f));
let _e523 = noise_f((&param_53));
let _e524 = (*p_4);
param_54 = (_e524 * 47f);
let _e526 = noise_f((&param_54));
let _e527 = (*p_4);
param_55 = ((_e527 * 47f) + vec2<f32>(0.6f, 0f));
let _e530 = noise_f((&param_55));
let _e531 = (*p_4);
param_56 = ((_e531 * 47f) + vec2<f32>(0f, 0.6f));
let _e534 = noise_f((&param_56));
let _e541 = snD;
snD = (_e541 + (_e462 * ((0.05f * smoothstep(0.5f, 0.8f, _e523)) + (0.022f * (_e526 - 0.75f)))));
let _e548 = snD;
let _e551 = snG;
snG = (_e551 + ((vec2<f32>((_e530 - _e526), (_e534 - _e526)) * (_e462 * 1.1f)) * smoothstep(-0.02f, 0.01f, _e548)));
}
return;
}
fn rot_f(a_1: ptr<function, f32>) -> mat2x2<f32> {
let _e436 = (*a_1);
let _e437 = cos(_e436);
let _e438 = (*a_1);
let _e439 = sin(_e438);
return mat2x2<f32>(vec2<f32>(_e437, -(_e439)), vec2<f32>(_e439, _e437));
}
fn hash22_f(p_5: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_57: vec2<f32>;
var param_58: vec2<f32>;
let _e438 = (*p_5);
param_57 = _e438;
let _e439 = hash21_f((&param_57));
let _e440 = (*p_5);
param_58 = ((_e440 + vec2(_e439)) + vec2<f32>(17.3f, 17.3f));
let _e444 = hash21_f((&param_58));
return vec2<f32>(_e439, _e444);
}
fn snGrain_f(p_6: ptr<function, vec2<f32>>) -> f32 {
var param_59: vec2<f32>;
var param_60: f32;
var param_61: vec2<f32>;
let _e439 = (*p_6);
param_59 = _e439;
let _e440 = noise_f((&param_59));
param_60 = 1.1f;
let _e442 = rot_f((&param_60));
let _e443 = (*p_6);
param_61 = (((_e442 * _e443) * 2.3f) + vec2<f32>(5f, 5f));
let _e447 = noise_f((&param_61));
return ((_e440 * 0.6f) + (_e447 * 0.4f));
}
fn snGround_f(p_7: ptr<function, vec2<f32>>, lamp: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_62: f32;
var param_63: vec2<f32>;
var param_64: vec2<f32>;
var param_65: vec2<f32>;
var param_66: vec2<f32>;
var gh: vec2<f32>;
var param_67: vec2<f32>;
var phi_4812_: vec3<f32>;
var phi_4814_: vec3<f32>;
let _e445 = (*p_7)[1u];
let _e446 = (_e445 + 0.02f);
let _e450 = exp(((_e446 * -3.5714285f) * (_e446 * 3.5714285f)));
param_62 = 0.6f;
let _e451 = rot_f((&param_62));
let _e452 = (*p_7);
let _e455 = (((_e451 * _e452) * 2.1f) + vec2<f32>(3f, 3f));
param_63 = _e455;
let _e456 = noise_f((&param_63));
let _e457 = (*lamp);
param_64 = (_e455 + ((_e451 * _e457) * 0.25f));
let _e461 = noise_f((&param_64));
let _e465 = (*p_7);
let _e466 = (_e465 * vec2<f32>(1f, 1.25f));
param_65 = (_e466 * 44f);
let _e468 = snGrain_f((&param_65));
let _e469 = (*lamp);
param_66 = ((_e466 + (_e469 * 0.006f)) * 44f);
let _e473 = snGrain_f((&param_66));
let _e477 = ((0.55f + (1.5f * (_e456 - _e461))) + ((_e468 - _e473) * mix(0.25f, 0.85f, _e450)));
let _e479 = vec3(smoothstep(0f, 1.1f, _e477));
let _e480 = mix(vec3<f32>(0.56f, 0.655f, 0.82f), vec3<f32>(0.95f, 0.97f, 1f), _e479);
let _e483 = given.uOwn[2i];
phi_4812_ = _e480;
if (_e483 > 0f) {
let _e487 = given.uKind[0i];
phi_4812_ = mix(_e480, mix((vec3<f32>(0.008f, 0.01f, 0.016f) + (_e487 * 0.04f)), ((_e487 * 0.5f) + vec3<f32>(0.02f, 0.02f, 0.02f)), vec3(smoothstep(0.2f, 1.5f, _e477))), vec3(_e483));
}
let _e498 = phi_4812_;
phi_4814_ = _e498;
if (_e483 < 0f) {
let _e502 = given.uKind[0i];
phi_4814_ = mix(_e498, mix((_e502 * vec3<f32>(0.5f, 0.47f, 0.5f)), min(((_e502 * 1.12f) + vec3<f32>(0.08f, 0.08f, 0.08f)), vec3<f32>(1f, 1f, 1f)), _e479), vec3(-(_e483)));
}
let _e512 = phi_4814_;
let _e513 = (_e466 * 85f);
param_67 = floor(_e513);
let _e517 = hash22_f((&param_67));
let _e518 = (_e517 - vec2<f32>(0.5f, 0.5f));
gh = _e518;
let _e520 = given.uTime;
let _e523 = gh[0u];
let _e528 = (0.5f + (0.5f * sin(((_e520 * 0.35f) + (_e523 * 60f)))));
let _e535 = gh[1u];
let _e542 = given.uHigh;
let _e548 = (*p_7);
let _e549 = (_e548 - vec2<f32>(-0.5f, 0.35f));
let _e550 = dot(_e549, _e549);
let _e557 = given.uLevel;
let _e561 = given.uCue;
return ((_e512 + vec3(((((((1f - smoothstep(0.02f, 0.16f, length(((fract(_e513) - vec2<f32>(0.5f, 0.5f)) - (_e518 * 0.6f))))) * step(0.42f, _e535)) * _e528) * _e528) * _e450) * (0.3f + (0.5f * _e542))))) * (((0.78f + (0.22f * exp((_e550 * -1.1111112f)))) + (0.03f * _e557)) + (0.04f * _e561)));
}
fn fbm_f(p_8: ptr<function, vec2<f32>>) -> f32 {
var param_68: vec2<f32>;
var param_69: f32;
var phi_4779_: f32;
var phi_4778_: f32;
var phi_4777_: i32;
var local: f32;
var local_1: f32;
var local_2: f32;
phi_4779_ = 0.5f;
phi_4778_ = 0f;
phi_4777_ = 0i;
loop {
let _e439 = phi_4779_;
let _e441 = phi_4778_;
let _e443 = phi_4777_;
local = _e441;
if (_e443 < 5i) {
let _e445 = (*p_8);
param_68 = _e445;
let _e446 = noise_f((&param_68));
param_69 = 0.5f;
let _e449 = rot_f((&param_69));
let _e450 = (*p_8);
(*p_8) = (((_e449 * _e450) * 2.02f) + vec2<f32>(7.1f, 7.1f));
local_1 = (_e439 * 0.5f);
local_2 = (_e441 + (_e439 * _e446));
continue;
} else {
break;
}
continuing {
let _e460 = local_1;
phi_4779_ = _e460;
let _e463 = local_2;
phi_4778_ = _e463;
phi_4777_ = (_e443 + 1i);
}
}
let _e457 = local;
return _e457;
}
fn snGlass_f(p_9: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_70: vec2<f32>;
var param_71: vec2<f32>;
var param_72: vec2<f32>;
var phi_4810_: vec3<f32>;
var phi_4811_: vec3<f32>;
let _e439 = (*p_9);
let _e440 = (_e439 - vec2<f32>(-0.5f, 0.2f));
let _e444 = given.uSpace;
let _e448 = exp((-(dot(_e440, _e440)) / (0.55f + (0.5f * _e444))));
let _e452 = given.uTone;
let _e456 = given.uLevel;
let _e457 = (0.05f * _e456);
let _e460 = given.uCue;
let _e464 = (mix(vec3<f32>(0.5f, 0.515f, 0.545f), vec3<f32>(0.83f, 0.825f, 0.81f), vec3(_e448)) * (((0.92f + (0.08f * _e452)) + _e457) + ((0.06f * _e460) * _e448)));
let _e467 = given.uOwn[2i];
phi_4810_ = _e464;
if (_e467 > 0f) {
let _e471 = given.uKind[0i];
phi_4810_ = mix(_e464, ((vec3<f32>(0.012f, 0.014f, 0.02f) + (_e471 * ((0.05f + ((0.14f * _e448) * _e448)) + _e457))) * (1f + (_e460 * _e448))), vec3(_e467));
}
let _e484 = phi_4810_;
phi_4811_ = _e484;
if (_e467 < 0f) {
let _e486 = (*p_9);
param_70 = (_e486 * vec2<f32>(150f, 60f));
let _e488 = noise_f((&param_70));
let _e490 = (*p_9);
param_71 = ((_e490 * vec2<f32>(40f, 170f)) + vec2<f32>(9f, 9f));
let _e493 = noise_f((&param_71));
let _e495 = (_e488 + _e493);
let _e497 = (*p_9);
param_72 = ((_e497 * 2.2f) + vec2<f32>(4f, 4f));
let _e500 = fbm_f((&param_72));
let _e503 = given.uKind[0i];
phi_4811_ = mix(_e484, ((_e503 * ((0.5f + (0.62f * _e448)) + (0.06f * _e456))) * ((0.8f + (_e495 * 0.11f)) + (0.25f * _e500))), vec3(-(_e467)));
}
let _e518 = phi_4811_;
return _e518;
}
fn snReach_f() -> f32 {
var h_1: vec2<f32>;
var param_73: f32;
var param_74: f32;
var param_75: f32;
var param_76: f32;
var param_77: f32;
var param_78: f32;
var phi_4783_: f32;
var phi_4782_: f32;
var phi_4781_: i32;
var local_3: f32;
var local_4: f32;
var local_5: f32;
var local_6: f32;
phi_4783_ = 0f;
phi_4782_ = 0f;
phi_4781_ = 0i;
loop {
let _e443 = phi_4783_;
let _e445 = phi_4782_;
let _e447 = phi_4781_;
local_3 = _e445;
local_4 = _e445;
if (_e447 < 8i) {
let _e449 = f32(_e447);
let _e451 = (0.06f + (0.125f * _e449));
param_73 = _e451;
let _e452 = snAt_f((&param_73));
h_1 = _e452;
let _e454 = h_1[0u];
let _e456 = h_1[1u];
let _e457 = max(_e454, _e456);
param_74 = _e451;
let _e459 = snNow_f((&param_74));
local_5 = _e457;
local_6 = max(_e445, (max(min(_e457, _e443), (_e457 * (1f - _e459))) * (0.4f + (_e449 * 0.085714296f))));
continue;
} else {
break;
}
continuing {
let _e484 = local_5;
phi_4783_ = _e484;
let _e487 = local_6;
phi_4782_ = _e487;
phi_4781_ = (_e447 + 1i);
}
}
param_75 = 0.24f;
let _e469 = snAt_f((&param_75));
param_76 = 0.36f;
let _e470 = snAt_f((&param_76));
param_77 = 0.46f;
let _e472 = snAt_f((&param_77));
param_78 = 0.58f;
let _e473 = snAt_f((&param_78));
snPlates = ((min(_e469, _e470) + min(_e472, _e473)) * 0.5f);
let _e478 = local_3;
snBare = (1f - _e478);
let _e481 = local_4;
return _e481;
}
fn render_f(p_10: ptr<function, vec2<f32>>) -> vec3<f32> {
var form_2: vec4<f32>;
var param_79: vec2<f32>;
var o: vec2<f32>;
var param_80: vec2<f32>;
var param_81: vec2<f32>;
var param_82: f32;
var param_83: f32;
var h_2: vec2<f32>;
var param_84: vec2<f32>;
var h2_: vec2<f32>;
var param_85: vec2<f32>;
var ct: vec2<f32>;
var pc: vec4<f32>;
var param_86: vec2<f32>;
var param_87: f32;
var param_88: f32;
var q_2: vec2<f32>;
var param_89: vec2<f32>;
var param_90: f32;
var param_91: vec4<f32>;
var param_92: vec2<f32>;
var a_2: vec2<f32>;
var param_93: vec2<f32>;
var param_94: f32;
var param_95: vec4<f32>;
var param_96: vec3<f32>;
var param_97: f32;
var param_98: vec3<f32>;
var param_99: f32;
var param_100: i32;
var param_101: vec3<f32>;
var param_102: f32;
var param_103: vec2<f32>;
var param_104: i32;
var param_105: i32;
var param_106: vec2<f32>;
var param_107: vec2<f32>;
var param_108: i32;
var param_109: i32;
var param_110: vec2<f32>;
var param_111: i32;
var param_112: i32;
var phi_2600_: bool;
var phi_4901_: vec2<f32>;
var phi_4872_: f32;
var phi_4837_: i32;
var phi_4900_: vec2<f32>;
var phi_4871_: f32;
var phi_4836_: i32;
var phi_4822_: f32;
var phi_4816_: i32;
var phi_4815_: i32;
var phi_5119_: f32;
var phi_5118_: i32;
var local_7: i32;
var local_8: i32;
var local_9: i32;
var local_10: i32;
var local_11: i32;
var local_12: i32;
var local_13: i32;
var local_14: i32;
var local_15: i32;
var phi_4860_: f32;
var local_16: i32;
var phi_4821_: f32;
var phi_4939_: f32;
var phi_4918_: vec3<f32>;
var phi_4899_: vec2<f32>;
var phi_4883_: f32;
var phi_4870_: f32;
var phi_4858_: f32;
var phi_4850_: f32;
var phi_4835_: i32;
var phi_4824_: bool;
var phi_2835_: bool;
var phi_4828_: f32;
var phi_4829_: f32;
var phi_4948_: f32;
var phi_4906_: vec2<f32>;
var phi_4889_: f32;
var phi_4877_: f32;
var phi_4864_: f32;
var phi_4830_: vec4<f32>;
var phi_4831_: vec4<f32>;
var phi_4832_: f32;
var phi_4945_: f32;
var phi_4903_: vec2<f32>;
var phi_4886_: f32;
var phi_4874_: f32;
var phi_4861_: f32;
var phi_4853_: f32;
var phi_4841_: i32;
var phi_4937_: f32;
var phi_4897_: vec2<f32>;
var phi_4881_: f32;
var phi_4868_: f32;
var phi_4856_: f32;
var phi_4848_: f32;
var phi_4833_: i32;
var phi_4952_: vec3<f32>;
var phi_4954_: f32;
var phi_4956_: vec3<f32>;
var phi_4959_: vec3<f32>;
var phi_4993_: vec3<f32>;
var phi_4985_: vec3<f32>;
var phi_4967_: vec3<f32>;
var phi_4966_: i32;
var phi_4976_: f32;
var phi_4980_: i32;
var phi_4981_: i32;
var phi_5070_: f32;
var phi_4989_: i32;
var phi_4988_: f32;
var phi_3756_: bool;
var phi_5022_: vec3<f32>;
var phi_3775_: bool;
var phi_5066_: f32;
var phi_5028_: vec3<f32>;
var phi_5031_: vec3<f32>;
var phi_5034_: vec3<f32>;
var phi_5037_: vec3<f32>;
var phi_5057_: vec3<f32>;
var phi_5055_: vec3<f32>;
var phi_5059_: vec3<f32>;
var phi_5073_: f32;
var local_17: vec3<f32>;
var local_18: f32;
var local_19: i32;
var local_20: vec3<f32>;
let _e490 = given.uCue;
let _e493 = ((4f * _e490) * (1f - _e490));
let _e495 = given.uTime;
let _e497 = sin((_e495 * 0.05f));
let _e505 = ((2.35f + (0.45f * _e497)) + (((2.8f * _e493) * _e493) * (3f - (2f * _e493))));
let _e508 = vec2<f32>(cos(_e505), sin(_e505));
let _e511 = given.uRes[0u];
let _e515 = given.uRes[1u];
let _e516 = ((0.5f * _e511) / _e515);
let _e517 = snReach_f();
form_2 = vec4<f32>(-1f, 0f, 0f, 0f);
let _e519 = given.uVar;
let _e520 = (_e519 < 0.5f);
if _e520 {
let _e521 = (*p_10);
param_79 = _e521;
let _e522 = snGlass_f((&param_79));
let _e525 = min(0.5f, (0.2f + (0.6f * _e516)));
let _e535 = (vec2<f32>(min(0.09f, (_e516 * 0.1f)), -0.012f) - (vec2<f32>(sin((_e495 * 0.031f)), cos((_e495 * 0.027f))) * 0.008f));
let _e538 = given.uOwn[4i];
phi_4900_ = _e535;
phi_4871_ = _e525;
phi_4836_ = -1i;
if (_e538 < 0f) {
let _e543 = (_e525 * (1f - (_e538 * -0.45f)));
let _e545 = (_e535 * (_e538 + 1f));
let _e546 = (*p_10);
let _e547 = (_e546 - _e545);
o = _e547;
let _e549 = o[1u];
let _e551 = o[0u];
let _e553 = atan2(_e549, (_e551 + 0.000001f));
let _e560 = given.uOwn[5i];
let _e562 = ((0.03f * _e495) * max(_e560, 0f));
let _e564 = floor((((_e553 * 1.5915494f) + 0.5f) + _e562));
let _e565 = (_e564 - _e562);
let _e567 = (_e565 * 0.62831855f);
let _e572 = (_e545 + (vec2<f32>(cos(_e567), sin(_e567)) * 0.405f));
let _e576 = (_e564 - (floor((_e564 / 10f)) * 10f));
let _e577 = (*p_10);
let _e580 = (length((_e577 - _e572)) < 0.15f);
phi_2600_ = _e580;
if _e580 {
phi_2600_ = (length(_e547) > (_e543 * 1.02f));
}
let _e585 = phi_2600_;
phi_4901_ = _e545;
phi_4872_ = _e543;
phi_4837_ = -1i;
if _e585 {
let _e594 = (_e576 - (floor((_e576 / 2f)) * 2f));
form_2 = select(vec4<f32>(0.9f, 0.15f, 0.92f, 0.36f), vec4<f32>(0f, 0.9f, 0.95f, 0.25f), vec4((_e594 < 0.5f)));
phi_4901_ = _e572;
phi_4872_ = (-(_e538) * (0.075f + (0.035f * _e594)));
phi_4837_ = i32((_e576 - (floor((_e576 / 4f)) * 4f)));
}
let _e602 = phi_4901_;
let _e604 = phi_4872_;
let _e606 = phi_4837_;
phi_4900_ = _e602;
phi_4871_ = _e604;
phi_4836_ = _e606;
}
let _e608 = phi_4900_;
let _e610 = phi_4871_;
let _e612 = phi_4836_;
let _e618 = given.uLow;
phi_4939_ = 0f;
phi_4918_ = _e522;
phi_4899_ = _e608;
phi_4883_ = 0.6f;
phi_4870_ = _e610;
phi_4858_ = ((0.9f - (0.03f * sin((_e495 * 0.043f)))) - (0.06f * _e618));
phi_4850_ = (-0.39f + (0.1f * sin((_e495 * 0.017f))));
phi_4835_ = _e612;
phi_4824_ = false;
} else {
let _e629 = (*p_10)[0u];
(*p_10)[0u] = (_e629 + (0.12f - min(0.12f, (_e516 * 0.2f))));
let _e631 = (*p_10);
param_80 = _e631;
param_81 = _e508;
let _e632 = snGround_f((&param_80), (&param_81));
phi_4822_ = 1000f;
phi_4816_ = 0i;
phi_4815_ = 0i;
loop {
let _e634 = phi_4822_;
let _e636 = phi_4816_;
let _e638 = phi_4815_;
local_7 = _e636;
local_8 = _e636;
local_9 = _e636;
local_10 = _e636;
local_11 = _e636;
local_12 = _e636;
local_13 = _e636;
local_14 = _e636;
local_15 = _e636;
local_16 = _e636;
if (_e638 < 9i) {
let _e640 = (*p_10);
let _e642 = table_0[_e638];
let _e644 = (_e640 - _e642.xy);
let _e648 = table_0[_e638][2u];
let _e651 = table_0[_e638][2u];
let _e653 = (dot(_e644, _e644) / (_e648 * _e651));
phi_5119_ = _e634;
phi_5118_ = _e636;
if (_e653 < _e634) {
phi_5119_ = _e653;
phi_5118_ = _e638;
}
let _e656 = phi_5119_;
let _e658 = phi_5118_;
local_18 = _e656;
local_19 = _e658;
continue;
} else {
break;
}
continuing {
let _e1599 = local_18;
phi_4822_ = _e1599;
let _e1602 = local_19;
phi_4816_ = _e1602;
phi_4815_ = (_e638 + 1i);
}
}
let _e661 = local_7;
let _e663 = table_0[_e661];
let _e664 = _e663.xy;
let _e666 = local_8;
let _e669 = table_0[_e666][2u];
let _e671 = local_9;
let _e674 = table_1[_e671][0u];
let _e676 = local_10;
let _e679 = table_1[_e676][1u];
let _e681 = local_11;
let _e684 = table_1[_e681][2u];
let _e687 = local_12;
let _e690 = table_1[_e687][3u];
let _e691 = i32(_e690);
let _e693 = local_13;
let _e695 = table_2[_e693];
form_2 = _e695;
let _e697 = local_14;
let _e700 = table_0[_e697][3u];
let _e703 = local_15;
phi_4860_ = _e679;
if (_e691 < 0i) {
let _e711 = given.uLow;
phi_4860_ = (_e679 - (0.05f * _e711));
}
let _e715 = phi_4860_;
let _e718 = given.uOwn[4i];
let _e721 = local_16;
phi_4821_ = _e669;
if ((_e718 != 0f) && (_e721 > 0i)) {
phi_4821_ = (_e669 * max((1f - abs(_e718)), 0.001f));
}
let _e729 = phi_4821_;
let _e730 = (*p_10);
phi_4939_ = (_e684 / _e669);
phi_4918_ = _e632;
phi_4899_ = _e664;
phi_4883_ = _e674;
phi_4870_ = _e729;
phi_4858_ = _e715;
phi_4850_ = (_e700 + (0.05f * sin(((_e495 * 0.02f) + f32(_e703)))));
phi_4835_ = _e691;
phi_4824_ = (length((_e730 - _e664)) > (_e729 * 1.12f));
}
let _e736 = phi_4939_;
let _e738 = phi_4918_;
let _e740 = phi_4899_;
let _e742 = phi_4883_;
let _e744 = phi_4870_;
let _e746 = phi_4858_;
let _e748 = phi_4850_;
let _e750 = phi_4835_;
let _e752 = phi_4824_;
let _e755 = given.uOwn[4i];
let _e756 = (_e755 > 0f);
phi_2835_ = _e756;
if _e756 {
phi_2835_ = (_e520 || _e752);
}
let _e759 = phi_2835_;
phi_4937_ = _e736;
phi_4897_ = _e740;
phi_4881_ = _e742;
phi_4868_ = _e744;
phi_4856_ = _e746;
phi_4848_ = _e748;
phi_4833_ = _e750;
if _e759 {
if _e520 {
phi_4828_ = mix(1f, 0.21f, pow(max(_e755, 0.0001f), 0.6f));
} else {
phi_4828_ = mix(0.36f, 0.19f, _e755);
}
let _e765 = phi_4828_;
let _e767 = (_e765 * select(1f, 0.866f, _e520));
let _e769 = (*p_10)[0u];
let _e772 = floor(((_e769 / _e767) + 0.5f));
let _e775 = given.uOwn[5i];
let _e776 = max(_e775, 0f);
if _e520 {
phi_4829_ = (0.5f * (_e772 - (floor((_e772 / 2f)) * 2f)));
} else {
param_82 = (_e772 + 5f);
let _e783 = hash11_f((&param_82));
param_83 = ((_e772 * 3f) + 1f);
let _e788 = hash11_f((&param_83));
phi_4829_ = (_e783 + (((_e495 * 0.16f) * _e776) * (0.6f + (0.8f * _e788))));
}
let _e794 = phi_4829_;
let _e796 = (*p_10)[1u];
let _e800 = floor((((_e796 / _e765) + _e794) + 0.5f));
let _e801 = (_e800 + 512f);
let _e806 = vec2<f32>(_e772, (_e801 - (floor((_e801 / 512f)) * 512f)));
param_84 = (_e806 + vec2<f32>(40f, 40f));
let _e808 = hash22_f((&param_84));
h_2 = _e808;
param_85 = (_e806 + vec2<f32>(91f, 91f));
let _e810 = hash22_f((&param_85));
h2_ = _e810;
let _e811 = !(_e520);
if ((_e811 || (_e772 != 0f)) || (_e800 != 0f)) {
let _e819 = vec2<f32>((_e772 * _e767), ((_e800 - _e794) * _e765));
ct = _e819;
let _e821 = ct[0u];
let _e827 = ct[1u];
param_86 = vec2<f32>(clamp((0.5f + ((0.5f * _e821) / _e516)), 0f, 1f), clamp((0.5f - _e827), 0f, 1f));
let _e831 = piece_f((&param_86));
pc = _e831;
let _e833 = h_2[0u];
if _e811 {
let _e844 = h_2[1u];
let _e852 = h_2[1u];
let _e854 = h_2[1u];
let _e859 = h2_[0u];
let _e861 = h2_[0u];
let _e867 = h2_[1u];
let _e869 = h2_[1u];
let _e871 = ct[1u];
let _e875 = h2_[0u];
let _e878 = h_2[0u];
phi_4948_ = (0.02f + (((0.12f * _e867) * _e869) * abs(_e871)));
phi_4906_ = (_e819 + (((_e810 - vec2<f32>(0.5f, 0.5f)) * (_e765 * 0.3f)) + (vec2<f32>(sin(((_e495 * 0.5f) + (_e844 * 40f))), 0f) * ((_e776 * _e765) * 0.1f))));
phi_4889_ = (_e878 * 6f);
phi_4877_ = ((_e765 * (0.16f + ((0.32f * _e852) * _e854))) * smoothstep((0.75f * _e859), ((0.75f * _e861) + 0.2f), _e755));
phi_4864_ = (0.72f + (0.2f * _e875));
} else {
let _e881 = pc[3u];
phi_4948_ = _e736;
phi_4906_ = _e819;
phi_4889_ = _e742;
phi_4877_ = ((_e765 * 0.54f) * (0.8f + (0.2f * clamp((_e881 * 1.6f), 0f, 1f))));
phi_4864_ = _e746;
}
let _e888 = phi_4948_;
let _e890 = phi_4906_;
let _e892 = phi_4889_;
let _e894 = phi_4877_;
let _e896 = phi_4864_;
let _e898 = h_2[1u];
if (_e898 < 0.33f) {
let _e901 = h2_[1u];
phi_4831_ = vec4<f32>(0f, 0.9f, 0.97f, (0.22f + (0.2f * _e901)));
} else {
let _e905 = h_2[1u];
if (_e905 < 0.66f) {
let _e908 = h2_[0u];
phi_4830_ = vec4<f32>(1f, 0.1f, 0.95f, (0.3f + (0.1f * _e908)));
} else {
let _e913 = h2_[1u];
phi_4830_ = vec4<f32>(0.4f, 0.6f, 0.95f, (0.26f + (0.12f * _e913)));
}
let _e918 = phi_4830_;
phi_4831_ = _e918;
}
let _e920 = phi_4831_;
form_2 = _e920;
if _e520 {
phi_4832_ = (0.5236f + (0.04f * sin((_e495 * 0.03f))));
} else {
let _e925 = h_2[0u];
let _e929 = h_2[1u];
phi_4832_ = ((_e925 * 9f) + (((0.1f + (_e776 * 0.25f)) * (_e929 - 0.5f)) * _e495));
}
let _e935 = phi_4832_;
phi_4945_ = _e888;
phi_4903_ = _e890;
phi_4886_ = _e892;
phi_4874_ = _e894;
phi_4861_ = _e896;
phi_4853_ = _e935;
phi_4841_ = i32((_e833 * 3.99f));
} else {
phi_4945_ = _e736;
phi_4903_ = vec2<f32>(0f, 0f);
phi_4886_ = _e742;
phi_4874_ = (_e765 * 0.54f);
phi_4861_ = _e746;
phi_4853_ = _e748;
phi_4841_ = _e750;
}
let _e938 = phi_4945_;
let _e940 = phi_4903_;
let _e942 = phi_4886_;
let _e944 = phi_4874_;
let _e946 = phi_4861_;
let _e948 = phi_4853_;
let _e950 = phi_4841_;
phi_4937_ = _e938;
phi_4897_ = _e940;
phi_4881_ = _e942;
phi_4868_ = _e944;
phi_4856_ = _e946;
phi_4848_ = _e948;
phi_4833_ = _e950;
}
let _e952 = phi_4937_;
let _e954 = phi_4897_;
let _e956 = phi_4881_;
let _e958 = phi_4868_;
let _e960 = phi_4856_;
let _e962 = phi_4848_;
let _e964 = phi_4833_;
let _e968 = given.uOwn[5i];
let _e971 = (_e964 < 0i);
let _e979 = mix(_e960, (0.4f + (0.04f * _e497)), max(-(_e968), 0f));
let _e980 = max(_e958, 0.001f);
if _e971 {
form_2[3u] = (0.43f - (0.1f * _e517));
let _e984 = form_2[3u];
form_2[2u] = mix((_e984 + 0.06f), 0.99f, _e517);
}
let _e990 = given.uOwn[1i];
if (_e990 < 0f) {
let _e995 = form_2[3u];
form_2[3u] = (_e995 * (1f + (0.6f * _e990)));
}
param_87 = _e956;
let _e997 = rot_f((&param_87));
param_88 = (_e962 + (((0.09f * _e495) * max(_e968, 0f)) * select(0f, 1f, _e971)));
let _e998 = rot_f((&param_88));
let _e999 = (*p_10);
q_2 = ((_e999 - _e954) * _e997);
let _e1003 = ((_e508 * _e997) * _e998);
let _e1005 = q_2[1u];
q_2[1u] = (_e1005 / _e979);
let _e1007 = q_2;
let _e1010 = ((_e1007 * _e998) / vec2(_e980));
q_2 = _e1010;
let _e1014 = given.uHits;
let _e1015 = (1f - _e1014);
let _e1016 = (_e1015 * 0.9f);
let _e1017 = ((length(_e1010) - 0.25f) - _e1016);
phi_4952_ = _e738;
if _e971 {
phi_4952_ = mix(_e738, vec3<f32>(1f, 1f, 1f), vec3(((_e1014 * exp(((_e1017 * -3.2f) * (_e1017 * 3.2f)))) * 0.2f)));
}
let _e1027 = phi_4952_;
let _e1028 = q_2;
if (dot(_e1028, _e1028) > 1.35f) {
return _e1027;
}
let _e1031 = (_e515 * _e980);
let _e1034 = given.uEnergy;
let _e1037 = q_2;
let _e1040 = given.uSpace;
param_89 = (_e1037 + (_e1003 * (select(0.07f, 0.03f, _e520) + (0.04f * _e1040))));
param_90 = (0.03f + _e952);
let _e1046 = form_2;
param_91 = _e1046;
snFlake_f((&param_89), (&param_90), (&param_91));
let _e1047 = vec3(_e520);
let _e1050 = snD;
let _e1054 = (_e1027 * mix(vec3<f32>(1f, 1f, 1f), select(vec3<f32>(0.64f, 0.73f, 0.88f), vec3<f32>(0.84f, 0.84f, 0.84f), _e1047), vec3(smoothstep((-0.03f - _e952), 0.05f, _e1050))));
let _e1057 = given.uOwn[7i];
phi_4956_ = _e1054;
if (_e1057 > 0f) {
let _e1061 = given.uOwn[0i];
let _e1064 = (select(3f, 6f, (_e1061 > 0f)) * _e1061);
let _e1068 = q_2[1u];
let _e1070 = q_2[0u];
let _e1076 = (0.5f + (0.5f * cos((floor((_e1064 + 6.5f)) * atan2(_e1068, (_e1070 + 0.00001f))))));
let _e1077 = q_2;
param_92 = ((_e1077 * 2.2f) + vec2<f32>(5f, 5f));
let _e1081 = noise_f((&param_92));
if _e971 {
let _e1089 = form_2[2u];
phi_4954_ = _e1089;
} else {
phi_4954_ = 1f;
}
let _e1091 = phi_4954_;
let _e1093 = (((length(_e1077) + (0.12f * _e1081)) - select(0.6f, 0.72f, _e971)) - (((0.36f * _e1076) * _e1076) * _e1091));
let _e1097 = (_e1093 + 0.012f);
let _e1108 = q_2;
phi_4956_ = (mix(_e1054, ((_e1054 * 0.82f) + vec3<f32>(0.02f, 0.025f, 0.03f)), vec3(((1f - smoothstep(-0.01f, 0.01f, _e1093)) * _e1057))) + (_e1054 * (((0.35f * exp(((_e1097 * -62.499996f) * (_e1097 * 62.499996f)))) * _e1057) * clamp((0.35f - dot(_e1108, _e1003)), 0f, 1f))));
}
let _e1116 = phi_4956_;
let _e1119 = given.uOwn[2i];
let _e1120 = max(_e1119, 0f);
let _e1123 = given.uOwn[3i];
let _e1124 = max(_e1123, 0f);
let _e1126 = max(-(_e1123), 0f);
let _e1129 = given.uOwn[6i];
let _e1130 = max(_e1129, 0f);
let _e1132 = max(-(_e1129), 0f);
let _e1133 = max(_e1126, _e1124);
let _e1135 = (0.36f * max(_e1133, _e1132));
if _e520 {
phi_4959_ = vec3<f32>(0.2f, 0.235f, 0.3f);
} else {
phi_4959_ = mix(vec3<f32>(0.33f, 0.44f, 0.6f), vec3<f32>(0.66f, 0.74f, 0.85f), vec3(clamp((_e952 * 40f), 0f, 1f)));
}
let _e1141 = phi_4959_;
let _e1142 = (_e1116 * _e1141);
let _e1144 = (_e1116 * select(vec3<f32>(1.07f, 1.07f, 1.07f), vec3<f32>(1.13f, 1.155f, 1.17f), _e1047));
let _e1145 = (_e1120 > 0f);
phi_4993_ = _e1142;
phi_4985_ = _e1144;
if _e1145 {
let _e1149 = given.uKind[select(_e964, 0i, _e971)];
phi_4993_ = mix(_e1142, vec3<f32>(0.02f, 0.025f, 0.035f), vec3(_e1120));
phi_4985_ = (_e1144 + ((vec3<f32>(0.13f, 0.15f, 0.18f) + (_e1149 * 0.14f)) * _e1120));
}
let _e1157 = phi_4993_;
let _e1159 = phi_4985_;
let _e1161 = (_e952 * 0.8f);
let _e1162 = ((0.6f / _e1031) + _e1161);
let _e1164 = given.uTone;
let _e1172 = given.uLoop;
phi_4967_ = vec3<f32>(0f, 0f, 0f);
phi_4966_ = 0i;
loop {
let _e1180 = phi_4967_;
let _e1182 = phi_4966_;
local_17 = _e1180;
if (_e1182 < 3i) {
let _e1186 = ((f32(_e1182) * 2.0944f) + 0.4f);
let _e1187 = q_2;
let _e1195 = (_e1187 + (vec2<f32>(cos(_e1186), sin(_e1186)) * max((0.4f / _e1031), (_e952 * 0.5f))));
a_2 = _e1195;
if _e520 {
let _e1199 = a_2[1u];
phi_4976_ = ((0.012f * abs(_e1199)) * (1f - _e979));
} else {
phi_4976_ = 0f;
}
let _e1205 = phi_4976_;
param_93 = _e1195;
param_94 = (((0.7f / _e1031) + _e1161) + _e1205);
let _e1207 = form_2;
param_95 = _e1207;
snFlake_f((&param_93), (&param_94), (&param_95));
let _e1209 = snD;
let _e1211 = snG;
let _e1212 = dot(_e1211, _e1003);
let _e1213 = snG;
let _e1214 = length(_e1213);
let _e1215 = dot(_e1195, _e1003);
phi_5070_ = 0f;
phi_4989_ = _e964;
phi_4988_ = 1f;
if _e971 {
let _e1216 = snHeart;
if (_e1216 > 0.5f) {
phi_4981_ = 0i;
} else {
let _e1218 = snPart;
if (_e1218 < 1.5f) {
phi_4980_ = 1i;
} else {
let _e1220 = snPart;
phi_4980_ = select(2i, 3i, (_e1220 < 2.5f));
}
let _e1224 = phi_4980_;
phi_4981_ = _e1224;
}
let _e1226 = phi_4981_;
let _e1227 = snU;
let _e1233 = snU;
let _e1234 = (_e1233 - _e1172);
let _e1241 = given.uLevel;
let _e1244 = snU;
let _e1246 = (_e1244 - (_e1015 * 1.1f));
phi_5070_ = ((((exp(((_e1234 * -20f) * (_e1234 * 20f))) * (0.5f - (0.5f * cos((6.2831855f * _e1172))))) * _e1241) * 0.5f) + (_e1014 * exp(((_e1246 * -7f) * (_e1246 * 7f)))));
phi_4989_ = _e1226;
phi_4988_ = max((1f - smoothstep(-0.05f, 0.08f, (_e1227 - (1.05f * _e1172)))), (1f - smoothstep(0f, 0.25f, _e1172)));
}
let _e1254 = phi_5070_;
let _e1256 = phi_4989_;
let _e1258 = phi_4988_;
let _e1264 = snFront[3u];
let _e1267 = snFront;
param_96 = _e1267.xyz;
param_97 = ((_e1264 * 0.25f) * _e1258);
let _e1269 = snStain_f((&param_96), (&param_97));
let _e1271 = snBack[3u];
let _e1274 = snBack;
param_98 = _e1274.xyz;
param_99 = ((_e1271 * 0.25f) * _e1258);
let _e1276 = snStain_f((&param_98), (&param_99));
param_100 = _e1256;
let _e1279 = snLoud_f((&param_100));
let _e1281 = (_e1256 == 0i);
let _e1286 = snRim;
let _e1288 = snRim;
let _e1294 = given.uKind[_e1256];
param_101 = _e1294;
param_102 = (((_e1279 * (0.4f + (1.1f * _e1034))) * (select(0.56f, 0.38f, _e1281) + (0.14f * _e1215))) * (0.3f + ((0.65f * _e1286) * _e1288)));
let _e1295 = snStain_f((&param_101), (&param_102));
let _e1298 = given.uMic;
let _e1300 = snHeart;
let _e1302 = snRim;
let _e1318 = snD;
let _e1322 = ((_e1318 - (0.5f / _e1031)) / (1.2f / _e1031));
let _e1328 = exp((-(_e1322) * _e1322));
let _e1331 = mix(mix(mix(((((_e1159 * (1f + (select(0.2f, 0.3f, _e520) * _e1215))) * (_e1269 * _e1276)) * _e1295) * (1f + (((0.2f * _e1298) * _e1300) * (1f - _e1302)))), _e1157, vec3((clamp(((_e1212 * -1.2f) * (0.75f + (0.3f * _e1164))), 0f, 1f) * 0.9f))), vec3<f32>(1f, 0.995f, 0.98f), vec3(clamp((_e1212 * 1.4f), 0f, 1f))), mix(_e1157, vec3<f32>(0.72f, 0.82f, 0.92f), vec3((0.8f * _e1120))), vec3((_e1328 * (0.62f * clamp((1f - (_e952 * 60f)), 0f, 1f)))));
phi_3756_ = _e1281;
if _e1281 {
phi_3756_ = (_e1119 < 0f);
}
let _e1334 = phi_3756_;
phi_5022_ = _e1294;
if _e1334 {
let _e1337 = given.uKind[4i];
phi_5022_ = mix(_e1294, _e1337, vec3((-0.8f * _e1119)));
}
let _e1342 = phi_5022_;
let _e1343 = (_e964 >= 0i);
phi_3775_ = _e1343;
if _e1343 {
phi_3775_ = _e756;
}
let _e1345 = phi_3775_;
phi_5066_ = _e1254;
if _e1345 {
let _e1348 = ((length(_e954) - 0.15f) - _e1016);
phi_5066_ = ((_e1014 * _e755) * exp(((_e1348 * -4f) * (_e1348 * 4f))));
}
let _e1356 = phi_5066_;
phi_5028_ = _e1331;
if (_e1057 < 0f) {
param_103 = (_e1195 * 21f);
let _e1368 = noise_f((&param_103));
phi_5028_ = mix(_e1331, (vec3<f32>(0.9f, 0.93f, 0.97f) * ((0.8f + (0.3f * _e1215)) + (0.35f * clamp(_e1212, -1f, 1f)))), vec3(((-(_e1057) * (1f - _e1133)) * (0.45f + (0.5f * _e1368)))));
}
let _e1375 = phi_5028_;
phi_5031_ = _e1375;
if _e1145 {
param_104 = _e1256;
let _e1378 = snLoud_f((&param_104));
let _e1381 = snRim;
phi_5031_ = (_e1375 + (((((_e1342 * _e1120) * _e1342) * _e1378) * 0.4f) * _e1381));
}
let _e1385 = phi_5031_;
phi_5034_ = _e1385;
if (_e1126 > 0f) {
param_105 = _e1256;
let _e1389 = snLoud_f((&param_105));
param_106 = (_e1195 * 60f);
let _e1394 = noise_f((&param_106));
let _e1402 = (((_e1342 * ((0.82f + (0.2f * _e1215)) + (0.25f * _e1389))) * (0.94f + (0.1f * _e1394))) * (1f + (0.35f * clamp((_e1212 * 1.3f), -1f, 1f))));
phi_5034_ = mix(_e1385, mix(_e1402, (_e1402 * 0.62f), vec3((0.5f * _e1328))), vec3(_e1126));
}
let _e1410 = phi_5034_;
phi_5037_ = _e1410;
if (_e1124 > 0f) {
let _e1412 = snG;
let _e1416 = ((-(_e1412) * 1.1f) - (_e1195 * 0.12f));
let _e1422 = dot(normalize(vec3<f32>(_e1416.x, _e1416.y, 1f)).xy, _e1003);
let _e1424 = a_2[1u];
let _e1426 = a_2[0u];
param_107 = vec2<f32>((atan2(_e1424, (_e1426 + 0.00001f)) * 40f), (length(_e1195) * 4f));
let _e1433 = noise_f((&param_107));
let _e1434 = mix(_e1342, vec3<f32>(0.95f, 0.85f, 0.65f), vec3<f32>(0.25f, 0.25f, 0.25f));
let _e1442 = smoothstep(0.1f, 0.9f, (((0.5f + (0.75f * _e1422)) + (0.55f * _e1215)) + (0.16f * (_e1433 - 0.5f))));
param_108 = _e1256;
let _e1469 = snLoud_f((&param_108));
let _e1471 = snRim;
let _e1473 = ((((((_e1434 * _e1434) * (0.16f + (0.1f * _e1433))) + (_e1434 * ((0.85f * _e1442) + (0.22f * (1f - smoothstep(-0.6f, -0.3f, _e1422)))))) + (vec3<f32>(1f, 0.96f, 0.86f) * ((0.9f * pow(clamp((_e1422 * 1.35f), 0f, 1f), 3f)) + (0.3f * pow(_e1442, 6f))))) * (1f - (0.8f * clamp((_e1212 * -1.1f), 0f, 1f)))) + (((_e1434 * 0.35f) * _e1469) * _e1471));
phi_5037_ = mix(_e1410, mix(_e1473, (_e1473 * 0.4f), vec3((_e1328 * 0.6f))), vec3(_e1124));
}
let _e1481 = phi_5037_;
phi_5057_ = _e1481;
if (_e1132 > 0f) {
let _e1483 = dot(_e1195, _e1195);
param_109 = _e1256;
let _e1489 = snLoud_f((&param_109));
let _e1492 = snD;
param_110 = ((_e1195 * 7f) + vec2((f32(_e1256) * 5f)));
let _e1507 = noise_f((&param_110));
phi_5057_ = mix(_e1481, mix((_e1116 * 0.1f), (((_e1342 * (vec3<f32>(0.35f, 0.35f, 0.35f) + _e1342)) * ((0.4f + (0.75f * exp((_e1483 * -1.6f)))) + (0.7f * _e1489))) * (0.85f + (0.3f * _e1507))), vec3((smoothstep(0.002f, 0.014f, _e1492) * (1f - (0.6f * clamp((_e1214 * 0.8f), 0f, 1f)))))), vec3(_e1132));
}
let _e1517 = phi_5057_;
phi_5059_ = _e1517;
if (_e1130 > 0f) {
let _e1520 = max((1.1f / _e1031), 0.0065f);
let _e1521 = snD;
let _e1523 = ((_e1521 - _e1520) / _e1520);
if (dot(_e1116, vec3<f32>(0.333f, 0.333f, 0.333f)) > 0.4f) {
param_111 = _e1256;
let _e1536 = snLoud_f((&param_111));
phi_5055_ = mix(vec3<f32>(0.1f, 0.12f, 0.17f), (_e1342 * 0.55f), vec3((0.45f + (0.4f * _e1536))));
} else {
param_112 = _e1256;
let _e1542 = snLoud_f((&param_112));
phi_5055_ = mix(vec3<f32>(0.93f, 0.95f, 0.97f), (_e1342 * 1.1f), vec3((0.35f + (0.4f * _e1542))));
}
let _e1548 = phi_5055_;
phi_5059_ = mix(_e1517, mix((_e1116 * (1f + (0.04f * _e1215))), _e1548, vec3(max(exp(((-(_e1523) * _e1523) * 1.2f)), (0.75f * clamp(((_e1214 * 1.3f) - 0.35f), 0f, 1f))))), vec3(_e1130));
}
let _e1557 = phi_5059_;
let _e1560 = given.uKind[4i];
let _e1569 = given.uKeys;
let _e1570 = snTip;
if _e520 {
phi_5073_ = (0.42f + _e1135);
} else {
phi_5073_ = (0.5f + _e1135);
}
let _e1580 = phi_5073_;
local_20 = (_e1180 + (mix(_e1116, mix(_e1557, mix(vec3<f32>(1f, 0.995f, 0.98f), _e1560, vec3(_e1126)), vec3(clamp(((_e1356 * ((0.3f + (0.5f * _e1126)) + (0.7f * _e1214))) + ((_e1569 * _e1570) * 0.8f)), 0f, 1f))), vec3((smoothstep(-(_e1162), _e1162, _e1209) * mix(_e1580, 1f, _e1258)))) * vec3<f32>(0.33333334f, 0.33333334f, 0.33333334f)));
continue;
} else {
break;
}
continuing {
let _e1660 = local_20;
phi_4967_ = _e1660;
phi_4966_ = (_e1182 + 1i);
}
}
let _e1589 = local_17;
return _e1589;
}
fn worldStand_f(p_11: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_113: f32;
var phi_5196_: f32;
let _e439 = given.uStand[0u];
param_113 = _e439;
let _e440 = rot_f((&param_113));
let _e441 = (*p_11);
(*p_11) = (_e440 * _e441);
let _e445 = given.uBend[0u];
if (_e445 > 1.5f) {
let _e447 = (6.2831855f / _e445);
let _e448 = (*p_11);
let _e449 = length(_e448);
if (_e449 > 0.00001f) {
let _e452 = (*p_11)[1u];
let _e454 = (*p_11)[0u];
phi_5196_ = atan2(_e452, _e454);
} else {
phi_5196_ = 0f;
}
let _e457 = phi_5196_;
let _e464 = abs(((_e457 - (floor((_e457 / _e447)) * _e447)) - (3.1415927f / _e445)));
(*p_11) = (vec2<f32>(cos(_e464), sin(_e464)) * _e449);
}
let _e471 = given.uBend[1u];
let _e473 = (*p_11);
let _e474 = (*p_11);
let _e479 = (*p_11);
(*p_11) = (_e479 * max(0.2f, (1f + ((0.55f * _e471) * dot(_e473, _e474)))));
let _e483 = given.uBend[2u];
let _e486 = (*p_11)[1u];
let _e489 = given.uTime;
let _e493 = (*p_11)[1u];
let _e501 = (*p_11)[0u];
let _e506 = (*p_11)[0u];
let _e515 = (*p_11);
(*p_11) = (_e515 + (vec2<f32>((sin(((_e486 * 9f) + (_e489 * 0.53f))) + (0.6f * sin(((_e493 * 21f) - (_e489 * 0.71f))))), (sin(((_e501 * 8f) - (_e489 * 0.47f))) + (0.6f * sin(((_e506 * 19f) + (_e489 * 0.67f)))))) * (0.02f * _e483)));
let _e517 = (*p_11);
let _e520 = given.uStand[3u];
let _e524 = given.uStand;
return ((_e517 / vec2(_e520)) + _e524.yz);
}
fn main_1() {
var param_114: vec2<f32>;
var param_115: vec2<f32>;
var param_116: vec3<f32>;
var param_117: vec2<f32>;
var param_118: vec3<f32>;
var param_119: f32;
var param_120: vec3<f32>;
var param_121: vec2<f32>;
var phi_4775_: vec2<f32>;
var phi_4776_: vec3<f32>;
let _e444 = gl_FragCoord_1[0u];
let _e447 = given.uRes[1u];
let _e449 = gl_FragCoord_1[1u];
let _e451 = gl_FragCoord_1;
let _e456 = vec4<f32>(_e444, (_e447 - _e449), _e451.z, _e451.w).xy;
let _e458 = given.uRes;
let _e462 = ((_e456 - (_e458 * 0.5f)) / vec2(_e447));
let _e464 = given.uSize;
let _e467 = (_e462 / vec2((0.5f + _e464)));
let _e469 = given.uWorld;
let _e470 = (_e469 > 0.5f);
phi_4775_ = _e467;
if _e470 {
param_114 = _e467;
let _e471 = worldStand_f((&param_114));
phi_4775_ = _e471;
}
let _e473 = phi_4775_;
param_115 = _e473;
let _e474 = render_f((&param_115));
let _e475 = max(_e474, vec3<f32>(0f, 0f, 0f));
phi_4776_ = _e475;
if _e470 {
param_116 = _e475;
param_117 = _e462;
let _e476 = worldColour_f((&param_116), (&param_117));
phi_4776_ = _e476;
}
let _e478 = phi_4776_;
param_118 = _e478;
let _e480 = given.uHue;
param_119 = _e480;
let _e481 = hueShift_f((&param_118), (&param_119));
param_120 = _e481;
let _e482 = grade_f((&param_120));
let _e484 = given.uTime;
param_121 = (_e456 + vec2((fract(_e484) * 91.7f)));
let _e489 = hash21_f((&param_121));
let _e494 = clamp((_e482 + vec3(((_e489 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e494.x, _e494.y, _e494.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
