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
var<private> suDark: f32;
var<private> suSnow: f32;
var<private> suPx: f32;
@group(0) @binding(0)
var<storage> given: U;
var<private> suAns: f32;
var<private> suNt: f32;
var<private> suGold: f32;
var<private> suSun: vec3<f32>;
var<private> suAmb: vec3<f32>;
var<private> suIc: array<vec3<f32>, 4>;
var<private> suLv: array<f32, 4>;
var<private> suForm: vec4<f32>;
var<private> suS: f32;
var<private> suCoat: f32;
var<private> suTh: vec2<f32>;
var<private> suAo: f32;
var<private> suAt: array<vec3<f32>, 2>;
var<private> suL: vec3<f32>;
var<private> suStrewn: f32;
var<private> suFine: f32;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e480 = (*p);
(*p) = fract((_e480 * vec2<f32>(105.354f, 406.228f)));
let _e483 = (*p);
let _e484 = (*p);
let _e487 = (*p);
(*p) = (_e487 + vec2(dot(_e483, (_e484 + vec2<f32>(47.04f, 47.04f)))));
let _e491 = (*p)[0u];
let _e493 = (*p)[1u];
return fract((_e491 * _e493));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e480 = (*c);
let _e488 = (*c)[2u];
let _e492 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e480.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e492)) * _e488);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e482 = (*c_1);
let _e487 = (*c_1);
let _e493 = (*c_1)[2u];
let _e495 = (*c_1)[1u];
let _e498 = mix(vec4<f32>(_e482.z, _e482.y, -1f, 0.6666667f), vec4<f32>(_e487.y, _e487.z, 0f, -0.33333334f), vec4(step(_e493, _e495)));
q = _e498;
let _e501 = (*c_1)[0u];
let _e506 = (*c_1)[0u];
let _e511 = q[0u];
let _e512 = (*c_1)[0u];
r = mix(vec4<f32>(_e498.x, _e498.y, _e498.w, _e501), vec4<f32>(_e506, _e498.y, _e498.z, _e498.x), vec4(step(_e511, _e512)));
let _e517 = r[0u];
let _e519 = r[3u];
let _e521 = r[1u];
let _e523 = (_e517 - min(_e519, _e521));
let _e525 = r[2u];
let _e526 = r[3u];
let _e527 = r[1u];
let _e534 = r[0u];
let _e537 = r[0u];
return vec3<f32>(abs((_e525 + ((_e526 - _e527) / ((6f * _e523) + 0.000001f)))), (_e523 / (_e534 + 0.000001f)), _e537);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_6515_: bool;
let _e484 = given.uCalm;
let _e485 = (_e484 <= 0f);
phi_6515_ = _e485;
if _e485 {
let _e487 = given.uPull;
phi_6515_ = (_e487 <= 0f);
}
let _e490 = phi_6515_;
if _e490 {
let _e491 = (*c_2);
return _e491;
}
let _e492 = (*c_2);
param = _e492;
let _e493 = gradeToHsv_f((&param));
h = _e493;
let _e495 = given.uArcMid;
let _e497 = given.uArcWide;
let _e499 = h[0u];
let _e507 = h[1u];
let _e510 = h[2u];
param_1 = vec3<f32>(fract((_e495 + (_e497 * sin((6.2831855f * (_e499 - 0.32f)))))), (_e507 * 0.9f), _e510);
let _e512 = gradeToRgb_f((&param_1));
let _e513 = (*c_2);
let _e515 = given.uPull;
(*c_2) = mix(_e513, _e512, vec3(_e515));
let _e518 = (*c_2);
let _e520 = (*c_2);
(*c_2) = mix(_e520, vec3(dot(_e518, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e484));
let _e524 = min(_e484, 0.5f);
let _e525 = (*c_2);
return ((_e525 * (1f - (0.2f * _e524))) + vec3((0.024f * _e524)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e481 = (*turn);
let _e482 = (_e481 * 6.2831855f);
let _e483 = cos(_e482);
let _e484 = (*c_3);
let _e486 = (*c_3);
let _e491 = (*c_3);
return (((_e484 * _e483) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e486) * sin(_e482))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e491)) * (1f - _e483)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e480 = (*c_4);
return dot(_e480, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_7296_: f32;
var phi_7297_: vec3<f32>;
var phi_7298_: f32;
let _e484 = (*c_5);
let _e488 = given.uTouch[0u];
(*c_5) = (min(_e484, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e488)));
let _e492 = (*c_5);
let _e495 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e492, vec3((1f + (select(1.1f, 0.7f, (_e495 < 0f)) * _e495)))), vec3<f32>(0f, 0f, 0f));
let _e503 = (*c_5);
param_2 = _e503;
let _e504 = worldLight_f((&param_2));
let _e507 = given.uTouch[3u];
phi_7296_ = _e504;
if (_e507 > 0f) {
let _e509 = (*c_5);
(*c_5) = max((_e509 + vec3((_e507 * (1f - (2f * min(_e504, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e517 = (*c_5);
param_3 = _e517;
let _e518 = worldLight_f((&param_3));
phi_7296_ = _e518;
}
let _e520 = phi_7296_;
let _e522 = given.uToned;
if (_e522 > 0f) {
let _e524 = clamp(_e520, 0f, 1f);
if (_e524 < 0.5f) {
let _e528 = given.uTones[0i];
let _e531 = given.uTones[1i];
phi_7297_ = mix(_e528, _e531, vec3(smoothstep(0f, 0.5f, _e524)));
} else {
let _e537 = given.uTones[1i];
let _e540 = given.uTones[2i];
phi_7297_ = mix(_e537, _e540, vec3(smoothstep(0.5f, 1f, _e524)));
}
let _e545 = phi_7297_;
let _e546 = (*c_5);
(*c_5) = mix(_e546, _e545, vec3(_e522));
}
let _e549 = (*c_5);
param_4 = _e549;
let _e550 = worldLight_f((&param_4));
let _e552 = (*c_5);
let _e555 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e550), _e552, vec3((1f + (select(1.2f, 1f, (_e555 < 0f)) * _e555)))), vec3<f32>(0f, 0f, 0f));
let _e565 = given.uMist[3u];
if (_e565 > 0f) {
let _e568 = (*p_1)[1u];
let _e570 = clamp((0.5f + _e568), 0f, 1f);
let _e572 = given.uMistFrom;
if (_e572 < 0f) {
phi_7298_ = mix(1f, (1f - _e570), -(_e572));
} else {
phi_7298_ = mix(1f, _e570, _e572);
}
let _e579 = phi_7298_;
let _e580 = (*c_5);
let _e582 = given.uMist;
(*c_5) = mix(_e580, _e582.xyz, vec3(clamp((_e565 * mix(1f, (1.4f * _e579), abs(_e572))), 0f, 1f)));
}
let _e591 = (*c_5);
let _e593 = given.uEdge;
let _e594 = (*p_1);
return (_e591 * (1f - (_e593 * smoothstep(0.3f, 1.05f, length((_e594 * vec2<f32>(0.8f, 1.1f)))))));
}
fn screenOf_f(light: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e480 = (*light);
(*light) = max(_e480, vec3<f32>(0f, 0f, 0f));
let _e482 = (*light);
let _e483 = (*light);
let _e487 = (*light);
(*light) = ((_e482 * (vec3<f32>(1f, 1f, 1f) + (_e483 * 0.18f))) / (vec3<f32>(1f, 1f, 1f) + _e487));
let _e490 = (*light);
return pow(_e490, vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn suGround_f(c_6: ptr<function, vec3<f32>>, dark: ptr<function, vec3<f32>>, snow: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e482 = (*c_6);
let _e483 = (*dark);
let _e484 = suDark;
let _e487 = (*snow);
let _e488 = suSnow;
return mix(mix(_e482, _e483, vec3(_e484)), _e487, vec3(_e488));
}
fn noise_f(p_2: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_5: vec2<f32>;
var param_6: vec2<f32>;
var param_7: vec2<f32>;
var param_8: vec2<f32>;
let _e485 = (*p_2);
let _e486 = floor(_e485);
let _e487 = (*p_2);
let _e488 = fract(_e487);
f = ((_e488 * _e488) * (vec2<f32>(3f, 3f) - (_e488 * 2f)));
param_5 = _e486;
let _e493 = hash21_f((&param_5));
param_6 = (_e486 + vec2<f32>(1f, 0f));
let _e495 = hash21_f((&param_6));
let _e497 = f[0u];
param_7 = (_e486 + vec2<f32>(0f, 1f));
let _e500 = hash21_f((&param_7));
param_8 = (_e486 + vec2<f32>(1f, 1f));
let _e502 = hash21_f((&param_8));
let _e503 = f[0u];
let _e506 = f[1u];
return mix(mix(_e493, _e495, _e497), mix(_e500, _e502, _e503), _e506);
}
fn suBell_f(x: ptr<function, f32>) -> f32 {
let _e480 = (*x);
let _e482 = (*x);
return exp((-(_e480) * _e482));
}
fn suE_f(a: ptr<function, f32>, b: ptr<function, f32>, x_1: ptr<function, f32>) -> f32 {
let _e482 = (*x_1);
let _e483 = (*a);
let _e485 = (*b);
let _e486 = (*a);
(*x_1) = clamp(((_e482 - _e483) / (_e485 - _e486)), 0f, 1f);
let _e490 = (*x_1);
let _e491 = (*x_1);
let _e493 = (*x_1);
return ((_e490 * _e491) * (3f - (2f * _e493)));
}
fn suH_f(n: ptr<function, f32>) -> f32 {
let _e480 = (*n);
(*n) = fract((_e480 * 0.1031f));
let _e483 = (*n);
let _e485 = (*n);
(*n) = (_e485 * (_e483 + 33.33f));
let _e487 = (*n);
let _e488 = (*n);
let _e490 = (*n);
(*n) = (_e490 * (_e487 + _e488));
let _e492 = (*n);
return fract(_e492);
}
fn suStreet_f(p_3: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_9: f32;
var param_10: vec2<f32>;
var param_11: f32;
var param_12: f32;
var param_13: f32;
var param_14: f32;
var param_15: f32;
var param_16: f32;
var param_17: vec2<f32>;
var param_18: f32;
var param_19: f32;
var param_20: f32;
var param_21: f32;
var param_22: f32;
var param_23: f32;
var d: vec2<f32>;
var param_24: f32;
var param_25: f32;
var param_26: f32;
var param_27: f32;
var param_28: f32;
var param_29: f32;
var param_30: f32;
var param_31: vec2<f32>;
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
var phi_7101_: vec3<f32>;
var phi_7099_: vec3<f32>;
var phi_7102_: vec3<f32>;
let _e527 = given.uOwn[7i];
let _e528 = (_e527 < 0f);
phi_7101_ = vec3<f32>(0f, 0f, 0f);
if _e528 {
let _e530 = (*p_3)[0u];
let _e533 = (*p_3)[1u];
let _e537 = ((_e530 * 5.263158f) + (0.02f * sin((_e533 * 7f))));
let _e538 = suAmb;
let _e540 = suSun;
param_9 = (floor(_e537) + 40f);
let _e547 = suH_f((&param_9));
let _e551 = (*p_3)[0u];
let _e553 = (*p_3)[1u];
param_10 = vec2<f32>((_e551 * 70f), (_e553 * 3f));
let _e556 = noise_f((&param_10));
param_11 = 0.06f;
param_12 = 0f;
param_13 = (abs((fract(_e537) - 0.5f)) * 0.19f);
let _e564 = suE_f((&param_11), (&param_12), (&param_13));
let _e568 = (((((vec3<f32>(0.2f, 0.12f, 0.08f) * (((_e538 * 0.5f) + (_e540 * 0.12f)) + vec3<f32>(0.012f, 0.012f, 0.012f))) * (0.6f + (0.5f * _e547))) * (0.7f + (0.6f * _e556))) * (1f - (0.8f * _e564))) * 1.6f);
if (_e527 < -0.75f) {
return _e568;
}
phi_7101_ = _e568;
}
let _e571 = phi_7101_;
let _e572 = suSun;
let _e573 = suNt;
let _e577 = suAmb;
let _e580 = suAmb;
let _e582 = suSun;
let _e583 = suNt;
let _e589 = (*p_3)[1u];
let _e591 = (*p_3)[0u];
param_14 = 0.5f;
param_15 = -0.15f;
param_16 = (_e589 + (0.06f * _e591));
let _e594 = suE_f((&param_14), (&param_15), (&param_16));
let _e597 = suDark;
let _e599 = (mix(((_e572 * (0.68f - (0.64f * _e573))) + (_e577 * 0.6f)), ((_e580 * 0.7f) + (_e582 * (0.07f - (0.06f * _e583)))), vec3(_e594)) * mix(1f, 0.45f, _e597));
phi_7099_ = _e599;
if (_e527 > 0f) {
let _e601 = (*p_3)[1u];
let _e604 = (*p_3)[0u];
let _e606 = (*p_3)[0u];
param_17 = vec2<f32>((_e606 * 9f), 3f);
let _e609 = noise_f((&param_17));
param_18 = 0.1f;
param_19 = 0.9f;
param_20 = ((_e604 + 0.25f) + (0.1f * _e609));
let _e612 = suE_f((&param_18), (&param_19), (&param_20));
param_21 = 0.006f;
param_22 = -0.006f;
param_23 = ((_e601 + 0.007999999f) - (0.09f * _e612));
let _e615 = suE_f((&param_21), (&param_22), (&param_23));
let _e617 = max((-0.02f - _e601), 0f);
let _e620 = (*p_3);
let _e621 = (_e620 - vec2<f32>(-0.45f, 0.13f));
d = _e621;
let _e622 = suSun;
let _e624 = suAmb;
let _e627 = suAmb;
let _e629 = suSun;
param_24 = 0f;
param_25 = 0.4f;
param_26 = (_e601 + 0.120000005f);
let _e633 = suE_f((&param_24), (&param_25), (&param_26));
let _e636 = suSun;
param_27 = 0.062f;
param_28 = 0.05f;
param_29 = length(_e621);
let _e638 = suE_f((&param_27), (&param_28), (&param_29));
let _e640 = dot(_e621, _e621);
let _e648 = suAmb;
let _e650 = suSun;
let _e655 = suAmb;
let _e657 = suSun;
let _e660 = suSun;
let _e662 = suAmb;
let _e667 = suSun;
let _e670 = d[0u];
param_30 = (_e670 / (0.05f + (0.3f * _e617)));
let _e674 = suBell_f((&param_30));
let _e676 = (*p_3)[0u];
let _e681 = given.uTime;
param_31 = vec2<f32>((_e676 * 16f), ((4f / (_e617 + 0.06f)) + (0.2f * _e681)));
let _e685 = noise_f((&param_31));
param_32 = 0.45f;
param_33 = 0.75f;
param_34 = _e685;
let _e686 = suE_f((&param_32), (&param_33), (&param_34));
phi_7099_ = mix(_e599, select((mix(((_e655 * 0.5f) + (_e657 * 0.12f)), ((_e660 * 0.4f) + (_e662 * 0.3f)), vec3((0.03f / (_e617 + 0.03f)))) + (((_e667 * 0.9f) * _e674) * _e686)), mix((mix(((_e622 * 0.55f) + (_e624 * 0.25f)), ((_e627 * 1.1f) + (_e629 * 0.05f)), vec3(_e633)) + (_e636 * ((1.2f * _e638) + (0.5f * exp((_e640 * -14f)))))), ((_e648 * 0.35f) + (_e650 * 0.06f)), vec3(_e615)), vec3(((_e601 + 0.02f) > 0f))), vec3(_e527));
}
let _e695 = phi_7099_;
let _e697 = given.uSpace;
let _e699 = (0.2f + (2f * _e697));
let _e702 = (*p_3)[0u];
param_35 = (0.045f * _e699);
param_36 = (-0.045f * _e699);
param_37 = (abs((_e702 + 0.34f)) - 0.34f);
let _e706 = suE_f((&param_35), (&param_36), (&param_37));
let _e709 = (1f - max(_e527, 0f));
let _e714 = (0.3f * _e699);
let _e717 = (*p_3)[0u];
param_38 = (0.4f - _e714);
param_39 = (0.4f + _e714);
param_40 = cos(((_e717 * 24f) + 7f));
let _e721 = suE_f((&param_38), (&param_39), (&param_40));
let _e722 = (0.4f * _e699);
let _e725 = (*p_3)[1u];
param_41 = (0.4f - _e722);
param_42 = (0.4f + _e722);
param_43 = cos(((_e725 * 19f) - 3.4f));
let _e729 = suE_f((&param_41), (&param_42), (&param_43));
let _e731 = suAmb;
let _e733 = suNt;
let _e742 = given.uTime;
let _e745 = fract(((_e742 * 0.011f) + 0.35f));
let _e746 = (*p_3);
let _e751 = ((_e746 - vec2<f32>((1.3f - (2.6f * _e745)), -0.1f)) * vec2<f32>(13f, 4.2f));
param_44 = 0f;
param_45 = 0.1f;
param_46 = _e745;
let _e756 = suE_f((&param_44), (&param_45), (&param_46));
param_47 = 1f;
param_48 = 0.9f;
param_49 = _e745;
let _e758 = suE_f((&param_47), (&param_48), (&param_49));
let _e761 = (mix((_e695 * mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(0.84f, 0.58f, 0.46f), vec3(((_e706 * 0.8f) * _e709)))), mix((vec3<f32>(0.4f, 0.5f, 0.55f) * _e731), vec3<f32>(2.2f, 1.1f, 0.3f), vec3(_e733)), vec3(((((_e721 * _e729) * _e706) * 0.7f) * _e709))) * (1f - (((0.5f * exp(-(dot(_e751, _e751)))) * _e756) * _e758)));
if _e528 {
param_50 = 0.75f;
param_51 = 0.05f;
param_52 = (_e527 + 0.8f);
let _e763 = suE_f((&param_50), (&param_51), (&param_52));
phi_7102_ = mix(_e761, _e571, vec3(_e763));
} else {
phi_7102_ = _e761;
}
let _e767 = phi_7102_;
return _e767;
}
fn suInk_f(c_7: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e480 = (*c_7);
let _e481 = (*c_7);
return (((_e480 * _e481) * 1.2f) + vec3<f32>(0.02f, 0.02f, 0.02f));
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_341_: bool;
var phi_348_: bool;
var phi_355_: bool;
let _e481 = (*uv)[0u];
let _e482 = (_e481 < 0f);
phi_341_ = _e482;
if !(_e482) {
let _e484 = (*uv)[0u];
phi_341_ = (_e484 > 1f);
}
let _e487 = phi_341_;
phi_348_ = _e487;
if !(_e487) {
let _e490 = (*uv)[1u];
phi_348_ = (_e490 < 0f);
}
let _e493 = phi_348_;
phi_355_ = _e493;
if !(_e493) {
let _e496 = (*uv)[1u];
phi_355_ = (_e496 > 1f);
}
let _e499 = phi_355_;
if _e499 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e500 = (*uv);
let _e501 = textureSample(uMapT, uMapS, _e500);
return _e501;
}
fn hash22_f(p_4: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_53: vec2<f32>;
var param_54: vec2<f32>;
let _e482 = (*p_4);
param_53 = _e482;
let _e483 = hash21_f((&param_53));
let _e484 = (*p_4);
param_54 = ((_e484 + vec2(_e483)) + vec2<f32>(17.3f, 17.3f));
let _e488 = hash21_f((&param_54));
return vec2<f32>(_e483, _e488);
}
fn smin_f(a_1: ptr<function, f32>, b_1: ptr<function, f32>, k: ptr<function, f32>) -> f32 {
let _e482 = (*b_1);
let _e483 = (*a_1);
let _e486 = (*k);
let _e489 = clamp((0.5f + ((0.5f * (_e482 - _e483)) / _e486)), 0f, 1f);
let _e490 = (*b_1);
let _e491 = (*a_1);
let _e493 = (*k);
return (mix(_e490, _e491, _e489) - ((_e493 * _e489) * (1f - _e489)));
}
fn suFilled_f(id: ptr<function, f32>, up: ptr<function, bool>) -> i32 {
let _e481 = (*id);
let _e483 = (*up);
let _e485 = ((_e481 * 2f) + select(5.5f, 9.5f, _e483));
return i32((_e485 - (floor((_e485 / 5f)) * 5f)));
}
fn suCounter_f(p_5: ptr<function, vec2<f32>>) -> vec3<f32> {
var see: vec2<f32>;
var param_55: f32;
var param_56: f32;
var hs: vec2<f32>;
var q_1: vec2<f32>;
var param_57: f32;
var param_58: bool;
var b_2: vec2<f32>;
var param_59: f32;
var param_60: f32;
var param_61: f32;
var lb: vec2<f32>;
var param_62: f32;
var param_63: f32;
var param_64: f32;
var param_65: f32;
var param_66: f32;
var param_67: f32;
var param_68: f32;
var param_69: f32;
var param_70: f32;
var param_71: f32;
var g: vec2<f32>;
var bn: vec3<f32>;
var bh: vec4<f32>;
var m: vec2<f32>;
var hh: vec2<f32>;
var param_72: vec2<f32>;
var w: vec2<f32>;
var mp: vec4<f32>;
var param_73: vec2<f32>;
var param_74: vec3<f32>;
var ax: vec2<f32>;
var param_75: f32;
var param_76: f32;
var param_77: f32;
var param_78: f32;
var param_79: f32;
var param_80: f32;
var param_81: f32;
var param_82: f32;
var param_83: f32;
var param_84: f32;
var param_85: f32;
var param_86: f32;
var param_87: f32;
var param_88: f32;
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
var param_101: vec2<f32>;
var param_102: f32;
var param_103: f32;
var param_104: f32;
var param_105: f32;
var param_106: f32;
var param_107: f32;
var param_108: f32;
var param_109: f32;
var param_110: f32;
var param_111: vec2<f32>;
var param_112: vec2<f32>;
var param_113: vec3<f32>;
var param_114: vec3<f32>;
var param_115: vec3<f32>;
var param_116: f32;
var param_117: f32;
var param_118: f32;
var param_119: f32;
var param_120: f32;
var param_121: bool;
var param_122: vec2<f32>;
var param_123: f32;
var param_124: f32;
var param_125: f32;
var phi_7105_: f32;
var phi_7111_: vec3<f32>;
var phi_7106_: f32;
var phi_7103_: i32;
var phi_7132_: f32;
var phi_7133_: f32;
var phi_7136_: vec2<f32>;
var phi_7137_: vec2<f32>;
var phi_7138_: f32;
var phi_7139_: f32;
var phi_7140_: vec2<f32>;
var phi_7146_: i32;
var phi_7147_: f32;
var phi_7167_: f32;
var phi_7216_: vec3<f32>;
var phi_7172_: f32;
var phi_7177_: f32;
var phi_7173_: i32;
var phi_5084_: bool;
var phi_7224_: f32;
var phi_7225_: f32;
var phi_7287_: f32;
var local: f32;
var phi_7178_: vec3<f32>;
var phi_7179_: vec3<f32>;
var phi_7180_: f32;
var phi_7182_: vec3<f32>;
var phi_7183_: f32;
var local_1: f32;
var phi_7210_: vec3<f32>;
var phi_7211_: f32;
var phi_7209_: vec3<f32>;
var phi_7275_: vec3<f32>;
var phi_7274_: f32;
var local_2: f32;
var phi_7109_: vec3<f32>;
var phi_7108_: f32;
var phi_7107_: i32;
var phi_7116_: f32;
var phi_7117_: f32;
var phi_7118_: i32;
var phi_7119_: f32;
var local_3: f32;
var local_4: vec3<f32>;
var phi_7113_: vec3<f32>;
var local_5: f32;
var local_6: vec3<f32>;
var local_7: f32;
var local_8: vec3<f32>;
var local_9: f32;
let _e564 = (*p_5);
let _e567 = given.uOwn[5i];
let _e569 = clamp(-(_e567), 0f, 1f);
(*p_5) = ((_e564 * ((1f - (0.34f * _e569)) + (0.45f * clamp(_e567, 0f, 1f)))) + (vec2<f32>(0.2f, -0.06f) * _e569));
let _e580 = given.uOwn[6i];
let _e581 = max(_e580, 0f);
let _e584 = (0.4f + (0.8f * (1f - _e581)));
phi_7105_ = 0f;
if (_e580 > 0f) {
let _e586 = (*p_5);
(*p_5) = ((_e586 * (1f + (0.35f * _e580))) + vec2<f32>(0f, (0.2f * _e580)));
let _e594 = (*p_5)[1u];
let _e598 = max(floor(((_e594 - 0.055f) / _e584)), 0f);
let _e600 = (*p_5)[1u];
(*p_5)[1u] = (_e600 - (_e598 * _e584));
phi_7105_ = _e598;
}
let _e603 = phi_7105_;
let _e604 = suPx;
let _e605 = (_e604 * 1.5f);
let _e606 = (*p_5);
see = _e606;
let _e608 = (*p_5)[0u];
let _e610 = (*p_5)[1u];
let _e615 = given.uCue;
param_55 = ((((_e608 + (0.5f * _e610)) + 1.1f) - (2.2f * (1f - _e615))) * 3.2f);
let _e620 = suBell_f((&param_55));
let _e621 = (_e620 * _e615);
phi_7111_ = vec3<f32>(0f, 0f, 0f);
phi_7106_ = 1f;
phi_7103_ = 0i;
loop {
let _e623 = phi_7111_;
let _e625 = phi_7106_;
let _e627 = phi_7103_;
local_2 = _e625;
local_5 = _e625;
local_6 = _e623;
if (_e627 < 2i) {
let _e629 = (_e627 == 0i);
let _e630 = (*p_5)[1u];
let _e633 = ((_e630 > 0.055000003f) && !(_e629));
if (_e629 && (_e603 > 0f)) {
phi_7275_ = _e623;
phi_7274_ = _e625;
continue;
}
let _e638 = max(-(_e580), 0f);
let _e641 = (select(0.375f, 0.315f, _e633) * (1f + (2.3f * _e638)));
if _e633 {
phi_7132_ = (0.09f + (0.12f * _e603));
} else {
phi_7132_ = 0.2f;
}
let _e645 = phi_7132_;
if _e629 {
phi_7133_ = 4f;
} else {
let _e646 = (*p_5)[0u];
phi_7133_ = floor(((_e646 + _e645) / _e641));
}
let _e651 = phi_7133_;
let _e652 = (_e651 * 3f);
param_56 = ((_e652 + select(7f, 51f, _e633)) + (_e603 * 19f));
let _e657 = suH_f((&param_56));
if _e629 {
phi_7137_ = vec2<f32>(0.26f, 0.95f);
} else {
if _e633 {
phi_7136_ = vec2<f32>(0.122f, (0.23f + (0.08f * _e657)));
} else {
phi_7136_ = vec2<f32>(0.15f, (0.22f + (0.03f * _e657)));
}
let _e665 = phi_7136_;
phi_7137_ = _e665;
}
let _e667 = phi_7137_;
hs = _e667;
if _e629 {
phi_7138_ = (1f + (0.12f * _e638));
} else {
phi_7138_ = 1f;
}
let _e671 = phi_7138_;
let _e672 = hs;
hs = (_e672 * _e671);
if _e629 {
phi_7140_ = vec2<f32>(((0.58f + (0.9f * _e581)) - (0.6f * _e638)), -0.43f);
} else {
if _e633 {
phi_7139_ = 0.083000004f;
} else {
phi_7139_ = -0.25f;
}
let _e683 = phi_7139_;
phi_7140_ = vec2<f32>((((_e651 + 0.5f) * _e641) - _e645), _e683);
}
let _e686 = phi_7140_;
let _e687 = (*p_5);
let _e688 = (_e687 - _e686);
q_1 = _e688;
if _e629 {
phi_7146_ = 0i;
} else {
param_57 = (_e651 + _e603);
param_58 = _e633;
let _e690 = suFilled_f((&param_57), (&param_58));
phi_7146_ = _e690;
}
let _e692 = phi_7146_;
let _e695 = given.uOwn[1i];
let _e700 = hs[0u];
hs[0u] = (_e700 * (1f - (0.3f * clamp(_e695, 0f, 1f))));
let _e703 = hs[1u];
let _e704 = hs[0u];
let _e710 = min((_e704 * mix(0.3f, 0.92f, clamp(-(_e695), 0f, 1f))), (0.42f * _e703));
let _e711 = (0.43f * _e703);
let _e718 = ((abs((_e688 - vec2<f32>(0f, _e711))) - vec2<f32>(_e704, _e711)) + vec2(_e710));
b_2 = _e718;
let _e722 = b_2[0u];
let _e724 = b_2[1u];
let _e730 = q_1[0u];
let _e735 = q_1[1u];
param_59 = ((length(max(_e718, vec2<f32>(0f, 0f))) + min(max(_e722, _e724), 0f)) - _e710);
param_60 = max((abs(_e730) - (0.76f * _e704)), (abs((_e735 - (0.85f * _e703))) - (0.12f * _e703)));
param_61 = (0.12f * _e704);
let _e743 = smin_f((&param_59), (&param_60), (&param_61));
let _e750 = (abs((_e688 - vec2<f32>(0f, _e703))) - vec2<f32>((0.8f * _e704), (0.03f * _e703)));
lb = _e750;
let _e754 = lb[0u];
let _e756 = lb[1u];
let _e760 = (0.02f * _e703);
let _e769 = q_1[0u];
let _e770 = (_e769 / _e704);
if (_e692 < 4i) {
let _e773 = suLv[_e692];
phi_7147_ = _e773;
} else {
let _e775 = given.uLevel;
phi_7147_ = (0.6f * _e775);
}
let _e778 = phi_7147_;
param_62 = _e605;
param_63 = (_e604 * -1.5f);
param_64 = min(((length(max(_e750, vec2<f32>(0f, 0f))) + min(max(_e754, _e756), 0f)) - _e760), (length((_e688 - vec2<f32>(0f, (1.08f * _e703)))) - (0.16f * _e704)));
let _e780 = suE_f((&param_62), (&param_63), (&param_64));
let _e781 = (_e780 * _e625);
let _e790 = suIc[(_e692 - (i32(floor((f32(_e692) / f32(4i)))) * 4i))];
let _e794 = suAmb;
let _e796 = suSun;
param_65 = ((_e770 + 0.45f) * 3f);
let _e799 = suBell_f((&param_65));
let _e802 = q_1[1u];
param_66 = 1f;
param_67 = 1.06f;
param_68 = (_e802 / _e703);
let _e804 = suE_f((&param_66), (&param_67), (&param_68));
let _e810 = (_e623 + ((((_e790 * 0.5f) + vec3<f32>(0.12f, 0.12f, 0.12f)) * _e781) * ((_e794 * 0.8f) + (_e796 * ((0.12f + (0.6f * _e799)) + (0.5f * _e804))))));
let _e811 = (_e625 - _e781);
param_69 = (_e604 * 1.05f);
param_70 = (_e604 * -1.05f);
param_71 = _e743;
let _e814 = suE_f((&param_69), (&param_70), (&param_71));
let _e817 = given.uOwn[7i];
let _e818 = (_e817 < 0f);
phi_7216_ = _e810;
if _e818 {
if _e629 {
phi_7167_ = 0f;
} else {
let _e819 = (*p_5)[0u];
phi_7167_ = ((2f * fract(((_e819 + _e645) / _e641))) - 1f);
}
let _e826 = phi_7167_;
let _e837 = max(_e743, 0f);
phi_7216_ = (_e810 + (((((_e790 * (((1f - _e814) * _e811) * max(-(_e817), 0f))) * _e790) * (0.08f + (0.3f * _e778))) * exp((_e837 * -15f))) * clamp((1f - (_e826 * _e826)), 0f, 1f)));
}
let _e848 = phi_7216_;
let _e849 = (_e814 * _e811);
if (_e849 < 0.004f) {
phi_7275_ = _e848;
phi_7274_ = _e811;
continue;
}
let _e851 = (_e692 == 1i);
if _e851 {
phi_7172_ = 0.021f;
} else {
phi_7172_ = select(0.034f, 0.027f, (_e692 == 3i));
}
let _e855 = phi_7172_;
let _e860 = given.uOwn[4i];
let _e865 = ((_e855 * select(1f, 1.75f, _e629)) * (1f + (_e860 * select(0.6f, 0.42f, (_e860 < 0f)))));
let _e872 = given.uOwn[3i];
let _e879 = (_e770 * _e770);
let _e888 = q_1[0u];
let _e889 = q_1[1u];
let _e893 = (vec2<f32>(_e888, (_e889 - _e760)) / vec2(_e865));
g = _e893;
bn = vec3<f32>(0f, 0f, 0f);
bh = vec4<f32>(0f, 0f, 0f, 0f);
phi_7177_ = -9f;
phi_7173_ = 0i;
loop {
let _e895 = phi_7177_;
let _e897 = phi_7173_;
local = _e895;
local_1 = _e895;
let _e898 = (_e897 < 5i);
phi_5084_ = _e898;
if _e898 {
phi_5084_ = (_e849 > 0.004f);
}
let _e901 = phi_5084_;
if _e901 {
let _e903 = g[1u];
m = vec2<f32>(0f, (floor(((_e903 * 1.1363636f) - 0.5f)) + f32((_e897 >> u32(1i)))));
let _e913 = m[1u];
let _e918 = (0.5f * (_e913 - (floor((_e913 / 2f)) * 2f)));
let _e920 = g[0u];
m[0u] = (floor(((_e920 - _e918) - 0.5f)) + f32((_e897 & 1i)));
let _e928 = m;
param_72 = ((_e928 + vec2((_e651 * 17f))) + vec2(select(40f, 90f, _e633)));
let _e935 = hash22_f((&param_72));
hh = _e935;
let _e936 = m;
m = ((((_e936 + vec2<f32>(_e918, 0f)) + vec2<f32>(0.5f, 0.5f)) * vec2<f32>(1f, 0.88f)) + ((_e935 - vec2<f32>(0.5f, 0.5f)) * 0.3f));
let _e944 = (((_e703 * ((((0.3f + (0.28f * _e657)) + (0.2f * _e778)) + (0.2f * _e872)) - select(0f, 0.06f, _e629))) + ((_e704 * 0.14f) * ((0.5f - _e879) + (0.4f * sin(((_e770 * 3f) + _e651)))))) / _e865);
let _e945 = m[1u];
phi_7225_ = (0.6f * clamp(((_e944 - _e945) * 3.5f), 0f, 1f));
if (_e897 > 3i) {
let _e952 = given.uHits;
m = vec2<f32>(0.6f, (_e944 + ((5.5f * _e952) * abs(cos(((4.5f * _e952) - 4.5f))))));
if _e629 {
phi_7224_ = (0.6f * clamp((_e952 * 5f), 0f, 1f));
} else {
phi_7224_ = 0f;
}
let _e965 = phi_7224_;
hh = vec2<f32>(0.7f, 0.4f);
phi_7225_ = _e965;
}
let _e967 = phi_7225_;
let _e969 = m;
let _e970 = (_e893 - _e969);
let _e972 = ((_e967 * _e967) - dot(_e970, _e970));
let _e976 = hh[0u];
let _e978 = (sqrt(max(_e972, 0f)) + (0.4f * _e976));
phi_7287_ = _e895;
if (((_e972 > 0f) && (_e967 > 0.05f)) && (_e978 > _e895)) {
let _e984 = m;
let _e985 = (_e893 - _e984);
bn = (vec3<f32>(_e985.x, _e985.y, sqrt(_e972)) / vec3(_e967));
let _e992 = hh;
bh = vec4<f32>(_e992.x, _e992.y, _e984.x, _e984.y);
phi_7287_ = _e978;
}
let _e999 = phi_7287_;
local_7 = _e999;
continue;
} else {
break;
}
continuing {
let _e1582 = local_7;
phi_7177_ = _e1582;
phi_7173_ = (_e897 + 1i);
}
}
let _e1002 = local;
phi_7211_ = 0f;
phi_7209_ = vec3<f32>(0f, 0f, 0f);
if (_e1002 > -1f) {
let _e1004 = bh;
w = (_e686 + (_e1004.zw * _e865));
let _e1009 = w[0u];
let _e1013 = w[1u];
param_73 = clamp(vec2<f32>((0.5f + (_e1009 * 0.56f)), (0.5f - _e1013)), vec2<f32>(0f, 0f), vec2<f32>(1f, 1f));
let _e1017 = piece_f((&param_73));
mp = _e1017;
if _e851 {
phi_7179_ = mix(vec3<f32>(0.3f, 0.06f, 0.035f), (_e790 * 0.6f), vec3((0.15f + (0.4f * _e778))));
} else {
if (_e692 == 3i) {
let _e1025 = bh[0u];
phi_7178_ = mix(vec3<f32>(0.8f, 0.76f, 0.7f), _e790, vec3(step(0.45f, _e1025)));
} else {
let _e1030 = bh[1u];
let _e1034 = suIc[i32((_e1030 * 4f))];
let _e1036 = bh[0u];
phi_7178_ = mix(_e790, _e1034, vec3((step(0.4f, _e1036) * select(0.2f, 0.85f, (_e692 == 0i)))));
}
let _e1044 = phi_7178_;
phi_7179_ = _e1044;
}
let _e1046 = phi_7179_;
let _e1049 = mp[3u];
param_74 = (_e1017.xyz / vec3(max(_e1049, 0.01f)));
let _e1053 = suInk_f((&param_74));
let _e1054 = mp[3u];
let _e1055 = suAns;
let _e1060 = mix(_e1046, _e1053, vec3((0.35f * clamp((_e1054 * _e1055), 0f, 1f))));
if ((_e692 == 0i) || (_e692 == 4i)) {
let _e1064 = suSnow;
phi_7180_ = (1f - (0.8f * _e1064));
} else {
phi_7180_ = 0.12f;
}
let _e1068 = phi_7180_;
phi_7182_ = _e1060;
if (_e692 == 2i) {
let _e1071 = bh[1u];
let _e1074 = bh[1u];
let _e1077 = vec2<f32>(cos((_e1071 * 25f)), sin((_e1074 * 25f)));
ax = _e1077;
let _e1078 = bn;
let _e1079 = _e1078.xy;
let _e1082 = bh[0u];
let _e1087 = ax[1u];
let _e1090 = ax[0u];
let _e1094 = length(vec2<f32>((dot(_e1079, _e1077) / (0.45f + (0.5f * _e1082))), dot(_e1079, vec2<f32>(-(_e1087), _e1090))));
param_75 = 0.5f;
param_76 = 0.74f;
param_77 = _e1094;
let _e1095 = suE_f((&param_75), (&param_76), (&param_77));
param_78 = 1.02f;
param_79 = 0.95f;
param_80 = _e1094;
let _e1098 = suE_f((&param_78), (&param_79), (&param_80));
param_81 = 0.38f;
param_82 = 0.2f;
param_83 = _e1094;
let _e1101 = suE_f((&param_81), (&param_82), (&param_83));
let _e1105 = bn;
let _e1106 = bh[0u];
let _e1110 = (_e1077 * sqrt((0.81f - (_e1106 * 0.8f))));
param_84 = 1.05f;
param_85 = 0.9f;
param_86 = _e1094;
let _e1114 = suE_f((&param_84), (&param_85), (&param_86));
bn = normalize(mix(_e1105, vec3<f32>(_e1110.x, _e1110.y, 0.8f), vec3(_e1114)));
phi_7182_ = (mix(_e1060, mix(vec3<f32>(0.84f, 0.79f, 0.72f), _e1060, vec3(_e1095)), vec3(_e1098)) * (1f - (0.7f * _e1101)));
}
let _e1119 = phi_7182_;
let _e1120 = bn;
let _e1127 = bn[2u];
let _e1132 = clamp(dot(_e1120, vec3<f32>(-0.49f, 0.76f, 0.43f)), 0f, 1f);
let _e1136 = suSun;
if _e629 {
let _e1141 = given.uHits;
phi_7183_ = (0.4f * _e1141);
} else {
phi_7183_ = 0f;
}
let _e1144 = phi_7183_;
let _e1146 = (_e652 + 5f);
let _e1148 = bh[0u];
let _e1150 = (_e1146 + (_e1148 * 3f));
let _e1159 = given.uBands[(i32((_e1150 - (floor((_e1150 / 16f)) * 16f))) & 15i)];
let _e1161 = suAns;
let _e1168 = suAmb;
let _e1170 = bn[1u];
let _e1174 = suSun;
let _e1182 = suNt;
param_87 = -0.05f;
param_88 = 0.75f;
let _e1188 = local_1;
param_89 = _e1188;
let _e1189 = suE_f((&param_87), (&param_88), (&param_89));
let _e1199 = given.uTone;
let _e1202 = mp[3u];
let _e1203 = suAns;
let _e1208 = suSun;
let _e1211 = bn;
let _e1217 = suSnow;
let _e1221 = (((((_e1119 * ((_e1168 * (0.45f + (0.4f * _e1170))) + ((_e1174 * _e1132) * _e1132))) * mix(1f, 0.35f, _e1068)) + (((((((_e1119 * _e1119) * mix(vec3<f32>(1.2f, 1.2f, 1.2f), _e1119, vec3<f32>(0.3f, 0.3f, 0.3f))) * _e1136) * (((0.65f + (0.4f * _e778)) + _e1144) + ((0.5f * _e1159) * _e1161))) * (0.3f + (1.9f * (clamp((0.5f - (0.75f * dot(_e1120.xy, vec2<f32>(-0.5547002f, 0.8320503f)))), 0f, 1f) * (0.4f + (0.6f * _e1127)))))) * _e1068) * (1f - (0.5f * _e1182)))) * (mix(0.16f, 1f, _e1189) * (0.45f + (0.55f * sqrt(clamp((1f - _e879), 0f, 1f)))))) + ((((_e1208 * ((0.25f + (0.5f * _e1199)) + (1.2f * clamp((_e1202 * _e1203), 0f, 1f)))) * 0.45f) * pow(clamp(dot(_e1211, vec3<f32>(-0.42f, 0.62f, 0.66f)), 0f, 1f), mix(14f, 60f, _e1199))) * (1f - (0.8f * _e1217))));
phi_7210_ = _e1221;
if _e818 {
let _e1230 = bh[0u];
let _e1232 = (_e1146 + (_e1230 * 3f));
let _e1241 = given.uBands[(i32((_e1232 - (floor((_e1232 / 16f)) * 16f))) & 15i)];
let _e1243 = suAns;
let _e1247 = given.uHits;
let _e1250 = bh[1u];
let _e1255 = bn[2u];
phi_7210_ = (_e1221 + (((((_e1119 * max(-(_e817), 0f)) * (vec3<f32>(0.35f, 0.35f, 0.35f) + (_e1119 * 0.65f))) * (((0.3f + (1.5f * _e778)) + ((1.2f * _e1241) * _e1243)) + ((1.1f * _e1247) * step(0.55f, _e1250)))) * (0.25f + (0.75f * _e1255))) * sqrt(clamp((1f - ((0.8f * _e770) * _e770)), 0f, 1f))));
}
let _e1267 = phi_7210_;
param_90 = 0f;
param_91 = 0.25f;
let _e1268 = bn[2u];
param_92 = _e1268;
let _e1269 = suE_f((&param_90), (&param_91), (&param_92));
phi_7211_ = _e1269;
phi_7209_ = _e1267;
}
let _e1271 = phi_7211_;
let _e1273 = phi_7209_;
let _e1274 = see;
let _e1275 = (*p_5);
let _e1276 = q_1[0u];
see = mix(_e1274, (_e1275 - vec2<f32>((_e1276 * 0.7f), -0.03f)), vec2((_e814 * step(0.5f, _e811))));
let _e1287 = exp((_e743 / ((0.02f * _e704) + 0.0015f)));
let _e1288 = (_e1287 * 0.8f);
param_93 = ((_e770 + 0.74f) * 13f);
let _e1291 = suBell_f((&param_93));
param_94 = ((_e770 - 0.82f) * 26f);
let _e1295 = suBell_f((&param_94));
let _e1298 = q_1[1u];
param_95 = 0.02f;
param_96 = 0.1f;
param_97 = (_e1298 / _e703);
let _e1300 = suE_f((&param_95), (&param_96), (&param_97));
let _e1301 = q_1[1u];
param_98 = 0.84f;
param_99 = 0.76f;
param_100 = (_e1301 / _e703);
let _e1303 = suE_f((&param_98), (&param_99), (&param_100));
let _e1306 = given.uKeys;
let _e1308 = suAns;
let _e1312 = (((_e1291 * 0.7f) + (_e1295 * 0.5f)) * ((_e1300 * _e1303) * (1f + ((2f * _e1306) * _e1308))));
let _e1313 = suAmb;
let _e1320 = max(_e1271, max(_e1288, 0.14f));
let _e1326 = suAmb;
let _e1327 = suSun;
let _e1334 = suSun;
let _e1340 = (_e848 + ((((mix(_e1273, (vec3<f32>(0.1f, 0.15f, 0.14f) * (_e1313 + vec3<f32>(0.3f, 0.3f, 0.3f))), vec3((_e1287 * 0.56f))) * (_e1320 - (0.14f * (1f - max(_e1271, _e1288))))) + (((vec3<f32>(0.75f, 0.86f, 0.84f) * (_e1326 + (_e1327 * 0.45f))) * _e1312) * 0.5f)) + ((_e1334 * _e621) * (0.25f + _e1312))) * _e849));
let _e1343 = (_e811 * (1f - (_e814 * _e1320)));
if (_e1343 < 0.01f) {
return _e1340;
}
phi_7275_ = _e1340;
phi_7274_ = _e1343;
continue;
} else {
break;
}
continuing {
let _e1346 = phi_7275_;
let _e1348 = phi_7274_;
phi_7111_ = _e1346;
phi_7106_ = _e1348;
phi_7103_ = (_e627 + 1i);
}
}
let _e1352 = see[1u];
see[1u] = (_e1352 + (_e603 * _e584));
let _e1354 = see;
param_101 = _e1354;
let _e1355 = suStreet_f((&param_101));
let _e1359 = suAmb;
let _e1362 = (*p_5)[0u];
param_102 = 0.03f;
param_103 = 0.02f;
param_104 = abs((abs((_e1362 + 0.12f)) - 0.62f));
let _e1367 = suE_f((&param_102), (&param_103), (&param_104));
let _e1371 = given.uOwn[7i];
let _e1378 = suAmb;
let _e1380 = suSun;
let _e1381 = (*p_5)[1u];
param_105 = 0f;
param_106 = 0.008f;
param_107 = (_e1381 - 0.075f);
let _e1383 = suE_f((&param_105), (&param_106), (&param_107));
let _e1390 = (*p_5)[1u];
param_108 = (0.009f + _e605);
param_109 = 0.009f;
param_110 = abs((_e1390 - 0.075f));
let _e1393 = suE_f((&param_108), (&param_109), (&param_110));
let _e1397 = (*p_5)[1u];
let _e1402 = local_2;
phi_7113_ = mix(mix((_e1355 * (1f + (0.5f * _e621))), (vec3<f32>(0.13f, 0.2f, 0.17f) * (_e1359 + vec3<f32>(0.1f, 0.1f, 0.1f))), vec3(((_e1367 * 0.9f) * (1f - max(-(_e1371), 0f))))), (vec3<f32>(0.3f, 0.6f, 0.5f) * ((_e1378 * 0.8f) + (_e1380 * (0.15f + (0.5f * _e1383))))), vec3((_e1393 * 0.85f)));
if (((_e1397 < -0.235f) && (_e603 < 0.5f)) && (_e1402 > 0.01f)) {
let _e1405 = (*p_5)[1u];
let _e1408 = (0.1f / (-0.075f - _e1405));
let _e1409 = (*p_5)[0u];
let _e1413 = (*p_5)[0u];
param_111 = (vec2<f32>((_e1413 * 2.2f), 5.5f) * _e1408);
let _e1417 = noise_f((&param_111));
param_112 = ((vec2<f32>((_e1409 * 3.2f), 12f) * _e1408) + vec2((2f * _e1417)));
let _e1421 = noise_f((&param_112));
param_113 = vec3<f32>(0.86f, 0.8f, 0.77f);
param_114 = vec3<f32>(0.13f, 0.085f, 0.07f);
param_115 = vec3<f32>(0.82f, 0.84f, 0.88f);
let _e1422 = suGround_f((&param_113), (&param_114), (&param_115));
param_116 = ((_e1421 - 0.5f) * 18f);
let _e1425 = suBell_f((&param_116));
phi_7109_ = vec3<f32>(0f, 0f, 0f);
phi_7108_ = 0f;
phi_7107_ = 0i;
loop {
let _e1430 = phi_7109_;
let _e1432 = phi_7108_;
let _e1434 = phi_7107_;
local_3 = _e1432;
local_4 = _e1430;
if (_e1434 < 4i) {
let _e1436 = (_e1434 == 3i);
let _e1437 = (*p_5)[0u];
let _e1442 = (floor(((_e1437 + 0.2f) * 2.6666667f)) + f32(_e1434));
let _e1444 = select(1f, 1.8f, _e1436);
if _e1436 {
let _e1445 = (*p_5)[1u];
phi_7116_ = (-0.43f - _e1445);
} else {
phi_7116_ = (-0.235f - _e1405);
}
let _e1448 = phi_7116_;
let _e1449 = (*p_5)[0u];
if _e1436 {
phi_7117_ = ((0.58f + (0.9f * _e581)) - (0.6f * max(-(_e580), 0f)));
} else {
phi_7117_ = (((_e1442 + -0.5f) * 0.375f) - 0.2f);
}
let _e1460 = phi_7117_;
let _e1465 = max(_e1448, 0f);
let _e1468 = (((_e1449 - _e1460) + (_e1448 * 0.35f)) / ((0.135f * _e1444) + (0.12f * _e1465)));
param_117 = -0.012f;
param_118 = 0.015f;
param_119 = _e1448;
let _e1479 = suE_f((&param_117), (&param_118), (&param_119));
let _e1480 = ((exp((((-(_e1468) * _e1468) * _e1468) * _e1468)) * exp(((_e1465 * -6f) / _e1444))) * _e1479);
if _e1436 {
phi_7118_ = 0i;
} else {
param_120 = (_e1442 - 1f);
param_121 = false;
let _e1481 = suFilled_f((&param_120), (&param_121));
phi_7118_ = _e1481;
}
let _e1483 = phi_7118_;
let _e1490 = (_e1483 - (i32(floor((f32(_e1483) / f32(4i)))) * 4i));
let _e1492 = suIc[_e1490];
if (_e1483 == 1i) {
phi_7119_ = 0.15f;
} else {
let _e1497 = suLv[_e1490];
phi_7119_ = (0.4f + (0.7f * _e1497));
}
let _e1501 = phi_7119_;
let _e1507 = given.uTime;
param_122 = (vec2<f32>((_e1468 * 5f), (((_e1448 * 30f) / _e1444) + (0.6f * sin((_e1507 * 0.13f))))) + vec2((f32(_e1483) * 9f)));
let _e1517 = noise_f((&param_122));
param_123 = 0.1f;
param_124 = 0.9f;
param_125 = _e1517;
let _e1518 = suE_f((&param_123), (&param_124), (&param_125));
local_8 = (_e1430 + ((((_e1492 * _e1492) * _e1480) * _e1501) * _e1518));
local_9 = max(_e1432, _e1480);
continue;
} else {
break;
}
continuing {
let _e1603 = local_8;
phi_7109_ = _e1603;
let _e1606 = local_9;
phi_7108_ = _e1606;
phi_7107_ = (_e1434 + 1i);
}
}
let _e1523 = suAmb;
let _e1525 = suSun;
let _e1529 = local_3;
let _e1533 = suSun;
let _e1535 = local_4;
let _e1538 = given.uLevel;
let _e1542 = given.uMic;
let _e1546 = suNt;
let _e1551 = suSun;
phi_7113_ = ((_e1422 * (1f - (0.3f * _e1425))) * (((((_e1523 * 0.5f) + (_e1525 * 0.4f)) * (1f - (0.82f * _e1529))) + (((_e1533 * _e1535) * ((1.7f + (0.8f * _e1538)) + (0.5f * _e1542))) * (1f - (0.6f * _e1546)))) + ((_e1551 * _e621) * 0.2f)));
}
let _e1557 = phi_7113_;
let _e1559 = local_5;
let _e1562 = local_6;
return (_e1562 + (_e1557 * _e1559));
}
fn suE_ff(a_2: ptr<function, vec2<f32>>, b_3: ptr<function, vec2<f32>>, x_2: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_126: f32;
var param_127: f32;
var param_128: f32;
var param_129: f32;
var param_130: f32;
var param_131: f32;
let _e489 = (*a_2)[0u];
param_126 = _e489;
let _e491 = (*b_3)[0u];
param_127 = _e491;
let _e493 = (*x_2)[0u];
param_128 = _e493;
let _e494 = suE_f((&param_126), (&param_127), (&param_128));
let _e496 = (*a_2)[1u];
param_129 = _e496;
let _e498 = (*b_3)[1u];
param_130 = _e498;
let _e500 = (*x_2)[1u];
param_131 = _e500;
let _e501 = suE_f((&param_129), (&param_130), (&param_131));
return vec2<f32>(_e494, _e501);
}
fn suSc_f() -> vec3<f32> {
let _e480 = suForm[0u];
let _e482 = suForm[1u];
let _e485 = suForm[2u];
let _e486 = suForm[0u];
let _e487 = suForm[1u];
return vec3<f32>((_e480 + _e482), _e485, (_e486 + _e487));
}
fn suSh_f(pos: ptr<function, vec3<f32>>, me: ptr<function, i32>) -> f32 {
var param_132: f32;
var param_133: f32;
var param_134: f32;
var param_135: f32;
var param_136: f32;
var param_137: f32;
var phi_6703_: f32;
var phi_6702_: i32;
var phi_6705_: vec3<f32>;
var phi_6704_: vec3<f32>;
var phi_6710_: f32;
var local_10: f32;
suAo = 1f;
phi_6703_ = 1f;
phi_6702_ = 0i;
loop {
let _e488 = phi_6703_;
let _e490 = phi_6702_;
local_10 = _e488;
if (_e490 < 3i) {
let _e492 = (*me);
if (_e490 == _e492) {
phi_6710_ = _e488;
continue;
}
let _e494 = (_e490 < 2i);
phi_6705_ = vec3<f32>(0.21f, 0.21f, 0.21f);
phi_6704_ = vec3<f32>(1.3f, 0.21f, 1.15f);
if _e494 {
let _e497 = suAt[_e490][0u];
let _e499 = suForm[3u];
let _e502 = suAt[_e490][2u];
let _e506 = suAt[_e490][1u];
let _e508 = suSc_f();
let _e509 = suAt[_e490][2u];
phi_6705_ = (_e508 * _e509);
phi_6704_ = vec3<f32>(_e497, (_e499 * _e502), _e506);
}
let _e512 = phi_6705_;
let _e514 = phi_6704_;
let _e515 = (*pos);
let _e517 = ((_e515 - _e514) / _e512);
let _e518 = suL;
let _e519 = (_e518 / _e512);
let _e522 = (dot(_e517, _e519) / dot(_e519, _e519));
param_132 = -0.05f;
param_133 = 0.05f;
param_134 = (length((_e517 - (_e519 * _e522))) - 1.03f);
let _e527 = suE_f((&param_132), (&param_133), (&param_134));
param_135 = 0f;
param_136 = 0.1f;
param_137 = -(_e522);
let _e529 = suE_f((&param_135), (&param_136), (&param_137));
let _e532 = (*me);
if (_e532 > 8i) {
let _e543 = suAo;
suAo = (_e543 * (1f - (0.75f * exp((-5f * max((length(_e517.xz) - select(0.15f, 0.62f, _e494)), 0f))))));
}
phi_6710_ = (_e488 * mix(1f, _e527, _e529));
continue;
} else {
break;
}
continuing {
let _e546 = phi_6710_;
phi_6703_ = _e546;
phi_6702_ = (_e490 + 1i);
}
}
let _e549 = local_10;
return _e549;
}
fn suSq_f(x_3: ptr<function, f32>) -> f32 {
let _e480 = (*x_3);
let _e481 = (*x_3);
return (_e480 * _e481);
}
fn suWin_f(r_1: ptr<function, vec3<f32>>, soft: ptr<function, f32>) -> f32 {
var a_3: vec2<f32>;
var param_138: vec2<f32>;
var param_139: vec2<f32>;
var param_140: vec2<f32>;
var param_141: vec2<f32>;
var param_142: vec2<f32>;
var param_143: vec2<f32>;
let _e488 = (*r_1);
let _e491 = (*r_1);
let _e493 = (*r_1);
let _e498 = abs((vec2<f32>(dot(_e491, vec3<f32>(0.385f, 0f, -0.923f)), dot(_e493, vec3<f32>(0.684866f, 0.670667f, 0.28567f))) / vec2(max(dot(_e488, vec3<f32>(-0.619f, 0.742f, -0.258f)), 0.05f))));
let _e499 = (*soft);
let _e502 = (*soft);
param_138 = (vec2<f32>(0.36f, 0.46f) + vec2(_e499));
param_139 = (vec2<f32>(0.36f, 0.46f) - vec2(_e502));
param_140 = _e498;
let _e505 = suE_ff((&param_138), (&param_139), (&param_140));
let _e506 = (*soft);
param_141 = vec2<f32>(0.02f, 0.02f);
param_142 = vec2((0.02f + (_e506 * 1.6f)));
param_143 = _e498;
let _e510 = suE_ff((&param_141), (&param_142), (&param_143));
a_3 = (_e505 * _e510);
let _e513 = a_3[0u];
let _e515 = a_3[1u];
return (_e513 * _e515);
}
fn suPool_f(pos_1: ptr<function, vec3<f32>>, rd: ptr<function, vec3<f32>>, sky: ptr<function, vec3<f32>>) -> vec3<f32> {
var w_1: vec2<f32>;
var r_2: vec3<f32>;
var param_144: vec3<f32>;
var param_145: f32;
var param_146: f32;
var param_147: f32;
var param_148: f32;
var param_149: f32;
var q_2: vec3<f32>;
var param_150: f32;
var param_151: f32;
var param_152: f32;
var param_153: vec2<f32>;
var param_154: vec3<f32>;
var param_155: i32;
var param_156: f32;
var param_157: f32;
var param_158: f32;
var phi_6755_: vec3<f32>;
var phi_6754_: i32;
var phi_6756_: vec3<f32>;
var phi_6758_: vec3<f32>;
var phi_6760_: vec3<f32>;
var local_11: vec3<f32>;
var local_12: vec3<f32>;
let _e500 = (*pos_1);
let _e503 = (*pos_1);
let _e507 = given.uTime;
w_1 = ((_e500.xz * 2.2f) + (sin(((_e503.zx * 3.1f) + vec2((_e507 * 0.11f)))) * 0.3f));
let _e515 = w_1[0u];
let _e521 = w_1[1u];
let _e526 = w_1[1u];
let _e534 = (*rd);
let _e535 = reflect(_e534, normalize(vec3<f32>(((0.016f * cos((_e515 + (0.13f * _e507)))) + (0.01f * cos((2.3f * _e521)))), 1f, (0.02f * sin(((_e526 * 1.4f) - (0.17f * _e507)))))));
r_2 = _e535;
let _e536 = (*sky);
let _e538 = r_2[1u];
param_144 = _e535;
param_145 = 0.1f;
let _e543 = suWin_f((&param_144), (&param_145));
let _e544 = suSun;
let _e547 = suNt;
let _e552 = r_2[1u];
param_146 = (1f - clamp(_e552, 0f, 1f));
let _e555 = suSq_f((&param_146));
phi_6755_ = ((_e536 * mix(1.15f, 0.7f, clamp((2f * _e538), 0f, 1f))) + (((_e544 * _e543) * 0.25f) * (1f - (0.6f * _e547))));
phi_6754_ = 0i;
loop {
let _e559 = phi_6755_;
let _e561 = phi_6754_;
local_11 = _e559;
if (_e561 < 3i) {
let _e563 = (_e561 < 2i);
if _e563 {
let _e564 = suSc_f();
let _e567 = suAt[_e561][2u];
phi_6756_ = (_e564 * _e567);
} else {
phi_6756_ = vec3<f32>(0.21f, 0.21f, 0.21f);
}
let _e570 = phi_6756_;
let _e571 = (*pos_1);
if _e563 {
let _e574 = suAt[_e561][0u];
let _e576 = suForm[3u];
let _e579 = suAt[_e561][2u];
let _e583 = suAt[_e561][1u];
phi_6758_ = vec3<f32>(_e574, (_e576 * _e579), _e583);
} else {
phi_6758_ = vec3<f32>(1.3f, 0.21f, 1.15f);
}
let _e586 = phi_6758_;
let _e588 = ((_e571 - _e586) / _e570);
let _e589 = (_e535 / _e570);
let _e590 = dot(_e589, _e589);
let _e593 = (-(dot(_e588, _e589)) / _e590);
let _e595 = (_e588 + (_e589 * _e593));
let _e596 = dot(_e595, _e595);
param_147 = 0.03f;
param_148 = -0.03f;
param_149 = (sqrt(_e596) - 1f);
let _e599 = suE_f((&param_147), (&param_148), (&param_149));
let _e607 = (_e595 - (_e589 * sqrt((max((1f - _e596), 0f) / _e590))));
q_2 = _e607;
if _e563 {
let _e608 = suDark;
let _e613 = suIc[_e561];
let _e615 = q_2[1u];
let _e619 = given.uOwn[3i];
let _e623 = q_2[0u];
let _e628 = q_2[0u];
param_150 = -0.08f;
param_151 = 0.08f;
param_152 = ((((_e615 + 0.1f) + (0.4f * _e619)) + (0.16f * sin((_e623 * 8f)))) + (0.1f * sin(((_e628 * 17f) + 1f))));
let _e634 = suE_f((&param_150), (&param_151), (&param_152));
phi_6760_ = mix((vec3<f32>(0.6f, 0.34f, 0.14f) * (1f - (0.7f * _e608))), _e613, vec3(_e634));
} else {
phi_6760_ = vec3<f32>(0.4f, 0.03f, 0.04f);
}
let _e638 = phi_6760_;
let _e639 = suSun;
let _e643 = suL;
let _e649 = suAmb;
local_12 = mix(_e559, (_e638 * (((_e639 * 0.9f) * clamp((0.15f + (0.85f * dot(normalize((_e607 / _e570)), _e643))), 0f, 1f)) + (_e649 * 0.7f))), vec3((_e599 * step(0f, _e593))));
continue;
} else {
break;
}
continuing {
let _e696 = local_12;
phi_6755_ = _e696;
phi_6754_ = (_e561 + 1i);
}
}
let _e657 = (*pos_1)[0u];
let _e661 = (*pos_1)[2u];
param_153 = clamp(vec2<f32>((0.5f + (_e657 * 0.1f)), (1f - (_e661 * 0.09f))), vec2<f32>(0f, 0f), vec2<f32>(1f, 1f));
let _e666 = piece_f((&param_153));
let _e668 = suAns;
let _e671 = suIc[1i];
let _e672 = suSnow;
let _e675 = suAmb;
let _e677 = suSun;
let _e679 = (*pos_1);
param_154 = _e679;
param_155 = 9i;
let _e680 = suSh_f((&param_154), (&param_155));
param_156 = 0f;
param_157 = 1f;
param_158 = _e680;
let _e681 = suE_f((&param_156), (&param_157), (&param_158));
let _e692 = local_11;
return mix((((_e671 * mix(0.3f, 0.6f, _e672)) * ((_e675 * 0.8f) + ((_e677 * 0.3f) * _e681))) * (0.8f + (0.4f * clamp((_e666.w * _e668), 0f, 1f)))), _e692, vec3(clamp((0.3f + (0.65f * _e555)), 0f, 1f)));
}
fn suStrew_f(w_2: ptr<function, vec2<f32>>, shift: ptr<function, vec2<f32>>, dense: ptr<function, f32>, n_1: ptr<function, vec2<f32>>, shade: ptr<function, f32>) -> vec4<f32> {
var h_1: vec2<f32>;
var param_159: vec2<f32>;
var h2_: vec2<f32>;
var param_160: f32;
let _e488 = (*w_2);
let _e489 = floor(_e488);
param_159 = _e489;
let _e490 = hash22_f((&param_159));
h_1 = _e490;
let _e495 = fract(((_e490 * 37.31f) + (_e490.yx * 11.7f)));
h2_ = _e495;
(*n_1) = vec2<f32>(0f, 0f);
(*shade) = -1f;
let _e496 = (*dense);
let _e498 = h2_[0u];
let _e501 = clamp(((_e496 - _e498) * 6f), 0f, 1f);
if (_e501 <= 0.01f) {
return vec4<f32>(-1f, 0f, 0f, 0f);
}
let _e503 = (*w_2);
let _e506 = (*shift);
let _e511 = ((((_e503 - _e489) - vec2<f32>(0.5f, 0.5f)) - (_e506 * 0.5f)) - ((_e490 - vec2<f32>(0.5f, 0.5f)) * 0.2f));
let _e513 = h2_[1u];
let _e514 = step(0.8f, _e513);
let _e519 = given.uOwn[4i];
let _e523 = ((mix(0.12f, 0.18f, _e514) * _e501) * (1f + (0.6f * clamp(_e519, 0f, 1f))));
let _e526 = ((0.19f * (1f - _e514)) * _e501);
let _e531 = normalize((fract((_e495.yx * 23f)) - vec2<f32>(0.4983f, 0.4983f)));
let _e532 = (*shift);
let _e533 = (_e511 + _e532);
let _e535 = -(_e526);
(*shade) = (1f - (length((_e533 - (_e531 * clamp(dot(_e533, _e531), _e535, _e526)))) / _e523));
(*n_1) = ((_e511 - (_e531 * clamp(dot(_e511, _e531), _e535, _e526))) / vec2(_e523));
let _e548 = (*n_1);
let _e549 = length(_e548);
param_160 = _e549;
let _e551 = suSq_f((&param_160));
let _e556 = h_1[0u];
return vec4<f32>((1f - _e549), sqrt(clamp((1f - _e551), 0f, 1f)), _e556, _e514);
}
fn suShade_f(q_3: ptr<function, vec3<f32>>, pos_2: ptr<function, vec3<f32>>, n_2: ptr<function, vec3<f32>>, rd_1: ptr<function, vec3<f32>>, k_1: ptr<function, i32>, s: ptr<function, f32>, tp: ptr<function, vec2<f32>>, coat: ptr<function, f32>, px: ptr<function, f32>, tray: ptr<function, vec3<f32>>) -> vec3<f32> {
var param_161: f32;
var param_162: f32;
var param_163: f32;
var rh: vec2<f32>;
var param_164: vec2<f32>;
var param_165: f32;
var param_166: f32;
var param_167: f32;
var param_168: f32;
var param_169: f32;
var param_170: f32;
var param_171: f32;
var param_172: f32;
var param_173: f32;
var param_174: f32;
var param_175: vec3<f32>;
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
var check: vec2<f32>;
var param_188: vec2<f32>;
var param_189: vec2<f32>;
var param_190: vec2<f32>;
var param_191: vec3<f32>;
var param_192: i32;
var sp: vec4<f32>;
var param_193: vec2<f32>;
var param_194: vec2<f32>;
var param_195: f32;
var param_196: vec2<f32>;
var param_197: f32;
var param_198: f32;
var param_199: f32;
var param_200: f32;
var param_201: f32;
var param_202: f32;
var param_203: f32;
var m_1: vec4<f32>;
var param_204: vec2<f32>;
var param_205: vec3<f32>;
var param_206: f32;
var param_207: f32;
var param_208: f32;
var param_209: f32;
var param_210: f32;
var param_211: f32;
var ref_: vec3<f32>;
var param_212: f32;
var param_213: f32;
var param_214: vec3<f32>;
var param_215: f32;
var param_216: f32;
var param_217: f32;
var param_218: f32;
var phi_6712_: f32;
var phi_6713_: f32;
var phi_6714_: vec2<f32>;
var phi_6715_: vec2<f32>;
var phi_6718_: vec2<f32>;
var phi_6719_: f32;
var phi_6731_: vec3<f32>;
var phi_6730_: f32;
var phi_6729_: f32;
var phi_6728_: f32;
var phi_6732_: vec4<f32>;
var phi_6733_: vec3<f32>;
var phi_6736_: vec3<f32>;
var phi_6753_: vec3<f32>;
var phi_6749_: f32;
var phi_6742_: vec3<f32>;
var phi_6740_: f32;
var phi_6750_: vec3<f32>;
let _e552 = (*k_1);
let _e553 = (_e552 < 2i);
if _e553 {
let _e555 = (*tp)[1u];
phi_6712_ = _e555;
} else {
phi_6712_ = 0f;
}
let _e557 = phi_6712_;
if _e553 {
let _e558 = (*px);
let _e560 = (*px);
param_161 = (-0.006f - _e558);
param_162 = (0.006f + _e560);
let _e562 = (*s);
param_163 = _e562;
let _e563 = suE_f((&param_161), (&param_162), (&param_163));
phi_6713_ = _e563;
} else {
phi_6713_ = 0f;
}
let _e565 = phi_6713_;
let _e566 = suStrewn;
if _e553 {
let _e567 = (*q_3);
let _e569 = (*q_3);
phi_6714_ = (_e567.xz / vec2((length(_e569.xz) + 0.0001f)));
} else {
phi_6714_ = vec2<f32>(1f, 0f);
}
let _e576 = phi_6714_;
rh = _e576;
if _e553 {
phi_6715_ = (((_e576 * _e557) * 12f) + vec2<f32>(60f, 60f));
} else {
let _e580 = (*pos_2);
phi_6715_ = ((_e580.xz * mat2x2<f32>(vec2<f32>(0.8f, 0.6f), vec2<f32>(-0.6f, 0.8f))) * 7.5f);
}
let _e585 = phi_6715_;
let _e586 = suFine;
let _e588 = cos(_e557);
let _e590 = rh[0u];
let _e595 = rh[1u];
let _e597 = vec3<f32>((_e590 * _e588), -(sin(_e557)), (_e595 * _e588));
let _e598 = rh[1u];
let _e600 = rh[0u];
let _e601 = vec3<f32>(-(_e598), 0f, _e600);
let _e602 = (*tray);
if (_e565 > 0.99f) {
phi_6719_ = 0f;
} else {
if _e553 {
let _e605 = (*tp)[0u];
phi_6718_ = vec2<f32>((_e605 * 34f), (_e557 * 40f));
} else {
let _e609 = (*pos_2);
phi_6718_ = ((_e609.xz * 1.3f) + vec2<f32>(4f, 4f));
}
let _e614 = phi_6718_;
param_164 = _e614;
let _e615 = noise_f((&param_164));
phi_6719_ = _e615;
}
let _e617 = phi_6719_;
param_165 = 0.03f;
param_166 = 0.008f;
let _e618 = (*px);
param_167 = _e618;
let _e619 = suE_f((&param_165), (&param_166), (&param_167));
if _e553 {
let _e621 = (*tp)[0u];
let _e623 = (*k_1);
param_168 = (((_e557 + (0.06f * sin(((_e621 * 4f) + f32(_e623))))) - 1.75f) * 3.6f);
let _e631 = suBell_f((&param_168));
param_169 = 0.03f;
param_170 = 0.005f;
let _e635 = (*px);
param_171 = _e635;
let _e636 = suE_f((&param_169), (&param_170), (&param_171));
let _e640 = suDark;
let _e644 = (*k_1);
let _e646 = suIc[_e644];
let _e647 = suSnow;
let _e653 = given.uOwn[4i];
let _e658 = (*q_3)[0u];
let _e661 = (*q_3)[2u];
param_172 = -0.2f;
param_173 = 0.2f;
param_174 = (sin(((_e658 * 19f) + (1.6f * sin((_e661 * 7f))))) - 0.3f);
let _e668 = suE_f((&param_172), (&param_173), (&param_174));
let _e676 = given.uKind[4i];
param_175 = _e676;
let _e677 = suInk_f((&param_175));
let _e681 = (*coat);
let _e685 = (*coat);
let _e689 = given.uOwn[6i];
let _e691 = max(-(_e689), 0f);
let _e693 = (*k_1);
let _e695 = suIc[_e693];
param_176 = 0.01f;
param_177 = -0.01f;
let _e696 = (*s);
param_178 = _e696;
let _e697 = suE_f((&param_176), (&param_177), (&param_178));
param_179 = 0.05f;
param_180 = 0.11f;
let _e701 = (*s);
param_181 = _e701;
let _e702 = suE_f((&param_179), (&param_180), (&param_181));
param_182 = 1.75f;
param_183 = 1.2f;
param_184 = _e557;
let _e703 = suE_f((&param_182), (&param_183), (&param_184));
let _e705 = (*coat);
param_185 = 0.04f;
param_186 = 0.015f;
let _e708 = (*px);
param_187 = _e708;
let _e709 = suE_f((&param_185), (&param_186), (&param_187));
phi_6731_ = mix(mix(mix(mix((mix(vec3<f32>(0.5f, 0.215f, 0.07f), vec3<f32>(0.78f, 0.52f, 0.24f), vec3(_e631)) * (0.84f + ((0.3f * _e617) * _e636))), vec3<f32>(0.16f, 0.08f, 0.05f), vec3((0.6f * _e640))), mix(_e646, (vec3<f32>(0.85f, 0.8f, 0.74f) - vec3((0.4f * _e647))), vec3(((0.85f * clamp(-(_e653), 0f, 1f)) * _e668))), vec3(_e565)), ((mix(vec3<f32>(0.75f, 0.3f, 0.3f), _e677, vec3<f32>(0.5f, 0.5f, 0.5f)) * 0.75f) + vec3<f32>(0.16f, 0.16f, 0.16f)), vec3((0.85f * _e681))), _e695, vec3((_e691 * _e697)));
phi_6730_ = _e566;
phi_6729_ = (((_e702 * _e703) * (1f - _e705)) * _e709);
phi_6728_ = max(max(_e565, _e685), _e691);
} else {
let _e715 = given.uOwn[7i];
let _e720 = (*px);
let _e723 = vec2((0.1f + (_e720 * 9f)));
let _e725 = (*pos_2);
param_188 = -(_e723);
param_189 = _e723;
param_190 = sin((_e725.xz * 6f));
let _e729 = suE_ff((&param_188), (&param_189), (&param_190));
check = _e729;
let _e730 = suDark;
let _e736 = given.uOwn[4i];
let _e741 = check[0u];
let _e743 = check[1u];
phi_6731_ = mix(_e602, (vec3<f32>(0.86f, 0.82f, 0.78f) * (1f - (0.7f * _e730))), vec3(((0.4f * clamp(-(_e736), 0f, 1f)) * (_e741 + _e743))));
phi_6730_ = (_e566 * ((0.1f + (0.4f * _e617)) * (1f - max(_e715, 0f))));
phi_6729_ = _e619;
phi_6728_ = _e565;
}
let _e749 = phi_6731_;
let _e751 = phi_6730_;
let _e753 = phi_6729_;
let _e755 = phi_6728_;
let _e756 = (*pos_2);
let _e757 = (*n_2);
let _e760 = (*k_1);
param_191 = (_e756 + (_e757 * 0.02f));
param_192 = select(9i, _e760, _e553);
let _e762 = suSh_f((&param_191), (&param_192));
phi_6753_ = vec3<f32>(0f, 0f, 0f);
phi_6749_ = _e755;
phi_6742_ = _e749;
if (_e753 > 0.003f) {
let _e764 = suL;
let _e767 = _e601.xz;
let _e768 = suL;
param_193 = (_e585 * _e586);
param_194 = (((_e576 * dot(_e764, _e597)) + (_e767 * dot(_e768, _e601))) * 0.2f);
param_195 = _e751;
let _e773 = suStrew_f((&param_193), (&param_194), (&param_195), (&param_196), (&param_197));
let _e774 = param_196;
let _e775 = param_197;
sp = _e773;
param_198 = -0.1f;
param_199 = 0.4f;
param_200 = _e775;
let _e777 = suE_f((&param_198), (&param_199), (&param_200));
let _e782 = (*px);
param_201 = 0f;
param_202 = ((_e782 * 30f) + 0.04f);
let _e786 = sp[0u];
param_203 = _e786;
let _e787 = suE_f((&param_201), (&param_202), (&param_203));
let _e788 = (_e787 * _e753);
if _e553 {
param_204 = clamp((vec2<f32>(0.5f, 0.5f) + ((_e576 * _e557) * vec2<f32>(0.3f, -0.3f))), vec2<f32>(0f, 0f), vec2<f32>(1f, 1f));
let _e793 = piece_f((&param_204));
phi_6732_ = _e793;
} else {
phi_6732_ = vec4<f32>(0f, 0f, 0f, 0f);
}
let _e795 = phi_6732_;
m_1 = _e795;
let _e797 = sp[2u];
if (_e797 < 0.6f) {
let _e799 = sp[2u];
let _e804 = given.uKind[i32((_e799 * 8.3f))];
param_205 = _e804;
let _e805 = suInk_f((&param_205));
phi_6733_ = _e805;
} else {
let _e806 = sp[2u];
let _e808 = i32((_e806 * 25f));
let _e817 = suIc[(_e808 - (i32(floor((f32(_e808) / f32(4i)))) * 4i))];
phi_6733_ = _e817;
}
let _e819 = phi_6733_;
let _e821 = sp[3u];
let _e822 = suSnow;
let _e826 = mix(_e819, vec3<f32>(0.88f, 0.86f, 0.84f), vec3(max(_e821, (0.3f * _e822))));
let _e828 = m_1[3u];
if (_e828 > 0.004f) {
let _e831 = m_1[3u];
phi_6736_ = ((_e795.xyz / vec3(_e831)) * 1.1f);
} else {
phi_6736_ = _e826;
}
let _e836 = phi_6736_;
let _e837 = m_1[3u];
let _e838 = suAns;
let _e843 = vec3(_e788);
let _e845 = (*n_2);
let _e846 = (*n_2);
let _e848 = sp[1u];
(*n_2) = normalize(mix(_e845, normalize(((((_e846 * (0.25f + _e848)) + (_e597 * dot(_e774, _e576))) + (_e601 * dot(_e774, _e767))) + vec3<f32>(0f, 0.0001f, 0f))), _e843));
let _e861 = (*n_2);
let _e862 = suL;
let _e863 = (*rd_1);
param_206 = clamp(dot(_e861, normalize((_e862 - _e863))), 0f, 1f);
let _e868 = suSq_f((&param_206));
param_207 = _e868;
let _e869 = suSq_f((&param_207));
param_208 = _e869;
let _e870 = suSq_f((&param_208));
let _e871 = m_1[3u];
let _e872 = suAns;
let _e877 = sp[3u];
let _e879 = given.uKeys;
let _e886 = suSun;
let _e888 = sp[3u];
let _e893 = sp[1u];
let _e895 = suSun;
let _e901 = given.uHits;
phi_6753_ = (((((((vec3<f32>(1f, 0.93f, 0.84f) * clamp((_e871 * _e872), 0f, 1f)) * 0.35f) + vec3((_e877 * (0.15f + _e879)))) * _e870) * _e788) * _e886) + (_e895 * ((((0.3f + (0.5f * _e888)) * _e879) * _e788) * _e893)));
phi_6749_ = (_e755 * (1f - _e788));
phi_6742_ = (mix((_e749 * (1f - (((0.55f * _e753) * _e777) * _e762))), mix(_e826, _e836, vec3(clamp((_e837 * _e838), 0f, 1f))), _e843) * (1f + ((0.6f * _e901) * _e788)));
}
let _e907 = phi_6753_;
let _e909 = phi_6749_;
let _e911 = phi_6742_;
let _e912 = (*n_2);
let _e913 = suL;
let _e914 = dot(_e912, _e913);
if _e553 {
param_209 = -0.1f;
param_210 = 0.4f;
let _e916 = (*q_3)[1u];
param_211 = _e916;
let _e917 = suE_f((&param_209), (&param_210), (&param_211));
phi_6740_ = mix(0.35f, 1f, _e917);
} else {
let _e920 = suAo;
phi_6740_ = (mix(0.6f, 1f, _e762) * _e920);
}
let _e923 = phi_6740_;
let _e924 = suSun;
let _e934 = suAmb;
let _e936 = (*n_2)[1u];
let _e940 = (*tray);
let _e941 = suSun;
let _e943 = suAmb;
let _e947 = (*n_2)[1u];
let _e955 = (_e911 * ((((_e924 * mix(clamp(_e914, 0f, 1f), clamp(((_e914 + 0.22f) * 0.8196721f), 0f, 1f), _e755)) * _e762) * mix(_e923, 1f, _e755)) + (((_e934 * (0.55f + (0.45f * _e936))) + ((_e940 * ((_e941 * 0.2f) + (_e943 * 0.6f))) * clamp((0.5f - (0.6f * _e947)), 0f, 1f))) * _e923)));
let _e956 = (*rd_1);
let _e957 = (*n_2);
let _e958 = reflect(_e956, _e957);
ref_ = _e958;
let _e959 = (*n_2);
let _e960 = (*rd_1);
param_212 = (1f - clamp(dot(_e959, -(_e960)), 0f, 1f));
let _e965 = suSq_f((&param_212));
param_213 = _e965;
let _e966 = suSq_f((&param_213));
let _e968 = (0.05f + (0.6f * _e966));
let _e970 = given.uTone;
let _e972 = suSnow;
let _e976 = (_e909 * (mix(0.75f, 1.25f, _e970) * (1f - (0.85f * _e972))));
phi_6750_ = _e955;
if (_e976 > 0.001f) {
param_214 = _e958;
param_215 = mix(0.13f, 0.05f, _e970);
let _e979 = suWin_f((&param_214), (&param_215));
let _e980 = suSun;
let _e984 = suNt;
let _e992 = suAmb;
let _e993 = suSun;
param_216 = -0.2f;
param_217 = 0.6f;
let _e998 = ref_[1u];
param_218 = _e998;
let _e999 = suE_f((&param_216), (&param_217), (&param_218));
phi_6750_ = (_e955 + (((((((_e980 * 0.2f) + vec3<f32>(0.5f, 0.5f, 0.5f)) * _e979) * (1f - (0.6f * _e984))) * (0.5f + (0.5f * _e968))) + (((_e992 + (_e993 * 0.3f)) * (_e968 * 0.35f)) * _e999)) * _e976));
}
let _e1005 = phi_6750_;
return (_e1005 + _e907);
}
fn suB_f(y: ptr<function, f32>) -> f32 {
let _e481 = suForm[2u];
let _e482 = (*y);
let _e484 = suForm[3u];
return (_e481 * select(1f, 1.45f, (_e482 < _e484)));
}
fn suIce_f(th: ptr<function, f32>, ph: ptr<function, f32>, k_2: ptr<function, i32>, tip: ptr<function, f32>) -> f32 {
var param_219: f32;
var param_220: f32;
var param_221: f32;
var param_222: f32;
var param_223: f32;
var param_224: f32;
var param_225: f32;
var param_226: f32;
var phi_6690_: f32;
var phi_6689_: i32;
var phi_6691_: f32;
var phi_6695_: f32;
var local_13: f32;
let _e491 = (*k_2);
let _e493 = select(13f, 19f, (_e491 == 0i));
let _e494 = (*k_2);
let _e496 = (f32(_e494) * 41f);
let _e497 = (*th);
let _e499 = ((_e497 * 0.15915494f) * _e493);
let _e502 = (*k_2);
let _e504 = suLv[_e502];
let _e508 = given.uLevel;
let _e513 = given.uOwn[3i];
let _e515 = (((0.84f + (0.22f * _e504)) + (0.06f * _e508)) + (0.32f * _e513));
let _e516 = (*th);
let _e522 = (*ph);
(*tip) = 0f;
phi_6690_ = ((_e515 + (0.05f * sin(((_e516 * 3f) + _e496)))) - _e522);
phi_6689_ = 0i;
loop {
let _e525 = phi_6690_;
let _e527 = phi_6689_;
local_13 = _e525;
if ((_e527 < 2i) && (_e525 < 0.3f)) {
let _e532 = (floor((_e499 - 0.5f)) + f32(_e527));
let _e536 = (_e532 - (_e493 * floor((_e532 / _e493))));
param_219 = (((_e536 * 7.3f) + _e496) + 1f);
let _e540 = suH_f((&param_219));
let _e542 = fract((_e540 * 57.31f));
let _e553 = (((0.2f + (0.17f * _e542)) * 6.2831855f) / _e493);
let _e557 = (*k_2);
let _e559 = suLv[_e557];
let _e563 = suAns;
let _e565 = i32(_e536);
let _e575 = given.uBands[(_e565 - (i32(floor((f32(_e565) / f32(16i)))) * 16i))];
let _e582 = (*ph);
let _e584 = ((_e582 - _e515) - ((((0.1f + ((0.62f * _e540) * _e540)) + ((0.3f * _e559) * _e542)) + (((0.36f * _e563) * _e575) * _e540)) * (1f + (0.7f * _e513))));
if (_e584 > 0.3f) {
phi_6695_ = _e525;
continue;
}
param_220 = (_e584 + 0.07f);
let _e587 = suSq_f((&param_220));
let _e590 = (1f / (1f + (60f * _e587)));
let _e591 = (_e590 * _e590);
let _e592 = (*k_2);
phi_6691_ = _e553;
if (((_e592 == 0i) && (_e536 > 2.5f)) && (_e536 < 3.5f)) {
let _e600 = given.uTime;
phi_6691_ = (_e553 * (1f + ((0.3f * _e591) * (0.5f + (0.5f * sin((_e600 * 0.31f)))))));
}
let _e609 = phi_6691_;
let _e616 = ((_e609 * (0.72f + (0.3f * _e591))) - length(vec3<f32>((((((_e499 - _e532) - 0.5f) - (0.5f * (_e542 - 0.5f))) * 6.2831855f) / _e493), max(_e584, 0f), 0.03f)));
param_221 = -0.02f;
param_222 = 0.06f;
param_223 = _e616;
let _e617 = suE_f((&param_221), (&param_222), (&param_223));
let _e619 = (*tip);
(*tip) = (_e619 + (_e591 * _e617));
param_224 = -(_e525);
param_225 = -(_e616);
param_226 = 0.11f;
let _e623 = smin_f((&param_224), (&param_225), (&param_226));
phi_6695_ = -(_e623);
continue;
} else {
break;
}
continuing {
let _e626 = phi_6695_;
phi_6690_ = _e626;
phi_6689_ = (_e527 + 1i);
}
}
let _e629 = local_13;
return _e629;
}
fn suBun_f(q_4: ptr<function, vec3<f32>>, k_3: ptr<function, i32>) -> f32 {
var param_227: f32;
var e: vec2<f32>;
var param_228: f32;
var param_229: f32;
var param_230: f32;
var param_231: i32;
var param_232: f32;
var param_233: f32;
var param_234: f32;
var param_235: f32;
var param_236: f32;
var param_237: f32;
var param_238: f32;
var phi_6696_: f32;
var phi_6700_: f32;
var phi_1135_: bool;
var phi_6701_: f32;
let _e495 = suForm[1u];
let _e497 = (*q_4)[1u];
param_227 = _e497;
let _e498 = suB_f((&param_227));
let _e499 = vec2<f32>(_e495, _e498);
let _e500 = (*q_4);
let _e505 = suForm[0u];
let _e507 = (*q_4)[1u];
let _e509 = suForm[3u];
let _e512 = (vec2<f32>(((length(_e500.xz) + 0.0001f) - _e505), (_e507 - _e509)) / _e499);
e = _e512;
let _e514 = (length(_e512) + 0.0001f);
let _e517 = (length((_e512 / _e499)) / _e514);
suS = -9f;
suCoat = 0f;
let _e519 = given.uCue;
let _e520 = (_e519 > 0.002f);
let _e524 = given.uOwn[6i];
let _e525 = abs(_e524);
let _e531 = ((select(1.085f, 1.13f, _e520) + (0.16f * _e525)) + (0.16f * max(-(_e524), 0f)));
if (_e514 > (_e531 + 0.05f)) {
return ((_e514 - _e531) / _e517);
}
let _e537 = (*q_4)[0u];
let _e539 = (*q_4)[2u];
let _e543 = e[0u];
let _e545 = e[1u];
suTh = vec2<f32>(atan2(_e537, -(_e539)), abs(atan2(_e543, _e545)));
phi_6696_ = _e514;
if (_e524 > 0f) {
let _e552 = suTh[0u];
let _e559 = suTh[1u];
param_228 = sin(_e559);
let _e561 = suSq_f((&param_228));
phi_6696_ = (_e514 - (((0.16f * _e524) * (abs(cos((_e552 * 8f))) - 0.45f)) * _e561));
}
let _e565 = phi_6696_;
phi_6700_ = _e565;
if (_e524 < 0f) {
let _e569 = suTh[0u];
let _e572 = suTh[1u];
let _e579 = suTh[1u];
let _e583 = suTh[1u];
let _e585 = suTh[1u];
phi_6700_ = (_e565 + ((((0.16f * _e524) * (abs(cos(((_e569 * 4f) + (5.5f * _e572)))) - 0.4f)) * sin(_e579)) + ((0.3f * _e524) * exp(((-9f * _e583) * _e585)))));
}
let _e592 = phi_6700_;
let _e594 = suTh[0u];
param_229 = _e594;
let _e596 = suTh[1u];
param_230 = _e596;
let _e597 = (*k_3);
param_231 = _e597;
let _e598 = suIce_f((&param_229), (&param_230), (&param_231), (&param_232));
let _e599 = param_232;
suS = _e598;
let _e600 = suS;
let _e602 = clamp((_e600 * 7.692308f), 0f, 1f);
let _e608 = ((0.052f + (0.03f * _e599)) * sqrt((_e602 * (2f - _e602))));
let _e609 = (*k_3);
let _e610 = (_e609 == 0i);
phi_1135_ = _e610;
if _e610 {
phi_1135_ = _e520;
}
let _e612 = phi_1135_;
phi_6701_ = _e608;
if _e612 {
let _e616 = suTh[0u];
let _e622 = suTh[0u];
let _e627 = suTh[1u];
let _e628 = ((((0.2f + (2.6f * (1f - _e519))) + (0.12f * sin(((_e616 * 5f) + 1f)))) + (0.07f * sin((_e622 * 11f)))) - _e627);
param_233 = 0f;
param_234 = 0.35f;
param_235 = _e519;
let _e629 = suE_f((&param_233), (&param_234), (&param_235));
let _e631 = clamp((_e628 * 8.333334f), 0f, 1f);
param_236 = 0f;
param_237 = 0.02f;
param_238 = _e628;
let _e632 = suE_f((&param_236), (&param_237), (&param_238));
suCoat = (_e632 * _e629);
phi_6701_ = (_e608 + ((0.045f * sqrt((_e631 * (2f - _e631)))) * _e629));
}
let _e641 = phi_6701_;
return ((((_e592 - 1f) - _e641) / _e517) * (1f - (0.4f * _e525)));
}
fn suBuns_f(p_6: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_239: f32;
var param_240: f32;
var param_241: f32;
var ro: vec3<f32>;
var rd_2: vec3<f32>;
var param_242: vec3<f32>;
var param_243: vec3<f32>;
var param_244: vec3<f32>;
var param_245: vec3<f32>;
var param_246: vec3<f32>;
var param_247: vec3<f32>;
var param_248: f32;
var param_249: f32;
var param_250: f32;
var param_251: f32;
var param_252: f32;
var param_253: f32;
var param_254: f32;
var cl: vec3<f32>;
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
var n_3: vec3<f32>;
var param_266: f32;
var param_267: f32;
var param_268: f32;
var param_269: f32;
var param_270: f32;
var q_5: vec3<f32>;
var param_271: f32;
var param_272: f32;
var param_273: f32;
var param_274: vec3<f32>;
var param_275: i32;
var param_276: f32;
var param_277: f32;
var param_278: f32;
var param_279: f32;
var param_280: f32;
var param_281: f32;
var param_282: vec3<f32>;
var param_283: vec3<f32>;
var param_284: vec3<f32>;
var param_285: vec3<f32>;
var param_286: i32;
var param_287: f32;
var param_288: vec2<f32>;
var param_289: f32;
var param_290: f32;
var param_291: vec3<f32>;
var param_292: vec3<f32>;
var param_293: vec3<f32>;
var param_294: vec3<f32>;
var pane: vec2<f32>;
var param_295: vec2<f32>;
var param_296: vec2<f32>;
var param_297: vec2<f32>;
var param_298: vec2<f32>;
var param_299: vec2<f32>;
var param_300: vec2<f32>;
var h_2: vec2<f32>;
var param_301: vec2<f32>;
var param_302: vec3<f32>;
var param_303: vec2<f32>;
var param_304: vec2<f32>;
var param_305: f32;
var param_306: f32;
var param_307: f32;
var param_308: f32;
var at: vec3<f32>;
var g_1: vec3<f32>;
var param_309: f32;
var param_310: f32;
var param_311: f32;
var param_312: f32;
var param_313: f32;
var q_6: vec3<f32>;
var param_314: f32;
var param_315: f32;
var param_316: f32;
var param_317: f32;
var param_318: f32;
var param_319: f32;
var phi_6765_: f32;
var phi_6770_: vec3<f32>;
var phi_6768_: f32;
var phi_6766_: i32;
var phi_2762_: bool;
var phi_7001_: vec3<f32>;
var phi_7000_: f32;
var local_14: f32;
var local_15: vec3<f32>;
var local_16: f32;
var phi_6925_: vec3<f32>;
var phi_6773_: f32;
var phi_6924_: vec3<f32>;
var phi_6772_: f32;
var phi_6771_: i32;
var phi_6968_: f32;
var phi_6945_: vec3<f32>;
var phi_6774_: f32;
var phi_6776_: vec3<f32>;
var phi_6814_: vec3<f32>;
var phi_6809_: f32;
var phi_6805_: vec3<f32>;
var phi_6792_: f32;
var phi_6789_: f32;
var phi_6783_: f32;
var phi_6780_: i32;
var phi_6779_: f32;
var phi_6778_: i32;
var phi_6888_: f32;
var phi_6873_: vec2<f32>;
var phi_6857_: f32;
var phi_3267_: bool;
var phi_6787_: f32;
var phi_6785_: i32;
var phi_6802_: vec3<f32>;
var phi_6794_: vec3<f32>;
var phi_3335_: bool;
var phi_7050_: f32;
var phi_7035_: f32;
var phi_3356_: bool;
var phi_7042_: f32;
var phi_7012_: i32;
var phi_3390_: bool;
var phi_3401_: bool;
var phi_3402_: bool;
var phi_7082_: vec3<f32>;
var phi_7073_: f32;
var phi_7016_: i32;
var phi_6898_: f32;
var phi_6882_: vec2<f32>;
var phi_6867_: f32;
var phi_7077_: vec3<f32>;
var phi_7068_: f32;
var phi_7047_: f32;
var phi_7041_: f32;
var phi_7032_: f32;
var phi_7011_: i32;
var phi_7006_: f32;
var phi_6890_: f32;
var phi_6874_: vec2<f32>;
var phi_6859_: f32;
var phi_6887_: f32;
var phi_6872_: vec2<f32>;
var phi_6856_: f32;
var phi_6850_: vec3<f32>;
var phi_6838_: f32;
var phi_6886_: f32;
var phi_6871_: vec2<f32>;
var phi_6855_: f32;
var phi_6849_: vec3<f32>;
var phi_6843_: f32;
var phi_6837_: f32;
var phi_6941_: vec3<f32>;
var phi_7088_: vec3<f32>;
var phi_7004_: f32;
var phi_6940_: vec3<f32>;
var phi_6964_: vec3<f32>;
var phi_7086_: vec3<f32>;
var phi_7002_: f32;
var phi_6946_: vec3<f32>;
var local_17: f32;
var local_18: f32;
var local_19: f32;
var local_20: vec3<f32>;
var phi_6983_: vec3<f32>;
var local_21: f32;
var phi_3772_: bool;
var phi_6981_: vec3<f32>;
var phi_6976_: i32;
var phi_6986_: vec3<f32>;
var phi_6989_: vec3<f32>;
var phi_6991_: f32;
var phi_7094_: vec3<f32>;
var local_22: vec3<f32>;
var local_23: f32;
var local_24: vec3<f32>;
var local_25: vec3<f32>;
var local_26: f32;
var local_27: f32;
var local_28: vec3<f32>;
var local_29: vec3<f32>;
var local_30: f32;
var local_31: vec3<f32>;
var local_32: f32;
var local_33: f32;
var local_34: f32;
var local_35: i32;
var local_36: f32;
var local_37: f32;
var local_38: vec2<f32>;
var local_39: f32;
var local_40: f32;
let _e573 = given.uRes[0u];
let _e574 = suPx;
param_239 = 1f;
param_240 = 0.6f;
param_241 = (_e573 * _e574);
let _e576 = suE_f((&param_239), (&param_240), (&param_241));
let _e579 = (*p_6)[0u];
(*p_6)[0u] = (_e579 + (0.17f * _e576));
let _e583 = given.uOwn[1i];
let _e584 = clamp(_e583, 0f, 1f);
let _e586 = clamp(-(_e583), 0f, 1f);
let _e589 = given.uOwn[5i];
let _e591 = clamp(-(_e589), 0f, 1f);
let _e592 = clamp(_e589, 0f, 1f);
let _e593 = (0.5f * _e586);
suForm = vec4<f32>(_e593, (1f - _e593), ((0.5f + (0.42f * _e584)) - (0.08f * _e586)), ((0.42f + (0.3f * _e584)) - (0.06f * _e586)));
let _e606 = given.uOwn[4i];
let _e610 = given.uTexture;
suStrewn = ((0.6f + (0.6f * _e606)) + (0.06f * _e610));
suFine = exp2((-0.9f * clamp(_e606, 0f, 1f)));
let _e616 = suGold;
let _e617 = suNt;
let _e622 = given.uLoop;
suL = normalize((mix(vec3<f32>(-0.6f, 0.62f, -0.5f), vec3<f32>(-0.75f, 0.34f, -0.5f), vec3(max(_e616, _e617))) + vec3<f32>(0f, 0f, (0.1f * sin((6.2831855f * _e622))))));
suAt[0i] = vec3<f32>(-1.75f, 1.25f, 1.5f);
suAt[1i] = vec3<f32>(1f, 3.2f, 1f);
let _e632 = given.uTime;
let _e644 = ((vec3<f32>((0.05f * sin((_e632 * 0.07f))), 1.2f, (-2f + (0.06f * sin((_e632 * 0.05f))))) + (vec3<f32>(-0.15f, -0.4f, 0.75f) * _e591)) + (vec3<f32>(0f, 2.2f, -2.6f) * _e592));
ro = _e644;
let _e648 = ((0.165f + (0.33f * _e592)) - (0.1f * _e591));
let _e649 = cos(_e648);
let _e650 = sin(_e648);
let _e651 = suPx;
let _e652 = (0.75f * _e651);
let _e653 = (*p_6)[0u];
let _e655 = (*p_6)[1u];
let _e659 = (*p_6)[1u];
let _e664 = normalize(vec3<f32>(_e653, ((_e655 * _e649) - (1.5f * _e650)), ((_e659 * _e650) + (1.5f * _e649))));
rd_2 = _e664;
param_242 = vec3<f32>(0.8f, 0.47f, 0.45f);
param_243 = vec3<f32>(0.085f, 0.05f, 0.045f);
param_244 = vec3<f32>(0.72f, 0.76f, 0.82f);
let _e665 = suGround_f((&param_242), (&param_243), (&param_244));
param_245 = vec3<f32>(0.86f, 0.66f, 0.46f);
param_246 = vec3<f32>(0.16f, 0.12f, 0.12f);
param_247 = vec3<f32>(0.58f, 0.66f, 0.74f);
let _e666 = suGround_f((&param_245), (&param_246), (&param_247));
let _e667 = suAmb;
let _e668 = suSun;
let _e669 = suNt;
let _e674 = (_e666 * (_e667 + (_e668 * (0.4f - (0.25f * _e669)))));
let _e676 = rd_2[1u];
if (_e676 < -0.002f) {
let _e679 = ro[1u];
let _e681 = rd_2[1u];
phi_6765_ = (-(_e679) / _e681);
} else {
phi_6765_ = 10000f;
}
let _e684 = phi_6765_;
let _e687 = given.uOwn[7i];
let _e689 = max(-(_e687), 0f);
let _e692 = (_e684 * (1f + (60f * _e689)));
phi_6770_ = vec3<f32>(0f, 0f, 0f);
phi_6768_ = 1f;
phi_6766_ = 0i;
loop {
let _e694 = phi_6770_;
let _e696 = phi_6768_;
let _e698 = phi_6766_;
local_14 = _e696;
local_15 = _e694;
local_16 = _e696;
let _e699 = (_e698 < 13i);
phi_2762_ = _e699;
if _e699 {
let _e701 = given.uHits;
phi_2762_ = (_e701 > 0.003f);
}
let _e704 = phi_2762_;
if _e704 {
let _e705 = f32(_e698);
param_248 = ((_e705 * 3.7f) + 2f);
let _e708 = suH_f((&param_248));
let _e710 = fract((_e708 * 71.7f));
let _e712 = given.uHits;
let _e713 = (1f - _e712);
let _e714 = (*p_6);
let _e733 = (_e714 - vec2<f32>(((-0.6f + (0.09f * _e705)) + ((_e708 - 0.5f) * (0.1f + (0.16f * _e713)))), ((0.12f - ((0.3f * _e710) * _e708)) + ((0.2f * _e712) * abs(cos(((_e713 * 4.5f) + _e710)))))));
if (dot(_e733, _e733) > 0.0025f) {
phi_7001_ = _e694;
phi_7000_ = _e696;
continue;
}
let _e738 = ((_e710 * 9f) + (2.5f * _e713));
let _e741 = vec2<f32>(cos(_e738), sin(_e738));
let _e746 = length((_e733 - (_e741 * clamp(dot(_e733, _e741), -0.026f, 0.026f))));
let _e748 = suPx;
let _e751 = suPx;
param_249 = (1f + (80f * _e748));
param_250 = (1f - (80f * _e751));
param_251 = (_e746 * 76.92307f);
let _e754 = suE_f((&param_249), (&param_250), (&param_251));
param_252 = 0f;
param_253 = 0.3f;
param_254 = _e712;
let _e755 = suE_f((&param_252), (&param_253), (&param_254));
let _e757 = ((_e754 * _e755) * _e696);
let _e760 = given.uKind[4i];
let _e764 = suAmb;
let _e765 = suSun;
phi_7001_ = (_e694 + ((mix(vec3<f32>(0.85f, 0.8f, 0.7f), _e760, vec3(_e710)) * _e757) * (_e764 + (_e765 * (0.8f - (_e746 * 23.076923f))))));
phi_7000_ = (_e696 - _e757);
continue;
} else {
break;
}
continuing {
let _e774 = phi_7001_;
let _e776 = phi_7000_;
phi_6770_ = _e774;
phi_6768_ = _e776;
phi_6766_ = (_e698 + 1i);
}
}
let _e778 = (_e644 - vec3<f32>(1.3f, 0.21f, 1.15f));
let _e781 = (_e778 - (_e664 * dot(_e778, _e664)));
cl = _e781;
let _e783 = cl[1u];
let _e786 = clamp(((_e783 - 0.13f) * 2.3809524f), 0f, 1f);
let _e788 = cl[0u];
param_255 = _e786;
let _e795 = suSq_f((&param_255));
param_256 = _e795;
let _e796 = suSq_f((&param_256));
param_257 = 0.008f;
param_258 = -0.004f;
param_259 = ((abs(((_e788 - ((0.2f * _e786) * _e786)) + 0.01f)) - 0.012f) - (0.02f * _e796));
let _e799 = suE_f((&param_257), (&param_258), (&param_259));
let _e800 = cl[1u];
param_260 = 0.56f;
param_261 = 0.55f;
let _e803 = cl[1u];
param_262 = _e803;
let _e804 = suE_f((&param_260), (&param_261), (&param_262));
let _e805 = ((_e799 * step(0.13f, _e800)) * _e804);
let _e807 = local_14;
let _e810 = suAmb;
let _e811 = suSun;
let _e816 = local_15;
let _e817 = (_e816 + ((vec3<f32>(0.2f, 0.19f, 0.05f) * (_e807 * _e805)) * (_e810 + (_e811 * 0.5f))));
let _e820 = local_16;
let _e821 = (_e820 * (1f - _e805));
let _e822 = length(_e781);
let _e823 = suPx;
let _e826 = suPx;
param_263 = (0.21f + (_e823 * 2f));
param_264 = (0.21f - _e826);
param_265 = _e822;
let _e828 = suE_f((&param_263), (&param_264), (&param_265));
let _e829 = (_e828 * _e821);
phi_6925_ = _e817;
phi_6773_ = _e821;
if (_e829 > 0f) {
let _e837 = normalize((_e781 - (_e664 * sqrt(max((0.0441f - (_e822 * _e822)), 0f)))));
n_3 = _e837;
param_266 = (length((_e837.xz + vec2<f32>(0f, 0.1f))) * 2.6f);
let _e842 = suBell_f((&param_266));
let _e844 = n_3[1u];
let _e846 = (_e842 * step(0f, _e844));
let _e847 = n_3;
let _e849 = n_3[0u];
let _e851 = n_3[2u];
let _e855 = normalize((_e847 - (vec3<f32>(_e849, 0f, _e851) * _e846)));
n_3 = _e855;
let _e856 = n_3[0u];
let _e858 = n_3[1u];
let _e866 = suSun;
let _e867 = suL;
let _e873 = suAmb;
let _e874 = n_3[1u];
let _e879 = n_3[1u];
let _e884 = suSun;
let _e888 = suSun;
let _e890 = n_3[0u];
param_267 = (6f * (_e890 + 0.3f));
let _e893 = suBell_f((&param_267));
let _e895 = n_3[1u];
param_268 = (5f * (_e895 - 0.5f));
let _e898 = suBell_f((&param_268));
let _e901 = suAmb;
let _e903 = n_3;
param_269 = (1f - clamp(dot(_e903, -(_e664)), 0f, 1f));
let _e908 = suSq_f((&param_269));
param_270 = _e908;
let _e909 = suSq_f((&param_270));
phi_6925_ = (_e817 + (((((mix(vec3<f32>(0.46f, 0.02f, 0.04f), vec3<f32>(0.2f, 0.01f, 0.03f), vec3((0.5f + ((0.5f * _e856) * _e858)))) * (1f - (0.5f * _e846))) * (((_e866 * clamp(((dot(_e855, _e867) + 0.1f) * 0.9090909f), 0f, 1f)) + (_e873 * (0.5f + (0.4f * _e874)))) + (((_e665 * clamp(-(_e879), 0f, 1f)) * 0.5f) * _e884))) + (((_e888 * 0.5f) * _e893) * _e898)) + ((_e901 * 0.25f) * _e909)) * _e829));
phi_6773_ = (_e821 - _e829);
}
let _e916 = phi_6925_;
let _e918 = phi_6773_;
phi_6924_ = _e916;
phi_6772_ = _e918;
phi_6771_ = 0i;
phi_6968_ = _e829;
phi_6945_ = _e666;
loop {
let _e920 = phi_6924_;
let _e922 = phi_6772_;
let _e924 = phi_6771_;
let _e926 = phi_6968_;
let _e928 = phi_6945_;
local_17 = _e926;
local_18 = _e926;
local_19 = _e926;
local_20 = _e928;
local_21 = _e922;
local_23 = _e922;
local_24 = _e920;
if (_e924 < 3i) {
if (_e922 < 0.01f) {
break;
}
let _e931 = (_e924 < 2i);
if _e931 {
let _e934 = suAt[_e924][2u];
phi_6774_ = _e934;
} else {
phi_6774_ = 1f;
}
let _e936 = phi_6774_;
if _e931 {
let _e939 = suAt[_e924][0u];
let _e942 = suAt[_e924][1u];
phi_6776_ = ((_e644 - vec3<f32>(_e939, 0f, _e942)) / vec3(_e936));
} else {
phi_6776_ = _e644;
}
let _e948 = phi_6776_;
let _e950 = (_e664 / vec3(_e936));
q_5 = _e948;
if _e931 {
let _e951 = suSc_f();
let _e955 = given.uOwn[6i];
let _e964 = (((_e951 + vec3<f32>(0.11f, 0.11f, 0.11f)) + vec3((0.16f * abs(_e955)))) + vec3((0.14f * max(-(_e955), 0f))));
let _e966 = suForm[3u];
let _e969 = ((_e948 - vec3<f32>(0f, _e966, 0f)) / _e964);
let _e970 = (_e950 / _e964);
let _e971 = dot(_e970, _e970);
let _e972 = dot(_e969, _e970);
let _e977 = ((_e972 * _e972) - (_e971 * (dot(_e969, _e969) - 1f)));
let _e979 = sqrt(max(_e977, 0f));
let _e980 = -(_e972);
phi_6814_ = vec3<f32>(0f, 0f, 0f);
phi_6809_ = 0f;
phi_6805_ = vec3<f32>(0f, 0f, 0f);
phi_6792_ = _e692;
phi_6789_ = 0f;
phi_6783_ = 1000f;
phi_6780_ = 0i;
phi_6779_ = max(((_e980 - _e979) / _e971), 0.02f);
phi_6778_ = 0i;
phi_6888_ = 0f;
phi_6873_ = vec2<f32>(0f, 0f);
phi_6857_ = -1f;
loop {
let _e988 = phi_6814_;
let _e990 = phi_6809_;
let _e992 = phi_6805_;
let _e994 = phi_6792_;
let _e996 = phi_6789_;
let _e998 = phi_6783_;
let _e1000 = phi_6780_;
let _e1002 = phi_6779_;
let _e1004 = phi_6778_;
let _e1006 = phi_6888_;
let _e1008 = phi_6873_;
let _e1010 = phi_6857_;
local_40 = _e994;
phi_6887_ = _e1006;
phi_6872_ = _e1008;
phi_6856_ = _e1010;
phi_6850_ = _e988;
phi_6838_ = _e996;
if ((_e1004 < 38i) && (_e977 > 0f)) {
let _e1016 = (_e1000 == 0i);
phi_3267_ = _e1016;
if _e1016 {
phi_3267_ = ((_e1002 > min(((_e980 + _e979) / _e971), _e692)) || (_e1004 > 33i));
}
let _e1021 = phi_3267_;
phi_6787_ = _e996;
phi_6785_ = _e1000;
if _e1021 {
param_271 = (_e651 * 2.025f);
param_272 = (_e651 * 1.125f);
param_273 = _e998;
let _e1024 = suE_f((&param_271), (&param_272), (&param_273));
phi_6787_ = _e1024;
phi_6785_ = 1i;
}
let _e1026 = phi_6787_;
let _e1028 = phi_6785_;
phi_6802_ = _e992;
phi_6794_ = (_e948 + (_e950 * _e1002));
if (_e1028 > 0i) {
if (_e1026 <= 0f) {
phi_6887_ = _e1006;
phi_6872_ = _e1008;
phi_6856_ = _e1010;
phi_6850_ = _e988;
phi_6838_ = _e1026;
break;
}
let _e1032 = (_e948 + (_e950 * _e994));
q_5 = _e1032;
let _e1035 = select(vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f), (vec3(_e1028) == vec3<i32>(2i, 3i, 4i)));
phi_6802_ = _e1035;
phi_6794_ = (_e1032 + (_e1035 * max(0.004f, ((_e994 * _e652) / _e936))));
}
let _e1042 = phi_6802_;
let _e1044 = phi_6794_;
param_274 = _e1044;
param_275 = _e924;
let _e1045 = suBun_f((&param_274), (&param_275));
local_31 = _e1042;
if (_e1028 == 0i) {
let _e1047 = suS;
let _e1048 = (_e1047 > -8f);
phi_3335_ = _e1048;
if _e1048 {
phi_3335_ = ((_e1045 * _e936) < (_e1002 * _e998));
}
let _e1053 = phi_3335_;
phi_7050_ = _e994;
phi_7035_ = _e998;
if _e1053 {
phi_7050_ = _e1002;
phi_7035_ = ((_e1045 * _e936) / _e1002);
}
let _e1057 = phi_7050_;
let _e1059 = phi_7035_;
let _e1060 = suS;
let _e1061 = (_e1060 > -8f);
phi_3356_ = _e1061;
if _e1061 {
phi_3356_ = ((_e1045 * _e936) < ((_e1002 * _e652) * 1.5f));
}
let _e1067 = phi_3356_;
phi_7042_ = _e1026;
phi_7012_ = _e1028;
if _e1067 {
phi_7042_ = 1f;
phi_7012_ = 1i;
}
let _e1069 = phi_7042_;
let _e1071 = phi_7012_;
phi_7077_ = _e988;
phi_7068_ = _e990;
phi_7047_ = _e1057;
phi_7041_ = _e1069;
phi_7032_ = _e1059;
phi_7011_ = _e1071;
phi_7006_ = (_e1002 + max(((_e1045 * _e936) * 0.88f), ((0.7f * _e1002) * _e652)));
phi_6890_ = _e1006;
phi_6874_ = _e1008;
phi_6859_ = _e1010;
} else {
if (_e1028 == 1i) {
let _e1079 = suS;
let _e1080 = suCoat;
let _e1081 = suTh;
let _e1084 = ((_e1079 > 0.2f) || (_e1079 < -0.06f));
phi_3390_ = _e1084;
if _e1084 {
phi_3390_ = (_e955 == 0f);
}
let _e1087 = phi_3390_;
phi_3402_ = _e1087;
if _e1087 {
let _e1088 = (_e924 > 0i);
phi_3401_ = _e1088;
if !(_e1088) {
let _e1091 = given.uCue;
phi_3401_ = (_e1091 < 0.002f);
}
let _e1094 = phi_3401_;
phi_3402_ = _e1094;
}
let _e1096 = phi_3402_;
if _e1096 {
let _e1097 = q_5;
let _e1098 = _e1097.xz;
let _e1100 = (length(_e1098) + 0.0001f);
let _e1104 = suForm[0u];
let _e1108 = suForm[1u];
param_276 = _e1108;
let _e1109 = suSq_f((&param_276));
let _e1111 = (((_e1098 / vec2(_e1100)) * (_e1100 - _e1104)) / vec2(_e1109));
let _e1113 = q_5[1u];
let _e1114 = suForm[3u];
let _e1116 = q_5[1u];
param_277 = _e1116;
let _e1117 = suB_f((&param_277));
param_278 = _e1117;
let _e1118 = suSq_f((&param_278));
phi_6887_ = _e1080;
phi_6872_ = _e1081;
phi_6856_ = _e1079;
phi_6850_ = vec3<f32>(_e1111.x, _e1111.y, ((_e1113 - _e1114) / _e1118)).xzy;
phi_6838_ = _e1026;
break;
}
phi_7082_ = _e988;
phi_7073_ = _e1045;
phi_7016_ = 2i;
phi_6898_ = _e1080;
phi_6882_ = _e1081;
phi_6867_ = _e1079;
} else {
let _e1126 = (_e988 + (_e1042 * (_e1045 - _e990)));
let _e1127 = (_e1028 + 1i);
if (_e1127 > 4i) {
phi_6887_ = _e1006;
phi_6872_ = _e1008;
phi_6856_ = _e1010;
phi_6850_ = _e1126;
phi_6838_ = _e1026;
break;
}
phi_7082_ = _e1126;
phi_7073_ = _e990;
phi_7016_ = _e1127;
phi_6898_ = _e1006;
phi_6882_ = _e1008;
phi_6867_ = _e1010;
}
let _e1130 = phi_7082_;
let _e1132 = phi_7073_;
let _e1134 = phi_7016_;
let _e1136 = phi_6898_;
let _e1138 = phi_6882_;
let _e1140 = phi_6867_;
phi_7077_ = _e1130;
phi_7068_ = _e1132;
phi_7047_ = _e994;
phi_7041_ = _e1026;
phi_7032_ = _e998;
phi_7011_ = _e1134;
phi_7006_ = _e1002;
phi_6890_ = _e1136;
phi_6874_ = _e1138;
phi_6859_ = _e1140;
}
let _e1142 = phi_7077_;
let _e1144 = phi_7068_;
let _e1146 = phi_7047_;
let _e1148 = phi_7041_;
let _e1150 = phi_7032_;
let _e1152 = phi_7011_;
let _e1154 = phi_7006_;
let _e1156 = phi_6890_;
let _e1158 = phi_6874_;
let _e1160 = phi_6859_;
local_29 = _e1142;
local_30 = _e1144;
local_32 = _e1146;
local_33 = _e1148;
local_34 = _e1150;
local_35 = _e1152;
local_36 = _e1154;
local_37 = _e1156;
local_38 = _e1158;
local_39 = _e1160;
continue;
} else {
break;
}
continuing {
let _e1578 = local_29;
phi_6814_ = _e1578;
let _e1581 = local_30;
phi_6809_ = _e1581;
let _e1584 = local_31;
phi_6805_ = _e1584;
let _e1587 = local_32;
phi_6792_ = _e1587;
let _e1590 = local_33;
phi_6789_ = _e1590;
let _e1593 = local_34;
phi_6783_ = _e1593;
let _e1596 = local_35;
phi_6780_ = _e1596;
let _e1599 = local_36;
phi_6779_ = _e1599;
phi_6778_ = (_e1004 + 1i);
let _e1603 = local_37;
phi_6888_ = _e1603;
let _e1606 = local_38;
phi_6873_ = _e1606;
let _e1609 = local_39;
phi_6857_ = _e1609;
}
}
let _e1163 = phi_6887_;
let _e1165 = phi_6872_;
let _e1167 = phi_6856_;
let _e1169 = phi_6850_;
let _e1171 = phi_6838_;
phi_6886_ = _e1163;
phi_6871_ = _e1165;
phi_6855_ = _e1167;
phi_6849_ = _e1169;
let _e1651 = local_40;
phi_6843_ = _e1651;
phi_6837_ = _e1171;
} else {
let _e1172 = rd_2[1u];
param_279 = 0.006f;
param_280 = -0.02f;
param_281 = (_e1172 + (0.055f * (1f - (_e592 * 0.4f))));
let _e1177 = suE_f((&param_279), (&param_280), (&param_281));
phi_6886_ = 0f;
phi_6871_ = vec2<f32>(0f, 0f);
phi_6855_ = -1f;
phi_6849_ = vec3<f32>(0f, 0f, 0f);
phi_6843_ = _e692;
phi_6837_ = (_e1177 * (1f - _e689));
}
let _e1181 = phi_6886_;
let _e1183 = phi_6871_;
let _e1185 = phi_6855_;
let _e1187 = phi_6849_;
let _e1189 = phi_6843_;
let _e1191 = phi_6837_;
local_27 = _e1191;
phi_7086_ = _e920;
phi_7002_ = _e922;
phi_6946_ = _e928;
if (_e1191 > 0f) {
let _e1194 = (_e644 + (_e664 * _e1189));
let _e1201 = q_5;
param_282 = _e1201;
param_283 = _e1194;
param_284 = normalize((_e1187 + vec3<f32>(0f, select(1f, 0.00001f, _e931), 0f)));
param_285 = _e664;
param_286 = _e924;
param_287 = _e1185;
param_288 = _e1183;
param_289 = _e1181;
param_290 = ((_e1189 * _e652) / _e936);
param_291 = _e665;
let _e1202 = suShade_f((&param_282), (&param_283), (&param_284), (&param_285), (&param_286), (&param_287), (&param_288), (&param_289), (&param_290), (&param_291));
if _e931 {
phi_7088_ = (_e920 + ((_e1202 * _e1191) * _e922));
phi_7004_ = (_e922 * (1f - _e1191));
phi_6940_ = _e1202;
} else {
phi_6941_ = _e1202;
if (_e687 > 0f) {
param_292 = _e1194;
param_293 = _e664;
param_294 = _e674;
let _e1209 = suPool_f((&param_292), (&param_293), (&param_294));
phi_6941_ = mix(_e1202, _e1209, vec3(_e687));
}
let _e1213 = phi_6941_;
phi_7088_ = _e920;
phi_7004_ = _e922;
phi_6940_ = _e1213;
}
let _e1215 = phi_7088_;
let _e1217 = phi_7004_;
let _e1219 = phi_6940_;
phi_6964_ = _e928;
if (_e924 > 1i) {
let _e1223 = given.uSpace;
phi_6964_ = mix(_e1219, _e674, vec3((1f - exp((-(_e692) * mix(0.012f, 0.045f, _e1223))))));
}
let _e1231 = phi_6964_;
phi_7086_ = _e1215;
phi_7002_ = _e1217;
phi_6946_ = _e1231;
}
let _e1233 = phi_7086_;
let _e1235 = phi_7002_;
let _e1237 = phi_6946_;
local_25 = _e1233;
local_26 = _e1235;
local_28 = _e1237;
continue;
} else {
break;
}
continuing {
let _e1563 = local_25;
phi_6924_ = _e1563;
let _e1566 = local_26;
phi_6772_ = _e1566;
phi_6771_ = (_e924 + 1i);
let _e1570 = local_27;
phi_6968_ = _e1570;
let _e1573 = local_28;
phi_6945_ = _e1573;
}
}
let _e1240 = rd_2[0u];
let _e1242 = rd_2[2u];
let _e1245 = rd_2[1u];
let _e1248 = rd_2[1u];
let _e1252 = abs((vec2<f32>((((_e1240 / _e1242) - 0.26f) - (0.45f * _e1245)), (_e1248 - 0.14f)) * vec2<f32>(5f, 6.25f)));
param_295 = vec2<f32>(1.35f, 1.35f);
param_296 = vec2<f32>(0.7f, 0.7f);
param_297 = _e1252;
let _e1253 = suE_ff((&param_295), (&param_296), (&param_297));
param_298 = vec2<f32>(0f, -0.1f);
param_299 = vec2<f32>(0.3f, 0.3f);
param_300 = _e1252;
let _e1254 = suE_ff((&param_298), (&param_299), (&param_300));
pane = (_e1253 * _e1254);
let _e1256 = suAmb;
let _e1258 = suSun;
let _e1259 = suNt;
let _e1262 = suNt;
let _e1266 = pane[0u];
let _e1268 = pane[1u];
let _e1271 = given.uPad;
let _e1275 = given.uMic;
let _e1277 = given.uCue;
let _e1282 = suNt;
let _e1291 = local_17;
let _e1293 = local_18;
let _e1295 = local_19;
let _e1298 = local_20;
let _e1299 = mix((_e666 * ((_e1256 * 0.9f) + (mix(_e1258, vec3<f32>(0.2f, 0.45f, 1.2f), vec3(_e1259)) * ((0.2f - (0.18f * _e1262)) + (((_e1266 * _e1268) * ((0.38f + (0.2f * _e1271)) + (0.3f * max(_e1275, _e1277)))) * (1f - (0.5f * _e1282))))))), _e1298, vec3<f32>(_e1291, _e1293, _e1295));
phi_6983_ = _e1299;
if (_e687 < 0f) {
let _e1302 = rd_2[2u];
let _e1305 = ((_e664.xy / vec2(_e1302)) * 30f);
param_301 = floor(_e1305);
let _e1307 = hash22_f((&param_301));
h_2 = _e1307;
let _e1310 = given.uKind[0i];
param_302 = _e1310;
let _e1311 = suInk_f((&param_302));
let _e1313 = suAmb;
param_303 = ((_e1305 * 0.1f) + vec2<f32>(3f, 3f));
let _e1319 = noise_f((&param_303));
param_304 = ((_e1305 * 0.23f) + vec2<f32>(9f, 9f));
let _e1322 = noise_f((&param_304));
param_305 = (_e1319 + _e1322);
let _e1324 = suSq_f((&param_305));
let _e1326 = suAmb;
let _e1330 = h_2[1u];
let _e1333 = h_2[0u];
let _e1336 = h_2[0u];
let _e1338 = h_2[0u];
param_306 = (0.06f + ((0.12f * _e1336) * _e1338));
param_307 = 0f;
param_308 = length(((fract(_e1305) - vec2<f32>(0.5f, 0.5f)) - ((_e1307 - vec2<f32>(0.5f, 0.5f)) * 0.6f)));
let _e1347 = suE_f((&param_306), (&param_307), (&param_308));
let _e1349 = suSun;
let _e1351 = h_2[0u];
let _e1355 = suIc[i32((_e1351 * 4f))];
phi_6983_ = mix(_e1299, ((((((_e1311 * 0.09f) + (_e1313 * 0.03f)) * 1.2f) * _e1324) + (_e1326 * 0.03f)) + (((_e1349 * 0.3f) + (_e1355 * 0.5f)) * ((step(0.6f, _e1330) * (0.2f + _e1333)) * _e1347))), vec3((_e687 * _e687)));
}
let _e1364 = phi_6983_;
let _e1366 = local_21;
let _e1367 = (_e1366 > 0.01f);
phi_3772_ = _e1367;
if _e1367 {
let _e1368 = rd_2[1u];
phi_3772_ = (abs((_e1368 + 0.05f)) < ((0.15f + (0.2f * (_e584 + _e592))) + _e689));
}
let _e1377 = phi_3772_;
phi_6981_ = _e1364;
phi_6976_ = select(-1i, 2i, _e1377);
loop {
let _e1380 = phi_6981_;
let _e1382 = phi_6976_;
local_22 = _e1380;
if (_e1382 >= 0i) {
let _e1384 = f32(_e1382);
let _e1388 = given.uSpace;
let _e1390 = ((0.035f + (0.035f * _e1384)) * mix(0.7f, 1.4f, _e1388));
if (_e1382 == 0i) {
phi_6986_ = vec3<f32>(3.4f, 5.4f, 1f);
} else {
phi_6986_ = select(vec3<f32>(1.9f, 9.6f, 1.15f), vec3<f32>(-0.15f, 6.8f, 1.02f), vec3((_e1382 == 1i)));
}
let _e1396 = phi_6986_;
at = _e1396;
let _e1399 = at[1u];
at[1u] = (_e1399 + (5f * _e689));
let _e1401 = at[1u];
let _e1403 = ro[2u];
let _e1405 = rd_2[2u];
let _e1407 = suSc_f();
let _e1409 = at[2u];
let _e1410 = (_e1407 * _e1409);
let _e1417 = at[0u];
let _e1419 = suForm[3u];
let _e1420 = at[2u];
let _e1422 = at[1u];
let _e1424 = ((_e644 - vec3<f32>(0f, ((_e689 * (_e1384 - 0.7f)) * 2.4f), 0f)) - vec3<f32>(_e1417, (_e1419 * _e1420), _e1422));
let _e1425 = (_e664 / _e1410);
let _e1428 = at[2u];
g_1 = ((_e1424 + (_e664 * ((_e1401 - _e1403) / _e1405))) / vec3(_e1428));
let _e1434 = g_1[0u];
param_309 = (max((abs((_e1434 - 0.35f)) - 0.5f), 0f) * 2.2f);
let _e1440 = suBell_f((&param_309));
let _e1443 = g_1[1u];
let _e1444 = suForm[3u];
param_310 = ((_e1443 + _e1444) * 4.5f);
let _e1447 = suBell_f((&param_310));
let _e1450 = (_e1380 * (1f - (((0.4f * (1f - _e689)) * _e1440) * _e1447)));
let _e1451 = (_e1424 / _e1410);
let _e1452 = dot(_e1425, _e1425);
let _e1457 = (_e1451 - ((_e1425 * dot(_e1451, _e1425)) / vec3(_e1452)));
let _e1458 = dot(_e1457, _e1457);
param_311 = _e1390;
param_312 = -(_e1390);
param_313 = (sqrt(_e1458) - 1f);
let _e1462 = suE_f((&param_311), (&param_312), (&param_313));
if (_e1462 <= 0f) {
phi_7094_ = _e1450;
continue;
}
let _e1469 = (_e1457 - (_e1425 * sqrt((max((1f - _e1458), 0f) / _e1452))));
q_6 = _e1469;
n_3 = normalize((_e1469 / _e1410));
let _e1472 = suDark;
let _e1476 = (_e1382 < 2i);
if _e1476 {
let _e1479 = suIc[(_e1382 + 2i)];
phi_6989_ = _e1479;
} else {
let _e1481 = suIc[0i];
phi_6989_ = _e1481;
}
let _e1483 = phi_6989_;
let _e1487 = q_6[1u];
if _e1476 {
let _e1491 = suLv[(_e1382 + 2i)];
phi_6991_ = (0.65f * _e1491);
} else {
phi_6991_ = 0.3f;
}
let _e1494 = phi_6991_;
let _e1497 = q_6[0u];
let _e1499 = at[0u];
let _e1505 = q_6[0u];
param_314 = (_e1390 * -1.4f);
param_315 = (_e1390 * 1.4f);
param_316 = ((((_e1487 - 0.25f) + _e1494) + (0.16f * sin(((_e1497 * 8f) + (_e1499 * 3f))))) + (0.1f * sin((_e1505 * 19f))));
let _e1510 = suE_f((&param_314), (&param_315), (&param_316));
let _e1513 = suSun;
let _e1514 = n_3;
let _e1515 = suL;
let _e1521 = suAmb;
let _e1523 = n_3[1u];
param_317 = -1.1f;
param_318 = -0.2f;
let _e1527 = q_6[1u];
param_319 = _e1527;
let _e1528 = suE_f((&param_317), (&param_318), (&param_319));
phi_7094_ = mix(_e1450, mix((mix((vec3<f32>(0.6f, 0.34f, 0.14f) * (1f - (0.6f * _e1472))), _e1483, vec3(_e1510)) * ((_e1513 * clamp(((dot(_e1514, _e1515) + 0.15f) * 0.86956525f), 0f, 1f)) + ((_e1521 * (0.6f + (0.4f * _e1523))) * _e1528))), _e674, vec3((0.04f + (0.08f * _e1384)))), vec3(_e1462));
continue;
} else {
break;
}
continuing {
let _e1539 = phi_7094_;
phi_6981_ = _e1539;
phi_6976_ = (_e1382 - 1i);
}
}
let _e1542 = local_22;
let _e1544 = local_23;
let _e1547 = local_24;
return (_e1547 + (_e1542 * _e1544));
}
fn suLight_f() {
var param_320: vec3<f32>;
var param_321: vec3<f32>;
var param_322: vec3<f32>;
var param_323: vec3<f32>;
var phi_6688_: i32;
let _e485 = given.uRes[1u];
suPx = (1f / _e485);
let _e488 = given.uEnergy;
suAns = (0.55f + _e488);
let _e492 = given.uOwn[0i];
suDark = clamp(-(_e492), 0f, 1f);
suSnow = clamp(_e492, 0f, 1f);
let _e498 = given.uOwn[2i];
suNt = clamp(-(_e498), 0f, 1f);
suGold = clamp(_e498, 0f, 1f);
let _e502 = suGold;
let _e505 = suNt;
suSun = mix(mix(vec3<f32>(2.6f, 2.25f, 1.75f), vec3<f32>(2.5f, 1.3f, 0.62f), vec3(_e502)), vec3<f32>(1.15f, 0.5f, 0.17f), vec3(_e505));
let _e508 = suGold;
let _e511 = suNt;
suAmb = mix(mix(vec3<f32>(0.42f, 0.46f, 0.6f), vec3<f32>(0.46f, 0.33f, 0.48f), vec3(_e508)), vec3<f32>(0.06f, 0.1f, 0.27f), vec3(_e511));
let _e515 = given.uVar;
if (_e515 > 0.5f) {
let _e519 = given.uOwn[7i];
let _e521 = max(-(_e519), 0f);
let _e524 = suSun;
suSun = (_e524 * (1f - (0.85f * _e521)));
let _e528 = suAmb;
suAmb = (_e528 * (1f - (0.75f * _e521)));
}
suIc[0i] = vec3<f32>(0.4f, 0.64f, 0.6f);
suIc[1i] = vec3<f32>(0.8f, 0.33f, 0.38f);
suIc[2i] = vec3<f32>(0.86f, 0.63f, 0.3f);
suIc[3i] = vec3<f32>(0.54f, 0.62f, 0.34f);
let _e535 = given.uDrone;
suLv[0i] = _e535;
let _e538 = given.uPad;
suLv[1i] = _e538;
let _e541 = given.uTexture;
suLv[2i] = _e541;
let _e544 = given.uPhrase;
suLv[3i] = _e544;
phi_6688_ = 0i;
loop {
let _e547 = phi_6688_;
if (_e547 < 4i) {
let _e550 = suLv[_e547];
let _e551 = suAns;
suLv[_e547] = clamp((_e550 * _e551), 0f, 1f);
let _e555 = suIc[_e547];
let _e558 = given.uKind[_e547];
param_320 = _e558;
let _e559 = suInk_f((&param_320));
let _e562 = suLv[_e547];
let _e564 = suLv[_e547];
let _e569 = given.uOwn[6i];
let _e573 = given.uOwn[7i];
let _e580 = mix(_e555, ((_e559 * 0.8f) + vec3<f32>(0.1f, 0.1f, 0.1f)), vec3(mix((0.1f + ((0.55f * _e562) * _e564)), 0.9f, clamp((4f * max(abs(_e569), abs(_e573))), 0f, 1f))));
param_321 = _e580;
param_322 = (vec3<f32>(0.1f, 0.038f, 0.02f) + (_e580 * 0.07f));
param_323 = vec3<f32>(0.86f, 0.86f, 0.86f);
let _e583 = suGround_f((&param_321), (&param_322), (&param_323));
let _e584 = suSnow;
suIc[_e547] = mix(_e583, _e580, vec3((0.12f * _e584)));
continue;
} else {
break;
}
continuing {
phi_6688_ = (_e547 + 1i);
}
}
return;
}
fn render_f(p_7: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_324: vec2<f32>;
var param_325: vec2<f32>;
var param_326: vec3<f32>;
var phi_7294_: vec3<f32>;
suLight_f();
let _e484 = given.uVar;
if (_e484 < 0.5f) {
let _e486 = (*p_7);
param_324 = _e486;
let _e487 = suBuns_f((&param_324));
phi_7294_ = _e487;
} else {
let _e488 = (*p_7);
param_325 = _e488;
let _e489 = suCounter_f((&param_325));
phi_7294_ = _e489;
}
let _e491 = phi_7294_;
param_326 = _e491;
let _e492 = screenOf_f((&param_326));
return _e492;
}
fn rot_f(a_4: ptr<function, f32>) -> mat2x2<f32> {
let _e480 = (*a_4);
let _e481 = cos(_e480);
let _e482 = (*a_4);
let _e483 = sin(_e482);
return mat2x2<f32>(vec2<f32>(_e481, -(_e483)), vec2<f32>(_e483, _e481));
}
fn worldStand_f(p_8: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_327: f32;
var phi_7295_: f32;
let _e483 = given.uStand[0u];
param_327 = _e483;
let _e484 = rot_f((&param_327));
let _e485 = (*p_8);
(*p_8) = (_e484 * _e485);
let _e489 = given.uBend[0u];
if (_e489 > 1.5f) {
let _e491 = (6.2831855f / _e489);
let _e492 = (*p_8);
let _e493 = length(_e492);
if (_e493 > 0.00001f) {
let _e496 = (*p_8)[1u];
let _e498 = (*p_8)[0u];
phi_7295_ = atan2(_e496, _e498);
} else {
phi_7295_ = 0f;
}
let _e501 = phi_7295_;
let _e508 = abs(((_e501 - (floor((_e501 / _e491)) * _e491)) - (3.1415927f / _e489)));
(*p_8) = (vec2<f32>(cos(_e508), sin(_e508)) * _e493);
}
let _e515 = given.uBend[1u];
let _e517 = (*p_8);
let _e518 = (*p_8);
let _e523 = (*p_8);
(*p_8) = (_e523 * max(0.2f, (1f + ((0.55f * _e515) * dot(_e517, _e518)))));
let _e527 = given.uBend[2u];
let _e530 = (*p_8)[1u];
let _e533 = given.uTime;
let _e537 = (*p_8)[1u];
let _e545 = (*p_8)[0u];
let _e550 = (*p_8)[0u];
let _e559 = (*p_8);
(*p_8) = (_e559 + (vec2<f32>((sin(((_e530 * 9f) + (_e533 * 0.53f))) + (0.6f * sin(((_e537 * 21f) - (_e533 * 0.71f))))), (sin(((_e545 * 8f) - (_e533 * 0.47f))) + (0.6f * sin(((_e550 * 19f) + (_e533 * 0.67f)))))) * (0.02f * _e527)));
let _e561 = (*p_8);
let _e564 = given.uStand[3u];
let _e568 = given.uStand;
return ((_e561 / vec2(_e564)) + _e568.yz);
}
fn main_1() {
var param_328: vec2<f32>;
var param_329: vec2<f32>;
var param_330: vec3<f32>;
var param_331: vec2<f32>;
var param_332: vec3<f32>;
var param_333: f32;
var param_334: vec3<f32>;
var param_335: vec2<f32>;
var phi_6686_: vec2<f32>;
var phi_6687_: vec3<f32>;
let _e488 = gl_FragCoord_1[0u];
let _e491 = given.uRes[1u];
let _e493 = gl_FragCoord_1[1u];
let _e495 = gl_FragCoord_1;
let _e500 = vec4<f32>(_e488, (_e491 - _e493), _e495.z, _e495.w).xy;
let _e502 = given.uRes;
let _e506 = ((_e500 - (_e502 * 0.5f)) / vec2(_e491));
let _e508 = given.uSize;
let _e511 = (_e506 / vec2((0.5f + _e508)));
let _e513 = given.uWorld;
let _e514 = (_e513 > 0.5f);
phi_6686_ = _e511;
if _e514 {
param_328 = _e511;
let _e515 = worldStand_f((&param_328));
phi_6686_ = _e515;
}
let _e517 = phi_6686_;
param_329 = _e517;
let _e518 = render_f((&param_329));
let _e519 = max(_e518, vec3<f32>(0f, 0f, 0f));
phi_6687_ = _e519;
if _e514 {
param_330 = _e519;
param_331 = _e506;
let _e520 = worldColour_f((&param_330), (&param_331));
phi_6687_ = _e520;
}
let _e522 = phi_6687_;
param_332 = _e522;
let _e524 = given.uHue;
param_333 = _e524;
let _e525 = hueShift_f((&param_332), (&param_333));
param_334 = _e525;
let _e526 = grade_f((&param_334));
let _e528 = given.uTime;
param_335 = (_e500 + vec2((fract(_e528) * 91.7f)));
let _e533 = hash21_f((&param_335));
let _e538 = clamp((_e526 + vec3(((_e533 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e538.x, _e538.y, _e538.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
