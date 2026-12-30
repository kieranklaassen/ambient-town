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
var<private> btNight: f32;
var<private> btFog: f32;
var<private> btTide: f32;
var<private> btSun: vec3<f32>;
var<private> btSunC: vec3<f32>;
var<private> btLow: vec3<f32>;
var<private> btHigh: vec3<f32>;
var<private> btMud: vec3<f32>;
var<private> btSea: vec3<f32>;
var<private> btRock: vec3<f32>;
var<private> btDown: f32;
var<private> btPx: f32;
var<private> btBeam: f32;
var<private> btPart: f32;
var<private> btCover: f32;
var<private> btO: array<vec3<f32>, 3>;
var<private> btM: array<mat3x3<f32>, 3>;
var<private> btS: array<f32, 3>;
var<private> btGone: f32;
var<private> btWhich: i32;
var<private> btQ: vec3<f32>;
var<private> btH: f32;
var<private> btF: f32;
var<private> btHor: vec2<f32>;
var<private> btW: f32;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e508 = (*p);
(*p) = fract((_e508 * vec2<f32>(105.354f, 406.228f)));
let _e511 = (*p);
let _e512 = (*p);
let _e515 = (*p);
(*p) = (_e515 + vec2(dot(_e511, (_e512 + vec2<f32>(47.04f, 47.04f)))));
let _e519 = (*p)[0u];
let _e521 = (*p)[1u];
return fract((_e519 * _e521));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e508 = (*c);
let _e516 = (*c)[2u];
let _e520 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e508.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e520)) * _e516);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e510 = (*c_1);
let _e515 = (*c_1);
let _e521 = (*c_1)[2u];
let _e523 = (*c_1)[1u];
let _e526 = mix(vec4<f32>(_e510.z, _e510.y, -1f, 0.6666667f), vec4<f32>(_e515.y, _e515.z, 0f, -0.33333334f), vec4(step(_e521, _e523)));
q = _e526;
let _e529 = (*c_1)[0u];
let _e534 = (*c_1)[0u];
let _e539 = q[0u];
let _e540 = (*c_1)[0u];
r = mix(vec4<f32>(_e526.x, _e526.y, _e526.w, _e529), vec4<f32>(_e534, _e526.y, _e526.z, _e526.x), vec4(step(_e539, _e540)));
let _e545 = r[0u];
let _e547 = r[3u];
let _e549 = r[1u];
let _e551 = (_e545 - min(_e547, _e549));
let _e553 = r[2u];
let _e554 = r[3u];
let _e555 = r[1u];
let _e562 = r[0u];
let _e565 = r[0u];
return vec3<f32>(abs((_e553 + ((_e554 - _e555) / ((6f * _e551) + 0.000001f)))), (_e551 / (_e562 + 0.000001f)), _e565);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_6613_: bool;
let _e512 = given.uCalm;
let _e513 = (_e512 <= 0f);
phi_6613_ = _e513;
if _e513 {
let _e515 = given.uPull;
phi_6613_ = (_e515 <= 0f);
}
let _e518 = phi_6613_;
if _e518 {
let _e519 = (*c_2);
return _e519;
}
let _e520 = (*c_2);
param = _e520;
let _e521 = gradeToHsv_f((&param));
h = _e521;
let _e523 = given.uArcMid;
let _e525 = given.uArcWide;
let _e527 = h[0u];
let _e535 = h[1u];
let _e538 = h[2u];
param_1 = vec3<f32>(fract((_e523 + (_e525 * sin((6.2831855f * (_e527 - 0.32f)))))), (_e535 * 0.9f), _e538);
let _e540 = gradeToRgb_f((&param_1));
let _e541 = (*c_2);
let _e543 = given.uPull;
(*c_2) = mix(_e541, _e540, vec3(_e543));
let _e546 = (*c_2);
let _e548 = (*c_2);
(*c_2) = mix(_e548, vec3(dot(_e546, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e512));
let _e552 = min(_e512, 0.5f);
let _e553 = (*c_2);
return ((_e553 * (1f - (0.2f * _e552))) + vec3((0.024f * _e552)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e509 = (*turn);
let _e510 = (_e509 * 6.2831855f);
let _e511 = cos(_e510);
let _e512 = (*c_3);
let _e514 = (*c_3);
let _e519 = (*c_3);
return (((_e512 * _e511) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e514) * sin(_e510))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e519)) * (1f - _e511)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e508 = (*c_4);
return dot(_e508, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_6972_: f32;
var phi_6973_: vec3<f32>;
var phi_6974_: f32;
let _e512 = (*c_5);
let _e516 = given.uTouch[0u];
(*c_5) = (min(_e512, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e516)));
let _e520 = (*c_5);
let _e523 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e520, vec3((1f + (select(1.1f, 0.7f, (_e523 < 0f)) * _e523)))), vec3<f32>(0f, 0f, 0f));
let _e531 = (*c_5);
param_2 = _e531;
let _e532 = worldLight_f((&param_2));
let _e535 = given.uTouch[3u];
phi_6972_ = _e532;
if (_e535 > 0f) {
let _e537 = (*c_5);
(*c_5) = max((_e537 + vec3((_e535 * (1f - (2f * min(_e532, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e545 = (*c_5);
param_3 = _e545;
let _e546 = worldLight_f((&param_3));
phi_6972_ = _e546;
}
let _e548 = phi_6972_;
let _e550 = given.uToned;
if (_e550 > 0f) {
let _e552 = clamp(_e548, 0f, 1f);
if (_e552 < 0.5f) {
let _e556 = given.uTones[0i];
let _e559 = given.uTones[1i];
phi_6973_ = mix(_e556, _e559, vec3(smoothstep(0f, 0.5f, _e552)));
} else {
let _e565 = given.uTones[1i];
let _e568 = given.uTones[2i];
phi_6973_ = mix(_e565, _e568, vec3(smoothstep(0.5f, 1f, _e552)));
}
let _e573 = phi_6973_;
let _e574 = (*c_5);
(*c_5) = mix(_e574, _e573, vec3(_e550));
}
let _e577 = (*c_5);
param_4 = _e577;
let _e578 = worldLight_f((&param_4));
let _e580 = (*c_5);
let _e583 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e578), _e580, vec3((1f + (select(1.2f, 1f, (_e583 < 0f)) * _e583)))), vec3<f32>(0f, 0f, 0f));
let _e593 = given.uMist[3u];
if (_e593 > 0f) {
let _e596 = (*p_1)[1u];
let _e598 = clamp((0.5f + _e596), 0f, 1f);
let _e600 = given.uMistFrom;
if (_e600 < 0f) {
phi_6974_ = mix(1f, (1f - _e598), -(_e600));
} else {
phi_6974_ = mix(1f, _e598, _e600);
}
let _e607 = phi_6974_;
let _e608 = (*c_5);
let _e610 = given.uMist;
(*c_5) = mix(_e608, _e610.xyz, vec3(clamp((_e593 * mix(1f, (1.4f * _e607), abs(_e600))), 0f, 1f)));
}
let _e619 = (*c_5);
let _e621 = given.uEdge;
let _e622 = (*p_1);
return (_e619 * (1f - (_e621 * smoothstep(0.3f, 1.05f, length((_e622 * vec2<f32>(0.8f, 1.1f)))))));
}
fn btFall_f(lo: ptr<function, f32>, hi: ptr<function, f32>, x: ptr<function, f32>) -> f32 {
let _e510 = (*lo);
let _e511 = (*hi);
let _e512 = (*x);
return (1f - smoothstep(_e510, _e511, _e512));
}
fn hash22_f(p_2: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_5: vec2<f32>;
var param_6: vec2<f32>;
let _e510 = (*p_2);
param_5 = _e510;
let _e511 = hash21_f((&param_5));
let _e512 = (*p_2);
param_6 = ((_e512 + vec2(_e511)) + vec2<f32>(17.3f, 17.3f));
let _e516 = hash21_f((&param_6));
return vec2<f32>(_e511, _e516);
}
fn screenOf_f(light: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e508 = (*light);
(*light) = max(_e508, vec3<f32>(0f, 0f, 0f));
let _e510 = (*light);
let _e511 = (*light);
let _e515 = (*light);
(*light) = ((_e510 * (vec3<f32>(1f, 1f, 1f) + (_e511 * 0.18f))) / (vec3<f32>(1f, 1f, 1f) + _e515));
let _e518 = (*light);
return pow(_e518, vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn btIn_f(d: ptr<function, f32>, px: ptr<function, f32>) -> f32 {
let _e509 = (*px);
let _e511 = (*px);
let _e512 = (*d);
return (1f - smoothstep(-(_e509), _e511, _e512));
}
fn btAir_f(c_6: ptr<function, vec3<f32>>, t: ptr<function, f32>) -> vec3<f32> {
let _e509 = (*c_6);
let _e510 = btLow;
let _e512 = btSunC;
let _e515 = (*t);
let _e519 = given.uSpace;
let _e524 = given.uOwn[2i];
let _e529 = btFog;
let _e531 = btFog;
return mix(_e509, ((_e510 * 0.9f) + (_e512 * 0.06f)), vec3((1f - exp((-(max(_e515, 0f)) * (((0.0025f + (0.003f * _e519)) * (1f - (0.8f * max(_e524, 0f)))) + ((0.036f * _e529) * _e531)))))));
}
fn btRing_f(q_1: ptr<function, vec2<f32>>) -> vec3<f32> {
let _e508 = (*q_1);
let _e509 = length(_e508);
let _e512 = given.uHits;
let _e515 = ((_e509 - 0.5f) - (2.6f * (1f - _e512)));
let _e519 = given.uKind[4i];
let _e521 = btLow;
let _e524 = btNight;
let _e530 = given.uOwn[7i];
return ((mix(_e519, vec3<f32>(1f, 0.95f, 0.85f), vec3<f32>(0.5f, 0.5f, 0.5f)) * (((vec3<f32>(0.35f, 0.35f, 0.35f) + (_e521 * 0.6f)) + vec3((0.4f * _e524))) + vec3((2f * max(_e530, 0f))))) * ((exp(((_e515 * -2.6f) * (_e515 * 2.6f))) * _e512) + (((0.6f * _e512) * _e512) * exp((-(_e509) * _e509)))));
}
fn noise_f(p_3: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_7: vec2<f32>;
var param_8: vec2<f32>;
var param_9: vec2<f32>;
var param_10: vec2<f32>;
let _e513 = (*p_3);
let _e514 = floor(_e513);
let _e515 = (*p_3);
let _e516 = fract(_e515);
f = ((_e516 * _e516) * (vec2<f32>(3f, 3f) - (_e516 * 2f)));
param_7 = _e514;
let _e521 = hash21_f((&param_7));
param_8 = (_e514 + vec2<f32>(1f, 0f));
let _e523 = hash21_f((&param_8));
let _e525 = f[0u];
param_9 = (_e514 + vec2<f32>(0f, 1f));
let _e528 = hash21_f((&param_9));
param_10 = (_e514 + vec2<f32>(1f, 1f));
let _e530 = hash21_f((&param_10));
let _e531 = f[0u];
let _e534 = f[1u];
return mix(mix(_e521, _e523, _e525), mix(_e528, _e530, _e531), _e534);
}
fn btE_f(q_2: ptr<function, vec2<f32>>, px_1: ptr<function, f32>) -> vec2<f32> {
var param_11: vec2<f32>;
var param_12: vec2<f32>;
var h_1: vec2<f32>;
var param_13: vec2<f32>;
var phi_6788_: f32;
var phi_6787_: f32;
var phi_6786_: f32;
var phi_6785_: i32;
var phi_6792_: f32;
var phi_6791_: f32;
var phi_6790_: f32;
var local: f32;
var local_1: f32;
var local_2: f32;
var local_3: f32;
var local_4: f32;
var local_5: f32;
var local_6: f32;
let _e513 = (*q_2);
let _e515 = (*q_2);
param_11 = _e515;
let _e516 = noise_f((&param_11));
let _e517 = (*q_2);
param_12 = (_e517 + vec2<f32>(9f, 9f));
let _e519 = noise_f((&param_12));
(*q_2) = ((_e513 * 0.55f) + (vec2<f32>(_e516, _e519) * 0.25f));
let _e524 = given.uTime;
let _e531 = (*q_2);
(*q_2) = (_e531 + (vec2<f32>(sin((_e524 * 0.03f)), cos((_e524 * 0.023f))) * 0.3f));
let _e533 = (*q_2);
let _e534 = floor(_e533);
let _e535 = (*q_2);
phi_6788_ = 0f;
phi_6787_ = 9f;
phi_6786_ = 9f;
phi_6785_ = 0i;
loop {
let _e538 = phi_6788_;
let _e540 = phi_6787_;
let _e542 = phi_6786_;
let _e544 = phi_6785_;
local = _e542;
local_1 = _e540;
local_2 = _e538;
local_3 = _e538;
if (_e544 < 9i) {
let _e558 = vec2<f32>((f32((_e544 - (i32(floor((f32(_e544) / f32(3i)))) * 3i))) - 1f), (f32((_e544 / 3i)) - 1f));
param_13 = (_e534 + _e558);
let _e560 = hash22_f((&param_13));
h_1 = _e560;
let _e564 = (((_e558 + vec2<f32>(0.15f, 0.15f)) + (_e560 * 0.7f)) - (_e535 - _e534));
let _e565 = dot(_e564, _e564);
if (_e565 < _e540) {
let _e568 = h_1[0u];
phi_6792_ = _e568;
phi_6791_ = _e565;
phi_6790_ = _e540;
} else {
phi_6792_ = _e538;
phi_6791_ = _e540;
phi_6790_ = min(_e542, _e565);
}
let _e571 = phi_6792_;
let _e573 = phi_6791_;
let _e575 = phi_6790_;
local_4 = _e571;
local_5 = _e573;
local_6 = _e575;
continue;
} else {
break;
}
continuing {
let _e613 = local_4;
phi_6788_ = _e613;
let _e616 = local_5;
phi_6787_ = _e616;
let _e619 = local_6;
phi_6786_ = _e619;
phi_6785_ = (_e544 + 1i);
}
}
let _e578 = local;
let _e581 = local_1;
let _e583 = (sqrt(_e578) - sqrt(_e581));
let _e584 = (*px_1);
let _e587 = (*px_1);
let _e593 = given.uOwn[7i];
let _e598 = local_2;
let _e603 = local_3;
return vec2<f32>((smoothstep((0.1f - (_e584 * 0.5f)), (0.2f + (_e587 * 0.5f)), _e583) * step((1f - (0.96f * max(_e593, 0f))), (_e598 + 0.02f))), ((0.6f + (0.4f * _e603)) * (0.75f + (0.25f * smoothstep(0.1f, 0.35f, _e583)))));
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_428_: bool;
var phi_435_: bool;
var phi_442_: bool;
let _e509 = (*uv)[0u];
let _e510 = (_e509 < 0f);
phi_428_ = _e510;
if !(_e510) {
let _e512 = (*uv)[0u];
phi_428_ = (_e512 > 1f);
}
let _e515 = phi_428_;
phi_435_ = _e515;
if !(_e515) {
let _e518 = (*uv)[1u];
phi_435_ = (_e518 < 0f);
}
let _e521 = phi_435_;
phi_442_ = _e521;
if !(_e521) {
let _e524 = (*uv)[1u];
phi_442_ = (_e524 > 1f);
}
let _e527 = phi_442_;
if _e527 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e528 = (*uv);
let _e529 = textureSample(uMapT, uMapS, _e528);
return _e529;
}
fn btTint_f(x_1: ptr<function, f32>) -> vec3<f32> {
var uv_1: vec2<f32>;
var param_14: vec2<f32>;
var param_15: f32;
var param_16: f32;
var param_17: f32;
let _e513 = (*x_1);
let _e516 = btDown;
let _e517 = vec2<f32>(((_e513 * 0.56179774f) + 0.5f), _e516);
uv_1 = _e517;
param_14 = _e517;
let _e518 = piece_f((&param_14));
let _e520 = btNight;
let _e524 = uv_1[0u];
let _e527 = btNight;
param_15 = (0.94f - (0.3f * _e527));
param_16 = 1f;
let _e530 = uv_1[0u];
param_17 = _e530;
let _e531 = btFall_f((&param_15), (&param_16), (&param_17));
let _e534 = given.uEnergy;
return (((_e518.xyz * smoothstep(0f, (0.06f + (0.3f * _e520)), _e524)) * _e531) * (0.4f + (0.4f * _e534)));
}
fn btWallX_f(z: ptr<function, f32>) -> f32 {
let _e508 = (*z);
return (-9.84f + (0.105f * _e508));
}
fn btShade_f(P: ptr<function, vec3<f32>>) -> f32 {
var param_18: f32;
let _e511 = given.uOwn[6i];
let _e512 = max(_e511, 0f);
let _e515 = (*P)[0u];
let _e517 = (*P)[2u];
param_18 = _e517;
let _e518 = btWallX_f((&param_18));
let _e521 = (*P)[1u];
let _e524 = btSun[0u];
let _e527 = btSun[1u];
return (_e512 + ((1f - _e512) * smoothstep(-1.1f, 1.7f, ((_e515 - _e518) + (((5f - _e521) * _e524) / _e527)))));
}
fn btTop_f(u: ptr<function, f32>) -> f32 {
let _e508 = (*u);
let _e510 = (*u);
let _e513 = (*u);
return ((0.9f + ((0.26f * _e508) * _e510)) + (0.12f * _e513));
}
fn btHull_f(q_3: ptr<function, vec3<f32>>, house: ptr<function, bool>) -> f32 {
var param_19: f32;
var w: vec3<f32>;
var phi_6805_: f32;
var phi_2458_: bool;
var phi_6809_: f32;
var phi_6808_: f32;
let _e512 = (*q_3)[0u];
let _e513 = (_e512 * 0.37037036f);
let _e515 = (*q_3)[2u];
param_19 = _e513;
let _e517 = btTop_f((&param_19));
let _e520 = clamp(((_e513 + 0.1f) * 0.9090909f), 0f, 1f);
let _e524 = clamp((((_e512 * -0.37037036f) - 0.1f) * 1.1111112f), 0f, 1f);
let _e525 = (_e520 * _e520);
let _e528 = (((0.62f * _e525) * _e525) * _e525);
let _e530 = (*q_3)[1u];
let _e534 = clamp(((_e530 - _e528) / (_e517 - _e528)), 0f, 1f);
let _e535 = btBeam;
let _e557 = (abs(_e515) - (((_e535 * (1f - (_e525 * (0.35f + (0.65f * _e520))))) * (1f - ((0.36f * _e524) * _e524))) * (sqrt(((_e534 * (1.5f - (0.5f * _e534))) + 0.001f)) * mix(1f, (0.45f + (0.55f * _e534)), max(_e520, (_e524 * 0.8f))))));
let _e558 = (*q_3)[1u];
let _e561 = (*q_3)[1u];
let _e563 = (*q_3)[0u];
let _e568 = max(max(_e557, (_e558 - _e517)), max((_e528 - _e561), (abs((_e563 - 0.02f)) - 2.64f)));
let _e570 = (*house);
if _e570 {
phi_6805_ = (_e517 - 0.14f);
} else {
phi_6805_ = 0.42f;
}
let _e573 = phi_6805_;
let _e574 = (*q_3)[1u];
let _e577 = (*q_3)[0u];
let _e580 = max(max((_e557 + 0.07f), (_e573 - _e574)), (-2.5f - _e577));
let _e581 = (_e580 < 0.03f);
phi_2458_ = _e581;
if _e581 {
phi_2458_ = (-(_e580) > (_e568 - 0.004f));
}
let _e586 = phi_2458_;
btPart = select(0f, 1f, _e586);
let _e589 = max(_e568, -(_e580));
let _e590 = (*house);
phi_6808_ = _e589;
if _e590 {
let _e591 = (*q_3);
let _e594 = btBeam;
w = (abs((_e591 - vec3<f32>(-0.75f, 1.2f, 0f))) - vec3<f32>(0.62f, 0.62f, (0.42f * _e594)));
let _e599 = w[0u];
let _e601 = w[1u];
let _e603 = w[2u];
let _e605 = max(_e599, max(_e601, _e603));
phi_6809_ = _e589;
if (_e605 < _e589) {
btPart = 2f;
phi_6809_ = _e605;
}
let _e608 = phi_6809_;
phi_6808_ = _e608;
}
let _e610 = phi_6808_;
return (_e610 * 0.8f);
}
fn btPaint_f(P_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q_4: vec3<f32>;
var n: vec3<f32>;
var param_20: vec3<f32>;
var param_21: bool;
var nw: vec3<f32>;
var param_22: f32;
var param_23: vec2<f32>;
var param_24: f32;
var param_25: f32;
var param_26: f32;
var w_1: vec2<f32>;
var param_27: f32;
var param_28: f32;
var param_29: vec3<f32>;
var param_30: vec3<f32>;
var param_31: f32;
var phi_6825_: i32;
var phi_6834_: vec3<f32>;
var phi_6827_: vec3<f32>;
var phi_6828_: i32;
var phi_6826_: f32;
var phi_6832_: vec3<f32>;
var phi_6831_: vec3<f32>;
var phi_6830_: vec3<f32>;
var phi_6833_: vec3<f32>;
let _e524 = btCover;
if (_e524 <= 0f) {
return vec3<f32>(0f, 0f, 0f);
}
let _e526 = btWhich;
let _e527 = (_e526 == 0i);
let _e528 = btWhich;
let _e529 = (_e528 == 1i);
let _e530 = btQ;
q_4 = _e530;
n = vec3<f32>(0f, 0.00001f, 0f);
phi_6825_ = 0i;
loop {
let _e532 = phi_6825_;
if (_e532 < 5i) {
if (_e532 > 3i) {
phi_6834_ = vec3<f32>(0f, 0f, 0f);
} else {
let _e536 = (_e532 == 3i);
phi_6834_ = vec3<f32>(select(-1f, 1f, ((_e532 == 0i) || _e536)), select(-1f, 1f, (_e532 > 1i)), select(-1f, 1f, ((_e532 == 1i) || _e536)));
}
let _e546 = phi_6834_;
param_20 = (_e530 + (_e546 * 0.007f));
param_21 = _e527;
let _e549 = btHull_f((&param_20), (&param_21));
let _e551 = n;
n = (_e551 + (_e546 * _e549));
continue;
} else {
break;
}
continuing {
phi_6825_ = (_e532 + 1i);
}
}
let _e554 = n;
let _e555 = normalize(_e554);
n = _e555;
let _e556 = btWhich;
let _e558 = btM[_e556];
let _e559 = (_e558 * _e555);
nw = _e559;
let _e561 = q_4[0u];
let _e562 = (_e561 * 0.37037036f);
param_22 = _e562;
let _e563 = btTop_f((&param_22));
let _e565 = q_4[1u];
let _e572 = btWhich;
param_23 = ((_e530.xy * vec2<f32>(2.2f, 9f)) + vec2((f32(_e572) * 7f)));
let _e577 = noise_f((&param_23));
let _e578 = btPart;
if (_e578 < 0.5f) {
if _e527 {
phi_6827_ = vec3<f32>(0.03f, 0.085f, 0.16f);
} else {
phi_6827_ = select(vec3<f32>(0.06f, 0.18f, 0.13f), vec3<f32>(0.62f, 0.56f, 0.45f), vec3(_e529));
}
let _e583 = phi_6827_;
if _e527 {
phi_6828_ = 0i;
} else {
phi_6828_ = select(3i, 1i, _e529);
}
let _e586 = phi_6828_;
let _e589 = given.uKind[_e586];
let _e593 = vec3(_e529);
let _e597 = mix(select(vec3<f32>(0.28f, 0.07f, 0.04f), vec3<f32>(0.09f, 0.15f, 0.18f), _e593), (_e583 * mix(vec3<f32>(0.9f, 0.9f, 0.9f), (_e589 * 2f), vec3<f32>(0.4f, 0.4f, 0.4f))), vec3(smoothstep(-0.012f, 0.012f, ((_e565 - 0.36f) - ((_e561 * 0.018518519f) * _e562)))));
let _e600 = q_4[1u];
param_24 = 0f;
param_25 = 0.32f;
param_26 = (_e600 - (0.18f * _e577));
let _e603 = btFall_f((&param_24), (&param_25), (&param_26));
let _e608 = q_4[1u];
let _e613 = q_4[1u];
phi_6831_ = (mix(mix(_e597, ((_e597 * 0.4f) + vec3<f32>(0.03f, 0.04f, 0.02f)), vec3((0.8f * _e603))), select(vec3<f32>(0.78f, 0.73f, 0.64f), vec3<f32>(0.09f, 0.18f, 0.26f), _e593), vec3(smoothstep(-0.155f, -0.14f, (_e608 - _e563)))) * (0.74f + ((0.26f * smoothstep(0f, 0.14f, fract(((_e613 - ((_e561 * 0.04444444f) * _e562)) * 7.5f)))) * (0.75f + (0.5f * _e577)))));
} else {
let _e626 = btPart;
if (_e626 < 1.5f) {
let _e631 = q_4[1u];
phi_6832_ = (mix(vec3<f32>(0.22f, 0.15f, 0.09f), vec3<f32>(0.36f, 0.28f, 0.19f), vec3(_e577)) * (0.5f + (0.5f * smoothstep((_e563 - 0.5f), _e563, _e631))));
} else {
let _e637 = n[0u];
if (abs(_e637) > 0.5f) {
let _e641 = q_4[2u];
let _e642 = btBeam;
phi_6826_ = (_e641 / (0.42f * _e642));
} else {
let _e645 = q_4[0u];
phi_6826_ = ((_e645 + 0.75f) * 1.6129032f);
}
let _e649 = phi_6826_;
let _e650 = q_4[1u];
w_1 = (abs(vec2<f32>(_e649, (_e650 - 1.42f))) - vec2<f32>(0.42f, 0.15f));
let _e655 = q_4[1u];
let _e659 = btLow;
let _e662 = btNight;
let _e664 = given.uKeys;
let _e669 = w_1[0u];
let _e673 = w_1[1u];
param_27 = max((abs(_e669) - 0.3f), _e673);
param_28 = 0.015f;
let _e675 = btIn_f((&param_27), (&param_28));
let _e677 = n[1u];
phi_6832_ = mix(mix(vec3<f32>(0.78f, 0.73f, 0.64f), vec3<f32>(0.5f, 0.17f, 0.08f), vec3(smoothstep(1.66f, 1.7f, _e655))), ((vec3<f32>(0.04f, 0.04f, 0.04f) + (_e659 * 0.12f)) + (vec3<f32>(1.2f, 0.75f, 0.3f) * (_e662 + _e664))), vec3((_e675 * step(abs(_e677), 0.5f))));
}
let _e684 = phi_6832_;
phi_6831_ = _e684;
}
let _e686 = phi_6831_;
let _e687 = q_4[1u];
let _e690 = btPart;
phi_6830_ = _e686;
if ((_e687 > (_e563 - 0.035f)) && (_e690 < 1.5f)) {
phi_6830_ = vec3<f32>(0.45f, 0.32f, 0.2f);
}
let _e694 = phi_6830_;
let _e697 = given.uOwn[7i];
phi_6833_ = _e694;
if (_e697 > 0f) {
let _e701 = nw[1u];
phi_6833_ = mix(_e694, vec3<f32>(0.85f, 0.88f, 0.94f), vec3((max(_e697, 0f) * smoothstep(0.35f, 0.7f, (_e701 + (0.2f * _e577))))));
}
let _e709 = phi_6833_;
let _e710 = btSunC;
let _e711 = btSun;
let _e715 = (*P_1);
param_29 = _e715;
let _e716 = btShade_f((&param_29));
let _e720 = btLow;
let _e722 = nw[1u];
let _e727 = btHigh;
let _e728 = nw[1u];
let _e733 = btMud;
let _e734 = btSunC;
let _e737 = nw[1u];
param_30 = (_e709 * ((((((_e710 * clamp(dot(_e559, _e711), 0f, 1f)) * mix(0.3f, 1f, _e716)) * 1.15f) + (_e720 * (0.26f + (0.2f * _e722)))) + (_e727 * (0.18f + (0.1f * _e728)))) + (((_e733 * _e734) * 0.25f) * clamp((0.3f - _e737), 0f, 1f))));
let _e743 = btGone;
param_31 = _e743;
let _e744 = btAir_f((&param_30), (&param_31));
return _e744;
}
fn btMarch_f(ro: ptr<function, vec3<f32>>, rd: ptr<function, vec3<f32>>, tmax: ptr<function, f32>, steps: ptr<function, i32>) {
var n0_: vec3<f32>;
var k: vec3<f32>;
var param_32: vec3<f32>;
var param_33: bool;
var param_34: f32;
var param_35: f32;
var param_36: f32;
var phi_6810_: i32;
var phi_6814_: f32;
var phi_6812_: f32;
var phi_6811_: i32;
var phi_6820_: f32;
var phi_6824_: f32;
var phi_6821_: f32;
var phi_6819_: f32;
var phi_6818_: f32;
var local_7: f32;
var local_8: f32;
var local_9: f32;
phi_6810_ = 0i;
loop {
let _e519 = phi_6810_;
if (_e519 < 3i) {
let _e521 = btCover;
if (_e521 > 0.9f) {
break;
}
let _e523 = (*ro);
let _e525 = btO[_e519];
let _e528 = btM[_e519];
let _e531 = btS[_e519];
let _e533 = (((_e523 - _e525) * _e528) / vec3(_e531));
let _e534 = (*rd);
let _e535 = btM[_e519];
let _e537 = btS[_e519];
let _e539 = ((_e534 * _e535) / vec3(_e537));
let _e541 = (vec3<f32>(1f, 1f, 1f) / (_e539 + vec3<f32>(0.00001f, 0.00001f, 0.00001f)));
let _e542 = (_e519 == 0i);
let _e543 = select(0.65f, 0.93f, _e542);
n0_ = ((vec3<f32>(0f, _e543, 0f) - _e533) * _e541);
let _e549 = btBeam;
k = (abs(_e541) * vec3<f32>(2.78f, (_e543 + 0.03f), (1.05f * _e549)));
let _e554 = n0_[0u];
let _e556 = k[0u];
let _e559 = n0_[1u];
let _e561 = k[1u];
let _e565 = n0_[2u];
let _e567 = k[2u];
let _e570 = max(max(max((_e554 - _e556), (_e559 - _e561)), (_e565 - _e567)), 0f);
let _e571 = n0_[0u];
let _e572 = k[0u];
let _e574 = n0_[1u];
let _e575 = k[1u];
let _e578 = n0_[2u];
let _e579 = k[2u];
let _e582 = (*tmax);
phi_6814_ = 1000f;
phi_6812_ = _e570;
phi_6811_ = 0i;
phi_6820_ = _e570;
loop {
let _e585 = phi_6814_;
let _e587 = phi_6812_;
let _e589 = phi_6811_;
let _e591 = phi_6820_;
let _e592 = (*steps);
phi_6819_ = _e591;
phi_6818_ = _e585;
if ((_e589 < _e592) && (_e587 < min(min(min((_e571 + _e572), (_e574 + _e575)), (_e578 + _e579)), _e582))) {
param_32 = (_e533 + (_e539 * _e587));
param_33 = _e542;
let _e598 = btHull_f((&param_32), (&param_33));
let _e599 = btPx;
let _e602 = ((_e598 / _e599) / (_e587 + 0.01f));
phi_6824_ = _e585;
phi_6821_ = _e591;
if (_e602 < _e585) {
phi_6824_ = _e602;
phi_6821_ = _e587;
}
let _e605 = phi_6824_;
let _e607 = phi_6821_;
local_7 = _e605;
local_9 = _e607;
if (_e598 < 0.006f) {
phi_6819_ = _e607;
phi_6818_ = 0f;
break;
}
let _e609 = btS[_e519];
local_8 = (_e587 + (_e598 * _e609));
continue;
} else {
break;
}
continuing {
let _e626 = local_7;
phi_6814_ = _e626;
let _e629 = local_8;
phi_6812_ = _e629;
phi_6811_ = (_e589 + 1i);
let _e633 = local_9;
phi_6820_ = _e633;
}
}
let _e614 = phi_6819_;
let _e616 = phi_6818_;
param_34 = 0.15f;
param_35 = 1.4f;
param_36 = _e616;
let _e617 = btFall_f((&param_34), (&param_35), (&param_36));
let _e618 = btCover;
if (_e617 > _e618) {
btCover = _e617;
btGone = _e614;
btWhich = _e519;
btQ = (_e533 + (_e539 * _e614));
}
continue;
} else {
break;
}
continuing {
phi_6810_ = (_e519 + 1i);
}
}
return;
}
fn btLine_f(p_4: ptr<function, vec2<f32>>, a: ptr<function, vec2<f32>>, b: ptr<function, vec2<f32>>, w_2: ptr<function, f32>) -> f32 {
var param_37: f32;
var param_38: f32;
let _e513 = (*b);
let _e514 = (*a);
let _e515 = (_e513 - _e514);
let _e516 = (*p_4);
let _e517 = (*a);
let _e519 = (*p_4);
let _e520 = (*a);
let _e530 = (*w_2);
let _e534 = given.uRes[1u];
param_37 = (length(((_e516 - _e517) - (_e515 * clamp((dot((_e519 - _e520), _e515) / (dot(_e515, _e515) + 0.000001f)), 0f, 1f)))) - _e530);
param_38 = (0.8f / _e534);
let _e536 = btIn_f((&param_37), (&param_38));
return _e536;
}
fn btSee_f(P_2: ptr<function, vec3<f32>>) -> vec2<f32> {
let _e509 = (*P_2)[0u];
let _e511 = (*P_2)[1u];
let _e512 = btH;
let _e515 = btF;
let _e518 = (*P_2)[2u];
let _e522 = btHor;
return (((vec2<f32>(_e509, (_e511 - _e512)) * _e515) / vec2(max(_e518, 0.5f))) + _e522);
}
fn btRig_f(p_5: ptr<function, vec2<f32>>, pm: ptr<function, vec2<f32>>, low: ptr<function, bool>, mir: ptr<function, vec4<f32>>) -> vec4<f32> {
var g: vec3<f32>;
var param_39: vec3<f32>;
var param_40: vec3<f32>;
var h_2: vec4<f32>;
var param_41: vec3<f32>;
var param_42: vec2<f32>;
var param_43: vec2<f32>;
var param_44: vec2<f32>;
var param_45: f32;
var param_46: vec3<f32>;
var param_47: f32;
var param_48: vec2<f32>;
var param_49: vec2<f32>;
var param_50: vec2<f32>;
var param_51: f32;
var param_52: f32;
var param_53: f32;
var param_54: f32;
var phi_6837_: vec4<f32>;
var phi_6836_: i32;
var phi_6838_: vec2<f32>;
var phi_6842_: vec4<f32>;
var local_10: vec4<f32>;
var local_11: vec4<f32>;
(*mir) = vec4<f32>(0f, 0f, 0f, 0f);
phi_6837_ = vec4<f32>(0f, 0f, 0f, 0f);
phi_6836_ = 0i;
loop {
let _e530 = phi_6837_;
let _e532 = phi_6836_;
local_10 = _e530;
let _e533 = (*low);
if (_e532 < select(2i, 4i, _e533)) {
let _e536 = (_e532 & 1i);
let _e539 = btM[_e536][0];
let _e541 = btS[_e536];
let _e542 = (_e539 * _e541);
let _e545 = btM[_e536][1];
let _e546 = btS[_e536];
let _e547 = (_e545 * _e546);
let _e549 = btO[_e536];
let _e550 = (_e536 == 0i);
let _e553 = (_e549 + (_e542 * select(0.5f, 0.75f, _e550)));
let _e556 = (_e553 + (_e547 * select(4.7f, 3.9f, _e550)));
g = _e556;
param_39 = (_e553 + (_e547 * 0.8f));
let _e559 = btSee_f((&param_39));
param_40 = _e556;
let _e560 = btSee_f((&param_40));
let _e561 = (_e532 < 2i);
if _e561 {
let _e562 = (*p_5);
phi_6838_ = _e562;
} else {
let _e564 = (*pm)[0u];
let _e566 = btHor[1u];
let _e567 = btW;
let _e568 = btH;
let _e570 = btF;
let _e574 = btO[_e536][2u];
let _e579 = (*pm)[1u];
phi_6838_ = vec2<f32>(_e564, ((2f * (_e566 + (((_e567 - _e568) * _e570) / _e574))) - _e579));
}
let _e583 = phi_6838_;
let _e588 = g[2u];
let _e589 = (length((_e583 - mix(_e559, _e560, vec2<f32>(0.72f, 0.72f)))) * _e588);
let _e591 = given.uKeys;
let _e592 = btNight;
let _e594 = (_e591 + (0.9f * _e592));
let _e595 = (*mir);
let _e598 = btLow;
let _e599 = (_e598 * 0.07f);
let _e604 = btO[_e536];
param_41 = ((_e604 + (_e542 * 2.6f)) + (_e547 * 1.2f));
let _e609 = btSee_f((&param_41));
param_42 = _e583;
param_43 = _e560;
param_44 = _e609;
param_45 = 0f;
let _e610 = btLine_f((&param_42), (&param_43), (&param_44), (&param_45));
let _e612 = mix(select(_e595, _e530, vec4(_e561)), vec4<f32>(_e599.x, _e599.y, _e599.z, 1f), vec4(_e610));
h_2 = _e612;
let _e613 = btLow;
let _e614 = btSunC;
param_46 = (vec3<f32>(0.2f, 0.14f, 0.08f) * (_e613 + _e614));
let _e617 = g[2u];
param_47 = _e617;
let _e618 = btAir_f((&param_46), (&param_47));
let _e623 = btF;
let _e625 = g[2u];
param_48 = _e583;
param_49 = _e559;
param_50 = _e560;
param_51 = ((0.055f * _e623) / _e625);
let _e627 = btLine_f((&param_48), (&param_49), (&param_50), (&param_51));
let _e629 = mix(_e612, vec4<f32>(_e618.x, _e618.y, _e618.z, 1f), vec4(_e627));
h_2 = _e629;
let _e631 = (vec3<f32>(1f, 0.72f, 0.36f) * (0.3f + _e594));
param_52 = 0.1f;
param_53 = 0.17f;
param_54 = _e589;
let _e636 = btFall_f((&param_52), (&param_53), (&param_54));
let _e638 = mix(_e629, vec4<f32>(_e631.x, _e631.y, _e631.z, 1f), vec4(_e636));
h_2 = _e638;
let _e645 = (_e638.xyz + ((vec3<f32>(0.5f, 0.3f, 0.12f) * _e594) * exp((_e589 * -2.2f))));
h_2[0u] = _e645.x;
h_2[1u] = _e645.y;
h_2[2u] = _e645.z;
if _e561 {
let _e652 = h_2;
phi_6842_ = _e652;
} else {
let _e653 = h_2;
(*mir) = _e653;
phi_6842_ = _e530;
}
let _e655 = phi_6842_;
local_11 = _e655;
continue;
} else {
break;
}
continuing {
let _e661 = local_11;
phi_6837_ = _e661;
phi_6836_ = (_e532 + 1i);
}
}
let _e658 = local_10;
return _e658;
}
fn btFine_f(px_2: ptr<function, f32>, size: ptr<function, f32>) -> f32 {
let _e509 = (*px_2);
let _e510 = (*size);
return (1f - smoothstep(0.18f, 0.55f, (_e509 / _e510)));
}
fn hash11_f(n_1: ptr<function, f32>) -> f32 {
let _e508 = (*n_1);
return fract((sin((_e508 * 127.1f)) * 43758.547f));
}
fn btStone_f(q_5: ptr<function, vec2<f32>>, px_3: ptr<function, f32>) -> vec3<f32> {
var param_55: f32;
var param_56: vec2<f32>;
var f_1: vec2<f32>;
var param_57: f32;
var param_58: f32;
var param_59: vec2<f32>;
let _e516 = (*q_5)[1u];
let _e518 = floor((_e516 * 1.6129032f));
let _e520 = (*q_5)[0u];
param_55 = (_e518 + 3f);
let _e522 = hash11_f((&param_55));
let _e525 = ((_e520 + (_e522 * 1.3f)) * 0.6896551f);
let _e526 = (*q_5);
param_56 = (_e526 * vec2<f32>(2f, 4f));
let _e528 = noise_f((&param_56));
let _e531 = (*q_5)[1u];
f_1 = vec2<f32>((fract(_e525) * 1.45f), (fract((_e531 * 1.6129032f)) * 0.62f));
let _e537 = f_1[0u];
let _e538 = f_1[0u];
let _e542 = f_1[1u];
let _e543 = f_1[1u];
let _e547 = (*px_3);
param_57 = _e547;
param_58 = 0.5f;
let _e548 = btFine_f((&param_57), (&param_58));
param_59 = vec2<f32>(floor(_e525), _e518);
let _e551 = hash21_f((&param_59));
let _e555 = (*px_3);
let _e565 = (*q_5)[0u];
let _e571 = ((2.05f + (0.12f * sin((_e565 * 0.7f)))) + (0.45f * _e528));
let _e572 = btRock;
let _e578 = (*q_5)[1u];
return mix(((mix(vec3<f32>(0.3f, 0.29f, 0.285f), vec3<f32>(0.44f, 0.405f, 0.36f), vec3(mix(0.5f, _e551, _e548))) * (mix(0.9f, (0.4f + (0.6f * smoothstep(0f, (0.035f + _e555), min(min(_e537, (1.45f - _e538)), min(_e542, (0.62f - _e543)))))), _e548) * (0.72f + (0.5f * _e528)))) * _e572), mix(vec3<f32>(0.03f, 0.04f, 0.02f), vec3<f32>(0.1f, 0.1f, 0.035f), vec3(_e528)), vec3((0.94f * (1f - smoothstep((_e571 - 0.25f), (_e571 + 0.1f), _e578)))));
}
fn btG_f(q_6: ptr<function, vec2<f32>>, px_4: ptr<function, f32>) -> vec4<f32> {
var param_60: f32;
var g_1: vec2<f32>;
var param_61: vec2<f32>;
var param_62: f32;
var param_63: f32;
var param_64: f32;
var param_65: f32;
var param_66: f32;
var param_67: f32;
let _e519 = (*q_6)[0u];
let _e521 = floor((_e519 * 0.32258067f));
let _e522 = (*q_6)[0u];
let _e525 = (_e522 - ((_e521 + 0.5f) * 3.1f));
let _e526 = abs(_e525);
param_60 = (_e521 + 2f);
let _e528 = hash11_f((&param_60));
let _e533 = given.uOwn[6i];
let _e535 = max(-(_e533), 0f);
let _e536 = ((2.3f + (2.4f * _e528)) * _e535);
let _e541 = (_e536 + ((1.5f * _e535) * (1f - (_e526 * 0.64516133f))));
let _e543 = (*q_6)[1u];
let _e544 = (_e543 * 0.8333333f);
g_1 = (abs(vec2<f32>((_e526 - 0.62f), ((fract(_e544) - 0.5f) * 1.2f))) - vec2<f32>(0.24f, 0.34f));
let _e559 = given.uKind[i32((_e521 - (floor((_e521 / 5f)) * 5f)))];
let _e562 = btLow;
let _e564 = btSunC;
param_61 = vec2<f32>(((_e521 * 2f) + step(0f, _e525)), floor(_e544));
let _e573 = hash21_f((&param_61));
let _e576 = g_1[0u];
let _e578 = g_1[1u];
param_62 = max(_e576, _e578);
let _e580 = (*px_4);
param_63 = _e580;
let _e581 = btIn_f((&param_62), (&param_63));
let _e582 = (*q_6)[1u];
let _e585 = btHigh;
let _e589 = btNight;
let _e592 = given.uKeys;
let _e600 = given.uOwn[7i];
let _e604 = btLow;
let _e606 = btSunC;
let _e610 = (*q_6)[1u];
param_64 = ((_e541 - _e610) - 0.3f);
let _e613 = (*px_4);
param_65 = _e613;
let _e614 = btIn_f((&param_64), (&param_65));
let _e616 = mix(mix((mix(vec3<f32>(0.62f, 0.57f, 0.5f), (_e559 * 1.7f), vec3<f32>(0.6f, 0.6f, 0.6f)) * ((_e562 * 0.6f) + (_e564 * 0.3f))), ((vec3<f32>(0.03f, 0.03f, 0.03f) + (_e585 * 0.15f)) + ((vec3<f32>(1.3f, 0.8f, 0.34f) * step(0.45f, _e573)) * ((_e589 + 0.25f) + _e592))), vec3((_e581 * step(_e582, _e536)))), (mix(vec3<f32>(0.16f, 0.06f, 0.04f), vec3<f32>(0.8f, 0.85f, 0.9f), vec3(max(_e600, 0f))) * ((_e604 * 0.8f) + (_e606 * 0.2f))), vec3(_e614));
let _e617 = (*q_6)[1u];
param_66 = (_e617 - _e541);
let _e619 = (*px_4);
param_67 = _e619;
let _e620 = btIn_f((&param_66), (&param_67));
return vec4<f32>(_e616.x, _e616.y, _e616.z, _e620);
}
fn btSky_f(rd_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var param_68: f32;
var param_69: f32;
var param_70: f32;
var q_7: vec2<f32>;
var param_71: vec2<f32>;
var phi_6784_: vec3<f32>;
let _e514 = (*rd_1)[1u];
let _e515 = max(_e514, 0f);
let _e516 = (*rd_1);
let _e517 = btSun;
let _e519 = clamp(dot(_e516, _e517), 0f, 1f);
let _e520 = btLow;
let _e521 = btHigh;
let _e525 = btSunC;
let _e528 = (((0.42f * _e519) * _e519) * _e519);
let _e534 = (mix(_e520, _e521, vec3(smoothstep(0f, 0.4f, _e515))) + (_e525 * (_e519 * (_e528 + 0.06f))));
let _e537 = given.uOwn[7i];
phi_6784_ = _e534;
if (_e537 < 0f) {
let _e539 = (*rd_1);
let _e540 = btSun;
let _e542 = length((_e539 - _e540));
let _e543 = btSunC;
param_68 = 0.036f;
param_69 = 0.04f;
param_70 = _e542;
let _e547 = btFall_f((&param_68), (&param_69), (&param_70));
phi_6784_ = (_e534 + ((_e543 * max(-(_e537), 0f)) * ((2.5f * _e547) + (0.5f * exp((_e542 * -7f))))));
}
let _e557 = phi_6784_;
let _e559 = (*rd_1)[0u];
let _e564 = vec2<f32>((_e559 / (_e515 + 0.22f)), (0.55f / (_e515 + 0.16f)));
q_7 = _e564;
let _e567 = given.uTime;
param_71 = ((_e564 * vec2<f32>(1.1f, 2.8f)) + vec2<f32>((_e567 * 0.006f), 3f));
let _e571 = noise_f((&param_71));
let _e573 = q_7[0u];
let _e576 = q_7[1u];
let _e584 = btLow;
let _e586 = btSunC;
let _e589 = btFog;
return mix(_e557, ((_e584 * 1.05f) + (_e586 * 0.06f)), vec3(((((1f - _e589) * smoothstep(0.45f, 1f, (_e571 + (0.3f * sin((((_e573 * 3f) + (_e576 * 9f)) + (5f * _e571))))))) * smoothstep(0f, 0.12f, _e515)) * 0.65f)));
}
fn btWallT_f(ro_1: ptr<function, vec3<f32>>, rd_2: ptr<function, vec3<f32>>) -> vec2<f32> {
var param_72: f32;
let _e511 = (*ro_1)[2u];
param_72 = _e511;
let _e512 = btWallX_f((&param_72));
let _e514 = (*ro_1)[0u];
let _e517 = (*rd_2)[0u];
let _e519 = (*rd_2)[2u];
let _e524 = (*ro_1)[0u];
let _e527 = (*ro_1)[2u];
let _e529 = (*rd_2)[2u];
let _e530 = (*rd_2)[0u];
return vec2<f32>(((_e512 - _e514) / min((_e517 - (0.105f * _e519)), -0.0001f)), (((50f - (0.08f * _e524)) - _e527) / max((_e529 + (0.08f * _e530)), 0.001f)));
}
fn btFar_f(ro_2: ptr<function, vec3<f32>>, rd_3: ptr<function, vec3<f32>>) -> vec3<f32> {
var tt: vec2<f32>;
var param_73: vec3<f32>;
var param_74: vec3<f32>;
var px_5: vec2<f32>;
var q_8: vec3<f32>;
var r_1: vec3<f32>;
var param_75: vec3<f32>;
var param_76: f32;
var param_77: f32;
var param_78: f32;
var param_79: f32;
var param_80: f32;
var param_81: f32;
var param_82: f32;
var param_83: f32;
var l: vec2<f32>;
var param_84: vec3<f32>;
var param_85: f32;
var param_86: vec2<f32>;
var param_87: f32;
var param_88: f32;
var param_89: vec3<f32>;
var param_90: f32;
var param_91: f32;
var param_92: f32;
var param_93: vec3<f32>;
var param_94: f32;
var param_95: vec2<f32>;
var param_96: f32;
var param_97: f32;
var hs: vec4<f32>;
var param_98: vec2<f32>;
var param_99: f32;
var param_100: vec3<f32>;
var param_101: f32;
var param_102: vec2<f32>;
var param_103: f32;
var param_104: vec3<f32>;
var param_105: f32;
var param_106: f32;
var param_107: f32;
var param_108: vec3<f32>;
var param_109: f32;
var param_110: f32;
var param_111: f32;
var param_112: f32;
var param_113: f32;
var param_114: vec3<f32>;
var param_115: f32;
var param_116: f32;
var param_117: f32;
var k_1: vec3<f32>;
var param_118: vec2<f32>;
var param_119: f32;
var param_120: vec2<f32>;
var param_121: f32;
var param_122: f32;
var param_123: f32;
var param_124: vec2<f32>;
var param_125: f32;
var param_126: f32;
var param_127: f32;
var param_128: f32;
var param_129: f32;
var param_130: f32;
var param_131: f32;
var param_132: f32;
var param_133: vec3<f32>;
var param_134: f32;
var phi_6793_: vec3<f32>;
var phi_6794_: vec3<f32>;
var phi_6795_: vec3<f32>;
var phi_6796_: vec3<f32>;
var phi_6797_: vec3<f32>;
var phi_6798_: vec2<f32>;
var phi_6799_: vec3<f32>;
let _e578 = (*ro_2);
param_73 = _e578;
let _e579 = (*rd_3);
param_74 = _e579;
let _e580 = btWallT_f((&param_73), (&param_74));
tt = _e580;
let _e583 = btPx;
px_5 = (max(abs(_e580), vec2<f32>(0.1f, 0.1f)) * _e583);
let _e585 = (*ro_2);
let _e586 = (*rd_3);
let _e588 = tt[0u];
let _e590 = (_e585 + (_e586 * _e588));
q_8 = _e590;
let _e591 = (*ro_2);
let _e592 = (*rd_3);
let _e594 = tt[1u];
let _e596 = (_e591 + (_e592 * _e594));
r_1 = _e596;
let _e597 = btSunC;
let _e599 = btLow;
let _e601 = ((_e597 * 0.5f) + (_e599 * 0.45f));
let _e602 = (*rd_3);
param_75 = _e602;
let _e603 = btSky_f((&param_75));
let _e604 = tt[0u];
let _e607 = q_8[1u];
let _e611 = given.uOwn[6i];
let _e612 = max(_e611, 0f);
let _e613 = (7f * _e612);
param_76 = ((_e607 - 5f) + _e613);
let _e616 = px_5[0u];
param_77 = _e616;
let _e617 = btIn_f((&param_76), (&param_77));
let _e620 = q_8[2u];
let _e622 = px_5[0u];
param_78 = (_e620 - 46f);
param_79 = (3f * _e622);
let _e624 = btIn_f((&param_78), (&param_79));
let _e625 = ((step(0f, _e604) * _e617) * _e624);
let _e626 = tt[1u];
let _e629 = r_1[0u];
param_80 = (1.6f - _e629);
let _e632 = px_5[1u];
param_81 = _e632;
let _e633 = btIn_f((&param_80), (&param_81));
let _e636 = r_1[1u];
let _e638 = (6.7f * _e612);
param_82 = ((_e636 - 4.7f) + _e638);
let _e640 = px_5[1u];
param_83 = _e640;
let _e641 = btIn_f((&param_82), (&param_83));
let _e644 = (*ro_2)[2u];
let _e647 = (*rd_3)[2u];
let _e649 = ((46f - _e644) / max(_e647, 0.001f));
let _e651 = btPx;
let _e652 = (abs(_e649) * _e651);
let _e653 = (*ro_2);
let _e654 = (*rd_3);
l = ((_e653 + (_e654 * _e649)).xy - vec2<f32>((-6.1f + (12f * _e612)), (5f - (3.9f * _e612))));
phi_6793_ = _e603;
if (_e611 > 0f) {
let _e665 = btLow;
param_84 = (_e665 * 0.4f);
param_85 = 70f;
let _e667 = btAir_f((&param_84), (&param_85));
let _e669 = (*rd_3)[1u];
let _e670 = (*rd_3);
param_86 = (_e670.xx * 5f);
let _e673 = noise_f((&param_86));
param_87 = (_e669 - (0.04f * _e673));
param_88 = 0.003f;
let _e676 = btIn_f((&param_87), (&param_88));
let _e680 = btMud;
let _e682 = btLow;
param_89 = ((_e680 * 0.35f) * _e682);
param_90 = _e649;
let _e684 = btAir_f((&param_89), (&param_90));
let _e686 = l[1u];
let _e688 = l[0u];
let _e690 = l[0u];
param_91 = ((_e686 - (1.5f * exp(((-(_e688) * _e690) * 0.06f)))) + 1.2f);
param_92 = _e652;
let _e697 = btIn_f((&param_91), (&param_92));
phi_6793_ = mix(mix(_e603, _e667, vec3((_e612 * _e676))), _e684, vec3((_e612 * _e697)));
}
let _e702 = phi_6793_;
phi_6794_ = _e702;
if (_e611 < 0f) {
let _e704 = btLow;
let _e707 = given.uOwn[7i];
param_93 = (_e704 * (0.5f + (0.2f * max(_e707, 0f))));
param_94 = 34f;
let _e712 = btAir_f((&param_93), (&param_94));
let _e716 = (*rd_3)[1u];
let _e718 = (*rd_3);
param_95 = ((_e718.xx * 2.2f) + vec2<f32>(4f, 4f));
let _e722 = noise_f((&param_95));
param_96 = ((_e716 - 0.1f) - (0.2f * _e722));
param_97 = 0.004f;
let _e725 = btIn_f((&param_96), (&param_97));
let _e729 = q_8[2u];
let _e731 = r_1[0u];
let _e733 = r_1[1u];
param_98 = vec2<f32>((_e731 - 1.6f), (_e733 - 4.7f));
let _e736 = px_5[1u];
param_99 = _e736;
let _e737 = btG_f((&param_98), (&param_99));
hs = _e737;
param_100 = _e737.xyz;
let _e739 = tt[1u];
param_101 = _e739;
let _e740 = btAir_f((&param_100), (&param_101));
let _e742 = hs[3u];
let _e743 = r_1[0u];
let _e746 = r_1[1u];
let _e751 = q_8[1u];
let _e754 = px_5[0u];
param_102 = vec2<f32>((_e729 + 1f), (_e751 - 5f));
param_103 = (_e754 * 1.6f);
let _e756 = btG_f((&param_102), (&param_103));
hs = _e756;
param_104 = _e756.xyz;
let _e758 = tt[0u];
param_105 = _e758;
let _e759 = btAir_f((&param_104), (&param_105));
let _e760 = hs[3u];
let _e761 = tt[0u];
let _e768 = q_8[1u];
phi_6794_ = mix(mix(mix(_e702, _e712, vec3((max(-(_e611), 0f) * _e725))), _e740, vec3(((_e742 * step(1.6f, _e743)) * step(4.6f, _e746)))), _e759, vec3((((_e760 * step(0f, _e761)) * step(abs((_e729 + -17.6f)), 18.6f)) * step(4.9f, _e768))));
}
let _e774 = phi_6794_;
let _e776 = l[1u];
param_106 = (abs((_e776 - 2.1f)) - 0.45f);
param_107 = _e652;
let _e780 = btIn_f((&param_106), (&param_107));
let _e783 = btLow;
let _e785 = btSunC;
let _e788 = l[0u];
param_108 = (mix(vec3<f32>(0.85f, 0.82f, 0.76f), vec3<f32>(0.6f, 0.16f, 0.1f), vec3(_e780)) * ((_e783 * 0.35f) + ((_e785 * 0.55f) * clamp((0.45f - (0.7f * _e788)), 0f, 1f))));
param_109 = _e649;
let _e795 = btAir_f((&param_108), (&param_109));
let _e796 = l[0u];
let _e798 = l[1u];
let _e803 = l[1u];
param_110 = max((abs(_e796) - mix(0.95f, 0.66f, clamp((_e798 * 0.29411763f), 0f, 1f))), (_e803 - 3.4f));
param_111 = _e652;
let _e806 = btIn_f((&param_110), (&param_111));
let _e809 = btNight;
let _e813 = given.uKeys;
let _e817 = l[0u];
let _e819 = l[1u];
param_112 = (max(abs(_e817), abs((_e819 - 4f))) - 0.45f);
param_113 = _e652;
let _e824 = btIn_f((&param_112), (&param_113));
param_114 = (_e601 * 0.07f);
param_115 = _e649;
let _e828 = btAir_f((&param_114), (&param_115));
let _e829 = l[0u];
let _e832 = l[1u];
let _e837 = l[0u];
let _e839 = l[1u];
let _e842 = l[1u];
param_116 = min(max((abs(_e829) - 0.9f), (abs((_e832 - 3.5f)) - 0.1f)), max(((abs(_e837) + _e839) - 4.95f), (4.4f - _e842)));
param_117 = _e652;
let _e846 = btIn_f((&param_116), (&param_117));
let _e849 = l[1u];
l[1u] = (_e849 - 4f);
let _e851 = btNight;
let _e856 = l;
let _e857 = dot(_e856, _e856);
let _e863 = (_e625 > 0f);
if _e863 {
let _e864 = q_8[1u];
let _e867 = px_5[0u];
let _e868 = tt[0u];
phi_6795_ = vec3<f32>(((_e864 - 4.86f) + _e613), _e867, _e868);
} else {
let _e870 = r_1[1u];
let _e873 = px_5[1u];
let _e874 = tt[1u];
phi_6795_ = vec3<f32>(((_e870 - 4.56f) + _e638), _e873, _e874);
}
let _e877 = phi_6795_;
k_1 = _e877;
if _e863 {
let _e878 = px_5[0u];
param_118 = _e590.zy;
param_119 = (_e878 * 2f);
let _e881 = btStone_f((&param_118), (&param_119));
let _e882 = btLow;
let _e884 = btSunC;
phi_6796_ = (_e881 * ((_e882 * 0.34f) + (_e884 * 0.06f)));
} else {
param_120 = _e596.xy;
let _e889 = px_5[1u];
param_121 = _e889;
let _e890 = btStone_f((&param_120), (&param_121));
phi_6796_ = (_e890 * _e601);
}
let _e893 = phi_6796_;
if _e863 {
let _e894 = btLow;
let _e896 = btSunC;
phi_6797_ = ((_e894 * 0.26f) + (_e896 * 0.18f));
} else {
phi_6797_ = (_e601 * 0.5f);
}
let _e901 = phi_6797_;
let _e903 = k_1[0u];
param_122 = (abs(_e903) - 0.14f);
let _e907 = k_1[1u];
param_123 = _e907;
let _e908 = btIn_f((&param_122), (&param_123));
let _e911 = mix(_e893, _e901, vec3((0.8f * _e908)));
let _e914 = given.uOwn[7i];
phi_6799_ = _e911;
if (_e914 > 0f) {
let _e916 = btLow;
let _e918 = btSunC;
let _e923 = k_1[0u];
if _e863 {
phi_6798_ = _e590.zz;
} else {
phi_6798_ = _e596.xx;
}
let _e929 = phi_6798_;
param_124 = _e929;
let _e930 = noise_f((&param_124));
param_125 = ((-0.1f - _e923) - (0.5f * _e930));
let _e933 = k_1[1u];
param_126 = _e933;
let _e934 = btIn_f((&param_125), (&param_126));
phi_6799_ = mix(_e911, (vec3<f32>(0.85f, 0.9f, 1f) * ((_e916 * 0.75f) + (_e918 * 0.15f))), vec3((max(_e914, 0f) * _e934)));
}
let _e939 = phi_6799_;
let _e940 = q_8[2u];
let _e942 = px_5[0u];
let _e943 = (_e942 * 2.5f);
let _e944 = q_8[1u];
param_127 = ((abs((fract((_e944 * 2.5f)) - 0.5f)) * 0.4f) - 0.1f);
let _e951 = px_5[0u];
param_128 = _e951;
let _e952 = btIn_f((&param_127), (&param_128));
param_129 = (abs((_e940 + -19.1f)) - 0.18f);
param_130 = _e943;
let _e956 = btIn_f((&param_129), (&param_130));
let _e958 = btLow;
let _e962 = q_8[1u];
let _e970 = q_8[1u];
param_131 = max((abs((_e940 - 19.2f)) - 0.38f), ((abs((_e970 - 2.35f)) - 2.25f) * 2.5f));
param_132 = _e943;
let _e976 = btIn_f((&param_131), (&param_132));
param_133 = mix(_e939, ((_e958 * mix(vec3<f32>(0.75f, 0.72f, 0.63f), vec3<f32>(0.03f, 0.03f, 0.03f), vec3((_e952 * _e956)))) * mix(vec3<f32>(0.3f, 0.34f, 0.2f), vec3<f32>(1f, 1f, 1f), vec3(smoothstep(1.6f, 2.15f, _e962)))), vec3((select(0f, 1f, _e863) * _e976)));
let _e981 = k_1[2u];
param_134 = _e981;
let _e982 = btAir_f((&param_133), (&param_134));
return mix((mix(mix(mix(_e774, _e795, vec3(_e806)), (vec3<f32>(1f, 0.65f, 0.28f) * ((0.4f + (1.2f * _e809)) + (0.8f * _e813))), vec3(_e824)), _e828, vec3(_e846)) + ((vec3<f32>(1f, 0.6f, 0.25f) * ((0.5f * _e851) + (0.3f * _e813))) * exp((_e857 * -0.35f)))), _e982, vec3(select(((step(0f, _e626) * _e633) * _e641), _e625, _e863)));
}
fn btBounce_f(rd_4: ptr<function, vec3<f32>>, n_2: ptr<function, vec3<f32>>) -> vec4<f32> {
var r_2: vec3<f32>;
let _e510 = (*rd_4);
let _e511 = (*n_2);
r_2 = reflect(_e510, _e511);
let _e514 = r_2[0u];
let _e516 = r_2[1u];
let _e519 = r_2[2u];
let _e521 = normalize(vec3<f32>(_e514, max(_e516, 0.015f), _e519));
let _e522 = (*rd_4);
let _e523 = (*n_2);
return vec4<f32>(_e521.x, _e521.y, _e521.z, (0.06f + (0.94f * pow((1f - clamp(-(dot(_e522, _e523)), 0f, 1f)), 3f))));
}
fn btRipple_f(q_9: ptr<function, vec2<f32>>, fine: ptr<function, f32>) -> vec3<f32> {
var param_135: vec2<f32>;
var param_136: vec2<f32>;
let _e512 = given.uTime;
let _e513 = (_e512 * 0.005f);
let _e519 = (*q_9);
(*q_9) = (_e519 + (vec2<f32>(cos(_e513), -(sin(_e513))) * 40f));
let _e521 = (*q_9);
param_135 = (_e521 * vec2<f32>(0.9f, 1.7f));
let _e523 = noise_f((&param_135));
let _e524 = (_e523 - 0.5f);
let _e525 = (*q_9);
param_136 = ((_e525 * vec2<f32>(2.2f, 4.6f)) + vec2<f32>(5f, 5f));
let _e528 = noise_f((&param_136));
let _e529 = (_e528 - 0.5f);
let _e535 = (*fine);
return vec3<f32>(((0.02f * _e524) + (0.03f * _e529)), ((0.05f * _e524) + ((0.05f * _e529) * _e535)), (_e524 + _e529));
}
fn band_f(x_2: ptr<function, f32>) -> f32 {
let _e508 = (*x_2);
let _e510 = (clamp(_e508, 0f, 1f) * 15f);
let _e512 = i32(floor(_e510));
let _e515 = given.uBands[_e512];
let _e520 = given.uBands[min((_e512 + 1i), 15i)];
return mix(_e515, _e520, fract(_e510));
}
fn btBed_f(q_10: ptr<function, vec2<f32>>) -> f32 {
var param_137: f32;
var param_138: f32;
var param_139: f32;
var param_140: vec2<f32>;
let _e513 = (*q_10)[0u];
let _e516 = (*q_10)[1u];
param_137 = 24f;
param_138 = 50f;
let _e521 = (*q_10)[1u];
param_139 = _e521;
let _e522 = btFall_f((&param_137), (&param_138), (&param_139));
let _e525 = (*q_10)[1u];
let _e527 = (*q_10)[0u];
let _e533 = (*q_10)[1u];
let _e536 = ((((_e513 + 1.7f) - ((1.5f * sin(((_e516 * 0.16f) + 0.4f))) * _e522)) + (0.2f * sin(((_e525 * 0.9f) + (0.5f * _e527))))) / (0.9f + (0.035f * _e533)));
let _e543 = (*q_10);
param_140 = (_e543 * 0.27f);
let _e545 = noise_f((&param_140));
let _e549 = (*q_10)[0u];
let _e554 = (*q_10)[1u];
return ((((0.26f - (0.6f * exp(((-(_e536) * _e536) * 0.5f)))) + (0.22f * (_e545 - 0.5f))) + (0.012f * min((_e549 - 1f), 20f))) - (2.2f * smoothstep(38f, 52f, _e554)));
}
fn smin_f(a_1: ptr<function, f32>, b_1: ptr<function, f32>, k_2: ptr<function, f32>) -> f32 {
let _e510 = (*b_1);
let _e511 = (*a_1);
let _e514 = (*k_2);
let _e517 = clamp((0.5f + ((0.5f * (_e510 - _e511)) / _e514)), 0f, 1f);
let _e518 = (*b_1);
let _e519 = (*a_1);
let _e521 = (*k_2);
return (mix(_e518, _e519, _e517) - ((_e521 * _e517) * (1f - _e517)));
}
fn rot_f(a_2: ptr<function, f32>) -> mat2x2<f32> {
let _e508 = (*a_2);
let _e509 = cos(_e508);
let _e510 = (*a_2);
let _e511 = sin(_e510);
return mat2x2<f32>(vec2<f32>(_e509, -(_e511)), vec2<f32>(_e511, _e509));
}
fn btCorner_f(p_6: ptr<function, vec2<f32>>, dep: ptr<function, f32>, e: ptr<function, f32>) -> vec3<f32> {
var r_3: vec2<f32>;
var param_141: f32;
var param_142: vec2<f32>;
var param_143: f32;
var param_144: f32;
var param_145: f32;
var param_146: f32;
var param_147: f32;
param_141 = 0.2f;
let _e518 = rot_f((&param_141));
let _e519 = (*p_6);
let _e522 = (_e518 * ((_e519 - vec2<f32>(0.7f, -0.445f)) * vec2<f32>(1f, 1.55f)));
r_3 = _e522;
let _e524 = (*p_6)[0u];
let _e525 = (*dep);
let _e528 = (*dep);
param_142 = (vec2<f32>((_e524 - (0.5f * _e525)), (_e528 * 2.2f)) * 150f);
let _e532 = noise_f((&param_142));
let _e536 = btRock;
let _e538 = btLow;
let _e540 = btSunC;
param_143 = 0.008f;
param_144 = 0.016f;
let _e544 = (*dep);
param_145 = _e544;
let _e545 = btFall_f((&param_143), (&param_144), (&param_145));
let _e552 = btLow;
let _e553 = btSunC;
let _e558 = r_3[0u];
let _e562 = r_3[1u];
param_146 = (abs((length(_e522) - 0.062f)) - 0.01f);
let _e571 = (*e);
param_147 = _e571;
let _e572 = btIn_f((&param_146), (&param_147));
return mix(((((vec3<f32>(0.43f, 0.4f, 0.37f) * (0.7f + (0.45f * _e532))) * _e536) * ((_e538 * 0.36f) + (_e540 * 0.42f))) * (1f + (0.4f * _e545))), (((vec3<f32>(0.2f, 0.1f, 0.065f) * (0.6f + (0.8f * _e532))) * (_e552 + (_e553 * 0.3f))) * clamp(((0.6f - (_e558 * 7f)) + (_e562 * 5f)), 0f, 1f)), vec3(_e572));
}
fn btHarbour_f(p_7: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_148: vec2<f32>;
var param_149: f32;
var param_150: f32;
var at: array<vec3<f32>, 3>;
var how: array<vec4<f32>, 3>;
var param_151: f32;
var param_152: f32;
var param_153: f32;
var h_3: vec2<f32>;
var k_3: vec2<f32>;
var ro_3: vec3<f32>;
var rd_5: vec3<f32>;
var param_154: vec2<f32>;
var tt_1: vec2<f32>;
var param_155: vec3<f32>;
var param_156: vec3<f32>;
var g_2: vec2<f32>;
var param_157: vec3<f32>;
var param_158: f32;
var param_159: f32;
var param_160: f32;
var param_161: vec2<f32>;
var param_162: vec2<f32>;
var param_163: f32;
var param_164: f32;
var param_165: f32;
var param_166: f32;
var param_167: f32;
var param_168: f32;
var param_169: f32;
var param_170: f32;
var sl: vec3<f32>;
var param_171: f32;
var param_172: vec2<f32>;
var param_173: f32;
var back: vec4<f32>;
var param_174: vec3<f32>;
var param_175: vec3<f32>;
var param_176: vec3<f32>;
var param_177: vec3<f32>;
var rig: vec4<f32>;
var rigTwin: vec4<f32>;
var param_178: vec2<f32>;
var param_179: vec2<f32>;
var param_180: bool;
var param_181: vec4<f32>;
var param_182: vec3<f32>;
var param_183: vec3<f32>;
var param_184: f32;
var param_185: i32;
var param_186: vec3<f32>;
var param_187: f32;
var param_188: f32;
var param_189: f32;
var param_190: f32;
var sea: vec3<f32>;
var fl: vec2<f32>;
var param_191: vec2<f32>;
var param_192: f32;
var param_193: vec2<f32>;
var param_194: f32;
var param_195: f32;
var param_196: f32;
var param_197: vec3<f32>;
var param_198: f32;
var param_199: vec2<f32>;
var param_200: f32;
var param_201: f32;
var param_202: f32;
var param_203: f32;
var phi_6843_: i32;
var phi_6894_: f32;
var phi_3794_: bool;
var phi_6844_: f32;
var phi_6845_: f32;
var phi_3817_: bool;
var phi_6883_: f32;
var phi_6846_: i32;
var phi_6849_: vec3<f32>;
var phi_6850_: i32;
var phi_6865_: bool;
var phi_4099_: bool;
var phi_4100_: bool;
var phi_6860_: vec3<f32>;
var phi_6861_: f32;
var local_12: bool;
var local_13: bool;
var local_14: bool;
var local_15: bool;
var phi_6869_: vec3<f32>;
var local_16: bool;
var local_17: f32;
var local_18: f32;
var local_19: f32;
var phi_6889_: vec3<f32>;
var local_20: bool;
var phi_6892_: vec3<f32>;
var phi_6893_: vec3<f32>;
var local_21: f32;
var local_22: bool;
let _e579 = (*p_7)[1u];
let _e582 = (*p_7)[0u];
let _e588 = given.uOwn[6i];
let _e589 = max(_e588, 0f);
let _e591 = (((-0.315f - _e579) + (0.36f * (_e582 - 0.86f))) - (0.4f * _e589));
let _e594 = given.uRes[1u];
let _e595 = (1.2f / _e594);
if (_e591 > _e595) {
let _e597 = (*p_7);
param_148 = _e597;
param_149 = _e591;
param_150 = _e595;
let _e598 = btCorner_f((&param_148), (&param_149), (&param_150));
return _e598;
}
let _e601 = given.uOwn[5i];
btBeam = (1.02f + (0.2f * _e601));
let _e604 = btTide;
let _e608 = given.uTime;
let _e617 = given.uDrone;
let _e623 = given.uOwn[1i];
btW = ((((-0.12f + (0.72f * _e604)) + (0.05f * sin((_e608 * 0.05f)))) + ((0.012f * sin((_e608 * 0.7f))) * (0.4f + _e617))) + (1.1f * _e623));
at = array<vec3<f32>, 3>(vec3<f32>(2.3f, 0.22f, 12.2f), vec3<f32>(-3.4f, -0.02f, 17.5f), vec3<f32>(9.2f, 0.22f, 24f));
how = array<vec4<f32>, 3>(vec4<f32>(0.913f, 0.408f, -0.34f, 1.1f), vec4<f32>(-0.77f, 0.638f, -0.4f, 0.95f), vec4<f32>(0.939f, -0.343f, 0.42f, 1f));
phi_6843_ = 0i;
loop {
let _e627 = phi_6843_;
if (_e627 < 3i) {
let _e631 = how[_e627][3u];
btS[_e627] = (_e631 * (1f + (0.28f * _e601)));
let _e636 = btS[_e627];
let _e637 = (0.42f * _e636);
let _e640 = at[_e627][1u];
let _e641 = at[_e627][1u];
let _e643 = btW;
let _e644 = smoothstep(_e640, (_e641 + _e637), _e643);
let _e646 = (f32(_e627) * 2f);
if (_e627 == 1i) {
let _e653 = given.uPhrase;
phi_6894_ = (0.35f * _e653);
} else {
phi_6894_ = 0f;
}
let _e656 = phi_6894_;
let _e661 = how[_e627][2u];
let _e670 = given.uLow;
let _e673 = ((_e661 * (1f - _e644)) + (((_e644 * 0.025f) * sin(((_e608 * 0.53f) + _e646))) * (0.5f + _e670)));
let _e676 = at[_e627][0u];
let _e679 = at[_e627][1u];
let _e681 = btW;
param_151 = (0.03f - _e679);
param_152 = (_e637 - _e681);
param_153 = 0.1f;
let _e683 = smin_f((&param_151), (&param_152), (&param_153));
let _e687 = at[_e627][2u];
btO[_e627] = vec3<f32>(_e676, ((0.18f * abs(_e673)) - _e683), _e687);
let _e691 = how[_e627];
let _e695 = how[_e627][1u];
let _e699 = how[_e627][0u];
h_3 = normalize((_e691.xy + (vec2<f32>(-(_e695), _e699) * (_e644 * ((0.05f * sin(((_e608 * 0.11f) + _e646))) + _e656)))));
k_3 = normalize(vec2<f32>((1f - ((0.5f * _e673) * _e673)), _e673));
let _e710 = h_3[0u];
let _e712 = h_3[1u];
let _e713 = h_3[1u];
let _e716 = k_3[1u];
let _e719 = k_3[0u];
let _e720 = h_3[0u];
let _e721 = k_3[1u];
let _e723 = h_3[1u];
let _e725 = k_3[0u];
let _e727 = k_3[1u];
let _e729 = h_3[0u];
let _e730 = k_3[0u];
btM[_e627] = mat3x3<f32>(vec3<f32>(_e710, 0f, _e712), vec3<f32>((-(_e713) * _e716), _e719, (_e720 * _e721)), vec3<f32>((-(_e723) * _e725), -(_e727), (_e729 * _e730)));
continue;
} else {
break;
}
continuing {
phi_6843_ = (_e627 + 1i);
}
}
let _e738 = btH;
let _e739 = vec3<f32>(0f, _e738, 0f);
ro_3 = _e739;
let _e740 = (*p_7);
let _e741 = btHor;
let _e742 = (_e740 - _e741);
let _e743 = btF;
let _e747 = normalize(vec3<f32>(_e742.x, _e742.y, _e743));
rd_5 = _e747;
let _e749 = rd_5[1u];
let _e750 = min(_e749, -0.001f);
let _e751 = btW;
let _e752 = btH;
let _e754 = ((_e751 - _e752) / _e750);
let _e757 = btW;
param_154 = (_e739 + (_e747 * _e754)).xz;
let _e759 = btBed_f((&param_154));
let _e760 = (_e757 - _e759);
let _e761 = smoothstep(-0.03f, 0.03f, _e760);
let _e762 = btW;
let _e764 = btH;
let _e767 = mix((((_e762 - _e760) - _e764) / _e750), _e754, _e761);
param_155 = _e739;
param_156 = _e747;
let _e768 = btWallT_f((&param_155), (&param_156));
tt_1 = _e768;
if (_e588 > 0f) {
let _e771 = ro_3[1u];
let _e772 = rd_5[1u];
let _e774 = tt_1[0u];
if ((_e771 + (_e772 * _e774)) > (5f - (7f * _e589))) {
tt_1[0u] = -1f;
}
let _e780 = ro_3[1u];
let _e781 = rd_5[1u];
let _e783 = tt_1[1u];
if ((_e780 + (_e781 * _e783)) > (4.7f - (6.7f * _e589))) {
tt_1[1u] = 0f;
}
}
let _e789 = rd_5[1u];
let _e790 = (_e789 < -0.001f);
phi_3817_ = _e790;
if _e790 {
let _e792 = ro_3[2u];
let _e794 = rd_5[2u];
let _e796 = tt_1[0u];
let _e799 = ((_e792 + (_e794 * _e796)) < 46f);
phi_3794_ = _e799;
if _e799 {
let _e800 = tt_1[0u];
phi_3794_ = (_e800 > 0f);
}
let _e803 = phi_3794_;
if _e803 {
let _e804 = tt_1[0u];
phi_6845_ = _e804;
} else {
let _e806 = rd_5[0u];
let _e808 = tt_1[1u];
if ((_e806 * _e808) > 1.6f) {
let _e811 = tt_1[1u];
phi_6844_ = _e811;
} else {
phi_6844_ = 10000f;
}
let _e813 = phi_6844_;
phi_6845_ = _e813;
}
let _e815 = phi_6845_;
phi_3817_ = (_e767 < _e815);
}
let _e818 = phi_3817_;
let _e820 = (_e739 + (_e747 * _e767));
let _e821 = _e820.xz;
g_2 = _e821;
let _e823 = g_2[1u];
let _e824 = g_2[1u];
let _e826 = btPx;
let _e828 = btH;
let _e829 = (((_e823 * _e824) * _e826) / _e828);
param_157 = _e820;
let _e830 = btShade_f((&param_157));
let _e831 = btFog;
let _e833 = mix(_e830, 1f, (_e831 * 0.7f));
phi_6883_ = 1f;
phi_6846_ = 0i;
loop {
let _e835 = phi_6883_;
let _e837 = phi_6846_;
local_17 = _e835;
local_18 = _e835;
local_19 = _e835;
if (_e837 < 3i) {
let _e840 = btO[_e837];
let _e843 = btSun;
let _e846 = btSun[1u];
let _e853 = btS[_e837];
param_158 = 0.6f;
param_159 = 2.2f;
param_160 = (length(((_e821 - _e840.xz) + ((_e843.xz / vec2(_e846)) * 0.5f))) / _e853);
let _e855 = btFall_f((&param_158), (&param_159), (&param_160));
local_21 = (_e835 * (1f - (0.75f * _e855)));
continue;
} else {
break;
}
continuing {
let _e1229 = local_21;
phi_6883_ = _e1229;
phi_6846_ = (_e837 + 1i);
}
}
param_161 = ((_e821 * 0.21f) + vec2<f32>(9f, 9f));
let _e862 = noise_f((&param_161));
param_162 = ((_e821 * vec2<f32>(1.1f, 2.2f)) + vec2<f32>(20f, 20f));
let _e865 = noise_f((&param_162));
let _e866 = g_2[1u];
let _e868 = g_2[0u];
let _e876 = (((_e866 + ((0.35f * _e868) * (0.4f + _e862))) + (1.6f * _e862)) + (0.45f * _e865));
let _e878 = (_e876 * 14.959966f);
param_163 = _e829;
param_164 = 0.42f;
let _e879 = btFine_f((&param_163), (&param_164));
let _e883 = given.uTexture;
let _e887 = given.uTone;
let _e890 = ((_e879 * smoothstep(0.15f, 0.6f, _e865)) * ((0.7f + (0.5f * _e883)) + (0.2f * _e887)));
let _e892 = cos(_e878);
param_165 = -0.1f;
param_166 = 0.5f;
param_167 = ((0.25f * (0.5f - _e862)) - _e760);
let _e896 = btFall_f((&param_165), (&param_166), (&param_167));
param_168 = -0.45f;
param_169 = 0.3f;
param_170 = ((((sin(_e878) * _e890) + 0.75f) - (1.1f * _e896)) - (1.1f * (_e862 - 0.45f)));
let _e904 = btFall_f((&param_168), (&param_169), (&param_170));
let _e908 = (((vec2<f32>(-0.1f, -0.34f) * _e892) * _e890) * (1f - _e904));
let _e913 = normalize(vec3<f32>(_e908.x, _e908.y, 1f).xzy);
let _e914 = btDown;
param_171 = (1f - _e914);
let _e916 = band_f((&param_171));
param_172 = _e821;
param_173 = ((0.3f + (1.6f * _e916)) + (0.6f * _e883));
let _e921 = btRipple_f((&param_172), (&param_173));
sl = _e921;
let _e926 = (_e921.xy * (0.3f + (0.7f * smoothstep(0f, 0.4f, _e760))));
sl[0u] = _e926.x;
sl[1u] = _e926.y;
let _e931 = sl[0u];
let _e933 = sl[1u];
let _e936 = vec3(_e761);
param_174 = _e747;
param_175 = normalize(mix(_e913, vec3<f32>(-(_e931), 1f, -(_e933)), _e936));
let _e939 = btBounce_f((&param_174), (&param_175));
back = _e939;
let _e941 = max(_e761, (_e904 * 0.8f));
let _e943 = back[3u];
let _e944 = btPx;
if _e818 {
let _e945 = btPx;
btPx = (_e945 * 5f);
}
if _e818 {
phi_6849_ = _e939.xyz;
} else {
phi_6849_ = _e747;
}
let _e951 = phi_6849_;
param_176 = select(_e739, _e820, vec3(_e818));
param_177 = _e951;
let _e952 = btFar_f((&param_176), (&param_177));
btPx = _e944;
let _e953 = (*p_7);
let _e954 = sl;
let _e958 = (*p_7);
param_178 = _e958;
param_179 = (_e953 + (_e954.xy * vec2<f32>(0.9f, 0.7f)));
param_180 = _e818;
let _e959 = btRig_f((&param_178), (&param_179), (&param_180), (&param_181));
let _e960 = param_181;
rigTwin = _e960;
rig = _e959;
btCover = 0f;
btPart = 0f;
btGone = 1f;
btWhich = 0i;
btQ = vec3<f32>(0f, 0f, 0f);
phi_6850_ = 0i;
phi_6865_ = false;
loop {
let _e962 = phi_6850_;
let _e964 = phi_6865_;
local_12 = _e964;
local_13 = _e964;
local_14 = _e964;
local_15 = _e964;
local_16 = _e964;
local_20 = _e964;
if (_e962 < 2i) {
let _e966 = btCover;
let _e967 = (_e966 > 0f);
phi_4100_ = _e967;
if !(_e967) {
let _e969 = (_e962 == 1i);
phi_4099_ = _e969;
if _e969 {
phi_4099_ = (!(_e818) || (_e941 < 0.1f));
}
let _e974 = phi_4099_;
phi_4100_ = _e974;
}
let _e976 = phi_4100_;
if _e976 {
break;
}
let _e977 = (_e962 == 1i);
local_22 = _e977;
if _e977 {
phi_6860_ = _e939.xyz;
} else {
phi_6860_ = _e747;
}
let _e982 = phi_6860_;
if _e977 {
phi_6861_ = 60f;
} else {
phi_6861_ = select(1000f, _e767, _e818);
}
let _e985 = phi_6861_;
param_182 = select(_e739, _e820, vec3(_e977));
param_183 = _e982;
param_184 = _e985;
param_185 = select(20i, 14i, _e977);
btMarch_f((&param_182), (&param_183), (&param_184), (&param_185));
continue;
} else {
break;
}
continuing {
phi_6850_ = (_e962 + 1i);
let _e1235 = local_22;
phi_6865_ = _e1235;
}
}
let _e989 = local_12;
let _e991 = local_13;
let _e993 = local_14;
let _e997 = local_15;
if _e997 {
phi_6869_ = _e939.xyz;
} else {
phi_6869_ = _e747;
}
let _e1000 = phi_6869_;
let _e1001 = btGone;
param_186 = (select(_e739, _e820, vec3<bool>(_e989, _e991, _e993)) + (_e1000 * _e1001));
let _e1004 = btPaint_f((&param_186));
phi_6889_ = _e952;
if _e818 {
let _e1005 = btCover;
let _e1007 = local_16;
let _e1013 = rigTwin[3u];
let _e1016 = mix(mix(_e952, _e1004, vec3(select(0f, _e1005, _e1007))), _e960.xyz, vec3((_e1013 * _e761)));
let _e1017 = (*p_7)[0u];
param_187 = _e1017;
let _e1018 = btTint_f((&param_187));
let _e1019 = btMud;
let _e1025 = btSunC;
let _e1027 = btSun;
let _e1034 = local_17;
let _e1036 = btLow;
let _e1038 = btHigh;
let _e1042 = local_18;
param_188 = -0.9f;
param_189 = 0.1f;
param_190 = _e892;
let _e1048 = btFall_f((&param_188), (&param_189), (&param_190));
let _e1051 = ((((_e1019 * (0.7f + (0.6f * _e865))) * mix(1f, 0.6f, _e896)) * (((((_e1025 * 1.25f) * clamp(dot(_e913, _e1027), 0f, 1f)) * mix(0.25f, 1f, _e833)) * _e1034) + (((_e1036 * 0.36f) + (_e1038 * 0.2f)) * mix(0.55f, 1f, _e1042)))) * (1f - ((0.35f * _e890) * _e1048)));
let _e1053 = btLow;
let _e1066 = btSea;
let _e1067 = btLow;
let _e1069 = btSunC;
let _e1076 = max(_e760, 0f);
let _e1088 = given.uOwn[3i];
let _e1094 = mix(mix((_e1051 * 0.55f), ((_e1066 * ((_e1067 * 0.7f) + (_e1069 * 0.4f))) * mix(0.7f, 1f, _e833)), vec3((1f - exp((_e1076 * -3.2f))))), _e1016, vec3((clamp((0.16f + (0.95f * _e943)), 0f, 1f) * (1f - (0.45f * abs(_e1088))))));
sea = _e1094;
let _e1096 = btLow;
let _e1100 = given.uPad;
let _e1105 = sea[1u];
sea = (mix(_e1094, ((_e1094 * 0.6f) + (_e1096 * 0.4f)), vec3((0.3f * _e1100))) + (_e1018 * (0.4f + (0.5f * _e1105))));
let _e1112 = given.uOwn[7i];
if (_e1112 > 0f) {
param_191 = _e821;
param_192 = _e829;
let _e1114 = btE_f((&param_191), (&param_192));
fl = _e1114;
let _e1115 = sea;
let _e1117 = fl[1u];
let _e1119 = btLow;
let _e1121 = btSunC;
let _e1126 = local_19;
let _e1133 = fl[0u];
sea = mix(_e1115, (((vec3<f32>(0.8f, 0.86f, 0.93f) * _e1117) * ((_e1119 * 0.7f) + (((_e1121 * 0.35f) * mix(0.35f, 1f, _e833)) * _e1126))) + (_e1018 * 0.4f)), vec3(((_e1133 * max(_e1112, 0f)) * smoothstep(0f, 0.2f, _e760))));
}
let _e1140 = sea;
param_193 = (_e821 - vec2<f32>(-0.4f, 9.6f));
let _e1143 = btRing_f((&param_193));
let _e1144 = (0.6f * _e941);
let _e1148 = (*p_7)[0u];
let _e1150 = btHor[0u];
let _e1154 = sl[2u];
let _e1157 = btDown;
let _e1160 = ((((_e1148 - _e1150) + 0.045f) + (0.01f * _e1154)) / (0.03f + (0.2f * _e1157)));
let _e1162 = given.uCue;
let _e1170 = sl[2u];
param_194 = 0.4f;
param_195 = 1f;
let _e1174 = btDown;
param_196 = _e1174;
let _e1175 = btFall_f((&param_194), (&param_195), (&param_196));
param_197 = ((mix((mix(_e1051, mix((_e1051 * 0.5f), (mix(_e1016, _e1053, vec3<f32>(0.2f, 0.2f, 0.2f)) * mix(0.6f, 1f, _e833)), vec3((0.3f + (0.6f * _e943)))), vec3(_e904)) + ((_e1018 * _e904) * 0.4f)), _e1140, _e936) + (_e1143 * (0.3f + _e1144))) + (((((vec3<f32>(1.3f, 0.85f, 0.42f) * _e1162) * exp((-(_e1160) * _e1160))) * (0.1f + _e1144)) * max((0.55f + _e1170), 0f)) * _e1175));
param_198 = _e767;
let _e1178 = btAir_f((&param_197), (&param_198));
phi_6889_ = _e1178;
}
let _e1180 = phi_6889_;
let _e1182 = given.uCue;
let _e1184 = (*p_7);
let _e1185 = btHor;
let _e1193 = (_e1180 + ((vec3<f32>(1.1f, 0.72f, 0.36f) * _e1182) * exp((-13f * length((((_e1184 - _e1185) + vec2<f32>(0.045f, -0.01f)) * vec2<f32>(1f, 1.7f)))))));
let _e1195 = local_20;
phi_6892_ = _e1193;
if !(_e1195) {
let _e1197 = btCover;
phi_6892_ = mix(_e1193, _e1004, vec3(_e1197));
}
let _e1201 = phi_6892_;
let _e1202 = _e959.xyz;
let _e1204 = rig[3u];
let _e1207 = rig[3u];
let _e1210 = (mix(_e1201, _e1202, vec3(_e1204)) + (_e1202 * (1f - _e1207)));
if (_e591 < (-1.2f / _e594)) {
phi_6893_ = _e1210;
} else {
let _e1213 = (*p_7);
param_199 = _e1213;
param_200 = _e591;
param_201 = _e595;
let _e1214 = btCorner_f((&param_199), (&param_200), (&param_201));
param_202 = -(_e591);
param_203 = _e595;
let _e1216 = btIn_f((&param_202), (&param_203));
phi_6893_ = mix(_e1210, _e1214, vec3(_e1216));
}
let _e1220 = phi_6893_;
return _e1220;
}
fn btBars_f(P_3: ptr<function, vec3<f32>>, px_6: ptr<function, f32>) -> f32 {
var q_11: vec2<f32>;
var param_204: f32;
var param_205: f32;
var param_206: f32;
var param_207: f32;
var param_208: f32;
let _e515 = (*P_3);
let _e517 = btSun;
let _e520 = btSun[1u];
let _e524 = (*P_3)[1u];
q_11 = (_e515.xz + ((_e517.xz / vec2(_e520)) * (4.3f - _e524)));
let _e529 = q_11[1u];
let _e530 = (_e529 * 2.173913f);
param_204 = floor(_e530);
let _e532 = hash11_f((&param_204));
let _e535 = (*px_6);
param_205 = (abs((fract(_e530) - 0.5f)) - (0.1f + (0.12f * _e532)));
param_206 = (0.05f + (_e535 * 2.173913f));
let _e542 = btIn_f((&param_205), (&param_206));
let _e543 = (*px_6);
param_207 = _e543;
param_208 = 0.46f;
let _e544 = btFine_f((&param_207), (&param_208));
let _e547 = q_11[0u];
let _e560 = given.uOwn[6i];
let _e562 = q_11[0u];
return mix((mix(0.24f, _e542, _e544) * (0.25f + (0.75f * smoothstep(0.06f, 0.16f, (abs((fract(((_e547 * 0.7692308f) + 0.5f)) - 0.5f)) * 2f))))), 1f, max(max(_e560, 0f), smoothstep(4.6f, 4.9f, abs(_e562))));
}
fn btR_f(o: ptr<function, vec3<f32>>, d_1: ptr<function, vec3<f32>>, far: ptr<function, f32>) -> vec4<f32> {
var q_12: vec3<f32>;
var param_209: f32;
var param_210: f32;
var param_211: f32;
var param_212: f32;
var param_213: f32;
var param_214: f32;
var param_215: f32;
var param_216: f32;
var param_217: vec3<f32>;
var param_218: f32;
var param_219: f32;
var param_220: f32;
var param_221: f32;
var param_222: f32;
let _e526 = (*o)[0u];
let _e529 = (*d_1)[0u];
let _e531 = ((4.65f - _e526) / min(_e529, -0.001f));
let _e532 = (*far);
let _e534 = btPx;
let _e535 = ((_e531 + _e532) * _e534);
let _e536 = (*o);
let _e537 = (*d_1);
q_12 = (_e536 + (_e537 * _e531));
let _e541 = q_12[1u];
let _e544 = q_12[2u];
let _e550 = (abs((fract(((_e544 * 0.3030303f) + 0.06f)) - 0.5f)) * 3.3f);
let _e551 = q_12[2u];
let _e552 = (*o)[0u];
let _e557 = (_e535 * max((_e551 / max((_e552 - 4.65f), 1f)), 1f));
param_209 = (abs((_e541 + -4.2000003f)) - 0.2f);
param_210 = _e535;
let _e561 = btIn_f((&param_209), (&param_210));
param_211 = (abs((_e541 - 5.3f)) - 0.05f);
param_212 = _e535;
let _e565 = btIn_f((&param_211), (&param_212));
let _e569 = q_12[2u];
param_213 = max((abs((_e541 - 4.8f)) - 0.5f), ((abs((fract((_e569 * 1.8181818f)) - 0.5f)) * 0.55f) - 0.03f));
param_214 = _e557;
let _e577 = btIn_f((&param_213), (&param_214));
param_215 = max((1.59f - _e550), (abs((_e541 - 5.5f)) - 1.2f));
param_216 = _e557;
let _e586 = btIn_f((&param_215), (&param_216));
let _e588 = q_12[2u];
let _e594 = q_12[2u];
let _e596 = (((fract(((_e588 * 0.3030303f) + 0.56f)) - 0.5f) * 3.3f) / max(_e594, 1f));
let _e597 = (*o)[0u];
let _e601 = q_12[1u];
let _e603 = (*o)[1u];
let _e608 = length(vec2<f32>((_e596 * (_e597 - 4.65f)), ((_e541 - 6.8f) - (_e596 * (_e601 - _e603)))));
let _e609 = btNight;
let _e613 = given.uKeys;
let _e614 = ((0.25f + (1.5f * _e609)) + _e613);
let _e615 = btLow;
let _e617 = (*far);
param_217 = (_e615 * 0.09f);
param_218 = (_e531 + _e617);
let _e619 = btAir_f((&param_217), (&param_218));
let _e621 = (_e608 - 0.2f);
param_219 = _e621;
param_220 = _e535;
let _e622 = btIn_f((&param_219), (&param_220));
let _e628 = exp((_e608 * -8f));
let _e630 = (mix(_e619, (vec3<f32>(1.3f, 0.85f, 0.42f) * _e614), vec3(_e622)) + ((vec3<f32>(0.6f, 0.35f, 0.12f) * _e614) * _e628));
param_221 = _e621;
param_222 = _e535;
let _e631 = btIn_f((&param_221), (&param_222));
let _e633 = btNight;
let _e642 = given.uOwn[6i];
let _e648 = q_12[2u];
return (((vec4<f32>(_e630.x, _e630.y, _e630.z, max(max(max(max(_e561, max(_e565, _e577)), _e586), _e631), (_e633 * _e628))) * max(-(_e642), 0f)) * step(0f, _e531)) * step(_e648, 24f));
}
fn btPier_f(p_8: ptr<function, vec2<f32>>) -> vec3<f32> {
var ro_4: vec3<f32>;
var rd_6: vec3<f32>;
var w_3: vec2<f32>;
var param_223: vec2<f32>;
var P_4: vec3<f32>;
var param_224: f32;
var param_225: f32;
var param_226: f32;
var param_227: vec2<f32>;
var sl_1: vec3<f32>;
var param_228: vec2<f32>;
var param_229: f32;
var back_1: vec4<f32>;
var param_230: vec3<f32>;
var param_231: vec3<f32>;
var o_1: vec3<f32>;
var r_4: vec3<f32>;
var param_232: vec3<f32>;
var c_7: vec3<f32>;
var param_233: f32;
var param_234: f32;
var param_235: f32;
var param_236: f32;
var param_237: f32;
var param_238: f32;
var param_239: vec3<f32>;
var param_240: f32;
var param_241: f32;
var param_242: f32;
var param_243: f32;
var param_244: f32;
var f_2: vec4<f32>;
var param_245: vec3<f32>;
var param_246: vec3<f32>;
var param_247: f32;
var posts: vec4<f32>;
var twin: vec4<f32>;
var q_13: vec3<f32>;
var param_248: vec2<f32>;
var param_249: vec2<f32>;
var param_250: vec2<f32>;
var param_251: f32;
var param_252: vec2<f32>;
var param_253: f32;
var param_254: f32;
var param_255: f32;
var param_256: f32;
var param_257: f32;
var param_258: f32;
var param_259: f32;
var param_260: f32;
var param_261: f32;
var param_262: f32;
var param_263: f32;
var param_264: f32;
var param_265: vec2<f32>;
var param_266: f32;
var param_267: f32;
var param_268: f32;
var param_269: f32;
var param_270: vec3<f32>;
var param_271: f32;
var param_272: vec3<f32>;
var param_273: f32;
var param_274: f32;
var param_275: vec3<f32>;
var param_276: f32;
var param_277: f32;
var fl_1: vec2<f32>;
var param_278: vec2<f32>;
var param_279: f32;
var param_280: f32;
var param_281: f32;
var param_282: f32;
var param_283: vec2<f32>;
var param_284: vec3<f32>;
var param_285: f32;
var f_3: vec4<f32>;
var param_286: vec3<f32>;
var param_287: vec3<f32>;
var param_288: f32;
var phi_4865_: bool;
var phi_6898_: vec3<f32>;
var phi_6899_: f32;
var phi_6937_: vec3<f32>;
var phi_6914_: f32;
var phi_6901_: i32;
var phi_5143_: bool;
var phi_5151_: bool;
var phi_5152_: bool;
var phi_5153_: bool;
var phi_6906_: f32;
var phi_6907_: vec3<f32>;
var phi_5215_: bool;
var phi_5222_: bool;
var phi_6908_: f32;
var phi_6923_: f32;
var phi_6924_: vec3<f32>;
var phi_6927_: vec3<f32>;
var phi_6928_: f32;
var phi_6957_: f32;
var phi_6953_: vec3<f32>;
var phi_6955_: vec3<f32>;
var phi_5937_: bool;
var phi_6956_: vec3<f32>;
let _e589 = btTide;
let _e593 = given.uTime;
let _e602 = given.uDrone;
let _e609 = given.uOwn[1i];
btW = ((((-0.98f + (0.5f * _e589)) + (0.05f * sin((_e593 * 0.045f)))) + ((0.045f * sin((_e593 * 0.55f))) * (0.6f + (0.4f * _e602)))) + (0.65f * _e609));
let _e614 = given.uOwn[6i];
let _e616 = max(-(_e614), 0f);
let _e619 = btH;
let _e620 = vec3<f32>((0.7f + (8.5f * _e616)), _e619, 0f);
ro_4 = _e620;
let _e621 = (*p_8);
let _e622 = btHor;
let _e623 = (_e621 - _e622);
let _e624 = btF;
let _e628 = normalize(vec3<f32>(_e623.x, _e623.y, _e624));
rd_6 = _e628;
let _e630 = rd_6[1u];
let _e632 = rd_6[2u];
let _e634 = (_e630 + (0.085f * _e632));
let _e635 = btH;
let _e639 = btW;
let _e640 = btH;
let _e642 = rd_6[1u];
let _e644 = ((_e639 - _e640) / min(_e642, -0.001f));
w_3 = (_e620 + (_e628 * _e644)).xz;
let _e649 = w_3[0u];
param_223 = vec2<f32>((_e649 * 0.7f), (9f * sin((_e593 * 0.014f))));
let _e655 = noise_f((&param_223));
let _e658 = btW;
let _e660 = w_3[1u];
let _e663 = ((_e658 + (0.085f * _e660)) + (0.15f * (_e655 - 0.5f)));
let _e664 = smoothstep(-0.012f, 0.012f, _e663);
let _e665 = mix((-(_e635) / min(_e634, -0.0001f)), _e644, _e664);
let _e666 = (_e634 < -0.0001f);
phi_4865_ = _e666;
if _e666 {
let _e667 = rd_6[1u];
phi_4865_ = ((_e667 < -0.001f) || (_e664 < 0.5f));
}
let _e672 = phi_4865_;
let _e674 = (_e620 + (_e628 * _e665));
P_4 = _e674;
let _e675 = btPx;
let _e678 = P_4[2u];
let _e681 = btH;
let _e682 = (((_e665 * _e675) * max(_e678, 0.1f)) / _e681);
param_224 = 0f;
param_225 = 0.42f;
param_226 = -(_e663);
let _e684 = btFall_f((&param_224), (&param_225), (&param_226));
let _e685 = _e674.xz;
param_227 = ((_e685 * vec2<f32>(2.2f, 3.4f)) + vec2<f32>(9f, 9f));
let _e688 = noise_f((&param_227));
let _e690 = given.uTexture;
let _e691 = (0.6f * _e690);
param_228 = _e685;
param_229 = (1f + _e691);
let _e693 = btRipple_f((&param_228), (&param_229));
sl_1 = _e693;
let _e696 = (_e693.xy * (_e664 + 0.15f));
sl_1[0u] = _e696.x;
sl_1[1u] = _e696.y;
let _e701 = sl_1[0u];
let _e703 = sl_1[1u];
param_230 = _e628;
param_231 = normalize(vec3<f32>(-(_e701), 1f, -(_e703)));
let _e707 = btBounce_f((&param_230), (&param_231));
back_1 = _e707;
let _e709 = select(_e620, _e674, vec3(_e672));
o_1 = _e709;
if _e672 {
let _e710 = back_1;
phi_6898_ = _e710.xyz;
} else {
phi_6898_ = _e628;
}
let _e713 = phi_6898_;
r_4 = _e713;
param_232 = _e713;
let _e714 = btSky_f((&param_232));
let _e716 = o_1[1u];
let _e719 = r_4[1u];
let _e721 = ((4.3f - _e716) / max(_e719, 0.001f));
if _e672 {
phi_6899_ = (3f * (_e721 + _e665));
} else {
phi_6899_ = _e721;
}
let _e725 = phi_6899_;
let _e726 = btPx;
let _e729 = r_4[2u];
let _e733 = (((_e725 * _e726) * max((_e721 * _e729), 1f)) * 0.33333334f);
c_7 = (_e709 + (_e713 * _e721));
let _e738 = c_7[2u];
param_233 = 0.05f;
param_234 = (0.1f + _e733);
param_235 = abs((fract((_e738 * 2.173913f)) - 0.5f));
let _e743 = btFall_f((&param_233), (&param_234), (&param_235));
param_236 = _e733;
param_237 = 0.46f;
let _e744 = btFine_f((&param_236), (&param_237));
let _e747 = c_7[0u];
let _e755 = btRock;
let _e757 = c_7[2u];
param_238 = floor(((_e757 * 2.173913f) + 0.5f));
let _e761 = hash11_f((&param_238));
let _e765 = btLow;
let _e768 = btLow;
let _e770 = btSunC;
param_239 = mix((((vec3<f32>(0.09f, 0.073f, 0.057f) * _e755) * (0.7f + (0.5f * _e761))) * (_e765 * 0.6f)), ((_e768 * 1.2f) + (_e770 * 0.3f)), vec3(((_e743 * _e744) * step(0.1f, abs((fract(((_e747 * 0.7692308f) + 0.5f)) - 0.5f))))));
param_240 = (5f * _e721);
let _e776 = btAir_f((&param_239), (&param_240));
let _e777 = c_7[0u];
param_241 = 4.65f;
param_242 = 4.75f;
param_243 = abs(_e777);
let _e779 = btFall_f((&param_241), (&param_242), (&param_243));
let _e780 = r_4[1u];
let _e783 = max(_e614, 0f);
let _e784 = c_7[2u];
param_244 = floor(((_e784 * 2.173913f) + 0.5f));
let _e788 = hash11_f((&param_244));
let _e796 = c_7[2u];
let _e802 = mix(_e714, _e776, vec3((((_e779 * step(0.001f, _e780)) * (1f - smoothstep(0f, 0.25f, (_e783 - (_e788 * 0.7f))))) * (1f - (clamp((_e616 * 3f), 0f, 1f) * step(24f, _e796))))));
let _e803 = (_e614 < 0f);
phi_6937_ = _e802;
if (_e803 && _e672) {
param_245 = _e674;
let _e805 = back_1;
param_246 = _e805.xyz;
param_247 = _e665;
let _e807 = btR_f((&param_245), (&param_246), (&param_247));
f_2 = _e807;
let _e810 = f_2[3u];
phi_6937_ = mix(_e802, _e807.xyz, vec3(_e810));
}
let _e814 = phi_6937_;
posts = vec4<f32>(0f, 0f, 0f, 0f);
twin = vec4<f32>(0f, 0f, 0f, 0f);
phi_6914_ = 0f;
phi_6901_ = 0i;
loop {
let _e816 = phi_6914_;
let _e818 = phi_6901_;
if (_e818 < 14i) {
let _e821 = posts[3u];
let _e822 = (_e821 > 0.98f);
phi_5153_ = _e822;
if !(_e822) {
let _e824 = (_e818 > 6i);
phi_5152_ = _e824;
if _e824 {
let _e825 = !(_e672);
phi_5143_ = _e825;
if !(_e825) {
let _e828 = twin[3u];
phi_5143_ = (_e828 > 0.98f);
}
let _e831 = phi_5143_;
phi_5151_ = _e831;
if !(_e831) {
phi_5151_ = (max(_e664, _e684) < 0.1f);
}
let _e836 = phi_5151_;
phi_5152_ = _e836;
}
let _e838 = phi_5152_;
phi_5153_ = _e838;
}
let _e840 = phi_5153_;
if _e840 {
break;
}
let _e841 = (_e818 < 7i);
let _e848 = (_e818 - (i32(floor((f32(_e818) / f32(7i)))) * 7i));
let _e851 = (3.1f + (3.3f * f32(_e848)));
if _e841 {
let _e852 = rd_6[2u];
phi_6906_ = (_e851 / _e852);
} else {
let _e854 = P_4[2u];
let _e857 = back_1[2u];
phi_6906_ = ((_e851 - _e854) / max(_e857, 0.001f));
}
let _e861 = phi_6906_;
if _e841 {
phi_6907_ = (_e620 + (_e628 * _e861));
} else {
let _e864 = back_1;
phi_6907_ = (_e674 + (_e864.xyz * _e861));
}
let _e869 = phi_6907_;
q_13 = _e869;
let _e870 = (_e861 < 0f);
phi_5215_ = _e870;
if !(_e870) {
phi_5215_ = ((_e841 && _e672) && (_e861 > _e665));
}
let _e876 = phi_5215_;
phi_5222_ = _e876;
if !(_e876) {
let _e879 = q_13[1u];
phi_5222_ = (_e879 > 4.3f);
}
let _e882 = phi_5222_;
if _e882 {
phi_6957_ = _e816;
continue;
}
let _e885 = given.uOwn[7i];
let _e886 = (_e885 > 0f);
phi_6908_ = _e816;
if _e886 {
let _e890 = q_13[0u];
param_248 = vec2<f32>((_e890 * 8f), _e851);
let _e893 = noise_f((&param_248));
phi_6908_ = ((max(_e885, 0f) * 0.9f) * pow(_e893, 3f));
}
let _e897 = phi_6908_;
let _e899 = q_13[0u];
let _e902 = clamp(floor((_e899 * 0.3846154f)), -2f, 1f);
param_249 = vec2<f32>((_e902 + 5f), _e851);
let _e905 = hash21_f((&param_249));
let _e906 = btPx;
let _e907 = (_e861 * _e906);
let _e908 = q_13[0u];
let _e913 = q_13[1u];
param_250 = vec2<f32>(((_e908 * 34f) + (_e905 * 40f)), (_e913 * 2f));
let _e916 = noise_f((&param_250));
param_251 = 0.7f;
let _e917 = rot_f((&param_251));
param_252 = (((_e917 * _e869.xy) * 21f) + vec2((_e905 * 9f)));
let _e924 = noise_f((&param_252));
let _e925 = q_13[1u];
let _e928 = (_e925 - (0.16f * (_e916 - 0.5f)));
param_253 = 0.5f;
param_254 = 0.72f;
param_255 = _e928;
let _e929 = btFall_f((&param_253), (&param_254), (&param_255));
param_256 = 1.2f;
param_257 = 1.5f;
param_258 = (_e928 - (0.2f * _e924));
let _e932 = btFall_f((&param_256), (&param_257), (&param_258));
let _e934 = (_e932 * (1f - _e929));
let _e935 = (0.3f * _e905);
let _e940 = given.uOwn[5i];
let _e949 = ((((0.17f * (0.85f + _e935)) * (1f + (0.6f * _e940))) + ((0.025f * _e934) * _e924)) + ((0.03f * _e929) * _e924));
let _e950 = q_13[0u];
let _e952 = (_e905 - 0.5f);
let _e961 = q_13[1u];
let _e963 = ((_e950 - (((_e902 + 0.5f) + ((_e952 * 0.4f) * _e783)) * 2.6f)) - ((_e952 * (0.05f + (0.2f * _e783))) * _e961));
let _e965 = clamp((_e963 / _e949), -1f, 1f);
let _e966 = q_13[0u];
let _e970 = q_13[1u];
param_259 = max((abs(_e966) - 4.6f), ((3.94f - _e897) - _e970));
param_260 = _e907;
let _e973 = btIn_f((&param_259), (&param_260));
let _e976 = (_e973 * step(_e783, (0.15f + _e935)));
let _e977 = q_13[1u];
let _e978 = q_13[0u];
param_261 = (abs((_e977 - mix(1.5f, 3.7f, abs(((2f * fract(((_e978 * 0.1923077f) + 0.25f))) - 1f))))) - 0.085f);
param_262 = (1.5f * _e907);
let _e990 = btIn_f((&param_261), (&param_262));
let _e991 = q_13[0u];
param_263 = (abs(_e963) - _e949);
param_264 = _e907;
let _e1002 = btIn_f((&param_263), (&param_264));
phi_6923_ = _e1002;
if (_e614 > 0f) {
let _e1004 = q_13[1u];
param_265 = vec2<f32>(_e851, _e902);
let _e1009 = hash21_f((&param_265));
param_266 = ((_e1004 - ((0.3f * _e916) * _e783)) - mix(4.3f, (-0.4f + (4.2f * _e1009)), _e783));
param_267 = (2f * _e907);
let _e1015 = btIn_f((&param_266), (&param_267));
phi_6923_ = (_e1002 * _e1015);
}
let _e1018 = phi_6923_;
let _e1020 = max(_e1018, max(_e976, (((_e990 * step(abs(_e991), 3.9f)) * f32((_e848 & 1i))) * step(_e783, 0.2f))));
if (_e1020 <= 0f) {
phi_6957_ = _e897;
continue;
}
if (_e1018 > 0.5f) {
phi_6924_ = vec3<f32>(_e965, 0f, -(sqrt((1f - (_e965 * _e965)))));
} else {
phi_6924_ = vec3<f32>(0f, 0f, -1f);
}
let _e1029 = phi_6924_;
let _e1030 = btRock;
let _e1039 = (_e1018 * _e934);
let _e1046 = mix(mix(((vec3<f32>(0.17f, 0.13f, 0.1f) * _e1030) * (0.5f + (0.9f * _e916))), (vec3<f32>(0.66f, 0.61f, 0.53f) * (0.2f + ((_e924 * _e924) * 1.3f))), vec3(_e1039)), (vec3<f32>(0.02f, 0.02f, 0.02f) + (vec3<f32>(0.03f, 0.035f, 0.012f) * _e924)), vec3((_e1018 * _e929)));
phi_6927_ = _e1046;
if _e886 {
let _e1051 = q_13[1u];
param_268 = (_e1051 + -3.94f);
param_269 = _e907;
let _e1054 = btIn_f((&param_268), (&param_269));
phi_6927_ = mix(_e1046, vec3<f32>(0.75f, 0.82f, 0.9f), vec3((max(_e885, 0f) * max(((0.7f * (_e934 + _e929)) * _e1018), ((_e1054 * _e976) * (1f - _e1018))))));
}
let _e1063 = phi_6927_;
let _e1064 = btLow;
let _e1073 = btSunC;
param_270 = _e869;
param_271 = _e907;
let _e1074 = btBars_f((&param_270), (&param_271));
let _e1076 = btSun;
let _e1090 = given.uKind[4i];
let _e1093 = given.uHits;
let _e1095 = btLow;
let _e1098 = given.uKeys;
if _e841 {
phi_6928_ = _e861;
} else {
phi_6928_ = (_e861 + _e665);
}
let _e1105 = phi_6928_;
param_272 = ((_e1063 * ((_e1064 * (0.07f + ((((0.4f * _e965) * _e965) * _e1018) * (0.7f - (0.3f * _e965))))) + (((_e1073 * _e1074) * (clamp(dot(_e1029, _e1076), 0f, 1f) + 0.04f)) * 1.5f))) + ((((_e1090 * 0.5f) * _e1093) + ((_e1095 * 0.6f) * _e1098)) * ((_e1039 * _e924) * exp((-0.25f * _e861)))));
param_273 = (3f * _e1105);
let _e1107 = btAir_f((&param_272), (&param_273));
if _e841 {
let _e1113 = posts[3u];
let _e1116 = posts;
posts = (_e1116 + ((vec4<f32>(_e1107.x, _e1107.y, _e1107.z, 1f) * _e1020) * (1f - _e1113)));
} else {
let _e1124 = twin[3u];
let _e1127 = twin;
twin = (_e1127 + ((vec4<f32>(_e1107.x, _e1107.y, _e1107.z, 1f) * _e1020) * (1f - _e1124)));
}
phi_6957_ = _e897;
continue;
} else {
break;
}
continuing {
let _e1130 = phi_6957_;
phi_6914_ = _e1130;
phi_6901_ = (_e818 + 1i);
}
}
phi_6955_ = _e814;
if _e672 {
let _e1133 = (*p_8)[0u];
param_274 = _e1133;
let _e1134 = btTint_f((&param_274));
let _e1135 = P_4[2u];
let _e1138 = given.uCue;
let _e1140 = ((_e1135 - 18f) + (16f * _e1138));
let _e1142 = btSunC;
param_275 = _e674;
param_276 = _e682;
let _e1143 = btBars_f((&param_275), (&param_276));
let _e1145 = btDown;
param_277 = (1f - _e1145);
let _e1147 = band_f((&param_277));
let _e1150 = given.uEnergy;
let _e1162 = (((_e1142 * _e1143) * ((0.75f + ((0.8f * _e1147) * _e1150)) + ((2f * _e1138) * exp(((_e1140 * -0.28f) * (_e1140 * 0.28f)))))) * (vec3<f32>(1f, 1f, 1f) + (_e1134 * 1.5f)));
let _e1163 = btMud;
let _e1166 = (0.4f * _e688);
let _e1170 = btLow;
let _e1173 = (((_e1163 * mix(1.25f, 0.62f, _e684)) * (0.8f + _e1166)) * ((_e1162 * 0.9f) + (_e1170 * 0.3f)));
let _e1175 = twin[3u];
let _e1178 = twin;
let _e1180 = ((_e814 * (1f - _e1175)) + _e1178.xyz);
let _e1182 = back_1[3u];
let _e1192 = btSea;
let _e1193 = btLow;
let _e1198 = max(_e663, 0f);
let _e1204 = mix((_e1173 * 0.8f), (_e1192 * ((_e1193 * 0.8f) + (_e1162 * 0.35f))), vec3((1f - exp((_e1198 * -3.5f)))));
let _e1207 = given.uOwn[7i];
phi_6953_ = _e1204;
if (_e1207 > 0f) {
param_278 = (_e685 * 1.3f);
param_279 = _e682;
let _e1210 = btE_f((&param_278), (&param_279));
fl_1 = _e1210;
let _e1212 = fl_1[1u];
let _e1214 = btLow;
let _e1220 = fl_1[0u];
let _e1221 = max(_e1207, 0f);
let _e1227 = fl_1[0u];
let _e1230 = back_1[3u];
back_1[3u] = (_e1230 * (1f - (_e1227 * _e1221)));
phi_6953_ = mix(_e1204, ((vec3<f32>(0.8f, 0.86f, 0.93f) * _e1212) * ((_e1214 * 0.6f) + (_e1162 * 0.4f))), vec3(((_e1220 * _e1221) * smoothstep(0.1f, 0.4f, _e663))));
}
let _e1233 = phi_6953_;
let _e1234 = back_1[3u];
let _e1241 = given.uPad;
let _e1246 = btLow;
let _e1253 = btLow;
param_280 = 0f;
param_281 = 0.03f;
param_282 = abs((_e663 - 0.015f));
let _e1259 = btFall_f((&param_280), (&param_281), (&param_282));
let _e1262 = sl_1[2u];
let _e1268 = given.uPhrase;
let _e1272 = given.uKind[3i];
param_283 = (_e685 - vec2<f32>(-0.8f, 7.2f));
let _e1278 = btRing_f((&param_283));
param_284 = ((mix(mix(_e1173, _e1180, vec3(((_e684 * clamp((0.08f + (0.8f * _e1182)), 0f, 1f)) * (0.6f + _e1166)))), (((mix(_e1233, _e1180, vec3(clamp((0.1f + (0.95f * _e1234)), 0f, 1f))) * (1f - (0.15f * _e1241))) + (_e1246 * (0.13f * _e1241))) + (_e1134 * 0.3f)), vec3(_e664)) + ((((((_e1253 * 0.5f) + (_e1162 * 0.25f)) * _e1259) * smoothstep(-0.3f, 0.3f, _e1262)) * (0.4f + _e691)) * (vec3<f32>(1f, 1f, 1f) + (_e1272 * (1.2f * _e1268))))) + ((_e1278 * max(_e664, _e684)) * 1.4f));
param_285 = (1.5f * _e665);
let _e1284 = btAir_f((&param_284), (&param_285));
phi_6955_ = _e1284;
}
let _e1286 = phi_6955_;
let _e1288 = posts[3u];
let _e1291 = posts;
let _e1293 = ((_e1286 * (1f - _e1288)) + _e1291.xyz);
phi_6956_ = _e1293;
if _e803 {
param_286 = _e620;
param_287 = _e628;
param_288 = 0f;
let _e1294 = btR_f((&param_286), (&param_287), (&param_288));
f_3 = _e1294;
let _e1297 = f_3[3u];
phi_5937_ = _e672;
if _e672 {
let _e1299 = ro_4[0u];
let _e1302 = rd_6[0u];
phi_5937_ = (_e665 < ((4.65f - _e1299) / min(_e1302, -0.001f)));
}
let _e1307 = phi_5937_;
phi_6956_ = mix(_e1293, _e1294.xyz, vec3((_e1297 * select(1f, 0f, _e1307))));
}
let _e1313 = phi_6956_;
return _e1313;
}
fn btSetup_f() {
let _e509 = given.uOwn[0i];
let _e510 = clamp(_e509, 0f, 1f);
let _e513 = given.uOwn[2i];
let _e514 = clamp(_e513, 0f, 1f);
let _e517 = given.uOwn[3i];
btNight = clamp(-(_e509), 0f, 1f);
btFog = clamp(-(_e513), 0f, 1f);
let _e526 = given.uDrone;
let _e529 = given.uPad;
btTide = smoothstep(0.1f, 1.1f, ((0.6f * _e526) + (0.4f * _e529)));
let _e536 = given.uLoop;
let _e537 = (6.2831855f * _e536);
btSun = normalize(vec3<f32>(-0.8f, ((0.58f - (0.26f * _e510)) + (0.04f * cos(_e537))), (0.14f + (0.08f * sin(_e537)))));
let _e546 = vec3(_e510);
let _e550 = btFog;
btSunC = (mix(vec3<f32>(1.9f, 1.6f, 1.22f), vec3<f32>(2.1f, 0.8f, 0.3f), _e546) * ((1f + (0.4f * _e514)) - (0.75f * _e550)));
let _e555 = given.uMic;
btLow = (mix((vec3<f32>(0.8f, 0.755f, 0.67f) + vec3((0.08f * _e555))), vec3<f32>(1.15f, 0.5f, 0.24f), _e546) * mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(0.74f, 0.94f, 1.12f), vec3((_e514 * (1f - _e510)))));
btHigh = (mix(vec3<f32>(0.33f, 0.42f, 0.51f), vec3<f32>(0.3f, 0.27f, 0.44f), _e546) * mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(0.3f, 0.66f, 1.25f), vec3(_e514)));
let _e569 = btHigh;
let _e570 = btLow;
let _e572 = btFog;
btHigh = mix(_e569, (_e570 * 0.8f), vec3(_e572));
let _e577 = given.uOwn[7i];
if (_e577 < 0f) {
let _e579 = btSun;
btSun = normalize(mix(_e579, vec3<f32>(0.03f, 0.115f, 0.95f), vec3(max(-(_e577), 0f))));
}
let _e585 = btSunC;
let _e586 = btNight;
btSunC = mix(_e585, vec3<f32>(0.3f, 0.38f, 0.56f), vec3(_e586));
let _e589 = btLow;
let _e590 = btNight;
btLow = mix(_e589, vec3<f32>(0.085f, 0.13f, 0.2f), vec3(_e590));
let _e593 = btHigh;
let _e594 = btNight;
btHigh = mix(_e593, vec3<f32>(0.012f, 0.024f, 0.06f), vec3(_e594));
let _e597 = vec3(clamp(-(_e517), 0f, 1f));
let _e599 = vec3(clamp(_e517, 0f, 1f));
btMud = mix(mix(vec3<f32>(0.225f, 0.18f, 0.145f), vec3<f32>(0.06f, 0.052f, 0.05f), _e597), vec3<f32>(0.66f, 0.58f, 0.45f), _e599);
btSea = mix(mix(vec3<f32>(0.08f, 0.125f, 0.12f), vec3<f32>(0.03f, 0.028f, 0.022f), _e597), vec3<f32>(0.06f, 0.4f, 0.38f), _e599);
btRock = mix(mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(0.38f, 0.41f, 0.46f), _e597), vec3<f32>(1.7f, 1.6f, 1.4f), _e599);
if (_e577 > 0f) {
let _e606 = btMud;
let _e607 = max(_e577, 0f);
btMud = mix(_e606, vec3<f32>(0.72f, 0.77f, 0.84f), vec3(_e607));
let _e610 = btRock;
btRock = mix(_e610, vec3<f32>(1.3f, 1.4f, 1.55f), vec3((_e607 * 0.6f)));
}
return;
}
fn render_f(p_9: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_289: vec2<f32>;
var param_290: vec2<f32>;
var param_291: vec3<f32>;
var h_4: vec2<f32>;
var param_292: vec2<f32>;
var param_293: f32;
var param_294: f32;
var param_295: f32;
var phi_6963_: f32;
var phi_6964_: f32;
var phi_6965_: vec2<f32>;
var phi_6052_: bool;
var phi_6966_: vec3<f32>;
var phi_6967_: vec3<f32>;
var phi_6970_: vec3<f32>;
var phi_6968_: i32;
var phi_6969_: vec3<f32>;
var local_23: vec3<f32>;
var local_24: vec3<f32>;
btSetup_f();
let _e518 = given.uOwn[4i];
let _e520 = clamp(-(_e518), 0f, 1f);
let _e521 = clamp(_e518, 0f, 1f);
let _e523 = given.uVar;
let _e524 = (_e523 > 0.5f);
let _e527 = given.uRes[0u];
let _e530 = given.uRes[1u];
let _e533 = (1f - smoothstep(0.7f, 1.3f, (_e527 / _e530)));
if _e524 {
phi_6963_ = 1f;
} else {
phi_6963_ = ((1.3f + (0.65f * _e521)) * (1f - (0.2f * _e533)));
}
let _e540 = phi_6963_;
btF = _e540;
if _e524 {
phi_6964_ = ((1.6f - (0.85f * _e520)) + (1.2f * _e521));
} else {
phi_6964_ = (4.2f - (2.3f * _e520));
}
let _e548 = phi_6964_;
btH = _e548;
if _e524 {
let _e557 = given.uOwn[6i];
phi_6965_ = (vec2<f32>(0.15f, ((-0.03f - (0.06f * _e520)) + (0.1f * _e521))) - vec2<f32>(((0.12f * _e533) - (0.35f * max(-(_e557), 0f))), 0f));
} else {
phi_6965_ = vec2<f32>(((-0.14f * _e521) - (0.1f * _e533)), ((0.25f - (0.13f * _e520)) + (0.2f * _e521)));
}
let _e573 = phi_6965_;
btHor = _e573;
if _e524 {
let _e576 = given.uOwn[0i];
let _e581 = btSun[2u];
btSun = normalize(vec3<f32>(-0.42f, (0.85f - (0.25f * clamp(_e576, 0f, 1f))), (0.3f + (_e581 * 0.2f))));
}
phi_6052_ = _e524;
if _e524 {
let _e588 = given.uOwn[7i];
phi_6052_ = (_e588 < 0f);
}
let _e591 = phi_6052_;
if _e591 {
let _e592 = btSun;
let _e595 = given.uOwn[7i];
btSun = normalize(mix(_e592, vec3<f32>(-0.05f, 0.2f, 0.95f), vec3(max(-(_e595), 0f))));
}
let _e601 = btF;
btPx = (1f / (_e530 * _e601));
let _e605 = btHor[1u];
let _e607 = (*p_9)[1u];
let _e609 = btHor[1u];
btDown = ((_e605 - _e607) / (_e609 + 0.5f));
if _e524 {
let _e612 = (*p_9);
param_289 = _e612;
let _e613 = btPier_f((&param_289));
phi_6966_ = _e613;
} else {
let _e614 = (*p_9);
param_290 = _e614;
let _e615 = btHarbour_f((&param_290));
phi_6966_ = _e615;
}
let _e617 = phi_6966_;
param_291 = (_e617 * 1.4f);
let _e619 = screenOf_f((&param_291));
let _e622 = given.uOwn[7i];
phi_6967_ = _e619;
if (_e622 < 0f) {
phi_6967_ = min(_e619, vec3<f32>(1f, 1f, 1f));
}
let _e626 = phi_6967_;
let _e631 = mix(_e626, ((_e626 * _e626) * (vec3<f32>(3f, 3f, 3f) - (_e626 * 2f))), vec3<f32>(0.5f, 0.5f, 0.5f));
phi_6969_ = _e631;
if (_e622 > 0f) {
phi_6970_ = _e631;
phi_6968_ = 0i;
loop {
let _e634 = phi_6970_;
let _e636 = phi_6968_;
local_24 = _e634;
if (_e636 < 3i) {
let _e638 = f32(_e636);
let _e641 = (*p_9);
let _e644 = given.uTime;
let _e653 = ((_e641 * (9f + (7f * _e638))) + vec2<f32>((0.6f * sin(((_e644 * 0.2f) + _e638))), (_e644 * (0.9f + (0.2f * _e638)))));
let _e654 = floor(_e653);
param_292 = (_e654 + vec2((31f * _e638)));
let _e658 = hash22_f((&param_292));
h_4 = _e658;
let _e662 = h_4[0u];
param_293 = 0.02f;
param_294 = (0.05f + (0.05f * _e662));
param_295 = length((((_e653 - _e654) - vec2<f32>(0.25f, 0.25f)) - (_e658 * 0.5f)));
let _e670 = btFall_f((&param_293), (&param_294), (&param_295));
let _e673 = h_4[1u];
local_23 = mix(_e634, vec3<f32>(0.94f, 0.96f, 1f), vec3((((max(_e622, 0f) * 0.8f) * _e670) * step(0.45f, _e673))));
continue;
} else {
break;
}
continuing {
let _e689 = local_23;
phi_6970_ = _e689;
phi_6968_ = (_e636 + 1i);
}
}
let _e693 = local_24;
phi_6969_ = _e693;
}
let _e680 = phi_6969_;
return _e680;
}
fn worldStand_f(p_10: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_296: f32;
var phi_6971_: f32;
let _e511 = given.uStand[0u];
param_296 = _e511;
let _e512 = rot_f((&param_296));
let _e513 = (*p_10);
(*p_10) = (_e512 * _e513);
let _e517 = given.uBend[0u];
if (_e517 > 1.5f) {
let _e519 = (6.2831855f / _e517);
let _e520 = (*p_10);
let _e521 = length(_e520);
if (_e521 > 0.00001f) {
let _e524 = (*p_10)[1u];
let _e526 = (*p_10)[0u];
phi_6971_ = atan2(_e524, _e526);
} else {
phi_6971_ = 0f;
}
let _e529 = phi_6971_;
let _e536 = abs(((_e529 - (floor((_e529 / _e519)) * _e519)) - (3.1415927f / _e517)));
(*p_10) = (vec2<f32>(cos(_e536), sin(_e536)) * _e521);
}
let _e543 = given.uBend[1u];
let _e545 = (*p_10);
let _e546 = (*p_10);
let _e551 = (*p_10);
(*p_10) = (_e551 * max(0.2f, (1f + ((0.55f * _e543) * dot(_e545, _e546)))));
let _e555 = given.uBend[2u];
let _e558 = (*p_10)[1u];
let _e561 = given.uTime;
let _e565 = (*p_10)[1u];
let _e573 = (*p_10)[0u];
let _e578 = (*p_10)[0u];
let _e587 = (*p_10);
(*p_10) = (_e587 + (vec2<f32>((sin(((_e558 * 9f) + (_e561 * 0.53f))) + (0.6f * sin(((_e565 * 21f) - (_e561 * 0.71f))))), (sin(((_e573 * 8f) - (_e561 * 0.47f))) + (0.6f * sin(((_e578 * 19f) + (_e561 * 0.67f)))))) * (0.02f * _e555)));
let _e589 = (*p_10);
let _e592 = given.uStand[3u];
let _e596 = given.uStand;
return ((_e589 / vec2(_e592)) + _e596.yz);
}
fn main_1() {
var param_297: vec2<f32>;
var param_298: vec2<f32>;
var param_299: vec3<f32>;
var param_300: vec2<f32>;
var param_301: vec3<f32>;
var param_302: f32;
var param_303: vec3<f32>;
var param_304: vec2<f32>;
var phi_6782_: vec2<f32>;
var phi_6783_: vec3<f32>;
let _e516 = gl_FragCoord_1[0u];
let _e519 = given.uRes[1u];
let _e521 = gl_FragCoord_1[1u];
let _e523 = gl_FragCoord_1;
let _e528 = vec4<f32>(_e516, (_e519 - _e521), _e523.z, _e523.w).xy;
let _e530 = given.uRes;
let _e534 = ((_e528 - (_e530 * 0.5f)) / vec2(_e519));
let _e536 = given.uSize;
let _e539 = (_e534 / vec2((0.5f + _e536)));
let _e541 = given.uWorld;
let _e542 = (_e541 > 0.5f);
phi_6782_ = _e539;
if _e542 {
param_297 = _e539;
let _e543 = worldStand_f((&param_297));
phi_6782_ = _e543;
}
let _e545 = phi_6782_;
param_298 = _e545;
let _e546 = render_f((&param_298));
let _e547 = max(_e546, vec3<f32>(0f, 0f, 0f));
phi_6783_ = _e547;
if _e542 {
param_299 = _e547;
param_300 = _e534;
let _e548 = worldColour_f((&param_299), (&param_300));
phi_6783_ = _e548;
}
let _e550 = phi_6783_;
param_301 = _e550;
let _e552 = given.uHue;
param_302 = _e552;
let _e553 = hueShift_f((&param_301), (&param_302));
param_303 = _e553;
let _e554 = grade_f((&param_303));
let _e556 = given.uTime;
param_304 = (_e528 + vec2((fract(_e556) * 91.7f)));
let _e561 = hash21_f((&param_304));
let _e566 = clamp((_e554 + vec3(((_e561 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e566.x, _e566.y, _e566.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
