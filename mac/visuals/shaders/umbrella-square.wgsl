const table_0: array<vec2<f32>, 4> = array<vec2<f32>, 4>(vec2<f32>(-0.7237f, 0.6901f), vec2<f32>(-0.9125f, 0.4091f), vec2<f32>(0.9553f, 0.2955f), vec2<f32>(0.4976f, 0.8674f));
struct UsD {
X: vec3<f32>,
N: vec3<f32>,
A: vec3<f32>,
up: f32,
under: f32,
ph: f32,
px: f32,
}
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
var<private> usG: f32;
var<private> usRoll: mat2x2<f32>;
var<private> usFoc: f32;
var<private> usPit: f32;
var<private> usRo: vec3<f32>;
var<private> usRd: vec3<f32>;
var<private> usB: bool;
var<private> usNt: f32;
var<private> usEdge: f32;
var<private> usMost: f32;
var<private> usDens: f32;
var<private> usMany: f32;
var<private> usPool: vec2<f32>;
var<private> usFile: f32;
var<private> usLo: vec3<f32>;
var<private> usHi: vec3<f32>;
var<private> usH: f32;
var<private> usPx: f32;
var<private> usL: vec3<f32>;
var<private> usRain: f32;
var<private> usSun: vec3<f32>;
var<private> usSnow: f32;
var<private> usDry: f32;
var<private> usWet: f32;
var<private> usS: vec3<f32>;
var<private> usSC: vec3<f32>;
var<private> usStone: f32;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e451 = (*p);
(*p) = fract((_e451 * vec2<f32>(105.354f, 406.228f)));
let _e454 = (*p);
let _e455 = (*p);
let _e458 = (*p);
(*p) = (_e458 + vec2(dot(_e454, (_e455 + vec2<f32>(47.04f, 47.04f)))));
let _e462 = (*p)[0u];
let _e464 = (*p)[1u];
return fract((_e462 * _e464));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e451 = (*c);
let _e459 = (*c)[2u];
let _e463 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e451.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e463)) * _e459);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e453 = (*c_1);
let _e458 = (*c_1);
let _e464 = (*c_1)[2u];
let _e466 = (*c_1)[1u];
let _e469 = mix(vec4<f32>(_e453.z, _e453.y, -1f, 0.6666667f), vec4<f32>(_e458.y, _e458.z, 0f, -0.33333334f), vec4(step(_e464, _e466)));
q = _e469;
let _e472 = (*c_1)[0u];
let _e477 = (*c_1)[0u];
let _e482 = q[0u];
let _e483 = (*c_1)[0u];
r = mix(vec4<f32>(_e469.x, _e469.y, _e469.w, _e472), vec4<f32>(_e477, _e469.y, _e469.z, _e469.x), vec4(step(_e482, _e483)));
let _e488 = r[0u];
let _e490 = r[3u];
let _e492 = r[1u];
let _e494 = (_e488 - min(_e490, _e492));
let _e496 = r[2u];
let _e497 = r[3u];
let _e498 = r[1u];
let _e505 = r[0u];
let _e508 = r[0u];
return vec3<f32>(abs((_e496 + ((_e497 - _e498) / ((6f * _e494) + 0.000001f)))), (_e494 / (_e505 + 0.000001f)), _e508);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_5194_: bool;
let _e455 = given.uCalm;
let _e456 = (_e455 <= 0f);
phi_5194_ = _e456;
if _e456 {
let _e458 = given.uPull;
phi_5194_ = (_e458 <= 0f);
}
let _e461 = phi_5194_;
if _e461 {
let _e462 = (*c_2);
return _e462;
}
let _e463 = (*c_2);
param = _e463;
let _e464 = gradeToHsv_f((&param));
h = _e464;
let _e466 = given.uArcMid;
let _e468 = given.uArcWide;
let _e470 = h[0u];
let _e478 = h[1u];
let _e481 = h[2u];
param_1 = vec3<f32>(fract((_e466 + (_e468 * sin((6.2831855f * (_e470 - 0.32f)))))), (_e478 * 0.9f), _e481);
let _e483 = gradeToRgb_f((&param_1));
let _e484 = (*c_2);
let _e486 = given.uPull;
(*c_2) = mix(_e484, _e483, vec3(_e486));
let _e489 = (*c_2);
let _e491 = (*c_2);
(*c_2) = mix(_e491, vec3(dot(_e489, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e455));
let _e495 = min(_e455, 0.5f);
let _e496 = (*c_2);
return ((_e496 * (1f - (0.2f * _e495))) + vec3((0.024f * _e495)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e452 = (*turn);
let _e453 = (_e452 * 6.2831855f);
let _e454 = cos(_e453);
let _e455 = (*c_3);
let _e457 = (*c_3);
let _e462 = (*c_3);
return (((_e455 * _e454) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e457) * sin(_e453))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e462)) * (1f - _e454)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e451 = (*c_4);
return dot(_e451, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_5706_: f32;
var phi_5707_: vec3<f32>;
var phi_5708_: f32;
let _e455 = (*c_5);
let _e459 = given.uTouch[0u];
(*c_5) = (min(_e455, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e459)));
let _e463 = (*c_5);
let _e466 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e463, vec3((1f + (select(1.1f, 0.7f, (_e466 < 0f)) * _e466)))), vec3<f32>(0f, 0f, 0f));
let _e474 = (*c_5);
param_2 = _e474;
let _e475 = worldLight_f((&param_2));
let _e478 = given.uTouch[3u];
phi_5706_ = _e475;
if (_e478 > 0f) {
let _e480 = (*c_5);
(*c_5) = max((_e480 + vec3((_e478 * (1f - (2f * min(_e475, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e488 = (*c_5);
param_3 = _e488;
let _e489 = worldLight_f((&param_3));
phi_5706_ = _e489;
}
let _e491 = phi_5706_;
let _e493 = given.uToned;
if (_e493 > 0f) {
let _e495 = clamp(_e491, 0f, 1f);
if (_e495 < 0.5f) {
let _e499 = given.uTones[0i];
let _e502 = given.uTones[1i];
phi_5707_ = mix(_e499, _e502, vec3(smoothstep(0f, 0.5f, _e495)));
} else {
let _e508 = given.uTones[1i];
let _e511 = given.uTones[2i];
phi_5707_ = mix(_e508, _e511, vec3(smoothstep(0.5f, 1f, _e495)));
}
let _e516 = phi_5707_;
let _e517 = (*c_5);
(*c_5) = mix(_e517, _e516, vec3(_e493));
}
let _e520 = (*c_5);
param_4 = _e520;
let _e521 = worldLight_f((&param_4));
let _e523 = (*c_5);
let _e526 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e521), _e523, vec3((1f + (select(1.2f, 1f, (_e526 < 0f)) * _e526)))), vec3<f32>(0f, 0f, 0f));
let _e536 = given.uMist[3u];
if (_e536 > 0f) {
let _e539 = (*p_1)[1u];
let _e541 = clamp((0.5f + _e539), 0f, 1f);
let _e543 = given.uMistFrom;
if (_e543 < 0f) {
phi_5708_ = mix(1f, (1f - _e541), -(_e543));
} else {
phi_5708_ = mix(1f, _e541, _e543);
}
let _e550 = phi_5708_;
let _e551 = (*c_5);
let _e553 = given.uMist;
(*c_5) = mix(_e551, _e553.xyz, vec3(clamp((_e536 * mix(1f, (1.4f * _e550), abs(_e543))), 0f, 1f)));
}
let _e562 = (*c_5);
let _e564 = given.uEdge;
let _e565 = (*p_1);
return (_e562 * (1f - (_e564 * smoothstep(0.3f, 1.05f, length((_e565 * vec2<f32>(0.8f, 1.1f)))))));
}
fn screenOf_f(light: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e451 = (*light);
(*light) = max(_e451, vec3<f32>(0f, 0f, 0f));
let _e453 = (*light);
let _e454 = (*light);
let _e458 = (*light);
(*light) = ((_e453 * (vec3<f32>(1f, 1f, 1f) + (_e454 * 0.18f))) / (vec3<f32>(1f, 1f, 1f) + _e458));
let _e461 = (*light);
return pow(_e461, vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn usBell_f(x: ptr<function, f32>) -> f32 {
let _e451 = (*x);
let _e453 = (*x);
return exp((-(_e451) * _e453));
}
fn hash11_f(n: ptr<function, f32>) -> f32 {
let _e451 = (*n);
return fract((sin((_e451 * 127.1f)) * 43758.547f));
}
fn noise_f(p_2: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_5: vec2<f32>;
var param_6: vec2<f32>;
var param_7: vec2<f32>;
var param_8: vec2<f32>;
let _e456 = (*p_2);
let _e457 = floor(_e456);
let _e458 = (*p_2);
let _e459 = fract(_e458);
f = ((_e459 * _e459) * (vec2<f32>(3f, 3f) - (_e459 * 2f)));
param_5 = _e457;
let _e464 = hash21_f((&param_5));
param_6 = (_e457 + vec2<f32>(1f, 0f));
let _e466 = hash21_f((&param_6));
let _e468 = f[0u];
param_7 = (_e457 + vec2<f32>(0f, 1f));
let _e471 = hash21_f((&param_7));
param_8 = (_e457 + vec2<f32>(1f, 1f));
let _e473 = hash21_f((&param_8));
let _e474 = f[0u];
let _e477 = f[1u];
return mix(mix(_e464, _e466, _e468), mix(_e471, _e473, _e474), _e477);
}
fn usV_f(x_1: ptr<function, f32>) -> f32 {
let _e451 = (*x_1);
let _e452 = usG;
return clamp((_e451 * _e452), 0f, 1f);
}
fn usSq_f(x_2: ptr<function, f32>) -> f32 {
let _e451 = (*x_2);
let _e452 = (*x_2);
return (_e451 * _e452);
}
fn usSky_f(r_1: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e452 = (*r_1)[1u];
(*r_1)[1u] = abs(_e452);
let _e454 = (*r_1);
let _e456 = clamp(dot(_e454, vec3<f32>(-0.5313824f, 0.59901285f, 0.59901285f)), 0f, 1f);
let _e457 = usLo;
let _e458 = (*r_1)[1u];
let _e462 = usHi;
return ((_e457 * (0.55f + (0.45f * _e458))) + (_e462 * (pow(_e456, 7f) + (0.3f * _e456))));
}
fn usT_f(a: ptr<function, f32>, b: ptr<function, f32>, x_3: ptr<function, f32>) -> f32 {
let _e453 = (*x_3);
let _e454 = (*a);
let _e456 = (*b);
let _e457 = (*a);
(*x_3) = clamp(((_e453 - _e454) / (_e456 - _e457)), 0f, 1f);
let _e461 = (*x_3);
let _e462 = (*x_3);
let _e464 = (*x_3);
return ((_e461 * _e462) * (3f - (2f * _e464)));
}
fn usCloth_f(o: ptr<function, UsD>, c_6: ptr<function, vec2<f32>>, hgt: ptr<function, f32>, R: ptr<function, f32>, silk: ptr<function, vec3<f32>>, h_1: ptr<function, vec4<f32>>, shop: ptr<function, vec3<f32>>, thru: ptr<function, f32>) -> vec3<f32> {
var N: vec3<f32>;
var param_9: f32;
var param_10: f32;
var param_11: f32;
var param_12: f32;
var param_13: f32;
var param_14: f32;
var param_15: f32;
var param_16: f32;
var param_17: f32;
var param_18: vec3<f32>;
var param_19: f32;
var param_20: f32;
var param_21: f32;
var param_22: f32;
var param_23: f32;
var param_24: f32;
var param_25: f32;
var param_26: vec2<f32>;
var param_27: f32;
var param_28: f32;
var param_29: f32;
var param_30: f32;
var param_31: f32;
var param_32: f32;
let _e484 = (*o).A;
let _e486 = (*o).X;
let _e488 = (*o).N;
let _e491 = (_e486 - (_e484 * dot(_e486, _e484)));
let _e492 = length(_e491);
let _e494 = (*o).ph;
let _e496 = (fract(_e494) - 0.5f);
let _e497 = (*R);
let _e498 = (_e492 / _e497);
let _e500 = (*o).px;
let _e506 = (_e491 / vec3(max(_e492, 0.0001f)));
let _e507 = cross(_e506, _e484);
N = normalize((_e488 + ((((_e507 * _e496) * 0.7853982f) * 1.9f) * max(length(cross(_e488, _e484)), 0.2f))));
let _e515 = (*o).under;
if (_e515 > 0.5f) {
let _e517 = N;
N = -(_e517);
}
let _e520 = (0.5f - abs(_e496));
param_9 = 0.008f;
param_10 = (0.012f + _e500);
param_11 = ((_e520 * 0.7853982f) * _e492);
let _e525 = usT_f((&param_9), (&param_10), (&param_11));
param_12 = 0.03f;
param_13 = 0.2f;
param_14 = _e498;
let _e527 = usT_f((&param_12), (&param_13), (&param_14));
let _e528 = ((1f - _e525) * _e527);
let _e529 = (*R);
param_15 = ((0.03f * _e529) + _e500);
param_16 = 0f;
let _e533 = (*o).up;
param_17 = _e533;
let _e534 = usT_f((&param_15), (&param_16), (&param_17));
let _e535 = usRd;
let _e536 = N;
let _e537 = reflect(_e535, _e536);
param_18 = _e537;
let _e538 = usSky_f((&param_18));
let _e539 = usRd;
let _e541 = N;
let _e548 = usL;
let _e549 = dot(_e541, _e548);
let _e550 = usRain;
let _e552 = (0.25f + (0.75f * _e550));
let _e554 = clamp(dot(_e541, vec3<f32>(-0.53f, 0.6f, 0.6f)), 0f, 1f);
let _e555 = (*silk);
let _e556 = usLo;
let _e558 = N[1u];
let _e562 = usHi;
let _e571 = (*h_1)[0u];
let _e576 = usHi;
param_19 = _e554;
let _e579 = usSq_f((&param_19));
param_20 = _e579;
let _e580 = usSq_f((&param_20));
let _e584 = usNt;
let _e588 = (*h_1)[1u];
let _e592 = usSun;
let _e593 = (*shop);
let _e594 = (_e592 * _e593);
let _e596 = usPool[0u];
let _e598 = usPool[1u];
let _e602 = (*c_6)[0u];
let _e603 = (*hgt);
let _e605 = (*c_6)[1u];
let _e607 = ((vec3<f32>(_e596, 5.5f, _e598) - _e486) - vec3<f32>(_e602, _e603, _e605));
let _e608 = dot(_e607, _e607);
let _e611 = (_e607 / vec3(sqrt(_e608)));
let _e612 = (*silk);
let _e614 = max(_e549, 0f);
let _e616 = usL;
let _e624 = usRd;
let _e626 = N;
param_21 = (1f - clamp(dot(-(_e624), _e626), 0f, 1f));
let _e630 = usSq_f((&param_21));
let _e638 = usNt;
let _e646 = ((((vec3<f32>(1f, 0.74f, 0.42f) * _e638) * 12f) / vec3((4f + _e608))) * exp((-0.03f * _e608)));
let _e647 = (*silk);
let _e648 = N;
let _e661 = (*silk);
let _e662 = (*thru);
let _e664 = usLo;
let _e666 = usHi;
let _e681 = usL;
let _e688 = given.uKeys;
param_22 = _e688;
let _e689 = usV_f((&param_22));
let _e696 = usL;
param_23 = 0f;
param_24 = 0.8f;
param_25 = dot(_e506, _e696);
let _e698 = usT_f((&param_23), (&param_24), (&param_25));
let _e702 = (*silk);
let _e704 = usHi;
let _e710 = (*o).under;
let _e714 = usSnow;
let _e715 = (*o).under;
let _e718 = N[1u];
let _e721 = (*h_1);
param_26 = ((_e486.xz * 7f) + (_e721.xy * 30f));
let _e725 = noise_f((&param_26));
param_27 = 0.62f;
param_28 = 0.9f;
param_29 = ((_e718 + (0.25f * _e725)) - (0.28f * _e498));
let _e730 = usT_f((&param_27), (&param_28), (&param_29));
let _e732 = usLo;
let _e733 = usHi;
let _e737 = N[1u];
let _e748 = usLo;
let _e752 = (*R);
param_30 = (0.045f + (_e500 / _e752));
param_31 = 0.03f;
param_32 = _e498;
let _e755 = usT_f((&param_30), (&param_31), (&param_32));
let _e756 = (*o).under;
return mix(mix((((((((((_e555 * ((_e556 * (0.55f + (0.5f * _e558))) + (_e562 * (0.25f + (0.75f * _e554))))) + (((_e538 * (0.03f + (0.8f * pow((1f - clamp(dot(-(_e539), _e541), 0f, 1f)), 3f)))) * _e552) * (0.6f + (0.6f * _e571)))) + (((((((_e576 * _e552) * 0.22f) * _e580) * _e554) * _e554) * (1f - _e584)) * (0.5f + _e588))) + (_e594 * (((_e612 * 1.1f) * _e614) + vec3((((0.5f * pow(clamp(dot(_e537, _e616), 0f, 1f), 12f)) + ((0.1f * clamp((_e549 + 0.2f), 0f, 1f)) * _e630)) * _e552))))) + ((_e646 * (((_e647 * max(dot(_e648, _e611), 0f)) * 1.3f) + vec3(((0.14f * pow(clamp(dot(_e537, _e611), 0f, 1f), 14f)) * _e552)))) + (((_e661 * _e662) * ((_e646 + _e664) + (_e666 * 0.5f))) * 0.3f))) * (1f - (0.5f * _e528))) + (((((_e538 + _e594) * 0.1f) * _e528) * (0.5f + ((0.5f * sign(_e496)) * dot(_e507, _e681)))) + (((vec3<f32>(1f, 0.85f, 0.6f) * _e528) * _e689) * 0.6f))) + (((((_e538 * 0.15f) + ((_e594 * 1.5f) * _e698)) * _e552) + ((_e702 * 0.6f) * (_e704 + _e646))) * _e534)) * (1f - (0.7f * _e710))), (((((_e732 + (_e733 * 0.5f)) * 0.75f) * (0.5f + (0.5f * _e737))) + ((_e594 * _e614) * 0.8f)) + (_e646 * 0.5f)), vec3(((_e714 * (1f - _e715)) * _e730))), ((_e748 * 0.2f) + (_e538 * 0.3f)), vec3((_e755 * (1f - _e756))));
}
fn pal_f(t: ptr<function, f32>, a_1: ptr<function, vec3<f32>>, b_1: ptr<function, vec3<f32>>, c_7: ptr<function, vec3<f32>>, d: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e455 = (*a_1);
let _e456 = (*b_1);
let _e457 = (*c_7);
let _e458 = (*t);
let _e460 = (*d);
return (_e455 + (_e456 * cos((((_e457 * _e458) + _e460) * 6.2831855f))));
}
fn usHold_f(k: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e451 = (*k);
let _e453 = (*k)[0u];
let _e455 = (*k)[1u];
let _e457 = (*k)[2u];
return (_e451 / vec3(max(max(_e453, max(_e455, _e457)), 0.05f)));
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_345_: bool;
var phi_352_: bool;
var phi_359_: bool;
let _e452 = (*uv)[0u];
let _e453 = (_e452 < 0f);
phi_345_ = _e453;
if !(_e453) {
let _e455 = (*uv)[0u];
phi_345_ = (_e455 > 1f);
}
let _e458 = phi_345_;
phi_352_ = _e458;
if !(_e458) {
let _e461 = (*uv)[1u];
phi_352_ = (_e461 < 0f);
}
let _e464 = phi_352_;
phi_359_ = _e464;
if !(_e464) {
let _e467 = (*uv)[1u];
phi_359_ = (_e467 > 1f);
}
let _e470 = phi_359_;
if _e470 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e471 = (*uv);
let _e472 = textureSample(uMapT, uMapS, _e471);
return _e472;
}
fn usMap_f(c_8: ptr<function, vec2<f32>>) -> vec4<f32> {
var param_33: vec2<f32>;
let _e453 = (*c_8)[0u];
let _e455 = (*c_8)[1u];
let _e460 = (*c_8)[1u];
param_33 = vec2<f32>((0.5f + (_e453 / (19f + (0.5f * _e455)))), (0.46f - (_e460 * 0.05263158f)));
let _e464 = piece_f((&param_33));
return _e464;
}
fn usSilk_f(h_2: ptr<function, vec4<f32>>, c_9: ptr<function, vec2<f32>>) -> vec3<f32> {
var m: vec4<f32>;
var param_34: vec2<f32>;
var param_35: f32;
var param_36: f32;
var param_37: f32;
var param_38: f32;
var param_39: vec3<f32>;
var param_40: f32;
var param_41: vec3<f32>;
var param_42: vec3<f32>;
var param_43: vec3<f32>;
var param_44: vec3<f32>;
var phi_5374_: vec3<f32>;
let _e464 = (*c_9);
param_34 = _e464;
let _e465 = usMap_f((&param_34));
m = _e465;
param_35 = 0.35f;
param_36 = 1f;
let _e467 = (*h_2)[3u];
param_37 = _e467;
let _e468 = usT_f((&param_35), (&param_36), (&param_37));
let _e472 = m[3u];
param_38 = _e472;
let _e473 = usV_f((&param_38));
param_39 = _e465.xyz;
let _e475 = usHold_f((&param_39));
let _e476 = usNt;
let _e479 = (mix(vec3<f32>(0.008f, 0.009f, 0.012f), vec3<f32>(0.03f, 0.037f, 0.05f), vec3(_e468)) * (1f - (0.45f * _e476)));
let _e481 = usNt;
let _e489 = (*h_2)[3u];
param_40 = _e489;
param_41 = vec3<f32>(0.42f, 0.3f, 0.26f);
param_42 = vec3<f32>(0.4f, 0.28f, 0.24f);
param_43 = vec3<f32>(1f, 1f, 1f);
param_44 = vec3<f32>(0f, 0.18f, 0.42f);
let _e490 = pal_f((&param_40), (&param_41), (&param_42), (&param_43), (&param_44));
let _e495 = given.uOwn[4i];
let _e498 = mix(mix(_e479, ((_e479 * 0.6f) + ((_e475 * mix(0.034f, 0.02f, _e481)) * _e475)), vec3((0.7f * _e473))), ((_e490 * _e490) * 1.2f), vec3(clamp(_e495, 0f, 1f)));
let _e501 = given.uOwn[7i];
let _e503 = clamp((2f * _e501), 0f, 1f);
phi_5374_ = _e498;
if (_e503 > 0f) {
let _e505 = (*h_2)[3u];
let _e508 = (*h_2)[0u];
let _e515 = given.uKind[i32((fract(((_e505 * 7.3f) + _e508)) * 4.99f))];
let _e517 = (*h_2)[0u];
phi_5374_ = mix(_e498, (((_e515 * _e515) * (0.75f + (0.35f * _e517))) * (1f + (0.5f * _e473))), vec3((_e503 * 0.94f)));
}
let _e528 = phi_5374_;
let _e529 = (*h_2)[3u];
return mix(_e528, ((vec3<f32>(0.62f, 0.6f, 0.55f) * (0.8f + (0.2f * _e529))) * mix(vec3<f32>(1f, 1f, 1f), _e475, vec3((0.35f * _e473)))), vec3(clamp(-(_e495), 0f, 1f)));
}
fn usSurf_f(q_1: ptr<function, vec2<f32>>) -> f32 {
var param_45: vec2<f32>;
let _e452 = (*q_1);
let _e455 = (*q_1);
let _e459 = given.uTime;
let _e467 = (*q_1);
param_45 = ((_e467 * 0.7f) + vec2<f32>(0f, (_e459 * 0.05f)));
let _e472 = noise_f((&param_45));
let _e480 = given.uLow;
return ((((dot(_e452, vec2<f32>(0.6f, 0.8f)) - 3.6f) + (0.7f * sin(((dot(_e455, vec2<f32>(0.8f, -0.6f)) * 0.55f) + (0.6f * sin((_e459 * 0.07f))))))) + (0.5f * (_e472 - 0.5f))) + ((0.45f * sin((_e459 * 0.31f))) * (1f + _e480)));
}
fn hash22_f(p_3: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_46: vec2<f32>;
var param_47: vec2<f32>;
let _e453 = (*p_3);
param_46 = _e453;
let _e454 = hash21_f((&param_46));
let _e455 = (*p_3);
param_47 = ((_e455 + vec2(_e454)) + vec2<f32>(17.3f, 17.3f));
let _e459 = hash21_f((&param_47));
return vec2<f32>(_e454, _e459);
}
fn rot_f(a_2: ptr<function, f32>) -> mat2x2<f32> {
let _e451 = (*a_2);
let _e452 = cos(_e451);
let _e453 = (*a_2);
let _e454 = sin(_e453);
return mat2x2<f32>(vec2<f32>(_e452, -(_e454)), vec2<f32>(_e454, _e452));
}
fn usGround_f(q_2: ptr<function, vec2<f32>>, tg: ptr<function, f32>, mir: ptr<function, f32>, mcol: ptr<function, vec3<f32>>, foot: ptr<function, f32>, shade: ptr<function, f32>, shop_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var rq: vec2<f32>;
var param_48: f32;
var param_49: f32;
var param_50: f32;
var param_51: f32;
var param_52: f32;
var param_53: f32;
var param_54: f32;
var g: vec2<f32>;
var param_55: f32;
var h_3: vec2<f32>;
var param_56: vec2<f32>;
var bd: vec2<f32>;
var param_57: f32;
var param_58: f32;
var param_59: f32;
var param_60: vec2<f32>;
var param_61: vec2<f32>;
var param_62: vec2<f32>;
var param_63: f32;
var param_64: f32;
var param_65: f32;
var nn: vec2<f32>;
var param_66: vec2<f32>;
var param_67: vec2<f32>;
var param_68: f32;
var param_69: f32;
var param_70: f32;
var param_71: f32;
var param_72: vec3<f32>;
var r1_: vec3<f32>;
var param_73: f32;
var param_74: f32;
var param_75: f32;
var param_76: f32;
var param_77: f32;
var param_78: f32;
var param_79: f32;
var param_80: f32;
var param_81: f32;
var m_1: vec4<f32>;
var param_82: vec2<f32>;
var param_83: vec3<f32>;
var param_84: f32;
var param_85: vec2<f32>;
var param_86: vec2<f32>;
var param_87: f32;
var param_88: f32;
var param_89: f32;
var param_90: f32;
var tf: vec2<f32>;
var tw: vec2<f32>;
var param_91: vec3<f32>;
var param_92: vec3<f32>;
var param_93: f32;
var param_94: f32;
var param_95: f32;
var param_96: vec2<f32>;
var param_97: f32;
var param_98: f32;
var param_99: f32;
var param_100: vec2<f32>;
var param_101: vec2<f32>;
var param_102: vec2<f32>;
var param_103: f32;
var param_104: f32;
var param_105: f32;
var param_106: f32;
var param_107: f32;
var param_108: f32;
var param_109: f32;
var param_110: f32;
var param_111: f32;
var param_112: f32;
var param_113: f32;
var param_114: f32;
var param_115: f32;
var param_116: f32;
var param_117: f32;
var param_118: f32;
var param_119: f32;
var param_120: f32;
var param_121: f32;
var param_122: f32;
var param_123: f32;
var param_124: f32;
var param_125: f32;
var param_126: f32;
var param_127: f32;
var param_128: f32;
var param_129: f32;
var param_130: vec2<f32>;
var param_131: vec2<f32>;
var param_132: f32;
var param_133: f32;
var param_134: f32;
var param_135: f32;
var param_136: f32;
var param_137: f32;
var param_138: f32;
var param_139: f32;
var param_140: f32;
var phi_5378_: vec2<f32>;
var phi_5388_: f32;
var phi_5381_: f32;
var phi_5382_: vec3<f32>;
var phi_5383_: vec3<f32>;
var phi_5389_: f32;
var phi_5384_: vec3<f32>;
var phi_5392_: f32;
var phi_5393_: f32;
var phi_5403_: f32;
let _e559 = (*tg);
let _e560 = usPx;
let _e563 = usRd[1u];
let _e566 = ((_e559 * _e560) / max(-(_e563), 0.2f));
let _e567 = usB;
let _e570 = (*q_2);
let _e571 = (_e570 - select(vec2<f32>(15f, -5f), vec2<f32>(6f, -22f), vec2(_e567)));
rq = _e571;
let _e573 = usB;
let _e574 = select(17f, 28.6f, _e573);
let _e575 = (length(_e571) - _e574);
let _e578 = abs(_e575);
param_48 = (1.16f + _e566);
param_49 = (1.16f - _e566);
param_50 = _e578;
let _e579 = usT_f((&param_48), (&param_49), (&param_50));
let _e582 = given.uOwn[6i];
let _e583 = (-2f * _e582);
let _e584 = clamp(_e583, 0f, 1f);
let _e585 = max(_e582, 0f);
param_51 = 0f;
param_52 = 0.6f;
param_53 = _e585;
let _e586 = usT_f((&param_51), (&param_52), (&param_53));
let _e587 = max(_e584, _e586);
let _e588 = (1f - _e587);
if ((_e578 < 1.16f) && (_e587 < 0.5f)) {
let _e594 = rq[1u];
let _e596 = rq[0u];
phi_5378_ = vec2<f32>((atan2(_e594, -(_e596)) * _e574), _e575);
} else {
param_54 = 0.5f;
let _e601 = rot_f((&param_54));
let _e602 = (*q_2);
phi_5378_ = (_e601 * _e602);
}
let _e605 = phi_5378_;
g = (_e605 * vec2<f32>(2f, 3.448276f));
let _e608 = g[1u];
let _e609 = floor(_e608);
let _e615 = g[1u];
param_55 = (floor(_e615) * 1.7f);
let _e618 = hash11_f((&param_55));
let _e622 = g[0u];
g[0u] = (_e622 + ((0.5f * (_e609 - (floor((_e609 / 2f)) * 2f))) + (0.3f * _e618)));
let _e624 = g;
let _e625 = floor(_e624);
let _e627 = ((_e624 - _e625) - vec2<f32>(0.5f, 0.5f));
param_56 = (_e625 + vec2<f32>(7f, 7f));
let _e630 = hash22_f((&param_56));
h_3 = _e630;
bd = (vec2<f32>(0.25f, 0.145f) - abs((_e627 * vec2<f32>(0.5f, 0.29f))));
let _e635 = bd[0u];
let _e637 = bd[1u];
param_57 = -0.004f;
param_58 = (0.04f + _e566);
param_59 = min(_e635, _e637);
let _e639 = usT_f((&param_57), (&param_58), (&param_59));
let _e642 = clamp((1.3f - (_e566 * 9f)), 0f, 1f);
let _e643 = mix(0.8f, _e639, _e642);
phi_5388_ = _e643;
phi_5381_ = _e642;
if (_e587 > 0f) {
phi_5388_ = mix(_e643, 0.9f, _e587);
phi_5381_ = (_e642 * _e588);
}
let _e648 = phi_5388_;
let _e650 = phi_5381_;
let _e651 = (*q_2);
param_60 = ((_e651 * 0.42f) + vec2<f32>(3f, 3f));
let _e654 = noise_f((&param_60));
let _e655 = (*q_2);
param_61 = (_e655 * 2.3f);
let _e657 = noise_f((&param_61));
let _e658 = (*q_2);
param_62 = (_e658 * 17f);
let _e660 = noise_f((&param_62));
let _e664 = given.uLow;
let _e666 = usG;
param_63 = 0.5f;
param_64 = 0.58f;
param_65 = (((_e654 + (0.14f * _e657)) + ((0.1f * _e664) * _e666)) - 0.07f);
let _e670 = usT_f((&param_63), (&param_64), (&param_65));
let _e674 = usRain;
let _e676 = (((_e670 * (1f - ((_e579 * _e588) * 0.7f))) * _e674) * _e588);
let _e688 = usSnow;
let _e693 = given.uTone;
nn = (((((((_e630 - vec2<f32>(0.5f, 0.5f)) * 0.14f) * (1f - (0.9f * _e587))) + ((_e627 * 0.16f) * _e650)) * (1f - (0.9f * _e676))) * (1f - (0.8f * _e688))) * mix(1.3f, 0.7f, _e693));
let _e696 = (*q_2);
let _e697 = (_e696 * 1.4f);
let _e698 = floor(_e697);
let _e700 = given.uTime;
param_66 = (_e698 + vec2<f32>(2f, 2f));
let _e703 = hash21_f((&param_66));
let _e704 = ((_e700 * 0.6f) + _e703);
let _e705 = floor(_e704);
let _e706 = (_e704 - _e705);
param_67 = (_e698 + (vec2<f32>(1.3f, 0.7f) * (_e705 - (floor((_e705 / 64f)) * 64f))));
let _e715 = hash22_f((&param_67));
param_68 = 0f;
param_69 = 0.15f;
param_70 = _e706;
let _e728 = usT_f((&param_68), (&param_69), (&param_70));
let _e731 = given.uTexture;
param_71 = _e731;
let _e732 = usV_f((&param_71));
let _e736 = usRain;
let _e743 = nn;
nn = (_e743 + (vec2<f32>(0.4f, -0.9f) * ((0.1f * ((((sin((clamp((((length((((_e697 - _e698) - vec2<f32>(0.35f, 0.35f)) - (_e715 * 0.3f))) - (0.33f * _e706)) * 5.5555553f) + 0.5f), 0f, 1f) * 6.2831855f)) * (1f - _e706)) * _e728) * (0.3f + (1.7f * _e732))) * _e736)) * (0.5f + (0.5f * _e676)))));
let _e746 = nn[0u];
let _e748 = nn[1u];
let _e750 = normalize(vec3<f32>(_e746, 1f, _e748));
let _e751 = usRd;
param_72 = reflect(_e751, _e750);
let _e753 = usSky_f((&param_72));
let _e755 = usRd[0u];
let _e756 = nn[0u];
let _e758 = usRd[1u];
let _e761 = usRd[1u];
let _e764 = usRd[2u];
let _e765 = nn[1u];
let _e767 = usRd[1u];
r1_ = vec3<f32>((_e755 - ((0.5f * _e756) * _e758)), -(_e761), (_e764 - ((0.5f * _e765) * _e767)));
let _e772 = (*q_2)[1u];
let _e775 = r1_[2u];
let _e777 = ((15f - _e772) / max(_e775, 0.15f));
let _e779 = (*q_2)[0u];
let _e781 = r1_[0u];
let _e783 = (_e779 + (_e781 * _e777));
let _e785 = r1_[1u];
param_73 = -2.2f;
param_74 = -1.2f;
param_75 = _e783;
let _e787 = usT_f((&param_73), (&param_74), (&param_75));
param_76 = 5f;
param_77 = 6f;
param_78 = _e783;
let _e790 = usT_f((&param_76), (&param_77), (&param_78));
let _e794 = (((12f + (8f * _e787)) - (5f * _e790)) + (1.5f * _e657));
let _e795 = usLo;
param_79 = (_e794 + 1.2f);
param_80 = (_e794 - 1.2f);
param_81 = (_e785 * _e777);
let _e799 = usT_f((&param_79), (&param_80), (&param_81));
let _e802 = mix(_e753, (_e795 * 0.5f), vec3((0.75f * _e799)));
let _e803 = (*q_2);
param_82 = _e803;
let _e804 = usMap_f((&param_82));
m_1 = _e804;
param_83 = _e804.xyz;
let _e806 = usHold_f((&param_83));
let _e809 = m_1[3u];
param_84 = _e809;
let _e810 = usV_f((&param_84));
let _e813 = mix(vec3<f32>(1f, 1f, 1f), (_e806 * 1.15f), vec3((0.5f * _e810)));
let _e815 = h_3[0u];
let _e821 = (0.3f * _e657);
let _e824 = h_3[0u];
let _e831 = usDry;
let _e833 = mix(((mix(vec3<f32>(0.085f, 0.083f, 0.085f), vec3<f32>(0.15f, 0.145f, 0.14f), vec3(_e815)) * (0.8f + (0.4f * _e660))) * (0.85f + _e821)), ((vec3<f32>(0.36f, 0.32f, 0.27f) * (0.75f + (0.35f * _e824))) * (0.85f + (0.25f * _e660))), vec3(_e831));
let _e834 = (_e584 > 0f);
phi_5382_ = _e833;
if _e834 {
let _e835 = (*q_2);
let _e841 = sin(((dot(_e835, vec2<f32>(4.2f, 6.1f)) + (3f * _e657)) + (5f * _e654)));
let _e842 = (*q_2);
param_85 = ((_e842 * 1.1f) + vec2<f32>(5f, 5f));
let _e845 = noise_f((&param_85));
let _e846 = usB;
let _e850 = (*q_2);
param_86 = ((_e850 * 19f) + vec2<f32>(7f, 7f));
let _e853 = noise_f((&param_86));
param_87 = 0.3f;
param_88 = 0.1f;
param_89 = _e566;
let _e859 = usT_f((&param_87), (&param_88), (&param_89));
let _e861 = nn;
nn = (_e861 + ((((vec2<f32>(0.05f, 0.07f) * _e841) + ((vec2<f32>(_e660, _e853) - vec2<f32>(0.5f, 0.5f)) * 0.16f)) * (_e584 * select(1f, 0.3f, _e846))) * _e859));
phi_5382_ = mix(_e833, (vec3<f32>(0.5f, 0.41f, 0.28f) * (((0.8f + (0.2f * _e845)) + (0.14f * _e660)) + (0.05f * _e841))), vec3(_e584));
}
let _e873 = phi_5382_;
let _e874 = (_e585 > 0f);
phi_5383_ = _e873;
if _e874 {
param_90 = 0.5f;
let _e875 = rot_f((&param_90));
let _e876 = (*q_2);
let _e878 = ((_e875 * _e876) * vec2<f32>(0.58823526f, 0.58823526f));
tf = ((abs((fract(_e878) - vec2<f32>(0.5f, 0.5f))) - vec2<f32>(0.25f, 0.25f)) * 2f);
let _e884 = fwidth(_e878);
tw = ((_e884 * 0.8f) + vec2<f32>(0.002f, 0.002f));
let _e888 = tw[0u];
let _e890 = tw[0u];
let _e892 = tf[0u];
let _e894 = smoothstep(-(_e888), _e890, (_e892 * 0.5f));
let _e896 = tw[1u];
let _e898 = tw[1u];
let _e900 = tf[1u];
let _e902 = smoothstep(-(_e896), _e898, (_e900 * 0.5f));
let _e909 = given.uKind[0i];
param_91 = _e909;
let _e910 = usHold_f((&param_91));
let _e913 = given.uKind[1i];
param_92 = _e913;
let _e914 = usHold_f((&param_92));
param_93 = 0f;
param_94 = 0.7f;
param_95 = _e585;
let _e929 = usT_f((&param_93), (&param_94), (&param_95));
phi_5383_ = mix(_e873, ((mix((((_e910 * 0.035f) * _e910) + vec3<f32>(0.008f, 0.008f, 0.008f)), (mix(vec3<f32>(1f, 1f, 1f), (_e914 * _e914), vec3<f32>(0.6f, 0.6f, 0.6f)) * 0.5f), vec3(((_e894 + _e902) - ((2f * _e894) * _e902)))) * (0.85f + (0.15f * _e660))) * (0.9f + (0.2f * _e657))), vec3(_e929));
}
let _e933 = phi_5383_;
let _e935 = clamp((_e583 - 1f), 0f, 1f);
phi_5389_ = 0f;
phi_5384_ = _e933;
if (_e935 > 0f) {
let _e937 = (*q_2);
param_96 = _e937;
let _e938 = usSurf_f((&param_96));
param_97 = -1.6f;
param_98 = -0.1f;
param_99 = _e938;
let _e939 = usT_f((&param_97), (&param_98), (&param_99));
let _e940 = (_e939 * _e935);
let _e944 = (*q_2);
param_100 = ((_e944 * vec2<f32>(2.1f, 1.7f)) + vec2((_e700 * 0.06f)));
let _e949 = noise_f((&param_100));
let _e951 = (_e938 + (0.35f * _e949));
let _e952 = (*q_2);
param_101 = ((_e952 * 4.3f) + vec2<f32>((_e700 * 0.05f), 0f));
let _e957 = noise_f((&param_101));
let _e958 = (*q_2);
param_102 = (_e958 * 11f);
let _e960 = noise_f((&param_102));
let _e962 = (_e957 + (0.5f * _e960));
param_103 = 0.35f;
param_104 = 0f;
param_105 = abs((_e951 - 0.12f));
let _e965 = usT_f((&param_103), (&param_104), (&param_105));
param_106 = 0.45f;
param_107 = 0.95f;
param_108 = (_e962 + 0.35f);
let _e967 = usT_f((&param_106), (&param_107), (&param_108));
param_109 = 0.25f;
param_110 = 0f;
param_111 = abs((fract(((_e951 * 0.42f) - (_e700 * 0.045f))) - 0.5f));
let _e975 = usT_f((&param_109), (&param_110), (&param_111));
param_112 = 0.75f;
param_113 = 1.1f;
param_114 = _e962;
let _e977 = usT_f((&param_112), (&param_113), (&param_114));
param_115 = 0f;
param_116 = 0.6f;
param_117 = _e938;
let _e979 = usT_f((&param_115), (&param_116), (&param_117));
param_118 = 7f;
param_119 = 2f;
param_120 = _e938;
let _e981 = usT_f((&param_118), (&param_119), (&param_120));
param_121 = 0f;
param_122 = 4.5f;
param_123 = _e938;
let _e988 = usT_f((&param_121), (&param_122), (&param_123));
param_124 = -0.02f;
param_125 = 0.25f;
param_126 = _e938;
let _e991 = usT_f((&param_124), (&param_125), (&param_126));
param_127 = 0f;
param_128 = 0.3f;
param_129 = _e938;
let _e995 = usT_f((&param_127), (&param_128), (&param_129));
let _e998 = (*q_2);
param_130 = ((_e998 * 2.6f) + vec2((_e700 * 0.2f)));
let _e1003 = noise_f((&param_130));
let _e1004 = (*q_2);
param_131 = ((_e1004 * 2.9f) - vec2((_e700 * 0.17f)));
let _e1009 = noise_f((&param_131));
let _e1013 = nn;
nn = (_e1013 + ((vec2<f32>(_e1003, _e1009) - vec2<f32>(0.5f, 0.5f)) * ((_e935 * _e995) * 0.1f)));
phi_5389_ = _e940;
phi_5384_ = mix(mix(mix(_e933, (_e933 * vec3<f32>(0.55f, 0.56f, 0.6f)), vec3(_e940)), mix(vec3<f32>(0.13f, 0.3f, 0.3f), vec3<f32>(0.012f, 0.07f, 0.1f), vec3(_e988)), vec3((_e935 * _e991))), vec3<f32>(0.86f, 0.86f, 0.86f), vec3(clamp((((_e965 * _e967) + ((((0.75f * _e975) * _e977) * _e979) * _e981)) * (_e935 * step(0f, (_e951 + 0.3f)))), 0f, 1f)));
}
let _e1019 = phi_5389_;
let _e1021 = phi_5384_;
let _e1025 = usSnow;
param_132 = 0.3f;
param_133 = 0.6f;
param_134 = (_e654 + _e821);
let _e1027 = usT_f((&param_132), (&param_133), (&param_134));
let _e1034 = usSnow;
let _e1037 = usSnow;
let _e1041 = (mix(_e1021, (vec3<f32>(0.8f, 0.82f, 0.86f) * (0.9f + (0.1f * _e657))), vec3((_e1025 * (0.75f + (0.25f * _e1027))))) * ((mix(0.45f, 1f, _e648) * (1f - _e1034)) + (_e1037 * mix(0.9f, 1f, _e648))));
let _e1042 = usWet;
let _e1043 = usDry;
let _e1047 = usSnow;
let _e1050 = ((_e1042 * (1f - (0.85f * _e1043))) * (1f - (0.9f * _e1047)));
phi_5392_ = _e1050;
if _e834 {
phi_5392_ = (_e1050 * mix(1f, (0.08f + (0.4f * _e1019)), _e584));
}
let _e1056 = phi_5392_;
phi_5393_ = _e1056;
if _e874 {
phi_5393_ = mix(_e1056, max(_e1056, 0.5f), _e585);
}
let _e1060 = phi_5393_;
let _e1061 = usRd[1u];
let _e1070 = h_3[1u];
let _e1077 = usLo;
let _e1079 = usHi;
let _e1083 = (*foot);
let _e1088 = (*mcol);
let _e1089 = (*mir);
let _e1094 = usSun;
let _e1095 = (*shop_1);
let _e1097 = (*shade);
let _e1099 = ((_e1094 * _e1095) * (1f - _e1097));
let _e1100 = usB;
if _e1100 {
let _e1102 = usL[1u];
let _e1104 = nn;
let _e1105 = usL;
phi_5403_ = clamp(((_e1102 * 0.9f) + (dot(_e1104, _e1105.xz) * 5f)), 0f, 1f);
} else {
let _e1111 = usL;
phi_5403_ = max(dot(_e750, _e1111), 0f);
}
let _e1115 = phi_5403_;
let _e1118 = (*foot);
let _e1123 = nn[0u];
let _e1130 = usNt;
let _e1136 = (*q_2);
let _e1137 = usPool;
let _e1138 = (_e1136 - _e1137);
let _e1139 = dot(_e1138, _e1138);
let _e1140 = usNt;
let _e1150 = usSnow;
let _e1153 = (((vec3<f32>(1f, 0.76f, 0.44f) * _e1140) * (exp((_e1139 * -0.17f)) + (0.12f * exp((_e1139 * -0.05f))))) * (1f - (0.6f * _e1150)));
let _e1154 = (*q_2);
let _e1155 = usS;
let _e1157 = (_e1154 - _e1155.xy);
let _e1158 = usSC;
let _e1162 = dot(_e1157, _e1157);
let _e1168 = mix(_e1153, (_e1153 * (vec3<f32>(0.25f, 0.25f, 0.25f) + (_e1158 * 2f))), vec3((0.75f * exp((_e1162 * -0.9f)))));
let _e1171 = h_3[1u];
let _e1178 = (*foot);
param_135 = (0.05f + _e566);
param_136 = (0.05f - (_e566 * 0.2f));
param_137 = abs((_e578 - 0.72f));
let _e1188 = usT_f((&param_135), (&param_136), (&param_137));
param_138 = (0.1f + _e566);
param_139 = 0.06f;
param_140 = abs((_e578 - 0.64f));
let _e1196 = usT_f((&param_138), (&param_139), (&param_140));
let _e1199 = usSnow;
let _e1212 = (*mir);
return mix(((((((_e1041 * ((_e1077 * 0.8f) + (_e1079 * 0.3f))) * (1f - (0.55f * _e1083))) + (mix((_e802 * _e813), _e1088, vec3(_e1089)) * ((((0.22f + (0.6f * pow((1f - clamp(-(_e1061), 0f, 1f)), 1.3f))) * _e1060) * mix((0.45f + (0.55f * _e1070)), 1.5f, _e676)) * mix(0.3f, 1f, _e648)))) + (_e1099 * ((((_e1041 * _e1115) * 2.6f) * (1f - (0.5f * _e1118))) + vec3(((((_e1060 * 0.22f) * pow(clamp((0.5f + (_e1123 * 5f)), 0f, 1f), 3f)) * _e648) * _e1130))))) + ((_e1168 * ((_e1041 * 3.2f) + vec3((((_e1060 * 0.14f) * (0.5f + _e1171)) * _e648)))) * (1f - (0.5f * _e1178)))) * (1f - ((0.5f * (_e1196 * _e588)) * (1f - (_e1199 * 0.6f))))), ((((((_e802 * mix(_e813, vec3<f32>(1f, 1f, 1f), vec3<f32>(0.6f, 0.6f, 0.6f))) * 0.8f) + (_e1099 * 0.5f)) + (_e1168 * 0.35f)) * (1f - (0.7f * _e1212))) + vec3<f32>(0.01f, 0.01f, 0.01f)), vec3((((_e1188 * min(1f, (0.06f / _e566))) * _e588) * 0.85f)));
}
fn usShops_f(q_3: ptr<function, vec2<f32>>) -> vec3<f32> {
var lv: array<f32, 5>;
var param_141: f32;
var param_142: f32;
var param_143: f32;
var param_144: vec3<f32>;
var param_145: f32;
var phi_5376_: vec3<f32>;
var phi_5375_: i32;
var local: vec3<f32>;
var local_1: vec3<f32>;
let _e458 = given.uDrone;
let _e460 = given.uPad;
let _e462 = given.uTexture;
let _e464 = given.uPhrase;
let _e466 = given.uHits;
lv = array<f32, 5>(_e458, _e460, _e462, _e464, _e466);
phi_5376_ = vec3<f32>(0f, 0f, 0f);
phi_5375_ = 0i;
loop {
let _e469 = phi_5376_;
let _e471 = phi_5375_;
local = _e469;
if (_e471 < 5i) {
let _e474 = (*q_3)[1u];
let _e476 = (*q_3)[0u];
let _e480 = (f32(_e471) - 2f);
let _e486 = (*q_3)[0u];
let _e489 = (0.035f * max((10f - _e486), 0f));
param_141 = (_e489 + 1.25f);
param_142 = (1.05f - _e489);
param_143 = abs((((_e474 + ((0.03f * (_e476 - 9f)) * _e480)) - (_e480 * 2.9f)) - 0.2f));
let _e494 = usT_f((&param_141), (&param_142), (&param_143));
let _e497 = given.uKind[_e471];
param_144 = _e497;
let _e498 = usHold_f((&param_144));
let _e503 = lv[_e471];
param_145 = _e503;
let _e504 = usV_f((&param_145));
local_1 = (_e469 + ((mix(vec3<f32>(1f, 0.56f, 0.15f), (_e498 * 0.85f), vec3<f32>(0.27f, 0.27f, 0.27f)) * _e494) * (0.55f + (1.3f * _e504))));
continue;
} else {
break;
}
continuing {
let _e524 = local_1;
phi_5376_ = _e524;
phi_5375_ = (_e471 + 1i);
}
}
let _e511 = (*q_3)[0u];
let _e513 = max((9f - _e511), 0f);
let _e520 = local;
return (_e520 * (0.14f + (1.1f * exp((_e513 * -0.13f)))));
}
fn usBody_f(d_1: ptr<function, vec2<f32>>, walk: ptr<function, f32>, bag: ptr<function, f32>, px: ptr<function, f32>) -> f32 {
var param_146: f32;
var param_147: f32;
var param_148: f32;
var param_149: f32;
var param_150: f32;
var param_151: f32;
var param_152: f32;
var param_153: f32;
var param_154: f32;
var param_155: f32;
var param_156: f32;
var param_157: f32;
var param_158: f32;
var param_159: f32;
var param_160: f32;
var param_161: f32;
var param_162: f32;
var param_163: f32;
var param_164: f32;
var param_165: f32;
var param_166: f32;
var phi_5377_: f32;
let _e476 = (*d_1)[1u];
param_146 = 0.36f;
param_147 = 0.95f;
param_148 = _e476;
let _e477 = usT_f((&param_146), (&param_147), (&param_148));
param_149 = 0.9f;
param_150 = 1.35f;
param_151 = _e476;
let _e479 = usT_f((&param_149), (&param_150), (&param_151));
let _e481 = (mix(0.27f, 0.17f, _e477) + (0.07f * _e479));
let _e483 = (*d_1)[0u];
let _e484 = (*walk);
if (_e476 < 0.36f) {
let _e491 = (*px);
let _e493 = (*px);
param_152 = (0.065f + _e491);
param_153 = (0.065f - _e493);
param_154 = abs((abs((_e483 - (0.03f * _e484))) - 0.09f));
let _e495 = usT_f((&param_152), (&param_153), (&param_154));
let _e496 = (*walk);
let _e498 = (*d_1)[0u];
param_155 = -0.02f;
param_156 = 0.03f;
param_157 = (_e476 - ((0.05f * _e496) * sign(_e498)));
let _e502 = usT_f((&param_155), (&param_156), (&param_157));
phi_5377_ = (_e495 * _e502);
} else {
let _e504 = (*px);
let _e506 = (*px);
let _e508 = (*d_1)[0u];
param_158 = (_e481 + _e504);
param_159 = (_e481 - _e506);
param_160 = abs(_e508);
let _e510 = usT_f((&param_158), (&param_159), (&param_160));
phi_5377_ = _e510;
}
let _e512 = phi_5377_;
let _e513 = (*bag);
let _e514 = (*px);
let _e516 = (*d_1)[0u];
let _e524 = (*px);
param_161 = _e524;
param_162 = -(_e514);
param_163 = max((abs((_e516 - 0.31f)) - 0.12f), (abs((_e476 - 0.5f)) - 0.17f));
let _e525 = usT_f((&param_161), (&param_162), (&param_163));
param_164 = 1.6f;
param_165 = 1.45f;
param_166 = _e476;
let _e528 = usT_f((&param_164), (&param_165), (&param_166));
return (max(_e512, (_e513 * _e525)) * _e528);
}
fn usUp_f(c_10: ptr<function, vec2<f32>>) -> vec2<f32> {
var o_1: vec2<f32>;
var d_2: vec2<f32>;
let _e453 = (*c_10);
let _e454 = usRo;
let _e456 = (_e453 - _e454.xz);
o_1 = _e456;
let _e457 = usRd;
let _e460 = max(length(_e457.xz), 0.04f);
let _e461 = usRd;
let _e464 = (_e461.xz / vec2(_e460));
d_2 = _e464;
let _e466 = d_2[0u];
let _e468 = o_1[1u];
let _e471 = d_2[1u];
let _e473 = o_1[0u];
let _e477 = usRo[1u];
let _e479 = usRd[1u];
return vec2<f32>(((_e466 * _e468) - (_e471 * _e473)), (_e477 + ((_e479 * dot(_e456, _e464)) / _e460)));
}
fn usHit_f(c_11: ptr<function, vec2<f32>>, hgt_1: ptr<function, f32>, R_1: ptr<function, f32>, n_1: ptr<function, vec3<f32>>, spin: ptr<function, f32>, o_2: ptr<function, UsD>) -> f32 {
var param_167: f32;
let _e457 = (*R_1);
let _e458 = usH;
let _e459 = (_e457 * _e458);
let _e460 = (*R_1);
let _e461 = (*R_1);
let _e466 = (((_e460 * _e461) + (_e459 * _e459)) / (2f * _e459));
let _e468 = (*c_11)[0u];
let _e469 = (*hgt_1);
let _e471 = (*c_11)[1u];
let _e472 = vec3<f32>(_e468, _e469, _e471);
let _e473 = usRo;
let _e475 = (*n_1);
let _e476 = (_e459 - _e466);
let _e478 = ((_e473 - _e472) - (_e475 * _e476));
let _e479 = usRd;
let _e480 = dot(_e478, _e479);
let _e483 = (dot(_e478, _e478) - (_e480 * _e480));
let _e485 = ((_e466 * _e466) - _e483);
let _e486 = (*n_1);
(*o_2).A = _e486;
let _e488 = (*n_1);
(*o_2).N = _e488;
let _e490 = (*n_1);
(*o_2).X = _e490;
(*o_2).ph = 0f;
(*o_2).under = 0f;
(*o_2).up = 0f;
let _e496 = usPx;
(*o_2).px = (-(_e480) * _e496);
if (_e485 <= 0f) {
return 0f;
}
let _e500 = usRo;
let _e501 = usRd;
let _e502 = sqrt(_e485);
(*o_2).X = ((_e500 - (_e501 * (_e480 + _e502))) - _e472);
let _e507 = (*o_2).X;
let _e508 = (*n_1);
(*o_2).up = dot(_e507, _e508);
let _e510 = (*o_2).up;
if (_e510 < 0f) {
let _e512 = usRd;
let _e515 = (*o_2).X;
(*o_2).X = (_e515 + ((_e512 * 2f) * _e502));
let _e517 = (*o_2).X;
let _e518 = (*n_1);
(*o_2).up = dot(_e517, _e518);
(*o_2).under = 1f;
let _e520 = (*o_2).up;
if (_e520 < 0f) {
return 0f;
}
}
let _e523 = (*n_1)[1u];
let _e525 = (*n_1)[0u];
let _e528 = normalize(vec3<f32>(_e523, -(_e525), 0f));
let _e529 = (*o_2).X;
let _e530 = (*n_1);
let _e533 = (*o_2).X;
let _e537 = (*spin);
let _e538 = (atan2(dot(_e529, cross(_e530, _e528)), (dot(_e533, _e528) + 0.00001f)) + _e537);
(*o_2).ph = (_e538 * 1.2732395f);
let _e541 = (*o_2).X;
let _e542 = (*n_1);
(*o_2).N = ((_e541 - (_e542 * _e476)) / vec3(_e466));
let _e548 = (*o_2).ph;
param_167 = (fract(_e548) - 0.5f);
let _e551 = usSq_f((&param_167));
let _e555 = (*o_2).up;
(*o_2).up = (_e555 - ((_e459 * 0.18f) * (1f - (4f * _e551))));
let _e557 = (*o_2).up;
let _e558 = (*o_2).N;
let _e559 = (*n_1);
let _e568 = (*o_2).px;
return clamp((0.5f + (min((_e557 / max(length(cross(_e558, _e559)), 0.2f)), (_e466 - sqrt(max(_e483, 0f)))) / _e568)), 0f, 1f);
}
fn usFind_f(k_1: ptr<function, i32>, w: ptr<function, vec2<f32>>, c_12: ptr<function, vec2<f32>>, h_4: ptr<function, vec4<f32>>, go: ptr<function, vec2<f32>>) -> f32 {
var e: vec2<f32>;
var cell: vec2<f32>;
var u: vec2<f32>;
var in: vec2<f32>;
var param_168: vec2<f32>;
var v: vec2<f32>;
var param_169: vec2<f32>;
var param_170: vec2<f32>;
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
var param_183: f32;
var param_184: f32;
var param_185: f32;
var param_186: f32;
var param_187: f32;
var param_188: f32;
var param_189: f32;
var phi_5367_: f32;
var phi_5368_: f32;
var phi_5369_: f32;
var phi_5371_: f32;
var phi_5370_: f32;
var phi_5373_: f32;
let _e483 = (*k_1);
let _e484 = f32(_e483);
let _e485 = usB;
let _e489 = given.uOwn[7i];
let _e491 = max(-(_e489), 0f);
let _e492 = (1f - _e491);
let _e493 = (select(0.8f, 0.15f, _e485) * _e492);
let _e495 = (0.3f - (0.05f * _e484));
let _e496 = (1.7f * _e484);
let _e497 = (*k_1);
let _e498 = usNt;
let _e503 = table_0[(_e497 + (i32(_e498) * 2i))];
e = _e503;
let _e505 = e[1u];
let _e508 = e[0u];
let _e509 = vec2<f32>(-(_e505), _e508);
let _e510 = usB;
let _e513 = usB;
cell = (select(vec2<f32>(2.7f, 2.35f), vec2<f32>(2f, 2f), vec2(_e510)) * (vec2<f32>(1f, 1f) - (select(vec2<f32>(0.1f, -0.2f), vec2<f32>(0.1f, -0.15f), vec2(_e513)) * _e491)));
let _e519 = (*w);
let _e521 = (*w);
u = vec2<f32>(dot(_e519, _e503), dot(_e521, _e509));
let _e525 = u[0u];
let _e530 = (_e484 * 1.1f);
let _e533 = u[1u];
u[1u] = (_e533 - ((_e493 * sin(((_e525 * _e495) + _e496))) + _e530));
let _e535 = u[1u];
let _e537 = cell[1u];
let _e539 = floor((_e535 / _e537));
let _e545 = mix(fract((((_e539 * 0.618f) + (_e484 * 0.37f)) + 0.2f)), 0.35f, _e491);
let _e546 = usB;
phi_5368_ = 0f;
if !(_e546) {
let _e549 = given.uTravel;
if (_e545 > 0.82f) {
phi_5367_ = -0.5f;
} else {
phi_5367_ = (0.55f + (0.4f * _e545));
}
let _e555 = phi_5367_;
let _e556 = ((_e549 * 0.42f) * _e555);
let _e558 = cell[0u];
let _e559 = (_e558 * 128f);
phi_5368_ = (_e556 - (floor((_e556 / _e559)) * _e559));
}
let _e565 = phi_5368_;
let _e566 = u[0u];
let _e569 = cell[0u];
let _e571 = u[1u];
let _e572 = cell[1u];
in = abs((fract(vec2<f32>(((_e566 - _e565) / _e569), (_e571 / _e572))) - vec2<f32>(0.5f, 0.5f)));
let _e579 = in[0u];
let _e581 = in[1u];
usEdge = (0.5f - max(_e579, _e581));
let _e584 = u[0u];
let _e586 = cell[0u];
let _e588 = floor(((_e584 - _e565) / _e586));
let _e589 = usB;
let _e591 = (select(0.3f, 0.2f, _e589) * _e492);
param_168 = (vec2<f32>((_e588 - (floor((_e588 / 128f)) * 128f)), (_e539 + (40f * _e484))) + vec2<f32>(3.7f, 3.7f));
let _e600 = hash22_f((&param_168));
(*h_4)[0u] = _e600.x;
(*h_4)[1u] = _e600.y;
let _e605 = (*h_4);
let _e608 = fract((_e605.xy * vec2<f32>(17.3f, 23.9f)));
(*h_4)[2u] = _e608.x;
(*h_4)[3u] = _e608.y;
(*go) = _e503;
let _e613 = (*w);
(*c_12) = _e613;
let _e614 = (*h_4)[2u];
let _e615 = usMost;
if (_e614 > _e615) {
return 0f;
}
let _e618 = (*h_4)[0u];
let _e622 = cell[0u];
let _e626 = (*h_4)[1u];
let _e630 = cell[1u];
let _e633 = given.uTime;
let _e635 = (*h_4)[0u];
v = vec2<f32>(((((_e588 + 0.5f) + (_e591 * (_e618 - 0.5f))) * _e622) + _e565), ((((_e539 + 0.5f) + (_e591 * (_e626 - 0.5f))) * _e630) + (0.05f * sin(((_e633 * 0.3f) + (_e635 * 40f))))));
let _e645 = v[0u];
(*go) = (normalize((_e503 + (((_e509 * _e493) * _e495) * cos(((_e645 * _e495) + _e496))))) * select(1f, -1f, (_e545 > 0.82f)));
let _e655 = v[0u];
let _e662 = v[1u];
v[1u] = (_e662 + ((_e493 * sin(((_e655 * _e495) + _e496))) + _e530));
let _e664 = v[0u];
let _e666 = v[1u];
(*c_12) = ((_e503 * _e664) + (_e509 * _e666));
let _e670 = (*k_1);
if ((_e491 > 0f) && (_e670 > 0i)) {
let _e673 = (*h_4)[2u];
(*h_4)[2u] = (_e673 + _e491);
}
let _e675 = usDens;
let _e676 = (*c_12);
param_169 = _e676;
let _e677 = usMap_f((&param_169));
let _e680 = usG;
let _e682 = usMany;
let _e684 = (_e675 + (((0.6f * _e677.w) * _e680) * _e682));
let _e685 = (*c_12);
let _e686 = usPool;
let _e688 = length((_e685 - _e686));
let _e691 = given.uOwn[6i];
let _e694 = clamp(((-2f * _e691) - 1f), 0f, 1f);
phi_5369_ = _e684;
if (_e694 > 0f) {
let _e697 = (*c_12);
param_170 = _e697;
let _e698 = usSurf_f((&param_170));
param_171 = -0.9f;
param_172 = -0.2f;
param_173 = _e698;
let _e699 = usT_f((&param_171), (&param_172), (&param_173));
phi_5369_ = (_e684 - ((3f * _e694) * _e699));
}
let _e703 = phi_5369_;
let _e704 = usB;
if _e704 {
param_174 = 1.5f;
param_175 = 8f;
let _e706 = (*c_12)[0u];
param_176 = _e706;
let _e707 = usT_f((&param_174), (&param_175), (&param_176));
let _e710 = usFile;
param_177 = ((_e688 - 4.6f) * 1.1111112f);
let _e714 = usBell_f((&param_177));
param_178 = 3.7f;
param_179 = 3.75f;
param_180 = _e688;
let _e717 = usT_f((&param_178), (&param_179), (&param_180));
phi_5371_ = _e717;
phi_5370_ = ((_e703 * mix(1.1f, 0.3f, _e707)) + ((0.8f * _e710) * _e714));
} else {
let _e720 = given.uOwn[2i];
let _e724 = (*c_12);
param_181 = (dot((_e724 - vec2<f32>(0.6f, 0f)), vec2<f32>(0.62f, 0.78f)) * 0.25f);
let _e728 = usBell_f((&param_181));
let _e731 = usFile;
let _e732 = (*c_12);
param_182 = ((length((_e732 - vec2<f32>(-9.5f, -7f))) - 10f) * 0.9090909f);
let _e737 = usBell_f((&param_182));
phi_5371_ = 1f;
phi_5370_ = ((_e703 * mix(clamp((0.2f + (0.5f * _e720)), 0f, 1f), 1f, _e728)) + (_e731 * _e737));
}
let _e741 = phi_5371_;
let _e743 = phi_5370_;
let _e745 = (*h_4)[2u];
let _e747 = (*h_4)[2u];
param_183 = _e747;
param_184 = (_e745 + 0.03f);
param_185 = (_e743 + _e491);
let _e748 = usT_f((&param_183), (&param_184), (&param_185));
let _e749 = (_e741 * _e748);
param_186 = 0f;
param_187 = 0.25f;
param_188 = _e749;
let _e750 = usT_f((&param_186), (&param_187), (&param_188));
(*h_4)[2u] = _e750;
if (_e749 > 0f) {
phi_5373_ = mix(0.55f, 1f, _e749);
} else {
phi_5373_ = 0f;
}
let _e754 = phi_5373_;
let _e758 = (*h_4)[0u];
let _e761 = (*h_4)[3u];
let _e766 = given.uBands[i32((_e761 * 15.99f))];
param_189 = _e766;
let _e767 = usV_f((&param_189));
let _e771 = usB;
return (((_e754 * (1f - (0.12f * _e491))) * ((0.5f + (0.2f * _e758)) + (0.16f * _e767))) * select(1f, 1.15f, _e771));
}
fn usAt_f(y: ptr<function, f32>) -> vec2<f32> {
let _e451 = usRo;
let _e453 = usRd;
let _e455 = (*y);
let _e457 = usRo[1u];
let _e461 = usRd[1u];
return (_e451.xz + ((_e453.xz * (_e455 - _e457)) / vec2(min(_e461, -0.05f))));
}
fn usRay_f(p_4: ptr<function, vec2<f32>>) -> vec3<f32> {
var d_3: vec3<f32>;
var param_190: f32;
let _e453 = usRoll;
let _e454 = (*p_4);
let _e455 = (_e453 * _e454);
let _e456 = usFoc;
d_3 = vec3<f32>(_e455.x, _e455.y, _e456);
let _e460 = usPit;
param_190 = -(_e460);
let _e462 = rot_f((&param_190));
let _e463 = d_3;
let _e465 = (_e462 * _e463.yz);
d_3[1u] = _e465.x;
d_3[2u] = _e465.y;
let _e470 = d_3;
return normalize(_e470);
}
fn usHour_f(m_2: ptr<function, vec3<f32>>, lo: ptr<function, vec3<f32>>, hi: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e453 = (*m_2);
let _e454 = (*lo);
let _e457 = given.uOwn[1i];
let _e462 = (*hi);
return mix(mix(_e453, _e454, vec3(clamp(-(_e457), 0f, 1f))), _e462, vec3(clamp(_e457, 0f, 1f)));
}
fn render_f(p_5: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_191: f32;
var param_192: f32;
var param_193: f32;
var param_194: f32;
var param_195: f32;
var param_196: f32;
var param_197: f32;
var param_198: f32;
var param_199: f32;
var param_200: f32;
var param_201: f32;
var param_202: vec3<f32>;
var param_203: vec3<f32>;
var param_204: vec3<f32>;
var param_205: vec3<f32>;
var param_206: vec3<f32>;
var param_207: vec3<f32>;
var param_208: vec3<f32>;
var param_209: vec3<f32>;
var param_210: vec3<f32>;
var param_211: vec3<f32>;
var param_212: vec3<f32>;
var param_213: vec3<f32>;
var param_214: vec3<f32>;
var param_215: vec3<f32>;
var param_216: vec3<f32>;
var d_4: vec3<f32>;
var param_217: vec2<f32>;
var param_218: vec2<f32>;
var hh: vec4<f32>;
var h_5: vec4<f32>;
var param_219: f32;
var param_220: i32;
var param_221: vec2<f32>;
var param_222: vec2<f32>;
var param_223: vec4<f32>;
var param_224: vec2<f32>;
var tip: vec2<f32>;
var param_225: vec2<f32>;
var param_226: f32;
var param_227: f32;
var param_228: vec3<f32>;
var param_229: f32;
var param_230: UsD;
var best: UsD;
var param_231: f32;
var param_232: i32;
var param_233: vec2<f32>;
var param_234: vec2<f32>;
var param_235: vec4<f32>;
var param_236: vec2<f32>;
var d_5: vec2<f32>;
var param_237: vec2<f32>;
var param_238: vec2<f32>;
var param_239: f32;
var param_240: f32;
var param_241: f32;
var param_242: f32;
var param_243: f32;
var param_244: f32;
var param_245: f32;
var param_246: i32;
var param_247: vec2<f32>;
var param_248: vec2<f32>;
var param_249: vec4<f32>;
var param_250: vec2<f32>;
var e_1: vec2<f32>;
var param_251: f32;
var d_6: vec2<f32>;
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
var param_265: f32;
var param_266: f32;
var param_267: f32;
var param_268: i32;
var param_269: vec2<f32>;
var param_270: vec2<f32>;
var param_271: vec4<f32>;
var param_272: vec2<f32>;
var param_273: f32;
var param_274: f32;
var param_275: f32;
var param_276: vec2<f32>;
var param_277: vec2<f32>;
var param_278: f32;
var param_279: f32;
var param_280: vec3<f32>;
var param_281: f32;
var param_282: f32;
var param_283: vec3<f32>;
var param_284: vec4<f32>;
var param_285: vec2<f32>;
var param_286: f32;
var param_287: f32;
var param_288: f32;
var param_289: f32;
var param_290: UsD;
var param_291: vec2<f32>;
var param_292: f32;
var param_293: f32;
var param_294: vec3<f32>;
var param_295: vec4<f32>;
var param_296: vec3<f32>;
var param_297: f32;
var np: vec2<f32>;
var rs: vec2<f32>;
var ri: vec2<f32>;
var param_298: f32;
var param_299: vec2<f32>;
var param_300: f32;
var param_301: f32;
var param_302: f32;
var param_303: f32;
var param_304: f32;
var param_305: f32;
var param_306: f32;
var param_307: f32;
var param_308: f32;
var param_309: f32;
var param_310: f32;
var param_311: f32;
var param_312: f32;
var e_2: vec2<f32>;
var param_313: f32;
var param_314: f32;
var param_315: f32;
var param_316: f32;
var param_317: f32;
var param_318: f32;
var param_319: f32;
var f_1: vec2<f32>;
var param_320: f32;
var param_321: f32;
var param_322: f32;
var param_323: f32;
var param_324: f32;
var param_325: f32;
var param_326: f32;
var param_327: f32;
var param_328: f32;
var param_329: f32;
var param_330: f32;
var param_331: f32;
var param_332: f32;
var param_333: f32;
var param_334: f32;
var param_335: f32;
var param_336: f32;
var param_337: f32;
var param_338: f32;
var param_339: f32;
var param_340: f32;
var param_341: f32;
var param_342: vec3<f32>;
var phi_5526_: f32;
var phi_5499_: f32;
var phi_5428_: vec2<f32>;
var phi_5419_: f32;
var phi_5409_: i32;
var phi_5415_: vec2<f32>;
var phi_5411_: vec2<f32>;
var phi_5410_: f32;
var phi_5413_: f32;
var phi_5527_: f32;
var phi_5500_: f32;
var phi_5429_: vec2<f32>;
var phi_5421_: f32;
var phi_5693_: f32;
var phi_5681_: f32;
var phi_5632_: vec2<f32>;
var phi_5620_: f32;
var phi_5525_: f32;
var phi_5498_: f32;
var phi_5427_: vec2<f32>;
var phi_5422_: f32;
var phi_5491_: f32;
var phi_5480_: vec3<f32>;
var phi_5470_: f32;
var phi_5461_: f32;
var phi_5452_: vec3<f32>;
var phi_5443_: f32;
var phi_5423_: i32;
var phi_5548_: vec2<f32>;
var phi_5547_: f32;
var phi_5549_: f32;
var phi_5554_: f32;
var phi_5678_: f32;
var phi_5669_: vec3<f32>;
var phi_5658_: f32;
var phi_4032_: bool;
var phi_5573_: vec2<f32>;
var phi_5567_: f32;
var phi_4060_: bool;
var phi_5580_: f32;
var phi_5650_: vec3<f32>;
var phi_5646_: f32;
var phi_5614_: f32;
var phi_5611_: vec2<f32>;
var phi_5662_: f32;
var phi_5485_: f32;
var phi_5474_: vec3<f32>;
var phi_5464_: f32;
var phi_5455_: f32;
var phi_5446_: vec3<f32>;
var phi_5437_: f32;
var phi_5433_: vec2<f32>;
var phi_5472_: vec3<f32>;
var phi_5482_: vec3<f32>;
var phi_5513_: vec3<f32>;
var phi_5510_: vec3<f32>;
var phi_5534_: vec3<f32>;
var phi_5540_: f32;
var phi_5545_: vec3<f32>;
var local_2: f32;
var local_3: vec3<f32>;
var local_4: f32;
var local_5: f32;
var local_6: vec3<f32>;
var local_7: f32;
var local_8: f32;
var local_9: vec3<f32>;
var local_10: f32;
var local_11: f32;
var local_12: vec3<f32>;
var local_13: f32;
let _e617 = given.uEnergy;
usG = (0.35f + (1.45f * _e617));
let _e621 = given.uVar;
usNt = step(0.5f, _e621);
let _e623 = usNt;
usB = (_e623 > 0.5f);
let _e627 = given.uOwn[0i];
usSnow = clamp(-(_e627), 0f, 1f);
usDry = clamp(_e627, 0f, 1f);
let _e633 = given.uRes[0u];
let _e637 = given.uRes[1u];
let _e638 = ((0.5f * _e633) / _e637);
let _e640 = given.uCue;
let _e643 = ((4f * _e640) * (1f - _e640));
param_191 = 0.3f;
param_192 = 0.8f;
param_193 = _e638;
let _e644 = usT_f((&param_191), (&param_192), (&param_193));
let _e646 = given.uPad;
param_194 = _e646;
let _e647 = usV_f((&param_194));
let _e648 = usNt;
let _e652 = given.uOwn[3i];
let _e653 = (_e652 < 0f);
usPit = (mix(0.94f, 1.03f, _e648) + (select(-0.17f, -0.5f, _e653) * _e652));
let _e658 = given.uSpace;
let _e661 = usNt;
usFoc = (((1.32f * mix(1.06f, 0.94f, _e658)) * mix(1f, 1.3f, _e661)) * exp2((-0.25f * max(_e652, 0f))));
let _e668 = usNt;
param_195 = mix(0.05f, -0.07f, _e668);
let _e670 = rot_f((&param_195));
usRoll = _e670;
let _e671 = usPit;
let _e673 = usPit;
let _e679 = given.uTime;
usRo = ((vec3<f32>(0f, sin(_e671), -(cos(_e673))) * 15.5f) + vec3<f32>((0.15f * sin((_e679 * 0.03f))), 0f, (0.2f * sin((_e679 * 0.023f)))));
let _e688 = usFoc;
usPx = (1f / (_e637 * _e688));
let _e693 = given.uOwn[5i];
usH = (0.46f * exp2((1.15f * _e693)));
let _e698 = given.uDrone;
param_196 = _e698;
let _e699 = usV_f((&param_196));
usWet = (0.6f + (0.5f * _e699));
let _e702 = usDry;
let _e703 = usSnow;
usRain = (1f - max(_e702, _e703));
let _e706 = usDry;
let _e709 = usSnow;
param_197 = 0.15f;
param_198 = 0.4f;
param_199 = ((1f - (0.85f * _e706)) * (1f - (0.9f * _e709)));
let _e713 = usT_f((&param_197), (&param_198), (&param_199));
usStone = _e713;
let _e716 = given.uOwn[2i];
usMany = exp2((1.2f * _e716));
let _e719 = usNt;
let _e721 = usNt;
let _e724 = given.uLevel;
param_200 = _e724;
let _e725 = usV_f((&param_200));
let _e728 = usMany;
usDens = ((mix(0.12f, 0.34f, _e719) + (mix(0.4f, 0.6f, _e721) * _e725)) * _e728);
let _e731 = given.uPhrase;
param_201 = _e731;
let _e732 = usV_f((&param_201));
let _e734 = usMany;
usFile = ((0.6f * _e732) * min(_e734, 1f));
let _e739 = given.uOwn[7i];
let _e742 = usDens;
let _e745 = usFile;
let _e748 = usG;
let _e750 = usMany;
usMost = (((max(-(_e739), 0f) + (_e742 * 1.1f)) + (_e745 * 1.4f)) + ((0.7f * _e748) * _e750));
let _e753 = usB;
if !(_e753) {
param_202 = vec3<f32>(0.29f, 0.37f, 0.46f);
param_203 = vec3<f32>(0.1f, 0.16f, 0.3f);
param_204 = vec3<f32>(0.45f, 0.36f, 0.42f);
let _e755 = usHour_f((&param_202), (&param_203), (&param_204));
usLo = _e755;
param_205 = vec3<f32>(1.75f, 1.58f, 1.28f);
param_206 = vec3<f32>(0.3f, 0.42f, 0.65f);
param_207 = vec3<f32>(1.6f, 0.95f, 0.5f);
let _e756 = usHour_f((&param_205), (&param_206), (&param_207));
usHi = (_e756 * ((0.8f + (0.5f * _e647)) + (0.4f * _e640)));
let _e762 = usDry;
param_208 = vec3<f32>(2.2f, 1.9f, 1.5f);
param_209 = vec3<f32>(0.4f, 0.55f, 0.9f);
param_210 = vec3<f32>(2.6f, 1.4f, 0.7f);
let _e763 = usHour_f((&param_208), (&param_209), (&param_210));
usSun = (_e763 * _e762);
usL = vec3<f32>(-0.6377197f, 0.6377197f, 0.43200368f);
} else {
param_211 = vec3<f32>(0.02f, 0.03f, 0.062f);
param_212 = vec3<f32>(0.01f, 0.02f, 0.05f);
param_213 = vec3<f32>(0.14f, 0.13f, 0.3f);
let _e765 = usHour_f((&param_211), (&param_212), (&param_213));
usLo = _e765;
let _e766 = usLo;
usHi = (_e766 * (0.8f + (0.8f * _e647)));
param_214 = vec3<f32>(2.5f, 1.8f, 0.95f);
param_215 = vec3<f32>(0.8f, 1.3f, 2f);
param_216 = vec3<f32>(2.2f, 1.05f, 0.9f);
let _e770 = usHour_f((&param_214), (&param_215), (&param_216));
usSun = (_e770 * (1f + (0.5f * _e640)));
usL = vec3<f32>(0.9323806f, 0.34087032f, 0.12030718f);
}
usPool = vec2<f32>((-2.2f * _e644), 0.6f);
let _e776 = usB;
if !(_e776) {
let _e779 = given.uLoop;
let _e781 = fract((_e779 + 0.36f));
let _e785 = (_e781 + (0.09f * sin((6.2831855f * _e781))));
param_217 = (mix(vec2<f32>((_e638 + 0.1f), -0.46f), vec2<f32>((-0.1f - _e638), 0.4f), vec2(_e785)) + vec2<f32>(0f, (0.06f * sin((3.1415927f * _e785)))));
let _e798 = usRay_f((&param_217));
d_4 = _e798;
let _e799 = usRo;
let _e803 = usRo[1u];
let _e807 = d_4[1u];
let _e811 = (_e799.xz + ((_e798.xz * (1.6f - _e803)) / vec2(min(_e807, -0.1f))));
usS = vec3<f32>(_e811.x, _e811.y, 0.74f);
usSC = vec3<f32>(0.85f, 0.36f, 0.015f);
} else {
let _e815 = usPool;
let _e816 = (_e815 + vec2<f32>(0.3f, -0.2f));
usS = vec3<f32>(_e816.x, _e816.y, 0.95f);
usSC = vec3<f32>(0.5f, 0.012f, 0.012f);
}
let _e820 = (2f * _e739);
let _e821 = clamp(_e820, 0f, 1f);
if (_e821 > 0f) {
let _e825 = given.uKind[4i];
let _e826 = usSC;
usSC = mix(_e826, ((_e825 * _e825) * 1.05f), vec3(_e821));
}
let _e831 = (*p_5);
param_218 = _e831;
let _e832 = usRay_f((&param_218));
usRd = _e832;
let _e833 = usB;
let _e839 = usRo[1u];
let _e842 = usRd[1u];
let _e844 = (-(_e839) / min(_e842, -0.05f));
let _e845 = usPx;
let _e846 = (_e844 * _e845);
let _e847 = usRo;
let _e849 = usRd;
let _e852 = (_e847.xz + (_e849.xz * _e844));
hh = vec4<f32>(0.5f, 0.5f, 0.5f, 0.5f);
phi_5526_ = 1f;
phi_5499_ = 0f;
phi_5428_ = vec2<f32>(0f, 0f);
phi_5419_ = 0f;
phi_5409_ = 2i;
loop {
let _e854 = phi_5526_;
let _e856 = phi_5499_;
let _e858 = phi_5428_;
let _e860 = phi_5419_;
let _e862 = phi_5409_;
phi_5525_ = _e854;
phi_5498_ = _e856;
phi_5427_ = _e858;
phi_5422_ = _e860;
if (_e862 >= 0i) {
let _e865 = (0.26f * f32(_e862));
let _e866 = (1.72f + _e865);
let _e867 = (_e862 == 2i);
if _e867 {
let _e869 = usS[2u];
let _e870 = usS;
h_5 = vec4<f32>(0.3f, 0.4f, 1f, 0.5f);
let _e872 = usB;
phi_5415_ = _e870.xy;
phi_5411_ = select(vec2<f32>(-0.8f, 0.6f), vec2<f32>(0.6f, 0.8f), vec2(_e872));
phi_5410_ = _e869;
} else {
param_219 = (_e865 + 1.86f);
let _e876 = usAt_f((&param_219));
param_220 = _e862;
param_221 = _e876;
let _e877 = usFind_f((&param_220), (&param_221), (&param_222), (&param_223), (&param_224));
let _e878 = param_222;
let _e879 = param_223;
h_5 = _e879;
let _e880 = param_224;
phi_5415_ = _e878;
phi_5411_ = _e880;
phi_5410_ = _e877;
}
let _e882 = phi_5415_;
let _e884 = phi_5411_;
let _e886 = phi_5410_;
if (_e886 < 0.03f) {
phi_5693_ = _e854;
phi_5681_ = _e856;
phi_5632_ = _e858;
phi_5620_ = _e860;
continue;
}
let _e890 = h_5[0u];
let _e897 = h_5;
tip = (((_e884 * (0.12f + (0.05f * sin(((_e679 * 0.7f) + (_e890 * 30f)))))) + ((_e897.zw - vec2<f32>(0.5f, 0.5f)) * 0.1f)) + ((select(vec2<f32>(-0.7f, 0.7f), vec2<f32>(0.8f, 0.2f), vec2(_e833)) * 0.42f) * _e643));
let _e904 = tip[0u];
let _e906 = tip[1u];
let _e910 = h_5[1u];
if _e867 {
let _e912 = usNt;
let _e914 = (_e679 * mix(0.06f, 0.2f, _e912));
let _e920 = given.uHits;
phi_5413_ = ((_e914 - (floor((_e914 / 6.2831855f)) * 6.2831855f)) + ((4.8f * _e920) * (1f - _e920)));
} else {
let _e926 = h_5[0u];
phi_5413_ = (0.1f * sin(((_e679 * 0.2f) + (_e926 * 20f))));
}
let _e932 = phi_5413_;
param_225 = _e882;
param_226 = _e866;
param_227 = _e886;
param_228 = normalize(vec3<f32>(_e904, 1f, _e906));
param_229 = ((_e910 * 6f) + _e932);
let _e934 = usHit_f((&param_225), (&param_226), (&param_227), (&param_228), (&param_229), (&param_230));
let _e935 = param_230;
let _e937 = h_5[2u];
let _e938 = (_e934 * _e937);
phi_5527_ = _e854;
phi_5500_ = _e856;
phi_5429_ = _e858;
phi_5421_ = _e860;
if (_e938 > _e860) {
let _e941 = h_5;
hh = _e941;
best = _e935;
phi_5527_ = _e886;
phi_5500_ = select(_e866, 9f, _e867);
phi_5429_ = _e882;
phi_5421_ = _e938;
}
let _e943 = phi_5527_;
let _e945 = phi_5500_;
let _e947 = phi_5429_;
let _e949 = phi_5421_;
if (_e949 > 0.5f) {
phi_5525_ = _e943;
phi_5498_ = _e945;
phi_5427_ = _e947;
phi_5422_ = _e949;
break;
}
phi_5693_ = _e943;
phi_5681_ = _e945;
phi_5632_ = _e947;
phi_5620_ = _e949;
continue;
} else {
break;
}
continuing {
let _e952 = phi_5693_;
let _e954 = phi_5681_;
let _e956 = phi_5632_;
let _e958 = phi_5620_;
phi_5526_ = _e952;
phi_5499_ = _e954;
phi_5428_ = _e956;
phi_5419_ = _e958;
phi_5409_ = (_e862 - 1i);
}
}
let _e961 = phi_5525_;
let _e963 = phi_5498_;
let _e965 = phi_5427_;
let _e967 = phi_5422_;
let _e968 = (_e967 < 0.99f);
phi_5485_ = 0f;
phi_5474_ = vec3<f32>(0f, 0f, 0f);
phi_5464_ = 0f;
phi_5455_ = 0f;
phi_5446_ = vec3<f32>(0f, 0f, 0f);
phi_5437_ = 0f;
if _e968 {
phi_5491_ = 0f;
phi_5480_ = vec3<f32>(0f, 0f, 0f);
phi_5470_ = 0f;
phi_5461_ = 0f;
phi_5452_ = vec3<f32>(0f, 0f, 0f);
phi_5443_ = 0f;
phi_5423_ = 0i;
loop {
let _e970 = phi_5491_;
let _e972 = phi_5480_;
let _e974 = phi_5470_;
let _e976 = phi_5461_;
let _e978 = phi_5452_;
let _e980 = phi_5443_;
let _e982 = phi_5423_;
local_8 = _e970;
local_9 = _e972;
local_10 = _e974;
local_11 = _e976;
local_12 = _e978;
local_13 = _e980;
if (_e982 < 3i) {
let _e985 = (0.26f * f32(_e982));
let _e988 = usS[2u];
let _e989 = usS;
h_5 = vec4<f32>(0.3f, 0.4f, 1f, 0.5f);
let _e991 = (_e982 < 2i);
phi_5548_ = _e989.xy;
phi_5547_ = _e988;
if _e991 {
param_231 = 0.68f;
let _e992 = usAt_f((&param_231));
param_232 = _e982;
param_233 = _e992;
let _e993 = usFind_f((&param_232), (&param_233), (&param_234), (&param_235), (&param_236));
let _e994 = param_234;
let _e995 = param_235;
h_5 = _e995;
phi_5548_ = _e994;
phi_5547_ = _e993;
}
let _e997 = phi_5548_;
let _e999 = phi_5547_;
phi_5678_ = _e970;
phi_5669_ = _e972;
phi_5658_ = _e976;
if (_e999 > 0.03f) {
let _e1002 = h_5[2u];
param_237 = _e997;
let _e1003 = usUp_f((&param_237));
d_5 = _e1003;
let _e1004 = (_e852 - _e997);
let _e1005 = usB;
if _e1005 {
phi_5549_ = 0.4f;
} else {
let _e1007 = given.uTravel;
let _e1010 = h_5[0u];
phi_5549_ = sin(((_e1007 * 1.3f) + (_e1010 * 40f)));
}
let _e1015 = phi_5549_;
let _e1017 = h_5[1u];
param_238 = _e1003;
param_239 = _e1015;
param_240 = step(0.55f, _e1017);
param_241 = (_e846 * 0.7f);
let _e1020 = usBody_f((&param_238), (&param_239), (&param_240), (&param_241));
let _e1021 = (_e1020 * _e1002);
phi_5554_ = _e1021;
if _e653 {
let _e1022 = usRd;
param_242 = 0.03f;
param_243 = 0.1f;
param_244 = length(_e1022.xz);
let _e1025 = usT_f((&param_242), (&param_243), (&param_244));
phi_5554_ = (_e1021 * _e1025);
}
let _e1028 = phi_5554_;
let _e1030 = h_5[3u];
let _e1033 = usLo;
let _e1034 = usHi;
let _e1036 = d_5[0u];
let _e1041 = usSun;
let _e1042 = d_5[0u];
let _e1045 = usL[0u];
let _e1055 = dot(_e1004, _e1004);
phi_5678_ = max(_e970, _e1028);
phi_5669_ = mix(_e972, (mix(vec3<f32>(0.02f, 0.022f, 0.028f), vec3<f32>(0.07f, 0.055f, 0.045f), vec3(_e1030)) * ((_e1033 + (_e1034 * (0.35f - (0.8f * _e1036)))) + (_e1041 * (0.4f + ((2f * _e1042) * sign(_e1045)))))), vec3(_e1028));
phi_5658_ = max(_e976, (_e1002 * exp((_e1055 * -2.5f))));
}
let _e1062 = phi_5678_;
let _e1064 = phi_5669_;
let _e1066 = phi_5658_;
let _e1067 = usStone;
let _e1069 = (_e991 && (_e1067 > 0f));
local_2 = _e1062;
local_3 = _e1064;
local_5 = _e1066;
phi_4032_ = _e1069;
if _e1069 {
let _e1072 = given.uOwn[6i];
phi_4032_ = (clamp((-2f * _e1072), 0f, 1f) < 1f);
}
let _e1077 = phi_4032_;
phi_5573_ = _e997;
phi_5567_ = _e999;
if _e1077 {
param_245 = -1.3f;
let _e1078 = usAt_f((&param_245));
param_246 = _e982;
param_247 = _e1078;
let _e1079 = usFind_f((&param_246), (&param_247), (&param_248), (&param_249), (&param_250));
let _e1080 = param_248;
let _e1081 = param_249;
h_5 = _e1081;
phi_5573_ = _e1080;
phi_5567_ = _e1079;
}
let _e1083 = phi_5573_;
let _e1085 = phi_5567_;
let _e1087 = usStone;
let _e1089 = ((_e1085 > 0.03f) && (_e1087 > 0f));
phi_4060_ = _e1089;
if _e1089 {
let _e1092 = given.uOwn[6i];
phi_4060_ = (clamp((-2f * _e1092), 0f, 1f) < 1f);
}
let _e1097 = phi_4060_;
phi_5650_ = _e978;
phi_5646_ = _e980;
if _e1097 {
param_251 = (-1.82f - _e985);
let _e1100 = usAt_f((&param_251));
e_1 = (_e1100 - _e1083);
param_252 = _e1083;
let _e1102 = usUp_f((&param_252));
d_6 = _e1102;
let _e1104 = e_1[1u];
e_1[1u] = (_e1104 * 0.8f);
let _e1107 = h_5[2u];
let _e1108 = usStone;
let _e1112 = given.uOwn[6i];
if _e991 {
param_253 = 0f;
param_254 = 0.14f;
let _e1117 = usEdge;
param_255 = _e1117;
let _e1118 = usT_f((&param_253), (&param_254), (&param_255));
phi_5580_ = _e1118;
} else {
phi_5580_ = 1f;
}
let _e1120 = phi_5580_;
let _e1121 = (((_e1107 * _e1108) * (1f - clamp((-2f * _e1112), 0f, 1f))) * _e1120);
let _e1122 = e_1;
param_256 = 1.25f;
param_257 = 0.65f;
param_258 = (length(_e1122) / _e1085);
let _e1125 = usT_f((&param_256), (&param_257), (&param_258));
let _e1127 = ((_e1125 * _e1121) * 0.85f);
let _e1129 = d_6[0u];
param_259 = 0.34f;
param_260 = 0.1f;
param_261 = abs(_e1129);
let _e1131 = usT_f((&param_259), (&param_260), (&param_261));
param_262 = 0.05f;
param_263 = -0.1f;
let _e1133 = d_6[1u];
param_264 = _e1133;
let _e1134 = usT_f((&param_262), (&param_263), (&param_264));
param_265 = -1.75f;
param_266 = -1.2f;
let _e1136 = d_6[1u];
param_267 = _e1136;
let _e1137 = usT_f((&param_265), (&param_266), (&param_267));
let _e1140 = ((((_e1131 * _e1134) * _e1137) * _e1121) * 0.8f);
let _e1142 = usSC;
let _e1145 = usLo;
let _e1146 = usHi;
let _e1149 = usNt;
phi_5650_ = (mix(_e978, (select(vec3<f32>(0.02f, 0.02f, 0.02f), _e1142, vec3((_e982 == 2i))) * ((_e1145 + (_e1146 * 0.6f)) + vec3((_e1149 * 0.5f)))), vec3(_e1127)) * (1f - (_e1140 * (1f - _e1127))));
phi_5646_ = max(_e980, max(_e1127, _e1140));
}
let _e1163 = phi_5650_;
let _e1165 = phi_5646_;
let _e1166 = usDry;
let _e1167 = usNt;
local_6 = _e1163;
local_7 = _e1165;
phi_5662_ = _e974;
if ((_e1166 + _e1167) > 0.01f) {
let _e1170 = usL;
let _e1173 = usL[1u];
let _e1176 = (_e852 + (_e1170.xz * ((1.72f + _e985) / _e1173)));
phi_5614_ = _e1085;
phi_5611_ = _e1083;
if _e991 {
param_268 = _e982;
param_269 = _e1176;
let _e1177 = usFind_f((&param_268), (&param_269), (&param_270), (&param_271), (&param_272));
let _e1178 = param_270;
let _e1179 = param_271;
h_5 = _e1179;
phi_5614_ = _e1177;
phi_5611_ = _e1178;
}
let _e1181 = phi_5614_;
let _e1183 = phi_5611_;
param_273 = 1.06f;
param_274 = 0.92f;
param_275 = (length((_e1176 - _e1183)) / max(_e1181, 0.01f));
let _e1188 = usT_f((&param_273), (&param_274), (&param_275));
let _e1190 = h_5[2u];
let _e1194 = usNt;
phi_5662_ = max(_e974, (((_e1188 * _e1190) * step(0.03f, _e1181)) * mix(0.9f, 0.65f, _e1194)));
}
let _e1199 = phi_5662_;
local_4 = _e1199;
continue;
} else {
break;
}
continuing {
let _e1562 = local_2;
phi_5491_ = _e1562;
let _e1565 = local_3;
phi_5480_ = _e1565;
let _e1568 = local_4;
phi_5470_ = _e1568;
let _e1571 = local_5;
phi_5461_ = _e1571;
let _e1574 = local_6;
phi_5452_ = _e1574;
let _e1577 = local_7;
phi_5443_ = _e1577;
phi_5423_ = (_e982 + 1i);
}
}
let _e1598 = local_8;
phi_5485_ = _e1598;
let _e1601 = local_9;
phi_5474_ = _e1601;
let _e1604 = local_10;
phi_5464_ = _e1604;
let _e1607 = local_11;
phi_5455_ = _e1607;
let _e1610 = local_12;
phi_5446_ = _e1610;
let _e1613 = local_13;
phi_5437_ = _e1613;
}
let _e1202 = phi_5485_;
let _e1204 = phi_5474_;
let _e1206 = phi_5464_;
let _e1208 = phi_5455_;
let _e1210 = phi_5446_;
let _e1212 = phi_5437_;
let _e1213 = usB;
phi_5472_ = vec3<f32>(1f, 1f, 1f);
if _e1213 {
if (_e967 > 0.5f) {
phi_5433_ = (_e965 + vec2<f32>(1.2f, 0f));
} else {
phi_5433_ = _e852;
}
let _e1217 = phi_5433_;
param_276 = _e1217;
let _e1218 = usShops_f((&param_276));
phi_5472_ = _e1218;
}
let _e1220 = phi_5472_;
phi_5513_ = vec3<f32>(0f, 0f, 0f);
if _e968 {
param_277 = _e852;
param_278 = _e844;
param_279 = _e1212;
param_280 = _e1210;
param_281 = _e1208;
param_282 = _e1206;
param_283 = _e1220;
let _e1221 = usGround_f((&param_277), (&param_278), (&param_279), (&param_280), (&param_281), (&param_282), (&param_283));
let _e1222 = usB;
if _e1222 {
phi_5482_ = (vec3<f32>(0.3f, 0.3f, 0.3f) + _e1220);
} else {
phi_5482_ = vec3<f32>(1f, 1f, 1f);
}
let _e1225 = phi_5482_;
phi_5513_ = mix(_e1221, (_e1204 * _e1225), vec3(_e1202));
}
let _e1230 = phi_5513_;
phi_5545_ = _e1230;
if (_e967 > 0.01f) {
let _e1232 = (_e963 > 5f);
if _e1232 {
let _e1233 = usSC;
phi_5510_ = _e1233;
} else {
let _e1234 = hh;
param_284 = _e1234;
param_285 = _e965;
let _e1235 = usSilk_f((&param_284), (&param_285));
phi_5510_ = _e1235;
}
let _e1237 = phi_5510_;
let _e1239 = clamp((_e820 - 1f), 0f, 1f);
phi_5534_ = _e1237;
if ((_e1239 > 0f) && !(_e1232)) {
let _e1245 = given.uKind[1i];
let _e1248 = hh[1u];
let _e1254 = best.ph;
param_286 = 0.48f;
param_287 = 0.52f;
param_288 = (abs((fract((_e1254 * 0.5f)) - 0.5f)) * 2f);
let _e1260 = usT_f((&param_286), (&param_287), (&param_288));
phi_5534_ = mix(_e1237, mix(vec3<f32>(0.66f, 0.62f, 0.54f), (_e1245 * _e1245), vec3((0.25f * step(0.6f, _e1248)))), vec3((_e1239 * _e1260)));
}
let _e1265 = phi_5534_;
if _e1232 {
let _e1268 = given.uMic;
param_289 = _e1268;
let _e1269 = usV_f((&param_289));
phi_5540_ = (1f + _e1269);
} else {
phi_5540_ = 0.3f;
}
let _e1272 = phi_5540_;
let _e1273 = best;
param_290 = _e1273;
param_291 = _e965;
param_292 = select(_e963, 2.24f, _e1232);
param_293 = _e961;
param_294 = _e1265;
let _e1274 = hh;
param_295 = _e1274;
param_296 = _e1220;
param_297 = _e1272;
let _e1275 = usCloth_f((&param_290), (&param_291), (&param_292), (&param_293), (&param_294), (&param_295), (&param_296), (&param_297));
phi_5545_ = mix(_e1230, _e1275, vec3(_e967));
}
let _e1279 = phi_5545_;
let _e1280 = usRoll;
let _e1281 = (*p_5);
let _e1283 = usFoc;
let _e1284 = usPit;
let _e1289 = ((_e1280 * _e1281) + vec2<f32>(0f, (_e1283 / max(tan(_e1284), 0.2f))));
np = _e1289;
let _e1290 = length(_e1289);
let _e1292 = np[0u];
let _e1294 = np[1u];
let _e1299 = (_e679 * 2f);
let _e1305 = vec2<f32>((atan2(_e1292, (_e1294 + 0.00001f)) * 70f), ((_e1290 * 2.2f) + (_e1299 - (floor((_e1299 / 64f)) * 64f))));
rs = _e1305;
ri = floor(_e1305);
let _e1308 = ri[0u];
param_298 = _e1308;
let _e1309 = hash11_f((&param_298));
let _e1312 = rs[1u];
rs[1u] = (_e1312 + (_e1309 * 8f));
let _e1314 = rs[1u];
let _e1315 = floor(_e1314);
ri[1u] = (_e1315 - (floor((_e1315 / 64f)) * 64f));
let _e1321 = rs[1u];
let _e1322 = fract(_e1321);
let _e1323 = ri;
param_299 = (_e1323 + vec2<f32>(0.3f, 0.3f));
let _e1325 = hash21_f((&param_299));
param_300 = 0f;
param_301 = 0.1f;
param_302 = _e1322;
let _e1327 = usT_f((&param_300), (&param_301), (&param_302));
param_303 = 0.35f;
param_304 = 0.1f;
param_305 = _e1322;
let _e1329 = usT_f((&param_303), (&param_304), (&param_305));
let _e1332 = rs[0u];
param_306 = 0.09f;
param_307 = 0f;
param_308 = abs((fract(_e1332) - 0.5f));
let _e1336 = usT_f((&param_306), (&param_307), (&param_308));
param_309 = 0.1f;
param_310 = 0.4f;
param_311 = _e1290;
let _e1338 = usT_f((&param_309), (&param_310), (&param_311));
let _e1340 = usLo;
let _e1342 = usHi;
let _e1345 = usSun;
let _e1347 = usNt;
let _e1353 = given.uTexture;
param_312 = _e1353;
let _e1354 = usV_f((&param_312));
let _e1357 = usRain;
param_313 = 2.1f;
let _e1360 = usAt_f((&param_313));
let _e1361 = usS;
let _e1363 = (_e1360 - _e1361.xy);
e_2 = _e1363;
let _e1364 = length(_e1363);
let _e1366 = usS[2u];
let _e1368 = given.uHits;
let _e1373 = e_2[1u];
let _e1375 = e_2[0u];
let _e1381 = (((atan2(_e1373, (_e1375 + 0.00001f)) * 0.15915494f) + (0.15f * _e1368)) * 22f);
let _e1387 = (_e1364 - (_e1366 * (2.15f - (1.1f * _e1368))));
let _e1388 = floor(_e1381);
param_314 = (_e1388 - (floor((_e1388 / 22f)) * 22f));
let _e1393 = hash11_f((&param_314));
let _e1399 = usG;
let _e1401 = usHi;
let _e1402 = usSun;
let _e1405 = usSC;
param_315 = (0.055f + _e846);
param_316 = 0.02f;
param_317 = length(vec2<f32>(((((fract(_e1381) - 0.5f) * 6.2831855f) * _e1364) * 0.045454547f), (_e1387 - (0.12f * (_e1393 - 0.5f)))));
let _e1410 = usT_f((&param_315), (&param_316), (&param_317));
param_318 = (_e1387 * 6.25f);
let _e1413 = usBell_f((&param_318));
let _e1417 = usHi;
let _e1419 = usSC;
let _e1422 = usS;
param_319 = (((length((_e852 - _e1422.xy)) - 3f) + (1.6f * _e1368)) * 2.5f);
let _e1430 = usBell_f((&param_319));
let _e1437 = (*p_5);
let _e1444 = ((_e1437 - vec2<f32>(-(min(_e638, 0.89f)), -0.5f)) / vec2(mix(0.6f, 1f, _e644)));
f_1 = _e1444;
let _e1446 = (dot(_e1444, vec2<f32>(0.42f, 0.908f)) - 0.135f);
param_320 = 0.034f;
param_321 = 0.018f;
param_322 = abs(_e1446);
let _e1448 = usT_f((&param_320), (&param_321), (&param_322));
let _e1449 = f_1;
param_323 = 0.026f;
param_324 = 0.012f;
param_325 = abs(dot((_e1449 - vec2<f32>(0.12f, 0f)), vec2<f32>(0.985f, 0.17f)));
let _e1453 = usT_f((&param_323), (&param_324), (&param_325));
param_326 = 0f;
param_327 = -0.02f;
param_328 = _e1446;
let _e1454 = usT_f((&param_326), (&param_327), (&param_328));
let _e1457 = usLo;
let _e1459 = usHi;
let _e1461 = usSun;
let _e1463 = usNt;
param_329 = 0.004f;
param_330 = 0.022f;
param_331 = _e1446;
let _e1466 = usT_f((&param_329), (&param_330), (&param_331));
let _e1477 = f_1;
f_1 = (_e1477 - vec2<f32>((0.16f + (0.004f * sin((_e679 * 0.5f)))), 0.135f));
param_332 = ((0.75f + (0.04f * sin((_e679 * 0.37f)))) + (0.2f * _e643));
let _e1485 = rot_f((&param_332));
let _e1486 = f_1;
f_1 = (_e1485 * _e1486);
let _e1489 = f_1[1u];
f_1[1u] = (_e1489 * 1.4f);
let _e1492 = f_1[0u];
let _e1493 = f_1[1u];
let _e1496 = atan2(_e1492, (0.00001f - _e1493));
let _e1497 = f_1;
let _e1498 = length(_e1497);
let _e1500 = cos((_e1496 * 11f));
param_333 = 0.35f;
param_334 = 0f;
param_335 = (3.1415927f - abs(_e1496));
let _e1506 = usT_f((&param_333), (&param_334), (&param_335));
let _e1509 = ((0.1f * (1f + (0.035f * _e1500))) * (1f - (0.6f * _e1506)));
param_336 = 0.025f;
param_337 = 0f;
param_338 = abs((_e1498 - 0.062f));
let _e1512 = usT_f((&param_336), (&param_337), (&param_338));
let _e1516 = f_1[1u];
let _e1522 = usLo;
let _e1523 = usHi;
let _e1526 = usSun;
let _e1528 = usNt;
param_339 = (_e1509 + 0.013f);
param_340 = (_e1509 - 0.013f);
param_341 = _e1498;
let _e1534 = usT_f((&param_339), (&param_340), (&param_341));
param_342 = (mix(mix(((_e1279 + ((((((_e1340 * 0.35f) + (_e1342 * 0.16f)) + (((_e1345 * 0.06f) * _e1347) * _e1220)) * ((((step(0.62f, _e1325) * _e1327) * _e1329) * _e1336) * _e1338)) * (0.15f + _e1354)) * _e1357)) + ((((((_e1401 + (_e1402 * 0.5f)) + (_e1405 * 0.6f)) + vec3<f32>(0.4f, 0.4f, 0.4f)) * ((0.9f * _e1410) + (0.22f * _e1413))) + ((((_e1417 * 0.22f) + (_e1419 * 0.35f)) * _e1430) * (1f - _e967))) * (_e1368 * _e1399))), ((_e1457 * 0.035f) + (((_e1459 * 0.1f) + ((_e1461 * 0.05f) * _e1463)) * _e1466)), vec3((max(_e1448, (_e1453 * _e1454)) * 0.96f))), ((mix(vec3<f32>(0.06f, 0.1f, 0.04f), vec3<f32>(0.035f, 0.06f, 0.025f), vec3((_e1512 * 0.6f))) * ((0.85f + (4f * _e1516)) + (0.15f * _e1500))) * ((_e1522 + (_e1523 * 0.55f)) + ((_e1526 * 0.12f) * _e1528))), vec3(_e1534)) * 1.15f);
let _e1538 = screenOf_f((&param_342));
return _e1538;
}
fn worldStand_f(p_6: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_343: f32;
var phi_5705_: f32;
let _e454 = given.uStand[0u];
param_343 = _e454;
let _e455 = rot_f((&param_343));
let _e456 = (*p_6);
(*p_6) = (_e455 * _e456);
let _e460 = given.uBend[0u];
if (_e460 > 1.5f) {
let _e462 = (6.2831855f / _e460);
let _e463 = (*p_6);
let _e464 = length(_e463);
if (_e464 > 0.00001f) {
let _e467 = (*p_6)[1u];
let _e469 = (*p_6)[0u];
phi_5705_ = atan2(_e467, _e469);
} else {
phi_5705_ = 0f;
}
let _e472 = phi_5705_;
let _e479 = abs(((_e472 - (floor((_e472 / _e462)) * _e462)) - (3.1415927f / _e460)));
(*p_6) = (vec2<f32>(cos(_e479), sin(_e479)) * _e464);
}
let _e486 = given.uBend[1u];
let _e488 = (*p_6);
let _e489 = (*p_6);
let _e494 = (*p_6);
(*p_6) = (_e494 * max(0.2f, (1f + ((0.55f * _e486) * dot(_e488, _e489)))));
let _e498 = given.uBend[2u];
let _e501 = (*p_6)[1u];
let _e504 = given.uTime;
let _e508 = (*p_6)[1u];
let _e516 = (*p_6)[0u];
let _e521 = (*p_6)[0u];
let _e530 = (*p_6);
(*p_6) = (_e530 + (vec2<f32>((sin(((_e501 * 9f) + (_e504 * 0.53f))) + (0.6f * sin(((_e508 * 21f) - (_e504 * 0.71f))))), (sin(((_e516 * 8f) - (_e504 * 0.47f))) + (0.6f * sin(((_e521 * 19f) + (_e504 * 0.67f)))))) * (0.02f * _e498)));
let _e532 = (*p_6);
let _e535 = given.uStand[3u];
let _e539 = given.uStand;
return ((_e532 / vec2(_e535)) + _e539.yz);
}
fn main_1() {
var param_344: vec2<f32>;
var param_345: vec2<f32>;
var param_346: vec3<f32>;
var param_347: vec2<f32>;
var param_348: vec3<f32>;
var param_349: f32;
var param_350: vec3<f32>;
var param_351: vec2<f32>;
var phi_5365_: vec2<f32>;
var phi_5366_: vec3<f32>;
let _e459 = gl_FragCoord_1[0u];
let _e462 = given.uRes[1u];
let _e464 = gl_FragCoord_1[1u];
let _e466 = gl_FragCoord_1;
let _e471 = vec4<f32>(_e459, (_e462 - _e464), _e466.z, _e466.w).xy;
let _e473 = given.uRes;
let _e477 = ((_e471 - (_e473 * 0.5f)) / vec2(_e462));
let _e479 = given.uSize;
let _e482 = (_e477 / vec2((0.5f + _e479)));
let _e484 = given.uWorld;
let _e485 = (_e484 > 0.5f);
phi_5365_ = _e482;
if _e485 {
param_344 = _e482;
let _e486 = worldStand_f((&param_344));
phi_5365_ = _e486;
}
let _e488 = phi_5365_;
param_345 = _e488;
let _e489 = render_f((&param_345));
let _e490 = max(_e489, vec3<f32>(0f, 0f, 0f));
phi_5366_ = _e490;
if _e485 {
param_346 = _e490;
param_347 = _e477;
let _e491 = worldColour_f((&param_346), (&param_347));
phi_5366_ = _e491;
}
let _e493 = phi_5366_;
param_348 = _e493;
let _e495 = given.uHue;
param_349 = _e495;
let _e496 = hueShift_f((&param_348), (&param_349));
param_350 = _e496;
let _e497 = grade_f((&param_350));
let _e499 = given.uTime;
param_351 = (_e471 + vec2((fract(_e499) * 91.7f)));
let _e504 = hash21_f((&param_351));
let _e509 = clamp((_e497 + vec3(((_e504 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e509.x, _e509.y, _e509.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
