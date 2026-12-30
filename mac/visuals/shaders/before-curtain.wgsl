const table_0: array<f32, 5> = array<f32, 5>(0.15f, 0.8f, 0.35f, 0.9f, 0.1f);
const table_1: array<f32, 5> = array<f32, 5>(0.82f, 1.12f, 1.5f, 2f, 2.6f);
const table_2: array<vec4<f32>, 5> = array<vec4<f32>, 5>(vec4<f32>(0.52f, 0.46f, 0.05f, 0.95f), vec4<f32>(0.68f, 0.62f, 0.02f, 0.75f), vec4<f32>(0.76f, 0.6f, 0.25f, 1.2f), vec4<f32>(0.84f, 0.6f, 0.2f, 0.9f), vec4<f32>(0.9f, 0.35f, 0.4f, 1.4f));
const table_3: array<f32, 5> = array<f32, 5>(-4.7f, -3.1f, -1.9f, -0.05f, -0.85f);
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
var<private> bcTint: vec3<f32>;
var<private> bcPleat: f32;
var<private> bcBlow: f32;
var<private> bcBlown: f32;
var<private> bcTall: f32;
var<private> bcHit: f32;
var<private> bcLift: f32;
var<private> bcCue: f32;
var<private> bcDye: vec3<f32>;
var<private> bcSheen: vec3<f32>;
var<private> bcWarm: vec3<f32>;
var<private> bcBack: f32;
var<private> bcPx: f32;
var<private> bcHow: vec4<f32>;
var<private> bcWide: f32;
var<private> bcFloor: f32;
var<private> bcL0_: f32;
var<private> bcL1_: f32;
var<private> bcSag: f32;
var<private> bcEye: vec2<f32>;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e456 = (*p);
(*p) = fract((_e456 * vec2<f32>(105.354f, 406.228f)));
let _e459 = (*p);
let _e460 = (*p);
let _e463 = (*p);
(*p) = (_e463 + vec2(dot(_e459, (_e460 + vec2<f32>(47.04f, 47.04f)))));
let _e467 = (*p)[0u];
let _e469 = (*p)[1u];
return fract((_e467 * _e469));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e456 = (*c);
let _e464 = (*c)[2u];
let _e468 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e456.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e468)) * _e464);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e458 = (*c_1);
let _e463 = (*c_1);
let _e469 = (*c_1)[2u];
let _e471 = (*c_1)[1u];
let _e474 = mix(vec4<f32>(_e458.z, _e458.y, -1f, 0.6666667f), vec4<f32>(_e463.y, _e463.z, 0f, -0.33333334f), vec4(step(_e469, _e471)));
q = _e474;
let _e477 = (*c_1)[0u];
let _e482 = (*c_1)[0u];
let _e487 = q[0u];
let _e488 = (*c_1)[0u];
r = mix(vec4<f32>(_e474.x, _e474.y, _e474.w, _e477), vec4<f32>(_e482, _e474.y, _e474.z, _e474.x), vec4(step(_e487, _e488)));
let _e493 = r[0u];
let _e495 = r[3u];
let _e497 = r[1u];
let _e499 = (_e493 - min(_e495, _e497));
let _e501 = r[2u];
let _e502 = r[3u];
let _e503 = r[1u];
let _e510 = r[0u];
let _e513 = r[0u];
return vec3<f32>(abs((_e501 + ((_e502 - _e503) / ((6f * _e499) + 0.000001f)))), (_e499 / (_e510 + 0.000001f)), _e513);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_6199_: bool;
let _e460 = given.uCalm;
let _e461 = (_e460 <= 0f);
phi_6199_ = _e461;
if _e461 {
let _e463 = given.uPull;
phi_6199_ = (_e463 <= 0f);
}
let _e466 = phi_6199_;
if _e466 {
let _e467 = (*c_2);
return _e467;
}
let _e468 = (*c_2);
param = _e468;
let _e469 = gradeToHsv_f((&param));
h = _e469;
let _e471 = given.uArcMid;
let _e473 = given.uArcWide;
let _e475 = h[0u];
let _e483 = h[1u];
let _e486 = h[2u];
param_1 = vec3<f32>(fract((_e471 + (_e473 * sin((6.2831855f * (_e475 - 0.32f)))))), (_e483 * 0.9f), _e486);
let _e488 = gradeToRgb_f((&param_1));
let _e489 = (*c_2);
let _e491 = given.uPull;
(*c_2) = mix(_e489, _e488, vec3(_e491));
let _e494 = (*c_2);
let _e496 = (*c_2);
(*c_2) = mix(_e496, vec3(dot(_e494, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e460));
let _e500 = min(_e460, 0.5f);
let _e501 = (*c_2);
return ((_e501 * (1f - (0.2f * _e500))) + vec3((0.024f * _e500)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e457 = (*turn);
let _e458 = (_e457 * 6.2831855f);
let _e459 = cos(_e458);
let _e460 = (*c_3);
let _e462 = (*c_3);
let _e467 = (*c_3);
return (((_e460 * _e459) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e462) * sin(_e458))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e467)) * (1f - _e459)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e456 = (*c_4);
return dot(_e456, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_6617_: f32;
var phi_6618_: vec3<f32>;
var phi_6619_: f32;
let _e460 = (*c_5);
let _e464 = given.uTouch[0u];
(*c_5) = (min(_e460, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e464)));
let _e468 = (*c_5);
let _e471 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e468, vec3((1f + (select(1.1f, 0.7f, (_e471 < 0f)) * _e471)))), vec3<f32>(0f, 0f, 0f));
let _e479 = (*c_5);
param_2 = _e479;
let _e480 = worldLight_f((&param_2));
let _e483 = given.uTouch[3u];
phi_6617_ = _e480;
if (_e483 > 0f) {
let _e485 = (*c_5);
(*c_5) = max((_e485 + vec3((_e483 * (1f - (2f * min(_e480, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e493 = (*c_5);
param_3 = _e493;
let _e494 = worldLight_f((&param_3));
phi_6617_ = _e494;
}
let _e496 = phi_6617_;
let _e498 = given.uToned;
if (_e498 > 0f) {
let _e500 = clamp(_e496, 0f, 1f);
if (_e500 < 0.5f) {
let _e504 = given.uTones[0i];
let _e507 = given.uTones[1i];
phi_6618_ = mix(_e504, _e507, vec3(smoothstep(0f, 0.5f, _e500)));
} else {
let _e513 = given.uTones[1i];
let _e516 = given.uTones[2i];
phi_6618_ = mix(_e513, _e516, vec3(smoothstep(0.5f, 1f, _e500)));
}
let _e521 = phi_6618_;
let _e522 = (*c_5);
(*c_5) = mix(_e522, _e521, vec3(_e498));
}
let _e525 = (*c_5);
param_4 = _e525;
let _e526 = worldLight_f((&param_4));
let _e528 = (*c_5);
let _e531 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e526), _e528, vec3((1f + (select(1.2f, 1f, (_e531 < 0f)) * _e531)))), vec3<f32>(0f, 0f, 0f));
let _e541 = given.uMist[3u];
if (_e541 > 0f) {
let _e544 = (*p_1)[1u];
let _e546 = clamp((0.5f + _e544), 0f, 1f);
let _e548 = given.uMistFrom;
if (_e548 < 0f) {
phi_6619_ = mix(1f, (1f - _e546), -(_e548));
} else {
phi_6619_ = mix(1f, _e546, _e548);
}
let _e555 = phi_6619_;
let _e556 = (*c_5);
let _e558 = given.uMist;
(*c_5) = mix(_e556, _e558.xyz, vec3(clamp((_e541 * mix(1f, (1.4f * _e555), abs(_e548))), 0f, 1f)));
}
let _e567 = (*c_5);
let _e569 = given.uEdge;
let _e570 = (*p_1);
return (_e567 * (1f - (_e569 * smoothstep(0.3f, 1.05f, length((_e570 * vec2<f32>(0.8f, 1.1f)))))));
}
fn hash11_f(n: ptr<function, f32>) -> f32 {
let _e456 = (*n);
return fract((sin((_e456 * 127.1f)) * 43758.547f));
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_401_: bool;
var phi_408_: bool;
var phi_415_: bool;
let _e457 = (*uv)[0u];
let _e458 = (_e457 < 0f);
phi_401_ = _e458;
if !(_e458) {
let _e460 = (*uv)[0u];
phi_401_ = (_e460 > 1f);
}
let _e463 = phi_401_;
phi_408_ = _e463;
if !(_e463) {
let _e466 = (*uv)[1u];
phi_408_ = (_e466 < 0f);
}
let _e469 = phi_408_;
phi_415_ = _e469;
if !(_e469) {
let _e472 = (*uv)[1u];
phi_415_ = (_e472 > 1f);
}
let _e475 = phi_415_;
if _e475 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e476 = (*uv);
let _e477 = textureSample(uMapT, uMapS, _e476);
return _e477;
}
fn noise_f(p_2: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_5: vec2<f32>;
var param_6: vec2<f32>;
var param_7: vec2<f32>;
var param_8: vec2<f32>;
let _e461 = (*p_2);
let _e462 = floor(_e461);
let _e463 = (*p_2);
let _e464 = fract(_e463);
f = ((_e464 * _e464) * (vec2<f32>(3f, 3f) - (_e464 * 2f)));
param_5 = _e462;
let _e469 = hash21_f((&param_5));
param_6 = (_e462 + vec2<f32>(1f, 0f));
let _e471 = hash21_f((&param_6));
let _e473 = f[0u];
param_7 = (_e462 + vec2<f32>(0f, 1f));
let _e476 = hash21_f((&param_7));
param_8 = (_e462 + vec2<f32>(1f, 1f));
let _e478 = hash21_f((&param_8));
let _e479 = f[0u];
let _e482 = f[1u];
return mix(mix(_e469, _e471, _e473), mix(_e476, _e478, _e479), _e482);
}
fn bcDn_f(a: ptr<function, f32>, b: ptr<function, f32>, x: ptr<function, f32>) -> f32 {
let _e458 = (*a);
let _e459 = (*b);
let _e460 = (*x);
return (1f - smoothstep(_e458, _e459, _e460));
}
fn bcBy_f(low: ptr<function, vec3<f32>>, mid: ptr<function, vec3<f32>>, high: ptr<function, vec3<f32>>, q_1: ptr<function, f32>) -> vec3<f32> {
var phi_6372_: vec3<f32>;
let _e459 = (*q_1);
if (_e459 < 0f) {
let _e461 = (*mid);
let _e462 = (*low);
let _e463 = (*q_1);
phi_6372_ = mix(_e461, _e462, vec3(-(_e463)));
} else {
let _e467 = (*mid);
let _e468 = (*high);
let _e469 = (*q_1);
phi_6372_ = mix(_e467, _e468, vec3(_e469));
}
let _e473 = phi_6372_;
return _e473;
}
fn bcSky_f(p_3: ptr<function, vec2<f32>>, hor: ptr<function, f32>) -> vec3<f32> {
var param_9: vec3<f32>;
var param_10: vec3<f32>;
var param_11: vec3<f32>;
var param_12: f32;
var param_13: vec3<f32>;
var param_14: vec3<f32>;
var param_15: vec3<f32>;
var param_16: f32;
var param_17: f32;
var param_18: f32;
var param_19: f32;
var param_20: vec2<f32>;
var param_21: vec2<f32>;
var param_22: f32;
var param_23: f32;
var param_24: f32;
var m: vec4<f32>;
var param_25: vec2<f32>;
var param_26: f32;
var param_27: f32;
var param_28: f32;
var param_29: f32;
var w: vec2<f32>;
var param_30: vec2<f32>;
var param_31: vec2<f32>;
var param_32: f32;
var param_33: f32;
var param_34: f32;
var param_35: f32;
var param_36: f32;
var param_37: f32;
var phi_6571_: vec3<f32>;
var phi_6565_: i32;
var phi_6570_: vec3<f32>;
var phi_6566_: f32;
var phi_6567_: f32;
var local: vec3<f32>;
var local_1: vec3<f32>;
let _e489 = (*p_3)[1u];
let _e490 = (*hor);
let _e491 = (_e489 - _e490);
let _e493 = (*p_3)[0u];
let _e496 = given.uLoop;
let _e497 = (6.2831855f * _e496);
let _e505 = vec2<f32>(((_e493 - 0.2f) - (0.08f * sin(_e497))), ((_e491 - 0.11f) - (0.03f * cos(_e497))));
param_9 = vec3<f32>(0.3f, 0.52f, 0.85f);
param_10 = vec3<f32>(1.7f, 0.86f, 0.38f);
param_11 = vec3<f32>(2.2f, 0.42f, 0.07f);
let _e508 = given.uOwn[4i];
param_12 = _e508;
let _e509 = bcBy_f((&param_9), (&param_10), (&param_11), (&param_12));
param_13 = vec3<f32>(0.03f, 0.06f, 0.2f);
param_14 = vec3<f32>(0.34f, 0.56f, 1f);
param_15 = vec3<f32>(0.5f, 0.06f, 0.16f);
param_16 = _e508;
let _e510 = bcBy_f((&param_13), (&param_14), (&param_15), (&param_16));
let _e514 = dot(_e505, _e505);
let _e519 = given.uMic;
let _e524 = given.uCue;
param_17 = 0.063f;
param_18 = 0.066f;
param_19 = length(_e505);
let _e528 = bcDn_f((&param_17), (&param_18), (&param_19));
let _e533 = (*p_3)[0u];
let _e536 = given.uTime;
let _e541 = vec2<f32>(((_e533 * 2.6f) + (0.01f * _e536)), ((_e491 * 12f) + 3f));
param_20 = _e541;
let _e542 = noise_f((&param_20));
param_21 = ((_e541 * 2.3f) + vec2<f32>(5f, 5f));
let _e546 = noise_f((&param_21));
param_22 = 0.02f;
param_23 = 0.45f;
param_24 = _e491;
let _e553 = bcDn_f((&param_22), (&param_23), (&param_24));
let _e557 = (*p_3)[0u];
param_25 = vec2<f32>((0.5f + (0.4f * _e557)), (1f - (_e491 * 2.2f)));
let _e563 = piece_f((&param_25));
m = _e563;
let _e564 = (*p_3)[0u];
let _e570 = m[3u];
m[3u] = (_e570 * smoothstep(0f, 0.2f, (0.5f - (0.4f * abs(_e564)))));
let _e572 = m;
let _e574 = m[3u];
let _e580 = m[3u];
let _e585 = mix(mix((mix(_e509, _e510, vec3(smoothstep(-0.05f, 0.4f, _e491))) + (_e509 * (((exp((_e514 * -14f)) * (1.1f + (0.5f * _e519))) + (0.25f * _e524)) + (0.9f * _e528)))), ((_e509 * 0.9f) + vec3<f32>(0.35f, 0.35f, 0.35f)), vec3(((0.75f * smoothstep(0.45f, 0.62f, ((0.62f * _e542) + (0.38f * _e546)))) * _e553))), ((_e572.xyz / vec3(max(_e574, 0.02f))) * (vec3<f32>(0.5f, 0.5f, 0.5f) + _e509)), vec3(((0.5f * _e580) * smoothstep(0f, 0.06f, _e491))));
let _e588 = given.uOwn[7i];
let _e589 = (_e588 < 0f);
phi_6570_ = _e585;
if _e589 {
phi_6571_ = _e585;
phi_6565_ = 0i;
loop {
let _e591 = phi_6571_;
let _e593 = phi_6565_;
local_1 = _e591;
if (_e593 < 3i) {
let _e595 = (*p_3)[0u];
let _e596 = f32(_e593);
let _e601 = ((_e595 * (30f - (8f * _e596))) + (5.3f * _e596));
let _e602 = floor(_e601);
param_26 = (_e602 + (9f * _e596));
let _e605 = hash11_f((&param_26));
let _e617 = (*p_3)[0u];
let _e625 = (_e491 / max((((0.05f + (0.035f * _e596)) * (0.5f + (0.9f * _e605))) * (0.45f + (0.75f * smoothstep(0.1f, 0.8f, abs((_e617 - 0.2f)))))), 0.0001f));
let _e632 = step(_e625, 1f);
param_27 = -0.02f;
param_28 = 0.02f;
param_29 = (((abs((((_e601 - _e602) - 0.3f) - (0.4f * _e605))) * 2f) * (0.7f - (0.1f * _e596))) - ((((1f - _e625) * (1.12f - (0.6f * fract((_e625 * 4f))))) * _e632) + 0.02f));
let _e647 = bcDn_f((&param_27), (&param_28), (&param_29));
local = mix(_e591, mix(((_e509 * 0.55f) + vec3<f32>(0.1f, 0.1f, 0.1f)), vec3<f32>(0.05f, 0.09f, 0.12f), vec3((0.35f + (0.3f * _e596)))), vec3(((max(-(_e588), 0f) * _e647) * _e632)));
continue;
} else {
break;
}
continuing {
let _e864 = local;
phi_6571_ = _e864;
phi_6565_ = (_e593 + 1i);
}
}
let _e868 = local_1;
phi_6570_ = _e868;
}
let _e654 = phi_6570_;
let _e658 = (*p_3)[0u];
let _e662 = vec2<f32>(((_e658 - 1.4f) + (2.8f * fract(((_e536 * 0.016129032f) + 0.1f)))), _e491);
w = _e662;
let _e664 = w[0u];
if ((abs(_e664) > 0.12f) || (_e491 > 0.25f)) {
return _e654;
}
param_30 = (_e662 * 70f);
let _e670 = noise_f((&param_30));
param_31 = (_e662 * 26f);
let _e673 = noise_f((&param_31));
let _e692 = w[0u];
let _e694 = w[1u];
param_32 = 0.02f;
param_33 = 0.06f;
let _e701 = w[1u];
param_34 = _e701;
let _e702 = bcDn_f((&param_32), (&param_33), (&param_34));
let _e705 = w[1u];
let _e711 = w[0u];
let _e714 = w[1u];
let _e716 = vec2<f32>(abs((_e711 - 0.005f)), (_e714 - 0.075f));
let _e724 = min(min(((min(min((length(((_e662 - vec2<f32>(0f, 0.165f)) * vec2<f32>(1f, 0.8f))) - 0.042f), (length(((_e662 - vec2<f32>(-0.035f, 0.12f)) * vec2<f32>(0.8f, 1.2f))) - 0.034f)), (length(((_e662 - vec2<f32>(0.045f, 0.115f)) * vec2<f32>(0.8f, 1.2f))) - 0.036f)) + ((0.016f * _e670) + (0.02f * _e673))) - 0.012f), max(((abs((_e692 + (0.004f * sin((_e694 * 60f))))) - 0.005f) - (0.004f * _e702)), (abs((_e705 - 0.08f)) - 0.07f))), (length((_e716 - (vec2<f32>(0.04f, 0.042f) * clamp((dot(_e716, vec2<f32>(0.04f, 0.042f)) * 297.26517f), 0f, 1f)))) - 0.0025f));
phi_6566_ = _e724;
if (_e588 > 0f) {
let _e726 = w[0u];
let _e729 = w[1u];
let _e733 = w[1u];
let _e739 = w[0u];
let _e743 = w[1u];
let _e746 = w[1u];
let _e750 = w[0u];
let _e752 = w[0u];
let _e753 = w[1u];
let _e759 = w[1u];
let _e768 = w[1u];
let _e772 = w[0u];
let _e774 = w[0u];
let _e776 = w[1u];
let _e783 = w[1u];
phi_6566_ = mix(_e724, min(min(min(max(max(((abs(_e726) - 0.085f) - (0.5f * (_e729 - 0.05f))), (abs((_e733 - 0.027f)) - 0.026f)), -10f), max(max((abs((_e739 + 0.002f)) - 0.0025f), (_e743 - 0.235f)), (0.04f - _e746))), max(max((0.007f - _e750), ((_e752 - (0.072f * (1f - ((_e753 - 0.07f) * 6.25f)))) - (0.012f * sin((clamp(((_e759 - 0.07f) * 6.25f), 0f, 1f) * 3.1415927f))))), (0.068f - _e768))), max(max((_e772 + 0.009f), (-(_e774) - (0.055f * (1f - ((_e776 - 0.07f) * 7.142857f))))), (0.072f - _e783))), max(_e588, 0f));
}
let _e790 = phi_6566_;
phi_6567_ = _e790;
if _e589 {
let _e791 = w[1u];
let _e794 = clamp(((_e791 - 0.04f) * 5f), 0f, 1f);
let _e795 = w[0u];
let _e806 = w[1u];
let _e808 = w[1u];
let _e812 = w[0u];
let _e815 = w[1u];
phi_6567_ = mix(_e790, min(max((abs(_e795) - ((0.065f * (1f - _e794)) * (0.6f + (0.55f * (1f - fract((_e794 * 5f))))))), max((0.04f - _e806), (_e808 - 0.24f))), max((abs(_e812) - 0.006f), (abs((_e815 - 0.03f)) - 0.02f))), max(-(_e588), 0f));
}
let _e825 = phi_6567_;
let _e826 = w[0u];
let _e829 = w[1u];
let _e835 = w[0u];
let _e838 = w[1u];
let _e846 = bcPx;
param_35 = -(_e846);
let _e848 = bcPx;
param_36 = _e848;
param_37 = min(min(_e825, max((abs(_e826) - 0.055f), (abs((_e829 - 0.013f)) - 0.003f))), (length(vec2<f32>((abs(_e835) - 0.042f), (_e838 - 0.006f))) - 0.006f));
let _e849 = bcDn_f((&param_35), (&param_36), (&param_37));
let _e853 = given.uPhrase;
return mix(_e654, ((_e654 * 0.16f) + vec3<f32>(0.05f, 0.02f, 0.05f)), vec3((_e849 * ((0.82f + ((0.14f * max(_e588, 0f)) * (1f - _e853))) + (0.16f * _e853)))));
}
fn bcGel_f(k: ptr<function, i32>) -> vec3<f32> {
let _e456 = (*k);
let _e459 = given.uKind[_e456];
let _e464 = bcTint;
let _e467 = given.uOwn[4i];
return ((((_e459 * _e459) * 1.75f) + (_e459 * 0.04f)) * mix(vec3<f32>(1f, 1f, 1f), _e464, vec3((0.6f * abs(_e467)))));
}
fn bcLv_f(k_1: ptr<function, i32>) -> f32 {
var phi_6374_: f32;
var phi_6375_: f32;
var phi_6376_: f32;
var phi_6377_: f32;
let _e456 = (*k_1);
if (_e456 == 0i) {
let _e459 = given.uDrone;
phi_6377_ = _e459;
} else {
let _e460 = (*k_1);
if (_e460 == 1i) {
let _e463 = given.uPad;
phi_6376_ = _e463;
} else {
let _e464 = (*k_1);
if (_e464 == 2i) {
let _e467 = given.uTexture;
phi_6375_ = _e467;
} else {
let _e468 = (*k_1);
if (_e468 == 3i) {
let _e471 = given.uPhrase;
phi_6374_ = _e471;
} else {
let _e473 = given.uHits;
phi_6374_ = _e473;
}
let _e475 = phi_6374_;
phi_6375_ = _e475;
}
let _e477 = phi_6375_;
phi_6376_ = _e477;
}
let _e479 = phi_6376_;
phi_6377_ = _e479;
}
let _e481 = phi_6377_;
return _e481;
}
fn bcHang_f(t: ptr<function, f32>) -> f32 {
let _e456 = bcL0_;
let _e457 = bcL1_;
let _e458 = (*t);
let _e460 = bcSag;
let _e462 = (*t);
let _e464 = (*t);
return (mix(_e456, _e457, _e458) - (((_e460 * 4f) * _e462) * (1f - _e464)));
}
fn bcPuff_f(e: ptr<function, vec3<f32>>, q_2: ptr<function, vec2<f32>>, fr: ptr<function, f32>) -> f32 {
var param_38: f32;
var param_39: f32;
var param_40: f32;
let _e462 = (*q_2)[1u];
let _e464 = (*e)[0u];
let _e467 = bcWide;
let _e468 = (max((_e462 - _e464), 0f) / _e467);
let _e470 = (*e)[1u];
let _e471 = (*e)[1u];
let _e472 = (_e470 * _e471);
let _e473 = (1f - _e472);
let _e480 = (*e)[2u];
let _e483 = (*e)[1u];
let _e489 = ((3.1f * log((1f + (1.1f * _e468)))) + ((0.14f * sin((((5f * _e468) + (_e480 * 2f)) + (2f * _e483)))) * _e473));
(*fr) = fract(_e489);
let _e491 = (*fr);
let _e495 = (*e)[1u];
let _e496 = (*e)[1u];
let _e497 = (_e495 * _e496);
let _e500 = (*e)[2u];
let _e505 = (*e)[1u];
let _e508 = (*e)[2u];
param_38 = 0.8f;
param_39 = 1f;
param_40 = _e497;
let _e514 = bcDn_f((&param_38), (&param_39), (&param_40));
let _e519 = (*e)[2u];
let _e525 = bcWide;
return (_e525 * ((((0.36f * sqrt((1.02f - _e472))) * (0.45f + (0.55f * sin((3.1415927f * pow(_e491, 0.72f)))))) + (0.022f * (((sin(((_e489 * 25.132742f) + (2f * _e500))) + (0.6f * sin((((44f * _e489) + (1.9f * _e505)) + _e508)))) * _e497) * _e514))) + (0.03f * (sin((6.2831855f * (((_e489 * 2f) + (0.6f * _e473)) + (0.37f * _e519)))) * _e473))));
}
fn bcSilk_f(i: ptr<function, i32>, q_3: ptr<function, vec2<f32>>, e_1: ptr<function, vec3<f32>>, px: ptr<function, f32>) -> vec3<f32> {
var param_41: vec3<f32>;
var param_42: vec2<f32>;
var param_43: f32;
var param_44: f32;
var param_45: vec3<f32>;
var param_46: vec2<f32>;
var param_47: f32;
var param_48: vec3<f32>;
var param_49: vec2<f32>;
var param_50: f32;
var n_1: vec3<f32>;
var param_51: i32;
var param_52: i32;
var param_53: f32;
var param_54: f32;
var param_55: f32;
let _e476 = (*e_1);
param_41 = _e476;
let _e477 = (*q_3);
param_42 = _e477;
let _e478 = bcPuff_f((&param_41), (&param_42), (&param_43));
let _e479 = param_43;
let _e480 = (*px);
let _e481 = (0.006f + _e480);
let _e482 = (*i);
let _e483 = f32(_e482);
let _e485 = (*e_1)[1u];
let _e488 = bcWide;
param_44 = ((0.5f + (0.5f * _e485)) + (_e481 / _e488));
let _e491 = bcHang_f((&param_44));
let _e492 = (*e_1)[1u];
let _e494 = bcWide;
let _e499 = (*e_1)[2u];
param_45 = vec3<f32>(_e491, min((_e492 + ((2f * _e481) / _e494)), 1f), _e499);
let _e501 = (*q_3);
param_46 = _e501;
let _e502 = bcPuff_f((&param_45), (&param_46), (&param_47));
let _e503 = (*q_3);
let _e506 = (*e_1);
param_48 = _e506;
param_49 = (_e503 + vec2<f32>(0f, _e481));
let _e507 = bcPuff_f((&param_48), (&param_49), (&param_50));
let _e517 = normalize(vec3<f32>(-(clamp(((_e502 - _e478) / _e481), -3f, 3f)), -(clamp(((_e507 - _e478) / _e481), -2f, 1.7f)), 1f));
n_1 = _e517;
let _e519 = (*q_3)[1u];
let _e521 = (*e_1)[0u];
let _e522 = (_e519 - _e521);
let _e523 = (*e_1)[1u];
let _e524 = (*e_1)[1u];
let _e526 = (1f - (_e523 * _e524));
let _e527 = (*i);
param_51 = _e527;
let _e528 = bcLv_f((&param_51));
let _e529 = bcDye;
let _e530 = bcDye;
let _e534 = given.uOwn[5i];
let _e536 = (*e_1)[1u];
let _e543 = mix(_e529, (_e530 * vec3<f32>(0.8f, 0.3f, 0.2f)), vec3((max(_e534, 0f) * smoothstep(-0.3f, 0.3f, cos((_e536 * 6.2831855f))))));
let _e544 = (*i);
let _e546 = table_0[_e544];
let _e547 = (*e_1)[2u];
let _e555 = bcTint;
let _e558 = given.uOwn[4i];
let _e565 = (*i);
param_52 = _e565;
let _e566 = bcGel_f((&param_52));
let _e572 = mix((mix(vec3<f32>(1.05f, 0.58f, 0.4f), vec3<f32>(0.34f, 0.54f, 1f), vec3(smoothstep(0.3f, 0.7f, (_e546 + (0.22f * sin((_e547 * 1.3f))))))) * mix(vec3<f32>(1f, 1f, 1f), _e555, vec3(((abs(_e558) * 0.4f) + 0.1f)))), (_e566 * 1.6f), vec3((0.62f * clamp((_e528 * 1.5f), 0f, 1f))));
let _e576 = max(mix(vec3(dot(_e572, vec3<f32>(0.3f, 0.59f, 0.11f))), _e572, vec3<f32>(1.12f, 1.12f, 1.12f)), vec3<f32>(0f, 0f, 0f));
let _e580 = given.uCue;
let _e584 = given.uEnergy;
let _e591 = (((0.85f + (0.22f * _e483)) + (0.5f * _e580)) + (((0.3f + (0.9f * _e584)) * (0.6f + (0.15f * _e483))) * _e528));
let _e598 = ((0.2f + (0.8f * smoothstep(0f, 0.25f, _e479))) * (0.3f + (0.7f * smoothstep(0f, 0.45f, _e526))));
let _e600 = n_1[1u];
let _e605 = clamp(dot(_e517, vec3<f32>(0.47351372f, 0.5208651f, 0.7102706f)), 0f, 1f);
let _e608 = exp((_e522 * -4.2f));
let _e610 = given.uSpace;
let _e613 = bcWarm;
let _e624 = ((_e543 * _e576) * _e591);
let _e643 = bcSheen;
let _e649 = given.uTone;
let _e656 = (*e_1)[1u];
let _e661 = bcWide;
let _e667 = given.uKeys;
let _e671 = (*px);
param_53 = -(_e671);
let _e673 = (*px);
param_54 = _e673;
param_55 = (((abs((abs(_e656) - 1f)) * 0.5f) * _e661) - 0.004f);
let _e674 = bcDn_f((&param_53), (&param_54), (&param_55));
return mix(((((((_e543 * mix((vec3<f32>(0.15f, 0.06f, 0.11f) * (0.5f + _e610)), (_e613 * vec3<f32>(0.78f, 0.6f, 0.55f)), vec3((_e605 * _e605)))) * _e598) * (0.16f + (0.7f * _e608))) + (((_e624 * clamp((0.28f - (0.9f * _e600)), 0f, 1f)) * (0.05f + _e608)) * (0.2f + (0.8f * _e598)))) + (((_e624 * exp((_e522 * -8f))) * (0.25f + (0.75f * _e526))) * 0.8f)) + ((((((_e643 * 0.4f) + (_e576 * 0.6f)) * pow(clamp(dot(_e517, vec3<f32>(0.30421206f, -0.4056161f, 0.86193424f)), 0f, 1f), 30f)) * (0.15f + (0.5f * _e649))) * _e591) * _e608)), (vec3<f32>(0.7f, 0.42f, 0.14f) * ((0.25f + (0.8f * _e608)) + (1.5f * _e667))), vec3((_e674 * 0.8f)));
}
fn bcArch_f(i_1: ptr<function, i32>, x_1: ptr<function, f32>, more: ptr<function, f32>) -> f32 {
var phi_6563_: f32;
var phi_6564_: f32;
var phi_6561_: f32;
var phi_6562_: f32;
var phi_6559_: f32;
var phi_6560_: f32;
let _e460 = given.uOwn[6i];
if (_e460 > 0f) {
let _e463 = bcHow[0u];
let _e465 = bcHow[1u];
let _e467 = bcHow[2u];
let _e469 = bcHow[3u];
let _e470 = (*i_1);
if (_e470 == 4i) {
let _e472 = (*x_1);
phi_6564_ = abs(_e472);
} else {
let _e474 = (*i_1);
if ((_e474 - (i32(floor((f32(_e474) / f32(2i)))) * 2i)) == 0i) {
let _e483 = (*x_1);
phi_6563_ = -(_e483);
} else {
let _e485 = (*x_1);
phi_6563_ = _e485;
}
let _e487 = phi_6563_;
phi_6564_ = _e487;
}
let _e489 = phi_6564_;
let _e490 = (*more);
let _e495 = bcHow[0u];
let _e496 = (*i_1);
let _e500 = (*i_1);
let _e504 = (*x_1);
let _e506 = (*more);
return mix((_e463 - (_e465 * smoothstep(_e467, _e469, (_e489 + _e490)))), (_e495 - (1.3f * smoothstep((0.34f + (0.16f * f32(_e496))), (0.85f + (0.2f * f32(_e500))), (abs(_e504) + _e506)))), max(_e460, 0f));
}
if (_e460 < 0f) {
let _e515 = bcHow[0u];
let _e517 = bcHow[1u];
let _e519 = bcHow[2u];
let _e521 = bcHow[3u];
let _e522 = (*i_1);
if (_e522 == 4i) {
let _e524 = (*x_1);
phi_6562_ = abs(_e524);
} else {
let _e526 = (*i_1);
if ((_e526 - (i32(floor((f32(_e526) / f32(2i)))) * 2i)) == 0i) {
let _e535 = (*x_1);
phi_6561_ = -(_e535);
} else {
let _e537 = (*x_1);
phi_6561_ = _e537;
}
let _e539 = phi_6561_;
phi_6562_ = _e539;
}
let _e541 = phi_6562_;
let _e542 = (*more);
let _e547 = (*i_1);
let _e551 = (*i_1);
let _e555 = (*i_1);
let _e559 = (*x_1);
let _e562 = (*more);
return mix((_e515 - (_e517 * smoothstep(_e519, _e521, (_e541 + _e542)))), ((0.1f + (0.07f * f32(_e547))) + ((0.75f + (0.1f * f32(_e551))) * smoothstep(0.05f, (0.75f + (0.2f * f32(_e555))), max((abs((_e559 + 0.1f)) - _e562), 0f)))), max(-(_e460), 0f));
}
let _e572 = bcHow[0u];
let _e574 = bcHow[1u];
let _e576 = bcHow[2u];
let _e578 = bcHow[3u];
let _e579 = (*i_1);
if (_e579 == 4i) {
let _e581 = (*x_1);
phi_6560_ = abs(_e581);
} else {
let _e583 = (*i_1);
if ((_e583 - (i32(floor((f32(_e583) / f32(2i)))) * 2i)) == 0i) {
let _e592 = (*x_1);
phi_6559_ = -(_e592);
} else {
let _e594 = (*x_1);
phi_6559_ = _e594;
}
let _e596 = phi_6559_;
phi_6560_ = _e596;
}
let _e598 = phi_6560_;
let _e599 = (*more);
return (_e572 - (_e574 * smoothstep(_e576, _e578, (_e598 + _e599))));
}
fn bcLine_f(i_2: ptr<function, i32>, k_2: ptr<function, f32>) -> f32 {
var param_56: i32;
var param_57: f32;
var param_58: f32;
var param_59: i32;
let _e461 = (*i_2);
let _e462 = f32(_e461);
let _e463 = (*k_2);
let _e464 = bcWide;
let _e468 = (*i_2);
param_56 = _e468;
param_57 = ((_e463 * _e464) + (0.11f * _e462));
param_58 = 0f;
let _e469 = bcArch_f((&param_56), (&param_57), (&param_58));
let _e470 = (*k_2);
let _e473 = ((_e470 * 5f) + (_e462 * 3f));
let _e481 = given.uBands[i32((_e473 - (floor((_e473 / 16f)) * 16f)))];
let _e485 = given.uEnergy;
let _e489 = (*k_2);
let _e494 = given.uTime;
let _e499 = (*i_2);
param_59 = _e499;
let _e500 = bcLv_f((&param_59));
let _e503 = bcCue;
let _e507 = bcFloor;
return max(((_e469 + ((0.15f * (_e481 - 0.15f)) * (0.4f + _e485))) + (((0.06f * sin((((_e489 * 1.7f) + (_e462 * 2.3f)) + (0.05f * _e494)))) + (0.05f * _e500)) + (0.16f * _e503))), _e507);
}
fn bcEdge_f(i_3: ptr<function, i32>, x_2: ptr<function, f32>) -> vec3<f32> {
var param_60: i32;
var param_61: f32;
var param_62: i32;
var param_63: f32;
var param_64: vec2<f32>;
var param_65: f32;
let _e463 = (*x_2);
let _e464 = bcWide;
let _e466 = floor((_e463 / _e464));
let _e467 = (*x_2);
let _e468 = bcWide;
let _e470 = ((_e467 / _e468) - _e466);
let _e471 = (*i_3);
param_60 = _e471;
param_61 = _e466;
let _e472 = bcLine_f((&param_60), (&param_61));
bcL0_ = _e472;
let _e474 = (*i_3);
param_62 = _e474;
param_63 = (_e466 + 1f);
let _e475 = bcLine_f((&param_62), (&param_63));
bcL1_ = _e475;
let _e476 = bcWide;
let _e477 = (*i_3);
param_64 = vec2<f32>(_e466, f32(_e477));
let _e480 = hash21_f((&param_64));
bcSag = (_e476 * (0.26f + (0.12f * _e480)));
param_65 = _e470;
let _e484 = bcHang_f((&param_65));
return vec3<f32>(_e484, ((2f * _e470) - 1f), _e466);
}
fn bcBy_ff(low_1: ptr<function, f32>, mid_1: ptr<function, f32>, high_1: ptr<function, f32>, q_4: ptr<function, f32>) -> f32 {
var phi_6373_: f32;
let _e459 = (*q_4);
if (_e459 < 0f) {
let _e461 = (*mid_1);
let _e462 = (*low_1);
let _e463 = (*q_4);
phi_6373_ = mix(_e461, _e462, -(_e463));
} else {
let _e466 = (*mid_1);
let _e467 = (*high_1);
let _e468 = (*q_4);
phi_6373_ = mix(_e466, _e467, _e468);
}
let _e471 = phi_6373_;
return _e471;
}
fn bcSwags_f(p_4: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_66: f32;
var param_67: f32;
var param_68: f32;
var param_69: f32;
var param_70: f32;
var param_71: f32;
var param_72: f32;
var param_73: f32;
var at: vec2<f32>;
var param_74: f32;
var param_75: f32;
var param_76: f32;
var param_77: vec2<f32>;
var param_78: f32;
var param_79: vec2<f32>;
var param_80: f32;
var param_81: f32;
var param_82: f32;
var param_83: vec2<f32>;
var param_84: vec2<f32>;
var q_5: vec2<f32>;
var param_85: f32;
var param_86: f32;
var param_87: f32;
var param_88: f32;
var param_89: f32;
var param_90: f32;
var param_91: f32;
var param_92: f32;
var param_93: i32;
var param_94: f32;
var param_95: f32;
var e_2: vec3<f32>;
var param_96: i32;
var param_97: f32;
var param_98: i32;
var param_99: vec2<f32>;
var param_100: vec3<f32>;
var param_101: f32;
var param_102: vec2<f32>;
var param_103: f32;
var phi_6572_: f32;
var phi_6574_: f32;
var phi_6573_: vec3<f32>;
var phi_6606_: f32;
var phi_6598_: vec3<f32>;
var phi_6605_: f32;
var phi_6597_: vec3<f32>;
var phi_6585_: vec3<f32>;
var phi_6579_: f32;
var phi_6575_: i32;
var phi_6591_: vec3<f32>;
var phi_6590_: f32;
var phi_6613_: vec3<f32>;
var phi_6612_: f32;
var phi_6593_: vec3<f32>;
var phi_6592_: f32;
var phi_6601_: vec3<f32>;
var phi_6609_: vec3<f32>;
param_66 = 1.35f;
param_67 = 1f;
param_68 = 0.72f;
let _e501 = given.uOwn[3i];
param_69 = _e501;
let _e502 = bcBy_ff((&param_66), (&param_67), (&param_68), (&param_69));
bcFloor = (0.17f - (0.16f * _e502));
bcEye = vec2<f32>(0.22f, -0.3f);
param_70 = 0.6f;
param_71 = 0.34f;
param_72 = 0.2f;
let _e507 = given.uOwn[1i];
param_73 = _e507;
let _e508 = bcBy_ff((&param_70), (&param_71), (&param_72), (&param_73));
bcWide = _e508;
let _e510 = bcEye[1u];
let _e511 = (_e510 - 0.05f);
let _e513 = (*p_4)[1u];
if (_e513 < _e511) {
let _e515 = bcEye[1u];
let _e516 = (*p_4)[1u];
phi_6572_ = (0.16f / (_e515 - _e516));
} else {
phi_6572_ = 3.2f;
}
let _e520 = phi_6572_;
let _e521 = (*p_4)[1u];
let _e522 = (_e521 < _e511);
let _e523 = (*p_4);
at = _e523;
phi_6605_ = 1f;
phi_6597_ = vec3<f32>(0f, 0f, 0f);
if _e522 {
let _e525 = (*p_4)[0u];
let _e527 = bcEye[0u];
let _e529 = ((_e525 - _e527) * _e520);
let _e530 = (_e529 * 5f);
let _e531 = floor(_e530);
let _e535 = bcPx;
let _e538 = (*p_4)[0u];
let _e539 = bcEye[0u];
let _e545 = (((_e535 * _e520) * 5f) * (1f + ((abs((_e538 - _e539)) * _e520) * 6.25f)));
let _e548 = given.uOwn[7i];
let _e549 = max(_e548, 0f);
param_74 = 0.06f;
param_75 = 0.4f;
param_76 = _e545;
let _e554 = bcDn_f((&param_74), (&param_75), (&param_76));
param_77 = vec2<f32>((_e529 * 45f), ((_e520 * 3f) + (_e531 * 5f)));
let _e561 = noise_f((&param_77));
let _e565 = (1f - (0.7f * (((1f - _e549) * smoothstep((0.48f - _e545), 0.5f, abs((fract(_e530) - 0.5f)))) * _e554)));
let _e566 = ((0.28f + (0.14f * _e561)) * _e565);
param_78 = _e531;
let _e567 = hash11_f((&param_78));
let _e573 = ((vec3<f32>(0.16f, 0.085f, 0.05f) * ((0.6f + (0.5f * _e567)) + (0.3f * _e561))) * _e565);
let _e577 = at[0u];
at[0u] = (_e577 + (0.006f * (_e561 - 0.5f)));
phi_6574_ = _e566;
phi_6573_ = _e573;
if (_e548 > 0f) {
let _e584 = (*p_4)[0u];
let _e585 = bcEye[0u];
let _e591 = given.uTime;
param_79 = vec2<f32>((((_e584 - _e585) * _e520) * 6f), ((24f * _e520) - (0.3f * _e591)));
let _e595 = noise_f((&param_79));
let _e598 = (*p_4)[0u];
let _e599 = bcEye[0u];
param_80 = 0.5f;
param_81 = 2f;
param_82 = _e520;
let _e608 = bcDn_f((&param_80), (&param_81), (&param_82));
let _e616 = at;
at = (_e616 + (((vec2<f32>(0.02f, 0.05f) * ((_e595 - 0.5f) + ((0.4f * sin((((_e520 * 60f) + (((_e598 - _e599) * _e520) * 4f)) + (0.7f * _e591)))) * _e608))) * _e549) * min(1f, (0.3f / _e520))));
phi_6574_ = mix(_e566, 0.8f, _e549);
phi_6573_ = (_e573 * (1f - (0.7f * _e549)));
}
let _e619 = phi_6574_;
let _e621 = phi_6573_;
phi_6606_ = _e619;
phi_6598_ = _e621;
if (_e548 < 0f) {
let _e623 = (*p_4)[0u];
let _e624 = bcEye[0u];
param_83 = vec2<f32>((((_e623 - _e624) * _e520) * 1.6f), (_e520 * 2.4f));
let _e630 = noise_f((&param_83));
let _e632 = (*p_4)[0u];
let _e633 = bcEye[0u];
param_84 = vec2<f32>((((_e632 - _e633) * _e520) * 5f), (_e520 * 9f));
let _e639 = noise_f((&param_84));
let _e641 = ((_e630 * 0.7f) + (0.3f * _e639));
let _e647 = bcTint;
let _e651 = max(-(_e548), 0f);
phi_6606_ = (_e619 * (1f - (0.85f * _e651)));
phi_6598_ = mix(_e621, ((mix(vec3<f32>(0.5f, 0.6f, 0.78f), vec3<f32>(1f, 0.94f, 0.86f), vec3(_e641)) * (0.75f + (0.55f * _e641))) * mix(vec3<f32>(1f, 1f, 1f), _e647, vec3<f32>(0.5f, 0.5f, 0.5f))), vec3(clamp(((_e651 * 1.5f) - (0.3f * _e641)), 0f, 1f)));
}
let _e662 = phi_6606_;
let _e664 = phi_6598_;
phi_6605_ = _e662;
phi_6597_ = _e664;
}
let _e666 = phi_6605_;
let _e668 = phi_6597_;
phi_6585_ = vec3<f32>(0f, 0f, 0f);
phi_6579_ = 1f;
phi_6575_ = 0i;
loop {
let _e670 = phi_6585_;
let _e672 = phi_6579_;
let _e674 = phi_6575_;
phi_6593_ = _e670;
phi_6592_ = _e672;
if (_e674 < 5i) {
let _e677 = table_1[_e674];
if (_e522 && (_e677 < _e520)) {
phi_6613_ = _e670;
phi_6612_ = _e672;
continue;
}
let _e680 = (_e677 * _e502);
let _e681 = at;
let _e682 = bcEye;
q_5 = ((_e681 - _e682) * _e680);
if _e522 {
let _e687 = q_5[1u];
q_5[1u] = ((_e502 * -0.32f) - _e687);
}
let _e689 = f32(_e674);
let _e690 = (0.11f * _e689);
let _e692 = given.uTime;
let _e699 = q_5[0u];
q_5[0u] = (_e699 - (_e690 + (0.02f * sin(((0.05f * _e692) + _e689)))));
let _e702 = table_2[_e674];
param_85 = 1.25f;
param_86 = 1f;
param_87 = 0.35f;
let _e705 = given.uOwn[2i];
param_88 = _e705;
let _e706 = bcBy_ff((&param_85), (&param_86), (&param_87), (&param_88));
param_89 = -0.22f;
param_90 = 0f;
param_91 = 0.16f;
param_92 = _e705;
let _e709 = bcBy_ff((&param_89), (&param_90), (&param_91), (&param_92));
bcHow = ((_e702 * vec4<f32>(1f, _e706, 1f, 1f)) + vec4<f32>(_e709, 0f, 0f, 0f));
let _e713 = q_5[1u];
let _e714 = q_5[0u];
param_93 = _e674;
param_94 = (_e714 + _e690);
let _e716 = bcWide;
param_95 = _e716;
let _e717 = bcArch_f((&param_93), (&param_94), (&param_95));
let _e719 = bcWide;
if (_e713 < ((_e717 - 0.1f) - (0.4f * _e719))) {
phi_6613_ = _e670;
phi_6612_ = _e672;
continue;
}
param_96 = _e674;
let _e723 = q_5[0u];
param_97 = _e723;
let _e724 = bcEdge_f((&param_96), (&param_97));
e_2 = _e724;
let _e725 = bcPx;
let _e728 = ((_e725 * _e680) * select(1f, 5f, _e522));
let _e730 = q_5[1u];
let _e732 = e_2[0u];
let _e737 = given.uOwn[5i];
let _e741 = bcWide;
let _e743 = q_5[1u];
let _e744 = e_2[0u];
let _e749 = (smoothstep(-(_e728), _e728, (_e730 - _e732)) * (1f - ((0.7f * max(-(_e737), 0f)) * smoothstep(0f, (0.3f * _e741), (_e743 - _e744)))));
phi_6591_ = _e670;
phi_6590_ = _e672;
if (_e749 > 0f) {
let _e752 = bcPx;
param_98 = _e674;
let _e754 = q_5;
param_99 = _e754;
param_100 = _e724;
param_101 = (_e752 * _e680);
let _e755 = bcSilk_f((&param_98), (&param_99), (&param_100), (&param_101));
phi_6591_ = (_e670 + (_e755 * (_e672 * _e749)));
phi_6590_ = (_e672 * (1f - _e749));
}
let _e761 = phi_6591_;
let _e763 = phi_6590_;
if (_e763 < 0.1f) {
phi_6593_ = (_e761 / vec3((1f - _e763)));
phi_6592_ = 0f;
break;
}
phi_6613_ = _e761;
phi_6612_ = _e763;
continue;
} else {
break;
}
continuing {
let _e769 = phi_6613_;
let _e771 = phi_6612_;
phi_6585_ = _e769;
phi_6579_ = _e771;
phi_6575_ = (_e674 + 1i);
}
}
let _e774 = phi_6593_;
let _e776 = phi_6592_;
phi_6601_ = _e774;
if (_e776 > 0f) {
let _e779 = at[0u];
let _e781 = at[1u];
param_102 = vec2<f32>(_e779, (abs((_e781 - _e511)) + _e511));
param_103 = _e511;
let _e786 = bcSky_f((&param_102), (&param_103));
phi_6601_ = (_e774 + (_e786 * _e776));
}
let _e790 = phi_6601_;
phi_6609_ = _e790;
if _e522 {
let _e792 = (*p_4)[0u];
let _e794 = abs((_e792 - 0.2f));
phi_6609_ = ((_e668 * (0.6f + (0.8f * exp((_e794 * -1.5f))))) + (_e790 * _e666));
}
let _e804 = phi_6609_;
let _e805 = (*p_4);
return (_e804 * (1f - (0.3f * smoothstep(0.5f, 1.1f, length((_e805 * vec2<f32>(0.8f, 1f)))))));
}
fn screenOf_f(light: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e456 = (*light);
(*light) = max(_e456, vec3<f32>(0f, 0f, 0f));
let _e458 = (*light);
let _e459 = (*light);
let _e463 = (*light);
(*light) = ((_e458 * (vec3<f32>(1f, 1f, 1f) + (_e459 * 0.18f))) / (vec3<f32>(1f, 1f, 1f) + _e463));
let _e466 = (*light);
return pow(_e466, vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn hash22_f(p_5: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_104: vec2<f32>;
var param_105: vec2<f32>;
let _e458 = (*p_5);
param_104 = _e458;
let _e459 = hash21_f((&param_104));
let _e460 = (*p_5);
param_105 = ((_e460 + vec2(_e459)) + vec2<f32>(17.3f, 17.3f));
let _e464 = hash21_f((&param_105));
return vec2<f32>(_e459, _e464);
}
fn bcBump_f(x_3: ptr<function, f32>) -> f32 {
let _e456 = (*x_3);
let _e458 = (*x_3);
return exp((-(_e456) * _e458));
}
fn band_f(x_4: ptr<function, f32>) -> f32 {
let _e456 = (*x_4);
let _e458 = (clamp(_e456, 0f, 1f) * 15f);
let _e460 = i32(floor(_e458));
let _e463 = given.uBands[_e460];
let _e468 = given.uBands[min((_e460 + 1i), 15i)];
return mix(_e463, _e468, fract(_e458));
}
fn bcBullion_f(s: ptr<function, f32>, up: ptr<function, f32>, len: ptr<function, f32>, foot: ptr<function, f32>, leak: ptr<function, vec3<f32>>, gap: ptr<function, f32>) -> vec3<f32> {
var param_106: f32;
var param_107: f32;
var param_108: f32;
var param_109: f32;
var param_110: f32;
var param_111: f32;
var param_112: f32;
var param_113: f32;
let _e469 = (*s);
let _e470 = (_e469 * 34f);
let _e473 = (fract(_e470) - 0.5f);
let _e474 = (*foot);
param_106 = 0.12f;
param_107 = 0.35f;
param_108 = (_e474 * 34f);
let _e476 = bcDn_f((&param_106), (&param_107), (&param_108));
let _e477 = (*up);
let _e484 = (0.5f + (0.5f * sin((((_e477 * 60f) + (_e473 * 5f)) * 2f))));
let _e489 = sqrt(max((1f - ((4f * _e473) * _e473)), 0f));
(*gap) = (smoothstep(0.42f, 0.5f, abs(_e473)) * _e476);
param_109 = (floor(_e470) + 5f);
let _e500 = hash11_f((&param_109));
param_110 = _e500;
let _e502 = band_f((&param_110));
let _e505 = given.uTime;
let _e516 = (*leak);
param_111 = 0f;
let _e517 = (*len);
param_112 = _e517;
let _e518 = (*up);
param_113 = _e518;
let _e519 = bcDn_f((&param_111), (&param_112), (&param_113));
let _e529 = given.uEnergy;
let _e533 = given.uKeys;
let _e540 = (*leak);
return (((vec3<f32>(1f, 0.56f, 0.14f) * mix(0.55f, ((0.25f + (0.75f * _e489)) * (0.6f + (0.5f * _e484))), _e476)) * (vec3<f32>(0.1f, 0.1f, 0.1f) + (_e516 * (0.55f + (0.6f * _e519))))) + ((((vec3<f32>(1f, 0.8f, 0.45f) * pow(_e489, 6f)) * _e484) * (((((0.5f + _e476) * _e502) * smoothstep(0.3f, 1f, ((sin(((_e505 * (0.5f + _e500)) + (_e500 * 40f))) * 0.5f) + 0.5f))) * (0.4f + _e529)) + ((1.1f * _e533) * (0.4f + (0.6f * _e500))))) * (vec3<f32>(0.4f, 0.4f, 0.4f) + _e540)));
}
fn bcPlace_f(k_3: ptr<function, i32>) -> f32 {
let _e457 = (*k_3);
let _e459 = table_3[_e457];
return _e459;
}
fn bcSweep_f(y: ptr<function, f32>) -> f32 {
let _e456 = (*y);
let _e458 = (1f - smoothstep(0.75f, 3.3f, _e456));
let _e461 = given.uOwn[6i];
let _e466 = (*y);
return ((((1.45f * max(_e461, 0f)) * _e458) * _e458) * (1f - (0.12f * (1f - smoothstep(0f, 0.75f, _e466)))));
}
fn bcSlit_f(s_1: ptr<function, f32>, y_1: ptr<function, f32>) -> f32 {
var param_114: f32;
var phi_6378_: f32;
let _e458 = (*y_1);
let _e464 = given.uPad;
let _e467 = (*y_1);
let _e471 = (*y_1);
let _e475 = given.uTime;
let _e481 = (((0.018f + (0.13f * _e464)) * exp((-0.3f * _e467))) * (1f + (0.25f * sin((((1.9f * _e471) + 0.6f) + (0.15f * _e475))))));
let _e484 = given.uOwn[6i];
phi_6378_ = _e481;
if (_e484 > 0f) {
let _e486 = (*y_1);
param_114 = _e486;
let _e487 = bcSweep_f((&param_114));
phi_6378_ = (_e481 + _e487);
}
let _e490 = phi_6378_;
let _e491 = (*s_1);
return (abs((_e491 - (-2.55f + (0.05f * sin((0.8f * _e458)))))) - _e490);
}
fn bcWheels_f(s_2: ptr<function, f32>, soft: ptr<function, f32>) -> f32 {
var param_115: f32;
var param_116: f32;
var param_117: f32;
var param_118: f32;
var param_119: f32;
var param_120: f32;
var param_121: f32;
var param_122: f32;
var param_123: f32;
let _e467 = given.uTime;
let _e469 = fract((_e467 * 0.03846154f));
let _e472 = (*s_2);
let _e473 = (_e472 - (1.8f - (9.5f * _e469)));
let _e485 = (*soft);
param_115 = -(_e485);
let _e487 = (*soft);
param_116 = _e487;
param_117 = (min(min(abs((_e473 + 0.62f)), abs((_e473 - 0.55f))), abs((_e473 - 0.36f))) - 0.06f);
let _e488 = bcDn_f((&param_115), (&param_116), (&param_117));
let _e491 = given.uPhrase;
let _e494 = (*soft);
let _e497 = (*soft);
param_118 = (-0.05f - _e494);
param_119 = (_e497 + 0.05f);
param_120 = (abs(_e473) - 0.75f);
let _e499 = bcDn_f((&param_118), (&param_119), (&param_120));
param_121 = 0.9f;
param_122 = 1f;
param_123 = _e469;
let _e504 = bcDn_f((&param_121), (&param_122), (&param_123));
return (1f - (((max((0.94f * _e488), ((0.35f + (0.45f * _e491)) * _e499)) * smoothstep(0f, 0.08f, _e469)) * _e504) * (0.6f + (0.4f * _e491))));
}
fn bcBehind_f(s_3: ptr<function, f32>) -> vec3<f32> {
var param_124: i32;
var param_125: i32;
var param_126: i32;
var param_127: f32;
var phi_6380_: vec3<f32>;
var phi_6379_: i32;
var local_2: vec3<f32>;
var local_3: vec3<f32>;
let _e460 = bcTint;
let _e462 = given.uLevel;
let _e465 = (*s_3);
let _e468 = given.uTime;
phi_6380_ = (_e460 * ((0.42f + (0.15f * _e462)) + (0.12f * sin(((1.1f * _e465) + (0.1f * _e468))))));
phi_6379_ = 0i;
loop {
let _e476 = phi_6380_;
let _e478 = phi_6379_;
local_2 = _e476;
if (_e478 < 5i) {
let _e480 = (*s_3);
param_124 = _e478;
let _e481 = bcPlace_f((&param_124));
param_125 = _e478;
let _e486 = bcGel_f((&param_125));
param_126 = _e478;
let _e487 = bcLv_f((&param_126));
param_127 = ((_e480 - _e481) / select(0.62f, 1.1f, (_e478 == 0i)));
let _e489 = bcBump_f((&param_127));
let _e492 = given.uEnergy;
local_3 = (_e476 + (((_e486 * _e487) * _e489) * (0.8f + (1.4f * _e492))));
continue;
} else {
break;
}
continuing {
let _e507 = local_3;
phi_6380_ = _e507;
phi_6379_ = (_e478 + 1i);
}
}
let _e499 = given.uCue;
let _e503 = local_2;
return (_e503 * (1f + (0.5f * _e499)));
}
fn bcAt_f(s_4: ptr<function, f32>, y_2: ptr<function, f32>) -> f32 {
var param_128: f32;
let _e460 = given.uOwn[6i];
if (_e460 > 0f) {
let _e462 = (*y_2);
param_128 = _e462;
let _e463 = bcSweep_f((&param_128));
let _e464 = (*s_4);
let _e465 = (_e464 + 2.55f);
let _e470 = max((abs(_e465) - _e463), 0f);
let _e475 = (*s_4);
(*s_4) = (_e475 - ((sign(_e465) * _e463) * exp((_e470 * -1.1f))));
}
let _e477 = bcPleat;
let _e478 = (*s_4);
let _e480 = bcPleat;
let _e482 = (*s_4);
let _e488 = bcPleat;
let _e490 = (*s_4);
let _e496 = (*y_2);
let _e498 = (*s_4);
return ((((_e477 * _e478) + (0.42f * sin((((0.83f * _e480) * _e482) + 0.6f)))) + (0.23f * sin((((1.71f * _e488) * _e490) + 2f)))) + (0.05f * sin(((0.9f * _e496) + (1.3f * _e498)))));
}
fn bcHem_f(s_5: ptr<function, f32>) -> f32 {
var param_129: f32;
var param_130: f32;
let _e458 = (*s_5);
param_129 = _e458;
param_130 = 0f;
let _e459 = bcAt_f((&param_129), (&param_130));
let _e461 = cos((6.2831855f * _e459));
let _e462 = bcLift;
let _e463 = bcLift;
let _e466 = (*s_5);
let _e474 = bcCue;
return ((_e462 + (min(_e463, 0.1f) * ((0.42f * _e461) + (0.3f * sin(((2.3f * _e466) + 1f)))))) + ((0.36f * _e474) * (0.9f + (0.1f * _e461))));
}
fn bcDeep_f(s_6: ptr<function, f32>, y_3: ptr<function, f32>) -> f32 {
var param_131: f32;
var param_132: f32;
var param_133: f32;
let _e460 = (*s_6);
let _e461 = bcBlow;
param_131 = ((_e460 - _e461) * 0.8f);
let _e464 = bcBump_f((&param_131));
let _e465 = bcBlown;
let _e466 = (_e464 * _e465);
let _e467 = (*s_6);
param_132 = _e467;
let _e468 = (*y_3);
param_133 = _e468;
let _e469 = bcAt_f((&param_132), (&param_133));
let _e471 = (*y_3);
let _e474 = given.uTime;
let _e479 = (_e469 + ((0.07f * _e466) * sin(((1.3f * _e471) + (_e474 * 0.5f)))));
let _e480 = (6.2831855f * _e479);
let _e486 = (0.5f - (0.5f * cos((_e480 + (0.45f * sin(_e480))))));
let _e492 = bcPleat;
let _e501 = bcTall;
let _e508 = (*y_3);
let _e517 = (*y_3);
let _e524 = (*y_3);
let _e533 = (*s_6);
let _e536 = (*y_3);
let _e540 = given.uOwn[6i];
let _e545 = vec2<f32>(((_e533 + 0.85f) * 3.6f), ((_e536 - 0.75f) - (1.8f * max(-(_e540), 0f))));
let _e546 = bcHit;
let _e548 = dot(_e545, _e545);
return (((((((0.2565f / _e492) * (0.78f + (0.22f * sin(((_e479 * 3.8327432f) + 1f))))) * _e486) * (1.35f - (0.35f * _e486))) + (((0.13f * _e501) * (sin((((_e479 * 12.566371f) + (1.5f * sin((_e479 * 2.3247786f)))) + (0.4f * _e508))) + (0.2f * sin((((_e479 * 31.415928f) + (2f * sin((_e479 * 4.3982296f)))) - (0.5f * _e517)))))) * (0.45f + (0.55f * exp((-0.4f * _e524)))))) + (0.035f * _e466)) + ((_e546 * 0.17f) * exp((_e548 * -1.6f))));
}
fn bcVelvet_f(q_6: ptr<function, vec3<f32>>, rd: ptr<function, vec3<f32>>, foot_1: ptr<function, f32>, across: ptr<function, f32>) -> vec3<f32> {
var param_134: f32;
var param_135: f32;
var n_2: vec3<f32>;
var param_136: f32;
var param_137: f32;
var param_138: f32;
var param_139: f32;
var param_140: f32;
var param_141: f32;
var param_142: f32;
var param_143: vec2<f32>;
var param_144: vec2<f32>;
var param_145: vec2<f32>;
var param_146: f32;
var param_147: f32;
var param_148: f32;
var param_149: f32;
var param_150: f32;
var param_151: f32;
var param_152: f32;
var param_153: f32;
var param_154: f32;
var param_155: i32;
var param_156: f32;
var param_157: f32;
var param_158: f32;
var param_159: f32;
var param_160: i32;
var param_161: f32;
var param_162: f32;
var param_163: i32;
var param_164: i32;
var param_165: i32;
var param_166: i32;
var param_167: f32;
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
var param_180: vec3<f32>;
var param_181: f32;
var param_182: f32;
var param_183: f32;
var param_184: f32;
var param_185: f32;
var param_186: f32;
var phi_6395_: vec3<f32>;
var phi_6398_: vec3<f32>;
var phi_6396_: i32;
var local_4: vec3<f32>;
var phi_6399_: vec3<f32>;
var phi_6400_: vec3<f32>;
var local_5: vec3<f32>;
let _e514 = (*q_6)[0u];
let _e516 = (*q_6)[1u];
let _e517 = (*foot_1);
let _e518 = (0.012f + _e517);
param_134 = _e514;
param_135 = _e516;
let _e519 = bcDeep_f((&param_134), (&param_135));
param_136 = (_e514 + _e518);
param_137 = _e516;
let _e521 = bcDeep_f((&param_136), (&param_137));
param_138 = _e514;
param_139 = (_e516 + _e518);
let _e526 = bcDeep_f((&param_138), (&param_139));
let _e531 = normalize(vec3<f32>((-((_e521 - _e519)) / _e518), (-((_e526 - _e519)) / _e518), -1f));
n_2 = _e531;
param_140 = _e514;
let _e532 = bcHem_f((&param_140));
let _e533 = (_e516 - _e532);
let _e534 = bcTall;
let _e536 = smoothstep(-0.02f, (0.95f * _e534), _e519);
let _e539 = (0.02f + ((0.98f * _e536) * _e536));
let _e540 = (*rd);
let _e543 = clamp(dot(_e531, -(_e540)), 0f, 1f);
let _e547 = (pow((1f - _e543), 1.9f) * smoothstep(0f, 0.15f, _e543));
param_141 = _e514;
param_142 = _e516;
let _e548 = bcAt_f((&param_141), (&param_142));
param_143 = vec2<f32>((_e548 * 2.3f), (_e516 * 1.5f));
let _e552 = noise_f((&param_143));
param_144 = vec2<f32>(((_e548 * 7f) + 3f), (_e516 * 4f));
let _e558 = noise_f((&param_144));
param_145 = vec2<f32>((_e548 * 60f), (_e516 * 14f));
let _e564 = noise_f((&param_145));
param_146 = 0.004f;
param_147 = 0.02f;
let _e565 = (*foot_1);
param_148 = _e565;
let _e566 = bcDn_f((&param_146), (&param_147), (&param_148));
let _e573 = ((0.55f + (0.8f * smoothstep(0.15f, 0.85f, ((_e552 * 0.6f) + (_e558 * 0.4f))))) + (0.4f * (mix(0.5f, _e564, _e566) - 0.5f)));
let _e574 = bcDye;
let _e577 = given.uOwn[5i];
let _e579 = bcSheen;
let _e591 = mix(_e574, ((_e579 * vec3<f32>(0.9f, 0.75f, 0.42f)) + (_e574 * 0.2f)), vec3((max(_e577, 0f) * smoothstep(-0.12f, 0.12f, (sin(((_e548 * 12.566371f) + 0.8f)) - 0.15f)))));
let _e593 = clamp(dot(_e531, vec3<f32>(0.62230486f, 0.4148699f, -0.66379184f)), 0f, 1f);
let _e594 = (_e591 * _e539);
let _e598 = bcWarm;
let _e602 = bcSheen;
let _e605 = (0.2f + (0.8f * _e539));
let _e610 = n_2[0u];
let _e616 = ((((_e594 * (0.1f + (0.22f * _e593))) * mix(vec3<f32>(1f, 0.86f, 0.76f), _e598, vec3<f32>(0.5f, 0.5f, 0.5f))) * _e573) + (((((_e602 * _e547) * _e605) * 0.16f) * _e573) * (0.3f + (0.7f * clamp((0.5f + _e610), 0f, 1f)))));
let _e619 = given.uOwn[7i];
phi_6395_ = _e616;
if (_e619 < 0f) {
let _e624 = n_2[1u];
let _e634 = bcTint;
phi_6395_ = (_e616 + ((((_e594 * ((0.12f + (0.5f * _e593)) + (0.5f * clamp((0.4f - _e624), 0f, 1f)))) * _e573) * max(-(_e619), 0f)) * mix(vec3<f32>(0.75f, 0.85f, 1f), _e634, vec3<f32>(0.3f, 0.3f, 0.3f))));
}
let _e639 = phi_6395_;
let _e642 = given.uLoop;
let _e643 = (6.2831855f * _e642);
let _e659 = given.uOwn[2i];
let _e661 = max(max(-(_e619), 0f), max(_e659, 0f));
let _e666 = length((vec2<f32>((((_e514 + 1.35f) + (0.4f * sin(_e643))) - (0.5f * _e519)), ((_e516 - 2.05f) - (0.12f * cos(_e643)))) * vec2<f32>(0.8f, 1.3888888f)));
param_149 = (0.82f - (0.5f * _e661));
param_150 = (1.08f + (0.4f * _e661));
param_151 = _e666;
let _e667 = bcDn_f((&param_149), (&param_150), (&param_151));
param_152 = 0f;
param_153 = 1f;
param_154 = _e666;
let _e668 = bcDn_f((&param_152), (&param_153), (&param_154));
let _e673 = clamp(dot(_e531, vec3<f32>(-0.30406058f, 0.390935f, -0.8687445f)), 0f, 1f);
let _e678 = bcSheen;
let _e689 = bcWarm;
let _e692 = given.uLevel;
let _e696 = given.uMic;
param_155 = 0i;
let _e701 = bcGel_f((&param_155));
let _e705 = bcSheen;
let _e711 = given.uDrone;
let _e714 = given.uEnergy;
let _e720 = n_2[0u];
let _e731 = given.uOwn[6i];
let _e736 = vec2<f32>(((_e514 + 0.85f) * 2.6f), ((_e516 - 0.6f) - (2f * max(-(_e731), 0f))));
param_156 = _e514;
let _e737 = bcBehind_f((&param_156));
param_157 = _e514;
param_158 = 0.12f;
let _e738 = bcWheels_f((&param_157), (&param_158));
let _e740 = (_e737 * mix(_e738, 1f, 0.4f));
let _e741 = max(_e533, 0f);
param_159 = ((_e514 + 5.5f) * 0.16666667f);
let _e748 = band_f((&param_159));
let _e756 = bcSheen;
let _e766 = n_2[0u];
param_160 = 4i;
let _e774 = bcGel_f((&param_160));
let _e777 = bcSheen;
let _e782 = given.uHits;
let _e784 = dot(_e736, _e736);
param_161 = _e514;
param_162 = _e516;
let _e792 = bcSlit_f((&param_161), (&param_162));
let _e793 = max(_e792, 0f);
let _e794 = bcTint;
param_163 = 1i;
let _e795 = bcGel_f((&param_163));
let _e797 = given.uPad;
let _e802 = bcSheen;
let _e823 = n_2[0u];
let _e830 = (((((_e639 + (((((((_e591 * (0.25f + ((0.95f * _e673) * _e673))) + (((_e678 * 0.5f) * _e547) * sqrt(_e673))) * (0.15f + (0.85f * _e539))) * (_e667 * (0.75f + (0.25f * _e668)))) * _e573) * _e689) * ((1.5f + (0.6f * _e692)) + (0.6f * _e696)))) + ((((((mix(vec3<f32>(1f, 0.45f, 0.2f), (_e701 * 1.6f), vec3<f32>(0.45f, 0.45f, 0.45f)) * ((_e591 * 0.35f) + ((_e705 * 0.16f) * _e547))) * _e711) * (0.35f + (0.9f * _e714))) * smoothstep(0f, 0.35f, _e539)) * clamp((0.45f - _e720), 0f, 1f)) * _e573)) + (((((_e740 * ((_e591 * 2.2f) + (_e756 * (0.05f + (0.4f * _e547))))) * ((0.6f * exp((_e741 * -4f))) + ((0.08f + (0.5f * _e748)) * exp((_e741 * -1.3f))))) * (0.06f + (0.94f * _e539))) * (0.5f + (0.5f * clamp((0.5f - _e766), 0f, 1f)))) * _e573)) + ((((((_e774 + vec3<f32>(0.1f, 0.1f, 0.1f)) * ((_e591 * 2f) + (_e777 * _e547))) * _e782) * exp((_e784 * -1.3f))) * 1.5f) * _e539)) + ((((((((_e794 + ((_e795 * _e797) * 2f)) * ((_e591 * 1.6f) + (_e802 * 0.16f))) * ((1.6f * exp((_e793 * -16f))) + (0.5f * exp((_e793 * -2.2f))))) * (0.25f + (0.6f * _e797))) * exp((-0.25f * _e516))) * clamp((0.08f - (sign((_e514 + 2.55f)) * _e823)), 0f, 1f)) * _e539) * 1.6f));
let _e832 = max(-(_e577), 0f);
phi_6399_ = _e830;
if (_e832 > 0f) {
let _e834 = bcTint;
phi_6398_ = ((_e834 * 0.05f) * exp((-0.3f * _e516)));
phi_6396_ = 0i;
loop {
let _e840 = phi_6398_;
let _e842 = phi_6396_;
local_4 = _e840;
if (_e842 < 5i) {
param_164 = _e842;
let _e844 = bcPlace_f((&param_164));
let _e850 = (_e842 * 2i);
let _e862 = length(vec2<f32>(((_e514 - _e844) + (0.1f * (_e519 - 0.1f))), ((_e516 - 0.7f) - (0.5f * f32((_e850 - (i32(floor((f32(_e850) / f32(5i)))) * 5i)))))));
param_165 = _e842;
let _e863 = bcGel_f((&param_165));
param_166 = _e842;
let _e864 = bcLv_f((&param_166));
let _e868 = bcTint;
param_167 = 0.2f;
param_168 = 0.36f;
param_169 = _e862;
let _e871 = bcDn_f((&param_167), (&param_168), (&param_169));
local_5 = (_e840 + (((_e863 * (0.15f + (_e864 * 1.6f))) + (_e868 * 0.16f)) * ((_e871 * (0.6f + (0.6f * exp(((-(_e862) * _e862) * 30f))))) + (0.35f * exp((_e862 * -2.2f))))));
continue;
} else {
break;
}
continuing {
let _e973 = local_5;
phi_6398_ = _e973;
phi_6396_ = (_e842 + 1i);
}
}
let _e890 = local_4;
phi_6399_ = mix(_e830, ((_e830 * 0.45f) + ((_e890 * (0.35f + (0.65f * _e539))) * (0.6f + (0.5f * _e543)))), vec3(_e832));
}
let _e899 = phi_6399_;
let _e900 = (_e533 - 0.15f);
let _e901 = (*foot_1);
phi_6400_ = _e899;
if (_e900 < (0.07f + _e901)) {
let _e904 = (*foot_1);
param_170 = -(_e904);
let _e906 = (*foot_1);
param_171 = _e906;
param_172 = _e900;
let _e907 = bcDn_f((&param_170), (&param_171), (&param_172));
let _e908 = (*foot_1);
param_173 = -(_e908);
let _e911 = (*foot_1);
param_174 = _e911;
param_175 = (_e533 - 0.20500001f);
let _e912 = bcDn_f((&param_173), (&param_174), (&param_175));
let _e915 = bcTint;
let _e926 = (((mix(_e740, (_e915 * dot(_e740, vec3<f32>(0.5f, 0.5f, 0.5f))), vec3<f32>(0.65f, 0.65f, 0.65f)) * (0.45f + (0.55f * _e539))) + vec3<f32>(0.06f, 0.06f, 0.06f)) + vec3(((0.3f * _e593) * _e539)));
let _e928 = (_e514 + (0.6f * _e519));
param_176 = _e928;
param_177 = _e741;
param_178 = 0.15f;
let _e929 = (*across);
param_179 = _e929;
param_180 = _e926;
let _e930 = bcBullion_f((&param_176), (&param_177), (&param_178), (&param_179), (&param_180), (&param_181));
let _e931 = param_181;
let _e932 = (_e930 * _e605);
param_182 = 0.0015f;
param_183 = 0.005f;
let _e939 = (*foot_1);
param_184 = _e939;
let _e940 = bcDn_f((&param_182), (&param_183), (&param_184));
param_185 = ((_e533 - 0.19600001f) * 90f);
let _e945 = bcBump_f((&param_185));
param_186 = ((_e533 - 0.16000001f) * 90f);
let _e950 = bcBump_f((&param_186));
phi_6400_ = mix(mix(_e899, ((((vec3<f32>(1f, 0.55f, 0.15f) * (0.6f + (((0.4f * sin((_e928 * 150f))) * sin((_e900 * 170f))) * _e940))) * ((0.35f + (0.9f * _e945)) + (0.9f * _e950))) * ((_e926 * 0.25f) + vec3<f32>(0.03f, 0.03f, 0.03f))) * (0.1f + (0.9f * _e539))), vec3((_e912 * (1f - _e907)))), mix(_e932, (_e932 * 0.15f), vec3(_e931)), vec3(_e907));
}
let _e969 = phi_6400_;
return _e969;
}
fn bcFar_f(o: ptr<function, vec3<f32>>, d: ptr<function, vec3<f32>>) -> vec2<f32> {
var f_1: vec3<f32>;
let _e458 = (*o);
let _e459 = (*d);
let _e461 = (*o)[2u];
let _e466 = (*d)[2u];
f_1 = (_e458 + ((_e459 * max((9f - _e461), 0f)) / vec3(_e466)));
let _e471 = f_1[0u];
let _e474 = f_1[1u];
return (vec2<f32>((_e471 + 5.6f), _e474) * vec2<f32>(0.2f, 0.17f));
}
fn bcFans_f(q_7: ptr<function, vec2<f32>>, d_1: ptr<function, f32>) -> vec3<f32> {
var param_187: f32;
var param_188: f32;
var param_189: f32;
var src: vec2<f32>;
var param_190: i32;
var param_191: f32;
var param_192: i32;
var param_193: i32;
var param_194: f32;
var param_195: f32;
var param_196: f32;
var param_197: f32;
var param_198: f32;
var param_199: f32;
var param_200: f32;
var param_201: i32;
var phi_6382_: vec3<f32>;
var phi_6381_: i32;
var phi_6383_: f32;
var phi_6385_: f32;
var phi_6387_: f32;
var phi_6389_: vec3<f32>;
var local_6: vec3<f32>;
var local_7: vec3<f32>;
let _e473 = (*d_1);
if (_e473 < 0f) {
let _e476 = (*q_7)[0u];
param_187 = _e476;
let _e477 = bcBehind_f((&param_187));
let _e478 = (*q_7)[0u];
param_188 = _e478;
param_189 = 0.03f;
let _e479 = bcWheels_f((&param_188), (&param_189));
let _e481 = (*d_1);
return ((_e477 * _e479) * (0.55f + (0.75f * exp((_e481 * 1.5f)))));
}
phi_6382_ = vec3<f32>(0f, 0f, 0f);
phi_6381_ = -1i;
loop {
let _e488 = phi_6382_;
let _e490 = phi_6381_;
local_6 = _e488;
if (_e490 < 5i) {
let _e492 = (_e490 < 0i);
if _e492 {
phi_6383_ = 0.5f;
} else {
let _e493 = (_e490 * 2i);
phi_6383_ = (0.1f + (0.035f * f32((_e493 - (i32(floor((f32(_e493) / f32(5i)))) * 5i)))));
}
let _e505 = phi_6383_;
if _e492 {
phi_6385_ = 1f;
} else {
let _e506 = (_e490 * 3i);
phi_6385_ = (1f + (0.4f * f32((_e506 - (i32(floor((f32(_e506) / f32(5i)))) * 5i)))));
}
let _e518 = phi_6385_;
if _e492 {
let _e520 = (*q_7)[0u];
phi_6387_ = _e520;
} else {
param_190 = _e490;
let _e521 = bcPlace_f((&param_190));
phi_6387_ = _e521;
}
let _e523 = phi_6387_;
src = vec2<f32>(_e523, _e518);
let _e525 = (*d_1);
let _e526 = (*d_1);
let _e528 = (_e525 / (_e526 + _e518));
let _e530 = (*q_7)[0u];
let _e532 = src[0u];
let _e538 = given.uTone;
let _e541 = ((0.004f + (0.022f * _e528)) * (1.7f - (1.4f * _e538)));
param_191 = mix(_e530, _e532, _e528);
let _e543 = bcHem_f((&param_191));
let _e546 = (*q_7)[0u];
let _e547 = src[0u];
let _e549 = (*d_1);
let _e551 = ((_e546 - _e547) / (_e518 + _e549));
let _e553 = given.uSpace;
let _e554 = (0.3f * _e553);
let _e557 = (*d_1);
if _e492 {
let _e564 = bcTint;
phi_6389_ = (_e564 * 0.4f);
} else {
param_192 = _e490;
let _e566 = bcGel_f((&param_192));
param_193 = _e490;
let _e567 = bcLv_f((&param_193));
let _e570 = given.uEnergy;
let _e574 = bcTint;
phi_6389_ = (((_e566 * _e567) * (0.9f + (1.5f * _e570))) + (_e574 * 0.12f));
}
let _e578 = phi_6389_;
let _e581 = (*q_7)[0u];
let _e582 = src[0u];
let _e583 = (*d_1);
let _e585 = (*d_1);
param_194 = mix(_e581, _e582, ((_e583 + 0.5f) / ((_e585 + 0.5f) + _e518)));
param_195 = (0.03f + (0.1f * _e528));
let _e592 = bcWheels_f((&param_194), (&param_195));
local_7 = (_e488 + (((_e578 * smoothstep(-(_e541), _e541, (_e543 - (_e505 * _e528)))) * (exp(((_e554 - 0.45f) * _e557)) / (1f + ((2.5f * _e551) * _e551)))) * _e592));
continue;
} else {
break;
}
continuing {
let _e639 = local_7;
phi_6382_ = _e639;
phi_6381_ = (_e490 + 1i);
}
}
let _e597 = given.uTime;
let _e602 = (*d_1);
let _e603 = (*d_1);
let _e605 = (_e602 / (_e603 + 1.6f));
let _e607 = (*q_7)[0u];
let _e609 = (0.05f * _e605);
param_196 = mix(_e607, (-2.2f + (0.1f * sin((_e597 * 0.05f)))), _e605);
param_197 = 0.4f;
let _e612 = bcSlit_f((&param_196), (&param_197));
param_198 = (-0.01f - _e609);
param_199 = (0.01f + _e609);
param_200 = _e612;
let _e613 = bcDn_f((&param_198), (&param_199), (&param_200));
let _e614 = bcTint;
param_201 = 1i;
let _e615 = bcGel_f((&param_201));
let _e617 = given.uPad;
let _e622 = (*d_1);
let _e630 = local_6;
let _e633 = given.uCue;
return ((_e630 + ((((_e614 + ((_e615 * _e617) * 2f)) * _e613) * exp((-0.22f * _e622))) * (0.4f + (0.5f * _e617)))) * (1f + (0.6f * _e633)));
}
fn bcBoards_f(q_8: ptr<function, vec2<f32>>, d_2: ptr<function, f32>, foot_2: ptr<function, f32>, gloss: ptr<function, f32>) -> vec3<f32> {
var param_202: vec2<f32>;
var param_203: vec2<f32>;
var param_204: f32;
var param_205: f32;
var param_206: f32;
var param_207: f32;
var param_208: f32;
var param_209: f32;
var param_210: f32;
var param_211: vec2<f32>;
var param_212: vec2<f32>;
var phi_6401_: vec3<f32>;
var phi_6402_: vec3<f32>;
let _e471 = (*q_8)[0u];
let _e472 = (*d_2);
let _e475 = ((_e471 + (0.15f * _e472)) * 5.2f);
let _e476 = floor(_e475);
let _e480 = (*q_8)[0u];
let _e482 = (*d_2);
param_202 = vec2<f32>((_e480 * 90f), ((_e482 * 2.2f) + (_e476 * 7f)));
let _e487 = noise_f((&param_202));
let _e489 = (*q_8)[0u];
let _e493 = (*d_2);
param_203 = vec2<f32>(((_e489 * 30f) + (_e476 * 3f)), (_e493 * 0.9f));
let _e496 = noise_f((&param_203));
param_204 = 0.008f;
param_205 = 0.05f;
let _e500 = (*foot_2);
param_206 = _e500;
let _e501 = bcDn_f((&param_204), (&param_205), (&param_206));
let _e502 = mix(0.5f, (0.5f * (_e487 + _e496)), _e501);
let _e503 = (*foot_2);
param_207 = 0.01f;
param_208 = 0.09f;
let _e507 = (*foot_2);
param_209 = _e507;
let _e508 = bcDn_f((&param_207), (&param_208), (&param_209));
let _e509 = (smoothstep((0.488f - (_e503 * 5.2f)), 0.5f, abs((fract(_e475) - 0.5f))) * _e508);
(*gloss) = ((0.75f + (0.5f * _e502)) * (1f - (0.8f * _e509)));
param_210 = _e476;
let _e515 = hash11_f((&param_210));
let _e524 = ((vec3<f32>(0.3f, 0.17f, 0.09f) * ((0.6f + (0.5f * _e515)) + (0.5f * (_e502 - 0.5f)))) * (1f - (0.75f * _e509)));
let _e527 = given.uOwn[7i];
phi_6401_ = _e524;
if (_e527 > 0f) {
let _e529 = (*gloss);
let _e530 = max(_e527, 0f);
(*gloss) = mix(_e529, 1f, _e530);
phi_6401_ = (_e524 * (1f - (0.8f * _e530)));
}
let _e536 = phi_6401_;
phi_6402_ = _e536;
if (_e527 < 0f) {
let _e538 = (*q_8)[0u];
let _e540 = (*d_2);
param_211 = vec2<f32>((_e538 * 1.3f), (_e540 * 2f));
let _e543 = noise_f((&param_211));
let _e544 = (*q_8)[0u];
let _e546 = (*d_2);
param_212 = vec2<f32>((_e544 * 4f), (_e546 * 7f));
let _e549 = noise_f((&param_212));
let _e551 = (_e543 + (0.4f * _e549));
let _e556 = max(-(_e527), 0f);
let _e564 = (*gloss);
(*gloss) = (_e564 * (1f - _e556));
phi_6402_ = mix(_e536, (vec3<f32>(0.36f, 0.39f, 0.43f) * (0.45f + (0.5f * _e551))), vec3(clamp(((_e556 * 1.6f) - (0.35f * _e551)), 0f, 1f)));
}
let _e567 = phi_6402_;
return _e567;
}
fn bcHouse_f(p_6: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_213: f32;
var param_214: f32;
var param_215: f32;
var param_216: f32;
var param_217: f32;
var param_218: f32;
var param_219: f32;
var param_220: f32;
var v: vec3<f32>;
var rd_1: vec3<f32>;
var ro: vec3<f32>;
var param_221: f32;
var param_222: f32;
var param_223: f32;
var param_224: f32;
var q_9: vec3<f32>;
var at_1: vec3<f32>;
var param_225: f32;
var param_226: f32;
var param_227: f32;
var param_228: f32;
var param_229: f32;
var param_230: f32;
var b_1: vec2<f32>;
var param_231: f32;
var param_232: f32;
var param_233: vec2<f32>;
var param_234: f32;
var param_235: f32;
var param_236: f32;
var param_237: vec2<f32>;
var param_238: f32;
var param_239: vec2<f32>;
var param_240: f32;
var r_1: vec3<f32>;
var param_241: vec2<f32>;
var param_242: f32;
var param_243: f32;
var param_244: f32;
var param_245: f32;
var param_246: f32;
var param_247: f32;
var param_248: f32;
var param_249: f32;
var param_250: f32;
var param_251: vec2<f32>;
var param_252: vec2<f32>;
var w_1: vec3<f32>;
var param_253: f32;
var param_254: f32;
var param_255: f32;
var param_256: f32;
var param_257: vec3<f32>;
var param_258: vec3<f32>;
var param_259: vec3<f32>;
var param_260: vec3<f32>;
var far: vec3<f32>;
var param_261: f32;
var param_262: i32;
var param_263: i32;
var param_264: i32;
var param_265: f32;
var param_266: f32;
var param_267: f32;
var param_268: f32;
var param_269: f32;
var param_270: i32;
var param_271: f32;
var param_272: vec3<f32>;
var param_273: vec3<f32>;
var param_274: vec2<f32>;
var param_275: f32;
var param_276: vec3<f32>;
var param_277: vec3<f32>;
var param_278: f32;
var param_279: f32;
var g: vec2<f32>;
var h_1: vec2<f32>;
var param_280: vec2<f32>;
var param_281: f32;
var param_282: f32;
var param_283: f32;
var param_284: i32;
var param_285: f32;
var param_286: f32;
var param_287: f32;
var phi_6403_: f32;
var phi_6405_: f32;
var phi_6404_: i32;
var phi_6407_: f32;
var phi_6409_: f32;
var phi_6408_: f32;
var phi_6413_: f32;
var phi_6414_: f32;
var phi_6415_: f32;
var phi_2864_: bool;
var phi_2865_: bool;
var phi_2945_: bool;
var phi_6444_: vec3<f32>;
var phi_6478_: vec2<f32>;
var phi_6464_: f32;
var phi_6532_: f32;
var phi_6522_: f32;
var phi_6511_: vec3<f32>;
var phi_6531_: f32;
var phi_6521_: f32;
var phi_6510_: vec3<f32>;
var phi_6495_: f32;
var phi_6476_: vec2<f32>;
var phi_6462_: f32;
var phi_6446_: vec3<f32>;
var phi_6530_: f32;
var phi_6520_: f32;
var phi_6504_: vec3<f32>;
var phi_6489_: f32;
var phi_6470_: vec2<f32>;
var phi_6456_: f32;
var phi_6445_: vec3<f32>;
var phi_6447_: vec3<f32>;
var phi_6482_: vec3<f32>;
var phi_6468_: vec2<f32>;
var phi_6454_: f32;
var phi_6424_: vec3<f32>;
var phi_6420_: i32;
var local_8: vec3<f32>;
var phi_6483_: vec3<f32>;
var phi_6479_: vec2<f32>;
var phi_6465_: f32;
var phi_6527_: f32;
var phi_6517_: f32;
var phi_6501_: vec3<f32>;
var phi_6486_: f32;
var phi_6481_: vec3<f32>;
var phi_6467_: vec2<f32>;
var phi_6453_: f32;
var phi_6537_: vec3<f32>;
var phi_6536_: vec3<f32>;
var phi_6525_: f32;
var phi_6515_: f32;
var phi_6499_: vec3<f32>;
var phi_6484_: f32;
var phi_6538_: vec3<f32>;
var phi_6554_: vec3<f32>;
var phi_6556_: vec3<f32>;
var phi_6555_: i32;
var local_9: vec3<f32>;
var local_10: f32;
var local_11: f32;
var local_12: vec3<f32>;
var local_13: vec3<f32>;
param_213 = 0.18f;
param_214 = 0.47f;
param_215 = 0.6f;
let _e544 = given.uOwn[3i];
param_216 = _e544;
let _e545 = bcBy_ff((&param_213), (&param_214), (&param_215), (&param_216));
let _e546 = bcBack;
param_217 = 1.15f;
param_218 = 0.66f;
param_219 = 0.3f;
param_220 = _e544;
let _e547 = bcBy_ff((&param_217), (&param_218), (&param_219), (&param_220));
let _e549 = (*p_6)[0u];
let _e551 = (*p_6)[1u];
v = (vec3<f32>(_e549, (_e551 + 0.1f), 1.15f) * vec3<f32>(0.86956525f, 0.86956525f, 0.86956525f));
let _e556 = v[0u];
let _e557 = cos(_e545);
let _e560 = v[2u];
let _e561 = sin(_e545);
let _e565 = v[1u];
let _e566 = v[0u];
let _e568 = v[2u];
rd_1 = vec3<f32>(((_e556 * _e557) - (_e560 * _e561)), _e565, max(((_e566 * _e561) + (_e568 * _e557)), 0.15f));
let _e574 = given.uTime;
let _e576 = fract((_e574 * 0.029411765f));
bcBlow = (2f - (10f * _e576));
bcBlown = sin((3.1415927f * _e576));
let _e583 = given.uOwn[6i];
let _e584 = (_e583 < 0f);
if _e584 {
let _e586 = max(-(_e583), 0f);
let _e587 = mix(_e545, 0.12f, _e586);
let _e588 = (0.8f * _e586);
let _e589 = v[2u];
let _e590 = cos(_e588);
let _e592 = v[1u];
let _e593 = sin(_e588);
let _e596 = max(((_e589 * _e590) - (_e592 * _e593)), 0.1f);
let _e597 = v[1u];
let _e599 = v[2u];
let _e602 = v[0u];
let _e603 = cos(_e587);
let _e605 = sin(_e587);
let _e608 = v[0u];
rd_1 = vec3<f32>(((_e602 * _e603) - (_e596 * _e605)), ((_e597 * _e590) + (_e599 * _e593)), max(((_e608 * _e605) + (_e596 * _e603)), 0.12f));
}
let _e614 = vec3<f32>(0f, _e547, 0f);
ro = _e614;
let _e616 = rd_1[1u];
if (_e616 < -0.0001f) {
let _e619 = rd_1[1u];
phi_6403_ = (-(_e547) / _e619);
} else {
phi_6403_ = 100000f;
}
let _e622 = phi_6403_;
let _e623 = bcTall;
let _e625 = bcHit;
let _e627 = ((_e623 + 0.06f) + (0.2f * _e625));
let _e630 = rd_1[2u];
let _e631 = ((_e546 - _e627) / _e630);
let _e633 = rd_1[2u];
let _e635 = (((_e546 + 0.04f) / _e633) - _e631);
let _e636 = (_e635 * 0.083333336f);
phi_6408_ = _e631;
if (_e622 > _e631) {
phi_6405_ = _e631;
phi_6404_ = 0i;
phi_6407_ = _e627;
loop {
let _e639 = phi_6405_;
let _e641 = phi_6404_;
let _e643 = phi_6407_;
phi_6409_ = _e639;
if (_e641 < 12i) {
let _e645 = (_e639 + _e636);
let _e647 = ro[0u];
let _e649 = rd_1[0u];
let _e652 = rd_1[1u];
param_221 = (_e647 + (_e649 * _e645));
param_222 = (_e547 + (_e652 * _e645));
let _e655 = bcDeep_f((&param_221), (&param_222));
let _e657 = rd_1[2u];
let _e659 = ((_e546 - _e655) - (_e657 * _e645));
local_10 = _e645;
local_11 = _e659;
if (_e659 < 0f) {
phi_6409_ = mix(_e639, _e645, (_e643 / (_e643 - _e659)));
break;
}
continue;
} else {
break;
}
continuing {
let _e1363 = local_10;
phi_6405_ = _e1363;
phi_6404_ = (_e641 + 1i);
let _e1367 = local_11;
phi_6407_ = _e1367;
}
}
let _e666 = phi_6409_;
phi_6408_ = _e666;
}
let _e668 = phi_6408_;
let _e670 = ro[0u];
let _e672 = rd_1[0u];
let _e675 = rd_1[1u];
param_223 = (_e670 + (_e672 * _e668));
param_224 = (_e547 + (_e675 * _e668));
let _e678 = bcDeep_f((&param_223), (&param_224));
let _e680 = rd_1[2u];
let _e683 = rd_1[2u];
let _e688 = (_e668 + clamp(((((_e546 - _e678) - (_e680 * _e668)) / _e683) * 0.6f), (_e635 * -0.083333336f), _e636));
let _e689 = rd_1;
q_9 = (_e614 + (_e689 * _e688));
let _e692 = bcPx;
let _e693 = (_e692 * _e688);
let _e694 = (_e693 * 0.86956525f);
let _e695 = rd_1[2u];
let _e696 = rd_1[2u];
let _e699 = (_e694 / max((_e695 * _e696), 0.2f));
let _e700 = bcTall;
let _e704 = rd_1[2u];
at_1 = (_e614 + ((_e689 * (_e546 - (0.5f * _e700))) / vec3(_e704)));
let _e709 = at_1[0u];
param_225 = _e709;
let _e711 = at_1[1u];
param_226 = _e711;
let _e712 = bcSlit_f((&param_225), (&param_226));
let _e713 = (_e583 > 0f);
phi_6413_ = _e712;
if _e713 {
let _e715 = q_9[0u];
param_227 = _e715;
let _e717 = q_9[1u];
param_228 = _e717;
let _e718 = bcSlit_f((&param_227), (&param_228));
phi_6413_ = mix(_e712, _e718, max(_e583, 0f));
}
let _e722 = phi_6413_;
let _e723 = (_e622 < _e688);
if _e723 {
phi_6414_ = 0f;
} else {
let _e726 = q_9[1u];
let _e728 = q_9[0u];
param_229 = _e728;
let _e729 = bcHem_f((&param_229));
phi_6414_ = (smoothstep((_e693 * -0.86956525f), _e694, (_e726 - _e729)) * smoothstep(-(_e699), _e699, _e722));
}
let _e736 = phi_6414_;
let _e737 = rd_1;
let _e738 = normalize(_e737);
phi_6536_ = vec3<f32>(0f, 0f, 0f);
phi_6525_ = _e699;
phi_6515_ = _e694;
phi_6499_ = _e738;
phi_6484_ = 0f;
if (_e736 < 1f) {
if _e713 {
let _e740 = rd_1[2u];
phi_6415_ = (_e740 * 6.6f);
} else {
phi_6415_ = 1f;
}
let _e743 = phi_6415_;
let _e745 = ((_e622 * _e743) < 60f);
phi_2865_ = _e745;
if _e745 {
let _e748 = ((_e713 && (_e722 < 0f)) || _e723);
phi_2864_ = _e748;
if !(_e748) {
let _e751 = q_9[1u];
let _e753 = q_9[0u];
param_230 = _e753;
let _e754 = bcHem_f((&param_230));
phi_2864_ = (_e751 < (_e754 + 0.02f));
}
let _e758 = phi_2864_;
phi_2865_ = _e758;
}
let _e760 = phi_2865_;
if _e760 {
let _e762 = rd_1;
let _e765 = (_e614.xz + (_e762.xz * _e622));
b_1 = _e765;
let _e767 = b_1[0u];
param_231 = _e767;
param_232 = 0f;
let _e768 = bcDeep_f((&param_231), (&param_232));
let _e771 = b_1[1u];
let _e772 = ((_e546 - _e768) - _e771);
let _e773 = bcPx;
let _e776 = b_1[1u];
let _e780 = given.uOwn[2i];
let _e782 = clamp((_e780 * 3f), 0f, 1f);
let _e783 = max(_e583, 0f);
let _e786 = rd_1[0u];
let _e787 = rd_1[1u];
param_233 = _e765;
param_234 = mix(_e772, (_e546 - _e776), max(_e782, _e783));
param_235 = (((_e773 * _e622) * 0.86956525f) * (1f + abs((_e786 / _e787))));
let _e792 = bcBoards_f((&param_233), (&param_234), (&param_235), (&param_236));
let _e793 = param_236;
param_237 = _e765;
param_238 = _e772;
let _e794 = bcFans_f((&param_237), (&param_238));
let _e797 = (_e792 * 0.012f);
let _e799 = (_e772 < 0f);
phi_2945_ = _e799;
if _e799 {
phi_2945_ = (_e780 > 0f);
}
let _e802 = phi_2945_;
phi_6444_ = _e794;
if _e802 {
param_239 = _e765;
param_240 = 0.001f;
let _e803 = bcFans_f((&param_239), (&param_240));
phi_6444_ = mix(_e794, _e803, vec3((_e782 * exp((2f * _e772)))));
}
let _e810 = phi_6444_;
if _e799 {
phi_6530_ = _e699;
phi_6520_ = _e694;
phi_6504_ = _e738;
phi_6489_ = 0f;
phi_6470_ = vec2<f32>(0f, 0f);
phi_6456_ = 0f;
phi_6445_ = mix((((_e792 * _e810) * 2.2f) + _e797), (_e810 * 1.1f), vec3((0.6f * (1f - (_e782 * exp((2f * _e772)))))));
} else {
let _e822 = rd_1[0u];
let _e823 = rd_1[1u];
let _e825 = rd_1[2u];
let _e826 = vec3<f32>(_e822, -(_e823), _e825);
r_1 = _e826;
let _e828 = r_1[2u];
let _e829 = (_e772 / _e828);
let _e830 = b_1[0u];
let _e832 = r_1[0u];
let _e834 = (_e830 + (_e832 * _e829));
let _e836 = r_1[1u];
let _e837 = (_e836 * _e829);
let _e838 = rd_1[1u];
let _e840 = rd_1;
let _e845 = pow((1f - clamp((-(_e838) / length(_e840)), 0f, 1f)), 4f);
let _e846 = b_1[0u];
param_241 = vec2<f32>((_e846 * 14f), (_e772 * 5f));
let _e850 = noise_f((&param_241));
let _e853 = (_e834 + (0.04f * (_e850 - 0.5f)));
param_242 = _e853;
let _e854 = bcHem_f((&param_242));
let _e855 = (_e837 - _e854);
param_243 = -0.05f;
param_244 = 0.05f;
param_245 = _e855;
let _e856 = bcDn_f((&param_243), (&param_244), (&param_245));
let _e857 = max(_e855, 0f);
param_246 = _e853;
let _e863 = bcBehind_f((&param_246));
param_247 = _e834;
param_248 = 0.1f;
let _e864 = bcWheels_f((&param_247), (&param_248));
param_249 = _e853;
param_250 = _e837;
let _e872 = bcAt_f((&param_249), (&param_250));
let _e877 = bcDye;
let _e879 = bcSheen;
let _e886 = (((((_e792 * _e794) * 2.2f) + _e797) + ((((_e863 * _e864) * (_e856 + (0.35f * exp((_e857 * -5f))))) * (0.08f + (0.36f * _e845))) * _e793)) + ((((((_e877 * 0.3f) + (_e879 * 0.012f)) * (0.5f - (0.5f * cos((6.2831855f * _e872))))) * _e845) * _e793) * 0.6f));
let _e889 = given.uOwn[7i];
phi_6531_ = _e699;
phi_6521_ = _e694;
phi_6510_ = _e738;
phi_6495_ = 0f;
phi_6476_ = vec2<f32>(0f, 0f);
phi_6462_ = 0f;
phi_6446_ = _e886;
if (_e889 > 0f) {
let _e891 = b_1[0u];
let _e893 = b_1[1u];
param_251 = vec2<f32>((_e891 * 3f), ((_e893 * 9f) - (0.25f * _e574)));
let _e898 = noise_f((&param_251));
let _e901 = b_1[1u];
param_252 = (_e765 * 2f);
let _e904 = noise_f((&param_252));
let _e911 = ((0.05f * (_e898 - 0.5f)) + (0.02f * sin((((_e901 * 40f) + (6f * _e904)) - (_e574 * 0.6f)))));
let _e918 = vec3<f32>((_e834 + ((2f * _e911) * _e772)), abs((_e837 + (_e911 * _e772))), _e546);
w_1 = _e918;
let _e920 = w_1[1u];
let _e922 = w_1[0u];
param_253 = _e922;
let _e923 = bcHem_f((&param_253));
let _e926 = w_1[0u];
param_254 = _e926;
let _e927 = w_1[1u];
param_255 = _e927;
let _e928 = bcSlit_f((&param_254), (&param_255));
let _e930 = (smoothstep(-0.02f, 0.02f, (_e920 - _e923)) * smoothstep(-0.02f, 0.02f, _e928));
let _e931 = w_1[1u];
let _e933 = (_e783 * step(0.12f, _e931));
let _e934 = max(_e889, 0f);
let _e937 = (_e934 * (0.35f + (0.6f * _e845)));
let _e938 = w_1[0u];
param_256 = _e938;
let _e939 = bcBehind_f((&param_256));
let _e941 = (1f - _e930);
phi_6478_ = vec2<f32>(0f, 0f);
phi_6464_ = 0f;
if _e713 {
param_257 = _e918;
param_258 = _e826;
let _e945 = bcFar_f((&param_257), (&param_258));
phi_6478_ = _e945;
phi_6464_ = ((_e937 * _e941) * _e933);
}
let _e949 = phi_6478_;
let _e951 = phi_6464_;
let _e952 = (_e937 * _e930);
phi_6532_ = _e699;
phi_6522_ = _e694;
phi_6511_ = _e738;
if (_e952 > 0f) {
q_9 = _e918;
phi_6532_ = (_e699 * 2f);
phi_6522_ = (_e693 * 1.7391305f);
phi_6511_ = normalize(_e826);
}
let _e958 = phi_6532_;
let _e960 = phi_6522_;
let _e962 = phi_6511_;
phi_6531_ = _e958;
phi_6521_ = _e960;
phi_6510_ = _e962;
phi_6495_ = _e952;
phi_6476_ = _e949;
phi_6462_ = _e951;
phi_6446_ = (mix(_e886, (_e886 * 0.5f), vec3(_e934)) + ((((_e939 * 0.7f) * _e941) * (1f - _e933)) * _e937));
}
let _e969 = phi_6531_;
let _e971 = phi_6521_;
let _e973 = phi_6510_;
let _e975 = phi_6495_;
let _e977 = phi_6476_;
let _e979 = phi_6462_;
let _e981 = phi_6446_;
phi_6530_ = _e969;
phi_6520_ = _e971;
phi_6504_ = _e973;
phi_6489_ = _e975;
phi_6470_ = _e977;
phi_6456_ = _e979;
phi_6445_ = _e981;
}
let _e983 = phi_6530_;
let _e985 = phi_6520_;
let _e987 = phi_6504_;
let _e989 = phi_6489_;
let _e991 = phi_6470_;
let _e993 = phi_6456_;
let _e995 = phi_6445_;
phi_6447_ = _e995;
if _e799 {
let _e996 = bcTint;
phi_6447_ = mix((_e996 * 0.1f), _e995, vec3(exp((0.3f * _e772))));
}
let _e1003 = phi_6447_;
phi_6482_ = _e1003;
phi_6468_ = _e991;
phi_6454_ = _e993;
if (_e713 && _e799) {
let _e1008 = (smoothstep(0f, 0.2f, _e583) * (1f - smoothstep(-0.7f, 0.1f, _e772)));
let _e1009 = b_1[0u];
let _e1010 = b_1[1u];
let _e1012 = rd_1[0u];
let _e1013 = rd_1[1u];
let _e1015 = rd_1[2u];
param_259 = vec3<f32>(_e1009, 0f, _e1010);
param_260 = vec3<f32>(_e1012, -(_e1013), _e1015);
let _e1017 = bcFar_f((&param_259), (&param_260));
let _e1021 = given.uOwn[7i];
let _e1023 = (0.5f * max(_e1021, 0f));
phi_6482_ = mix(_e1003, ((_e792 * (vec3<f32>(1.2f, 1.2f, 1.2f) + _e810)) * (0.75f - _e1023)), vec3(_e1008));
phi_6468_ = _e1017;
phi_6454_ = ((_e1008 * 0.6f) * (0.25f + _e1023));
}
let _e1033 = phi_6482_;
let _e1035 = phi_6468_;
let _e1037 = phi_6454_;
phi_6527_ = _e983;
phi_6517_ = _e985;
phi_6501_ = _e987;
phi_6486_ = _e989;
phi_6481_ = _e1033;
phi_6467_ = _e1035;
phi_6453_ = _e1037;
} else {
let _e1038 = rd_1;
let _e1041 = rd_1[2u];
let _e1044 = (_e614 + ((_e1038 * (_e546 + 2.5f)) / vec3(_e1041)));
far = _e1044;
let _e1045 = bcTint;
let _e1047 = far[1u];
param_261 = _e1047;
let _e1048 = bcBump_f((&param_261));
phi_6424_ = (_e1045 * (0.1f + (0.1f * _e1048)));
phi_6420_ = 0i;
loop {
let _e1053 = phi_6424_;
let _e1055 = phi_6420_;
local_8 = _e1053;
if (_e1055 < 5i) {
param_262 = _e1055;
let _e1058 = bcPlace_f((&param_262));
let _e1060 = (_e1055 * 2i);
param_263 = _e1055;
let _e1073 = bcGel_f((&param_263));
param_264 = _e1055;
let _e1074 = bcLv_f((&param_264));
let _e1078 = bcTint;
let _e1081 = length((_e1044.xy - vec2<f32>((_e1058 - 0.6f), (0.9f + (0.5f * f32((_e1060 - (i32(floor((f32(_e1060) / f32(5i)))) * 5i))))))));
param_265 = (_e1081 * 3.2f);
let _e1083 = bcBump_f((&param_265));
param_266 = (_e1081 * 1.1f);
let _e1085 = bcBump_f((&param_266));
local_12 = (_e1053 + (((_e1073 * (0.1f + (1.4f * _e1074))) + (_e1078 * 0.1f)) * (_e1083 + (0.25f * _e1085))));
continue;
} else {
break;
}
continuing {
let _e1402 = local_12;
phi_6424_ = _e1402;
phi_6420_ = (_e1055 + 1i);
}
}
param_267 = 0f;
param_268 = 0.06f;
param_269 = _e722;
let _e1091 = bcDn_f((&param_267), (&param_268), (&param_269));
let _e1092 = abs(_e722);
let _e1096 = at_1[0u];
let _e1101 = (smoothstep(-0.1f, 0.04f, (_e1096 + 2.55f)) * smoothstep(0f, 0.05f, -(_e722)));
let _e1102 = bcTint;
param_270 = 1i;
let _e1105 = bcGel_f((&param_270));
let _e1108 = given.uPad;
let _e1111 = at_1[1u];
param_271 = ((_e1111 - 0.8f) * 1.15f);
let _e1114 = bcBump_f((&param_271));
let _e1122 = local_8;
let _e1124 = bcTint;
let _e1127 = at_1[1u];
let _e1138 = mix((_e1122 * vec3<f32>(0.8f, 0.5f, 0.5f)), ((((((_e1102 * vec3<f32>(1f, 0.6f, 0.26f)) * 0.7f) + ((_e1105 * 0.22f) * _e1108)) * (0.07f + (1.3f * _e1114))) * (1f - (0.9f * _e1101))) + (((_e1124 * vec3<f32>(1f, 0.78f, 0.45f)) * exp((_e1092 * -55f))) * (0.15f + (1.5f * exp((-0.8f * _e1127)))))), vec3((_e1091 * (1f - (0.7f * _e1101)))));
phi_6483_ = _e1138;
phi_6479_ = vec2<f32>(0f, 0f);
phi_6465_ = 0f;
if _e713 {
param_272 = _e614;
let _e1139 = rd_1;
param_273 = _e1139;
let _e1140 = bcFar_f((&param_272), (&param_273));
let _e1142 = at_1[1u];
let _e1144 = (smoothstep(0f, 0.2f, _e583) * smoothstep(-0.02f, 0.05f, _e1142));
phi_6483_ = (_e1138 * (1f - _e1144));
phi_6479_ = _e1140;
phi_6465_ = _e1144;
}
let _e1148 = phi_6483_;
let _e1150 = phi_6479_;
let _e1152 = phi_6465_;
phi_6527_ = _e699;
phi_6517_ = _e694;
phi_6501_ = _e738;
phi_6486_ = 0f;
phi_6481_ = _e1148;
phi_6467_ = _e1150;
phi_6453_ = _e1152;
}
let _e1154 = phi_6527_;
let _e1156 = phi_6517_;
let _e1158 = phi_6501_;
let _e1160 = phi_6486_;
let _e1162 = phi_6481_;
let _e1164 = phi_6467_;
let _e1166 = phi_6453_;
phi_6537_ = _e1162;
if _e713 {
param_274 = _e1164;
param_275 = 0f;
let _e1167 = bcSky_f((&param_274), (&param_275));
phi_6537_ = (_e1162 + (_e1167 * _e1166));
}
let _e1171 = phi_6537_;
phi_6536_ = _e1171;
phi_6525_ = _e1154;
phi_6515_ = _e1156;
phi_6499_ = _e1158;
phi_6484_ = _e1160;
}
let _e1173 = phi_6536_;
let _e1175 = phi_6525_;
let _e1177 = phi_6515_;
let _e1179 = phi_6499_;
let _e1181 = phi_6484_;
phi_6554_ = _e1173;
if ((_e736 + _e1181) > 0f) {
let _e1184 = q_9;
param_276 = _e1184;
param_277 = _e1179;
param_278 = _e1177;
param_279 = _e1175;
let _e1185 = bcVelvet_f((&param_276), (&param_277), (&param_278), (&param_279));
phi_6538_ = _e1185;
if _e584 {
let _e1186 = bcTint;
let _e1189 = q_9[1u];
phi_6538_ = mix(_e1185, (_e1186 * 0.03f), vec3(((1f - exp((-0.13f * max((_e1189 - 2f), 0f)))) * max(-(_e583), 0f))));
}
let _e1201 = phi_6538_;
phi_6554_ = mix((_e1173 + (_e1201 * _e1181)), _e1201, vec3(_e736));
}
let _e1207 = phi_6554_;
let _e1210 = bcTint;
let _e1214 = given.uPad;
let _e1225 = at_1[1u];
let _e1230 = at_1[1u];
let _e1234 = (*p_6)[1u];
let _e1236 = (*p_6)[0u];
let _e1238 = ((_e1234 + 0.36f) - (0.12f * _e1236));
phi_6556_ = (_e1207 + ((((((_e1210 * (1f - max(_e583, 0f))) * vec3<f32>(1f, 0.7f, 0.4f)) * (0.03f + (0.16f * _e1214))) * exp((-(abs(_e722)) * (9f - (4f * _e1214))))) * exp((-1.1f * max(_e1225, 0f)))) * step(0f, _e1230)));
phi_6555_ = 0i;
loop {
let _e1241 = phi_6556_;
let _e1243 = phi_6555_;
local_9 = _e1241;
if (_e1243 < 2i) {
let _e1245 = (_e1243 == 0i);
let _e1246 = select(29f, 17f, _e1245);
let _e1247 = (*p_6);
let _e1251 = f32(_e1243);
g = ((_e1247 * _e1246) + (vec2<f32>((0.12f * _e574), (0.5f * sin(((0.07f * _e574) + _e1251)))) * select(0.7f, 1f, _e1245)));
let _e1261 = given.uOwn[7i];
if (_e1261 < 0f) {
let _e1268 = g[1u];
g[1u] = (_e1268 + ((max(-(_e1261), 0f) * _e574) * 0.5f));
}
let _e1271 = g[0u];
g[0u] = (_e1271 - (floor((_e1271 / 512f)) * 512f));
let _e1276 = g;
let _e1277 = floor(_e1276);
param_280 = (_e1277 + vec2((7f * _e1251)));
let _e1281 = hash22_f((&param_280));
h_1 = _e1281;
let _e1282 = g;
let _e1288 = h_1[0u];
let _e1290 = h_1[0u];
let _e1294 = max(-(_e1261), 0f);
let _e1296 = h_1[1u];
let _e1303 = bcPx;
param_281 = 0f;
param_282 = ((((0.02f + ((0.04f * _e1288) * _e1290)) * (1f - (_e1294 * step(_e1296, 0.6f)))) * (1f + _e1294)) + (_e1303 * _e1246));
param_283 = length((((_e1282 - _e1277) - vec2<f32>(0.2f, 0.2f)) - (_e1281 * 0.6f)));
let _e1307 = bcDn_f((&param_281), (&param_282), (&param_283));
let _e1308 = h_1[1u];
let _e1312 = h_1[0u];
let _e1318 = (_e1307 * (0.5f + (0.5f * sin(((_e574 * (0.3f + (0.4f * _e1308))) + (40f * _e1312))))));
let _e1319 = bcTint;
param_284 = 2i;
let _e1321 = bcGel_f((&param_284));
let _e1325 = given.uTexture;
let _e1330 = given.uEnergy;
local_13 = (_e1241 + (((((((_e1319 * 0.7f) + _e1321) * _e1318) * (0.02f + (0.5f * _e1325))) * (0.25f + _e1330)) * mix(exp((((-0.03f - _e1238) * (_e1238 + 0.03f)) * 110f)), 1f, _e1294)) + vec3(((_e1318 * 0.4f) * _e1294))));
continue;
} else {
break;
}
continuing {
let _e1425 = local_13;
phi_6556_ = _e1425;
phi_6555_ = (_e1243 + 1i);
}
}
let _e1345 = (*p_6);
let _e1353 = local_9;
param_285 = -0.52f;
param_286 = -0.33f;
let _e1355 = (*p_6)[1u];
param_287 = _e1355;
let _e1356 = bcDn_f((&param_285), (&param_286), (&param_287));
return ((_e1353 * (1f - (0.35f * smoothstep(0.5f, 1.1f, length(((_e1345 * vec2<f32>(0.8f, 1.2f)) + vec2<f32>(0.1f, 0.05f))))))) * (1f - (0.35f * _e1356)));
}
fn render_f(p_7: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_288: f32;
var param_289: f32;
var param_290: f32;
var param_291: f32;
var param_292: f32;
var param_293: f32;
var param_294: f32;
var param_295: f32;
var param_296: f32;
var param_297: f32;
var param_298: f32;
var param_299: f32;
var param_300: vec3<f32>;
var param_301: vec3<f32>;
var param_302: vec3<f32>;
var param_303: f32;
var param_304: vec3<f32>;
var param_305: vec3<f32>;
var param_306: vec3<f32>;
var param_307: f32;
var param_308: vec3<f32>;
var param_309: vec3<f32>;
var param_310: vec3<f32>;
var param_311: f32;
var param_312: vec3<f32>;
var param_313: vec3<f32>;
var param_314: vec3<f32>;
var param_315: f32;
var param_316: vec2<f32>;
var param_317: vec3<f32>;
var param_318: vec3<f32>;
var param_319: vec3<f32>;
var param_320: vec3<f32>;
var param_321: f32;
var param_322: vec2<f32>;
var param_323: vec3<f32>;
let _e494 = given.uRes[1u];
bcPx = (1f / _e494);
param_288 = 5f;
param_289 = 3.1f;
param_290 = 2f;
let _e498 = given.uOwn[3i];
param_291 = _e498;
let _e499 = bcBy_ff((&param_288), (&param_289), (&param_290), (&param_291));
bcBack = _e499;
param_292 = 1f;
param_293 = 1.9f;
param_294 = 3.4f;
let _e502 = given.uOwn[1i];
param_295 = _e502;
let _e503 = bcBy_ff((&param_292), (&param_293), (&param_294), (&param_295));
bcPleat = _e503;
let _e504 = bcPleat;
bcTall = (0.46f / _e504);
param_296 = 0.02f;
param_297 = 0.062f;
param_298 = 0.5f;
let _e508 = given.uOwn[2i];
param_299 = _e508;
let _e509 = bcBy_ff((&param_296), (&param_297), (&param_298), (&param_299));
bcLift = _e509;
let _e511 = given.uCue;
bcCue = ((4f * _e511) * (1f - _e511));
let _e516 = given.uHits;
bcHit = ((4f * _e516) * (1f - _e516));
param_300 = vec3<f32>(0.3f, 0.62f, 1.05f);
param_301 = vec3<f32>(1f, 0.74f, 0.38f);
param_302 = vec3<f32>(1.4f, 0.3f, 0.08f);
let _e522 = given.uOwn[4i];
param_303 = _e522;
let _e523 = bcBy_f((&param_300), (&param_301), (&param_302), (&param_303));
bcTint = _e523;
param_304 = vec3<f32>(0.35f, 0.62f, 1.1f);
param_305 = vec3<f32>(1f, 0.8f, 0.55f);
param_306 = vec3<f32>(1.5f, 0.5f, 0.12f);
param_307 = _e522;
let _e524 = bcBy_f((&param_304), (&param_305), (&param_306), (&param_307));
bcWarm = _e524;
let _e526 = given.uVar;
if (_e526 < 0.5f) {
param_308 = vec3<f32>(0.02f, 0.1f, 0.09f);
param_309 = vec3<f32>(0.24f, 0.05f, 0.075f);
param_310 = vec3<f32>(0.75f, 0.66f, 0.54f);
let _e530 = given.uOwn[0i];
param_311 = _e530;
let _e531 = bcBy_f((&param_308), (&param_309), (&param_310), (&param_311));
bcDye = _e531;
param_312 = vec3<f32>(0.3f, 0.7f, 0.65f);
param_313 = vec3<f32>(0.9f, 0.35f, 0.32f);
param_314 = vec3<f32>(1f, 0.92f, 0.8f);
param_315 = _e530;
let _e532 = bcBy_f((&param_312), (&param_313), (&param_314), (&param_315));
bcSheen = _e532;
let _e533 = (*p_7);
param_316 = _e533;
let _e534 = bcHouse_f((&param_316));
param_317 = _e534;
let _e535 = screenOf_f((&param_317));
return _e535;
}
param_318 = vec3<f32>(0.1f, 0.16f, 0.34f);
param_319 = vec3<f32>(0.95f, 0.86f, 0.72f);
param_320 = vec3<f32>(0.8f, 0.16f, 0.2f);
let _e538 = given.uOwn[0i];
param_321 = _e538;
let _e539 = bcBy_f((&param_318), (&param_319), (&param_320), (&param_321));
bcDye = _e539;
bcSheen = vec3<f32>(1f, 0.93f, 0.8f);
let _e540 = (*p_7);
param_322 = _e540;
let _e541 = bcSwags_f((&param_322));
param_323 = _e541;
let _e542 = screenOf_f((&param_323));
return _e542;
}
fn rot_f(a_1: ptr<function, f32>) -> mat2x2<f32> {
let _e456 = (*a_1);
let _e457 = cos(_e456);
let _e458 = (*a_1);
let _e459 = sin(_e458);
return mat2x2<f32>(vec2<f32>(_e457, -(_e459)), vec2<f32>(_e459, _e457));
}
fn worldStand_f(p_8: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_324: f32;
var phi_6616_: f32;
let _e459 = given.uStand[0u];
param_324 = _e459;
let _e460 = rot_f((&param_324));
let _e461 = (*p_8);
(*p_8) = (_e460 * _e461);
let _e465 = given.uBend[0u];
if (_e465 > 1.5f) {
let _e467 = (6.2831855f / _e465);
let _e468 = (*p_8);
let _e469 = length(_e468);
if (_e469 > 0.00001f) {
let _e472 = (*p_8)[1u];
let _e474 = (*p_8)[0u];
phi_6616_ = atan2(_e472, _e474);
} else {
phi_6616_ = 0f;
}
let _e477 = phi_6616_;
let _e484 = abs(((_e477 - (floor((_e477 / _e467)) * _e467)) - (3.1415927f / _e465)));
(*p_8) = (vec2<f32>(cos(_e484), sin(_e484)) * _e469);
}
let _e491 = given.uBend[1u];
let _e493 = (*p_8);
let _e494 = (*p_8);
let _e499 = (*p_8);
(*p_8) = (_e499 * max(0.2f, (1f + ((0.55f * _e491) * dot(_e493, _e494)))));
let _e503 = given.uBend[2u];
let _e506 = (*p_8)[1u];
let _e509 = given.uTime;
let _e513 = (*p_8)[1u];
let _e521 = (*p_8)[0u];
let _e526 = (*p_8)[0u];
let _e535 = (*p_8);
(*p_8) = (_e535 + (vec2<f32>((sin(((_e506 * 9f) + (_e509 * 0.53f))) + (0.6f * sin(((_e513 * 21f) - (_e509 * 0.71f))))), (sin(((_e521 * 8f) - (_e509 * 0.47f))) + (0.6f * sin(((_e526 * 19f) + (_e509 * 0.67f)))))) * (0.02f * _e503)));
let _e537 = (*p_8);
let _e540 = given.uStand[3u];
let _e544 = given.uStand;
return ((_e537 / vec2(_e540)) + _e544.yz);
}
fn main_1() {
var param_325: vec2<f32>;
var param_326: vec2<f32>;
var param_327: vec3<f32>;
var param_328: vec2<f32>;
var param_329: vec3<f32>;
var param_330: f32;
var param_331: vec3<f32>;
var param_332: vec2<f32>;
var phi_6370_: vec2<f32>;
var phi_6371_: vec3<f32>;
let _e464 = gl_FragCoord_1[0u];
let _e467 = given.uRes[1u];
let _e469 = gl_FragCoord_1[1u];
let _e471 = gl_FragCoord_1;
let _e476 = vec4<f32>(_e464, (_e467 - _e469), _e471.z, _e471.w).xy;
let _e478 = given.uRes;
let _e482 = ((_e476 - (_e478 * 0.5f)) / vec2(_e467));
let _e484 = given.uSize;
let _e487 = (_e482 / vec2((0.5f + _e484)));
let _e489 = given.uWorld;
let _e490 = (_e489 > 0.5f);
phi_6370_ = _e487;
if _e490 {
param_325 = _e487;
let _e491 = worldStand_f((&param_325));
phi_6370_ = _e491;
}
let _e493 = phi_6370_;
param_326 = _e493;
let _e494 = render_f((&param_326));
let _e495 = max(_e494, vec3<f32>(0f, 0f, 0f));
phi_6371_ = _e495;
if _e490 {
param_327 = _e495;
param_328 = _e482;
let _e496 = worldColour_f((&param_327), (&param_328));
phi_6371_ = _e496;
}
let _e498 = phi_6371_;
param_329 = _e498;
let _e500 = given.uHue;
param_330 = _e500;
let _e501 = hueShift_f((&param_329), (&param_330));
param_331 = _e501;
let _e502 = grade_f((&param_331));
let _e504 = given.uTime;
param_332 = (_e476 + vec2((fract(_e504) * 91.7f)));
let _e509 = hash21_f((&param_332));
let _e514 = clamp((_e502 + vec3(((_e509 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e514.x, _e514.y, _e514.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
