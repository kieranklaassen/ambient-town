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
var<private> slSlat: f32;
var<private> slLeft: f32;
var<private> slClock: f32;
var<private> slDawn: f32;
var<private> slMoon: f32;
var<private> slSnow: f32;
var<private> slMist: f32;
var<private> slHem: f32;
var<private> slSoft: f32;
var<private> slRain: f32;
var<private> slLight: array<vec3<f32>, 5>;
var<private> slAt: array<vec3<f32>, 5>;
var<private> slAll: vec3<f32>;
var<private> slLow: vec3<f32>;
var<private> slSky: vec3<f32>;
var<private> slBlue: vec3<f32>;
var<private> slAmber: vec3<f32>;
var<private> slPx: f32;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e482 = (*p);
(*p) = fract((_e482 * vec2<f32>(105.354f, 406.228f)));
let _e485 = (*p);
let _e486 = (*p);
let _e489 = (*p);
(*p) = (_e489 + vec2(dot(_e485, (_e486 + vec2<f32>(47.04f, 47.04f)))));
let _e493 = (*p)[0u];
let _e495 = (*p)[1u];
return fract((_e493 * _e495));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e482 = (*c);
let _e490 = (*c)[2u];
let _e494 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e482.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e494)) * _e490);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e484 = (*c_1);
let _e489 = (*c_1);
let _e495 = (*c_1)[2u];
let _e497 = (*c_1)[1u];
let _e500 = mix(vec4<f32>(_e484.z, _e484.y, -1f, 0.6666667f), vec4<f32>(_e489.y, _e489.z, 0f, -0.33333334f), vec4(step(_e495, _e497)));
q = _e500;
let _e503 = (*c_1)[0u];
let _e508 = (*c_1)[0u];
let _e513 = q[0u];
let _e514 = (*c_1)[0u];
r = mix(vec4<f32>(_e500.x, _e500.y, _e500.w, _e503), vec4<f32>(_e508, _e500.y, _e500.z, _e500.x), vec4(step(_e513, _e514)));
let _e519 = r[0u];
let _e521 = r[3u];
let _e523 = r[1u];
let _e525 = (_e519 - min(_e521, _e523));
let _e527 = r[2u];
let _e528 = r[3u];
let _e529 = r[1u];
let _e536 = r[0u];
let _e539 = r[0u];
return vec3<f32>(abs((_e527 + ((_e528 - _e529) / ((6f * _e525) + 0.000001f)))), (_e525 / (_e536 + 0.000001f)), _e539);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_6156_: bool;
let _e486 = given.uCalm;
let _e487 = (_e486 <= 0f);
phi_6156_ = _e487;
if _e487 {
let _e489 = given.uPull;
phi_6156_ = (_e489 <= 0f);
}
let _e492 = phi_6156_;
if _e492 {
let _e493 = (*c_2);
return _e493;
}
let _e494 = (*c_2);
param = _e494;
let _e495 = gradeToHsv_f((&param));
h = _e495;
let _e497 = given.uArcMid;
let _e499 = given.uArcWide;
let _e501 = h[0u];
let _e509 = h[1u];
let _e512 = h[2u];
param_1 = vec3<f32>(fract((_e497 + (_e499 * sin((6.2831855f * (_e501 - 0.32f)))))), (_e509 * 0.9f), _e512);
let _e514 = gradeToRgb_f((&param_1));
let _e515 = (*c_2);
let _e517 = given.uPull;
(*c_2) = mix(_e515, _e514, vec3(_e517));
let _e520 = (*c_2);
let _e522 = (*c_2);
(*c_2) = mix(_e522, vec3(dot(_e520, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e486));
let _e526 = min(_e486, 0.5f);
let _e527 = (*c_2);
return ((_e527 * (1f - (0.2f * _e526))) + vec3((0.024f * _e526)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e483 = (*turn);
let _e484 = (_e483 * 6.2831855f);
let _e485 = cos(_e484);
let _e486 = (*c_3);
let _e488 = (*c_3);
let _e493 = (*c_3);
return (((_e486 * _e485) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e488) * sin(_e484))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e493)) * (1f - _e485)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e482 = (*c_4);
return dot(_e482, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_6682_: f32;
var phi_6683_: vec3<f32>;
var phi_6684_: f32;
let _e486 = (*c_5);
let _e490 = given.uTouch[0u];
(*c_5) = (min(_e486, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e490)));
let _e494 = (*c_5);
let _e497 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e494, vec3((1f + (select(1.1f, 0.7f, (_e497 < 0f)) * _e497)))), vec3<f32>(0f, 0f, 0f));
let _e505 = (*c_5);
param_2 = _e505;
let _e506 = worldLight_f((&param_2));
let _e509 = given.uTouch[3u];
phi_6682_ = _e506;
if (_e509 > 0f) {
let _e511 = (*c_5);
(*c_5) = max((_e511 + vec3((_e509 * (1f - (2f * min(_e506, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e519 = (*c_5);
param_3 = _e519;
let _e520 = worldLight_f((&param_3));
phi_6682_ = _e520;
}
let _e522 = phi_6682_;
let _e524 = given.uToned;
if (_e524 > 0f) {
let _e526 = clamp(_e522, 0f, 1f);
if (_e526 < 0.5f) {
let _e530 = given.uTones[0i];
let _e533 = given.uTones[1i];
phi_6683_ = mix(_e530, _e533, vec3(smoothstep(0f, 0.5f, _e526)));
} else {
let _e539 = given.uTones[1i];
let _e542 = given.uTones[2i];
phi_6683_ = mix(_e539, _e542, vec3(smoothstep(0.5f, 1f, _e526)));
}
let _e547 = phi_6683_;
let _e548 = (*c_5);
(*c_5) = mix(_e548, _e547, vec3(_e524));
}
let _e551 = (*c_5);
param_4 = _e551;
let _e552 = worldLight_f((&param_4));
let _e554 = (*c_5);
let _e557 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e552), _e554, vec3((1f + (select(1.2f, 1f, (_e557 < 0f)) * _e557)))), vec3<f32>(0f, 0f, 0f));
let _e567 = given.uMist[3u];
if (_e567 > 0f) {
let _e570 = (*p_1)[1u];
let _e572 = clamp((0.5f + _e570), 0f, 1f);
let _e574 = given.uMistFrom;
if (_e574 < 0f) {
phi_6684_ = mix(1f, (1f - _e572), -(_e574));
} else {
phi_6684_ = mix(1f, _e572, _e574);
}
let _e581 = phi_6684_;
let _e582 = (*c_5);
let _e584 = given.uMist;
(*c_5) = mix(_e582, _e584.xyz, vec3(clamp((_e567 * mix(1f, (1.4f * _e581), abs(_e574))), 0f, 1f)));
}
let _e593 = (*c_5);
let _e595 = given.uEdge;
let _e596 = (*p_1);
return (_e593 * (1f - (_e595 * smoothstep(0.3f, 1.05f, length((_e596 * vec2<f32>(0.8f, 1.1f)))))));
}
fn rot_f(a: ptr<function, f32>) -> mat2x2<f32> {
let _e482 = (*a);
let _e483 = cos(_e482);
let _e484 = (*a);
let _e485 = sin(_e484);
return mat2x2<f32>(vec2<f32>(_e483, -(_e485)), vec2<f32>(_e485, _e483));
}
fn slCard_f(A: ptr<function, vec3<f32>>, ro: ptr<function, vec3<f32>>, rd: ptr<function, vec3<f32>>) -> vec3<f32> {
var b: vec3<f32>;
var q_1: vec3<f32>;
let _e487 = (*ro)[0u];
let _e489 = (*A)[0u];
let _e492 = (*ro)[2u];
let _e494 = (*A)[2u];
let _e497 = normalize(vec3<f32>((_e487 - _e489), 0f, (_e492 - _e494)));
b = _e497;
let _e498 = (*A);
let _e499 = (*ro);
let _e502 = (*rd);
let _e505 = (dot((_e498 - _e499), _e497) / min(dot(_e502, _e497), -0.0001f));
let _e506 = (*ro);
let _e507 = (*rd);
let _e510 = (*A);
let _e511 = ((_e506 + (_e507 * _e505)) - _e510);
q_1 = _e511;
let _e513 = b[2u];
let _e516 = b[0u];
let _e520 = q_1[1u];
return vec3<f32>(dot(_e511, vec3<f32>(-(_e513), 0f, _e516)), _e520, _e505);
}
fn screenOf_f(light: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e482 = (*light);
(*light) = max(_e482, vec3<f32>(0f, 0f, 0f));
let _e484 = (*light);
let _e485 = (*light);
let _e489 = (*light);
(*light) = ((_e484 * (vec3<f32>(1f, 1f, 1f) + (_e485 * 0.18f))) / (vec3<f32>(1f, 1f, 1f) + _e489));
let _e492 = (*light);
return pow(_e492, vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn band_f(x: ptr<function, f32>) -> f32 {
let _e482 = (*x);
let _e484 = (clamp(_e482, 0f, 1f) * 15f);
let _e486 = i32(floor(_e484));
let _e489 = given.uBands[_e486];
let _e494 = given.uBands[min((_e486 + 1i), 15i)];
return mix(_e489, _e494, fract(_e484));
}
fn slCut_f(d: ptr<function, f32>, w: ptr<function, f32>) -> f32 {
let _e483 = (*w);
let _e485 = (*w);
let _e486 = (*d);
return (1f - smoothstep(-(_e483), _e485, _e486));
}
fn slLine_f(x_1: ptr<function, f32>, r_1: ptr<function, f32>, w_1: ptr<function, f32>) -> f32 {
var param_5: f32;
var param_6: f32;
let _e486 = (*x_1);
let _e488 = (*r_1);
param_5 = (abs(_e486) - _e488);
let _e490 = (*w_1);
param_6 = _e490;
let _e491 = slCut_f((&param_5), (&param_6));
return _e491;
}
fn slGlobe_f(col: ptr<function, vec3<f32>>, to: ptr<function, vec3<f32>>, rd_1: ptr<function, vec3<f32>>, t: ptr<function, f32>, r_2: ptr<function, f32>, c_6: ptr<function, vec3<f32>>, core: ptr<function, vec3<f32>>) {
var param_7: f32;
var param_8: f32;
var param_9: f32;
var param_10: f32;
var param_11: f32;
let _e493 = (*to);
let _e494 = (*rd_1);
let _e495 = dot(_e493, _e494);
let _e496 = slPx;
let _e497 = (_e495 * _e496);
let _e498 = (*t);
if ((_e495 > (_e498 + 0.1f)) || (_e495 < 0f)) {
return;
}
let _e503 = (*to);
let _e504 = (*rd_1);
let _e506 = (_e503 - (_e504 * _e495));
let _e507 = dot(_e506, _e506);
let _e508 = (*col);
let _e509 = (*c_6);
let _e512 = sqrt(_e507);
let _e513 = (*r_2);
let _e516 = (*r_2);
param_7 = (_e512 - (_e513 * 1.2f));
param_8 = (_e516 * 0.2f);
param_9 = _e497;
let _e518 = slLine_f((&param_7), (&param_8), (&param_9));
(*col) = mix(_e508, ((vec3<f32>(0.85f, 0.55f, 0.2f) * _e509) * 0.5f), vec3(_e518));
let _e521 = (*col);
let _e522 = (*c_6);
let _e524 = (*core);
let _e526 = (*r_2);
let _e527 = (*r_2);
let _e534 = (*r_2);
param_10 = (_e512 - _e534);
param_11 = _e497;
let _e536 = slCut_f((&param_10), (&param_11));
(*col) = mix(_e521, ((_e522 * 0.7f) + (_e524 * exp(((-(_e507) / (_e526 * _e527)) * 2.6f)))), vec3(_e536));
let _e539 = (*c_6);
let _e542 = (*r_2);
let _e543 = (*r_2);
let _e549 = (*col);
(*col) = (_e549 + ((_e539 * 0.1f) / vec3((1f + ((_e507 * 0.25f) / (_e542 * _e543))))));
return;
}
fn slFacing_f(n: ptr<function, vec3<f32>>, to_1: ptr<function, vec3<f32>>) -> f32 {
let _e483 = (*n);
let _e484 = (*to_1);
let _e486 = (*to_1);
let _e487 = (*to_1);
return clamp((dot(_e483, _e484) * inverseSqrt((dot(_e486, _e487) + 0.00001f))), 0f, 1f);
}
fn slSlats_f(y: ptr<function, f32>) -> f32 {
let _e482 = slSlat;
let _e483 = (*y);
return (_e482 * smoothstep(-0.4f, 0.4f, sin((_e483 * 52.359882f))));
}
fn slIn_f(x_2: ptr<function, f32>, a_1: ptr<function, f32>, b_1: ptr<function, f32>, w_2: ptr<function, f32>) -> f32 {
let _e485 = (*a_1);
let _e486 = (*w_2);
let _e488 = (*a_1);
let _e489 = (*w_2);
let _e491 = (*x_2);
let _e493 = (*b_1);
let _e494 = (*w_2);
let _e496 = (*b_1);
let _e497 = (*w_2);
let _e499 = (*x_2);
return (smoothstep((_e485 - _e486), (_e488 + _e489), _e491) - smoothstep((_e493 - _e494), (_e496 + _e497), _e499));
}
fn hash11_f(n_1: ptr<function, f32>) -> f32 {
let _e482 = (*n_1);
return fract((sin((_e482 * 127.1f)) * 43758.547f));
}
fn slHemOf_f(z: ptr<function, f32>) -> f32 {
var param_12: f32;
var phi_6329_: f32;
let _e484 = given.uVar;
if (_e484 < 0.5f) {
let _e486 = slHem;
phi_6329_ = _e486;
} else {
let _e487 = slHem;
let _e490 = (*z);
param_12 = (floor((_e490 * 0.58823526f)) + 3f);
let _e494 = hash11_f((&param_12));
phi_6329_ = min(0.55f, ((0.19f + (1.6f * _e487)) + (0.16f * (_e494 - 0.5f))));
}
let _e500 = phi_6329_;
return _e500;
}
fn noise_f(p_2: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_13: vec2<f32>;
var param_14: vec2<f32>;
var param_15: vec2<f32>;
var param_16: vec2<f32>;
let _e487 = (*p_2);
let _e488 = floor(_e487);
let _e489 = (*p_2);
let _e490 = fract(_e489);
f = ((_e490 * _e490) * (vec2<f32>(3f, 3f) - (_e490 * 2f)));
param_13 = _e488;
let _e495 = hash21_f((&param_13));
param_14 = (_e488 + vec2<f32>(1f, 0f));
let _e497 = hash21_f((&param_14));
let _e499 = f[0u];
param_15 = (_e488 + vec2<f32>(0f, 1f));
let _e502 = hash21_f((&param_15));
param_16 = (_e488 + vec2<f32>(1f, 1f));
let _e504 = hash21_f((&param_16));
let _e505 = f[0u];
let _e508 = f[1u];
return mix(mix(_e495, _e497, _e499), mix(_e502, _e504, _e505), _e508);
}
fn slWet_f(w_3: ptr<function, vec2<f32>>) -> f32 {
var param_17: vec2<f32>;
let _e484 = (*w_3)[0u];
let _e487 = (*w_3)[1u];
let _e492 = (*w_3)[1u];
let _e495 = given.uTime;
param_17 = vec2<f32>(((_e484 * 48f) + (0.7f * sin((_e487 * 8f)))), ((_e492 * 2.4f) + (_e495 * 0.1f)));
let _e499 = noise_f((&param_17));
let _e501 = slRain;
let _e504 = given.uTexture;
return ((smoothstep(0.5f, 0.9f, _e499) * _e501) * (0.2f + (0.8f * _e504)));
}
fn slCentre_f(x_3: ptr<function, f32>, pitch: ptr<function, f32>) -> f32 {
let _e483 = (*x_3);
let _e484 = (*pitch);
let _e488 = (*pitch);
return ((fract((_e483 / _e484)) - 0.5f) * _e488);
}
fn slCome_f(P: ptr<function, vec3<f32>>, n_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var at: vec3<f32>;
var to_2: vec3<f32>;
var w_4: vec2<f32>;
var param_18: f32;
var param_19: f32;
var param_20: vec2<f32>;
var param_21: f32;
var param_22: f32;
var param_23: f32;
var param_24: f32;
var param_25: f32;
var param_26: f32;
var param_27: f32;
var param_28: f32;
var param_29: f32;
var param_30: f32;
var param_31: f32;
var param_32: f32;
var param_33: f32;
var param_34: f32;
var param_35: f32;
var param_36: f32;
var param_37: f32;
var param_38: f32;
var param_39: f32;
var param_40: f32;
var param_41: f32;
var param_42: f32;
var param_43: vec3<f32>;
var param_44: vec3<f32>;
var phi_6330_: f32;
var phi_6331_: f32;
var phi_6360_: f32;
var phi_6333_: vec3<f32>;
var phi_6332_: i32;
var phi_6336_: vec3<f32>;
var phi_6337_: vec3<f32>;
var phi_6338_: vec2<f32>;
var phi_6342_: f32;
var phi_6343_: f32;
var phi_6344_: f32;
var phi_6355_: f32;
var phi_6349_: f32;
var phi_6353_: f32;
var phi_6364_: f32;
var local: vec3<f32>;
var local_1: f32;
var local_2: vec3<f32>;
let _e514 = given.uVar;
let _e515 = (_e514 < 0.5f);
if _e515 {
let _e517 = (*P)[2u];
phi_6330_ = (2.2f - _e517);
} else {
let _e520 = (*P)[0u];
phi_6330_ = (0.66f - _e520);
}
let _e523 = phi_6330_;
let _e524 = max(_e523, 0f);
if _e515 {
phi_6331_ = (0.018f + (0.05f * _e524));
} else {
phi_6331_ = (0.02f + (0.07f * _e524));
}
let _e530 = phi_6331_;
let _e531 = slSoft;
phi_6360_ = 0f;
phi_6333_ = vec3<f32>(0f, 0f, 0f);
phi_6332_ = 0i;
loop {
let _e534 = phi_6360_;
let _e536 = phi_6333_;
let _e538 = phi_6332_;
local = _e536;
if (_e538 < 5i) {
let _e541 = slAt[_e538];
at = _e541;
if _e515 {
phi_6337_ = vec3<f32>(_e541.x, _e541.y, 1f);
} else {
if (_e538 == 0i) {
phi_6336_ = _e541;
} else {
let _e547 = (*P);
phi_6336_ = (_e541 - _e547);
}
let _e550 = phi_6336_;
phi_6337_ = _e550;
}
let _e552 = phi_6337_;
to_2 = _e552;
if _e515 {
let _e553 = (*P);
phi_6338_ = (_e553.xy + (_e552.xy * _e524));
} else {
let _e558 = (*P);
let _e562 = to_2[0u];
phi_6338_ = (_e558.zy + (_e552.zy * (_e524 / _e562)));
}
let _e567 = phi_6338_;
w_4 = _e567;
if _e515 {
let _e569 = at[2u];
phi_6343_ = _e569;
} else {
if (_e538 == 0i) {
let _e571 = slMoon;
phi_6342_ = (1.4f - (0.7f * _e571));
} else {
phi_6342_ = 1f;
}
let _e575 = phi_6342_;
phi_6343_ = _e575;
}
let _e577 = phi_6343_;
let _e578 = ((_e530 * _e531) * _e577);
if _e515 {
let _e580 = w_4[0u];
phi_6344_ = (_e580 - 0.45f);
} else {
let _e583 = w_4[0u];
param_18 = _e583;
param_19 = 1.7f;
let _e584 = slCentre_f((&param_18), (&param_19));
phi_6344_ = _e584;
}
let _e586 = phi_6344_;
let _e587 = (_e538 == 1i);
phi_6355_ = _e534;
if _e587 {
param_20 = _e567;
let _e588 = slWet_f((&param_20));
phi_6355_ = (0.75f * _e588);
}
let _e591 = phi_6355_;
let _e593 = w_4[0u];
param_21 = _e593;
let _e594 = slHemOf_f((&param_21));
let _e596 = w_4[1u];
param_22 = _e596;
param_23 = -0.22f;
param_24 = _e594;
param_25 = _e578;
let _e597 = slIn_f((&param_22), (&param_23), (&param_24), (&param_25));
let _e598 = slLeft;
param_26 = _e586;
let _e601 = slLeft;
param_27 = _e601;
param_28 = -(_e598);
param_29 = min(_e578, 0.3f);
let _e602 = slIn_f((&param_26), (&param_27), (&param_28), (&param_29));
let _e604 = w_4[1u];
param_30 = _e604;
let _e605 = slSlats_f((&param_30));
let _e613 = ((_e597 * _e602) * (1f - ((_e605 * 0.9f) * exp(((-(_e578) * _e578) * 110f)))));
local_1 = _e591;
if _e515 {
param_31 = _e586;
param_32 = -0.035f;
param_33 = 0.035f;
param_34 = _e578;
let _e614 = slIn_f((&param_31), (&param_32), (&param_33), (&param_34));
param_35 = _e586;
param_36 = 0.435f;
param_37 = 0.475f;
param_38 = (_e578 + 0.01f);
let _e619 = slIn_f((&param_35), (&param_36), (&param_37), (&param_38));
let _e621 = w_4[1u];
param_39 = _e621;
let _e622 = slHem;
param_40 = _e622;
param_41 = 0.8f;
param_42 = _e578;
let _e623 = slIn_f((&param_39), (&param_40), (&param_41), (&param_42));
phi_6353_ = ((_e613 * (1f - (0.85f * _e614))) + ((0.5f * _e619) * _e623));
} else {
if (_e538 == 0i) {
phi_6349_ = 0.8f;
} else {
phi_6349_ = (1.6f / (1f + (0.055f * dot(_e552, _e552))));
}
let _e632 = phi_6349_;
phi_6353_ = (_e613 * _e632);
}
let _e635 = phi_6353_;
let _e637 = slLight[_e538];
let _e639 = (*n_2);
param_43 = _e639;
param_44 = _e552;
let _e640 = slFacing_f((&param_43), (&param_44));
if (_e587 || (_e538 == 3i)) {
phi_6364_ = (1f - _e591);
} else {
phi_6364_ = 1f;
}
let _e647 = phi_6364_;
local_2 = (_e536 + (((_e637 * _e635) * sqrt(_e640)) * _e647));
continue;
} else {
break;
}
continuing {
let _e657 = local_1;
phi_6360_ = _e657;
let _e660 = local_2;
phi_6333_ = _e660;
phi_6332_ = (_e538 + 1i);
}
}
let _e652 = local;
return _e652;
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_388_: bool;
var phi_395_: bool;
var phi_402_: bool;
let _e483 = (*uv)[0u];
let _e484 = (_e483 < 0f);
phi_388_ = _e484;
if !(_e484) {
let _e486 = (*uv)[0u];
phi_388_ = (_e486 > 1f);
}
let _e489 = phi_388_;
phi_395_ = _e489;
if !(_e489) {
let _e492 = (*uv)[1u];
phi_395_ = (_e492 < 0f);
}
let _e495 = phi_395_;
phi_402_ = _e495;
if !(_e495) {
let _e498 = (*uv)[1u];
phi_402_ = (_e498 > 1f);
}
let _e501 = phi_402_;
if _e501 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e502 = (*uv);
let _e503 = textureSample(uMapT, uMapS, _e502);
return _e503;
}
fn slStep_f(x_4: ptr<function, f32>, a_2: ptr<function, f32>, b_2: ptr<function, f32>) -> f32 {
let _e484 = (*a_2);
let _e485 = (*b_2);
let _e486 = (*x_4);
return (1f - smoothstep(_e484, _e485, _e486));
}
fn hash22_f(p_3: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_45: vec2<f32>;
var param_46: vec2<f32>;
let _e484 = (*p_3);
param_45 = _e484;
let _e485 = hash21_f((&param_45));
let _e486 = (*p_3);
param_46 = ((_e486 + vec2(_e485)) + vec2<f32>(17.3f, 17.3f));
let _e490 = hash21_f((&param_46));
return vec2<f32>(_e485, _e490);
}
fn slCountry_f(c_7: ptr<function, vec3<f32>>, rd_2: ptr<function, vec3<f32>>, away: ptr<function, f32>) -> vec3<f32> {
var h_1: vec2<f32>;
var param_47: vec2<f32>;
var param_48: f32;
var param_49: f32;
var param_50: vec2<f32>;
var param_51: vec2<f32>;
var param_52: vec2<f32>;
var param_53: vec2<f32>;
var param_54: vec2<f32>;
var param_55: f32;
var param_56: f32;
var param_57: f32;
var param_58: vec2<f32>;
var param_59: f32;
var param_60: f32;
var param_61: vec2<f32>;
var param_62: vec2<f32>;
var param_63: vec2<f32>;
var param_64: f32;
var param_65: f32;
var param_66: f32;
var param_67: f32;
var param_68: f32;
var param_69: f32;
var phi_6377_: f32;
var phi_6378_: f32;
var phi_6379_: vec3<f32>;
var phi_6388_: f32;
var phi_6387_: f32;
var phi_6382_: f32;
var phi_6381_: f32;
var phi_6380_: i32;
var local_3: f32;
var local_4: f32;
var local_5: f32;
var local_6: f32;
var phi_6383_: i32;
var phi_6385_: f32;
var phi_6384_: i32;
var local_7: f32;
var local_8: f32;
var local_9: f32;
var local_10: f32;
var local_11: f32;
var local_12: f32;
let _e510 = given.uOwn[6i];
let _e512 = given.uVar;
let _e513 = (_e512 < 0.5f);
if _e513 {
let _e515 = (*rd_2)[2u];
phi_6377_ = _e515;
} else {
let _e517 = (*rd_2)[0u];
phi_6377_ = abs(_e517);
}
let _e520 = phi_6377_;
if _e513 {
let _e522 = (*rd_2)[0u];
phi_6378_ = _e522;
} else {
let _e524 = (*rd_2)[2u];
phi_6378_ = _e524;
}
let _e526 = phi_6378_;
let _e529 = clamp((_e526 / max(_e520, 0.04f)), -14f, 14f);
let _e530 = select(0.03f, 0.05f, _e513);
let _e531 = slPx;
let _e533 = slMist;
let _e536 = slRain;
let _e538 = (((_e531 * 1.5f) + (0.02f * _e533)) + (0.004f * _e536));
let _e539 = abs(_e510);
let _e542 = given.uOwn[7i];
let _e545 = max(_e539, max(-(_e542), 0f));
if (_e545 > 0f) {
let _e548 = (*rd_2)[1u];
let _e553 = ((vec2<f32>(_e529, (_e548 / max(_e520, 0.2f))) * 22f) + vec2<f32>(3f, 8f));
param_47 = floor(_e553);
let _e555 = hash22_f((&param_47));
h_1 = _e555;
let _e560 = ((fract(_e553) - vec2<f32>(0.2f, 0.2f)) - (_e555.yx * 0.6f));
let _e562 = h_1[0u];
let _e566 = h_1[1u];
let _e568 = h_1[1u];
let _e570 = dot(_e560, _e560);
let _e576 = (*rd_2)[1u];
let _e579 = slDawn;
let _e582 = slMist;
let _e585 = slSnow;
let _e590 = (*c_7);
(*c_7) = (_e590 + ((((((((((vec3<f32>(0.8f, 0.88f, 1f) * step(0.62f, _e562)) * _e566) * _e568) * exp((_e570 * -260f))) * 0.5f) * smoothstep(0.02f, 0.3f, _e576)) * (1f - _e579)) * (1f - _e582)) * (1f - (0.8f * _e585))) * _e545));
}
if (_e539 > 0f) {
if _e513 {
phi_6379_ = vec3<f32>(0.29f, (0.03f + (0.24f * _e539)), 1f);
} else {
phi_6379_ = vec3<f32>(1f, (0.3f + (0.1f * _e539)), 1.2f);
}
let _e600 = phi_6379_;
let _e602 = (*rd_2);
let _e604 = length((_e602 - normalize(_e600)));
let _e605 = slMoon;
param_48 = (_e604 - 0.022f);
param_49 = 0.002f;
let _e608 = slCut_f((&param_48), (&param_49));
let _e610 = (*rd_2);
param_50 = (_e610.xy * 90f);
let _e613 = noise_f((&param_50));
let _e624 = (*c_7);
(*c_7) = (_e624 + ((vec3<f32>(0.85f, 0.9f, 1f) * _e605) * (((1.2f * _e608) * (1f - (0.35f * _e613))) + (0.12f * exp(((-(_e604) * _e604) * 40f))))));
}
if (_e510 < 0f) {
let _e628 = slClock;
phi_6388_ = 1f;
phi_6387_ = (((_e529 * 0.9f) + (_e628 * 0.004f)) + 2.6f);
phi_6382_ = 0f;
phi_6381_ = 0f;
phi_6380_ = 0i;
loop {
let _e633 = phi_6388_;
let _e635 = phi_6387_;
let _e637 = phi_6382_;
let _e639 = phi_6381_;
let _e641 = phi_6380_;
local_3 = _e639;
local_4 = _e639;
local_5 = _e637;
local_6 = _e637;
if (_e641 < 5i) {
param_51 = vec2<f32>(_e635, (2f + f32(_e641)));
let _e646 = noise_f((&param_51));
local_8 = (_e633 * 0.42f);
local_9 = ((_e635 * 2.1f) + 1.7f);
local_10 = (_e637 + _e633);
local_11 = (_e639 + (_e633 * (1f - abs(((2f * _e646) - 1f)))));
continue;
} else {
break;
}
continuing {
let _e963 = local_8;
phi_6388_ = _e963;
let _e966 = local_9;
phi_6387_ = _e966;
let _e969 = local_10;
phi_6382_ = _e969;
let _e972 = local_11;
phi_6381_ = _e972;
phi_6380_ = (_e641 + 1i);
}
}
let _e658 = -(_e510);
let _e660 = local_3;
let _e663 = local_4;
let _e666 = local_5;
let _e668 = local_6;
let _e673 = ((_e658 * (0.02f + (((0.42f * _e660) * _e663) / (_e666 * _e668)))) + 0.01f);
let _e675 = slClock;
let _e677 = ((_e529 * 8f) + (_e675 * 0.035f));
let _e679 = (*rd_2)[1u];
let _e680 = (_e679 * 12f);
let _e682 = (_e677 + (_e679 * 19.2f));
param_52 = vec2<f32>(_e682, _e680);
let _e684 = noise_f((&param_52));
param_53 = vec2<f32>((_e682 + 0.6f), _e680);
let _e687 = noise_f((&param_53));
param_54 = vec2<f32>(((_e677 * 3f) - (_e679 * 48f)), (_e679 * 36f));
let _e694 = noise_f((&param_54));
let _e698 = slLow;
let _e701 = slLight[0i];
let _e704 = slDawn;
let _e707 = slSky;
let _e709 = slLow;
let _e712 = (*rd_2)[1u];
let _e720 = (*c_7);
let _e721 = slLow;
let _e722 = (*rd_2)[1u];
let _e723 = max(_e722, 0f);
let _e731 = (*rd_2)[1u];
param_55 = (_e731 - _e673);
param_56 = _e538;
let _e733 = slCut_f((&param_55), (&param_56));
(*c_7) = mix(_e720, mix(mix(((_e707 * 1.3f) + (_e709 * 0.12f)), (((_e698 * 1.1f) + (_e701 * 0.2f)) + (vec3<f32>(0.5f, 0.25f, 0.16f) * _e704)), vec3(smoothstep(-0.1f, 0.25f, ((((_e684 - _e687) + (0.4f * _e694)) - 0.2f) + (0.35f * ((_e712 / _e673) - 0.6f)))))), _e721, vec3((0.25f + (0.6f * exp((_e723 * -16f)))))), vec3(_e733));
phi_6383_ = 0i;
loop {
let _e737 = phi_6383_;
if (_e737 < 2i) {
let _e739 = f32(_e737);
let _e741 = (13f - (6f * _e739));
let _e743 = slClock;
let _e747 = ((_e529 * _e741) + (_e743 * (0.35f + (0.5f * _e739))));
let _e748 = floor(_e747);
phi_6385_ = 1f;
phi_6384_ = -1i;
loop {
let _e750 = phi_6385_;
let _e752 = phi_6384_;
local_7 = _e750;
if (_e752 <= 1i) {
let _e754 = f32(_e752);
let _e755 = (_e748 + _e754);
param_57 = ((_e755 - (floor((_e755 / 512f)) * 512f)) + (37f * _e739));
let _e762 = hash11_f((&param_57));
param_58 = vec2<f32>((_e755 * 0.13f), _e739);
let _e777 = noise_f((&param_58));
let _e780 = (((((0.05f + ((0.11f * _e762) * _e762)) * (0.7f + (0.8f * _e739))) * _e777) * 1.5f) * _e658);
let _e781 = (-0.03f + _e780);
let _e782 = (*rd_2)[1u];
let _e787 = clamp(((_e781 - _e782) / max((_e780 + 0.14f), 0.08f)), 0f, 1f);
let _e801 = (*rd_2)[1u];
local_12 = min(_e750, max((abs((((((_e747 - _e748) - _e754) - 0.25f) - (0.5f * _e762)) / _e741)) - ((0.004f + ((0.07f * _e787) * (0.55f + (0.45f * fract(((_e787 * 5f) + _e762)))))) * (0.6f + (0.6f * _e739)))), (_e801 - _e781)));
continue;
} else {
break;
}
continuing {
let _e981 = local_12;
phi_6385_ = _e981;
phi_6384_ = (_e752 + 1i);
}
}
let _e806 = (*rd_2)[1u];
let _e811 = local_7;
let _e813 = (*c_7);
let _e814 = slLow;
let _e818 = slSnow;
param_59 = min(_e811, ((_e806 + 0.05f) + (0.04f * _e739)));
param_60 = _e538;
let _e821 = slCut_f((&param_59), (&param_60));
(*c_7) = mix(_e813, ((_e814 * (0.5f - (0.3f * _e739))) * mix(1f, 1.5f, _e818)), vec3(_e821));
continue;
} else {
break;
}
continuing {
phi_6383_ = (_e737 + 1i);
}
}
}
if (_e510 > 0f) {
let _e827 = (*rd_2)[1u];
let _e829 = max((_e530 - _e827), 0f);
let _e830 = (_e829 + 0.012f);
let _e835 = slClock;
let _e840 = given.uTime;
let _e843 = vec2<f32>((((_e529 * (1f / _e830)) * 1.5f) + (_e835 * 0.06f)), ((1.7f / _e830) + (_e840 * 0.05f)));
param_61 = (_e843 * vec2<f32>(1f, 1.6f));
let _e845 = noise_f((&param_61));
param_62 = ((_e843 * vec2<f32>(2.7f, 4.1f)) + vec2<f32>(5f, 5f));
let _e849 = noise_f((&param_62));
let _e851 = ((_e845 * 0.6f) + (_e849 * 0.4f));
let _e852 = slLow;
let _e854 = slSky;
let _e856 = slLow;
let _e866 = (_e529 - select(1.2f, 0.29f, _e513));
let _e869 = (_e866 / (0.05f + (1.1f * _e829)));
let _e874 = slLight[0i];
let _e876 = slMoon;
let _e879 = slDawn;
let _e884 = given.uPad;
let _e896 = slAll;
let _e902 = slClock;
param_63 = vec2<f32>(((_e529 * 1.7f) + (_e902 * 0.006f)), 3f);
let _e906 = noise_f((&param_63));
let _e909 = (_e530 + (0.05f * smoothstep(0.55f, 0.8f, _e906)));
let _e910 = (*c_7);
let _e911 = slLow;
let _e913 = slSky;
let _e915 = (*rd_2)[1u];
param_64 = (_e915 - _e909);
param_65 = _e538;
let _e917 = slCut_f((&param_64), (&param_65));
(*c_7) = mix(_e910, mix((_e911 * 0.6f), _e913, vec3<f32>(0.4f, 0.4f, 0.4f)), vec3(((_e917 * smoothstep(-0.02f, 0.02f, ((_e909 - _e530) - 0.002f))) * _e510)));
let _e925 = (*c_7);
let _e926 = (*rd_2)[1u];
param_66 = (_e926 - _e530);
param_67 = _e538;
let _e928 = slCut_f((&param_66), (&param_67));
(*c_7) = mix(_e925, (((mix((_e852 * 0.9f), ((_e854 * 0.7f) + (_e856 * 0.12f)), vec3(clamp((_e829 * 5f), 0f, 1f))) * (0.75f + (0.5f * _e851))) + ((((((_e874 * 0.5f) + (vec3<f32>(0.5f, 0.55f, 0.6f) * _e876)) + (vec3<f32>(1f, 0.55f, 0.3f) * _e879)) * exp((-(_e869) * _e869))) * (0.1f + (0.9f * smoothstep((0.5f - (0.1f * _e884)), 0.85f, _e851)))) * clamp((1f - (_e829 * 1.2f)), 0f, 1f))) + ((_e896 * 0.05f) * smoothstep(0.55f, 0.85f, _e851))), vec3((_e928 * _e510)));
let _e932 = (*rd_2)[1u];
let _e937 = vec2<f32>(_e866, (((_e932 - _e530) - 0.055f) / max(_e520, 0.2f)));
let _e938 = slDawn;
param_68 = (length(_e937) - 0.05f);
param_69 = 0.003f;
let _e943 = slCut_f((&param_68), (&param_69));
let _e945 = (*rd_2)[1u];
let _e948 = dot(_e937, _e937);
let _e955 = (*c_7);
(*c_7) = (_e955 + (((vec3<f32>(1f, 0.6f, 0.34f) * _e938) * _e510) * (((1.2f * _e943) * step(_e530, _e945)) + (0.25f * exp((_e948 * -9f))))));
}
let _e957 = (*c_7);
return _e957;
}
fn slOut_f(rd_3: ptr<function, vec3<f32>>, w_5: ptr<function, vec2<f32>>, away_1: ptr<function, f32>, hem: ptr<function, f32>, px: ptr<function, f32>, through: ptr<function, vec3<f32>>) -> vec3<f32> {
var param_70: f32;
var param_71: f32;
var param_72: f32;
var param_73: vec2<f32>;
var param_74: vec2<f32>;
var param_75: f32;
var param_76: f32;
var param_77: vec3<f32>;
var param_78: vec3<f32>;
var param_79: f32;
var param_80: vec2<f32>;
var param_81: f32;
var param_82: f32;
var r_3: vec2<f32>;
var param_83: vec2<f32>;
var o: vec2<f32>;
var param_84: f32;
var param_85: f32;
var param_86: f32;
var param_87: f32;
var param_88: f32;
var param_89: f32;
var param_90: vec2<f32>;
var param_91: vec2<f32>;
var param_92: f32;
var param_93: f32;
var param_94: f32;
var param_95: vec2<f32>;
var param_96: f32;
var param_97: f32;
var param_98: f32;
var param_99: f32;
var phi_6389_: vec3<f32>;
var phi_6391_: vec3<f32>;
var phi_6390_: i32;
var phi_6393_: f32;
var phi_6397_: vec3<f32>;
var local_13: vec3<f32>;
var phi_6392_: vec3<f32>;
var local_14: vec3<f32>;
let _e519 = (*hem);
let _e520 = (*px);
let _e522 = (*hem);
let _e523 = (*px);
let _e526 = (*w_5)[1u];
let _e528 = slSlat;
let _e531 = (*w_5)[1u];
let _e532 = (*hem);
param_70 = ((_e531 - _e532) - 0.012f);
param_71 = 0.013f;
let _e535 = (*px);
param_72 = _e535;
let _e536 = slLine_f((&param_70), (&param_71), (&param_72));
let _e540 = (*through);
(*through) = (_e540 * (vec3<f32>(0.5f, 0.36f, 0.2f) * (1f - (0.6f * _e536))));
let _e542 = (*away_1);
let _e544 = slClock;
param_73 = vec2<f32>(((_e542 * 3f) + (_e544 * 0.05f)), 4f);
let _e548 = noise_f((&param_73));
let _e551 = (*away_1);
let _e553 = slClock;
param_74 = vec2<f32>(((_e551 * 13f) + (_e553 * 0.16f)), 9f);
let _e557 = noise_f((&param_74));
let _e560 = slLow;
let _e561 = slSky;
let _e563 = (*rd_3)[1u];
let _e567 = slLow;
let _e568 = slSnow;
let _e569 = slMoon;
let _e574 = (*rd_3)[1u];
let _e576 = slRain;
param_75 = (_e574 - ((-0.05f + (0.05f * _e548)) + (0.02f * _e557)));
param_76 = (0.004f + (0.02f * _e576));
let _e579 = slCut_f((&param_75), (&param_76));
let _e582 = given.uOwn[6i];
let _e587 = mix(mix(_e560, _e561, vec3(smoothstep(-0.02f, 0.3f, _e563))), (_e567 * mix(0.2f, 0.85f, max(_e568, (_e569 * 0.8f)))), vec3((_e579 * (1f - max(_e582, 0f)))));
let _e588 = abs(_e582);
let _e591 = given.uOwn[7i];
phi_6389_ = _e587;
if ((_e588 + max(-(_e591), 0f)) > 0f) {
param_77 = _e587;
let _e596 = (*rd_3);
param_78 = _e596;
let _e597 = (*away_1);
param_79 = _e597;
let _e598 = slCountry_f((&param_77), (&param_78), (&param_79));
phi_6389_ = _e598;
}
let _e600 = phi_6389_;
let _e601 = slLow;
let _e603 = (*rd_3)[1u];
let _e604 = (*away_1);
let _e607 = given.uTime;
let _e610 = (*rd_3)[1u];
param_80 = vec2<f32>(((_e604 * 2f) + (_e607 * 0.02f)), (_e610 * 4f));
let _e613 = noise_f((&param_80));
let _e619 = slAll;
let _e622 = slMist;
phi_6391_ = mix(_e600, ((((_e601 + vec3<f32>(0.01f, 0.01f, 0.01f)) * smoothstep(-0.7f, 0.4f, (_e603 + (0.2f * _e613)))) * 1.3f) + (_e619 * 0.015f)), vec3((0.85f * _e622)));
phi_6390_ = 1i;
loop {
let _e627 = phi_6391_;
let _e629 = phi_6390_;
local_13 = _e627;
if (_e629 < 5i) {
let _e632 = slAt[_e629];
let _e635 = given.uVar;
if (_e635 < 0.5f) {
phi_6393_ = 1f;
} else {
let _e639 = slAt[_e629][2u];
phi_6393_ = _e639;
}
let _e641 = phi_6393_;
let _e645 = normalize(vec3<f32>(_e632.x, _e632.y, _e641));
let _e646 = (*rd_3);
let _e647 = cross(_e646, _e645);
let _e648 = dot(_e647, _e647);
let _e649 = (*rd_3);
phi_6397_ = _e627;
if (dot(_e649, _e645) > 0f) {
let _e653 = slLight[_e629];
let _e658 = slMist;
phi_6397_ = (_e627 + (_e653 * ((exp((_e648 * -1800f)) * 0.9f) + ((0.06f + (0.08f * _e658)) / (1f + (_e648 * 300f))))));
}
let _e668 = phi_6397_;
local_14 = _e668;
continue;
} else {
break;
}
continuing {
let _e810 = local_14;
phi_6391_ = _e810;
phi_6390_ = (_e629 + 1i);
}
}
let _e670 = slMoon;
let _e675 = (*rd_3);
let _e677 = given.uVar;
param_81 = (length((_e675 - normalize(select(vec3<f32>(1f, 0.28f, 1.2f), vec3<f32>(0.29f, 0.03f, 1f), vec3((_e677 < 0.5f)))))) - 0.022f);
param_82 = 0.002f;
let _e685 = slCut_f((&param_81), (&param_82));
let _e688 = local_13;
let _e689 = (_e688 + (((vec3<f32>(0.85f, 0.9f, 1f) * _e670) * select(1f, 0f, (_e588 > 0f))) * _e685));
let _e690 = (*w_5);
let _e691 = (_e690 * vec2<f32>(34f, 30f));
param_83 = floor(_e691);
let _e693 = hash22_f((&param_83));
r_3 = _e693;
let _e699 = r_3[1u];
let _e701 = r_3[1u];
let _e705 = (((fract(_e691) - vec2<f32>(0.3f, 0.3f)) - (_e693 * 0.4f)) / vec2((0.3f + ((0.7f * _e699) * _e701))));
o = _e705;
let _e707 = slLow;
let _e709 = slAll;
let _e713 = o[1u];
param_84 = _e713;
param_85 = -0.25f;
param_86 = 0.1f;
let _e714 = slStep_f((&param_84), (&param_85), (&param_86));
let _e717 = slRain;
param_87 = length(_e705);
param_88 = 0.14f;
param_89 = 0.3f;
let _e719 = slStep_f((&param_87), (&param_88), (&param_89));
let _e722 = r_3[0u];
let _e725 = (*px);
let _e732 = mix(_e689, ((_e689 * 0.5f) + (((_e707 * 0.9f) + (_e709 * 0.05f)) * _e714)), vec3(((((_e717 * _e719) * step(0.5f, _e722)) * exp((_e725 * -30f))) * 0.8f)));
let _e733 = (*w_5);
param_90 = _e733;
let _e734 = slWet_f((&param_90));
let _e735 = slAll;
let _e740 = (_e732 + (((_e735 * 0.016f) - (_e732 * 0.3f)) * _e734));
let _e741 = slSnow;
phi_6392_ = _e740;
if (_e741 > 0f) {
let _e743 = (*w_5);
let _e745 = slClock;
let _e747 = (*w_5)[1u];
let _e754 = ((_e743 * 11f) + vec2<f32>(((_e745 * 0.35f) + (0.4f * sin((_e747 * 5f)))), (_e607 * 0.28f)));
param_91 = floor(_e754);
let _e756 = hash22_f((&param_91));
r_3 = _e756;
let _e757 = slSnow;
let _e758 = slLow;
let _e760 = slAll;
let _e769 = r_3[0u];
let _e771 = r_3[1u];
param_92 = length(((fract(_e754) - vec2<f32>(0.25f, 0.25f)) - (_e756 * 0.5f)));
param_93 = (0.05f * _e769);
param_94 = (0.06f + (0.12f * _e771));
let _e774 = slStep_f((&param_92), (&param_93), (&param_94));
let _e777 = slLow;
let _e779 = slAll;
let _e783 = slSnow;
let _e784 = (*w_5)[1u];
let _e787 = (*w_5)[0u];
param_95 = vec2<f32>((_e787 * 5f), 1f);
let _e790 = noise_f((&param_95));
param_96 = ((_e784 + 0.2f) - (0.14f * _e790));
param_97 = -0.07f;
param_98 = 0.11f;
let _e793 = slStep_f((&param_96), (&param_97), (&param_98));
phi_6392_ = mix((_e740 + ((((_e758 * 1.2f) + (_e760 * 0.05f)) * _e757) * _e774)), (((_e777 * 1.6f) + (_e779 * 0.08f)) + vec3<f32>(0.01f, 0.01f, 0.01f)), vec3((_e783 * _e793)));
}
let _e798 = phi_6392_;
let _e799 = (*through);
let _e802 = (*w_5)[1u];
param_99 = _e802;
let _e803 = slSlats_f((&param_99));
return (mix(_e798, _e799, vec3((smoothstep((_e519 - _e520), (_e522 + _e523), _e526) * (1f - _e528)))) * (1f - (0.8f * _e803)));
}
fn slInlay_f(alb: ptr<function, vec3<f32>>, along: ptr<function, f32>, y_1: ptr<function, f32>, fw: ptr<function, vec2<f32>>, there: ptr<function, f32>, map: ptr<function, f32>) -> vec3<f32> {
var param_100: f32;
var param_101: f32;
var param_102: f32;
var param_103: f32;
var param_104: f32;
var param_105: f32;
var param_106: f32;
var param_107: vec2<f32>;
var param_108: vec2<f32>;
var param_109: f32;
let _e497 = (*there);
let _e498 = (*along);
param_100 = _e498;
param_101 = 0.14f;
let _e499 = slCentre_f((&param_100), (&param_101));
let _e502 = (*y_1);
let _e507 = (*fw)[0u];
let _e510 = (*fw)[1u];
param_102 = ((((abs(_e499) * 0.5f) + abs(_e502)) - 0.026f) / ((_e507 * 0.5f) + _e510));
param_103 = 1f;
let _e513 = slCut_f((&param_102), (&param_103));
let _e514 = (_e497 * _e513);
let _e515 = (*there);
let _e516 = (*y_1);
param_104 = (abs(_e516) - 0.042f);
param_105 = 0.0055f;
let _e519 = (*fw)[1u];
param_106 = _e519;
let _e520 = slLine_f((&param_104), (&param_105), (&param_106));
let _e521 = (_e515 * _e520);
let _e522 = (*alb);
(*alb) = mix(mix(_e522, vec3<f32>(0.6f, 0.43f, 0.22f), vec3((_e514 * 0.85f))), vec3<f32>(0.85f, 0.55f, 0.2f), vec3(_e521));
let _e528 = (*map);
param_107 = vec2<f32>(clamp(_e528, 0f, 1f), 0.6f);
let _e531 = piece_f((&param_107));
let _e534 = (*map);
param_108 = vec2<f32>(clamp(_e534, 0f, 1f), 0.3f);
let _e537 = piece_f((&param_108));
let _e540 = ((_e531.xyz * 0.6f) + (_e537.xyz * 0.6f));
let _e543 = (*map);
param_109 = _e543;
let _e544 = band_f((&param_109));
let _e552 = given.uEnergy;
return (((((vec3<f32>(0.85f, 0.55f, 0.2f) * _e544) * 0.3f) + ((_e540 * _e540) * 1.1f)) * ((_e521 * 0.5f) + _e514)) * (0.3f + _e552));
}
fn slBox_f(p_4: ptr<function, vec2<f32>>, b_3: ptr<function, vec2<f32>>, r_4: ptr<function, f32>) -> f32 {
var d_1: vec2<f32>;
let _e485 = (*p_4);
let _e487 = (*b_3);
let _e489 = (*r_4);
let _e491 = ((abs(_e485) - _e487) + vec2(_e489));
d_1 = _e491;
let _e495 = d_1[0u];
let _e497 = d_1[1u];
let _e501 = (*r_4);
return ((length(max(_e491, vec2<f32>(0f, 0f))) + min(max(_e495, _e497), 0f)) - _e501);
}
fn slBell_f(d_2: ptr<function, vec2<f32>>, k: ptr<function, f32>) -> f32 {
let _e483 = (*d_2);
let _e484 = (*d_2);
let _e487 = (*k);
return exp((-(dot(_e483, _e484)) * _e487));
}
fn slWall_f(q_2: ptr<function, vec2<f32>>, fw_1: ptr<function, vec2<f32>>, n_3: ptr<function, vec3<f32>>, along_1: ptr<function, vec3<f32>>, seam: ptr<function, f32>) -> vec3<f32> {
var param_110: f32;
var param_111: f32;
var param_112: vec2<f32>;
var param_113: vec2<f32>;
var param_114: vec2<f32>;
var param_115: f32;
var param_116: f32;
var param_117: f32;
var co: vec2<f32>;
var si: vec2<f32>;
let _e497 = (*q_2)[0u];
let _e498 = (*seam);
let _e500 = floor((_e497 / _e498));
let _e501 = (*q_2)[0u];
param_110 = _e501;
let _e502 = (*seam);
param_111 = _e502;
let _e503 = slCentre_f((&param_110), (&param_111));
let _e504 = abs(_e503);
let _e507 = given.uOwn[2i];
let _e512 = (*q_2)[1u];
let _e516 = vec2<f32>(((_e504 * 5f) + (_e500 * 7.3f)), ((_e512 * 1.1f) + (3f * _e500)));
param_112 = _e516;
let _e517 = noise_f((&param_112));
param_113 = (_e516 * 2.3f);
let _e520 = noise_f((&param_113));
let _e530 = (*q_2)[1u];
param_114 = vec2<f32>((_e504 * 190f), ((_e530 * 6f) + _e500));
let _e534 = noise_f((&param_114));
let _e541 = (*fw_1)[0u];
let _e549 = (*seam);
param_115 = (_e504 - (0.5f * _e549));
param_116 = 0.002f;
let _e552 = (*fw_1)[0u];
param_117 = _e552;
let _e553 = slLine_f((&param_115), (&param_116), (&param_117));
let _e556 = ((mix(vec3<f32>(0.1f, 0.032f, 0.013f), vec3<f32>(0.36f, 0.145f, 0.052f), vec3((0.15f + (0.7f * (0.5f + (0.5f * sin(((((_e517 * 2.6f) + (0.5f * _e520)) + (_e504 * 4f)) * 9f)))))))) * (1f + ((0.7f * exp((_e541 * -130f))) * (_e534 - 0.5f)))) * (1f - (0.5f * _e553)));
if (_e507 < 0f) {
return mix(_e556, vec3<f32>(0.82f, 0.62f, 0.34f), vec3(-(_e507)));
}
let _e561 = (*q_2)[0u];
let _e562 = (*q_2)[1u];
let _e564 = (*q_2)[0u];
let _e565 = (*q_2)[1u];
let _e571 = ((fract((vec2<f32>((_e561 + _e562), (_e564 - _e565)) * vec2<f32>(5.263158f, 5.263158f))) - vec2<f32>(0.5f, 0.5f)) * 3.1415927f);
let _e572 = cos(_e571);
co = _e572;
si = (sin(_e571) * _e572.yx);
let _e576 = (*n_3);
let _e578 = (*along_1);
let _e580 = si[0u];
let _e582 = si[1u];
let _e585 = si[0u];
let _e586 = si[1u];
(*n_3) = normalize((_e576 + (((_e578 * (_e580 + _e582)) + vec3<f32>(0f, (_e585 - _e586), 0f)) * (_e507 * 0.5f))));
let _e594 = co[0u];
let _e596 = co[1u];
return mix(_e556, mix(vec3<f32>(0.03f, 0.075f, 0.055f), vec3<f32>(0.13f, 0.25f, 0.18f), vec3((_e594 * _e596))), vec3(_e507));
}
fn slBlanket_f(q_3: ptr<function, vec2<f32>>) -> f32 {
var param_118: vec2<f32>;
var param_119: f32;
var param_120: vec2<f32>;
var param_121: f32;
var param_122: vec2<f32>;
var param_123: f32;
var param_124: vec2<f32>;
var param_125: f32;
var param_126: f32;
var param_127: f32;
var param_128: f32;
var param_129: vec2<f32>;
var param_130: f32;
var param_131: vec2<f32>;
var param_132: f32;
let _e498 = (*q_3)[1u];
let _e502 = (*q_3)[0u];
let _e504 = (*q_3)[1u];
param_118 = vec2<f32>(((_e502 + 0.12f) - (0.05f * _e504)), 0f);
param_119 = 14f;
let _e508 = slBell_f((&param_118), (&param_119));
let _e511 = (*q_3);
param_120 = (_e511 - vec2<f32>(-0.2f, 1.7f));
param_121 = 40f;
let _e513 = slBell_f((&param_120), (&param_121));
let _e516 = (*q_3);
param_122 = (_e516 - vec2<f32>(0.06f, 1.75f));
param_123 = 45f;
let _e518 = slBell_f((&param_122), (&param_123));
let _e521 = (*q_3);
param_124 = (_e521 - vec2<f32>(-0.22f, 1.12f));
param_125 = 15f;
let _e523 = slBell_f((&param_124), (&param_125));
let _e525 = (*q_3)[0u];
let _e527 = (*q_3)[1u];
let _e530 = (*q_3)[1u];
let _e537 = (*q_3)[0u];
param_126 = abs((_e537 - 0.1f));
param_127 = 0.1f;
param_128 = 0.45f;
let _e540 = slStep_f((&param_126), (&param_127), (&param_128));
let _e544 = (*q_3)[1u];
let _e546 = (*q_3)[0u];
let _e548 = (*q_3)[1u];
let _e552 = (*q_3)[1u];
param_129 = vec2<f32>((((_e546 - 0.1f) + (0.3f * (_e548 - 1.1f))) + (0.02f * sin((_e552 * 11f)))), 0f);
param_130 = 260f;
let _e558 = slBell_f((&param_129), (&param_130));
let _e560 = (*q_3)[0u];
let _e562 = (*q_3)[1u];
param_131 = vec2<f32>(((_e560 + 0.33f) - (0.4f * (_e562 - 1.3f))), 0f);
param_132 = 300f;
let _e567 = slBell_f((&param_131), (&param_132));
let _e572 = (*q_3)[0u];
return ((((((-0.45f + ((0.1f * smoothstep(0.3f, 1.2f, _e498)) * _e508)) + (0.13f * _e513)) + (0.15f * _e518)) + ((0.12f * _e523) + ((0.012f * sin((((_e525 * 15f) + (_e527 * 9f)) + (2f * sin((_e530 * 5f)))))) * _e540))) - (smoothstep(0.5f, 1.1f, _e544) * ((0.03f * _e558) + (0.022f * _e567)))) - (0.8f * smoothstep(0.32f, 0.74f, _e572)));
}
fn slOver_f(x_5: ptr<function, f32>) -> f32 {
var param_133: f32;
var param_134: f32;
var param_135: f32;
let _e485 = (*x_5);
let _e487 = (*x_5);
param_133 = _e487;
param_134 = 0.85f;
param_135 = 1f;
let _e488 = slStep_f((&param_133), (&param_134), (&param_135));
return (smoothstep(0f, 0.15f, _e485) * _e488);
}
fn slRich_f(c_8: ptr<function, vec3<f32>>, k_1: ptr<function, f32>) -> vec3<f32> {
let _e483 = (*c_8);
let _e486 = (*c_8);
let _e487 = (*k_1);
return max(mix(vec3(dot(_e483, vec3<f32>(0.3f, 0.59f, 0.11f))), _e486, vec3(_e487)), vec3<f32>(0f, 0f, 0f));
}
fn slInk_f(k_2: ptr<function, i32>, lamp: ptr<function, vec3<f32>>, own: ptr<function, f32>) -> vec3<f32> {
var c_9: vec3<f32>;
var param_136: vec3<f32>;
var param_137: f32;
let _e487 = (*k_2);
let _e490 = given.uKind[_e487];
param_136 = _e490;
param_137 = 1.45f;
let _e491 = slRich_f((&param_136), (&param_137));
let _e492 = (_e491 * _e491);
c_9 = _e492;
let _e493 = (*lamp);
let _e495 = c_9[0u];
let _e497 = c_9[1u];
let _e499 = c_9[2u];
let _e505 = (*own);
return mix(_e493, (_e492 / vec3((max(_e495, max(_e497, _e499)) + 0.08f))), vec3(_e505));
}
fn slSet_f() {
var param_138: i32;
var param_139: vec3<f32>;
var param_140: f32;
var param_141: i32;
var param_142: vec3<f32>;
var param_143: f32;
var param_144: f32;
var param_145: f32;
var param_146: i32;
var param_147: vec3<f32>;
var param_148: f32;
var param_149: f32;
var param_150: i32;
var param_151: vec3<f32>;
var param_152: f32;
var k_3: vec3<f32>;
var phi_6328_: f32;
let _e498 = given.uVar;
let _e499 = (_e498 < 0.5f);
if _e499 {
let _e502 = given.uOwn[7i];
let _e505 = (0.55f * max(-(_e502), 0f));
phi_6328_ = (-0.45f - _e505);
} else {
let _e510 = given.uOwn[0i];
phi_6328_ = (-0.55f - (0.22f * max(_e510, 0f)));
}
let _e515 = phi_6328_;
slLeft = _e515;
let _e517 = given.uTime;
let _e519 = given.uTravel;
slClock = (0.5f * (_e517 + _e519));
let _e524 = given.uOwn[1i];
slDawn = max(_e524, 0f);
slMoon = max(-(_e524), 0f);
let _e530 = given.uOwn[4i];
slSnow = max(_e530, 0f);
slMist = max(-(_e530), 0f);
let _e536 = given.uOwn[5i];
slSlat = max(-(_e536), 0f);
let _e539 = max(_e536, 0f);
let _e541 = given.uEnergy;
let _e543 = (0.6f + (0.9f * _e541));
let _e546 = given.uOwn[0i];
slHem = mix(0.15f, select(-0.15f, 0.72f, (_e546 > 0f)), abs(_e546));
let _e551 = slHem;
let _e552 = slHem;
let _e554 = slSlat;
slHem = mix(_e551, max(_e552, 0.7f), _e554);
let _e557 = given.uSpace;
let _e561 = given.uTone;
let _e564 = slSnow;
let _e567 = slMist;
slSoft = (((0.6f + (0.8f * _e557)) * mix(1.5f, 0.5f, _e561)) * ((1f + (0.8f * _e564)) + (0.9f * _e567)));
let _e571 = slSnow;
let _e573 = slMist;
let _e578 = given.uOwn[6i];
let _e579 = abs(_e578);
let _e582 = given.uOwn[7i];
let _e584 = max(-(_e582), 0f);
slRain = (((1f - _e571) * (1f - _e573)) * (1f - (0.92f * max(_e579, _e584))));
let _e589 = slClock;
let _e592 = fract(((_e589 * 0.05882353f) + 0.12f));
let _e593 = slClock;
let _e596 = fract(((_e593 * 0.07692308f) + 0.55f));
let _e599 = fract(((_e517 * 0.016666668f) + 0.1f));
let _e605 = given.uHits;
let _e608 = ((0.5f + (0.12f * sin((_e517 * 0.05f)))) + (0.12f * (1f - _e605)));
let _e612 = (_e592 + (0.06f * sin((6.2831855f * _e592))));
let _e613 = slMoon;
let _e616 = slDawn;
let _e619 = slDawn;
param_138 = 0i;
param_139 = mix(mix(vec3<f32>(0.42f, 0.58f, 0.95f), vec3<f32>(0.75f, 0.85f, 1f), vec3(_e613)), vec3<f32>(1f, 0.5f, 0.36f), vec3(_e616));
param_140 = (0.35f * (1f - _e619));
let _e622 = slInk_f((&param_138), (&param_139), (&param_140));
let _e624 = given.uDrone;
let _e628 = slMoon;
let _e631 = slDawn;
slLight[0i] = (_e622 * (((0.42f + ((1.3f * _e624) * _e543)) + (1.6f * _e628)) + (2.2f * _e631)));
param_141 = 1i;
param_142 = vec3<f32>(1f, 0.6f, 0.26f);
param_143 = 0.6f;
let _e636 = slInk_f((&param_141), (&param_142), (&param_143));
let _e638 = given.uPad;
param_144 = _e612;
let _e641 = slOver_f((&param_144));
slLight[1i] = (((((_e636 * _e638) * _e543) * _e641) * 3.4f) + ((vec3<f32>(1f, 0.6f, 0.26f) * _e539) * (1.8f + _e638)));
param_145 = _e599;
let _e649 = slOver_f((&param_145));
let _e652 = given.uLevel;
slLight[2i] = ((vec3<f32>(0.4875f, 0.468f, 0.39f) * _e649) * (1f - (0.6f * _e652)));
param_146 = 3i;
param_147 = vec3<f32>(1f, 0.8f, 0.5f);
param_148 = 0.6f;
let _e657 = slInk_f((&param_146), (&param_147), (&param_148));
let _e659 = given.uPhrase;
param_149 = _e596;
let _e662 = slOver_f((&param_149));
slLight[3i] = ((((_e657 * _e659) * _e543) * _e662) * 3.4f);
param_150 = 4i;
param_151 = vec3<f32>(1f, 0.75f, 0.5f);
param_152 = 0.55f;
let _e666 = slInk_f((&param_150), (&param_151), (&param_152));
slLight[4i] = (((_e666 * _e605) * _e543) * 2.8f);
let _e671 = mix(_e612, 0.5f, _e539);
let _e673 = given.uLoop;
let _e676 = (0.1f * cos((6.2831855f * _e673)));
if _e499 {
let _e678 = slMoon;
let _e680 = slMoon;
let _e683 = slDawn;
slAt[0i] = vec3<f32>((1.35f + _e676), mix(-0.05f, 0.1f, _e678), ((1f - (0.3f * _e680)) + _e683));
slAt[1i] = vec3<f32>((4.2f * exp((-2.5f * _e671))), 0.1f, 0.9f);
slAt[2i] = vec3<f32>((3f * exp((-2f * _e599))), -0.4f, 1.3f);
slAt[3i] = vec3<f32>((4.2f * exp((-2.5f * _e596))), -0.22f, 0.8f);
slAt[4i] = vec3<f32>((3.6f * exp((-2.5f * _e608))), -0.36f, 1f);
} else {
let _e708 = slDawn;
slAt[0i] = vec3<f32>(1f, ((1.25f + _e676) - (0.6f * _e708)), 0.35f);
slAt[1i] = vec3<f32>(3f, 3.5f, mix(12f, -3f, _e671));
slAt[2i] = vec3<f32>(5f, 0.2f, mix(14f, -2f, _e599));
slAt[3i] = vec3<f32>(2.6f, 1.5f, mix(11f, -3f, _e596));
slAt[4i] = vec3<f32>(2.6f, 2.4f, mix(7f, 1.5f, _e608));
}
let _e725 = slLight[0i];
let _e727 = slLight[1i];
let _e729 = slLight[2i];
let _e732 = slLight[3i];
let _e734 = slLight[4i];
slAll = (((((_e725 * 0.4f) + _e727) + (_e729 * 0.5f)) + _e732) + (_e734 * 0.5f));
let _e737 = slMoon;
let _e738 = slSnow;
let _e743 = slLight[0i];
slLow = (mix(vec3<f32>(0.02f, 0.034f, 0.058f), vec3<f32>(0.1f, 0.14f, 0.2f), vec3(max(_e737, (0.6f * _e738)))) + (_e743 * 0.02f));
let _e746 = slLow;
let _e747 = slDawn;
slLow = mix(_e746, vec3<f32>(0.8f, 0.34f, 0.2f), vec3(_e747));
let _e750 = slMoon;
let _e753 = slDawn;
slSky = mix(mix(vec3<f32>(0.006f, 0.01f, 0.024f), vec3<f32>(0.02f, 0.04f, 0.085f), vec3(_e750)), vec3<f32>(0.24f, 0.21f, 0.3f), vec3(_e753));
let _e757 = given.uLow;
let _e761 = given.uMic;
let _e763 = ((0.85f + (0.3f * _e757)) + (0.7f * _e761));
let _e765 = slDawn;
slBlue = ((vec3<f32>(0.06f, 0.19f, 0.75f) * _e763) * (1f - (0.6f * _e765)));
if (_e579 > 0f) {
let _e772 = given.uKind[2i];
let _e773 = (_e772 * _e772);
k_3 = _e773;
let _e774 = slBlue;
let _e776 = k_3[0u];
let _e778 = k_3[1u];
let _e780 = k_3[2u];
slBlue = mix(_e774, (((_e773 / vec3((max(_e776, max(_e778, _e780)) + 0.05f))) * 0.75f) * _e763), vec3((_e579 * 0.85f)));
}
let _e794 = slHem;
slHem = (_e794 + ((_e584 * 0.4f) * max(_e546, 0f)));
slAmber = (vec3<f32>(1f, 0.45f, 0.12f) * ((0.9f + (0.35f * _e757)) + (0.4f * _e761)));
return;
}
fn render_f(p_5: ptr<function, vec2<f32>>) -> vec3<f32> {
var ro_1: vec3<f32>;
var eye: vec2<f32>;
var rd_4: vec3<f32>;
var safe: vec2<f32>;
var P_1: vec3<f32>;
var param_153: vec2<f32>;
var P_2: vec3<f32>;
var param_154: f32;
var param_155: f32;
var q_4: vec2<f32>;
var fw_2: vec2<f32>;
var param_156: vec2<f32>;
var param_157: vec2<f32>;
var param_158: vec3<f32>;
var param_159: vec3<f32>;
var param_160: f32;
var param_161: vec2<f32>;
var param_162: f32;
var param_163: vec2<f32>;
var param_164: vec2<f32>;
var param_165: f32;
var param_166: vec2<f32>;
var param_167: vec2<f32>;
var param_168: f32;
var param_169: f32;
var param_170: f32;
var param_171: f32;
var param_172: f32;
var param_173: f32;
var param_174: f32;
var param_175: f32;
var param_176: f32;
var param_177: f32;
var param_178: f32;
var param_179: f32;
var param_180: f32;
var param_181: f32;
var param_182: f32;
var param_183: vec3<f32>;
var param_184: f32;
var param_185: f32;
var param_186: vec2<f32>;
var param_187: f32;
var param_188: f32;
var param_189: vec2<f32>;
var param_190: vec2<f32>;
var param_191: f32;
var param_192: vec2<f32>;
var param_193: vec2<f32>;
var param_194: f32;
var param_195: f32;
var param_196: f32;
var param_197: f32;
var param_198: f32;
var param_199: f32;
var param_200: f32;
var param_201: f32;
var param_202: f32;
var param_203: f32;
var param_204: f32;
var param_205: f32;
var param_206: f32;
var param_207: f32;
var param_208: f32;
var param_209: f32;
var param_210: f32;
var param_211: f32;
var param_212: f32;
var param_213: vec2<f32>;
var param_214: f32;
var param_215: vec3<f32>;
var param_216: vec2<f32>;
var param_217: f32;
var param_218: f32;
var param_219: f32;
var param_220: vec3<f32>;
var param_221: f32;
var param_222: f32;
var param_223: f32;
var param_224: f32;
var param_225: f32;
var param_226: f32;
var param_227: f32;
var param_228: f32;
var param_229: f32;
var param_230: f32;
var param_231: f32;
var param_232: f32;
var param_233: f32;
var param_234: f32;
var param_235: f32;
var param_236: f32;
var param_237: vec2<f32>;
var param_238: vec2<f32>;
var param_239: f32;
var param_240: vec3<f32>;
var param_241: vec2<f32>;
var param_242: f32;
var param_243: f32;
var param_244: f32;
var param_245: vec3<f32>;
var param_246: f32;
var param_247: f32;
var param_248: f32;
var q_5: vec2<f32>;
var param_249: vec2<f32>;
var param_250: vec2<f32>;
var param_251: vec2<f32>;
var param_252: vec2<f32>;
var param_253: f32;
var param_254: f32;
var param_255: f32;
var param_256: f32;
var param_257: f32;
var param_258: f32;
var param_259: vec2<f32>;
var param_260: f32;
var param_261: f32;
var param_262: f32;
var param_263: f32;
var param_264: f32;
var param_265: f32;
var param_266: f32;
var param_267: f32;
var param_268: vec2<f32>;
var param_269: f32;
var param_270: f32;
var param_271: f32;
var param_272: f32;
var param_273: f32;
var param_274: f32;
var param_275: f32;
var param_276: f32;
var param_277: f32;
var param_278: vec3<f32>;
var param_279: vec2<f32>;
var param_280: f32;
var param_281: f32;
var param_282: f32;
var param_283: vec3<f32>;
var w_6: vec2<f32>;
var param_284: vec2<f32>;
var param_285: vec2<f32>;
var param_286: f32;
var param_287: f32;
var param_288: f32;
var param_289: f32;
var param_290: vec2<f32>;
var param_291: vec2<f32>;
var param_292: f32;
var param_293: f32;
var param_294: f32;
var param_295: vec2<f32>;
var param_296: vec2<f32>;
var param_297: vec3<f32>;
var param_298: vec3<f32>;
var param_299: f32;
var param_300: vec3<f32>;
var param_301: vec3<f32>;
var param_302: f32;
var param_303: f32;
var l: vec3<f32>;
var param_304: vec3<f32>;
var param_305: vec3<f32>;
var param_306: vec3<f32>;
var param_307: vec3<f32>;
var param_308: vec3<f32>;
var param_309: vec3<f32>;
var param_310: vec3<f32>;
var param_311: vec3<f32>;
var param_312: vec3<f32>;
var param_313: vec3<f32>;
var param_314: vec3<f32>;
var param_315: f32;
var param_316: f32;
var param_317: vec3<f32>;
var param_318: vec3<f32>;
var param_319: vec3<f32>;
var param_320: vec3<f32>;
var param_321: vec3<f32>;
var param_322: f32;
var param_323: f32;
var param_324: vec3<f32>;
var param_325: vec3<f32>;
var Q: vec3<f32>;
var param_326: f32;
var param_327: f32;
var param_328: f32;
var param_329: vec3<f32>;
var q_6: vec3<f32>;
var param_330: vec3<f32>;
var param_331: vec3<f32>;
var param_332: vec3<f32>;
var param_333: f32;
var param_334: f32;
var param_335: f32;
var param_336: f32;
var param_337: f32;
var param_338: f32;
var param_339: f32;
var param_340: f32;
var param_341: f32;
var param_342: f32;
var param_343: f32;
var param_344: f32;
var param_345: f32;
var param_346: f32;
var param_347: f32;
var param_348: f32;
var param_349: f32;
var param_350: f32;
var param_351: f32;
var param_352: vec2<f32>;
var param_353: f32;
var param_354: vec3<f32>;
var param_355: vec3<f32>;
var param_356: vec3<f32>;
var param_357: f32;
var param_358: f32;
var param_359: f32;
var param_360: f32;
var param_361: f32;
var param_362: f32;
var param_363: f32;
var param_364: f32;
var param_365: f32;
var param_366: f32;
var param_367: f32;
var param_368: f32;
var param_369: f32;
var param_370: f32;
var param_371: f32;
var param_372: f32;
var param_373: f32;
var param_374: f32;
var param_375: f32;
var param_376: f32;
var k_4: vec2<f32>;
var param_377: vec2<f32>;
var param_378: f32;
var c_10: vec2<f32>;
var param_379: f32;
var param_380: f32;
var param_381: f32;
var param_382: f32;
var param_383: f32;
var param_384: f32;
var param_385: f32;
var param_386: f32;
var param_387: f32;
var param_388: f32;
var param_389: f32;
var param_390: f32;
var param_391: f32;
var param_392: f32;
var param_393: f32;
var param_394: f32;
var param_395: f32;
var param_396: f32;
var param_397: vec3<f32>;
var phi_6398_: vec2<f32>;
var phi_6399_: vec3<f32>;
var phi_6429_: i32;
var phi_6408_: f32;
var phi_6404_: f32;
var phi_6405_: f32;
var phi_6426_: i32;
var phi_6409_: f32;
var phi_3368_: bool;
var phi_6424_: i32;
var phi_6411_: f32;
var phi_6414_: f32;
var phi_6413_: i32;
var phi_6416_: f32;
var phi_6415_: f32;
var phi_6430_: i32;
var phi_6419_: f32;
var phi_6423_: i32;
var phi_6418_: f32;
var phi_6435_: i32;
var phi_6400_: f32;
var phi_6434_: i32;
var phi_6401_: f32;
var phi_3534_: bool;
var phi_6432_: i32;
var phi_6421_: f32;
var phi_6422_: i32;
var phi_6417_: f32;
var phi_6436_: vec3<f32>;
var phi_6437_: f32;
var phi_6438_: vec2<f32>;
var phi_6486_: f32;
var phi_6487_: f32;
var phi_6579_: f32;
var phi_6534_: vec3<f32>;
var phi_6501_: vec3<f32>;
var phi_6497_: f32;
var phi_6490_: vec3<f32>;
var phi_6494_: f32;
var phi_6498_: f32;
var phi_6444_: f32;
var phi_6445_: f32;
var phi_6452_: vec3<f32>;
var phi_6448_: i32;
var phi_6451_: vec3<f32>;
var phi_6449_: f32;
var phi_6454_: vec3<f32>;
var phi_4131_: bool;
var phi_6462_: vec3<f32>;
var phi_6485_: f32;
var phi_6608_: f32;
var phi_6592_: vec3<f32>;
var phi_6576_: f32;
var phi_6560_: vec3<f32>;
var phi_6531_: vec3<f32>;
var phi_6595_: vec3<f32>;
var phi_6563_: vec3<f32>;
var phi_6599_: vec3<f32>;
var phi_6567_: vec3<f32>;
var phi_6600_: vec3<f32>;
var phi_6568_: vec3<f32>;
var phi_6544_: vec3<f32>;
var phi_6598_: vec3<f32>;
var phi_6583_: f32;
var phi_6566_: vec3<f32>;
var phi_6542_: vec3<f32>;
var phi_6618_: f32;
var phi_6597_: vec3<f32>;
var phi_6582_: f32;
var phi_6565_: vec3<f32>;
var phi_6541_: vec3<f32>;
var phi_6617_: f32;
var phi_6596_: vec3<f32>;
var phi_6581_: f32;
var phi_6564_: vec3<f32>;
var phi_6540_: vec3<f32>;
var phi_6615_: f32;
var phi_6594_: vec3<f32>;
var phi_6580_: f32;
var phi_6562_: vec3<f32>;
var phi_6538_: vec3<f32>;
var phi_6607_: f32;
var phi_6591_: vec3<f32>;
var phi_6575_: f32;
var phi_6559_: vec3<f32>;
var phi_6530_: vec3<f32>;
var phi_4820_: bool;
var phi_6573_: f32;
var phi_6557_: vec3<f32>;
var phi_6528_: vec3<f32>;
var phi_6545_: vec3<f32>;
var phi_6551_: f32;
var phi_6569_: vec3<f32>;
var phi_6622_: vec3<f32>;
var phi_6624_: vec3<f32>;
var phi_6679_: vec3<f32>;
var phi_6680_: vec3<f32>;
var phi_5293_: bool;
var phi_6676_: vec3<f32>;
var phi_5396_: bool;
var phi_5403_: bool;
var phi_5410_: bool;
var phi_6677_: vec3<f32>;
var local_15: f32;
var local_16: f32;
var local_17: vec3<f32>;
var local_18: vec3<f32>;
slSet_f();
let _e743 = given.uVar;
let _e744 = (_e743 < 0.5f);
let _e747 = given.uOwn[3i];
let _e748 = max(_e747, 0f);
let _e750 = max(-(_e747), 0f);
let _e751 = select(0.95f, 1.12f, _e744);
let _e753 = given.uTime;
ro_1 = (vec3<f32>(sin((_e753 * 0.31f)), sin((_e753 * 0.43f)), 0f) * 0.004f);
if _e744 {
phi_6398_ = (vec2<f32>(0.28f, -0.03f) - (vec2<f32>(0.2f, 0.1f) * _e750));
} else {
phi_6398_ = vec2<f32>((-0.13f - (0.36f * _e748)), (0.05f + (0.03f * _e750)));
}
let _e768 = phi_6398_;
let _e773 = given.uOwn[7i];
let _e774 = max(_e773, 0f);
eye = mix(_e768, select(vec2<f32>(-1f, 0.06f), vec2<f32>(-0.05f, -0.06f), vec2(_e744)), vec2(_e774));
if _e744 {
let _e781 = eye[0u];
eye[0u] = (_e781 - (0.12f * max(-(_e773), 0f)));
}
let _e783 = vec3(_e744);
let _e787 = max(-(_e773), 0f);
let _e791 = ro_1;
ro_1 = (_e791 + ((select(vec3<f32>(-0.16f, 0f, 0.35f), vec3<f32>(0.3f, 0.16f, 1.3f), _e783) * _e774) + (select(vec3<f32>(0f, 0f, 0f), vec3<f32>(0.1f, 0.1f, -0.25f), _e783) * _e787)));
if _e744 {
phi_6399_ = ((vec3<f32>(0.1f, -0.06f, 0.6f) * _e750) + (vec3<f32>(0.12f, 0.16f, -0.7f) * _e748));
} else {
phi_6399_ = -(vec3<f32>((0.2f * _e748), (0.62f * _e750), (0.3f * _e748)));
}
let _e802 = phi_6399_;
let _e803 = ro_1;
ro_1 = (_e803 + _e802);
let _e805 = (*p_5);
let _e806 = eye;
let _e807 = (_e805 - _e806);
let _e811 = normalize(vec3<f32>(_e807.x, _e807.y, _e751));
rd_4 = _e811;
let _e814 = given.uRes[1u];
slPx = (1f / (_e814 * _e751));
let _e817 = _e811.xy;
let _e823 = (((step(vec2<f32>(0f, 0f), _e817) * 2f) - vec2<f32>(1f, 1f)) * max(abs(_e817), vec2<f32>(0.00001f, 0.00001f)));
safe = _e823;
let _e825 = ro_1[1u];
let _e828 = safe[1u];
let _e829 = ((-1f - _e825) / _e828);
let _e830 = dot(_e823, _e823);
if _e744 {
let _e832 = ro_1[2u];
let _e835 = rd_4[2u];
let _e836 = ((2.2f - _e832) / _e835);
let _e838 = ro_1[0u];
let _e841 = safe[0u];
let _e842 = ((-0.65f - _e838) / _e841);
let _e844 = rd_4[0u];
phi_6429_ = 1i;
phi_6408_ = _e836;
if ((_e844 < 0f) && (_e842 < _e836)) {
phi_6429_ = 0i;
phi_6408_ = _e842;
}
let _e849 = phi_6429_;
let _e851 = phi_6408_;
let _e852 = rd_4[0u];
if (_e852 > 0f) {
let _e854 = ro_1[0u];
let _e856 = safe[0u];
phi_6404_ = ((1.3f - _e854) / _e856);
} else {
phi_6404_ = 9f;
}
let _e859 = phi_6404_;
let _e861 = rd_4[1u];
if (_e861 < 0f) {
phi_6405_ = (1.3f * _e829);
} else {
phi_6405_ = 9f;
}
let _e865 = phi_6405_;
let _e866 = min(_e859, _e865);
phi_6426_ = _e849;
phi_6409_ = _e851;
if (_e866 < _e851) {
phi_6426_ = 2i;
phi_6409_ = _e866;
}
let _e869 = phi_6426_;
let _e871 = phi_6409_;
let _e874 = ro_1[1u];
let _e876 = safe[1u];
let _e877 = (((0.57f + (0.55f * _e787)) - _e874) / _e876);
let _e878 = rd_4[1u];
let _e881 = ((_e878 > 0f) && (_e877 < _e871));
phi_3368_ = _e881;
if _e881 {
let _e882 = ro_1[0u];
let _e883 = rd_4[0u];
phi_3368_ = ((_e882 + (_e883 * _e877)) < (0.32f + (3f * _e787)));
}
let _e890 = phi_3368_;
phi_6424_ = _e869;
phi_6411_ = _e871;
if _e890 {
phi_6424_ = 3i;
phi_6411_ = _e877;
}
let _e892 = phi_6424_;
let _e894 = phi_6411_;
let _e895 = rd_4[1u];
phi_6423_ = _e892;
phi_6418_ = _e894;
if (_e895 < -0.03f) {
let _e897 = ro_1[1u];
let _e899 = safe[1u];
let _e901 = max(((-0.1f - _e897) / _e899), 0.1f);
let _e905 = min(min(_e894, (2.8f + _e748)), (0.72f * _e829));
phi_6414_ = _e901;
phi_6413_ = 0i;
phi_6416_ = 0.1f;
phi_6415_ = _e901;
loop {
let _e907 = phi_6414_;
let _e909 = phi_6413_;
let _e911 = phi_6416_;
let _e913 = phi_6415_;
phi_6430_ = _e892;
phi_6419_ = _e894;
if (_e909 < 32i) {
let _e915 = ro_1;
let _e917 = (_e915 + (_e811 * _e907));
P_1 = _e917;
let _e919 = P_1[1u];
param_153 = _e917.xz;
let _e921 = slBlanket_f((&param_153));
let _e922 = (_e919 - _e921);
local_16 = _e922;
if (_e922 < 0f) {
phi_6430_ = 4i;
phi_6419_ = mix(_e913, _e907, (_e911 / max((_e911 - _e922), 0.0001f)));
break;
}
if (_e907 >= _e905) {
phi_6430_ = _e892;
phi_6419_ = _e894;
break;
}
local_15 = min((_e907 + max((0.6f * _e922), (0.03f + (0.013f * _e907)))), _e905);
continue;
} else {
break;
}
continuing {
let _e2287 = local_15;
phi_6414_ = _e2287;
phi_6413_ = (_e909 + 1i);
let _e2291 = local_16;
phi_6416_ = _e2291;
phi_6415_ = _e907;
}
}
let _e937 = phi_6430_;
let _e939 = phi_6419_;
phi_6423_ = _e937;
phi_6418_ = _e939;
}
let _e941 = phi_6423_;
let _e943 = phi_6418_;
phi_6422_ = _e941;
phi_6417_ = _e943;
} else {
let _e945 = ro_1[2u];
let _e948 = rd_4[2u];
let _e949 = ((8.5f - _e945) / _e948);
let _e951 = rd_4[0u];
let _e955 = ro_1[0u];
let _e958 = safe[0u];
let _e959 = ((select(-0.42f, 0.66f, (_e951 > 0f)) - _e955) / _e958);
phi_6435_ = 7i;
phi_6400_ = _e949;
if (_e959 < _e949) {
let _e961 = rd_4[0u];
phi_6435_ = select(0i, 1i, (_e961 > 0f));
phi_6400_ = _e959;
}
let _e965 = phi_6435_;
let _e967 = phi_6400_;
let _e969 = rd_4[1u];
phi_6434_ = _e965;
phi_6401_ = _e967;
if ((_e969 < 0f) && (_e829 < _e967)) {
phi_6434_ = 5i;
phi_6401_ = _e829;
}
let _e974 = phi_6434_;
let _e976 = phi_6401_;
let _e977 = ro_1;
let _e979 = (_e977.xy - vec2<f32>(0.12f, 0.1f));
let _e980 = dot(_e979, _e817);
let _e990 = ((-(_e980) + sqrt(max(((_e980 * _e980) - (_e830 * (dot(_e979, _e979) - 0.561f))), 0f))) / _e830);
let _e991 = rd_4[1u];
let _e992 = (_e991 > 0f);
phi_3534_ = _e992;
if _e992 {
let _e993 = ro_1[1u];
let _e994 = rd_4[1u];
phi_3534_ = ((_e993 + (_e994 * _e976)) > 0.62f);
}
let _e999 = phi_3534_;
phi_6432_ = _e974;
phi_6421_ = _e976;
if (_e999 && (_e990 < _e976)) {
phi_6432_ = 6i;
phi_6421_ = _e990;
}
let _e1003 = phi_6432_;
let _e1005 = phi_6421_;
phi_6422_ = _e1003;
phi_6417_ = _e1005;
}
let _e1007 = phi_6422_;
let _e1009 = phi_6417_;
let _e1010 = ro_1;
let _e1012 = (_e1010 + (_e811 * _e1009));
P_2 = _e1012;
let _e1014 = rd_4[1u];
let _e1017 = vec3<f32>(0f, sign(-(_e1014)), 0f);
let _e1018 = slPx;
let _e1019 = (_e1009 * _e1018);
if (_e1007 < 2i) {
let _e1021 = (_e1007 == 1i);
let _e1022 = (_e744 && _e1021);
if _e1022 {
phi_6436_ = vec3<f32>(-0f, -0f, -1f);
} else {
phi_6436_ = vec3<f32>(select(1f, -1f, _e1021), 0f, 0f);
}
let _e1026 = phi_6436_;
if _e744 {
let _e1028 = P_2[0u];
phi_6437_ = (_e1028 - 0.45f);
} else {
let _e1031 = P_2[2u];
param_154 = _e1031;
param_155 = 1.7f;
let _e1032 = slCentre_f((&param_154), (&param_155));
phi_6437_ = _e1032;
}
let _e1034 = phi_6437_;
if _e1022 {
phi_6438_ = (_e1012.xy + vec2<f32>(0.2f, 0.2f));
} else {
phi_6438_ = _e1012.zy;
}
let _e1039 = phi_6438_;
q_4 = _e1039;
let _e1044 = vec2<f32>((_e1019 / max(abs(dot(_e1026, _e811)), 0.05f)), _e1019);
fw_2 = _e1044;
let _e1046 = fw_2[0u];
let _e1047 = (_e1046 * 0.5f);
param_156 = _e1039;
param_157 = _e1044;
param_158 = _e1026;
param_159 = select(vec3<f32>(0f, 0f, 1f), vec3<f32>(1f, 0f, 0f), vec3(_e1022));
param_160 = 0.425f;
let _e1050 = slWall_f((&param_156), (&param_157), (&param_158), (&param_159), (&param_160));
let _e1051 = param_158;
if (_e1007 == 0i) {
if _e744 {
let _e1054 = q_4[0u];
let _e1059 = q_4[1u];
let _e1064 = q_4[1u];
param_161 = (_e1039 - vec2<f32>(1.08f, -0.1f));
param_162 = 90f;
let _e1069 = slBell_f((&param_161), (&param_162));
let _e1072 = q_4[0u];
phi_6579_ = (((mix(0.45f, 1f, smoothstep(0f, 0.12f, (2.2f - _e1054))) * mix(0.35f, 1f, smoothstep(0f, 0.25f, (0.57f - _e1059)))) * mix(0.4f, 1f, smoothstep(-0.5f, -0.25f, _e1064))) * ((1f - (0.4f * _e1069)) * mix(0.4f, 1f, smoothstep(0.35f, 1.1f, _e1072))));
phi_6534_ = _e1051;
phi_6501_ = vec3<f32>(0f, 0f, 0f);
phi_6497_ = 1f;
phi_6490_ = _e1050;
} else {
let _e1077 = abs(_e1034);
let _e1079 = P_2[1u];
param_163 = vec2<f32>(_e1034, (_e1079 + 0.55f));
param_164 = vec2<f32>(0.25f, 0.26f);
param_165 = 0.03f;
let _e1082 = slBox_f((&param_163), (&param_164), (&param_165));
let _e1083 = P_2[1u];
param_166 = vec2<f32>(_e1034, (_e1083 - 0.2f));
param_167 = vec2<f32>(0.25f, 0.33f);
param_168 = 0.06f;
let _e1086 = slBox_f((&param_166), (&param_167), (&param_168));
param_169 = _e1086;
param_170 = _e1047;
let _e1087 = slCut_f((&param_169), (&param_170));
let _e1089 = P_2[2u];
let _e1091 = floor((_e1089 * 0.58823526f));
param_171 = (_e1077 - 0.37f);
param_172 = 0.008f;
param_173 = _e1047;
let _e1093 = slLine_f((&param_171), (&param_172), (&param_173));
param_174 = _e1082;
param_175 = 0.012f;
param_176 = _e1047;
let _e1096 = slLine_f((&param_174), (&param_175), (&param_176));
param_177 = (_e1086 - 0.012f);
param_178 = 0.008f;
param_179 = _e1047;
let _e1102 = slLine_f((&param_177), (&param_178), (&param_179));
let _e1105 = P_2[1u];
param_180 = length(vec2<f32>(((_e1034 - 0.31f) * 1.4f), (_e1105 + 0.14f)));
param_181 = 0.035f;
param_182 = _e1047;
let _e1109 = slLine_f((&param_180), (&param_181), (&param_182));
let _e1122 = vec3(_e1087);
if (_e1091 == 1f) {
let _e1129 = given.uCue;
phi_6486_ = _e1129;
} else {
phi_6486_ = 0f;
}
let _e1131 = phi_6486_;
if (_e1091 == 2f) {
let _e1134 = given.uMic;
phi_6487_ = (_e1134 * 0.6f);
} else {
phi_6487_ = 0f;
}
let _e1137 = phi_6487_;
let _e1143 = P_2[1u];
phi_6579_ = mix(0.35f, 1f, smoothstep(-1f, -0.7f, _e1143));
phi_6534_ = normalize(mix(_e1051, _e1026, _e1122));
phi_6501_ = ((vec3<f32>(1f, 0.6f, 0.26f) * _e1087) * (_e1131 + _e1137));
phi_6497_ = smoothstep((0.45f - _e1047), (0.45f + _e1047), _e1077);
phi_6490_ = mix(mix((_e1050 * ((1f - (0.6f * _e1093)) * (1f - (0.5f * _e1096)))), vec3<f32>(0.68f, 0.44f, 0.16f), vec3(max(_e1102, _e1109))), (vec3<f32>(0.1f, 0.12f, 0.15f) * (1f + ((0.5f * sin((_e1034 * 230f))) * exp((_e1046 * -80f))))), _e1122);
}
let _e1147 = phi_6579_;
let _e1149 = phi_6534_;
let _e1151 = phi_6501_;
let _e1153 = phi_6497_;
let _e1155 = phi_6490_;
if _e744 {
let _e1157 = q_4[1u];
phi_6494_ = (_e1157 - 0.13f);
} else {
let _e1160 = q_4[1u];
phi_6494_ = (_e1160 + 0.16f);
}
let _e1163 = phi_6494_;
if _e744 {
let _e1165 = q_4[0u];
phi_6498_ = (1f - (_e1165 * 0.45454544f));
} else {
let _e1169 = q_4[0u];
phi_6498_ = (_e1169 * 0.125f);
}
let _e1172 = phi_6498_;
param_183 = _e1155;
let _e1174 = q_4[0u];
param_184 = _e1174;
param_185 = _e1163;
param_186 = _e1044;
param_187 = _e1153;
param_188 = _e1172;
let _e1175 = slInlay_f((&param_183), (&param_184), (&param_185), (&param_186), (&param_187), (&param_188));
let _e1176 = param_183;
phi_6608_ = 0.5f;
phi_6592_ = (_e1151 + _e1175);
phi_6576_ = _e1147;
phi_6560_ = _e1176;
phi_6531_ = _e1149;
} else {
if _e744 {
let _e1179 = P_2[1u];
let _e1181 = (0.18f * _e787);
param_189 = vec2<f32>(_e1034, ((_e1179 - 0.28f) - _e1181));
param_190 = vec2<f32>((0.45f + (0.55f * _e787)), (0.5f + _e1181));
param_191 = 0.03f;
let _e1188 = slBox_f((&param_189), (&param_190), (&param_191));
phi_6444_ = _e1188;
} else {
let _e1190 = P_2[1u];
let _e1193 = slLeft;
param_192 = vec2<f32>(_e1034, (_e1190 - 0.165f));
param_193 = vec2<f32>(-(_e1193), 0.385f);
param_194 = 0.04f;
let _e1196 = slBox_f((&param_192), (&param_193), (&param_194));
phi_6444_ = _e1196;
}
let _e1198 = phi_6444_;
param_195 = _e1198;
param_196 = _e1047;
let _e1199 = slCut_f((&param_195), (&param_196));
let _e1201 = P_2[2u];
param_197 = _e1201;
let _e1202 = slHemOf_f((&param_197));
if _e744 {
let _e1204 = (0.55f * _e787);
param_198 = abs(_e1034);
param_199 = (_e1204 + 0.5f);
param_200 = (_e1204 + 0.76f);
param_201 = 0.004f;
let _e1208 = slIn_f((&param_198), (&param_199), (&param_200), (&param_201));
let _e1210 = P_2[1u];
phi_6445_ = (_e1208 * step(-0.75f, _e1210));
} else {
let _e1214 = slLeft;
let _e1218 = slLeft;
param_202 = abs(_e1034);
param_203 = (0.47f - (0.6f * (0.55f + _e1214)));
param_204 = (0.64f - (0.6f * (0.55f + _e1218)));
param_205 = (0.01f + _e1047);
let _e1223 = slIn_f((&param_202), (&param_203), (&param_204), (&param_205));
let _e1225 = P_2[1u];
param_206 = _e1225;
param_207 = -0.24f;
param_208 = 0.58f;
param_209 = _e1019;
let _e1226 = slIn_f((&param_206), (&param_207), (&param_208), (&param_209));
let _e1228 = slLeft;
phi_6445_ = ((_e1223 * _e1226) * smoothstep(-0.75f, -0.57f, _e1228));
}
let _e1232 = phi_6445_;
param_210 = (_e1198 - 0.012f);
param_211 = 0.008f;
param_212 = _e1047;
let _e1239 = slLine_f((&param_210), (&param_211), (&param_212));
let _e1242 = slLow;
let _e1244 = slAll;
let _e1247 = ((_e1242 * 0.3f) + (_e1244 * select(0.07f, 0f, _e744)));
phi_6451_ = _e1247;
if _e744 {
phi_6452_ = _e1247;
phi_6448_ = 0i;
loop {
let _e1249 = phi_6452_;
let _e1251 = phi_6448_;
local_18 = _e1249;
if (_e1251 < 5i) {
let _e1254 = slLight[_e1251];
let _e1259 = slAt[_e1251][0u];
let _e1265 = P_2[1u];
let _e1269 = slAt[_e1251][1u];
param_213 = vec2<f32>(((_e1034 + 0.15f) - (0.5f * log(max(_e1259, 0.05f)))), ((_e1265 - 0.15f) - _e1269));
param_214 = 7f;
let _e1272 = slBell_f((&param_213), (&param_214));
local_17 = (_e1249 + ((_e1254 * 0.26f) * _e1272));
continue;
} else {
break;
}
continuing {
let _e2322 = local_17;
phi_6452_ = _e2322;
phi_6448_ = (_e1251 + 1i);
}
}
let _e2326 = local_18;
phi_6451_ = _e2326;
}
let _e1277 = phi_6451_;
let _e1279 = P_2[1u];
if _e744 {
let _e1282 = rd_4[0u];
let _e1284 = rd_4[2u];
phi_6449_ = (_e1282 / _e1284);
} else {
let _e1287 = rd_4[2u];
let _e1289 = rd_4[0u];
phi_6449_ = ((_e1287 / max(_e1289, 0.05f)) * 0.2f);
}
let _e1294 = phi_6449_;
param_215 = _e811;
param_216 = vec2<f32>(_e1034, _e1279);
param_217 = _e1294;
param_218 = _e1202;
param_219 = _e1019;
param_220 = _e1277;
let _e1295 = slOut_f((&param_215), (&param_216), (&param_217), (&param_218), (&param_219), (&param_220));
phi_6454_ = _e1295;
if _e744 {
param_221 = _e1034;
param_222 = 0.032f;
param_223 = _e1019;
let _e1296 = slLine_f((&param_221), (&param_222), (&param_223));
let _e1298 = P_2[1u];
phi_6454_ = (_e1295 * (1f - (_e1296 * mix(0.85f, 0.35f, smoothstep(-(_e1019), _e1019, (_e1298 - _e1202))))));
}
let _e1306 = phi_6454_;
phi_4131_ = _e744;
if _e744 {
phi_4131_ = (_e787 > 0f);
}
let _e1309 = phi_4131_;
phi_6462_ = _e1306;
if _e1309 {
param_224 = (abs(_e1034) - 0.5f);
param_225 = 0.02f;
param_226 = _e1019;
let _e1313 = slLine_f((&param_224), (&param_225), (&param_226));
phi_6462_ = (_e1306 * (1f - ((0.8f * _e787) * _e1313)));
}
let _e1318 = phi_6462_;
let _e1320 = (_e1199 * (1f - _e1232));
let _e1329 = max(_e1320, _e1232);
let _e1335 = given.uKind[1i];
let _e1341 = given.uOwn[6i];
if _e744 {
let _e1359 = P_2[0u];
phi_6485_ = mix(0.4f, 1f, smoothstep(-0.65f, -0.5f, _e1359));
} else {
let _e1362 = P_2[1u];
phi_6485_ = mix(0.35f, 1f, smoothstep(-1f, -0.7f, _e1362));
}
let _e1366 = phi_6485_;
phi_6608_ = (0.5f * (1f - (0.8f * _e1329)));
phi_6592_ = ((_e1318 * _e1320) * (0.4f + (0.6f * smoothstep(0f, 0.03f, -(_e1198)))));
phi_6576_ = _e1366;
phi_6560_ = mix((mix((_e1050 * mix(0.4f, 1f, smoothstep(0f, 0.1f, _e1198))), vec3<f32>(0.595f, 0.385f, 0.14f), vec3(_e1239)) * (1f - _e1320)), (mix(vec3<f32>(0.34f, 0.05f, 0.06f), (((_e1335 * _e1335) * 0.7f) + vec3<f32>(0.01f, 0.01f, 0.01f)), vec3(abs(_e1341))) * (0.65f + ((0.35f * sin((_e1034 * select(150f, 52f, _e744)))) * exp((_e1046 * -60f))))), vec3(_e1232));
phi_6531_ = normalize(mix(_e1051, _e1026, vec3(_e1329)));
}
let _e1368 = phi_6608_;
let _e1370 = phi_6592_;
let _e1372 = phi_6576_;
let _e1374 = phi_6560_;
let _e1376 = phi_6531_;
phi_6607_ = _e1368;
phi_6591_ = _e1370;
phi_6575_ = _e1372;
phi_6559_ = _e1374;
phi_6530_ = _e1376;
} else {
if (_e1007 == 3i) {
let _e1378 = rd_4[1u];
let _e1382 = P_2[2u];
param_227 = _e1382;
param_228 = 0.62f;
let _e1383 = slCentre_f((&param_227), (&param_228));
let _e1386 = given.uOwn[2i];
param_229 = _e1383;
param_230 = 0.008f;
param_231 = (_e1019 / max(_e1378, 0.08f));
let _e1398 = slLine_f((&param_229), (&param_230), (&param_231));
let _e1400 = P_2[0u];
param_232 = (abs((_e1400 + 0.16f)) - 0.38f);
param_233 = 0.005f;
param_234 = (_e1019 * 1.5f);
let _e1405 = slLine_f((&param_232), (&param_233), (&param_234));
let _e1408 = mix((mix(vec3<f32>(0.27f, 0.25f, 0.215f), vec3<f32>(0.5f, 0.45f, 0.36f), vec3(max(-(_e1386), 0f))) * (1f - (0.45f * exp(((-(_e1383) * _e1383) * 2500f))))), vec3<f32>(0.68f, 0.44f, 0.16f), vec3(max(_e1398, _e1405)));
phi_6595_ = vec3<f32>(0f, 0f, 0f);
phi_6563_ = _e1408;
if (_e787 > 0f) {
let _e1415 = P_2[0u];
param_235 = (_e1415 + 0.2f);
param_236 = 0.56f;
let _e1417 = slCentre_f((&param_235), (&param_236));
param_237 = vec2<f32>(_e1417, 0f);
param_238 = vec2<f32>(0.27f, 1f);
param_239 = 0f;
let _e1419 = slBox_f((&param_237), (&param_238), (&param_239));
let _e1422 = ((_e787 * clamp(((0.31f - abs(_e1383)) * 30f), 0f, 1f)) * clamp((_e1419 * -60f), 0f, 1f));
let _e1424 = rd_4[0u];
let _e1426 = rd_4[2u];
param_240 = _e811;
param_241 = _e1012.xz;
param_242 = (_e1424 / max(_e1426, 0.05f));
param_243 = 9f;
param_244 = _e1019;
param_245 = vec3<f32>(0f, 0f, 0f);
let _e1430 = slOut_f((&param_240), (&param_241), (&param_242), (&param_243), (&param_244), (&param_245));
phi_6595_ = ((_e1430 * _e1422) * 0.9f);
phi_6563_ = (_e1408 * (1f - _e1422));
}
let _e1436 = phi_6595_;
let _e1438 = phi_6563_;
let _e1439 = P_2[0u];
let _e1442 = P_2[2u];
let _e1447 = P_2[0u];
param_246 = _e1447;
param_247 = 0.24f;
param_248 = 0.26f;
let _e1448 = slStep_f((&param_246), (&param_247), (&param_248));
phi_6615_ = 0.3f;
phi_6594_ = _e1436;
phi_6580_ = ((mix(0.3f, 1f, smoothstep(-0.65f, -0.4f, _e1439)) * mix(0.5f, 1f, smoothstep(0f, 0.3f, (2.2f - _e1442)))) * mix(0.35f, 1f, _e1448));
phi_6562_ = _e1438;
phi_6538_ = _e1017;
} else {
if (_e1007 == 4i) {
let _e1452 = _e1012.xz;
q_5 = _e1452;
param_249 = _e1452;
let _e1453 = slBlanket_f((&param_249));
param_250 = (_e1452 + vec2<f32>(0.006f, 0f));
let _e1455 = slBlanket_f((&param_250));
param_251 = (_e1452 + vec2<f32>(0f, 0.006f));
let _e1458 = slBlanket_f((&param_251));
let _e1461 = normalize(vec3<f32>((_e1453 - _e1455), 0.006f, (_e1453 - _e1458)));
let _e1465 = (_e1019 / max(dot(-(_e811), _e1461), 0.12f));
let _e1467 = q_5[1u];
param_252 = (_e1452 * 150f);
let _e1471 = noise_f((&param_252));
let _e1478 = ((_e1467 + (0.1f * _e1453)) - 1.05f);
param_253 = _e1478;
param_254 = 0.026f;
param_255 = (0.004f + _e1465);
let _e1480 = slLine_f((&param_253), (&param_254), (&param_255));
param_256 = (abs(_e1478) - 0.06f);
param_257 = 0.007f;
param_258 = (0.003f + _e1465);
let _e1484 = slLine_f((&param_256), (&param_257), (&param_258));
let _e1488 = given.uKind[0i];
let _e1494 = given.uOwn[6i];
let _e1496 = vec3(abs(_e1494));
let _e1500 = given.uKind[3i];
let _e1508 = q_5[0u];
phi_6617_ = 0f;
phi_6596_ = vec3<f32>(0f, 0f, 0f);
phi_6581_ = (mix(0.35f, 1f, smoothstep(0f, 0.3f, (_e1508 + 0.65f))) * mix(0.5f, 1f, smoothstep(-0.5f, -0.25f, _e1453)));
phi_6564_ = (mix(mix(vec3<f32>(0.115f, 0.115f, 0.15f), (((_e1488 * _e1488) * 0.5f) + vec3<f32>(0.02f, 0.02f, 0.02f)), _e1496), mix(vec3<f32>(0.5f, 0.42f, 0.3f), (_e1500 * 0.6f), _e1496), vec3((max(_e1480, _e1484) * 0.9f))) * (0.85f + ((0.3f * _e1471) * exp((_e1465 * -120f)))));
phi_6540_ = _e1461;
} else {
if (_e1007 == 5i) {
let _e1516 = rd_4[1u];
let _e1519 = (_e1019 / max(-(_e1516), 0.05f));
let _e1521 = P_2[0u];
let _e1523 = abs((_e1521 - 0.12f));
param_259 = (_e1012.xz * vec2<f32>(170f, 90f));
let _e1526 = noise_f((&param_259));
let _e1532 = (0.75f + ((0.5f * _e1526) * exp((_e1519 * -60f))));
param_260 = (_e1523 - 0.37f);
param_261 = _e1019;
let _e1534 = slCut_f((&param_260), (&param_261));
let _e1535 = P_2[0u];
let _e1538 = P_2[2u];
let _e1540 = P_2[0u];
let _e1542 = P_2[2u];
let _e1551 = given.uKind[0i];
let _e1557 = given.uOwn[6i];
let _e1559 = vec3(abs(_e1557));
let _e1563 = given.uKind[3i];
param_262 = length(abs((fract((vec2<f32>(((_e1535 - 0.12f) + _e1538), ((_e1540 - 0.12f) - _e1542)) * vec2<f32>(7.692308f, 7.692308f))) - vec2<f32>(0.5f, 0.5f))));
param_263 = 0.1f;
param_264 = (0.12f + (_e1519 * 12f));
let _e1570 = slStep_f((&param_262), (&param_263), (&param_264));
param_265 = (_e1523 - 0.31f);
param_266 = 0.016f;
param_267 = _e1019;
let _e1578 = slLine_f((&param_265), (&param_266), (&param_267));
let _e1580 = mix(mix(mix(vec3<f32>(0.2f, 0.03f, 0.028f), (((_e1551 * _e1551) * 0.5f) + vec3<f32>(0.01f, 0.01f, 0.01f)), _e1559), mix(vec3<f32>(0.34f, 0.2f, 0.09f), ((_e1563 * _e1563) * 0.6f), _e1559), vec3(((_e1570 * exp((_e1519 * -14f))) * 0.5f))), vec3<f32>(0.45f, 0.28f, 0.1f), vec3(_e1578));
let _e1581 = P_2[2u];
let _e1585 = P_2[0u];
param_268 = vec2<f32>(clamp(((_e1581 - 0.8f) * 0.2f), 0f, 1f), clamp((0.5f + ((_e1585 - 0.12f) * 1.3513514f)), 0f, 1f));
let _e1591 = piece_f((&param_268));
let _e1592 = _e1591.xyz;
let _e1598 = given.uEnergy;
phi_6618_ = (0.55f * (1f - _e1534));
phi_6597_ = (((((_e1592 * _e1592) * _e1580) * _e1534) * _e1532) * (0.15f + (0.5f * _e1598)));
phi_6582_ = mix(0.3f, 1f, smoothstep(0f, 0.16f, (0.54f - _e1523)));
phi_6565_ = mix(vec3<f32>(0.05f, 0.035f, 0.03f), (_e1580 * _e1532), vec3(_e1534));
phi_6541_ = _e1017;
} else {
if (_e1007 == 6i) {
let _e1612 = P_2[0u];
let _e1615 = P_2[1u];
let _e1618 = (vec3<f32>((0.12f - _e1612), (0.1f - _e1615), 0f) * vec3<f32>(1.3351134f, 1.3351134f, 1.3351134f));
let _e1622 = (_e1019 / max(dot(-(_e811), _e1618), 0.05f));
let _e1624 = P_2[2u];
param_269 = (_e1624 + 0.85f);
param_270 = 1.7f;
let _e1626 = slCentre_f((&param_269), (&param_270));
let _e1627 = abs(_e1626);
let _e1630 = given.uOwn[2i];
param_271 = (_e1627 - 0.05f);
param_272 = _e1622;
let _e1636 = slCut_f((&param_271), (&param_272));
param_273 = (_e1627 - 0.06f);
param_274 = 0.008f;
param_275 = _e1622;
let _e1640 = slLine_f((&param_273), (&param_274), (&param_275));
let _e1642 = mix(mix(mix(vec3<f32>(0.36f, 0.33f, 0.27f), vec3<f32>(0.5f, 0.45f, 0.36f), vec3(max(-(_e1630), 0f))), vec3<f32>(0.14f, 0.06f, 0.03f), vec3(_e1636)), vec3<f32>(0.68f, 0.44f, 0.16f), vec3(_e1640));
let _e1643 = P_2[1u];
phi_6599_ = vec3<f32>(0f, 0f, 0f);
phi_6567_ = _e1642;
if (_e787 > 0f) {
let _e1651 = P_2[0u];
param_276 = (_e1651 - 0.12f);
param_277 = 0.38f;
let _e1653 = slCentre_f((&param_276), (&param_277));
let _e1659 = P_2[1u];
let _e1661 = (((_e787 * clamp(((_e1627 - 0.075f) / _e1622), 0f, 1f)) * clamp(((abs(_e1653) - 0.012f) / _e1019), 0f, 1f)) * smoothstep(0.62f, 0.66f, _e1659));
let _e1662 = P_2[2u];
let _e1663 = P_2[0u];
let _e1666 = rd_4[2u];
let _e1668 = rd_4[0u];
param_278 = _e811;
param_279 = vec2<f32>(_e1662, _e1663);
param_280 = ((_e1666 / max(abs(_e1668), 0.05f)) * 0.2f);
param_281 = 9f;
param_282 = _e1019;
param_283 = vec3<f32>(0f, 0f, 0f);
let _e1673 = slOut_f((&param_278), (&param_279), (&param_280), (&param_281), (&param_282), (&param_283));
phi_6599_ = ((_e1673 * _e1661) * 0.9f);
phi_6567_ = (_e1642 * (1f - _e1661));
}
let _e1679 = phi_6599_;
let _e1681 = phi_6567_;
phi_6598_ = _e1679;
phi_6583_ = mix(0.45f, 1f, smoothstep(0.62f, 0.75f, _e1643));
phi_6566_ = _e1681;
phi_6542_ = _e1618;
} else {
phi_6600_ = vec3<f32>(0f, 0f, 0f);
phi_6568_ = vec3<f32>(0.07f, 0.03f, 0.018f);
phi_6544_ = _e1017;
if (_e1007 == 7i) {
let _e1683 = _e1012.xy;
w_6 = (_e1683 - vec2<f32>(0.12f, 0f));
param_284 = (_e1683 + vec2<f32>(-0.12f, 0.22f));
param_285 = vec2<f32>(0.3f, 0.8f);
param_286 = 0.2f;
let _e1686 = slBox_f((&param_284), (&param_285), (&param_286));
param_287 = _e1686;
param_288 = 0.02f;
param_289 = _e1019;
let _e1687 = slLine_f((&param_287), (&param_288), (&param_289));
param_290 = (_e1683 - vec2<f32>(0.12f, 0.1f));
param_291 = vec2<f32>(0.17f, 0.3f);
param_292 = 0.12f;
let _e1692 = slBox_f((&param_290), (&param_291), (&param_292));
param_293 = _e1692;
param_294 = _e1019;
let _e1693 = slCut_f((&param_293), (&param_294));
let _e1694 = slAmber;
let _e1697 = w_6[1u];
phi_6600_ = ((_e1694 * _e1693) * (0.35f + (0.5f * smoothstep(-0.3f, 0.4f, _e1697))));
phi_6568_ = (vec3<f32>(0.4f, 0.16f, 0.052f) * (1f - (0.7f * _e1687)));
phi_6544_ = vec3<f32>(-0f, -0f, -1f);
}
let _e1703 = phi_6600_;
let _e1705 = phi_6568_;
let _e1707 = phi_6544_;
phi_6598_ = _e1703;
phi_6583_ = 1f;
phi_6566_ = _e1705;
phi_6542_ = _e1707;
}
let _e1709 = phi_6598_;
let _e1711 = phi_6583_;
let _e1713 = phi_6566_;
let _e1715 = phi_6542_;
phi_6618_ = 0.3f;
phi_6597_ = _e1709;
phi_6582_ = _e1711;
phi_6565_ = _e1713;
phi_6541_ = _e1715;
}
let _e1717 = phi_6618_;
let _e1719 = phi_6597_;
let _e1721 = phi_6582_;
let _e1723 = phi_6565_;
let _e1725 = phi_6541_;
phi_6617_ = _e1717;
phi_6596_ = _e1719;
phi_6581_ = _e1721;
phi_6564_ = _e1723;
phi_6540_ = _e1725;
}
let _e1727 = phi_6617_;
let _e1729 = phi_6596_;
let _e1731 = phi_6581_;
let _e1733 = phi_6564_;
let _e1735 = phi_6540_;
phi_6615_ = _e1727;
phi_6594_ = _e1729;
phi_6580_ = _e1731;
phi_6562_ = _e1733;
phi_6538_ = _e1735;
}
let _e1737 = phi_6615_;
let _e1739 = phi_6594_;
let _e1741 = phi_6580_;
let _e1743 = phi_6562_;
let _e1745 = phi_6538_;
phi_6607_ = _e1737;
phi_6591_ = _e1739;
phi_6575_ = _e1741;
phi_6559_ = _e1743;
phi_6530_ = _e1745;
}
let _e1747 = phi_6607_;
let _e1749 = phi_6591_;
let _e1751 = phi_6575_;
let _e1753 = phi_6559_;
let _e1755 = phi_6530_;
let _e1756 = (_e1007 == 2i);
phi_4820_ = _e1756;
if _e1756 {
let _e1758 = P_2[0u];
phi_4820_ = (_e1758 > 1.29f);
}
let _e1761 = phi_4820_;
phi_6573_ = _e1751;
phi_6557_ = _e1753;
phi_6528_ = _e1755;
if _e1761 {
let _e1763 = rd_4[0u];
param_295 = _e1012.zy;
param_296 = vec2<f32>((_e1019 / max(_e1763, 0.05f)), _e1019);
param_297 = vec3<f32>(-1f, 0f, 0f);
param_298 = vec3<f32>(0f, 0f, 1f);
param_299 = 0.425f;
let _e1768 = slWall_f((&param_295), (&param_296), (&param_297), (&param_298), (&param_299));
let _e1769 = param_297;
phi_6573_ = 0.7f;
phi_6557_ = _e1768;
phi_6528_ = _e1769;
}
let _e1771 = phi_6573_;
let _e1773 = phi_6557_;
let _e1775 = phi_6528_;
param_300 = _e1012;
param_301 = _e1775;
let _e1776 = slCome_f((&param_300), (&param_301));
if _e744 {
phi_6545_ = (vec3<f32>(-0.51f, 0.31f, 1.42f) - _e1012);
} else {
let _e1779 = P_2[0u];
let _e1782 = P_2[1u];
let _e1785 = P_2[2u];
param_302 = _e1785;
param_303 = 3.4f;
let _e1786 = slCentre_f((&param_302), (&param_303));
phi_6545_ = vec3<f32>((0.12f - _e1779), (0.72f - _e1782), -(_e1786));
}
let _e1790 = phi_6545_;
let _e1792 = (select(vec3<f32>(-0.42f, -0.1f, 2.55f), vec3<f32>(-0.51f, 0.3f, 0.86f), _e783) - _e1012);
l = _e1792;
let _e1793 = (vec3<f32>(0.1f, 0.36f, 7.9f) - _e1012);
let _e1794 = dot(_e1792, _e1792);
let _e1796 = slAll;
let _e1798 = slBlue;
let _e1802 = slLow;
let _e1803 = slDawn;
let _e1805 = slSnow;
let _e1808 = slMist;
let _e1814 = slBlue;
param_304 = _e1775;
param_305 = _e1790;
let _e1815 = slFacing_f((&param_304), (&param_305));
let _e1828 = given.uCue;
let _e1829 = (vec3<f32>(1f, 0.6f, 0.26f) * _e1828);
if _e744 {
let _e1831 = l[1u];
phi_6551_ = (0.42f * smoothstep(0.6f, 0.86f, (_e1831 * inverseSqrt((_e1794 + 0.0001f)))));
} else {
phi_6551_ = select(0.8f, 0f, (_e1007 == 0i));
}
let _e1839 = phi_6551_;
param_306 = _e1775;
param_307 = _e1792;
let _e1841 = slFacing_f((&param_306), (&param_307));
let _e1848 = (((_e1776 + ((((_e1796 * 0.024f) + (_e1798 * 0.025f)) + vec3<f32>(0.004f, 0.004f, 0.004f)) + (_e1802 * (((0.4f * _e1803) + (0.45f * _e1805)) + (0.8f * _e1808))))) + (((_e1814 * (0.22f + (0.78f * _e1815))) * select(0.2f, 0.17f, _e744)) / vec3((dot(_e1790, _e1790) + select(0.1f, 0.04f, _e744))))) + (((_e1829 * _e1839) * (0.3f + (0.7f * _e1841))) / vec3((_e1794 + 0.1001f))));
let _e1849 = !(_e744);
phi_6569_ = _e1848;
if _e1849 {
let _e1850 = slAmber;
param_308 = _e1775;
param_309 = _e1793;
let _e1851 = slFacing_f((&param_308), (&param_309));
phi_6569_ = (_e1848 + (_e1850 * ((((0.12f + (0.88f * _e1851)) * 1.5f) / (0.35f + (dot(_e1793, _e1793) * 0.9f))) + 0.006f)));
}
let _e1863 = phi_6569_;
param_310 = reflect(_e811, _e1775);
param_311 = select(_e1793, _e1790, _e783);
let _e1869 = slFacing_f((&param_310), (&param_311));
let _e1871 = (pow(_e1869, 16f) * _e1747);
if _e744 {
let _e1872 = slBlue;
phi_6622_ = ((_e1872 * _e1871) * 0.3f);
} else {
let _e1875 = slAmber;
phi_6622_ = ((((_e1875 * _e1871) * ((_e1871 * 1.2f) + 0.16f)) * _e1771) * (0.05f + (0.6f * pow((1f - clamp(dot(-(_e811), _e1775), 0f, 1f)), 3f))));
}
let _e1890 = phi_6622_;
if _e744 {
phi_6624_ = vec3<f32>(-0.61f, 0.31f, 1.42f);
} else {
let _e1892 = rd_4[1u];
let _e1893 = ro_1[1u];
let _e1897 = rd_4[2u];
phi_6624_ = vec3<f32>(0.12f, 0.79f, select(5.1f, 1.7f, (_e1892 > ((0.3f * (0.79f - _e1893)) * _e1897))));
}
let _e1903 = phi_6624_;
let _e1904 = ro_1;
let _e1907 = slDawn;
param_312 = ((((_e1773 * _e1863) * _e1771) + _e1749) + _e1890);
param_313 = (_e1903 - _e1904);
param_314 = _e811;
param_315 = _e1009;
param_316 = select(0.05f, 0.037f, _e744);
let _e1911 = slBlue;
param_317 = _e1911;
param_318 = (vec3<f32>(0.25f, 0.5f, 0.9f) * (1f - (0.6f * _e1907)));
slGlobe_f((&param_312), (&param_313), (&param_314), (&param_315), (&param_316), (&param_317), (&param_318));
let _e1912 = param_312;
if _e1849 {
let _e1913 = ro_1;
param_319 = _e1912;
param_320 = (vec3<f32>(0.1f, 0.36f, 7.9f) - _e1913);
param_321 = _e811;
param_322 = _e1009;
param_323 = 0.11f;
let _e1915 = slAmber;
param_324 = _e1915;
param_325 = vec3<f32>(0.9f, 0.7f, 0.4f);
slGlobe_f((&param_319), (&param_320), (&param_321), (&param_322), (&param_323), (&param_324), (&param_325));
let _e1916 = param_319;
let _e1917 = ro_1;
let _e1919 = cross((vec3<f32>(0.1f, 0.36f, 7.9f) - _e1917), _e811);
let _e1920 = slAmber;
let _e1922 = dot(_e1919, _e1919);
let _e1927 = (_e1916 + ((_e1920 * 0.2f) * exp((_e1922 * -9f))));
let _e1931 = (dot((vec2<f32>(0.59f, -0.31f) - _e1917.xy), _e817) / _e830);
let _e1933 = (_e1917 + (_e811 * _e1931));
Q = _e1933;
let _e1935 = Q[1u];
let _e1938 = clamp(((_e1935 + 0.31f) * 76.92307f), -1f, 1f);
let _e1940 = Q[2u];
let _e1945 = exp(((-(_e1938) * _e1938) * 5f));
let _e1946 = slBlue;
let _e1948 = slAll;
let _e1955 = slAmber;
param_326 = (_e1940 * 0.125f);
let _e1961 = band_f((&param_326));
let _e1964 = given.uKeys;
let _e1966 = Q[2u];
let _e1975 = given.uEnergy;
let _e1982 = length((_e1933.xy - vec2<f32>(0.59f, -0.31f)));
let _e1983 = (_e1931 > 0f);
phi_6679_ = _e1927;
if _e1983 {
let _e1985 = Q[2u];
phi_6679_ = (_e1927 + ((((vec3<f32>(1f, 0.6f, 0.26f) * _e1964) * smoothstep(0.4f, 1f, sin(((_e1985 * 5.3f) + 1f)))) * 0.35f) * exp(((-(_e1982) * _e1982) * 500f))));
}
let _e1999 = phi_6679_;
phi_6680_ = _e1999;
if (_e1983 && (_e1931 < _e1009)) {
let _e2004 = slPx;
param_327 = (_e1982 - 0.013f);
param_328 = (_e1931 * _e2004);
let _e2006 = slCut_f((&param_327), (&param_328));
phi_6680_ = mix(_e1999, (vec3<f32>(0.85f, 0.55f, 0.2f) * (((((_e1946 * 0.5f) + (_e1948 * 0.1f)) * (0.1f + (0.4f * smoothstep(-0.2f, 0.9f, _e1938)))) + (_e1955 * (0.05f + ((_e1940 * 0.0625f) * _e1945)))) + vec3(((_e1945 * ((_e1961 * 0.5f) + ((_e1964 * 5f) * smoothstep(0.3f, 1f, sin(((_e1966 * 5.3f) + 1f)))))) * (0.3f + _e1975))))), vec3(_e2006));
}
let _e2010 = phi_6680_;
param_329 = (_e2010 * 1.5f);
let _e2012 = screenOf_f((&param_329));
return _e2012;
}
param_330 = vec3<f32>(-0.55f, 0.3f, 0.86f);
let _e2013 = ro_1;
param_331 = _e2013;
param_332 = _e811;
let _e2014 = slCard_f((&param_330), (&param_331), (&param_332));
q_6 = _e2014;
let _e2016 = q_6[2u];
let _e2017 = slPx;
let _e2018 = (_e2016 * _e2017);
let _e2020 = q_6[1u];
param_333 = _e2020;
param_334 = 0f;
param_335 = 0.07f;
let _e2021 = slStep_f((&param_333), (&param_334), (&param_335));
let _e2023 = (0.026f + (0.03f * _e2021));
let _e2024 = q_6[2u];
let _e2025 = (_e2024 > 0f);
phi_5293_ = _e2025;
if _e2025 {
let _e2026 = q_6[2u];
phi_5293_ = (_e2026 < _e1009);
}
let _e2029 = phi_5293_;
phi_6676_ = _e1912;
if _e2029 {
let _e2030 = slBlue;
let _e2032 = slAll;
let _e2040 = q_6[0u];
param_336 = ((_e2040 / _e2023) - 0.4f);
param_337 = 0.1f;
param_338 = 0.15f;
let _e2043 = slLine_f((&param_336), (&param_337), (&param_338));
let _e2047 = q_6[0u];
param_339 = _e2047;
param_340 = _e2023;
param_341 = _e2018;
let _e2048 = slLine_f((&param_339), (&param_340), (&param_341));
let _e2049 = q_6[1u];
param_342 = _e2049;
param_343 = 0f;
param_344 = 0.085f;
param_345 = _e2018;
let _e2050 = slIn_f((&param_342), (&param_343), (&param_344), (&param_345));
let _e2054 = q_6[1u];
param_346 = _e2054;
param_347 = 0.006f;
param_348 = _e2018;
let _e2055 = slLine_f((&param_346), (&param_347), (&param_348));
let _e2056 = q_6[0u];
param_349 = _e2056;
param_350 = _e2023;
param_351 = _e2018;
let _e2057 = slLine_f((&param_349), (&param_350), (&param_351));
let _e2060 = q_6;
param_352 = _e2060.xy;
param_353 = 90f;
let _e2062 = slBell_f((&param_352), (&param_353));
phi_6676_ = (mix(_e1912, ((vec3<f32>(0.85f, 0.55f, 0.2f) * ((((_e2030 * 0.35f) + (_e2032 * 0.06f)) + vec3<f32>(0.012f, 0.012f, 0.012f)) + (_e1829 * 0.2f))) * (0.3f + (1.6f * _e2043))), vec3((_e2048 * _e2050))) + (_e1829 * (((_e2055 * _e2057) * 1.6f) + (0.25f * _e2062))));
}
let _e2068 = phi_6676_;
param_354 = vec3<f32>(-0.53f, -0.09f, 1.02f);
let _e2069 = ro_1;
param_355 = _e2069;
param_356 = _e811;
let _e2070 = slCard_f((&param_354), (&param_355), (&param_356));
q_6 = _e2070;
let _e2071 = q_6[2u];
let _e2072 = slPx;
let _e2073 = (_e2071 * _e2072);
let _e2074 = q_6[2u];
let _e2075 = (_e2074 > 0f);
phi_5396_ = _e2075;
if _e2075 {
let _e2076 = q_6[2u];
phi_5396_ = (_e2076 < _e1009);
}
let _e2079 = phi_5396_;
phi_5403_ = _e2079;
if _e2079 {
let _e2081 = q_6[0u];
phi_5403_ = (abs(_e2081) < 0.2f);
}
let _e2085 = phi_5403_;
phi_5410_ = _e2085;
if _e2085 {
let _e2086 = q_6[1u];
phi_5410_ = (abs(_e2086) < 0.25f);
}
let _e2090 = phi_5410_;
phi_6677_ = _e2068;
if _e2090 {
let _e2093 = sin(((_e753 * 2.7f) + 1f));
let _e2094 = q_6[1u];
q_6[1u] = (_e2094 - 0.07f);
let _e2100 = given.uLevel;
param_357 = ((0.012f * sin((_e753 * 1.9f))) + ((0.008f + (0.014f * _e2100)) * _e2093));
let _e2105 = rot_f((&param_357));
let _e2106 = q_6;
let _e2108 = (_e2105 * _e2106.xy);
q_6[0u] = _e2108.x;
q_6[1u] = _e2108.y;
let _e2112 = q_6[1u];
q_6[1u] = (_e2112 + 0.07f);
let _e2114 = slBlue;
let _e2117 = slAll;
let _e2120 = (((_e1863 + (_e2114 * 0.3f)) + (_e2117 * 0.06f)) + vec3<f32>(0.02f, 0.02f, 0.02f));
let _e2121 = q_6[1u];
let _e2123 = (0.0425f + (0.025f * _e2121));
let _e2124 = q_6[0u];
let _e2125 = (_e2124 / _e2123);
let _e2126 = q_6[0u];
param_358 = _e2126;
param_359 = _e2123;
param_360 = _e2073;
let _e2127 = slLine_f((&param_358), (&param_359), (&param_360));
let _e2128 = q_6[1u];
param_361 = _e2128;
param_362 = -0.085f;
param_363 = 0.115f;
param_364 = _e2073;
let _e2129 = slIn_f((&param_361), (&param_362), (&param_363), (&param_364));
let _e2130 = (_e2127 * _e2129);
let _e2131 = q_6[1u];
param_365 = (_e2125 - 0.6f);
param_366 = 0.09f;
param_367 = 0.07f;
let _e2140 = slLine_f((&param_365), (&param_366), (&param_367));
param_368 = ((_e2131 - 0.035f) + ((0.004f * _e2125) * _e2093));
param_369 = 0.0025f;
param_370 = _e2073;
let _e2143 = slLine_f((&param_368), (&param_369), (&param_370));
let _e2151 = slBlue;
param_371 = (_e2125 + 0.62f);
param_372 = 0.1f;
param_373 = 0.06f;
let _e2154 = slLine_f((&param_371), (&param_372), (&param_373));
let _e2160 = q_6[1u];
param_374 = (length(vec2<f32>(_e2125, ((_e2160 - 0.115f) * 90.90909f))) - 1f);
param_375 = 0.12f;
param_376 = (_e2073 * 55f);
let _e2167 = slLine_f((&param_374), (&param_375), (&param_376));
let _e2170 = q_6;
let _e2173 = abs((_e2170.xy - vec2<f32>(0.02f, 0.1f)));
k_4 = _e2173;
let _e2175 = given.uKeys;
let _e2180 = k_4[0u];
let _e2184 = k_4[1u];
let _e2188 = k_4[1u];
let _e2191 = k_4[0u];
param_377 = _e2173;
param_378 = 250f;
let _e2196 = slBell_f((&param_377), (&param_378));
let _e2201 = q_6[0u];
let _e2204 = min((abs(_e2201) * 9.090909f), 1f);
let _e2209 = q_6[0u];
let _e2211 = q_6[0u];
let _e2216 = ((0.16f - (((0.06f * _e2204) * _e2204) * _e2204)) + (0.02f * exp(((-(_e2209) * _e2211) * 500f))));
let _e2217 = q_6[1u];
let _e2219 = ((0.07f - _e2217) / _e2216);
let _e2220 = q_6[0u];
c_10 = abs((fract((vec2(((_e2220 * 34f) * (1f + (0.25f * _e2219)))) + (vec2<f32>(5f, -5f) * _e2219))) - vec2<f32>(0.5f, 0.5f)));
let _e2232 = c_10[0u];
let _e2234 = c_10[1u];
param_379 = min(_e2232, _e2234);
param_380 = 0.04f;
param_381 = (0.04f + (_e2073 * 45f));
let _e2238 = slStep_f((&param_379), (&param_380), (&param_381));
let _e2243 = q_6[1u];
param_382 = ((0.07f - _e2243) - _e2216);
param_383 = 0.003f;
param_384 = _e2073;
let _e2246 = slLine_f((&param_382), (&param_383), (&param_384));
let _e2248 = q_6[0u];
param_385 = _e2248;
param_386 = 0.11f;
param_387 = _e2073;
let _e2249 = slLine_f((&param_385), (&param_386), (&param_387));
let _e2256 = q_6[1u];
param_388 = (_e2256 - 0.0745f);
param_389 = 0.002f;
param_390 = _e2073;
let _e2258 = slLine_f((&param_388), (&param_389), (&param_390));
let _e2262 = q_6[1u];
param_391 = (_e2262 - 0.072f);
param_392 = 0.006f;
param_393 = _e2073;
let _e2264 = slLine_f((&param_391), (&param_392), (&param_393));
let _e2265 = q_6[0u];
param_394 = _e2265;
param_395 = 0.12f;
param_396 = _e2073;
let _e2266 = slLine_f((&param_394), (&param_395), (&param_396));
phi_6677_ = mix(mix((((mix(_e2068, (_e2068 * 0.6f), vec3((_e2130 * 0.7f))) + (((_e2120 * (((0.1f * smoothstep(0.7f, 1f, abs(_e2125))) + (0.35f * _e2140)) + (0.3f * _e2143))) + ((_e2151 * 0.4f) * _e2154)) * _e2130)) + ((_e2120 * 0.3f) * _e2167)) + ((vec3<f32>(1f, 0.95f, 0.85f) * ((2.5f * _e2175) + 0.1f)) * ((exp(((_e2180 * -260f) - (_e2184 * 30f))) + exp(((_e2188 * -260f) - (_e2191 * 30f)))) + (0.3f * _e2196)))), (vec3<f32>(0.26f, 0.21f, 0.15f) * _e2120), vec3(((max(((_e2238 * step(0f, _e2219)) * step(_e2219, 1f)), _e2246) * _e2249) * 0.7f))), ((vec3<f32>(0.85f, 0.55f, 0.2f) * _e2120) * (0.4f + (0.6f * _e2258))), vec3((_e2264 * _e2266)));
}
let _e2271 = phi_6677_;
param_397 = (_e2271 * 1.5f);
let _e2273 = screenOf_f((&param_397));
return _e2273;
}
fn worldStand_f(p_6: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_398: f32;
var phi_6681_: f32;
let _e485 = given.uStand[0u];
param_398 = _e485;
let _e486 = rot_f((&param_398));
let _e487 = (*p_6);
(*p_6) = (_e486 * _e487);
let _e491 = given.uBend[0u];
if (_e491 > 1.5f) {
let _e493 = (6.2831855f / _e491);
let _e494 = (*p_6);
let _e495 = length(_e494);
if (_e495 > 0.00001f) {
let _e498 = (*p_6)[1u];
let _e500 = (*p_6)[0u];
phi_6681_ = atan2(_e498, _e500);
} else {
phi_6681_ = 0f;
}
let _e503 = phi_6681_;
let _e510 = abs(((_e503 - (floor((_e503 / _e493)) * _e493)) - (3.1415927f / _e491)));
(*p_6) = (vec2<f32>(cos(_e510), sin(_e510)) * _e495);
}
let _e517 = given.uBend[1u];
let _e519 = (*p_6);
let _e520 = (*p_6);
let _e525 = (*p_6);
(*p_6) = (_e525 * max(0.2f, (1f + ((0.55f * _e517) * dot(_e519, _e520)))));
let _e529 = given.uBend[2u];
let _e532 = (*p_6)[1u];
let _e535 = given.uTime;
let _e539 = (*p_6)[1u];
let _e547 = (*p_6)[0u];
let _e552 = (*p_6)[0u];
let _e561 = (*p_6);
(*p_6) = (_e561 + (vec2<f32>((sin(((_e532 * 9f) + (_e535 * 0.53f))) + (0.6f * sin(((_e539 * 21f) - (_e535 * 0.71f))))), (sin(((_e547 * 8f) - (_e535 * 0.47f))) + (0.6f * sin(((_e552 * 19f) + (_e535 * 0.67f)))))) * (0.02f * _e529)));
let _e563 = (*p_6);
let _e566 = given.uStand[3u];
let _e570 = given.uStand;
return ((_e563 / vec2(_e566)) + _e570.yz);
}
fn main_1() {
var param_399: vec2<f32>;
var param_400: vec2<f32>;
var param_401: vec3<f32>;
var param_402: vec2<f32>;
var param_403: vec3<f32>;
var param_404: f32;
var param_405: vec3<f32>;
var param_406: vec2<f32>;
var phi_6326_: vec2<f32>;
var phi_6327_: vec3<f32>;
let _e490 = gl_FragCoord_1[0u];
let _e493 = given.uRes[1u];
let _e495 = gl_FragCoord_1[1u];
let _e497 = gl_FragCoord_1;
let _e502 = vec4<f32>(_e490, (_e493 - _e495), _e497.z, _e497.w).xy;
let _e504 = given.uRes;
let _e508 = ((_e502 - (_e504 * 0.5f)) / vec2(_e493));
let _e510 = given.uSize;
let _e513 = (_e508 / vec2((0.5f + _e510)));
let _e515 = given.uWorld;
let _e516 = (_e515 > 0.5f);
phi_6326_ = _e513;
if _e516 {
param_399 = _e513;
let _e517 = worldStand_f((&param_399));
phi_6326_ = _e517;
}
let _e519 = phi_6326_;
param_400 = _e519;
let _e520 = render_f((&param_400));
let _e521 = max(_e520, vec3<f32>(0f, 0f, 0f));
phi_6327_ = _e521;
if _e516 {
param_401 = _e521;
param_402 = _e508;
let _e522 = worldColour_f((&param_401), (&param_402));
phi_6327_ = _e522;
}
let _e524 = phi_6327_;
param_403 = _e524;
let _e526 = given.uHue;
param_404 = _e526;
let _e527 = hueShift_f((&param_403), (&param_404));
param_405 = _e527;
let _e528 = grade_f((&param_405));
let _e530 = given.uTime;
param_406 = (_e502 + vec2((fract(_e530) * 91.7f)));
let _e535 = hash21_f((&param_406));
let _e540 = clamp((_e528 + vec3(((_e535 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e540.x, _e540.y, _e540.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
