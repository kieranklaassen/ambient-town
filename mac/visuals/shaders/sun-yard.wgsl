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
@group(0) @binding(1)
var uMapT: texture_2d<f32>;
@group(0) @binding(2)
var uMapS: sampler;
@group(0) @binding(0)
var<storage> given: U;
var<private> syNight: f32;
var<private> syDusk: f32;
var<private> syLime: f32;
var<private> syDark: f32;
var<private> sySnow: f32;
var<private> syWet: f32;
var<private> syClear: f32;
var<private> syThick: f32;
var<private> syE: vec3<f32>;
var<private> syM: vec3<f32>;
var<private> syH0_: f32;
var<private> syH: f32;
var<private> syS: vec3<f32>;
var<private> syC: vec3<f32>;
var<private> syBowl: vec3<f32>;
var<private> syBR: f32;
var<private> syPool: f32;
var<private> syRingN: vec3<f32>;
var<private> sySunC: vec3<f32>;
var<private> sySkyC: vec3<f32>;
var<private> syBounce: vec3<f32>;
var<private> syOr: vec3<f32>;
var<private> syRd: vec3<f32>;
var<private> syPx: f32;
var<private> syNear: f32;
var<private> syT: f32;
var<private> syId: i32;
var<private> syN: vec3<f32>;
var<private> syQ: vec3<f32>;
var<private> syK: f32;
var<private> sySun: f32;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e490 = (*p);
(*p) = fract((_e490 * vec2<f32>(105.354f, 406.228f)));
let _e493 = (*p);
let _e494 = (*p);
let _e497 = (*p);
(*p) = (_e497 + vec2(dot(_e493, (_e494 + vec2<f32>(47.04f, 47.04f)))));
let _e501 = (*p)[0u];
let _e503 = (*p)[1u];
return fract((_e501 * _e503));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e490 = (*c);
let _e498 = (*c)[2u];
let _e502 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e490.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e502)) * _e498);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e492 = (*c_1);
let _e497 = (*c_1);
let _e503 = (*c_1)[2u];
let _e505 = (*c_1)[1u];
let _e508 = mix(vec4<f32>(_e492.z, _e492.y, -1f, 0.6666667f), vec4<f32>(_e497.y, _e497.z, 0f, -0.33333334f), vec4(step(_e503, _e505)));
q = _e508;
let _e511 = (*c_1)[0u];
let _e516 = (*c_1)[0u];
let _e521 = q[0u];
let _e522 = (*c_1)[0u];
r = mix(vec4<f32>(_e508.x, _e508.y, _e508.w, _e511), vec4<f32>(_e516, _e508.y, _e508.z, _e508.x), vec4(step(_e521, _e522)));
let _e527 = r[0u];
let _e529 = r[3u];
let _e531 = r[1u];
let _e533 = (_e527 - min(_e529, _e531));
let _e535 = r[2u];
let _e536 = r[3u];
let _e537 = r[1u];
let _e544 = r[0u];
let _e547 = r[0u];
return vec3<f32>(abs((_e535 + ((_e536 - _e537) / ((6f * _e533) + 0.000001f)))), (_e533 / (_e544 + 0.000001f)), _e547);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_5456_: bool;
let _e494 = given.uCalm;
let _e495 = (_e494 <= 0f);
phi_5456_ = _e495;
if _e495 {
let _e497 = given.uPull;
phi_5456_ = (_e497 <= 0f);
}
let _e500 = phi_5456_;
if _e500 {
let _e501 = (*c_2);
return _e501;
}
let _e502 = (*c_2);
param = _e502;
let _e503 = gradeToHsv_f((&param));
h = _e503;
let _e505 = given.uArcMid;
let _e507 = given.uArcWide;
let _e509 = h[0u];
let _e517 = h[1u];
let _e520 = h[2u];
param_1 = vec3<f32>(fract((_e505 + (_e507 * sin((6.2831855f * (_e509 - 0.32f)))))), (_e517 * 0.9f), _e520);
let _e522 = gradeToRgb_f((&param_1));
let _e523 = (*c_2);
let _e525 = given.uPull;
(*c_2) = mix(_e523, _e522, vec3(_e525));
let _e528 = (*c_2);
let _e530 = (*c_2);
(*c_2) = mix(_e530, vec3(dot(_e528, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e494));
let _e534 = min(_e494, 0.5f);
let _e535 = (*c_2);
return ((_e535 * (1f - (0.2f * _e534))) + vec3((0.024f * _e534)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e491 = (*turn);
let _e492 = (_e491 * 6.2831855f);
let _e493 = cos(_e492);
let _e494 = (*c_3);
let _e496 = (*c_3);
let _e501 = (*c_3);
return (((_e494 * _e493) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e496) * sin(_e492))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e501)) * (1f - _e493)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e490 = (*c_4);
return dot(_e490, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_5907_: f32;
var phi_5908_: vec3<f32>;
var phi_5909_: f32;
let _e494 = (*c_5);
let _e498 = given.uTouch[0u];
(*c_5) = (min(_e494, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e498)));
let _e502 = (*c_5);
let _e505 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e502, vec3((1f + (select(1.1f, 0.7f, (_e505 < 0f)) * _e505)))), vec3<f32>(0f, 0f, 0f));
let _e513 = (*c_5);
param_2 = _e513;
let _e514 = worldLight_f((&param_2));
let _e517 = given.uTouch[3u];
phi_5907_ = _e514;
if (_e517 > 0f) {
let _e519 = (*c_5);
(*c_5) = max((_e519 + vec3((_e517 * (1f - (2f * min(_e514, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e527 = (*c_5);
param_3 = _e527;
let _e528 = worldLight_f((&param_3));
phi_5907_ = _e528;
}
let _e530 = phi_5907_;
let _e532 = given.uToned;
if (_e532 > 0f) {
let _e534 = clamp(_e530, 0f, 1f);
if (_e534 < 0.5f) {
let _e538 = given.uTones[0i];
let _e541 = given.uTones[1i];
phi_5908_ = mix(_e538, _e541, vec3(smoothstep(0f, 0.5f, _e534)));
} else {
let _e547 = given.uTones[1i];
let _e550 = given.uTones[2i];
phi_5908_ = mix(_e547, _e550, vec3(smoothstep(0.5f, 1f, _e534)));
}
let _e555 = phi_5908_;
let _e556 = (*c_5);
(*c_5) = mix(_e556, _e555, vec3(_e532));
}
let _e559 = (*c_5);
param_4 = _e559;
let _e560 = worldLight_f((&param_4));
let _e562 = (*c_5);
let _e565 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e560), _e562, vec3((1f + (select(1.2f, 1f, (_e565 < 0f)) * _e565)))), vec3<f32>(0f, 0f, 0f));
let _e575 = given.uMist[3u];
if (_e575 > 0f) {
let _e578 = (*p_1)[1u];
let _e580 = clamp((0.5f + _e578), 0f, 1f);
let _e582 = given.uMistFrom;
if (_e582 < 0f) {
phi_5909_ = mix(1f, (1f - _e580), -(_e582));
} else {
phi_5909_ = mix(1f, _e580, _e582);
}
let _e589 = phi_5909_;
let _e590 = (*c_5);
let _e592 = given.uMist;
(*c_5) = mix(_e590, _e592.xyz, vec3(clamp((_e575 * mix(1f, (1.4f * _e589), abs(_e582))), 0f, 1f)));
}
let _e601 = (*c_5);
let _e603 = given.uEdge;
let _e604 = (*p_1);
return (_e601 * (1f - (_e603 * smoothstep(0.3f, 1.05f, length((_e604 * vec2<f32>(0.8f, 1.1f)))))));
}
fn rot_f(a: ptr<function, f32>) -> mat2x2<f32> {
let _e490 = (*a);
let _e491 = cos(_e490);
let _e492 = (*a);
let _e493 = sin(_e492);
return mat2x2<f32>(vec2<f32>(_e491, -(_e493)), vec2<f32>(_e493, _e491));
}
fn syIn_f(d: ptr<function, f32>, w: ptr<function, f32>) -> f32 {
let _e491 = (*w);
let _e493 = (*w);
let _e494 = (*d);
return (1f - smoothstep(-(_e491), _e493, _e494));
}
fn noise_f(p_2: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_5: vec2<f32>;
var param_6: vec2<f32>;
var param_7: vec2<f32>;
var param_8: vec2<f32>;
let _e495 = (*p_2);
let _e496 = floor(_e495);
let _e497 = (*p_2);
let _e498 = fract(_e497);
f = ((_e498 * _e498) * (vec2<f32>(3f, 3f) - (_e498 * 2f)));
param_5 = _e496;
let _e503 = hash21_f((&param_5));
param_6 = (_e496 + vec2<f32>(1f, 0f));
let _e505 = hash21_f((&param_6));
let _e507 = f[0u];
param_7 = (_e496 + vec2<f32>(0f, 1f));
let _e510 = hash21_f((&param_7));
param_8 = (_e496 + vec2<f32>(1f, 1f));
let _e512 = hash21_f((&param_8));
let _e513 = f[0u];
let _e516 = f[1u];
return mix(mix(_e503, _e505, _e507), mix(_e510, _e512, _e513), _e516);
}
fn screenOf_f(light: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e490 = (*light);
(*light) = max(_e490, vec3<f32>(0f, 0f, 0f));
let _e492 = (*light);
let _e493 = (*light);
let _e497 = (*light);
(*light) = ((_e492 * (vec3<f32>(1f, 1f, 1f) + (_e493 * 0.18f))) / (vec3<f32>(1f, 1f, 1f) + _e497));
let _e500 = (*light);
return pow(_e500, vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn hash31_f(p_3: ptr<function, vec3<f32>>) -> f32 {
let _e490 = (*p_3);
(*p_3) = fract((_e490 * 0.1031f));
let _e493 = (*p_3);
let _e494 = (*p_3);
let _e498 = (*p_3);
(*p_3) = (_e498 + vec3(dot(_e493, (_e494.zyx + vec3<f32>(31.32f, 31.32f, 31.32f)))));
let _e502 = (*p_3)[0u];
let _e504 = (*p_3)[1u];
let _e507 = (*p_3)[2u];
return fract(((_e502 + _e504) * _e507));
}
fn noise_ff(p_4: ptr<function, vec3<f32>>) -> f32 {
var f_1: vec3<f32>;
var param_9: vec3<f32>;
var param_10: vec3<f32>;
var param_11: vec3<f32>;
var param_12: vec3<f32>;
var param_13: vec3<f32>;
var param_14: vec3<f32>;
var param_15: vec3<f32>;
var param_16: vec3<f32>;
let _e499 = (*p_4);
let _e500 = floor(_e499);
let _e501 = (*p_4);
let _e502 = fract(_e501);
f_1 = ((_e502 * _e502) * (vec3<f32>(3f, 3f, 3f) - (_e502 * 2f)));
param_9 = _e500;
let _e507 = hash31_f((&param_9));
param_10 = (_e500 + vec3<f32>(1f, 0f, 0f));
let _e509 = hash31_f((&param_10));
let _e511 = f_1[0u];
param_11 = (_e500 + vec3<f32>(0f, 1f, 0f));
let _e514 = hash31_f((&param_11));
param_12 = (_e500 + vec3<f32>(1f, 1f, 0f));
let _e516 = hash31_f((&param_12));
let _e517 = f_1[0u];
let _e520 = f_1[1u];
param_13 = (_e500 + vec3<f32>(0f, 0f, 1f));
let _e523 = hash31_f((&param_13));
param_14 = (_e500 + vec3<f32>(1f, 0f, 1f));
let _e525 = hash31_f((&param_14));
let _e526 = f_1[0u];
param_15 = (_e500 + vec3<f32>(0f, 1f, 1f));
let _e529 = hash31_f((&param_15));
param_16 = (_e500 + vec3<f32>(1f, 1f, 1f));
let _e531 = hash31_f((&param_16));
let _e532 = f_1[0u];
let _e534 = f_1[1u];
let _e537 = f_1[2u];
return mix(mix(mix(_e507, _e509, _e511), mix(_e514, _e516, _e517), _e520), mix(mix(_e523, _e525, _e526), mix(_e529, _e531, _e532), _e534), _e537);
}
fn hash11_f(n: ptr<function, f32>) -> f32 {
let _e490 = (*n);
return fract((sin((_e490 * 127.1f)) * 43758.547f));
}
fn sySky_f(rd: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e491 = (*rd)[1u];
let _e493 = syDusk;
let _e497 = given.uDrone;
let _e500 = syClear;
let _e503 = syClear;
let _e506 = syDusk;
let _e509 = syNight;
let _e512 = syNight;
let _e515 = sySnow;
let _e517 = syNight;
let _e523 = (1f - smoothstep(-0.05f, 0.7f, max(_e491, 0f)));
let _e526 = syThick;
return mix(mix(mix(mix(mix(vec3<f32>(1.75f, 1.22f, 0.74f), vec3<f32>(1.7f, 0.6f, 0.26f), vec3(_e493)), vec3<f32>(0.3f, 0.62f, 0.95f), vec3(_e503)), vec3<f32>(0.06f, 0.085f, 0.16f), vec3(_e509)), vec3<f32>(0.72f, 0.76f, 0.8f), vec3(((0.6f * _e515) * (1f - _e517)))), mix(mix(mix(mix(vec3<f32>(0.25f, 0.66f, 0.82f), vec3<f32>(0.06f, 0.25f, 0.58f), vec3(_e497)), vec3<f32>(0.02f, 0.1f, 0.34f), vec3(_e500)), vec3<f32>(0.36f, 0.26f, 0.52f), vec3(_e506)), vec3<f32>(0.01f, 0.016f, 0.05f), vec3(_e512)), vec3(((1f - (_e523 * _e523)) * (1f - (0.85f * _e526)))));
}
fn kindColour_f(k: ptr<function, f32>) -> vec3<f32> {
let _e490 = (*k);
(*k) = clamp(_e490, 0f, 4f);
let _e492 = (*k);
let _e494 = i32(floor(_e492));
let _e497 = given.uKind[_e494];
let _e502 = given.uKind[min((_e494 + 1i), 4i)];
let _e503 = (*k);
return mix(_e497, _e502, vec3(fract(_e503)));
}
fn syBell_f(x: ptr<function, f32>) -> f32 {
let _e490 = (*x);
let _e492 = (*x);
return exp((-(_e490) * _e492));
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_382_: bool;
var phi_389_: bool;
var phi_396_: bool;
let _e491 = (*uv)[0u];
let _e492 = (_e491 < 0f);
phi_382_ = _e492;
if !(_e492) {
let _e494 = (*uv)[0u];
phi_382_ = (_e494 > 1f);
}
let _e497 = phi_382_;
phi_389_ = _e497;
if !(_e497) {
let _e500 = (*uv)[1u];
phi_389_ = (_e500 < 0f);
}
let _e503 = phi_389_;
phi_396_ = _e503;
if !(_e503) {
let _e506 = (*uv)[1u];
phi_396_ = (_e506 > 1f);
}
let _e509 = phi_396_;
if _e509 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e510 = (*uv);
let _e511 = textureSample(uMapT, uMapS, _e510);
return _e511;
}
fn syInk_f(c_6: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e490 = (*c_6);
let _e493 = (*c_6);
return (max(mix(vec3(dot(_e490, vec3<f32>(0.3f, 0.59f, 0.11f))), _e493, vec3<f32>(1.3f, 1.3f, 1.3f)), vec3<f32>(0.02f, 0.02f, 0.02f)) * 0.62f);
}
fn syTick_f(x_1: ptr<function, f32>, every: ptr<function, f32>, w_1: ptr<function, f32>, px: ptr<function, f32>) -> f32 {
var param_17: f32;
var param_18: f32;
let _e495 = (*x_1);
let _e496 = (*every);
let _e502 = (*every);
let _e504 = (*w_1);
param_17 = ((abs((fract(((_e495 / _e496) + 0.5f)) - 0.5f)) * _e502) - _e504);
let _e506 = (*px);
param_18 = _e506;
let _e507 = syIn_f((&param_17), (&param_18));
let _e508 = (*w_1);
let _e510 = (*px);
return (_e507 * min(1f, ((2f * _e508) / _e510)));
}
fn syScale_f(c_7: ptr<function, vec3<f32>>, al: ptr<function, f32>, tau: ptr<function, f32>, ap: ptr<function, f32>, tp: ptr<function, f32>, tall: ptr<function, f32>, own: ptr<function, bool>, glow: ptr<function, vec3<f32>>) -> vec3<f32> {
var param_19: f32;
var param_20: f32;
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
var param_36: vec3<f32>;
var m: vec4<f32>;
var param_37: vec2<f32>;
var f_2: vec2<f32>;
var param_38: f32;
var param_39: f32;
var param_40: vec3<f32>;
var param_41: f32;
var phi_5670_: f32;
var phi_5671_: vec3<f32>;
let _e522 = (*tau);
let _e523 = abs(_e522);
let _e524 = syDark;
let _e526 = mix(vec3<f32>(0.1f, 0.12f, 0.17f), vec3<f32>(0.04f, 0.04f, 0.04f), vec3(_e524));
(*glow) = vec3<f32>(0f, 0f, 0f);
let _e527 = (*ap);
let _e529 = (*al);
param_19 = _e529;
param_20 = 0.09817477f;
param_21 = 0.002f;
param_22 = (_e527 * 1.2f);
let _e530 = syTick_f((&param_19), (&param_20), (&param_21), (&param_22));
let _e535 = (*c_7);
(*c_7) = (_e535 * (1f - ((0.25f * _e530) * step(0.16f, _e523))));
let _e537 = (*al);
param_23 = _e537;
param_24 = 0.016362462f;
param_25 = 0.0024f;
let _e538 = (*ap);
param_26 = _e538;
let _e539 = syTick_f((&param_23), (&param_24), (&param_25), (&param_26));
let _e542 = (*al);
param_27 = _e542;
param_28 = 0.049087387f;
param_29 = 0.004f;
let _e543 = (*ap);
param_30 = _e543;
let _e544 = syTick_f((&param_27), (&param_28), (&param_29), (&param_30));
param_31 = (min(abs((_e523 - 0.68f)), abs((_e523 - 0.15f))) - 0.012f);
let _e554 = (*tp);
param_32 = _e554;
let _e555 = syIn_f((&param_31), (&param_32));
let _e556 = (*tp);
let _e560 = (*c_7);
(*c_7) = mix(_e560, _e526, vec3(((clamp(max(((_e539 * step(0.82f, _e523)) + (_e544 * step(0.7f, _e523))), (_e555 * min(1f, (0.03f / _e556)))), 0f, 1f) * 0.85f) * step(_e523, 1f))));
let _e568 = (*al);
let _e572 = i32(clamp((_e568 * 10.185916f), 0f, 15.99f));
let _e575 = given.uBands[_e572];
param_33 = (_e523 - 0.14f);
let _e577 = (*tp);
param_34 = _e577;
let _e578 = syIn_f((&param_33), (&param_34));
let _e579 = (*al);
let _e582 = (*al);
let _e584 = ((_e578 * step(0f, _e579)) * step(_e582, 1.5707964f));
let _e585 = f32(_e572);
param_35 = (_e585 * 0.25f);
let _e587 = kindColour_f((&param_35));
param_36 = _e587;
let _e588 = syInk_f((&param_36));
let _e589 = (*c_7);
let _e590 = (*c_7);
let _e600 = given.uEnergy;
(*c_7) = mix(_e589, mix(mix(_e590, (_e526 * 1.6f), vec3(((_e585 - (floor((_e585 / 2f)) * 2f)) * 0.75f))), _e588, vec3(clamp((_e575 * (0.5f + _e600)), 0f, 1f))), vec3(_e584));
let _e613 = (*glow);
(*glow) = (_e613 + (((((_e588 * _e575) * _e575) * 0.5f) * _e584) * _e600));
let _e615 = (*al);
let _e616 = syH0_;
let _e620 = floor((((_e615 - _e616) + 0.3f) * 23.333332f));
let _e621 = syH0_;
let _e625 = ((_e621 - 0.3f) + ((_e620 + 0.5f) * 0.042857144f));
let _e627 = ((_e523 - 0.16f) * 7.8431373f);
let _e628 = floor(_e627);
let _e629 = syH0_;
let _e634 = (acos(clamp(((_e629 - _e625) * 3.3333333f), -1f, 1f)) * 0.15915494f);
let _e635 = (*tau);
if (_e635 > 0f) {
phi_5670_ = (1f - _e634);
} else {
phi_5670_ = _e634;
}
let _e639 = phi_5670_;
param_37 = vec2<f32>(_e639, (0.2f + (0.2f * _e628)));
let _e643 = piece_f((&param_37));
m = _e643;
let _e644 = (*al);
let _e649 = (*tall);
f_2 = vec2<f32>((_e644 - _e625), (((fract(_e627) - 0.5f) * 0.1275f) * _e649));
let _e653 = m[3u];
let _e655 = clamp((_e653 * 1.4f), 0f, 1f);
let _e658 = (0.11f + (0.37f * sqrt(_e655)));
let _e661 = f_2[0u];
let _e664 = f_2[1u];
param_38 = ((abs(_e661) + abs(_e664)) - (_e658 * 0.049285714f));
let _e669 = (*ap);
param_39 = _e669;
let _e670 = syIn_f((&param_38), (&param_39));
let _e671 = (*own);
let _e681 = (_e670 * select(0f, 1f, ((((_e671 && (_e620 >= 0f)) && (_e620 < 14f)) && (_e628 >= 0f)) && (_e628 < 4f))));
let _e682 = m[3u];
if (_e682 > 0.004f) {
let _e685 = m[3u];
param_40 = (_e643.xyz / vec3(_e685));
let _e688 = syInk_f((&param_40));
phi_5671_ = _e688;
} else {
phi_5671_ = _e526;
}
let _e690 = phi_5671_;
let _e691 = (*c_7);
(*c_7) = mix(_e691, mix((_e526 * 1.5f), _e690, vec3(clamp((_e655 * 4f), 0f, 1f))), vec3((_e681 * (0.5f + (0.5f * clamp((_e655 * 3f), 0f, 1f))))));
let _e706 = syH;
param_41 = ((_e625 - _e706) * 16.666668f);
let _e709 = syBell_f((&param_41));
let _e714 = (*glow);
(*glow) = (_e714 + ((((_e690 * _e681) * _e655) * _e709) * (1.2f + (2.2f * _e600))));
let _e716 = (*c_7);
return _e716;
}
fn syVis_f(P: ptr<function, vec3<f32>>, id: ptr<function, i32>, wide: ptr<function, f32>) -> f32 {
var param_42: f32;
var param_43: f32;
var param_44: f32;
var param_45: f32;
var param_46: f32;
var param_47: f32;
var param_48: f32;
var param_49: f32;
var param_50: f32;
var param_51: f32;
var param_52: f32;
var param_53: f32;
var param_54: f32;
var param_55: f32;
var param_56: f32;
var param_57: f32;
var g: vec3<f32>;
var param_58: f32;
var param_59: f32;
var phi_1949_: bool;
var phi_5662_: f32;
var phi_5663_: f32;
var phi_2108_: bool;
var phi_2109_: bool;
var phi_5666_: f32;
var phi_5665_: f32;
var phi_5669_: f32;
var phi_5664_: f32;
let _e511 = (*P);
let _e512 = syC;
let _e513 = (_e511 - _e512);
let _e514 = syM;
let _e515 = dot(_e513, _e514);
let _e516 = syE;
let _e517 = dot(_e513, _e516);
let _e518 = syH;
let _e519 = cos(_e518);
let _e520 = syH;
let _e521 = sin(_e520);
let _e523 = (*P)[0u];
let _e525 = (-0.42f - _e523);
let _e528 = ((_e525 * _e521) - (_e515 * _e519));
let _e530 = (_e515 * _e521);
let _e535 = (*wide);
let _e536 = ((0.003f + (0.005f * max(_e528, 0f))) + _e535);
let _e538 = given.uHits;
let _e547 = (*id);
let _e551 = (((_e525 * _e519) + _e530) + ((((0.06f * _e538) * (1f - _e538)) * sin(((_e517 * 23f) + (9f * _e538)))) * select(0f, 1f, (_e547 == 5i))));
let _e553 = step(0f, _e528);
syK = ((step(0.02f, _e525) * _e553) * exp(((-40f * _e551) * _e551)));
param_42 = _e551;
param_43 = _e536;
let _e559 = syIn_f((&param_42), (&param_43));
let _e562 = (*P)[2u];
let _e565 = syS[2u];
param_44 = ((_e562 + ((_e525 / _e521) * _e565)) - 6.95f);
param_45 = 0.05f;
let _e569 = syIn_f((&param_44), (&param_45));
let _e571 = (1f - ((_e559 * _e553) * _e569));
let _e572 = (*id);
let _e573 = (_e572 != 5i);
phi_1949_ = _e573;
if _e573 {
phi_1949_ = (((_e525 * _e525) + (_e515 * _e515)) > 5.4701242f);
}
let _e579 = phi_1949_;
phi_5662_ = _e571;
if (_e579 && (_e528 > 0f)) {
param_46 = (_e551 - (2.34f * _e519));
param_47 = _e536;
let _e584 = syIn_f((&param_46), (&param_47));
param_48 = (abs(_e517) - 0.46f);
param_49 = _e536;
let _e587 = syIn_f((&param_48), (&param_49));
phi_5662_ = (_e571 * (1f - (_e584 * _e587)));
}
let _e592 = phi_5662_;
let _e594 = syM[2u];
let _e598 = (*P);
let _e600 = (vec2<f32>(-2.62f, (0.04f - (0.2f * _e594))) - _e598.xz);
let _e601 = syS;
let _e604 = syS;
let _e606 = syS;
let _e610 = (dot(_e600, _e601.xz) / max(dot(_e604.xz, _e606.xz), 0.0001f));
let _e611 = (*id);
phi_5663_ = _e592;
if (_e611 == 1i) {
let _e613 = syS;
let _e619 = (*wide);
param_50 = (length((_e600 - (_e613.xz * _e610))) - 0.28f);
param_51 = (_e619 + 0.02f);
let _e621 = syIn_f((&param_50), (&param_51));
let _e625 = syS[1u];
let _e628 = syC[1u];
param_52 = ((_e610 * _e625) - _e628);
param_53 = 0.05f;
let _e630 = syIn_f((&param_52), (&param_53));
phi_5663_ = (_e592 * (1f - ((_e621 * step(0f, _e610)) * _e630)));
}
let _e635 = phi_5663_;
let _e636 = (*P)[0u];
let _e637 = (_e636 - 0.42f);
let _e639 = ((_e637 * _e519) - _e530);
let _e644 = (_e639 * _e639);
let _e653 = (*wide);
param_54 = ((sqrt(max((4f - _e644), 0f)) * _e519) - (_e639 * _e521));
param_55 = (0.03f + _e653);
let _e655 = syIn_f((&param_54), (&param_55));
let _e659 = (*wide);
param_56 = (abs(_e517) - 0.46f);
param_57 = (_e659 + 0.01f);
let _e661 = syIn_f((&param_56), (&param_57));
let _e666 = (*id);
let _e667 = (_e666 == 4i);
phi_2109_ = _e667;
if !(_e667) {
let _e669 = (*id);
let _e670 = (_e669 == 3i);
phi_2108_ = _e670;
if _e670 {
let _e671 = (*P)[0u];
phi_2108_ = (abs(_e671) < 0.291f);
}
let _e675 = phi_2108_;
phi_2109_ = _e675;
}
let _e677 = phi_2109_;
let _e678 = (*id);
phi_5666_ = select((1f - (((step(((_e637 * _e637) + (_e515 * _e515)), 4.04f) * step(_e644, 4f)) * _e655) * _e661)), _e635, (_e525 > -0.001f));
if (_e678 == 3i) {
phi_5666_ = 1f;
}
let _e681 = phi_5666_;
phi_5665_ = _e681;
if _e677 {
let _e682 = (*wide);
let _e684 = (*wide);
let _e688 = (*P)[0u];
phi_5665_ = smoothstep((-0.01f - _e682), (0.01f + _e684), ((0.29f + (_e530 / _e519)) - _e688));
}
let _e692 = phi_5665_;
let _e694 = given.uVar;
phi_5664_ = _e692;
if (_e694 > 0.5f) {
let _e696 = (*P);
let _e697 = (_e696 - vec3<f32>(1.9f, 0f, -5.6f));
g = _e697;
let _e699 = syS;
let _e702 = g[1u];
let _e705 = syS[1u];
let _e709 = (_e697.xz - ((_e699.xz * _e702) / vec2(max(_e705, 0.05f))));
let _e710 = syRingN;
let _e711 = syS;
let _e712 = dot(_e710, _e711);
let _e713 = syS;
let _e714 = syRingN;
let _e723 = length((_e697 - ((_e713 * dot(_e697, _e714)) / vec3(select(_e712, 0.05f, (abs(_e712) < 0.05f))))));
let _e724 = (*wide);
let _e725 = (0.007f + _e724);
let _e726 = (*wide);
let _e728 = (*wide);
param_58 = (abs((_e723 - 0.17f)) - 0.04f);
param_59 = _e725;
let _e736 = syIn_f((&param_58), (&param_59));
let _e753 = (*id);
phi_5669_ = _e692;
if (_e753 == 10i) {
phi_5669_ = ((smoothstep((-0.012f - _e726), (0.012f + _e728), (1.5f - length(_e709))) * (1f - _e736)) * (1f - (((0.8f * (1f - smoothstep(0.004f, (_e724 + 0.018f), abs(dot(_e709, vec2<f32>(-0.42f, 0.907f)))))) * min(1f, ((0.012f / _e725) + 0.3f))) * step(0.17f, _e723))));
}
let _e756 = phi_5669_;
phi_5664_ = _e756;
}
let _e758 = phi_5664_;
return _e758;
}
fn syShade_f(ro: ptr<function, vec3<f32>>, rd_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var P_1: vec3<f32>;
var n_1: vec3<f32>;
var param_60: vec3<f32>;
var param_61: i32;
var param_62: f32;
var q_1: vec2<f32>;
var param_63: vec2<f32>;
var param_64: vec2<f32>;
var param_65: vec2<f32>;
var param_66: vec2<f32>;
var g_1: vec2<f32>;
var param_67: f32;
var sm: vec2<f32>;
var param_68: vec2<f32>;
var param_69: f32;
var param_70: f32;
var dq: vec2<f32>;
var param_71: f32;
var param_72: f32;
var param_73: f32;
var param_74: f32;
var param_75: f32;
var param_76: f32;
var param_77: f32;
var param_78: f32;
var param_79: vec3<f32>;
var param_80: f32;
var d_1: vec3<f32>;
var param_81: vec3<f32>;
var param_82: f32;
var param_83: f32;
var param_84: f32;
var param_85: f32;
var param_86: f32;
var param_87: bool;
var param_88: vec3<f32>;
var param_89: f32;
var param_90: f32;
var param_91: f32;
var param_92: f32;
var param_93: f32;
var param_94: f32;
var param_95: f32;
var param_96: f32;
var param_97: f32;
var param_98: f32;
var param_99: f32;
var param_100: f32;
var param_101: f32;
var param_102: f32;
var param_103: f32;
var param_104: f32;
var param_105: f32;
var param_106: f32;
var param_107: f32;
var param_108: f32;
var param_109: f32;
var param_110: f32;
var param_111: f32;
var param_112: vec3<f32>;
var param_113: f32;
var param_114: f32;
var param_115: f32;
var param_116: f32;
var param_117: f32;
var param_118: f32;
var param_119: f32;
var param_120: f32;
var param_121: vec2<f32>;
var param_122: vec2<f32>;
var param_123: vec2<f32>;
var param_124: vec2<f32>;
var param_125: f32;
var param_126: f32;
var param_127: vec3<f32>;
var param_128: f32;
var param_129: vec2<f32>;
var param_130: f32;
var param_131: f32;
var param_132: vec2<f32>;
var param_133: vec2<f32>;
var param_134: vec3<f32>;
var param_135: f32;
var param_136: f32;
var phi_5672_: vec2<f32>;
var phi_5673_: vec2<f32>;
var phi_5675_: f32;
var phi_2987_: bool;
var phi_5784_: f32;
var phi_5676_: vec3<f32>;
var phi_5678_: f32;
var phi_5810_: f32;
var phi_5783_: f32;
var phi_5749_: vec3<f32>;
var phi_5732_: vec3<f32>;
var phi_3138_: bool;
var phi_5747_: vec3<f32>;
var phi_5730_: vec3<f32>;
var phi_5780_: f32;
var phi_5711_: f32;
var phi_5709_: f32;
var phi_5707_: f32;
var phi_5694_: f32;
var phi_5682_: f32;
var phi_3244_: bool;
var phi_5803_: f32;
var phi_5776_: f32;
var phi_5742_: vec3<f32>;
var phi_5725_: vec3<f32>;
var phi_5720_: vec3<f32>;
var phi_5802_: f32;
var phi_5775_: f32;
var phi_5741_: vec3<f32>;
var phi_5724_: vec3<f32>;
var phi_5722_: vec3<f32>;
var phi_5801_: f32;
var phi_5774_: f32;
var phi_5723_: vec3<f32>;
var phi_5736_: vec3<f32>;
var phi_5735_: vec3<f32>;
var phi_5733_: f32;
var phi_5767_: vec3<f32>;
var phi_5763_: vec3<f32>;
var phi_5759_: f32;
var phi_5760_: f32;
var phi_5761_: f32;
var phi_5824_: vec3<f32>;
var phi_5796_: f32;
var phi_5795_: vec3<f32>;
var phi_5856_: vec3<f32>;
var phi_3956_: bool;
var phi_5853_: f32;
var phi_5865_: vec3<f32>;
var phi_5857_: vec3<f32>;
var phi_5859_: vec3<f32>;
var phi_5858_: i32;
var phi_5871_: f32;
var phi_5862_: vec3<f32>;
var phi_5870_: f32;
var phi_5869_: vec3<f32>;
var phi_5868_: vec3<f32>;
var local: vec3<f32>;
var local_1: vec3<f32>;
let _e575 = (*ro);
let _e576 = (*rd_1);
let _e577 = syT;
let _e579 = (_e575 + (_e576 * _e577));
P_1 = _e579;
let _e580 = syN;
n_1 = _e580;
let _e581 = syC;
let _e582 = (_e579 - _e581);
let _e583 = syT;
let _e584 = syPx;
let _e585 = (_e583 * _e584);
let _e586 = (*rd_1);
let _e589 = max(dot(_e580, -(_e586)), 0.2f);
let _e592 = syM;
let _e593 = dot(_e582, _e592);
let _e594 = syE;
let _e595 = dot(_e582, _e594);
let _e597 = P_1[0u];
let _e599 = (abs(_e597) - 0.42f);
let _e601 = given.uVar;
let _e602 = (_e601 > 0.5f);
let _e603 = syId;
let _e604 = (_e603 == 1i);
let _e605 = syId;
let _e606 = (_e605 == 10i);
param_60 = _e579;
let _e607 = syId;
param_61 = _e607;
param_62 = ((0.6f * _e585) / _e589);
let _e608 = syVis_f((&param_60), (&param_61), (&param_62));
let _e609 = syId;
let _e612 = syId;
let _e615 = syId;
if (((_e604 || (_e609 == 3i)) || (_e612 == 4i)) || (_e615 == 11i)) {
phi_5673_ = _e579.xz;
} else {
let _e619 = syId;
if (_e619 == 2i) {
phi_5672_ = _e579.zy;
} else {
phi_5672_ = (_e579.xy + (_e579.zy * vec2<f32>(1f, 0.3f)));
}
let _e627 = phi_5672_;
phi_5673_ = _e627;
}
let _e629 = phi_5673_;
q_1 = _e629;
let _e631 = syQ[0u];
let _e634 = syQ[1u];
let _e637 = atan2(abs(_e631), max(-(_e634), 0.0001f));
let _e639 = syQ[2u];
let _e641 = syId;
if (_e641 == 5i) {
let _e644 = syQ[2u];
q_1 = vec2<f32>((_e637 * 2f), _e644);
}
let _e646 = syId;
let _e648 = syId;
if ((_e646 == 6i) || (_e648 == 7i)) {
let _e651 = syQ;
let _e655 = syId;
if (_e655 == 6i) {
let _e657 = syQ[2u];
phi_5675_ = _e657;
} else {
let _e658 = syQ;
phi_5675_ = length(_e658.xy);
}
let _e662 = phi_5675_;
q_1 = vec2<f32>((_e637 * length(_e651.xy)), _e662);
}
if _e606 {
let _e664 = syQ;
q_1 = _e664.xz;
}
let _e667 = given.uTexture;
let _e669 = (0.35f + (0.65f * _e667));
let _e670 = q_1;
param_63 = ((_e670 * 1.3f) + vec2<f32>(3f, 3f));
let _e673 = noise_f((&param_63));
let _e674 = q_1;
param_64 = ((_e674 * 5.1f) + vec2<f32>(9f, 9f));
let _e677 = noise_f((&param_64));
let _e678 = q_1;
param_65 = (_e678 * 31f);
let _e680 = noise_f((&param_65));
let _e682 = q_1[0u];
let _e685 = q_1[1u];
param_66 = vec2<f32>((_e682 * 9f), ((_e685 * 0.6f) + 7f));
let _e689 = noise_f((&param_66));
let _e690 = vec3(_e673);
let _e692 = syLime;
let _e695 = syDark;
let _e705 = syDark;
let _e717 = max(-(_e593), 0f);
let _e722 = syId;
let _e727 = ((mix(mix(mix(vec3<f32>(0.7f, 0.31f, 0.175f), vec3<f32>(0.83f, 0.47f, 0.27f), _e690), vec3<f32>(0.88f, 0.85f, 0.8f), vec3(_e692)), vec3<f32>(0.115f, 0.12f, 0.135f), vec3(_e695)) * mix(vec3<f32>(1f, 1f, 1f), mix(vec3<f32>(0.82f, 0.72f, 0.66f), vec3<f32>(1.4f, 1.4f, 1.4f), vec3(_e705)), vec3((smoothstep(0f, 0.05f, (((_e673 * 0.55f) + (_e677 * 0.45f)) - (0.76f - (0.14f * _e669)))) * _e669)))) * (1f - ((((0.35f + (0.3f * _e669)) * smoothstep(0.45f, 0.9f, _e689)) * exp((_e717 * -0.9f))) * select(0f, 1f, (_e722 == 2i)))));
let _e737 = syDark;
let _e739 = mix(((vec3<f32>(0.92f, 0.89f, 0.83f) * (0.92f + (0.1f * _e673))) * (0.97f + (0.05f * _e677))), (vec3<f32>(0.8f, 0.55f, 0.22f) * (0.8f + (0.3f * _e673))), vec3(_e737));
phi_5784_ = 1f;
phi_5676_ = _e727;
if _e604 {
let _e741 = syLime;
let _e745 = syDark;
param_67 = 0.12f;
let _e748 = rot_f((&param_67));
let _e749 = q_1;
g_1 = ((_e748 * _e749) * vec2<f32>(1.2195122f, 1.8181818f));
let _e753 = g_1[1u];
let _e754 = floor(_e753);
let _e757 = g_1[0u];
g_1[0u] = (_e757 + (0.37f * _e754));
let _e759 = g_1;
let _e766 = vec2<f32>(_e585, (_e585 / _e589));
sm = ((vec2<f32>(1f, 1f) - smoothstep(vec2<f32>(0f, 0f), (_e766 + vec2<f32>(0.012f, 0.012f)), ((vec2<f32>(0.5f, 0.5f) - abs((fract(_e759) - vec2<f32>(0.5f, 0.5f)))) * vec2<f32>(0.82f, 0.55f)))) * min(vec2<f32>(1f, 1f), (vec2<f32>(0.014f, 0.014f) / (_e766 + vec2<f32>(0.004f, 0.004f)))));
let _e774 = g_1[0u];
param_68 = vec2<f32>(floor(_e774), _e754);
let _e777 = hash21_f((&param_68));
let _e787 = sm[0u];
let _e789 = sm[1u];
let _e796 = P_1[2u];
let _e798 = syC[1u];
let _e801 = syE[2u];
let _e804 = syE[1u];
let _e807 = (_e796 > (((-(_e798) * _e801) / _e804) - 0.2f));
phi_2987_ = _e807;
if _e807 {
let _e808 = P_1[2u];
phi_2987_ = (_e808 < 7f);
}
let _e811 = phi_2987_;
phi_5784_ = (0.45f + (0.55f * smoothstep(0f, 0.9f, select(1f, _e599, _e811))));
phi_5676_ = (mix(mix(mix(vec3<f32>(0.66f, 0.42f, 0.26f), vec3<f32>(0.78f, 0.55f, 0.37f), _e690), vec3<f32>(0.8f, 0.77f, 0.72f), vec3((_e741 * 0.8f))), vec3<f32>(0.17f, 0.165f, 0.17f), vec3(_e745)) * ((((0.86f + (0.2f * _e777)) * (0.95f + (0.1f * _e680))) * (0.9f + (0.2f * _e677))) * (1f - (0.45f * max(_e787, _e789)))));
}
let _e817 = phi_5784_;
let _e819 = phi_5676_;
let _e820 = syId;
phi_5810_ = 1f;
phi_5783_ = _e817;
phi_5749_ = vec3<f32>(0f, 0f, 0f);
phi_5732_ = _e819;
if (_e820 == 2i) {
let _e823 = P_1[1u];
let _e829 = P_1[1u];
let _e833 = syC;
let _e835 = syM;
let _e838 = (((_e833 + vec3<f32>(-2.28f, 0f, 0f)) - (_e835 * 0.72f)) - _e579);
let _e839 = sySunC;
let _e847 = P_1[0u];
let _e851 = given.uPad;
param_69 = (-0.07f - _e593);
param_70 = _e585;
let _e857 = syIn_f((&param_69), (&param_70));
let _e859 = mix(_e819, (_e739 * 0.95f), vec3(_e857));
let _e861 = P_1[2u];
let _e863 = P_1[1u];
let _e864 = vec2<f32>((_e861 + 0.35f), _e863);
dq = _e864;
let _e866 = dq[1u];
if (_e866 > 0.36f) {
phi_5678_ = (length((_e864 - vec2<f32>(0f, 0.36f))) - 0.13f);
} else {
let _e872 = dq[0u];
phi_5678_ = (abs(_e872) - 0.13f);
}
let _e876 = phi_5678_;
param_71 = _e876;
param_72 = _e585;
let _e877 = syIn_f((&param_71), (&param_72));
param_73 = (_e876 - 0.035f);
param_74 = _e585;
let _e885 = syIn_f((&param_73), (&param_74));
let _e889 = (1f - (0.85f * _e877));
let _e895 = given.uMic;
let _e898 = syNight;
phi_5810_ = (0.35f + (1.2f * exp((_e823 * -0.7f))));
phi_5783_ = (0.72f + (0.28f * smoothstep(0f, 0.5f, _e829)));
phi_5749_ = (((((((_e819 * _e839) * vec3<f32>(0.2f, 0.17f, 0.14f)) / vec3((1f + (0.5f * dot(_e838, _e838))))) * step(_e847, 0f)) * (0.6f + (0.8f * _e851))) * _e889) + ((vec3<f32>(1.6f, 0.75f, 0.25f) * (_e877 * exp(((-14f * dot(_e864, (_e864 - vec2<f32>(0f, 0.4f)))) - 0.56f)))) * ((0.06f + (0.9f * _e895)) + (0.8f * _e898))));
phi_5732_ = (mix(_e859, (_e859 * 1.25f), vec3(_e885)) * _e889);
}
let _e904 = phi_5810_;
let _e906 = phi_5783_;
let _e908 = phi_5749_;
let _e910 = phi_5732_;
let _e911 = syId;
let _e912 = (_e911 == 3i);
phi_3138_ = _e912;
if _e912 {
let _e913 = P_1[0u];
phi_3138_ = (abs(_e913) > 0.31f);
}
let _e917 = phi_3138_;
phi_5747_ = _e908;
phi_5730_ = _e910;
if _e917 {
param_75 = _e595;
param_76 = 0.06f;
param_77 = 0.006f;
param_78 = _e585;
let _e918 = syTick_f((&param_75), (&param_76), (&param_77), (&param_78));
let _e920 = P_1[0u];
let _e928 = given.uTravel;
let _e934 = given.uKind[3i];
param_79 = _e934;
let _e935 = syInk_f((&param_79));
let _e937 = given.uPhrase;
param_80 = ((fract(((_e595 * 0.16f) - (_e928 * 0.11f))) - 0.5f) * 7f);
let _e941 = syBell_f((&param_80));
let _e944 = given.uEnergy;
phi_5747_ = (((_e935 * _e937) * _e941) * (0.5f + _e944));
phi_5730_ = mix(_e739, vec3<f32>(0.13f, 0.15f, 0.2f), vec3(((0.8f * _e918) * step(0.36f, abs(_e920)))));
}
let _e948 = phi_5747_;
let _e950 = phi_5730_;
let _e951 = syId;
phi_5780_ = _e906;
if (_e951 == 4i) {
phi_5780_ = 0.8f;
}
let _e954 = phi_5780_;
let _e956 = sqrt(_e589);
phi_5711_ = 0f;
phi_5709_ = ((_e585 * 2.173913f) / _e589);
phi_5707_ = ((_e585 * 0.5f) / _e956);
phi_5694_ = (_e639 * 2.173913f);
phi_5682_ = _e637;
if _e606 {
let _e961 = normalize((_e579 - vec3<f32>(1.9f, 0f, -5.6f)));
d_1 = _e961;
let _e962 = syE;
let _e965 = asin(clamp(dot(_e961, _e962), -1f, 1f));
let _e967 = d_1[0u];
let _e969 = syM;
let _e974 = syBR;
let _e979 = (((_e585 / _e974) / _e956) / max(cos(_e965), 0.3f));
phi_5711_ = _e965;
phi_5709_ = (_e979 * 2.2f);
phi_5707_ = _e979;
phi_5694_ = (_e965 * 2.173913f);
phi_5682_ = atan2(-(_e967), -(dot(_e961, _e969)));
}
let _e982 = phi_5711_;
let _e984 = phi_5709_;
let _e986 = phi_5707_;
let _e988 = phi_5694_;
let _e990 = phi_5682_;
let _e992 = !(_e606);
phi_3244_ = _e606;
if _e992 {
let _e993 = syQ[0u];
phi_3244_ = (_e993 < 0f);
}
let _e996 = phi_3244_;
param_81 = _e739;
param_82 = _e990;
param_83 = _e988;
param_84 = _e986;
param_85 = _e984;
param_86 = select(0.23f, 0.46f, _e606);
param_87 = _e996;
let _e997 = syScale_f((&param_81), (&param_82), (&param_83), (&param_84), (&param_85), (&param_86), (&param_87), (&param_88));
let _e998 = param_88;
if _e606 {
let _e999 = syH;
param_89 = ((_e990 - _e999) * 9.090909f);
let _e1002 = syBell_f((&param_89));
param_90 = (1.73f * _e982);
let _e1004 = syBell_f((&param_90));
syK = (_e1002 * _e1004);
}
let _e1006 = syId;
phi_5803_ = _e904;
phi_5776_ = _e954;
phi_5742_ = _e948;
phi_5725_ = _e950;
if (_e1006 == 5i) {
let _e1013 = sySunC;
let _e1017 = given.uPad;
phi_5803_ = 0.9f;
phi_5776_ = (0.75f + (0.25f * smoothstep(0f, 0.7f, _e599)));
phi_5742_ = ((_e998 * mix(0.6f, 1f, _e608)) + ((((_e997 * _e1013) * vec3<f32>(0.03f, 0.024f, 0.018f)) * (0.4f + (0.7f * _e1017))) * (1f - _e608)));
phi_5725_ = _e997;
}
let _e1025 = phi_5803_;
let _e1027 = phi_5776_;
let _e1029 = phi_5742_;
let _e1031 = phi_5725_;
phi_5802_ = _e1025;
phi_5775_ = _e1027;
phi_5741_ = _e1029;
phi_5724_ = _e1031;
if _e606 {
param_91 = _e990;
param_92 = 0.1308997f;
param_93 = 0.006f;
param_94 = _e986;
let _e1032 = syTick_f((&param_91), (&param_92), (&param_93), (&param_94));
param_95 = _e982;
param_96 = 0.1308997f;
param_97 = 0.006f;
param_98 = _e986;
let _e1033 = syTick_f((&param_95), (&param_96), (&param_97), (&param_98));
param_99 = _e990;
param_100 = 0.032724924f;
param_101 = 0.003f;
param_102 = _e986;
let _e1034 = syTick_f((&param_99), (&param_100), (&param_101), (&param_102));
let _e1040 = (1f - smoothstep(1.25f, 1.5f, abs(_e982)));
let _e1050 = abs(_e988);
if (_e1050 < 1f) {
phi_5720_ = _e997;
} else {
let _e1054 = given.uOwn[5i];
phi_5720_ = mix(mix(_e739, vec3<f32>(0.13f, 0.15f, 0.2f), vec3(((smoothstep(-0.5f, 0.5f, ((sin((_e990 * 24f)) * sin((_e982 * 24f))) / max((24f * _e986), 0.02f))) * max(_e1054, 0f)) * _e1040))), vec3<f32>(0.13f, 0.15f, 0.2f), vec3(((max(max(_e1032, _e1033), (_e1034 * 0.5f)) * 0.75f) * _e1040)));
}
let _e1065 = phi_5720_;
let _e1066 = syQ[1u];
let _e1070 = n_1;
let _e1072 = syS[0u];
let _e1075 = syS[2u];
let _e1086 = sySunC;
let _e1092 = given.uPad;
phi_5802_ = 1.1f;
phi_5775_ = (0.5f + (0.5f * smoothstep(-1.5f, 0f, _e1066)));
phi_5741_ = (((_e998 * step(_e1050, 1f)) * mix(0.6f, 1f, _e608)) + (((((_e1065 * _e1086) * vec3<f32>(0.085f, 0.065f, 0.045f)) * (1f - clamp((0.5f + (0.5f * dot(_e1070, vec3<f32>(-(_e1072), 0f, -(_e1075))))), 0f, 1f))) * (0.6f + (0.8f * _e1092))) * (1f - _e608)));
phi_5724_ = _e1065;
}
let _e1100 = phi_5802_;
let _e1102 = phi_5775_;
let _e1104 = phi_5741_;
let _e1106 = phi_5724_;
let _e1107 = syId;
let _e1109 = syId;
phi_5801_ = _e1100;
phi_5774_ = _e1102;
phi_5723_ = _e1106;
if ((_e1107 == 6i) || (_e1109 == 7i)) {
let _e1112 = syId;
if (_e1112 == 7i) {
let _e1114 = syQ;
let _e1116 = length(_e1114.xy);
param_103 = (_e1116 - 2.06f);
param_104 = _e585;
let _e1119 = syIn_f((&param_103), (&param_104));
phi_5722_ = mix(_e727, _e739, vec3(_e1119));
} else {
phi_5722_ = _e727;
}
let _e1123 = phi_5722_;
let _e1125 = P_1[1u];
phi_5801_ = 1.2f;
phi_5774_ = (0.6f + (0.4f * smoothstep(0f, 0.6f, _e1125)));
phi_5723_ = _e1123;
}
let _e1130 = phi_5801_;
let _e1132 = phi_5774_;
let _e1134 = phi_5723_;
let _e1135 = syId;
phi_5736_ = _e1134;
if (_e1135 == 8i) {
let _e1137 = syQ[0u];
let _e1145 = syQ[1u];
param_105 = max((((0.5f - abs((fract((_e1137 * 2.2f)) - 0.5f))) * 0.65f) - 0.12f), (abs((_e1145 - 1f)) - 0.55f));
param_106 = _e585;
let _e1150 = syIn_f((&param_105), (&param_106));
phi_5736_ = (_e1134 * (1f - (0.7f * _e1150)));
}
let _e1155 = phi_5736_;
let _e1156 = syId;
phi_5735_ = _e1155;
if (_e1156 == 11i) {
let _e1158 = syQ[0u];
let _e1159 = syQ[2u];
let _e1160 = atan2(_e1158, _e1159);
let _e1162 = (_e1160 * 7.6394367f);
let _e1163 = syQ;
let _e1165 = length(_e1163.xz);
let _e1166 = (_e1160 * 2.546479f);
let _e1169 = clamp(floor((_e1166 + 8f)), 0f, 15f);
let _e1170 = (_e585 * 5f);
param_107 = _e1162;
param_108 = 0.25f;
param_109 = 0.012f;
param_110 = _e1170;
let _e1171 = syTick_f((&param_107), (&param_108), (&param_109), (&param_110));
param_111 = (_e1169 * 0.25f);
let _e1178 = kindColour_f((&param_111));
param_112 = _e1178;
let _e1179 = syInk_f((&param_112));
let _e1183 = given.uBands[i32(_e1169)];
let _e1185 = given.uEnergy;
param_113 = (abs((_e1165 - 1.565f)) - 0.045f);
param_114 = _e585;
let _e1192 = syIn_f((&param_113), (&param_114));
param_115 = (abs((fract(_e1166) - 0.5f)) - 0.47f);
param_116 = 0.01f;
let _e1198 = syIn_f((&param_115), (&param_116));
param_117 = _e1162;
param_118 = 3f;
param_119 = 0.03f;
param_120 = _e1170;
let _e1202 = syTick_f((&param_117), (&param_118), (&param_119), (&param_120));
phi_5735_ = (mix(mix(_e739, vec3<f32>(0.13f, 0.15f, 0.2f), vec3(((0.8f * _e1171) * step(1.63f, _e1165)))), _e1179, vec3(((clamp((_e1183 * (0.4f + _e1185)), 0f, 1f) * _e1192) * _e1198))) * (1f - (0.4f * _e1202)));
}
let _e1207 = phi_5735_;
let _e1210 = given.uOwn[7i];
let _e1211 = (_e1210 > 0f);
let _e1213 = syId;
let _e1216 = syId;
let _e1219 = syId;
phi_5767_ = _e1104;
phi_5763_ = _e1207;
if ((((_e1211 && _e992) && (_e1213 != 5i)) && (_e1216 != 4i)) && (_e1219 != 11i)) {
let _e1222 = q_1;
param_121 = ((_e1222 * 17f) + vec2<f32>(4f, 4f));
let _e1225 = noise_f((&param_121));
if _e604 {
phi_5733_ = (((_e673 * 0.6f) + (_e677 * 0.4f)) + 0.06f);
} else {
let _e1233 = q_1;
param_122 = ((_e1233 * 2.7f) + vec2<f32>(1f, 1f));
let _e1236 = noise_f((&param_122));
let _e1240 = P_1[1u];
let _e1243 = syId;
let _e1245 = syId;
phi_5733_ = (((((0.45f * _e673) + (0.3f * _e677)) + (0.22f * _e1236)) - (0.1f * _e1240)) + select(0f, 0.2f, ((_e1243 == 8i) || (_e1245 == 9i))));
}
let _e1251 = phi_5733_;
let _e1260 = syId;
let _e1263 = (smoothstep(0f, select(0.08f, 0.2f, _e604), (((_e1251 + (0.2f * (_e1225 - 0.5f))) - 1.05f) + (0.75f * _e1210))) * select(1f, 0.5f, (_e1260 == 3i)));
phi_5767_ = (_e1104 * (1f - _e1263));
phi_5763_ = mix(_e1207, mix(vec3<f32>(0.05f, 0.1f, 0.03f), vec3<f32>(0.22f, 0.29f, 0.09f), vec3(((_e1225 * (0.5f + (0.5f * _e680))) * (0.6f + (0.6f * _e673))))), vec3(_e1263));
}
let _e1277 = phi_5767_;
let _e1279 = phi_5763_;
phi_5824_ = _e1277;
phi_5796_ = _e1132;
phi_5795_ = _e1279;
if (_e1210 < 0f) {
let _e1281 = q_1[0u];
let _e1283 = q_1[1u];
let _e1288 = _e579.xz;
param_123 = (_e1288 * 0.6f);
let _e1290 = noise_f((&param_123));
let _e1292 = ((((_e1281 * 9f) + (3f * _e1283)) + (5f * _e673)) + (2.5f * _e1290));
let _e1295 = (1f - smoothstep(0.02f, 0.12f, (_e585 / _e589)));
if _e604 {
phi_5761_ = (1f - smoothstep(0.15f, 0.75f, ((((0.7f * _e673) + (0.3f * _e677)) - (0.75f * max(-(_e1210), 0f))) + 0.3f)));
} else {
if _e606 {
let _e1312 = syQ[1u];
phi_5760_ = smoothstep(-0.03f, 0.03f, (((max(-(_e1210), 0f) * (0.52f + (0.14f * _e673))) - 1.85f) - _e1312));
} else {
let _e1315 = syId;
if (_e1315 == 4i) {
let _e1321 = P_1[1u];
phi_5759_ = (max(-(_e1210), 0f) * smoothstep(0.35f, 0.6f, ((_e673 + 0.2f) - (0.12f * _e1321))));
} else {
param_124 = ((_e1288 * 0.9f) + vec2<f32>(5f, 5f));
let _e1330 = noise_f((&param_124));
let _e1335 = P_1[1u];
phi_5759_ = smoothstep(-0.04f, 0.04f, ((max(-(_e1210), 0f) * (0.12f + (0.6f * _e1330))) - _e1335));
}
let _e1339 = phi_5759_;
phi_5760_ = _e1339;
}
let _e1341 = phi_5760_;
phi_5761_ = _e1341;
}
let _e1343 = phi_5761_;
let _e1344 = syId;
let _e1352 = (_e1343 * (select(0f, 1f, (_e1344 != 11i)) * clamp((4f * max(-(_e1210), 0f)), 0f, 1f)));
let _e1363 = vec3(_e1352);
let _e1365 = n_1;
n_1 = normalize(mix(_e1365, (_e1365 + vec3<f32>(((0.14f * cos(_e1292)) * _e1295), select(1.1f, 0f, (_e604 || _e606)), 0f)), _e1363));
phi_5824_ = (_e1277 * (1f - _e1352));
phi_5796_ = mix(_e1132, 0.95f, (_e1352 * select(0f, 1f, _e606)));
phi_5795_ = mix(_e1279, ((mix(vec3<f32>(0.62f, 0.36f, 0.2f), vec3<f32>(0.8f, 0.55f, 0.33f), vec3(_e677)) * (1f + ((0.16f * sin(_e1292)) * _e1295))) * (0.95f + (0.1f * _e680))), _e1363);
}
let _e1381 = phi_5824_;
let _e1383 = phi_5796_;
let _e1385 = phi_5795_;
let _e1386 = sySnow;
let _e1392 = n_1[1u];
let _e1397 = syId;
let _e1406 = mix(_e1385, (vec3<f32>(0.86f, 0.89f, 0.94f) * (0.88f + (0.17f * _e673))), vec3(((clamp(((_e1386 * 1.6f) - (0.6f * _e673)), 0f, 1f) * smoothstep(0.35f, 0.8f, (_e1392 - (0.2f * _e677)))) * select(1f, 0.35f, ((_e1397 == 5i) || _e606)))));
let _e1407 = sySunC;
let _e1408 = n_1;
let _e1409 = syS;
let _e1414 = sySun;
let _e1416 = sySkyC;
let _e1418 = n_1[1u];
let _e1423 = syBounce;
let _e1425 = n_1[1u];
let _e1432 = ((_e1406 * (((((_e1407 * clamp(dot(_e1408, _e1409), 0f, 1f)) * _e608) * _e1414) + ((_e1416 * _e1383) * (0.62f + (0.38f * _e1418)))) + (((_e1423 * _e1383) * (0.55f - (0.45f * _e1425))) * _e1130))) + _e1381);
phi_5856_ = _e1432;
if (!(_e602) || _e606) {
let _e1436 = syK;
let _e1439 = given.uHits;
phi_5856_ = mix(_e1432, (_e1406 * vec3<f32>(2.6f, 1.3f, 0.3f)), vec3(((0.8f * _e1436) * _e1439)));
}
let _e1444 = phi_5856_;
phi_3956_ = _e602;
if _e602 {
let _e1447 = given.uOwn[6i];
phi_3956_ = (_e1447 != 0f);
}
let _e1450 = phi_3956_;
phi_5865_ = _e1444;
if _e1450 {
let _e1452 = given.uHits;
if _e606 {
let _e1454 = syH;
param_125 = ((_e990 - _e1454) * 5f);
let _e1457 = syBell_f((&param_125));
param_126 = (1.2f * _e982);
let _e1460 = syBell_f((&param_126));
phi_5853_ = ((0.7f * _e1457) * _e1460);
} else {
let _e1462 = syId;
phi_5853_ = select(0f, 0.45f, (_e1462 == 11i));
}
let _e1466 = phi_5853_;
phi_5865_ = (_e1444 + ((vec3<f32>(1.3f, 0.75f, 0.25f) * _e1452) * _e1466));
}
let _e1470 = phi_5865_;
let _e1471 = syId;
if (_e1471 == 0i) {
let _e1473 = (*rd_1);
phi_5857_ = _e1473;
} else {
let _e1475 = (*rd_1)[0u];
let _e1477 = (*rd_1)[2u];
phi_5857_ = vec3<f32>(_e1475, 0.02f, _e1477);
}
let _e1480 = phi_5857_;
param_127 = _e1480;
let _e1481 = sySky_f((&param_127));
let _e1483 = (*rd_1)[0u];
let _e1485 = (*rd_1)[2u];
let _e1487 = atan2(_e1483, max(_e1485, 0.01f));
let _e1495 = (0.014f + ((0.016f * sin(((_e1487 * 9f) + 1f))) * sin((_e1487 * 23f))));
let _e1499 = given.uSpace;
let _e1500 = (0.2f * _e1499);
let _e1503 = mix(_e1481, (vec3<f32>(0.42f, 0.5f, 0.44f) * dot(_e1481, vec3<f32>(0.33f, 0.33f, 0.33f))), vec3((0.5f - _e1500)));
let _e1505 = syId;
phi_5870_ = _e1495;
phi_5869_ = _e1503;
phi_5868_ = _e1481;
if ((_e1210 != 0f) && (_e1505 == 0i)) {
let _e1508 = (_e1487 * 13f);
let _e1509 = floor(_e1508);
param_128 = _e1509;
let _e1512 = hash11_f((&param_128));
let _e1515 = ((fract(_e1508) - 0.5f) + (0.3f * (_e1512 - 0.5f)));
param_129 = vec2<f32>((_e1487 * 40f), 3f);
let _e1518 = noise_f((&param_129));
let _e1519 = (0.015f * _e1518);
if _e1211 {
param_130 = (_e1509 + 3f);
let _e1523 = hash11_f((&param_130));
param_131 = (_e1509 + 9f);
let _e1533 = hash11_f((&param_131));
phi_5871_ = mix(_e1495, max((_e1519 + 0.03f), (((0.07f + (0.11f * _e1523)) * sqrt(max((1f - ((9f * _e1515) * _e1515)), 0f))) * step(0.3f, _e1533))), _e1210);
phi_5862_ = _e1481;
} else {
param_132 = vec2<f32>((_e1487 * 7f), 1f);
let _e1540 = noise_f((&param_132));
param_133 = vec2<f32>(((_e1487 * 3f) + 4f), 6f);
let _e1544 = noise_f((&param_133));
let _e1551 = -(_e1210);
phi_5859_ = _e1481;
phi_5858_ = 0i;
loop {
let _e1554 = phi_5859_;
let _e1556 = phi_5858_;
local_1 = _e1554;
if (_e1556 < 2i) {
let _e1558 = (_e1556 == 0i);
let _e1561 = normalize(select(vec3<f32>(-0.1f, 0.42f, 1f), vec3<f32>(-0.5f, 0.33f, 1f), vec3(_e1558)));
let _e1562 = (*rd_1);
let _e1563 = (*rd_1);
let _e1569 = ((_e1562 - (_e1561 * dot(_e1563, _e1561))) / vec3(select(0.05f, 0.125f, _e1558)));
let _e1570 = dot(_e1569, _e1569);
let _e1575 = (_e1569 - (_e1561 * sqrt(max((1f - _e1570), 0f))));
param_134 = ((_e1575 * 5f) + vec3<f32>(3f, 3f, 3f));
let _e1583 = noise_ff((&param_134));
let _e1588 = syDusk;
local = mix(_e1554, ((_e1554 * 0.8f) + (vec3<f32>(0.55f, 0.53f, 0.5f) * (1f - (0.3f * _e1588)))), vec3((((((1f - smoothstep(0.97f, 1f, _e1570)) * smoothstep(-0.1f, 0.5f, dot(_e1575, vec3<f32>(-0.77563155f, 0.5170877f, -0.3619614f)))) * (0.6f + (0.4f * _e1583))) * max(_e1551, 0f)) * 0.9f)));
continue;
} else {
break;
}
continuing {
let _e1706 = local;
phi_5859_ = _e1706;
phi_5858_ = (_e1556 + 1i);
}
}
phi_5871_ = mix(_e1495, ((0.02f + (0.03f * _e1544)) + ((0.13f * smoothstep(0.56f, 0.62f, _e1540)) * _e1544)), _e1551);
let _e1711 = local_1;
phi_5862_ = _e1711;
}
let _e1600 = phi_5871_;
let _e1602 = phi_5862_;
let _e1603 = sySunC;
let _e1609 = syThick;
phi_5870_ = _e1600;
phi_5869_ = mix(_e1503, ((vec3<f32>(0.09f, 0.13f, 0.07f) * (0.15f + (0.85f * dot(_e1603, vec3<f32>(0.15f, 0.15f, 0.15f))))) + ((_e1602 * 0.25f) * _e1609)), vec3((max(_e1210, 0f) * 0.75f)));
phi_5868_ = _e1602;
}
let _e1617 = phi_5870_;
let _e1619 = phi_5869_;
let _e1621 = phi_5868_;
let _e1622 = syId;
if (_e1622 == 0i) {
let _e1625 = (*rd_1)[1u];
param_135 = (_e1625 - _e1617);
param_136 = 0.002f;
let _e1627 = syIn_f((&param_135), (&param_136));
return mix(_e1621, _e1619, vec3(_e1627));
}
let _e1630 = syT;
let _e1631 = syThick;
let _e1637 = syThick;
let _e1639 = syThick;
let _e1643 = syClear;
return mix(_e1470, _e1621, vec3(((0.75f + _e1500) * (1f - exp(-(((max((_e1630 - mix(7f, 2.5f, _e1631)), 0f) * ((0.015f + (0.035f * _e1499)) + ((0.2f * _e1637) * _e1639))) * (1f - (0.8f * _e1643)))))))));
}
fn syHit_f(t: ptr<function, f32>, m_1: ptr<function, f32>, id_1: ptr<function, i32>, n_2: ptr<function, vec3<f32>>, q_2: ptr<function, vec3<f32>>) {
var phi_847_: bool;
var phi_848_: bool;
let _e494 = (*t);
let _e495 = (_e494 < 0.001f);
phi_848_ = _e495;
if !(_e495) {
let _e497 = (*id_1);
let _e498 = (_e497 < 10i);
phi_847_ = _e498;
if _e498 {
let _e500 = syOr[1u];
let _e502 = syRd[1u];
let _e503 = (*t);
phi_847_ = ((_e500 + (_e502 * _e503)) < 0f);
}
let _e508 = phi_847_;
phi_848_ = _e508;
}
let _e510 = phi_848_;
if _e510 {
return;
}
let _e511 = (*m_1);
let _e513 = (*t);
let _e514 = syPx;
if (abs(_e511) < ((_e513 * _e514) * 1.2f)) {
let _e518 = syNear;
let _e519 = (*t);
syNear = min(_e518, _e519);
}
let _e521 = (*m_1);
let _e523 = (*t);
let _e524 = syT;
if ((_e521 > 0f) && (_e523 < _e524)) {
let _e527 = (*t);
syT = _e527;
let _e528 = (*id_1);
syId = _e528;
let _e529 = (*n_2);
syN = _e529;
let _e530 = (*q_2);
syQ = _e530;
}
return;
}
fn syBox_f(ro_1: ptr<function, vec3<f32>>, rd_2: ptr<function, vec3<f32>>, at: ptr<function, vec3<f32>>, half: ptr<function, vec3<f32>>) {
var t1_: vec3<f32>;
var t2_: vec3<f32>;
var param_137: f32;
var param_138: f32;
var param_139: i32;
var param_140: vec3<f32>;
var param_141: vec3<f32>;
let _e500 = (*rd_2);
let _e502 = (vec3<f32>(1f, 1f, 1f) / (_e500 + vec3<f32>(0.00001f, 0.00001f, 0.00001f)));
let _e503 = (*ro_1);
let _e504 = (*at);
let _e508 = (*half);
let _e509 = (abs(_e502) * _e508);
let _e510 = -((_e502 * (_e503 - _e504)));
let _e511 = (_e510 - _e509);
t1_ = _e511;
t2_ = (_e510 + _e509);
let _e514 = t1_[0u];
let _e516 = t1_[1u];
let _e519 = t1_[2u];
let _e520 = max(max(_e514, _e516), _e519);
let _e522 = t2_[0u];
let _e524 = t2_[1u];
let _e527 = t2_[2u];
let _e531 = (*rd_2);
param_137 = _e520;
param_138 = ((min(min(_e522, _e524), _e527) - _e520) * 0.6f);
param_139 = 9i;
param_140 = ((-(sign(_e531)) * step(_e511.yzx, _e511)) * step(_e511.zxy, _e511));
param_141 = vec3<f32>(0f, 0f, 0f);
syHit_f((&param_137), (&param_138), (&param_139), (&param_140), (&param_141));
return;
}
fn syTrace_f(ro_2: ptr<function, vec3<f32>>, rd_3: ptr<function, vec3<f32>>) {
var w_2: vec3<f32>;
var q_3: vec3<f32>;
var param_142: f32;
var param_143: f32;
var param_144: i32;
var param_145: vec3<f32>;
var param_146: vec3<f32>;
var param_147: f32;
var param_148: f32;
var param_149: i32;
var param_150: vec3<f32>;
var param_151: vec3<f32>;
var P_2: vec3<f32>;
var param_152: f32;
var param_153: f32;
var param_154: i32;
var param_155: vec3<f32>;
var param_156: vec3<f32>;
var param_157: f32;
var param_158: f32;
var param_159: i32;
var param_160: vec3<f32>;
var param_161: vec3<f32>;
var S: vec3<f32>;
var param_162: f32;
var param_163: f32;
var param_164: i32;
var param_165: vec3<f32>;
var param_166: vec3<f32>;
var param_167: f32;
var param_168: f32;
var param_169: i32;
var param_170: vec3<f32>;
var param_171: vec3<f32>;
var param_172: f32;
var param_173: f32;
var param_174: i32;
var param_175: vec3<f32>;
var param_176: vec3<f32>;
var oo: vec3<f32>;
var dd: vec3<f32>;
var param_177: f32;
var param_178: f32;
var param_179: i32;
var param_180: vec3<f32>;
var param_181: vec3<f32>;
var param_182: f32;
var param_183: f32;
var param_184: i32;
var param_185: vec3<f32>;
var param_186: vec3<f32>;
var param_187: f32;
var param_188: f32;
var param_189: i32;
var param_190: vec3<f32>;
var param_191: vec3<f32>;
var param_192: f32;
var param_193: f32;
var param_194: i32;
var param_195: vec3<f32>;
var param_196: vec3<f32>;
var pier: vec3<f32>;
var param_197: vec3<f32>;
var param_198: vec3<f32>;
var param_199: vec3<f32>;
var param_200: vec3<f32>;
var param_201: f32;
var param_202: f32;
var param_203: i32;
var param_204: vec3<f32>;
var param_205: vec3<f32>;
var param_206: vec3<f32>;
var param_207: vec3<f32>;
var param_208: vec3<f32>;
var param_209: vec3<f32>;
var phi_1023_: bool;
var phi_5630_: f32;
var phi_5631_: f32;
var phi_5634_: f32;
var phi_5636_: f32;
var phi_5637_: f32;
var phi_5641_: f32;
var phi_5640_: f32;
var phi_5643_: f32;
var phi_5642_: f32;
var phi_5645_: f32;
var phi_5646_: f32;
var phi_1430_: bool;
var phi_5648_: f32;
var phi_1449_: bool;
var phi_5649_: f32;
var phi_5652_: f32;
var phi_5658_: f32;
var phi_5660_: f32;
syT = 200f;
syNear = 200f;
syId = 0i;
syN = vec3<f32>(0f, 1f, 0f);
syQ = vec3<f32>(0f, 0f, 0f);
let _e566 = (*ro_2);
syOr = _e566;
let _e567 = (*rd_3);
syRd = _e567;
let _e568 = (*ro_2);
let _e569 = syC;
let _e570 = (_e568 - _e569);
w_2 = _e570;
let _e572 = (*ro_2)[1u];
let _e575 = (*rd_3)[1u];
let _e576 = (-(_e572) / _e575);
let _e578 = given.uVar;
phi_5634_ = 9f;
if (_e578 > 0.5f) {
let _e580 = (*ro_2);
let _e581 = syBowl;
let _e582 = (_e580 - _e581);
let _e583 = (*ro_2);
let _e584 = (*rd_3);
let _e589 = length(((_e583 + (_e584 * _e576)).xz - vec2<f32>(1.9f, -5.6f)));
let _e590 = (*rd_3);
let _e591 = dot(_e582, _e590);
let _e595 = syBR;
let _e596 = syBR;
let _e598 = (((_e591 * _e591) - dot(_e582, _e582)) + (_e595 * _e596));
let _e602 = (-(_e591) + sqrt(max(_e598, 0f)));
let _e603 = (*ro_2)[1u];
let _e604 = (_e603 < 0f);
phi_1023_ = _e604;
if _e604 {
phi_1023_ = (length(_e582.xz) < 1.5f);
}
let _e609 = phi_1023_;
let _e610 = (*ro_2);
let _e611 = (*rd_3);
q_3 = (_e610 + (_e611 * _e602));
let _e614 = (_e589 - 1.5f);
if (_e598 < 0f) {
phi_5631_ = -1f;
} else {
if _e609 {
let _e617 = q_3[1u];
phi_5630_ = -(_e617);
} else {
let _e620 = (*rd_3)[1u];
phi_5630_ = min((1.5f - _e589), (_e620 * -1000f));
}
let _e625 = phi_5630_;
phi_5631_ = _e625;
}
let _e627 = phi_5631_;
let _e628 = syBowl;
let _e629 = q_3;
let _e631 = syBR;
let _e634 = syBowl;
param_142 = _e602;
param_143 = _e627;
param_144 = 10i;
param_145 = ((_e628 - _e629) / vec3(_e631));
param_146 = (_e629 - _e634);
syHit_f((&param_142), (&param_143), (&param_144), (&param_145), (&param_146));
if !(_e609) {
let _e639 = (*ro_2);
let _e640 = (*rd_3);
param_147 = _e576;
param_148 = min(_e614, (1.68f - _e589));
param_149 = 11i;
param_150 = vec3<f32>(0f, 1f, 0f);
param_151 = ((_e639 + (_e640 * _e576)) - vec3<f32>(1.9f, 0f, -5.6f));
syHit_f((&param_147), (&param_148), (&param_149), (&param_150), (&param_151));
}
phi_5634_ = _e614;
}
let _e645 = phi_5634_;
let _e651 = syT;
if ((((_e576 > 0.001f) && (_e576 < 120f)) && (_e645 > 0.18f)) && (_e576 < _e651)) {
syT = _e576;
syId = 1i;
syN = vec3<f32>(0f, 1f, 0f);
let _e654 = (*ro_2);
let _e655 = (*rd_3);
syQ = (_e654 + (_e655 * _e576));
}
let _e658 = syM;
let _e659 = dot(_e570, _e658);
let _e660 = (*rd_3);
let _e661 = syM;
let _e662 = dot(_e660, _e661);
let _e664 = (-(_e659) / _e662);
let _e666 = (*rd_3)[0u];
if (abs(_e666) < 0.00001f) {
phi_5636_ = 0.00001f;
} else {
let _e669 = (*rd_3)[0u];
phi_5636_ = _e669;
}
let _e671 = phi_5636_;
let _e672 = (1f / _e671);
let _e674 = (*ro_2)[0u];
let _e676 = ((-0.42f - _e674) * _e672);
let _e677 = (*ro_2)[0u];
let _e679 = ((0.42f - _e677) * _e672);
let _e680 = min(_e676, _e679);
let _e681 = max(_e676, _e679);
let _e683 = (*ro_2)[2u];
let _e686 = (*rd_3)[2u];
if (abs(_e686) < 0.00001f) {
phi_5637_ = 0.00001f;
} else {
let _e689 = (*rd_3)[2u];
phi_5637_ = _e689;
}
let _e691 = phi_5637_;
let _e692 = ((7f - _e683) / _e691);
let _e693 = (*rd_3)[2u];
if (_e693 > 0f) {
phi_5641_ = min(_e681, _e692);
phi_5640_ = _e680;
} else {
phi_5641_ = _e681;
phi_5640_ = max(_e680, _e692);
}
let _e698 = phi_5641_;
let _e700 = phi_5640_;
let _e701 = (_e662 < 0f);
if _e701 {
phi_5643_ = _e698;
phi_5642_ = max(_e700, _e664);
} else {
phi_5643_ = min(_e698, _e664);
phi_5642_ = _e700;
}
let _e705 = phi_5643_;
let _e707 = phi_5642_;
let _e708 = (*ro_2);
let _e709 = (*rd_3);
P_2 = (_e708 + (_e709 * _e707));
let _e713 = ((_e705 - _e707) * 0.6f);
if (_e701 && (_e664 > _e700)) {
let _e718 = ((-0.1f - _e659) / _e662);
let _e719 = (*rd_3)[0u];
let _e722 = (*ro_2)[0u];
let _e724 = ((select(-0.29f, 0.29f, (_e719 > 0f)) - _e722) * _e672);
let _e726 = P_2[0u];
let _e730 = syPx;
if (abs((abs(_e726) - 0.29f)) < (_e707 * _e730)) {
let _e733 = syNear;
syNear = min(_e733, _e707);
}
let _e735 = P_2[0u];
if (abs(_e735) > 0.29f) {
param_152 = _e707;
param_153 = _e713;
param_154 = 3i;
let _e738 = syM;
param_155 = _e738;
let _e739 = P_2;
param_156 = _e739;
syHit_f((&param_152), (&param_153), (&param_154), (&param_155), (&param_156));
} else {
if (_e724 < _e718) {
let _e741 = (*ro_2);
let _e742 = (*rd_3);
let _e744 = (_e741 + (_e742 * _e724));
P_2 = _e744;
let _e745 = (*rd_3)[0u];
param_157 = _e724;
param_158 = _e713;
param_159 = 3i;
param_160 = vec3<f32>(-(sign(_e745)), 0f, 0f);
param_161 = _e744;
syHit_f((&param_157), (&param_158), (&param_159), (&param_160), (&param_161));
} else {
let _e749 = (*ro_2);
let _e750 = (*rd_3);
let _e752 = (_e749 + (_e750 * _e718));
S = _e752;
let _e754 = S[2u];
let _e756 = fract((_e754 * 6.6666665f));
let _e758 = syE[1u];
let _e760 = syE[2u];
let _e762 = (*rd_3)[2u];
if (_e762 > 0f) {
let _e766 = (*rd_3)[2u];
phi_5645_ = (((1f - _e756) * 0.15f) / _e766);
} else {
phi_5645_ = 1000f;
}
let _e769 = phi_5645_;
let _e770 = (*rd_3)[1u];
if (_e770 < 0f) {
let _e774 = (*rd_3)[1u];
phi_5646_ = (((_e756 * 0.15f) * (_e758 / _e760)) / -(_e774));
} else {
phi_5646_ = 1000f;
}
let _e778 = phi_5646_;
let _e779 = syNear;
syNear = min(_e779, _e718);
if (_e778 < _e769) {
let _e783 = (*rd_3);
param_162 = (_e718 + _e778);
param_163 = _e713;
param_164 = 4i;
param_165 = vec3<f32>(0f, 1f, 0f);
param_166 = (_e752 + (_e783 * _e778));
syHit_f((&param_162), (&param_163), (&param_164), (&param_165), (&param_166));
} else {
let _e787 = (*rd_3);
param_167 = (_e718 + _e769);
param_168 = _e713;
param_169 = 4i;
param_170 = vec3<f32>(0f, 0f, -1f);
param_171 = (_e752 + (_e787 * _e769));
syHit_f((&param_167), (&param_168), (&param_169), (&param_170), (&param_171));
}
}
}
} else {
let _e790 = (*rd_3)[0u];
param_172 = _e707;
param_173 = _e713;
param_174 = 2i;
param_175 = vec3<f32>(-(sign(_e790)), 0f, 0f);
let _e794 = P_2;
param_176 = _e794;
syHit_f((&param_172), (&param_173), (&param_174), (&param_175), (&param_176));
}
let _e795 = (*ro_2)[0u];
let _e797 = select(1f, -1f, (_e795 < 0f));
let _e799 = (*ro_2)[0u];
let _e801 = (((_e797 * 0.42f) - _e799) * _e672);
let _e802 = (_e801 > 0f);
phi_1430_ = _e802;
if _e802 {
phi_1430_ = ((_e659 + (_e662 * _e801)) > 0f);
}
let _e807 = phi_1430_;
if _e807 {
phi_5648_ = -(_e797);
} else {
phi_5648_ = _e797;
}
let _e810 = phi_5648_;
let _e813 = given.uOwn[6i];
let _e814 = (_e813 != 0f);
phi_1449_ = _e814;
if _e814 {
let _e815 = (*ro_2)[0u];
phi_1449_ = (abs(_e815) < 0.42f);
}
let _e819 = phi_1449_;
phi_5649_ = _e810;
if _e819 {
let _e820 = (*rd_3)[0u];
phi_5649_ = select(1f, -1f, (_e820 < 0f));
}
let _e824 = phi_5649_;
let _e825 = vec3<f32>(_e824, 0f, 0f);
let _e827 = w_2[0u];
let _e830 = syE;
let _e832 = vec3<f32>(((_e824 * _e827) - 0.42f), _e659, dot(_e570, _e830));
oo = _e832;
let _e833 = (*rd_3)[0u];
let _e835 = (*rd_3);
let _e836 = syE;
let _e838 = vec3<f32>((_e824 * _e833), _e662, dot(_e835, _e836));
dd = _e838;
let _e839 = _e838.xy;
let _e840 = dot(_e839, _e839);
let _e841 = _e832.xy;
let _e842 = dot(_e841, _e839);
let _e843 = dot(_e841, _e841);
let _e844 = (_e842 * _e842);
let _e847 = (_e844 - (_e840 * (_e843 - 5.4756f)));
let _e848 = -(_e842);
let _e852 = ((_e848 - sqrt(max(_e847, 0f))) / _e840);
q_3 = (_e832 + (_e838 * _e852));
if (_e847 > 0f) {
let _e857 = q_3[2u];
let _e861 = q_3[0u];
let _e864 = q_3[1u];
phi_5652_ = min(min((0.46f - abs(_e857)), _e861), min(-(_e864), (2f * _e847)));
} else {
phi_5652_ = -1f;
}
let _e870 = phi_5652_;
let _e872 = q_3[0u];
let _e874 = syM;
let _e876 = q_3[1u];
param_177 = _e852;
param_178 = _e870;
param_179 = 6i;
param_180 = (((_e825 * _e872) + (_e874 * _e876)) * vec3<f32>(0.42735043f, 0.42735043f, 0.42735043f));
let _e880 = q_3;
param_181 = _e880;
syHit_f((&param_177), (&param_178), (&param_179), (&param_180), (&param_181));
let _e883 = (_e844 - (_e840 * (_e843 - 4f)));
let _e887 = ((_e848 + sqrt(max(_e883, 0f))) / _e840);
q_3 = (_e832 + (_e838 * _e887));
if (_e883 > 0f) {
let _e892 = q_3[2u];
let _e895 = q_3[0u];
let _e897 = q_3[1u];
phi_5658_ = min(min((0.46f - abs(_e892)), _e895), -(_e897));
} else {
phi_5658_ = -1f;
}
let _e901 = phi_5658_;
let _e902 = q_3[0u];
let _e904 = syM;
let _e905 = q_3[1u];
let _e907 = ((_e825 * _e902) + (_e904 * _e905));
let _e910 = q_3;
param_182 = _e887;
param_183 = _e901;
param_184 = 5i;
param_185 = (_e907 * vec3<f32>(-0.5f, -0.5f, -0.5f));
param_186 = (_e910 * vec3<f32>(_e824, 1f, 1f));
syHit_f((&param_182), (&param_183), (&param_184), (&param_185), (&param_186));
let _e914 = dd[2u];
let _e915 = sign(_e914);
let _e919 = oo[2u];
let _e921 = dd[2u];
let _e922 = (((_e915 * -0.46f) - _e919) / _e921);
let _e924 = (_e832 + (_e838 * _e922));
q_3 = _e924;
let _e926 = length(_e924.xy);
let _e930 = q_3[0u];
let _e931 = q_3[1u];
let _e935 = dd[2u];
let _e938 = syE;
param_187 = _e922;
param_188 = min(min((_e926 - 2f), (2.34f - _e926)), min(_e930, -(_e931)));
param_189 = 7i;
param_190 = (_e938 * -(sign(_e935)));
param_191 = _e924;
syHit_f((&param_187), (&param_188), (&param_189), (&param_190), (&param_191));
let _e941 = oo[1u];
let _e944 = dd[1u];
let _e945 = (-(_e941) / _e944);
let _e947 = (_e832 + (_e838 * _e945));
q_3 = _e947;
let _e948 = q_3[0u];
let _e950 = q_3[0u];
let _e954 = q_3[2u];
let _e958 = syM;
let _e959 = dd[1u];
param_192 = _e945;
param_193 = min(min((_e948 - 2f), (2.34f - _e950)), (0.46f - abs(_e954)));
param_194 = 7i;
param_195 = (_e958 * -(sign(_e959)));
param_196 = _e947;
syHit_f((&param_192), (&param_193), (&param_194), (&param_195), (&param_196));
let _e963 = syC;
let _e966 = syM;
pier = ((_e963 + (_e825 * 2.62f)) - (_e966 * 0.2f));
let _e970 = pier[1u];
let _e973 = syE[1u];
pier[1u] = ((0.5f * _e970) - (0.1f * _e973));
let _e976 = pier[1u];
let _e978 = (*ro_2);
param_197 = _e978;
let _e979 = (*rd_3);
param_198 = _e979;
let _e980 = pier;
param_199 = _e980;
param_200 = vec3<f32>(0.2f, _e976, 0.34f);
syBox_f((&param_197), (&param_198), (&param_199), (&param_200));
let _e981 = (*ro_2);
let _e982 = (_e981 - vec3<f32>(-5.6f, 0f, 9f));
let _e983 = (*rd_3);
let _e985 = (*rd_3);
let _e987 = dot(_e983.xz, _e985.xz);
let _e988 = _e982.xz;
let _e989 = (*rd_3);
let _e991 = dot(_e988, _e989.xz);
let _e996 = ((_e991 * _e991) - (_e987 * (dot(_e988, _e988) - 2.6f)));
let _e1001 = ((-(_e991) - sqrt(max(_e996, 0f))) / _e987);
let _e1002 = (*rd_3);
q_3 = (_e982 + (_e1002 * _e1001));
if (_e996 > 0f) {
let _e1007 = q_3[1u];
phi_5660_ = min((2f * _e996), (1.9f - _e1007));
} else {
phi_5660_ = -1f;
}
let _e1011 = phi_5660_;
let _e1012 = q_3[0u];
let _e1013 = q_3[2u];
let _e1016 = q_3[0u];
let _e1017 = q_3[2u];
let _e1019 = q_3[1u];
param_201 = _e1001;
param_202 = _e1011;
param_203 = 8i;
param_204 = (vec3<f32>(_e1012, 0f, _e1013) * vec3<f32>(0.625f, 0.625f, 0.625f));
param_205 = vec3<f32>(atan2(_e1016, _e1017), _e1019, 0f);
syHit_f((&param_201), (&param_202), (&param_203), (&param_204), (&param_205));
let _e1021 = (*ro_2);
param_206 = _e1021;
let _e1022 = (*rd_3);
param_207 = _e1022;
param_208 = vec3<f32>(-8f, 0.36f, 13f);
param_209 = vec3<f32>(16f, 0.36f, 0.28f);
syBox_f((&param_206), (&param_207), (&param_208), (&param_209));
return;
}
fn syWorld_f() {
var phi_5629_: f32;
let _e491 = given.uOwn[0i];
syNight = max(-(_e491), 0f);
syDusk = max(_e491, 0f);
let _e497 = given.uOwn[1i];
syLime = max(-(_e497), 0f);
syDark = max(_e497, 0f);
let _e503 = given.uOwn[2i];
sySnow = max(-(_e503), 0f);
syWet = max(_e503, 0f);
let _e509 = given.uOwn[3i];
syClear = max(-(_e509), 0f);
syThick = max(_e509, 0f);
let _e514 = given.uVar;
if (_e514 < 0.5f) {
let _e518 = given.uOwn[5i];
phi_5629_ = (0.2f * _e518);
} else {
phi_5629_ = 0f;
}
let _e521 = phi_5629_;
let _e522 = (0.66f + _e521);
let _e523 = sin(_e522);
let _e524 = cos(_e522);
syE = vec3<f32>(0f, _e523, _e524);
syM = vec3<f32>(0f, _e524, -(_e523));
let _e528 = syDusk;
syH0_ = (0.68f + (0.12f * _e528));
let _e531 = syH0_;
let _e533 = given.uLoop;
syH = (_e531 - (0.3f * cos((6.2831855f * _e533))));
let _e538 = syH;
let _e540 = syM;
let _e542 = syH;
syS = ((_e540 * cos(_e538)) + (vec3<f32>(1f, 0f, 0f) * sin(_e542)));
let _e547 = syM[1u];
syC = vec3<f32>(0f, ((2f * _e547) + 0.16f), 0f);
let _e553 = given.uOwn[5i];
let _e556 = (0.9f * max(-(_e553), 0f));
syBowl = (vec3<f32>(1.9f, 0f, -5.6f) + vec3<f32>(0f, _e556, 0f));
syBR = sqrt((2.25f + (_e556 * _e556)));
let _e562 = syWet;
syPool = mix(-1.75f, -0.3f, smoothstep(0f, 1f, _e562));
let _e566 = given.uPhrase;
let _e570 = given.uTime;
let _e574 = (mix(1.02f, 0.15f, smoothstep(0f, 0.9f, _e566)) + (0.06f * sin((_e570 * 0.23f))));
let _e576 = syS;
let _e579 = syS;
syRingN = ((_e576 * cos(_e574)) + (normalize(cross(_e579, vec3<f32>(0.3f, 1f, 0f))) * sin(_e574)));
let _e585 = given.uTone;
sySunC = vec3<f32>(2.8f, mix(2.05f, 2.3f, _e585), mix(1.25f, 1.75f, _e585));
let _e589 = sySunC;
let _e590 = syDusk;
sySunC = mix(_e589, vec3<f32>(3f, 1.2f, 0.42f), vec3(_e590));
let _e593 = sySunC;
let _e594 = syNight;
sySunC = mix(_e593, vec3<f32>(0.36f, 0.47f, 0.66f), vec3(_e594));
let _e598 = given.uDrone;
sySkyC = mix(vec3<f32>(0.19f, 0.22f, 0.37f), vec3<f32>(0.05f, 0.12f, 0.38f), vec3((0.8f * _e598)));
let _e602 = sySkyC;
let _e603 = syDusk;
sySkyC = mix(_e602, vec3<f32>(0.25f, 0.17f, 0.4f), vec3(_e603));
let _e606 = sySkyC;
let _e607 = syNight;
sySkyC = mix(_e606, vec3<f32>(0.03f, 0.045f, 0.11f), vec3(_e607));
let _e610 = syClear;
let _e613 = sySkyC;
sySkyC = (_e613 * mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(0.4f, 0.55f, 0.95f), vec3(_e610)));
let _e616 = given.uPad;
let _e618 = given.uMic;
let _e625 = sySunC;
syBounce = ((vec3<f32>(0.27f, 0.115f, 0.055f) * (0.75f + (1.2f * clamp((_e616 + (0.5f * _e618)), 0f, 1f)))) * dot(_e625, vec3<f32>(0.15f, 0.15f, 0.15f)));
return;
}
fn render_f(p_5: ptr<function, vec2<f32>>) -> vec3<f32> {
var ro_3: vec3<f32>;
var e: vec2<f32>;
var s: vec2<f32>;
var from_: vec3<f32>;
var rd_4: vec3<f32>;
var param_210: vec3<f32>;
var param_211: vec3<f32>;
var param_212: vec3<f32>;
var param_213: vec3<f32>;
var param_214: vec3<f32>;
var param_215: vec2<f32>;
var rip: vec2<f32>;
var param_216: vec2<f32>;
var param_217: vec2<f32>;
var P_3: vec3<f32>;
var param_218: f32;
var param_219: f32;
var param_220: f32;
var param_221: f32;
var lf: vec2<f32>;
var param_222: f32;
var param_223: f32;
var param_224: f32;
var g_2: vec2<f32>;
var param_225: f32;
var param_226: f32;
var phi_5873_: vec3<f32>;
var phi_5874_: vec3<f32>;
var phi_5875_: vec3<f32>;
var phi_5878_: f32;
var phi_5877_: vec3<f32>;
var phi_5876_: i32;
var phi_5879_: vec3<f32>;
var phi_5881_: f32;
var phi_5883_: f32;
var phi_5882_: f32;
var phi_5904_: f32;
var phi_5903_: vec3<f32>;
var phi_5897_: vec3<f32>;
var phi_5900_: vec3<f32>;
var phi_5898_: vec3<f32>;
var phi_5902_: vec3<f32>;
var phi_5901_: i32;
var local_2: vec3<f32>;
var local_3: f32;
var local_4: vec3<f32>;
var local_5: vec3<f32>;
syWorld_f();
let _e517 = given.uVar;
let _e518 = (_e517 > 0.5f);
let _e521 = given.uRes[0u];
let _e524 = given.uRes[1u];
let _e530 = given.uOwn[4i];
let _e535 = (1f + (0.55f * (1f - smoothstep(0.6f, 1.3f, (_e521 / _e524)))));
let _e537 = (*p_5)[0u];
let _e539 = given.uCue;
let _e543 = (*p_5)[1u];
sySun = (1f - ((0.9f * (1f - smoothstep(0.35f, 0.95f, abs(((_e537 - mix(1.6f, -1.4f, _e539)) + (0.15f * sin((_e543 * 5f)))))))) * smoothstep(0f, 0.2f, _e539)));
let _e556 = given.uTime;
let _e560 = select(1.12f, 1f, _e518);
let _e561 = vec3(max(-(_e530), 0f));
let _e563 = vec3(max(_e530, 0f));
ro_3 = mix(mix(vec3<f32>(-1.7f, 1.6f, -4.6f), vec3<f32>(-2f, 0.4f, -3.9f), _e561), vec3<f32>(-4.6f, 5.2f, -3.7f), _e563);
phi_5873_ = mix(mix(vec3<f32>(-0.95f, 1.42f, 0f), vec3<f32>(-1f, 1.7f, 0.6f), _e561), vec3<f32>(-1f, 0.6f, 0.5f), _e563);
if _e518 {
ro_3 = mix(mix(vec3<f32>(2.2f, 1.16f, -7.5f), vec3<f32>(2.2f, 0.75f, -8f), _e561), vec3<f32>(2.5f, 3.5f, -7f), _e563);
phi_5873_ = mix(mix(vec3<f32>(1.6f, 0.12f, -5.2f), vec3<f32>(1.6f, -0.25f, -5f), _e561), vec3<f32>(1.6f, -0.4f, -5.4f), _e563);
}
let _e572 = phi_5873_;
let _e575 = given.uOwn[6i];
phi_5874_ = _e572;
if (_e575 != 0f) {
let _e577 = ro_3;
let _e578 = vec3(_e518);
let _e581 = vec3(max(_e575, 0f));
let _e588 = vec3(max(-(_e575), 0f));
ro_3 = mix(mix(_e577, select(vec3<f32>(0f, 0.95f, -6.4f), vec3<f32>(2.45f, -0.5f, -6.5f), _e578), _e581), select(vec3<f32>(-2.15f, 1.75f, -1.95f), vec3<f32>(3.4f, 2.2f, -11.5f), _e578), _e588);
phi_5874_ = mix(mix(_e572, select(vec3<f32>(0f, 1.75f, 0f), vec3<f32>(1.5f, -0.55f, -4.8f), _e578), _e581), select(vec3<f32>(-1.35f, 0.75f, 0.25f), vec3<f32>(0.7f, 0.75f, -2f), _e578), _e588);
}
let _e593 = phi_5874_;
let _e595 = ro_3[0u];
ro_3[0u] = (_e595 + (0.1f * sin((_e556 * 0.021f))));
let _e597 = ro_3;
let _e599 = normalize((_e593 - _e597));
let _e601 = normalize(cross(vec3<f32>(0f, 1f, 0f), _e599));
let _e602 = cross(_e599, _e601);
phi_5875_ = _e601;
if _e518 {
phi_5875_ = -(_e601);
}
let _e605 = phi_5875_;
syPx = (_e535 / (_e524 * _e560));
e = ((vec2<f32>(0.22f, 0.31f) * _e535) / vec2(_e524));
let _e611 = (*p_5);
let _e612 = (_e611 * _e535);
s = _e612;
let _e613 = ro_3;
from_ = _e613;
let _e614 = (_e599 * _e560);
let _e616 = s[0u];
let _e618 = e[0u];
let _e623 = s[1u];
let _e625 = e[1u];
rd_4 = normalize(((_e614 + (_e605 * (_e616 + _e618))) + (_e602 * (_e623 + _e625))));
phi_5878_ = 0f;
phi_5877_ = vec3<f32>(0f, 0f, 0f);
phi_5876_ = 0i;
loop {
let _e631 = phi_5878_;
let _e633 = phi_5877_;
let _e635 = phi_5876_;
phi_5897_ = _e633;
if (_e635 < 2i) {
let _e637 = from_;
param_210 = _e637;
let _e638 = rd_4;
param_211 = _e638;
syTrace_f((&param_210), (&param_211));
let _e639 = from_;
param_212 = _e639;
let _e640 = rd_4;
param_213 = _e640;
let _e641 = syShade_f((&param_212), (&param_213));
param_214 = (_e641 * 1.1f);
let _e643 = screenOf_f((&param_214));
if (_e635 == 0i) {
phi_5879_ = _e643;
} else {
phi_5879_ = mix(_e633, _e643, vec3(_e631));
}
let _e648 = phi_5879_;
if (_e635 == 1i) {
phi_5897_ = _e648;
break;
}
let _e650 = syId;
if (_e650 == 10i) {
let _e652 = syPool;
let _e654 = from_[1u];
let _e657 = rd_4[1u];
phi_5881_ = ((_e652 - _e654) / _e657);
} else {
let _e659 = syT;
phi_5881_ = _e659;
}
let _e661 = phi_5881_;
let _e662 = from_;
let _e663 = rd_4;
let _e665 = (_e662 + (_e663 * _e661));
let _e666 = syId;
phi_5883_ = 0f;
if (_e666 == 1i) {
let _e668 = syWet;
param_215 = ((_e665.xz * 0.8f) + vec2<f32>(2f, 2f));
let _e673 = noise_f((&param_215));
phi_5883_ = smoothstep(0f, 0.12f, (((_e668 * 1.25f) - (_e673 * 0.9f)) - 0.1f));
}
let _e679 = phi_5883_;
let _e680 = syId;
let _e682 = syT;
phi_5882_ = _e679;
if ((_e680 == 10i) && (_e661 < _e682)) {
let _e685 = syWet;
phi_5882_ = smoothstep(0f, 0.1f, _e685);
}
let _e688 = phi_5882_;
let _e690 = syWet;
if ((_e688 > 0f) && (_e690 > 0f)) {
let _e694 = (_e665.xz * 3f);
param_216 = (_e694 + vec2((_e556 * 0.11f)));
let _e698 = noise_f((&param_216));
param_217 = ((_e694 - vec2((_e556 * 0.09f))) + vec2<f32>(8f, 8f));
let _e703 = noise_f((&param_217));
rip = (vec2<f32>(_e698, _e703) - vec2<f32>(0.5f, 0.5f));
let _e707 = rd_4[1u];
let _e710 = (1f - clamp(-(_e707), 0f, 1f));
from_ = (_e665 + vec3<f32>(0f, 0.002f, 0f));
let _e721 = rd_4[0u];
let _e722 = rd_4[1u];
let _e725 = rd_4[2u];
let _e728 = rip[0u];
let _e730 = rip[1u];
rd_4 = normalize((vec3<f32>(_e721, -(_e722), _e725) + (vec3<f32>(_e728, 0f, _e730) * 0.012f)));
phi_5904_ = ((0.3f + (((0.7f * _e710) * _e710) * _e710)) * _e688);
phi_5903_ = (_e648 * mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(0.7f, 0.8f, 0.82f), vec3(_e688)));
} else {
let _e735 = syNear;
let _e736 = syT;
if (_e735 < (_e736 * 1.01f)) {
let _e739 = s[0u];
let _e740 = e[0u];
let _e744 = s[1u];
let _e745 = e[1u];
rd_4 = normalize(((_e614 + (_e605 * (_e739 - _e740))) + (_e602 * (_e744 - _e745))));
} else {
phi_5897_ = _e648;
break;
}
phi_5904_ = 0.5f;
phi_5903_ = _e648;
}
let _e751 = phi_5904_;
let _e753 = phi_5903_;
local_3 = _e751;
local_4 = _e753;
continue;
} else {
break;
}
continuing {
let _e961 = local_3;
phi_5878_ = _e961;
let _e964 = local_4;
phi_5877_ = _e964;
phi_5876_ = (_e635 + 1i);
}
}
let _e756 = phi_5897_;
let _e757 = s[0u];
let _e760 = s[1u];
rd_4 = normalize(((_e614 + (_e605 * _e757)) + (_e602 * _e760)));
let _e764 = syC;
let _e766 = syH;
let _e769 = syM;
let _e771 = syH;
phi_5900_ = _e756;
phi_5898_ = ((_e764 + vec3<f32>(-0.42f, 0f, 0f)) + (((_e769 * -(cos(_e766))) - (vec3<f32>(1f, 0f, 0f) * sin(_e771))) * 2f));
if _e518 {
let _e777 = ro_3;
let _e778 = (vec3<f32>(1.9f, 0f, -5.6f) - _e777);
let _e779 = rd_4;
let _e780 = cross(_e779, vec3<f32>(0.907f, 0f, 0.42f));
let _e782 = syPx;
let _e783 = (dot(_e778, _e779) * _e782);
let _e794 = syRingN;
let _e795 = dot(_e779, _e794);
let _e796 = syRingN;
let _e804 = (((_e779 * dot(_e778, _e796)) / vec3(select(_e795, 0.04f, (abs(_e795) < 0.04f)))) - _e778);
P_3 = _e804;
param_218 = ((abs(dot(_e778, _e780)) / max(length(_e780), 0.001f)) - 0.006f);
param_219 = _e783;
let _e806 = syIn_f((&param_218), (&param_219));
let _e811 = length(_e804);
let _e817 = P_3[1u];
let _e824 = sySun;
param_220 = (abs((_e811 - 0.17f)) - 0.02f);
param_221 = _e783;
let _e831 = syIn_f((&param_220), (&param_221));
let _e834 = syBowl;
let _e835 = syS;
let _e836 = syBR;
phi_5900_ = mix(mix(_e756, vec3<f32>(0.09f, 0.07f, 0.07f), vec3((((_e806 * step(abs((dot(cross(_e778, _e779), _e780) / max(dot(_e780, _e780), 0.0001f))), 1.5f)) * 0.9f) * step(0.17f, _e811)))), ((vec3<f32>(0.72f, 0.46f, 0.18f) * (0.35f + (0.65f * clamp((0.5f + (6f * _e817)), 0f, 1f)))) * (0.35f + (0.65f * _e824))), vec3(_e831));
phi_5898_ = (_e834 - (_e835 * _e836));
}
let _e840 = phi_5900_;
let _e842 = phi_5898_;
let _e843 = ro_3;
let _e844 = (_e842 - _e843);
let _e846 = max(dot(_e844, _e599), 0.1f);
let _e848 = given.uHits;
param_222 = (5f * _e848);
let _e850 = rot_f((&param_222));
lf = (((_e850 * ((_e612 - ((vec2<f32>(dot(_e844, _e605), dot(_e844, _e602)) * _e560) / vec2(_e846))) - vec2<f32>((0.03f * sin((_e848 * 7f))), (0.02f + (0.2f * _e848))))) * _e846) * 0.15f);
let _e869 = lf[0u];
let _e871 = lf[1u];
param_223 = (length(vec2<f32>(_e869, (abs(_e871) + 0.014f))) - 0.02f);
param_224 = 0.002f;
let _e877 = syIn_f((&param_223), (&param_224));
phi_5902_ = mix(_e840, vec3<f32>(0.3f, 0.36f, 0.1f), vec3((_e877 * clamp((_e848 * 3f), 0f, 1f))));
phi_5901_ = 0i;
loop {
let _e884 = phi_5902_;
let _e886 = phi_5901_;
local_2 = _e884;
if (_e886 < 3i) {
let _e888 = f32(_e886);
let _e892 = fract(((_e556 * 0.03f) + (_e888 * 0.09f)));
let _e893 = (*p_5);
let _e901 = (_e888 * 2f);
let _e907 = (_e893 - vec2<f32>((1.1f - (2.2f * _e892)), (((0.3f - (0.07f * _e888)) + (0.05f * _e892)) + (0.02f * sin(((_e556 * 0.5f) + _e901))))));
g_2 = _e907;
let _e909 = g_2[0u];
let _e910 = abs(_e909);
let _e913 = g_2[1u];
let _e929 = g_2[0u];
let _e930 = g_2[0u];
param_225 = min(max((abs((_e913 - ((_e910 * 0.90909094f) * ((0.5f + (0.3f * sin(((_e556 * 3f) + _e901)))) - (_e910 * 7.2727275f))))) - (0.005f * clamp((1f - (_e910 * 18.181818f)), 0f, 1f))), ((_e929 * _e930) - 0.003f)), (length((_e907 * vec2<f32>(0.45f, 1f))) - 0.007f));
param_226 = 0.0015f;
let _e938 = syIn_f((&param_225), (&param_226));
let _e940 = given.uKeys;
local_5 = mix(_e884, vec3<f32>(0.16f, 0.52f, 0.2f), vec3((((_e938 * clamp((_e940 * 1.5f), 0f, 1f)) * clamp((_e892 * 10f), 0f, 1f)) * clamp((10f - (10f * _e892)), 0f, 1f))));
continue;
} else {
break;
}
continuing {
let _e977 = local_5;
phi_5902_ = _e977;
phi_5901_ = (_e886 + 1i);
}
}
let _e955 = local_2;
return _e955;
}
fn worldStand_f(p_6: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_227: f32;
var phi_5906_: f32;
let _e493 = given.uStand[0u];
param_227 = _e493;
let _e494 = rot_f((&param_227));
let _e495 = (*p_6);
(*p_6) = (_e494 * _e495);
let _e499 = given.uBend[0u];
if (_e499 > 1.5f) {
let _e501 = (6.2831855f / _e499);
let _e502 = (*p_6);
let _e503 = length(_e502);
if (_e503 > 0.00001f) {
let _e506 = (*p_6)[1u];
let _e508 = (*p_6)[0u];
phi_5906_ = atan2(_e506, _e508);
} else {
phi_5906_ = 0f;
}
let _e511 = phi_5906_;
let _e518 = abs(((_e511 - (floor((_e511 / _e501)) * _e501)) - (3.1415927f / _e499)));
(*p_6) = (vec2<f32>(cos(_e518), sin(_e518)) * _e503);
}
let _e525 = given.uBend[1u];
let _e527 = (*p_6);
let _e528 = (*p_6);
let _e533 = (*p_6);
(*p_6) = (_e533 * max(0.2f, (1f + ((0.55f * _e525) * dot(_e527, _e528)))));
let _e537 = given.uBend[2u];
let _e540 = (*p_6)[1u];
let _e543 = given.uTime;
let _e547 = (*p_6)[1u];
let _e555 = (*p_6)[0u];
let _e560 = (*p_6)[0u];
let _e569 = (*p_6);
(*p_6) = (_e569 + (vec2<f32>((sin(((_e540 * 9f) + (_e543 * 0.53f))) + (0.6f * sin(((_e547 * 21f) - (_e543 * 0.71f))))), (sin(((_e555 * 8f) - (_e543 * 0.47f))) + (0.6f * sin(((_e560 * 19f) + (_e543 * 0.67f)))))) * (0.02f * _e537)));
let _e571 = (*p_6);
let _e574 = given.uStand[3u];
let _e578 = given.uStand;
return ((_e571 / vec2(_e574)) + _e578.yz);
}
fn main_1() {
var param_228: vec2<f32>;
var param_229: vec2<f32>;
var param_230: vec3<f32>;
var param_231: vec2<f32>;
var param_232: vec3<f32>;
var param_233: f32;
var param_234: vec3<f32>;
var param_235: vec2<f32>;
var phi_5627_: vec2<f32>;
var phi_5628_: vec3<f32>;
let _e498 = gl_FragCoord_1[0u];
let _e501 = given.uRes[1u];
let _e503 = gl_FragCoord_1[1u];
let _e505 = gl_FragCoord_1;
let _e510 = vec4<f32>(_e498, (_e501 - _e503), _e505.z, _e505.w).xy;
let _e512 = given.uRes;
let _e516 = ((_e510 - (_e512 * 0.5f)) / vec2(_e501));
let _e518 = given.uSize;
let _e521 = (_e516 / vec2((0.5f + _e518)));
let _e523 = given.uWorld;
let _e524 = (_e523 > 0.5f);
phi_5627_ = _e521;
if _e524 {
param_228 = _e521;
let _e525 = worldStand_f((&param_228));
phi_5627_ = _e525;
}
let _e527 = phi_5627_;
param_229 = _e527;
let _e528 = render_f((&param_229));
let _e529 = max(_e528, vec3<f32>(0f, 0f, 0f));
phi_5628_ = _e529;
if _e524 {
param_230 = _e529;
param_231 = _e516;
let _e530 = worldColour_f((&param_230), (&param_231));
phi_5628_ = _e530;
}
let _e532 = phi_5628_;
param_232 = _e532;
let _e534 = given.uHue;
param_233 = _e534;
let _e535 = hueShift_f((&param_232), (&param_233));
param_234 = _e535;
let _e536 = grade_f((&param_234));
let _e538 = given.uTime;
param_235 = (_e510 + vec2((fract(_e538) * 91.7f)));
let _e543 = hash21_f((&param_235));
let _e548 = clamp((_e536 + vec3(((_e543 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e548.x, _e548.y, _e548.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
