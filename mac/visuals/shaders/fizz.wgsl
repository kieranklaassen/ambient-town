const table_0: array<vec3<f32>, 3> = array<vec3<f32>, 3>(vec3<f32>(-0.115f, -0.045f, 0.02f), vec3<f32>(0.052f, -0.03f, -0.05f), vec3<f32>(0.01f, -0.075f, 0.13f));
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
var<private> fzNight: f32;
var<private> fzGold: f32;
var<private> fzFizz: f32;
var<private> fzHaze: f32;
var<private> fzHard: f32;
var<private> fzIce: f32;
var<private> fzSun: vec3<f32>;
var<private> fzFill: vec3<f32>;
var<private> fzWarm: vec3<f32>;
var<private> fzAll: vec3<f32>;
var<private> fzLamp: vec3<f32>;
var<private> fzKey: vec3<f32>;
var<private> fzTint: vec3<f32>;
var<private> fzPulp: vec3<f32>;
var<private> fzRind: vec3<f32>;
var<private> fzLeaf: vec3<f32>;
var<private> fzLight: f32;
var<private> fzRoom: f32;
var<private> fzBob: f32;
var<private> fzTall: f32;
var<private> fzFull: f32;
var<private> fzBroad: f32;
var<private> fzGx: f32;
var<private> fzW: vec2<f32>;
var<private> fzTab: f32;
var<private> fzPx: f32;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e491 = (*p);
(*p) = fract((_e491 * vec2<f32>(105.354f, 406.228f)));
let _e494 = (*p);
let _e495 = (*p);
let _e498 = (*p);
(*p) = (_e498 + vec2(dot(_e494, (_e495 + vec2<f32>(47.04f, 47.04f)))));
let _e502 = (*p)[0u];
let _e504 = (*p)[1u];
return fract((_e502 * _e504));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e491 = (*c);
let _e499 = (*c)[2u];
let _e503 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e491.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e503)) * _e499);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e493 = (*c_1);
let _e498 = (*c_1);
let _e504 = (*c_1)[2u];
let _e506 = (*c_1)[1u];
let _e509 = mix(vec4<f32>(_e493.z, _e493.y, -1f, 0.6666667f), vec4<f32>(_e498.y, _e498.z, 0f, -0.33333334f), vec4(step(_e504, _e506)));
q = _e509;
let _e512 = (*c_1)[0u];
let _e517 = (*c_1)[0u];
let _e522 = q[0u];
let _e523 = (*c_1)[0u];
r = mix(vec4<f32>(_e509.x, _e509.y, _e509.w, _e512), vec4<f32>(_e517, _e509.y, _e509.z, _e509.x), vec4(step(_e522, _e523)));
let _e528 = r[0u];
let _e530 = r[3u];
let _e532 = r[1u];
let _e534 = (_e528 - min(_e530, _e532));
let _e536 = r[2u];
let _e537 = r[3u];
let _e538 = r[1u];
let _e545 = r[0u];
let _e548 = r[0u];
return vec3<f32>(abs((_e536 + ((_e537 - _e538) / ((6f * _e534) + 0.000001f)))), (_e534 / (_e545 + 0.000001f)), _e548);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_6619_: bool;
let _e495 = given.uCalm;
let _e496 = (_e495 <= 0f);
phi_6619_ = _e496;
if _e496 {
let _e498 = given.uPull;
phi_6619_ = (_e498 <= 0f);
}
let _e501 = phi_6619_;
if _e501 {
let _e502 = (*c_2);
return _e502;
}
let _e503 = (*c_2);
param = _e503;
let _e504 = gradeToHsv_f((&param));
h = _e504;
let _e506 = given.uArcMid;
let _e508 = given.uArcWide;
let _e510 = h[0u];
let _e518 = h[1u];
let _e521 = h[2u];
param_1 = vec3<f32>(fract((_e506 + (_e508 * sin((6.2831855f * (_e510 - 0.32f)))))), (_e518 * 0.9f), _e521);
let _e523 = gradeToRgb_f((&param_1));
let _e524 = (*c_2);
let _e526 = given.uPull;
(*c_2) = mix(_e524, _e523, vec3(_e526));
let _e529 = (*c_2);
let _e531 = (*c_2);
(*c_2) = mix(_e531, vec3(dot(_e529, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e495));
let _e535 = min(_e495, 0.5f);
let _e536 = (*c_2);
return ((_e536 * (1f - (0.2f * _e535))) + vec3((0.024f * _e535)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e492 = (*turn);
let _e493 = (_e492 * 6.2831855f);
let _e494 = cos(_e493);
let _e495 = (*c_3);
let _e497 = (*c_3);
let _e502 = (*c_3);
return (((_e495 * _e494) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e497) * sin(_e493))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e502)) * (1f - _e494)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e491 = (*c_4);
return dot(_e491, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_6924_: f32;
var phi_6925_: vec3<f32>;
var phi_6926_: f32;
let _e495 = (*c_5);
let _e499 = given.uTouch[0u];
(*c_5) = (min(_e495, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e499)));
let _e503 = (*c_5);
let _e506 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e503, vec3((1f + (select(1.1f, 0.7f, (_e506 < 0f)) * _e506)))), vec3<f32>(0f, 0f, 0f));
let _e514 = (*c_5);
param_2 = _e514;
let _e515 = worldLight_f((&param_2));
let _e518 = given.uTouch[3u];
phi_6924_ = _e515;
if (_e518 > 0f) {
let _e520 = (*c_5);
(*c_5) = max((_e520 + vec3((_e518 * (1f - (2f * min(_e515, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e528 = (*c_5);
param_3 = _e528;
let _e529 = worldLight_f((&param_3));
phi_6924_ = _e529;
}
let _e531 = phi_6924_;
let _e533 = given.uToned;
if (_e533 > 0f) {
let _e535 = clamp(_e531, 0f, 1f);
if (_e535 < 0.5f) {
let _e539 = given.uTones[0i];
let _e542 = given.uTones[1i];
phi_6925_ = mix(_e539, _e542, vec3(smoothstep(0f, 0.5f, _e535)));
} else {
let _e548 = given.uTones[1i];
let _e551 = given.uTones[2i];
phi_6925_ = mix(_e548, _e551, vec3(smoothstep(0.5f, 1f, _e535)));
}
let _e556 = phi_6925_;
let _e557 = (*c_5);
(*c_5) = mix(_e557, _e556, vec3(_e533));
}
let _e560 = (*c_5);
param_4 = _e560;
let _e561 = worldLight_f((&param_4));
let _e563 = (*c_5);
let _e566 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e561), _e563, vec3((1f + (select(1.2f, 1f, (_e566 < 0f)) * _e566)))), vec3<f32>(0f, 0f, 0f));
let _e576 = given.uMist[3u];
if (_e576 > 0f) {
let _e579 = (*p_1)[1u];
let _e581 = clamp((0.5f + _e579), 0f, 1f);
let _e583 = given.uMistFrom;
if (_e583 < 0f) {
phi_6926_ = mix(1f, (1f - _e581), -(_e583));
} else {
phi_6926_ = mix(1f, _e581, _e583);
}
let _e590 = phi_6926_;
let _e591 = (*c_5);
let _e593 = given.uMist;
(*c_5) = mix(_e591, _e593.xyz, vec3(clamp((_e576 * mix(1f, (1.4f * _e590), abs(_e583))), 0f, 1f)));
}
let _e602 = (*c_5);
let _e604 = given.uEdge;
let _e605 = (*p_1);
return (_e602 * (1f - (_e604 * smoothstep(0.3f, 1.05f, length((_e605 * vec2<f32>(0.8f, 1.1f)))))));
}
fn fzS_f(a: ptr<function, f32>, b: ptr<function, f32>, x: ptr<function, f32>) -> f32 {
let _e493 = (*x);
let _e494 = (*a);
let _e496 = (*b);
let _e497 = (*a);
(*x) = clamp(((_e493 - _e494) / (_e496 - _e497)), 0f, 1f);
let _e501 = (*x);
let _e502 = (*x);
let _e504 = (*x);
return ((_e501 * _e502) * (3f - (2f * _e504)));
}
fn fzBubble_f(c_6: ptr<function, vec3<f32>>, q_1: ptr<function, vec2<f32>>, size: ptr<function, f32>, bright: ptr<function, f32>, L: ptr<function, vec2<f32>>, hue: ptr<function, vec3<f32>>) -> vec3<f32> {
var param_5: f32;
var param_6: f32;
var param_7: f32;
var param_8: f32;
var param_9: f32;
var param_10: f32;
var param_11: f32;
var param_12: f32;
var param_13: f32;
var param_14: f32;
var param_15: f32;
var param_16: f32;
var param_17: f32;
var param_18: f32;
var param_19: f32;
var param_20: f32;
var param_21: f32;
var param_22: f32;
var param_23: f32;
var param_24: f32;
var param_25: f32;
var phi_6812_: vec3<f32>;
let _e517 = (*size);
if (_e517 < 0.0007f) {
let _e519 = (*c_6);
return _e519;
}
let _e520 = (*size);
let _e521 = (*q_1);
(*q_1) = (_e521 / vec2(_e520));
let _e524 = fzPx;
let _e526 = (*size);
let _e527 = ((1.3f * _e524) / _e526);
let _e528 = (*q_1);
let _e529 = length(_e528);
param_5 = (1f + _e527);
param_6 = (1f - _e527);
param_7 = _e529;
let _e532 = fzS_f((&param_5), (&param_6), (&param_7));
if (_e532 <= 0f) {
let _e534 = (*c_6);
return _e534;
}
if (_e529 > 1f) {
let _e536 = (*q_1);
(*q_1) = (_e536 / vec2(_e529));
}
let _e539 = min(_e529, 1f);
let _e540 = (*q_1);
let _e541 = (*L);
let _e542 = dot(_e540, _e541);
param_8 = 0.45f;
param_9 = 0.95f;
param_10 = _e539;
let _e543 = fzS_f((&param_8), (&param_9), (&param_10));
let _e544 = (*c_6);
param_11 = -0.5f;
param_12 = 0.75f;
param_13 = _e542;
let _e545 = fzS_f((&param_11), (&param_12), (&param_13));
let _e553 = (*hue)[0u];
let _e555 = (*hue)[1u];
let _e557 = (*hue)[2u];
let _e559 = max(_e553, max(_e555, _e557));
let _e560 = (*hue);
let _e571 = fzAll;
let _e572 = (*bright);
param_14 = 0.55f;
param_15 = 0.9f;
param_16 = _e539;
let _e575 = fzS_f((&param_14), (&param_15), (&param_16));
param_17 = 0.2f;
param_18 = 0.85f;
param_19 = _e542;
let _e577 = fzS_f((&param_17), (&param_18), (&param_19));
let _e579 = (mix((_e544 * (1.06f - (_e543 * (0.28f + (0.6f * (1f - _e545)))))), (_e560 / vec3(max(_e559, 0.01f))), vec3((min((0.4f * _e559), 0.6f) * (1f - (_e539 * _e539))))) + ((((_e571 * _e572) * 0.4f) * _e575) * _e577));
let _e580 = (*q_1);
let _e581 = (*L);
let _e583 = (_e580 - (_e581 * 0.5f));
let _e586 = given.uOwn[6i];
phi_6812_ = _e579;
if (_e586 < 0f) {
let _e591 = (*bright);
param_20 = 0.6f;
param_21 = 0.97f;
param_22 = _e539;
let _e594 = fzS_f((&param_20), (&param_21), (&param_22));
param_23 = -0.9f;
param_24 = 0.7f;
param_25 = _e542;
let _e596 = fzS_f((&param_23), (&param_24), (&param_25));
phi_6812_ = (_e579 + (((vec3<f32>(0.95f, 0.9f, 0.8f) * max(-(_e586), 0f)) * _e591) * ((0.1f * _e543) + ((0.5f * _e594) * _e596))));
}
let _e602 = phi_6812_;
let _e603 = (*c_6);
let _e604 = fzSun;
let _e606 = dot(_e583, _e583);
let _e611 = (*bright);
return mix(_e603, (_e602 + ((((_e604 + vec3<f32>(0.2f, 0.2f, 0.2f)) * exp((_e606 * -22f))) * _e611) * 1.4f)), vec3((_e532 / max(1f, _e527))));
}
fn hash11_f(n: ptr<function, f32>) -> f32 {
let _e491 = (*n);
return fract((sin((_e491 * 127.1f)) * 43758.547f));
}
fn fzBurst_f(c_7: ptr<function, vec3<f32>>, q_2: ptr<function, vec2<f32>>, from_: ptr<function, vec2<f32>>, to: ptr<function, vec2<f32>>, wide: ptr<function, f32>, L_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_26: f32;
var param_27: f32;
var param_28: f32;
var param_29: f32;
var param_30: f32;
var param_31: vec3<f32>;
var param_32: vec2<f32>;
var param_33: f32;
var param_34: f32;
var param_35: vec2<f32>;
var param_36: vec3<f32>;
var phi_6813_: i32;
let _e508 = given.uHits;
if (_e508 > 0.01f) {
phi_6813_ = 0i;
loop {
let _e511 = phi_6813_;
if (_e511 < 12i) {
let _e513 = f32(_e511);
param_26 = (_e513 + 41f);
let _e515 = hash11_f((&param_26));
param_27 = ((_e513 * 3.7f) + 9f);
let _e518 = hash11_f((&param_27));
let _e520 = (*wide);
param_28 = 0f;
param_29 = 0.25f;
param_30 = _e508;
let _e525 = fzS_f((&param_28), (&param_29), (&param_30));
let _e527 = (*from_);
let _e528 = (*to);
let _e534 = (*wide);
let _e540 = (*q_2);
let _e544 = given.uKind[4i];
let _e546 = (*c_7);
param_31 = _e546;
param_32 = (_e540 - (mix(_e527, _e528, vec2(((1f - _e508) * (0.4f + (0.6f * _e518))))) + (vec2<f32>((_e515 - 0.5f), (_e518 - 0.5f)) * _e534)));
param_33 = ((_e520 * (0.05f + ((0.08f * _e518) * _e515))) * _e525);
param_34 = 1.3f;
let _e547 = (*L_1);
param_35 = _e547;
param_36 = (_e544 * 1.8f);
let _e548 = fzBubble_f((&param_31), (&param_32), (&param_33), (&param_34), (&param_35), (&param_36));
(*c_7) = _e548;
continue;
} else {
break;
}
continuing {
phi_6813_ = (_e511 + 1i);
}
}
}
let _e550 = (*c_7);
return _e550;
}
fn kindColour_f(k: ptr<function, f32>) -> vec3<f32> {
let _e491 = (*k);
(*k) = clamp(_e491, 0f, 4f);
let _e493 = (*k);
let _e495 = i32(floor(_e493));
let _e498 = given.uKind[_e495];
let _e503 = given.uKind[min((_e495 + 1i), 4i)];
let _e504 = (*k);
return mix(_e498, _e503, vec3(fract(_e504)));
}
fn fzFed_f(id: ptr<function, f32>, lv: ptr<function, f32>) -> f32 {
var param_37: f32;
var param_38: f32;
var param_39: f32;
var param_40: f32;
var param_41: f32;
var param_42: f32;
var phi_6810_: f32;
let _e498 = (*id);
if ((_e498 - (floor((_e498 / 2f)) * 2f)) < 0.5f) {
let _e504 = (*lv);
let _e505 = fzFizz;
param_37 = -0.1f;
param_38 = 0.12f;
param_39 = (_e504 + (0.3f * _e505));
let _e508 = fzS_f((&param_37), (&param_38), (&param_39));
phi_6810_ = _e508;
} else {
let _e509 = (*lv);
let _e510 = fzFizz;
param_40 = 0.06f;
param_41 = 0.6f;
param_42 = (_e509 + (0.5f * _e510));
let _e513 = fzS_f((&param_40), (&param_41), (&param_42));
phi_6810_ = _e513;
}
let _e515 = phi_6810_;
return _e515;
}
fn band_f(x_1: ptr<function, f32>) -> f32 {
let _e491 = (*x_1);
let _e493 = (clamp(_e491, 0f, 1f) * 15f);
let _e495 = i32(floor(_e493));
let _e498 = given.uBands[_e495];
let _e503 = given.uBands[min((_e495 + 1i), 15i)];
return mix(_e498, _e503, fract(_e493));
}
fn smin_f(a_1: ptr<function, f32>, b_1: ptr<function, f32>, k_1: ptr<function, f32>) -> f32 {
let _e493 = (*b_1);
let _e494 = (*a_1);
let _e497 = (*k_1);
let _e500 = clamp((0.5f + ((0.5f * (_e493 - _e494)) / _e497)), 0f, 1f);
let _e501 = (*b_1);
let _e502 = (*a_1);
let _e504 = (*k_1);
return (mix(_e501, _e502, _e500) - ((_e504 * _e500) * (1f - _e500)));
}
fn rot_f(a_2: ptr<function, f32>) -> mat2x2<f32> {
let _e491 = (*a_2);
let _e492 = cos(_e491);
let _e493 = (*a_2);
let _e494 = sin(_e493);
return mat2x2<f32>(vec2<f32>(_e492, -(_e494)), vec2<f32>(_e494, _e492));
}
fn fzFloe_f(x_2: ptr<function, vec2<f32>>, i: ptr<function, i32>) -> f32 {
var param_43: f32;
var param_44: f32;
var param_45: f32;
var q_3: vec2<f32>;
var param_46: f32;
var param_47: f32;
var param_48: f32;
var param_49: f32;
var param_50: f32;
var param_51: f32;
var param_52: f32;
var phi_6875_: vec2<f32>;
let _e503 = (*i);
let _e504 = f32(_e503);
param_43 = -0.8f;
param_44 = -0.1f;
let _e507 = fzIce;
param_45 = _e507;
let _e508 = fzS_f((&param_43), (&param_44), (&param_45));
let _e510 = fzIce;
let _e514 = (((0.36f - (0.06f * _e504)) * _e508) * (1f + (0.2f * max(_e510, 0f))));
if (_e514 < 0.02f) {
return 9f;
}
let _e516 = (*i);
if (_e516 == 0i) {
phi_6875_ = vec2<f32>(-0.2f, 0.46f);
} else {
let _e518 = (*i);
phi_6875_ = select(vec2<f32>(0.2f, -0.52f), vec2<f32>(0.5f, 0.1f), vec2((_e518 == 1i)));
}
let _e523 = phi_6875_;
let _e527 = given.uTime;
param_46 = (((_e504 * 1.3f) + 0.4f) + (0.12f * sin(((_e527 * 0.07f) + (_e504 * 1.7f)))));
let _e534 = rot_f((&param_46));
let _e535 = (*x_2);
let _e544 = (_e534 * ((_e535 - _e523) - vec2((0.02f * sin(((_e527 * 0.13f) + (_e504 * 2f)))))));
q_3 = _e544;
let _e546 = q_3[0u];
let _e551 = q_3[1u];
param_47 = (_e514 - abs(_e546));
param_48 = ((0.74f * _e514) - abs(_e551));
param_49 = (0.28f * _e514);
let _e555 = smin_f((&param_47), (&param_48), (&param_49));
param_50 = _e555;
param_51 = ((0.92f * _e514) - dot(_e544, vec2<f32>(0.8f, 0.6f)));
param_52 = (0.17f * _e514);
let _e560 = smin_f((&param_50), (&param_51), (&param_52));
return -(_e560);
}
fn fzBerry_f(q_4: ptr<function, vec2<f32>>, aa: ptr<function, f32>, h_1: ptr<function, f32>) -> vec4<f32> {
var param_53: f32;
var param_54: f32;
var param_55: f32;
var param_56: f32;
var param_57: f32;
var param_58: f32;
let _e499 = (*q_4);
let _e500 = length(_e499);
let _e505 = (*q_4);
let _e506 = (_e505 - vec2<f32>(0.3f, 0.42f));
let _e509 = given.uKind[4i];
let _e512 = given.uKind[1i];
let _e513 = (*h_1);
let _e515 = mix(_e509, _e512, vec3(_e513));
let _e516 = (_e515 * _e515);
let _e517 = fzFill;
let _e519 = fzSun;
let _e521 = (*q_4)[0u];
let _e524 = (*q_4)[1u];
let _e534 = fzLamp;
let _e538 = fzAll;
let _e541 = (*q_4)[0u];
let _e543 = (*q_4)[1u];
param_53 = 0.5f;
param_54 = 1f;
param_55 = ((-0.6f * _e541) - (0.6f * _e543));
let _e546 = fzS_f((&param_53), (&param_54), (&param_55));
let _e548 = fzAll;
let _e550 = dot(_e506, _e506);
let _e556 = ((_e516 * (((_e517 * 1.2f) + (_e519 * (0.12f + (0.9f * clamp((((0.55f * _e521) + (0.7f * _e524)) + (0.25f * sqrt(max((1f - (_e500 * _e500)), 0f)))), 0f, 1f))))) + (_e534 * 0.3f))) + ((((_e516 * _e538) * 0.35f) * _e546) + ((_e548 * 0.7f) * exp((_e550 * -22f)))));
let _e557 = (*aa);
let _e559 = (*aa);
param_56 = (1f + _e557);
param_57 = (1f - _e559);
param_58 = _e500;
let _e561 = fzS_f((&param_56), (&param_57), (&param_58));
return vec4<f32>(_e556.x, _e556.y, _e556.z, _e561);
}
fn noise_f(p_2: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_59: vec2<f32>;
var param_60: vec2<f32>;
var param_61: vec2<f32>;
var param_62: vec2<f32>;
let _e496 = (*p_2);
let _e497 = floor(_e496);
let _e498 = (*p_2);
let _e499 = fract(_e498);
f = ((_e499 * _e499) * (vec2<f32>(3f, 3f) - (_e499 * 2f)));
param_59 = _e497;
let _e504 = hash21_f((&param_59));
param_60 = (_e497 + vec2<f32>(1f, 0f));
let _e506 = hash21_f((&param_60));
let _e508 = f[0u];
param_61 = (_e497 + vec2<f32>(0f, 1f));
let _e511 = hash21_f((&param_61));
param_62 = (_e497 + vec2<f32>(1f, 1f));
let _e513 = hash21_f((&param_62));
let _e514 = f[0u];
let _e517 = f[1u];
return mix(mix(_e504, _e506, _e508), mix(_e511, _e513, _e514), _e517);
}
fn fzSlice_f(q_5: ptr<function, vec2<f32>>, aa_1: ptr<function, f32>) -> vec4<f32> {
var param_63: vec2<f32>;
var param_64: f32;
var param_65: f32;
var param_66: f32;
var param_67: f32;
var param_68: f32;
var param_69: f32;
var param_70: f32;
var param_71: f32;
var param_72: f32;
var param_73: f32;
var param_74: f32;
var param_75: f32;
var param_76: f32;
var param_77: f32;
var param_78: f32;
var param_79: f32;
var param_80: f32;
var param_81: f32;
let _e511 = (*q_5);
let _e512 = length(_e511);
if (_e512 > 1.05f) {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e515 = (*q_5)[1u];
let _e517 = (*q_5)[0u];
let _e519 = atan2(_e515, (_e517 + 0.00001f));
let _e522 = ((_e519 * 1.4323944f) + 0.2f);
let _e525 = abs((fract(_e522) - 0.5f));
param_63 = vec2<f32>((_e522 * 15f), (_e512 * 6f));
let _e532 = noise_f((&param_63));
param_64 = 0.012f;
param_65 = 0.045f;
param_66 = (((0.5f - _e525) * 0.7f) * _e512);
let _e533 = fzS_f((&param_64), (&param_65), (&param_66));
param_67 = 0.34f;
param_68 = 0.5f;
param_69 = _e525;
let _e534 = fzS_f((&param_67), (&param_68), (&param_69));
param_70 = 0.86f;
param_71 = 0.81f;
param_72 = (_e512 + (0.05f * _e534));
let _e537 = fzS_f((&param_70), (&param_71), (&param_72));
param_73 = 0.07f;
param_74 = 0.12f;
param_75 = _e512;
let _e539 = fzS_f((&param_73), (&param_74), (&param_75));
let _e541 = fzPulp;
let _e543 = fzPulp;
let _e549 = fzRind;
param_76 = 0.91f;
param_77 = 0.945f;
param_78 = _e512;
let _e550 = fzS_f((&param_76), (&param_77), (&param_78));
let _e552 = mix(mix(mix(vec3<f32>(0.97f, 0.93f, 0.74f), _e541, vec3<f32>(0.22f, 0.22f, 0.22f)), (_e543 * (0.66f + (0.62f * _e532))), vec3(((_e533 * _e537) * _e539))), _e549, vec3(_e550));
let _e553 = (*aa_1);
let _e555 = (*aa_1);
param_79 = (1f + _e553);
param_80 = (1f - _e555);
param_81 = _e512;
let _e557 = fzS_f((&param_79), (&param_80), (&param_81));
return vec4<f32>(_e552.x, _e552.y, _e552.z, _e557);
}
fn fzDye_f(k_2: ptr<function, f32>) -> vec3<f32> {
let _e491 = fzTint;
let _e492 = (*k_2);
return mix(vec3<f32>(1f, 1f, 1f), _e491, vec3(_e492));
}
fn fzSky_f(x_3: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_82: f32;
var param_83: f32;
var param_84: f32;
var param_85: vec2<f32>;
var param_86: f32;
var param_87: f32;
var param_88: f32;
var param_89: f32;
var param_90: f32;
var param_91: f32;
var param_92: vec2<f32>;
let _e503 = (*x_3)[1u];
let _e505 = (*x_3)[0u];
param_82 = -0.9f;
param_83 = 0.9f;
param_84 = (_e503 - (_e505 * 0.6f));
let _e508 = fzS_f((&param_82), (&param_83), (&param_84));
let _e511 = (*x_3);
param_85 = ((_e511 * 3.1f) + vec2<f32>(4f, 9f));
let _e514 = noise_f((&param_85));
let _e515 = (*x_3)[1u];
let _e516 = (*x_3)[0u];
param_86 = 0.2f;
param_87 = -1f;
param_88 = (_e515 - (0.4f * _e516));
let _e519 = fzS_f((&param_86), (&param_87), (&param_88));
let _e525 = given.uOwn[5i];
param_89 = 0.46f;
param_90 = 0.66f;
param_91 = (((_e514 + (0.3f * _e519)) - 0.1f) + (0.16f * _e525));
let _e528 = fzS_f((&param_89), (&param_90), (&param_91));
let _e529 = fzLeaf;
let _e530 = (*x_3);
param_92 = (_e530 * 8f);
let _e532 = noise_f((&param_92));
let _e538 = fzHaze;
let _e542 = fzWarm;
let _e544 = fzNight;
let _e549 = given.uOwn[6i];
return (mix((mix(mix(mix(vec3<f32>(0.3f, 0.58f, 0.85f), vec3<f32>(0.78f, 0.9f, 0.93f), vec3(_e508)), (_e529 * (0.5f + (0.9f * _e532))), vec3(_e528)), vec3<f32>(0.75f, 0.75f, 0.75f), vec3((0.6f * _e538))) * _e542), vec3<f32>(0.02f, 0.035f, 0.09f), vec3(_e544)) * (1f - (0.93f * max(-(_e549), 0f))));
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_384_: bool;
var phi_391_: bool;
var phi_398_: bool;
let _e492 = (*uv)[0u];
let _e493 = (_e492 < 0f);
phi_384_ = _e493;
if !(_e493) {
let _e495 = (*uv)[0u];
phi_384_ = (_e495 > 1f);
}
let _e498 = phi_384_;
phi_391_ = _e498;
if !(_e498) {
let _e501 = (*uv)[1u];
phi_391_ = (_e501 < 0f);
}
let _e504 = phi_391_;
phi_398_ = _e504;
if !(_e504) {
let _e507 = (*uv)[1u];
phi_398_ = (_e507 > 1f);
}
let _e510 = phi_398_;
if _e510 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e511 = (*uv);
let _e512 = textureSample(uMapT, uMapS, _e511);
return _e512;
}
fn fzGlassFloor_f(p_3: ptr<function, vec2<f32>>) -> vec3<f32> {
var q_6: vec2<f32>;
var hit: vec2<f32>;
var side: vec2<f32>;
var look: vec2<f32>;
var param_93: f32;
var param_94: f32;
var param_95: f32;
var param_96: vec2<f32>;
var param_97: vec2<f32>;
var param_98: vec2<f32>;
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
var param_112: f32;
var param_113: f32;
var f_1: vec2<f32>;
var param_114: vec2<f32>;
var param_115: f32;
var param_116: f32;
var param_117: f32;
var param_118: f32;
var param_119: f32;
var param_120: f32;
var param_121: vec2<f32>;
var x_4: vec2<f32>;
var param_122: vec2<f32>;
var param_123: vec2<f32>;
var param_124: f32;
var param_125: f32;
var param_126: f32;
var param_127: f32;
var param_128: f32;
var param_129: f32;
var param_130: f32;
var param_131: f32;
var param_132: f32;
var param_133: f32;
var param_134: f32;
var param_135: f32;
var param_136: f32;
var param_137: f32;
var param_138: f32;
var param_139: f32;
var lq: vec2<f32>;
var param_140: f32;
var le: vec4<f32>;
var param_141: vec2<f32>;
var param_142: f32;
var param_143: f32;
var param_144: f32;
var param_145: f32;
var param_146: f32;
var param_147: f32;
var q2_: vec2<f32>;
var param_148: f32;
var d: vec3<f32>;
var param_149: f32;
var param_150: f32;
var param_151: f32;
var s2_: vec4<f32>;
var param_152: vec2<f32>;
var param_153: f32;
var param_154: f32;
var param_155: f32;
var param_156: f32;
var param_157: f32;
var param_158: f32;
var be: vec4<f32>;
var param_159: vec2<f32>;
var param_160: f32;
var param_161: f32;
var param_162: vec2<f32>;
var param_163: i32;
var param_164: vec2<f32>;
var param_165: i32;
var param_166: f32;
var param_167: f32;
var param_168: f32;
var param_169: vec2<f32>;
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
var param_183: f32;
var param_184: f32;
var param_185: f32;
var param_186: f32;
var param_187: f32;
var param_188: f32;
var param_189: f32;
var param_190: f32;
var param_191: f32;
var param_192: f32;
var param_193: f32;
var param_194: f32;
var param_195: vec3<f32>;
var param_196: vec2<f32>;
var param_197: f32;
var param_198: f32;
var param_199: vec2<f32>;
var param_200: vec3<f32>;
var param_201: vec3<f32>;
var param_202: vec2<f32>;
var param_203: vec2<f32>;
var param_204: vec2<f32>;
var param_205: f32;
var param_206: vec2<f32>;
var phi_6878_: f32;
var phi_6876_: vec3<f32>;
var phi_6879_: vec3<f32>;
var phi_6880_: vec4<f32>;
var phi_6885_: vec3<f32>;
var phi_6883_: f32;
var phi_6894_: vec3<f32>;
var phi_6886_: f32;
var phi_6910_: f32;
var phi_6911_: f32;
var phi_6912_: f32;
var phi_6893_: vec3<f32>;
var phi_6895_: vec3<f32>;
var phi_6887_: f32;
var phi_6919_: vec3<f32>;
var phi_6892_: vec3<f32>;
var phi_6896_: vec3<f32>;
var phi_6888_: i32;
var phi_6901_: f32;
var phi_6903_: f32;
var phi_6920_: vec3<f32>;
var phi_6891_: vec3<f32>;
var phi_6890_: vec3<f32>;
var phi_6889_: i32;
var phi_6897_: f32;
var phi_6921_: vec3<f32>;
var local: vec3<f32>;
var local_1: vec3<f32>;
var local_2: vec3<f32>;
var local_3: vec3<f32>;
var local_4: vec3<f32>;
let _e618 = given.uTime;
let _e619 = fzRoom;
let _e626 = (*p_3);
let _e627 = (_e626 - vec2<f32>(mix(-0.02f, 0.14f, _e619), (0.09f + (0.008f * sin((_e618 * 0.09f))))));
q_6 = _e627;
let _e630 = given.uOwn[4i];
let _e633 = given.uSpace;
let _e637 = fzIce;
let _e640 = exp2((((0.7f * _e630) + (0.08f * (_e633 - 0.5f))) + (0.4f * _e637)));
let _e641 = (3f * _e640);
let _e643 = max(length(_e627), 0.001f);
let _e646 = given.uRes[1u];
fzPx = (1f / _e646);
let _e648 = (_e643 * _e643);
let _e649 = dot(_e627, vec2<f32>(-0.38f, -0.22f));
let _e657 = ((-(_e649) + sqrt(max(((_e649 * _e649) - (_e648 * -0.8072f)), 0f))) / _e648);
let _e659 = clamp((_e657 / _e641), 0f, 1f);
let _e661 = ((_e627 * _e657) + vec2<f32>(-0.38f, -0.22f));
hit = _e661;
let _e665 = (_e661 / vec2(max(length(_e661), 0.001f)));
side = _e665;
let _e667 = (_e627 / vec2(_e643));
look = _e667;
param_93 = -0.5f;
param_94 = 0.9f;
param_95 = dot(_e665, vec2<f32>(-0.85f, -0.5f));
let _e669 = fzS_f((&param_93), (&param_94), (&param_95));
param_96 = ((_e665 * 2.1f) + vec2<f32>((_e659 * 0.9f), 3f));
let _e674 = noise_f((&param_96));
param_97 = ((_e665 * 8f) + vec2<f32>(_e659, (0.02f * _e618)));
let _e679 = noise_f((&param_97));
param_98 = ((_e665 * 31f) + vec2(_e659));
let _e683 = noise_f((&param_98));
let _e684 = fzLeaf;
let _e689 = fzLeaf;
param_99 = 0.4f;
param_100 = 1f;
param_101 = _e659;
let _e697 = fzS_f((&param_99), (&param_100), (&param_101));
let _e702 = fzFizz;
param_102 = 0.42f;
param_103 = 0.95f;
param_104 = ((((((0.5f * _e674) + (0.36f * _e679)) + (0.2f * _e683)) + (0.5f * _e697)) + (0.15f * _e669)) - (0.12f * _e702));
let _e705 = fzS_f((&param_102), (&param_103), (&param_104));
let _e708 = fzFill;
let _e710 = fzSun;
let _e716 = fzTint;
let _e717 = fzTint;
param_105 = 0.1f;
param_106 = 0.8f;
param_107 = (_e659 + (0.12f * _e669));
let _e723 = fzS_f((&param_105), (&param_106), (&param_107));
let _e726 = (((mix(((_e684 * (0.04f + (0.4f * _e674))) + vec3<f32>(0f, 0.025f, 0.04f)), mix(vec3<f32>(0.4f, 0.76f, 0.8f), (_e689 * 1.6f), vec3<f32>(0.12f, 0.12f, 0.12f)), vec3(_e705)) * ((_e708 * 1.3f) + (_e710 * (0.3f + (0.7f * _e669))))) * mix(vec3<f32>(1f, 1f, 1f), (_e716 * _e717), vec3<f32>(0.85f, 0.85f, 0.85f))) * (0.3f + (0.8f * _e723)));
param_108 = 0.5f;
param_109 = 0.8f;
param_110 = _e679;
let _e727 = fzS_f((&param_108), (&param_109), (&param_110));
param_111 = 0.1f;
param_112 = 1f;
param_113 = _e659;
let _e728 = fzS_f((&param_111), (&param_112), (&param_113));
let _e729 = (_e727 * _e728);
let _e732 = given.uOwn[6i];
let _e733 = (_e732 < 0f);
phi_6878_ = _e729;
phi_6876_ = _e726;
if _e733 {
let _e735 = max(-(_e732), 0f);
phi_6878_ = (_e729 * (1f - (0.8f * _e735)));
phi_6876_ = (_e726 * (1f - (0.94f * _e735)));
}
let _e743 = phi_6878_;
let _e745 = phi_6876_;
phi_6879_ = _e745;
if (_e732 > 0f) {
let _e748 = side[1u];
let _e750 = side[0u];
let _e752 = atan2(_e748, (_e750 + 0.00001f));
let _e754 = (_e752 * 4.138028f);
let _e757 = (log(max(_e657, 0.05f)) * 4.2f);
let _e760 = vec2<f32>((_e754 + _e757), (_e754 - _e757));
let _e761 = floor(_e760);
let _e767 = (fract(_e760) - vec2<f32>(0.5f, 0.5f));
f_1 = _e767;
param_114 = ((_e761 - (floor((_e761 / vec2<f32>(26f, 26f))) * vec2<f32>(26f, 26f))) + vec2<f32>(3f, 3f));
let _e769 = hash21_f((&param_114));
let _e771 = f_1[0u];
let _e774 = f_1[1u];
let _e779 = fzPx;
let _e781 = ((_e779 * 7f) / _e643);
let _e794 = fzAll;
let _e795 = fzLamp;
let _e798 = fzTint;
param_115 = (0.022f + _e781);
param_116 = 0f;
param_117 = (0.5f - max(abs(_e771), abs(_e774)));
let _e802 = fzS_f((&param_115), (&param_116), (&param_117));
let _e812 = given.uKeys;
let _e816 = given.uLevel;
param_118 = 0f;
param_119 = 0.2f;
param_120 = (1.1f - _e781);
let _e825 = fzS_f((&param_118), (&param_119), (&param_120));
phi_6879_ = mix(_e745, ((_e745 * (((0.18f + ((1.2f * _e769) * _e769)) + ((1.6f * dot(_e767, vec2<f32>(0.9f, 0.5f))) * (_e769 - 0.4f))) + ((0.5f * step(0.8f, _e769)) * _e669))) + (((_e794 + (_e795 * 0.5f)) * mix(vec3<f32>(1f, 1f, 1f), _e798, vec3<f32>(0.5f, 0.5f, 0.5f))) * (((0.36f * _e802) * (0.25f + (0.75f * _e669))) + ((0.25f * step(0.86f, fract((_e769 * 7f)))) * ((0.4f + (0.6f * _e812)) + (0.5f * _e816)))))), vec3((max(_e732, 0f) * _e825)));
}
let _e830 = phi_6879_;
let _e831 = fzKey;
let _e832 = fzTint;
let _e839 = fzLight;
let _e843 = hit[1u];
let _e845 = hit[0u];
param_121 = vec2<f32>((abs(atan2(_e843, (_e845 + 0.00001f))) * 0.31830987f), clamp((1.1f - (1.1f * _e659)), 0f, 1f));
let _e854 = piece_f((&param_121));
phi_6880_ = _e854;
if _e733 {
phi_6880_ = (_e854 * (1f - (0.55f * max(-(_e732), 0f))));
}
let _e861 = phi_6880_;
let _e862 = _e861.xyz;
let _e870 = given.uEnergy;
let _e877 = given.uHits;
let _e879 = ((_e659 - 0.25f) - (0.6f * _e877));
let _e882 = given.uCue;
let _e884 = ((_e659 - 0.2f) - (0.75f * _e882));
let _e885 = fzAll;
let _e886 = fzLamp;
let _e888 = fzTint;
let _e896 = (0.5f * _e882);
let _e906 = (((_e830 + (((((_e831 * _e832) * _e743) * 0.4f) * (0.2f + (0.8f * _e669))) * _e839)) + (((_e862 * _e862) * ((0.1f + (0.6f * _e705)) + (0.4f * _e743))) * (0.3f + (0.9f * _e870)))) + ((((_e885 + _e886) * _e888) * (((0.35f * _e877) * exp(((-(_e879) * _e879) * 120f))) + (_e896 * exp(((-(_e884) * _e884) * 60f))))) * (0.4f + _e679)));
let _e907 = (_e627 * _e641);
let _e908 = (_e907 + vec2<f32>(-0.38f, -0.22f));
x_4 = _e908;
let _e910 = x_4[1u];
let _e916 = x_4[0u];
let _e918 = x_4[1u];
let _e924 = x_4[1u];
let _e926 = x_4[0u];
let _e936 = given.uLow;
let _e939 = (vec2<f32>(sin(((_e910 * 5f) + (_e618 * 0.5f))), (sin((((_e916 * 6f) + (_e918 * 2f)) - (_e618 * 0.44f))) + (0.6f * sin((((_e924 * 9f) + (_e926 * 4f)) - (_e618 * 0.57f)))))) * (0.006f + (0.012f * _e936)));
let _e940 = (_e908 + _e939);
x_4 = _e940;
let _e941 = length(_e940);
let _e942 = (_e941 - 1f);
let _e943 = fzPx;
let _e944 = (_e943 * _e641);
let _e945 = (_e944 * 1.5f);
phi_6885_ = _e906;
if (_e942 < 0.2f) {
let _e947 = x_4;
param_122 = ((_e947 * 1.1f) + (_e939 * 4f));
let _e951 = fzSky_f((&param_122));
let _e952 = fzLight;
let _e956 = x_4;
let _e959 = ((_e956 - vec2<f32>(0.16f, 0.3f)) + (_e939 * 5f));
let _e960 = fzKey;
let _e961 = dot(_e959, _e959);
let _e972 = given.uPad;
param_123 = (((_e956 * 6f) + (_e939 * 30f)) + vec2<f32>((_e618 * 0.1f), (_e618 * -0.12f)));
let _e985 = noise_f((&param_123));
let _e986 = fzKey;
param_124 = 0.55f;
param_125 = 0.85f;
param_126 = _e985;
let _e988 = fzS_f((&param_124), (&param_125), (&param_126));
let _e991 = given.uLevel;
param_127 = 0.7f;
let _e995 = fzDye_f((&param_127));
let _e997 = fzAll;
let _e998 = fzLamp;
let _e1005 = given.uKeys;
param_128 = -0.15f;
param_129 = -0.1f;
param_130 = _e942;
let _e1011 = fzS_f((&param_128), (&param_129), (&param_130));
param_131 = 0.035f;
param_132 = 0f;
param_133 = abs((_e941 + -0.86f));
let _e1017 = fzS_f((&param_131), (&param_132), (&param_133));
param_134 = 0.12f;
param_135 = 0f;
param_136 = _e942;
let _e1021 = fzS_f((&param_134), (&param_135), (&param_136));
param_137 = _e945;
param_138 = (_e944 * -1.5f);
param_139 = _e942;
let _e1026 = fzS_f((&param_137), (&param_138), (&param_139));
phi_6885_ = mix((_e906 * (1f - (0.75f * _e1021))), (mix(((((_e951 * (0.65f + (0.25f * _e952))) + ((_e960 * ((2.2f * exp((_e961 * -70f))) + (0.4f * exp((_e961 * -5f))))) * (0.6f + (0.6f * _e972)))) + (((_e986 * 0.3f) * _e988) * (0.4f + _e991))) * _e995), (((_e997 + (_e998 * 0.3f)) * vec3<f32>(0.85f, 0.97f, 1f)) * ((0.6f + (0.4f * _e679)) + ((0.1f + (0.9f * _e1005)) * _e683))), vec3((_e1011 * 0.85f))) * (1f - (0.85f * _e1017))), vec3(_e1026));
}
let _e1030 = phi_6885_;
param_140 = (0.5f + (0.05f * sin((_e618 * 0.1f))));
let _e1035 = rot_f((&param_140));
let _e1036 = (_e907 * 0.9f);
lq = ((_e1035 * (_e1036 + vec2<f32>(0.17000002f, 0.16f))) * vec2<f32>(2.1276596f, 2.1276596f));
let _e1043 = given.uOwn[7i];
let _e1044 = (_e1043 < 0f);
phi_6883_ = 1f;
if _e1044 {
let _e1046 = max(-(_e1043), 0f);
let _e1051 = lq;
lq = (_e1051 / vec2(max((1f - _e1046), 0.02f)));
phi_6883_ = (1f - step(0.97f, _e1046));
}
let _e1055 = phi_6883_;
let _e1056 = fzPx;
let _e1059 = lq;
param_141 = _e1059;
param_142 = ((_e1056 * _e641) * 3f);
let _e1060 = fzSlice_f((&param_141), (&param_142));
le = (_e1060 * vec4<f32>(1f, 1f, 1f, _e1055));
let _e1064 = lq;
param_143 = 1.25f;
param_144 = 0.95f;
param_145 = length(_e1064);
let _e1066 = fzS_f((&param_143), (&param_144), (&param_145));
let _e1070 = fzAll;
let _e1072 = lq[1u];
let _e1076 = fzLamp;
let _e1080 = given.uPhrase;
let _e1084 = le;
let _e1086 = (_e1084.xyz * (((_e1070 * (0.85f + (0.25f * _e1072))) + (_e1076 * 0.3f)) * (0.95f + (0.35f * _e1080))));
le[0u] = _e1086.x;
le[1u] = _e1086.y;
le[2u] = _e1086.z;
let _e1093 = le;
let _e1096 = le[3u];
let _e1098 = mix((_e1030 * (1f - ((_e1055 * 0.5f) * _e1066))), _e1093.xyz, vec3(_e1096));
phi_6893_ = _e1098;
if (_e1043 > 0f) {
let _e1100 = fzPulp;
let _e1101 = fzRind;
phi_6894_ = _e1098;
phi_6886_ = 0f;
loop {
let _e1103 = phi_6894_;
let _e1105 = phi_6886_;
local_2 = _e1103;
if (_e1105 < 8f) {
param_146 = (_e1105 + 5.2f);
let _e1108 = hash11_f((&param_146));
param_147 = ((_e1105 * 2.3f) + 1.1f);
let _e1111 = hash11_f((&param_147));
let _e1120 = (((_e1105 * 0.785f) + (0.5f * (_e1108 - 0.5f))) + (0.06f * sin(((_e618 * 0.07f) + _e1105))));
param_148 = ((_e1108 * 6f) + (((_e1111 - 0.5f) * 0.1f) * _e618));
let _e1126 = rot_f((&param_148));
let _e1127 = (0.1f * _e1111);
let _e1149 = ((_e1126 * (((_e907 * (0.86f + _e1127)) + vec2<f32>(-0.38f, -0.22f)) - (vec2<f32>(cos(_e1120), sin(_e1120)) * (0.3f + (0.42f * (_e1105 - (floor((_e1105 / 2f)) * 2f))))))) / vec2(((0.25f + _e1127) * sqrt(max(max(_e1043, 0f), 0.0001f)))));
q2_ = _e1149;
let _e1157 = given.uKind[i32((_e1105 - (floor((_e1105 / 5f)) * 5f)))];
d = _e1157;
let _e1159 = d[0u];
let _e1161 = d[1u];
let _e1163 = d[2u];
let _e1168 = (_e1157 / vec3(max(max(_e1159, max(_e1161, _e1163)), 0.2f)));
d = _e1168;
fzPulp = mix(_e1100, (vec3<f32>(0.06f, 0.06f, 0.06f) + ((_e1168 * 0.94f) * _e1168)), vec3((0.85f * step(0.2f, _e1108))));
let _e1176 = fzPulp;
fzRind = mix(_e1101, (_e1176 * 0.7f), vec3(step(0.4f, _e1108)));
param_149 = 1.3f;
param_150 = 0.92f;
param_151 = length((_e1149 + vec2<f32>(0.06f, 0.06f)));
let _e1183 = fzS_f((&param_149), (&param_150), (&param_151));
let _e1187 = fzPx;
param_152 = _e1149;
param_153 = ((_e1187 * _e641) * 4f);
let _e1190 = fzSlice_f((&param_152), (&param_153));
s2_ = _e1190;
if (_e1105 < 1f) {
let _e1193 = given.uDrone;
phi_6912_ = _e1193;
} else {
if (_e1105 < 2f) {
let _e1196 = given.uPad;
phi_6911_ = _e1196;
} else {
if (_e1105 < 3f) {
let _e1199 = given.uTexture;
phi_6910_ = _e1199;
} else {
phi_6910_ = _e1080;
}
let _e1201 = phi_6910_;
phi_6911_ = _e1201;
}
let _e1203 = phi_6911_;
phi_6912_ = _e1203;
}
let _e1205 = phi_6912_;
let _e1207 = fzAll;
let _e1209 = q2_[1u];
let _e1212 = fzLight;
let _e1216 = fzLamp;
let _e1224 = s2_[3u];
local_1 = mix((_e1103 * (1f - (0.5f * _e1183))), ((_e1190.xyz * ((_e1207 * ((0.7f + (0.2f * _e1209)) + (0.35f * _e1212))) + (_e1216 * 0.35f))) * (0.8f + (0.4f * _e1205))), vec3(_e1224));
continue;
} else {
break;
}
continuing {
let _e1537 = local_1;
phi_6894_ = _e1537;
phi_6886_ = (_e1105 + 1f);
}
}
fzPulp = _e1100;
fzRind = _e1101;
let _e1544 = local_2;
phi_6893_ = _e1544;
}
let _e1229 = phi_6893_;
phi_6892_ = _e1229;
if (_e1044 && (_e942 < 0.8f)) {
phi_6895_ = _e1229;
phi_6887_ = 0f;
loop {
let _e1233 = phi_6895_;
let _e1235 = phi_6887_;
local_3 = _e1233;
if (_e1235 < 18f) {
param_154 = (_e1235 + 2.2f);
let _e1238 = hash11_f((&param_154));
param_155 = ((_e1235 * 1.7f) + 11f);
let _e1241 = hash11_f((&param_155));
let _e1249 = (_e1235 * 2.4f);
let _e1268 = max(((0.1f + (0.07f * _e1241)) * max(-(_e1043), 0f)), 0.001f);
let _e1270 = ((((_e907 * (0.7f + (0.25f * _e1241))) + vec2<f32>(-0.38f, -0.22f)) - ((vec2<f32>(cos(_e1249), sin(_e1249)) * (sqrt(_e1238) * 0.86f)) + (sin((vec2((_e618 * (0.2f + (0.1f * _e1238)))) + (vec2<f32>(1f, 2f) * _e1235))) * 0.015f))) / vec2(_e1268));
if (dot(_e1270, _e1270) > 2f) {
phi_6919_ = _e1233;
continue;
}
param_156 = 1.4f;
param_157 = 0.9f;
param_158 = length((_e1270 + vec2<f32>(0.1f, 0.1f)));
let _e1275 = fzS_f((&param_156), (&param_157), (&param_158));
let _e1279 = fzPx;
param_159 = _e1270;
param_160 = (((_e1279 * _e641) * 1.4f) / _e1268);
param_161 = _e1241;
let _e1283 = fzBerry_f((&param_159), (&param_160), (&param_161));
be = _e1283;
let _e1284 = fzLight;
let _e1292 = (_e1283.xyz * ((0.75f + (0.3f * _e1284)) + ((0.6f * _e1080) * step(0.5f, _e1238))));
be[0u] = _e1292.x;
be[1u] = _e1292.y;
be[2u] = _e1292.z;
let _e1299 = be;
let _e1302 = be[3u];
phi_6919_ = mix((_e1233 * (1f - (0.45f * _e1275))), _e1299.xyz, vec3(_e1302));
continue;
} else {
break;
}
continuing {
let _e1306 = phi_6919_;
phi_6895_ = _e1306;
phi_6887_ = (_e1235 + 1f);
}
}
let _e1550 = local_3;
phi_6892_ = _e1550;
}
let _e1309 = phi_6892_;
phi_6891_ = _e1309;
if (_e942 < 0.6f) {
phi_6896_ = _e1309;
phi_6888_ = 0i;
loop {
let _e1312 = phi_6896_;
let _e1314 = phi_6888_;
local_4 = _e1312;
if (_e1314 < 3i) {
let _e1316 = (_e1314 == 1i);
if _e1316 {
let _e1317 = fzBob;
phi_6901_ = (0.84f - (0.08f * _e1317));
} else {
phi_6901_ = 0.84f;
}
let _e1321 = phi_6901_;
let _e1324 = (_e939 * 0.5f);
param_162 = (((_e907 * _e1321) + vec2<f32>(-0.38f, -0.22f)) + _e1324);
param_163 = _e1314;
let _e1326 = fzFloe_f((&param_162), (&param_163));
let _e1327 = -(_e1326);
if (_e1327 < -0.3f) {
phi_6920_ = _e1312;
continue;
}
param_164 = (((_e907 * 0.92f) + vec2<f32>(-0.38f, -0.22f)) + _e1324);
param_165 = _e1314;
let _e1332 = fzFloe_f((&param_164), (&param_165));
param_166 = _e945;
param_167 = (_e944 * -1.5f);
param_168 = min(_e1326, _e1332);
let _e1335 = fzS_f((&param_166), (&param_167), (&param_168));
if (_e1335 <= 0f) {
phi_6920_ = _e1312;
continue;
}
let _e1337 = fzTint;
let _e1338 = fzAll;
let _e1343 = x_4;
param_169 = ((_e1343 * 0.7f) + (vec2<f32>(-1.6f, 1.2f) * _e1327));
let _e1347 = fzSky_f((&param_169));
param_170 = 0.6f;
let _e1349 = fzDye_f((&param_170));
let _e1351 = fzAll;
let _e1352 = fzLamp;
param_171 = 0f;
param_172 = 0.07f;
param_173 = _e1327;
let _e1357 = fzS_f((&param_171), (&param_172), (&param_173));
let _e1360 = fzKey;
param_174 = 0.014f;
param_175 = 0f;
param_176 = abs((-0.004f - _e1326));
let _e1363 = fzS_f((&param_174), (&param_175), (&param_176));
param_177 = 0.3f;
param_178 = 0.6f;
param_179 = _e679;
let _e1365 = fzS_f((&param_177), (&param_178), (&param_179));
if _e1316 {
param_180 = 0f;
param_181 = 0.12f;
param_182 = _e1327;
let _e1367 = fzS_f((&param_180), (&param_181), (&param_182));
phi_6903_ = (_e896 * _e1367);
} else {
phi_6903_ = 0f;
}
let _e1370 = phi_6903_;
phi_6920_ = mix(_e1312, (mix((_e1337 * (vec3<f32>(0.006f, 0.06f, 0.075f) + ((_e1338 * 0.12f) * _e683))), (((_e1347 * 0.8f) * _e1349) + ((_e1351 + (_e1352 * 0.2f)) * 0.14f)), vec3(_e1357)) + (_e1360 * (((0.9f * _e1363) * _e1365) + _e1370))), vec3(_e1335));
continue;
} else {
break;
}
continuing {
let _e1377 = phi_6920_;
phi_6896_ = _e1377;
phi_6888_ = (_e1314 + 1i);
}
}
let _e1558 = local_4;
phi_6891_ = _e1558;
}
let _e1380 = phi_6891_;
let _e1382 = q_6[1u];
let _e1384 = q_6[0u];
let _e1386 = atan2(_e1382, (_e1384 + 0.00001f));
phi_6890_ = _e1380;
phi_6889_ = 0i;
loop {
let _e1388 = phi_6890_;
let _e1390 = phi_6889_;
local = _e1388;
if (_e1390 < 4i) {
let _e1392 = f32(_e1390);
let _e1394 = (7f + (3f * _e1392));
let _e1398 = (((_e1386 * 0.15915494f) * _e1394) + (0.37f * _e1392));
let _e1399 = floor(_e1398);
let _e1403 = (_e1399 - (floor((_e1399 / _e1394)) * _e1394));
param_183 = (_e1403 + (17f * _e1392));
let _e1406 = hash11_f((&param_183));
param_184 = ((_e1403 + (31f * _e1392)) + 5f);
let _e1410 = hash11_f((&param_184));
let _e1414 = ((0.3f + (0.2f * _e1392)) + (0.16f * _e1406));
let _e1415 = (_e1414 / _e643);
if (_e1415 > (_e640 * 3.3000002f)) {
phi_6921_ = _e1388;
continue;
}
if (_e1390 < 3i) {
param_185 = ((_e1403 + 0.5f) / _e1394);
let _e1421 = band_f((&param_185));
phi_6897_ = _e1421;
} else {
let _e1423 = given.uTexture;
phi_6897_ = _e1423;
}
let _e1425 = phi_6897_;
let _e1428 = (9f + floor((_e1410 * 5f)));
let _e1432 = ((_e618 * _e1428) / (8f + (2f * _e1406)));
let _e1436 = (_e1432 - (floor((_e1432 / 64f)) * 64f));
let _e1442 = floor(((pow((_e1415 / _e641), 0.625f) * _e1428) - _e1436));
let _e1446 = clamp((((_e1442 + 0.5f) + _e1436) / _e1428), 0.02f, 1f);
let _e1448 = (_e641 * pow(_e1446, 1.6f));
let _e1465 = (((((fract(_e1398) - 0.5f) - (0.3f * (_e1410 - 0.5f))) / _e1394) * 6.2831855f) - ((0.05f * sin((((_e1448 * 2.2f) + (_e1406 * 9f)) + (_e618 * 0.3f)))) / (1f + _e1392)));
let _e1473 = fzFizz;
let _e1486 = (_e1386 - _e1465);
let _e1491 = ((vec2<f32>(cos(_e1486), sin(_e1486)) * _e1414) + vec2<f32>(-0.38f, -0.22f));
param_186 = _e1442;
param_187 = _e1425;
let _e1492 = fzFed_f((&param_186), (&param_187));
param_188 = 0.98f;
param_189 = 0.9f;
param_190 = dot(_e1491, _e1491);
let _e1496 = fzS_f((&param_188), (&param_189), (&param_190));
param_191 = 1f;
param_192 = 0.95f;
param_193 = _e1446;
let _e1497 = fzS_f((&param_191), (&param_192), (&param_193));
let _e1506 = look[1u];
let _e1509 = look[0u];
param_194 = (_e1406 * 4f);
let _e1519 = kindColour_f((&param_194));
param_195 = _e1388;
param_196 = ((_e667 * ((cos(_e1465) * _e643) - (_e1414 / _e1448))) + ((vec2<f32>(-(_e1506), _e1509) * sin(_e1465)) * _e643));
param_197 = ((min((((0.006f + (((0.06f * _e1446) * _e1446) * _e1446)) / _e1448) * ((0.75f + (0.5f * _e1425)) + (0.3f * _e1473))), ((((((0.4f * _e1414) / (_e1448 * _e1448)) * _e641) * 1.6f) * pow(_e1446, 0.6f)) / _e1428)) * max(step(0.72f, _e1410), _e1492)) * (_e1496 * _e1497));
param_198 = (0.8f + (0.6f * _e1425));
param_199 = -(_e667);
param_200 = (_e1519 * _e1425);
let _e1521 = fzBubble_f((&param_195), (&param_196), (&param_197), (&param_198), (&param_199), (&param_200));
phi_6921_ = _e1521;
continue;
} else {
break;
}
continuing {
let _e1523 = phi_6921_;
phi_6890_ = _e1523;
phi_6889_ = (_e1390 + 1i);
}
}
let _e1527 = local;
param_201 = _e1527;
param_202 = _e627;
param_203 = vec2<f32>(-0.45f, -0.2f);
param_204 = vec2<f32>(-0.2f, -0.09f);
param_205 = 0.19f;
param_206 = -(_e667);
let _e1528 = fzBurst_f((&param_201), (&param_202), (&param_203), (&param_204), (&param_205), (&param_206));
return _e1528;
}
fn fzEdge_f(q_7: ptr<function, vec3<f32>>) -> f32 {
let _e491 = (*q_7);
(*q_7) = abs(_e491);
let _e494 = (*q_7)[0u];
let _e496 = (*q_7)[1u];
let _e498 = (*q_7)[0u];
let _e499 = (*q_7)[1u];
let _e502 = (*q_7)[2u];
return max(min(_e494, _e496), min(max(_e498, _e499), _e502));
}
fn fzNet_f(q_8: ptr<function, vec2<f32>>, t: ptr<function, f32>, sharp: ptr<function, f32>) -> f32 {
var param_207: vec2<f32>;
var param_208: vec2<f32>;
let _e495 = (*q_8);
let _e496 = (*t);
let _e498 = (*t);
param_207 = (_e495 + vec2<f32>((_e496 * 0.16f), (_e498 * 0.09f)));
let _e502 = noise_f((&param_207));
let _e503 = (*q_8);
let _e505 = (*t);
let _e507 = (*t);
param_208 = (((_e503 * 1.37f) - vec2<f32>((_e505 * 0.11f), (_e507 * -0.13f))) + vec2<f32>(5f, 5f));
let _e513 = noise_f((&param_208));
let _e516 = (*sharp);
let _e519 = clamp((1f - (abs((_e502 - _e513)) * _e516)), 0f, 1f);
return ((_e519 * _e519) * _e519);
}
fn fzWide_f(y: ptr<function, f32>) -> f32 {
let _e491 = (*y);
let _e492 = fzTall;
let _e496 = fzBroad;
return (mix(0.195f, 0.265f, clamp((_e491 / _e492), 0f, 1f)) * _e496);
}
fn fzShade_f(w: ptr<function, vec2<f32>>, px: ptr<function, f32>) -> vec3<f32> {
var k_3: vec2<f32>;
var param_209: f32;
var param_210: f32;
var param_211: f32;
var param_212: f32;
var param_213: f32;
var param_214: f32;
var param_215: f32;
var param_216: f32;
var param_217: f32;
var param_218: f32;
var param_219: f32;
var param_220: f32;
var param_221: f32;
var param_222: f32;
var param_223: f32;
var param_224: f32;
var param_225: f32;
var param_226: f32;
var param_227: f32;
var param_228: vec2<f32>;
var param_229: f32;
var param_230: f32;
var param_231: vec2<f32>;
var param_232: f32;
var param_233: f32;
var param_234: f32;
var param_235: f32;
var param_236: f32;
var param_237: f32;
var param_238: f32;
var param_239: f32;
var param_240: vec2<f32>;
var param_241: f32;
var param_242: f32;
var param_243: f32;
var param_244: f32;
var param_245: f32;
var param_246: f32;
var param_247: f32;
let _e532 = (*w);
let _e533 = fzGx;
let _e535 = (_e532 - vec2<f32>(_e533, 0f));
let _e536 = fzHard;
let _e539 = fzHard;
let _e542 = vec2<f32>((-1.25f - (0.45f * _e536)), (-0.06f - (0.16f * _e539)));
k_3 = _e542;
let _e543 = dot(_e542, _e542);
let _e545 = (dot(_e535, _e542) / _e543);
let _e546 = fzTall;
let _e547 = clamp(_e545, 0f, _e546);
param_209 = _e547;
let _e548 = fzWide_f((&param_209));
let _e549 = (*px);
let _e552 = given.uTone;
let _e555 = fzHaze;
let _e559 = ((0.003f + _e549) + (((0.028f - (0.02f * _e552)) + (0.12f * _e555)) * _e547));
param_210 = _e559;
param_211 = -(_e559);
param_212 = (length((_e535 - (_e542 * _e547))) - _e548);
let _e565 = fzS_f((&param_210), (&param_211), (&param_212));
if (_e565 <= 0f) {
return vec3<f32>(1f, 1f, 1f);
}
let _e568 = k_3[1u];
let _e571 = k_3[0u];
let _e576 = ((dot(_e535, vec2<f32>(-(_e568), _e571)) / sqrt(_e543)) / _e548);
let _e577 = abs(_e576);
let _e579 = given.uTime;
let _e580 = fzFull;
let _e582 = fzFull;
param_213 = (_e580 + 0.02f);
param_214 = (_e582 - 0.02f);
param_215 = (_e545 + ((0.06f * _e576) * _e576));
let _e587 = fzS_f((&param_213), (&param_214), (&param_215));
param_216 = 0.75f;
param_217 = 1f;
param_218 = _e577;
let _e588 = fzS_f((&param_216), (&param_217), (&param_218));
let _e600 = (_e577 - (0.8f * pow(clamp((1f - (_e545 * 2.9411764f)), 0f, 1f), 1.4f)));
param_219 = 0.02f;
param_220 = -0.02f;
param_221 = _e600;
let _e605 = fzS_f((&param_219), (&param_220), (&param_221));
param_222 = -0.1f;
param_223 = 0.06f;
param_224 = _e545;
let _e611 = fzS_f((&param_222), (&param_223), (&param_224));
param_225 = 0.22f;
param_226 = 0.36f;
param_227 = _e545;
let _e617 = fzS_f((&param_225), (&param_226), (&param_227));
let _e620 = (((exp(((-(_e600) * _e600) * 700f)) + ((0.5f * _e605) * exp((_e600 * 5f)))) * _e611) + ((exp(((-(_e576) * _e576) * 34f)) * _e617) * 0.75f));
let _e634 = (vec2<f32>((_e545 * 9f), (_e576 * 2.6f)) + (vec2<f32>(sin(((_e576 * 4f) + (_e579 * 0.21f))), sin(((_e545 * 13f) - (_e579 * 0.26f)))) * 0.35f));
param_228 = _e634;
param_229 = _e579;
param_230 = 4.2f;
let _e635 = fzNet_f((&param_228), (&param_229), (&param_230));
param_231 = ((_e634 * 2.1f) + vec2<f32>(7f, 7f));
param_232 = (_e579 * 1.2f);
param_233 = 4.6f;
let _e640 = fzNet_f((&param_231), (&param_232), (&param_233));
param_234 = 1f;
param_235 = 0.55f;
param_236 = _e577;
let _e643 = fzS_f((&param_234), (&param_235), (&param_236));
let _e644 = (((_e635 * 0.8f) + (_e640 * 0.5f)) * _e643);
let _e647 = given.uHits;
let _e649 = ((_e545 - 0.75f) + (0.6f * _e647));
let _e652 = given.uCue;
let _e654 = ((_e545 - 0.6f) + (0.5f * _e652));
let _e667 = (((1.2f * exp(((-(_e649) * _e649) * 40f))) * _e647) + ((0.8f * exp(((-(_e654) * _e654) * 30f))) * _e652));
let _e669 = fzTint;
let _e675 = fzLight;
let _e687 = ((vec3(mix((0.66f - (0.45f * _e588)), (0.1f + (0.2f * (1f - _e577))), _e587)) + (((_e669 * _e587) * ((_e620 * 1.1f) + (_e644 * 1.5f))) * ((_e675 * (0.85f + (0.15f * sin((_e579 * 0.37f))))) + (2.5f * _e667)))) + vec3((_e667 * 0.8f)));
let _e688 = fzTall;
let _e696 = fzPulp;
let _e699 = fzPulp;
let _e700 = fzPulp;
let _e703 = given.uPhrase;
param_237 = 1.15f;
param_238 = 0.75f;
param_239 = (length(vec2<f32>(((_e545 - (0.43f * _e688)) * 7.4074073f), ((_e576 + 0.12f) * 1.6129032f))) + (0.25f * (_e644 - 0.3f)));
let _e711 = fzS_f((&param_237), (&param_238), (&param_239));
let _e716 = fzTall;
param_240 = vec2<f32>(clamp((_e545 / _e716), 0f, 1f), clamp((0.5f + (0.45f * _e576)), 0f, 1f));
let _e723 = piece_f((&param_240));
let _e724 = _e723.xyz;
let _e733 = given.uEnergy;
let _e738 = fzTall;
let _e742 = fzTall;
param_241 = _e742;
let _e743 = fzWide_f((&param_241));
let _e745 = abs((length((_e535 - (_e542 * _e738))) - _e743));
let _e746 = (*px);
param_242 = (0.016f + _e746);
param_243 = 0.004f;
param_244 = _e745;
let _e748 = fzS_f((&param_242), (&param_243), (&param_244));
let _e750 = (*px);
param_245 = (0.03f + _e750);
param_246 = 0.01f;
param_247 = abs((_e745 - 0.028f));
let _e754 = fzS_f((&param_245), (&param_246), (&param_247));
let _e761 = fzLamp;
let _e767 = fzHaze;
return mix(vec3<f32>(1f, 1f, 1f), (((mix(_e687, ((_e687 * (_e696 * 1.25f)) + ((_e699 * _e700) * (0.22f + (0.5f * _e703)))), vec3(((_e711 * _e587) * 0.9f))) + ((((_e724 * _e724) * ((0.5f + (1.8f * _e644)) + (0.8f * _e620))) * _e587) * (0.5f + (0.9f * _e733)))) + vec3(((0.3f * _e748) - ((0.3f * _e754) * (1f - _e587))))) + (((_e761 * _e587) * (_e620 + _e644)) * 5f)), vec3((_e565 * (1f - (0.45f * _e767)))));
}
fn hash22_f(p_4: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_248: vec2<f32>;
var param_249: vec2<f32>;
let _e493 = (*p_4);
param_248 = _e493;
let _e494 = hash21_f((&param_248));
let _e495 = (*p_4);
param_249 = ((_e495 + vec2(_e494)) + vec2<f32>(17.3f, 17.3f));
let _e499 = hash21_f((&param_249));
return vec2<f32>(_e494, _e499);
}
fn fzGarden_f(q_9: ptr<function, vec2<f32>>, all_: ptr<function, bool>) -> vec3<f32> {
var param_250: vec2<f32>;
var param_251: f32;
var param_252: f32;
var param_253: f32;
var param_254: f32;
var h_2: vec2<f32>;
var param_255: vec2<f32>;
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
var param_268: f32;
var param_269: f32;
var param_270: f32;
var param_271: f32;
var param_272: f32;
var param_273: f32;
var phi_6799_: f32;
var phi_6795_: f32;
var phi_6793_: i32;
var phi_6798_: f32;
var phi_6794_: f32;
var phi_6800_: vec3<f32>;
var local_5: f32;
var local_6: f32;
var local_7: f32;
var local_8: f32;
let _e517 = (*q_9);
param_250 = ((_e517 * vec2<f32>(3.2f, 4f)) + vec2<f32>(4f, 4f));
let _e520 = noise_f((&param_250));
let _e522 = (*q_9)[1u];
param_251 = 0.17f;
param_252 = 0.36f;
param_253 = (_e522 + (0.12f * (_e520 - 0.5f)));
let _e526 = fzS_f((&param_251), (&param_252), (&param_253));
let _e527 = fzLeaf;
let _e529 = fzLeaf;
let _e536 = (*all_);
phi_6798_ = 0f;
phi_6794_ = 0f;
if _e536 {
phi_6799_ = 0f;
phi_6795_ = 0f;
phi_6793_ = 0i;
loop {
let _e538 = phi_6799_;
let _e540 = phi_6795_;
let _e542 = phi_6793_;
local_7 = _e538;
local_8 = _e540;
if (_e542 < 2i) {
let _e544 = f32(_e542);
param_254 = (0.5f + (0.9f * _e544));
let _e547 = rot_f((&param_254));
let _e548 = (*q_9);
let _e550 = given.uTime;
let _e564 = (((_e547 * (_e548 + vec2<f32>((0.004f * sin(((_e550 * 0.11f) + _e544))), 0f))) / vec2((0.15f - (0.05f * _e544)))) + vec2((_e544 * 3.7f)));
param_255 = ((floor(_e564) + vec2<f32>(3f, 3f)) + vec2((9f * _e544)));
let _e570 = hash22_f((&param_255));
h_2 = _e570;
let _e572 = h_2[0u];
let _e573 = (0.15f * _e572);
param_256 = (_e573 + 0.17f);
param_257 = (_e573 + 0.09f);
param_258 = length(((fract(_e564) - vec2<f32>(0.5f, 0.5f)) - ((_e570 - vec2<f32>(0.5f, 0.5f)) * (0.9f - (2f * (0.15f + _e573))))));
let _e585 = fzS_f((&param_256), (&param_257), (&param_258));
param_259 = 0.35f;
param_260 = 0.9f;
let _e587 = h_2[1u];
param_261 = _e587;
let _e588 = fzS_f((&param_259), (&param_260), (&param_261));
let _e589 = (_e585 * _e588);
let _e590 = h_2[0u];
let _e595 = h_2[1u];
local_5 = (_e538 + (_e589 * step(0.72f, _e595)));
local_6 = (_e540 + (_e589 * (0.3f + (0.7f * _e590))));
continue;
} else {
break;
}
continuing {
let _e690 = local_5;
phi_6799_ = _e690;
let _e693 = local_6;
phi_6795_ = _e693;
phi_6793_ = (_e542 + 1i);
}
}
let _e697 = local_7;
phi_6798_ = _e697;
let _e700 = local_8;
phi_6794_ = _e700;
}
let _e601 = phi_6798_;
let _e603 = phi_6794_;
param_262 = 0.35f;
param_263 = 0.65f;
param_264 = (_e520 + 0.08f);
let _e605 = fzS_f((&param_262), (&param_263), (&param_264));
let _e607 = fzLeaf;
let _e613 = given.uLevel;
param_265 = 0.19f;
param_266 = 0.24f;
let _e618 = (*q_9)[1u];
param_267 = _e618;
let _e619 = fzS_f((&param_265), (&param_266), (&param_267));
let _e622 = (*q_9)[1u];
param_268 = 0.35f;
param_269 = 0.365f;
let _e627 = (*q_9)[1u];
param_270 = _e627;
let _e628 = fzS_f((&param_268), (&param_269), (&param_270));
let _e633 = given.uOwn[5i];
let _e638 = fzHaze;
param_271 = 0.1f;
param_272 = 0.35f;
let _e640 = (*q_9)[1u];
param_273 = _e640;
let _e641 = fzS_f((&param_271), (&param_272), (&param_273));
let _e645 = fzWarm;
let _e646 = (mix(mix((mix(mix(_e527, vec3<f32>(0.6f, 0.68f, 0.1f), vec3<f32>(0.45f, 0.45f, 0.45f)), (_e529 * (0.1f + ((1.1f * _e520) * _e520))), vec3(_e526)) + (((((_e607 * vec3<f32>(2.4f, 1.9f, 1.2f)) + vec3<f32>(0.16f, 0.15f, 0.04f)) * (_e603 * _e605)) * _e526) * (0.6f + (0.35f * _e613)))), mix(mix(vec3<f32>(0.66f, 0.5f, 0.26f), vec3<f32>(0.03f, 0.3f, 0.38f), vec3(_e619)), (vec3<f32>(0.55f, 0.74f, 0.86f) - vec3((0.6f * (_e622 - 0.36f)))), vec3(_e628)), vec3(max(-(_e633), 0f))), vec3<f32>(0.6f, 0.64f, 0.64f), vec3(((0.65f * _e638) * _e641))) * _e645);
let _e648 = fzNight;
let _e651 = fzLamp;
let _e655 = (mix(_e646, (_e646 * vec3<f32>(0.035f, 0.06f, 0.14f)), vec3(_e648)) + (((_e651 * _e601) * _e526) * 0.7f));
let _e658 = given.uOwn[6i];
phi_6800_ = _e655;
if (_e658 < 0f) {
let _e660 = (*q_9);
let _e661 = fzGx;
let _e663 = (_e660 - vec2<f32>(_e661, 0.05f));
let _e664 = fzKey;
let _e665 = fzTint;
let _e667 = dot(_e663, _e663);
let _e677 = fzLight;
phi_6800_ = mix(_e655, (vec3<f32>(0.006f, 0.006f, 0.008f) + (((_e664 * _e665) * ((0.6f * exp((_e667 * -11f))) + (0.025f * exp((_e667 * -1.5f))))) * (0.5f + (0.7f * _e677)))), vec3(max(-(_e658), 0f)));
}
let _e687 = phi_6800_;
return _e687;
}
fn fzBack_f(q_10: ptr<function, vec2<f32>>, all_1: ptr<function, bool>) -> vec3<f32> {
var param_274: f32;
var param_275: f32;
var param_276: f32;
var param_277: vec2<f32>;
var param_278: bool;
var b_2: vec2<f32>;
var param_279: f32;
var param_280: f32;
var param_281: f32;
var param_282: f32;
var param_283: f32;
var param_284: f32;
var param_285: f32;
var s1_: vec2<f32>;
var s2_1: vec2<f32>;
var param_286: f32;
var param_287: f32;
var param_288: f32;
var param_289: f32;
var param_290: f32;
var param_291: f32;
var h_3: vec2<f32>;
var param_292: f32;
var param_293: f32;
var param_294: f32;
var param_295: f32;
var param_296: f32;
var param_297: f32;
var param_298: f32;
var param_299: f32;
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
var phi_6803_: vec3<f32>;
var phi_6804_: f32;
var phi_6801_: vec3<f32>;
var phi_6807_: vec3<f32>;
var phi_6806_: vec3<f32>;
var phi_1541_: bool;
var phi_6808_: f32;
let _e536 = (*q_10)[1u];
let _e539 = max(((1f - _e536) * 0.76335883f), 0.2f);
let _e541 = (*q_10)[0u];
fzW = vec2<f32>((_e541 / _e539), (3f * ((1f / _e539) - 1f)));
let _e547 = fzW;
param_274 = 0.05f;
param_275 = -0.05f;
param_276 = (length((_e547 - vec2<f32>(0.25f, 0f))) - 2.05f);
let _e551 = fzS_f((&param_274), (&param_275), (&param_276));
fzTab = _e551;
let _e552 = fzTab;
phi_6803_ = vec3<f32>(0f, 0f, 0f);
if (_e552 < 1f) {
let _e554 = (*q_10);
param_277 = _e554;
let _e555 = (*all_1);
param_278 = _e555;
let _e556 = fzGarden_f((&param_277), (&param_278));
phi_6803_ = _e556;
}
let _e558 = phi_6803_;
let _e559 = fzTab;
phi_6806_ = _e558;
if (_e559 > 0f) {
let _e561 = fzPx;
let _e567 = fzW[1u];
let _e570 = (((_e561 * 3f) / ((_e539 * _e539) * 1.3f)) + (0.016f * abs(_e567)));
param_279 = 0.42f;
let _e571 = rot_f((&param_279));
let _e572 = fzW;
let _e573 = (_e571 * _e572);
b_2 = _e573;
let _e576 = b_2[1u];
param_280 = (0.006f + _e570);
param_281 = 0.003f;
param_282 = (abs((fract(((_e576 * 2.173913f) + 0.3f)) - 0.5f)) * 0.46f);
let _e583 = fzS_f((&param_280), (&param_281), (&param_282));
param_283 = 0.05f;
param_284 = 0.006f;
param_285 = _e570;
let _e585 = fzS_f((&param_283), (&param_284), (&param_285));
let _e586 = ((_e583 * 0.35f) * _e585);
let _e589 = given.uOwn[6i];
phi_6804_ = _e586;
phi_6801_ = vec3<f32>(0.94f, 0.93f, 0.9f);
if (_e589 > 0f) {
let _e595 = abs((fract(((_e573 * vec2<f32>(2.5f, 2.5f)) + vec2<f32>(0.13f, 0.13f))) - vec2<f32>(0.5f, 0.5f)));
let _e598 = (vec2((0.012f + _e570)) * 2.5f);
s1_ = smoothstep((vec2<f32>(0.25f, 0.25f) - _e598), (vec2<f32>(0.25f, 0.25f) + _e598), _e595);
s2_1 = (vec2<f32>(1f, 1f) - smoothstep(vec2<f32>(0.02f, 0.02f), (vec2<f32>(0.03f, 0.03f) + _e598), _e595));
let _e607 = given.uKind[1i];
let _e609 = mix(vec3<f32>(1f, 1f, 1f), (_e607 * 0.9f), vec3<f32>(0.62f, 0.62f, 0.62f));
let _e612 = given.uKind[3i];
let _e616 = b_2[0u];
let _e620 = b_2[1u];
param_286 = 0.004f;
param_287 = 0.001f;
param_288 = _e570;
let _e624 = fzS_f((&param_286), (&param_287), (&param_288));
let _e628 = s1_[0u];
let _e633 = s1_[1u];
let _e638 = s2_1[0u];
let _e640 = s2_1[1u];
let _e647 = max(_e589, 0f);
phi_6804_ = (_e586 * (1f - _e647));
phi_6801_ = mix(vec3<f32>(0.94f, 0.93f, 0.9f), ((((vec3<f32>(0.94f, 0.93f, 0.9f) * mix(vec3<f32>(1f, 1f, 1f), _e609, vec3(_e628))) * mix(vec3<f32>(1f, 1f, 1f), _e609, vec3(_e633))) * mix(vec3<f32>(1f, 1f, 1f), mix(vec3<f32>(1f, 1f, 1f), (_e612 * 0.9f), vec3<f32>(0.6f, 0.6f, 0.6f)), vec3((max(_e638, _e640) * 0.6f)))) * (0.96f + (((0.06f * sin((_e616 * 700f))) * sin((_e620 * 700f))) * _e624))), vec3(_e647));
}
let _e653 = phi_6804_;
let _e655 = phi_6801_;
let _e657 = max(-(_e589), 0f);
let _e661 = fzAll;
let _e665 = fzTab;
let _e667 = mix(_e558, (((_e655 * (1f - (0.965f * _e657))) * _e661) * (1f - _e653)), vec3(_e665));
phi_6807_ = _e667;
if (_e589 < 0f) {
let _e669 = (*q_10)[0u];
let _e670 = fzGx;
let _e672 = fzBroad;
let _e674 = ((_e669 - _e670) / (0.24f * _e672));
let _e675 = (*q_10)[1u];
let _e676 = (-0.31f - _e675);
let _e677 = fzTab;
let _e679 = fzKey;
let _e681 = fzTint;
let _e684 = (-(_e674) * _e674);
param_289 = -0.1f;
param_290 = 0.02f;
param_291 = _e676;
let _e692 = fzS_f((&param_289), (&param_290), (&param_291));
let _e699 = fzLight;
phi_6807_ = (_e667 + ((((_e679 * (_e657 * _e677)) * _e681) * ((((0.3f * exp((_e684 * 1.4f))) * exp((-4f * max(_e676, 0f)))) * _e692) + (0.03f * exp((_e684 * 0.2f))))) * (0.5f + (0.7f * _e699))));
}
let _e705 = phi_6807_;
phi_6806_ = _e705;
}
let _e707 = phi_6806_;
let _e708 = (*q_10);
let _e711 = given.uOwn[7i];
let _e715 = given.uOwn[6i];
let _e725 = (_e708 - vec2<f32>((-0.47f - (2f * max(max(_e711, 0f), max(max(-(_e715), 0f), max(-(_e711), 0f))))), 0.085f));
h_3 = _e725;
let _e726 = (*all_1);
let _e727 = !(_e726);
phi_1541_ = _e727;
if !(_e727) {
phi_1541_ = (dot(_e725, _e725) > 0.16f);
}
let _e732 = phi_1541_;
if _e732 {
return _e707;
}
let _e736 = fzHaze;
let _e737 = (0.3f * _e736);
let _e739 = fzFill;
let _e740 = fzAll;
param_292 = (_e737 + 1.08f);
param_293 = (0.92f - _e737);
param_294 = length(((_e725 + vec2<f32>(0.1f, 0.035f)) * vec2<f32>(3.7037036f, 16.129032f)));
let _e744 = fzS_f((&param_292), (&param_293), (&param_294));
let _e746 = fzTab;
let _e752 = length((_e725 * vec2<f32>(4.255319f, 13.888889f)));
let _e754 = h_3[1u];
let _e755 = (_e754 - 0.012f);
let _e757 = h_3[0u];
let _e758 = (_e757 * 8.474576f);
if (_e755 > 0f) {
phi_6808_ = pow((pow(abs(_e758), 3f) + pow((_e755 * 8.474576f), 3f)), 0.3333f);
} else {
phi_6808_ = length(vec2<f32>(_e758, (_e755 * 27.777779f)));
}
let _e770 = phi_6808_;
let _e775 = (vec3<f32>(0.9f, 0.6f, 0.22f) * (1f + (0.06f * sin((_e752 * 60f)))));
param_295 = 1.1f;
param_296 = 0.8f;
param_297 = length(((_e725 + vec2<f32>(0.085f, -0.012f)) * vec2<f32>(7.4074073f, 29.411762f)));
let _e779 = fzS_f((&param_295), (&param_296), (&param_297));
let _e780 = fzFill;
let _e781 = fzSun;
let _e784 = h_3[0u];
param_298 = 1.06f;
param_299 = 0.95f;
param_300 = _e752;
let _e789 = fzS_f((&param_298), (&param_299), (&param_300));
let _e792 = fzFill;
let _e793 = fzSun;
param_301 = -0.75f;
param_302 = 0.5f;
param_303 = ((_e758 + (13.5f * _e755)) - 0.2f);
let _e797 = fzS_f((&param_301), (&param_302), (&param_303));
let _e807 = fzFill;
let _e808 = fzSun;
param_304 = -1f;
param_305 = 0.8f;
param_306 = _e758;
let _e809 = fzS_f((&param_304), (&param_305), (&param_306));
param_307 = 0.05f;
param_308 = 0.04f;
param_309 = (_e755 + (0.036f * sqrt(max((1f - (_e758 * _e758)), 0f))));
let _e813 = fzS_f((&param_307), (&param_308), (&param_309));
param_310 = 1.06f;
param_311 = 0.94f;
param_312 = _e770;
let _e816 = fzS_f((&param_310), (&param_311), (&param_312));
return mix(mix((_e707 * mix(vec3<f32>(1f, 1f, 1f), (_e739 / _e740), vec3(((0.85f * _e744) * _e746)))), (_e775 * (_e780 + ((_e781 * (1f - _e779)) * (0.8f + _e784)))), vec3(_e789)), mix((_e775 * (_e792 + (_e793 * _e797))), (vec3<f32>(0.05f, 0.09f, 0.2f) * (_e807 + (_e808 * _e809))), vec3(_e813)), vec3(_e816));
}
fn fzDrink_f(k_4: ptr<function, f32>) {
var d_1: vec3<f32>;
var param_313: f32;
let _e495 = given.uOwn[1i];
let _e499 = (*k_4);
let _e501 = step(0.5f, abs(_e499));
let _e502 = (*k_4);
let _e503 = (_e502 + 10f);
let _e511 = given.uKind[i32((_e503 - (floor((_e503 / 5f)) * 5f)))];
d_1 = _e511;
let _e513 = d_1[0u];
let _e515 = d_1[1u];
let _e517 = d_1[2u];
let _e522 = (_e511 / vec3(max(max(_e513, max(_e515, _e517)), 0.2f)));
let _e524 = (_e522 * (_e522 * _e522));
d_1 = _e524;
let _e525 = vec3(max(-(_e495), 0f));
let _e527 = vec3(max(_e495, 0f));
fzTint = mix(mix(mix(vec3<f32>(0.86f, 0.965f, 0.95f), vec3<f32>(0.93f, 0.3f, 0.34f), _e525), vec3<f32>(0.95f, 0.58f, 0.17f), _e527), (vec3<f32>(0.08f, 0.08f, 0.08f) + (_e524 * 0.9f)), vec3((0.85f * _e501)));
fzPulp = mix(mix(mix(vec3<f32>(1f, 0.8f, 0.14f), vec3<f32>(0.95f, 0.16f, 0.08f), _e525), vec3<f32>(0.5f, 0.78f, 0.14f), _e527), (vec3<f32>(0.1f, 0.1f, 0.1f) + (_e524 * 0.85f)), vec3((0.8f * _e501)));
let _e541 = fzPulp;
let _e544 = fzPulp;
fzRind = mix(mix((_e541 * vec3<f32>(0.95f, 0.82f, 0.25f)), vec3<f32>(0.12f, 0.4f, 0.05f), _e527), (_e544 * 0.75f), vec3(_e501));
let _e548 = fzTall;
let _e550 = (*k_4);
param_313 = (_e550 + 7.3f);
let _e552 = hash11_f((&param_313));
fzFull = (_e548 * (0.79f - ((0.16f * _e501) * _e552)));
return;
}
fn fzNoon_f(p_5: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_314: f32;
var g: vec2<f32>;
var param_315: f32;
var param_316: vec2<f32>;
var param_317: bool;
var param_318: vec2<f32>;
var param_319: f32;
var param_320: f32;
var param_321: vec2<f32>;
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
var param_342: vec2<f32>;
var param_343: bool;
var param_344: f32;
var param_345: f32;
var param_346: f32;
var param_347: f32;
var param_348: f32;
var param_349: f32;
var param_350: vec2<f32>;
var param_351: vec2<f32>;
var param_352: bool;
var param_353: f32;
var param_354: f32;
var param_355: f32;
var param_356: f32;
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
var lq_1: vec2<f32>;
var param_369: f32;
var le_1: vec4<f32>;
var param_370: vec2<f32>;
var param_371: f32;
var param_372: vec2<f32>;
var param_373: f32;
var param_374: f32;
var param_375: f32;
var param_376: f32;
var param_377: f32;
var param_378: f32;
var be_1: vec4<f32>;
var param_379: vec2<f32>;
var param_380: f32;
var param_381: f32;
var param_382: f32;
var param_383: f32;
var param_384: f32;
var at: vec3<f32>;
var ro: vec3<f32>;
var rd: vec3<f32>;
var param_385: f32;
var param_386: f32;
var param_387: f32;
var param_388: f32;
var t1_: vec3<f32>;
var t2_: vec3<f32>;
var nw: vec3<f32>;
var param_389: f32;
var param_390: f32;
var param_391: vec3<f32>;
var param_392: f32;
var param_393: f32;
var param_394: f32;
var param_395: vec2<f32>;
var param_396: bool;
var param_397: f32;
var param_398: vec3<f32>;
var param_399: f32;
var param_400: f32;
var param_401: f32;
var param_402: f32;
var param_403: f32;
var param_404: f32;
var param_405: f32;
var param_406: f32;
var param_407: f32;
var param_408: f32;
var param_409: f32;
var param_410: f32;
var param_411: f32;
var param_412: f32;
var param_413: f32;
var param_414: f32;
var param_415: f32;
var param_416: f32;
var param_417: vec3<f32>;
var param_418: vec2<f32>;
var param_419: f32;
var param_420: f32;
var param_421: vec2<f32>;
var param_422: vec3<f32>;
var param_423: vec3<f32>;
var param_424: vec2<f32>;
var param_425: vec2<f32>;
var param_426: vec2<f32>;
var param_427: f32;
var param_428: vec2<f32>;
var param_429: f32;
var param_430: f32;
var param_431: f32;
var param_432: f32;
var param_433: f32;
var param_434: f32;
var param_435: f32;
var param_436: f32;
var param_437: f32;
var param_438: f32;
var param_439: f32;
var param_440: f32;
var param_441: f32;
var param_442: f32;
var param_443: f32;
var param_444: f32;
var param_445: f32;
var param_446: f32;
var param_447: f32;
var param_448: f32;
var param_449: f32;
var param_450: vec2<f32>;
var param_451: f32;
var param_452: f32;
var param_453: f32;
var param_454: f32;
var param_455: f32;
var param_456: f32;
var param_457: f32;
var param_458: f32;
var param_459: f32;
var param_460: f32;
var param_461: f32;
var param_462: vec3<f32>;
var param_463: vec2<f32>;
var param_464: f32;
var param_465: f32;
var param_466: vec2<f32>;
var param_467: vec3<f32>;
var phi_6816_: vec3<f32>;
var phi_6815_: f32;
var phi_6814_: f32;
var phi_6865_: vec3<f32>;
var phi_6864_: f32;
var phi_6825_: f32;
var phi_6818_: vec3<f32>;
var phi_6819_: vec3<f32>;
var phi_6826_: vec3<f32>;
var phi_6827_: vec3<f32>;
var phi_6835_: vec3<f32>;
var phi_6829_: i32;
var phi_6861_: f32;
var phi_6834_: vec3<f32>;
var phi_6833_: vec3<f32>;
var phi_6830_: i32;
var phi_3635_: bool;
var phi_6858_: vec3<f32>;
var phi_6866_: vec3<f32>;
var phi_6832_: vec3<f32>;
var phi_6831_: i32;
var phi_4004_: bool;
var phi_6850_: f32;
var phi_6867_: vec3<f32>;
var local_9: vec3<f32>;
var phi_6836_: vec3<f32>;
var phi_6847_: vec3<f32>;
var phi_4293_: bool;
var phi_6848_: vec3<f32>;
var phi_6844_: i32;
var phi_6845_: vec3<f32>;
var local_10: f32;
var local_11: vec3<f32>;
var local_12: vec3<f32>;
var local_13: vec3<f32>;
var local_14: vec3<f32>;
var local_15: vec3<f32>;
var local_16: vec3<f32>;
var local_17: vec3<f32>;
let _e657 = given.uTime;
let _e660 = given.uOwn[4i];
let _e665 = given.uSpace;
let _e668 = ((0.93f * (1f + (0.43f * _e660))) * (0.985f + (0.03f * _e665)));
let _e669 = fzRoom;
fzGx = mix(0.03f, 0.46f, _e669);
let _e671 = fzGx;
let _e677 = vec2<f32>((_e671 - 0.1f), (0.06f - (0.12f * max(-(_e660), 0f))));
let _e678 = (*p_5);
(*p_5) = (_e677 + ((_e678 - _e677) * _e668));
let _e684 = given.uRes[1u];
fzPx = (_e668 / _e684);
let _e686 = fzGx;
let _e689 = given.uOwn[7i];
if (_e689 > 0f) {
let _e692 = (*p_5)[0u];
let _e696 = given.uOwn[2i];
let _e706 = mix(2.6f, (0.62f * ((1f - (0.28f * max(_e696, 0f))) + (0.25f * max(-(_e696), 0f)))), max(_e689, 0f));
let _e710 = clamp(floor((((_e692 - _e686) / _e706) + 0.5f)), -5f, 3f);
param_314 = _e710;
fzDrink_f((&param_314));
fzGx = (_e686 + (_e710 * _e706));
}
let _e713 = (*p_5);
let _e714 = fzGx;
let _e716 = (_e713 - vec2<f32>(_e714, -0.31f));
g = _e716;
let _e718 = g[1u];
param_315 = _e718;
let _e719 = fzWide_f((&param_315));
let _e721 = g[0u];
let _e722 = (_e721 / _e719);
let _e723 = fzPx;
let _e724 = (_e723 * 1.4f);
let _e725 = (*p_5);
param_316 = _e725;
param_317 = true;
let _e726 = fzBack_f((&param_316), (&param_317));
let _e727 = fzTab;
phi_6826_ = _e726;
if (_e727 > 0f) {
let _e729 = fzPx;
let _e732 = (*p_5)[1u];
let _e734 = ((_e729 * 2.6f) / (1f - _e732));
let _e735 = fzW;
let _e736 = fzGx;
let _e739 = length((_e735 - vec2<f32>(_e736, 0f)));
if (_e689 <= 0f) {
let _e741 = fzW;
param_318 = _e741;
param_319 = _e734;
let _e742 = fzShade_f((&param_318), (&param_319));
phi_6825_ = _e739;
phi_6818_ = _e742;
} else {
let _e743 = fzGx;
let _e745 = fzW[0u];
let _e749 = given.uOwn[2i];
let _e759 = mix(2.6f, (0.62f * ((1f - (0.28f * max(_e749, 0f))) + (0.25f * max(-(_e749), 0f)))), max(_e689, 0f));
phi_6816_ = vec3<f32>(1f, 1f, 1f);
phi_6815_ = _e739;
phi_6814_ = 0f;
loop {
let _e764 = phi_6816_;
let _e766 = phi_6815_;
let _e768 = phi_6814_;
local_10 = _e766;
local_11 = _e764;
if (_e768 < 3f) {
let _e770 = (floor((((_e745 - _e686) / _e759) + 0.5f)) + _e768);
if ((_e770 < -5.5f) || (_e770 > 3.5f)) {
phi_6865_ = _e764;
phi_6864_ = _e766;
continue;
}
param_320 = _e770;
fzDrink_f((&param_320));
fzGx = (_e686 + (_e770 * _e759));
let _e776 = fzW;
let _e777 = fzGx;
let _e782 = fzW;
param_321 = _e782;
param_322 = _e734;
let _e783 = fzShade_f((&param_321), (&param_322));
phi_6865_ = (_e764 * _e783);
phi_6864_ = min(_e766, length((_e776 - vec2<f32>(_e777, 0f))));
continue;
} else {
break;
}
continuing {
let _e786 = phi_6865_;
let _e788 = phi_6864_;
phi_6816_ = _e786;
phi_6815_ = _e788;
phi_6814_ = (_e768 + 1f);
}
}
fzGx = _e743;
let _e791 = (*p_5)[0u];
param_323 = clamp(floor((((_e791 - _e686) / _e759) + 0.5f)), -5f, 3f);
fzDrink_f((&param_323));
let _e1705 = local_10;
phi_6825_ = _e1705;
let _e1708 = local_11;
phi_6818_ = _e1708;
}
let _e798 = phi_6825_;
let _e800 = phi_6818_;
let _e803 = given.uOwn[6i];
phi_6819_ = _e800;
if (_e803 < 0f) {
phi_6819_ = mix(_e800, (vec3<f32>(1f, 1f, 1f) + (max((_e800 - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f)) * 4f)), vec3(max(-(_e803), 0f)));
}
let _e814 = phi_6819_;
let _e815 = fzFill;
let _e816 = fzSun;
let _e819 = fzAll;
let _e821 = fzTab;
let _e825 = fzBroad;
param_324 = 1.12f;
param_325 = 0.95f;
param_326 = (_e798 / (0.215f * _e825));
let _e828 = fzS_f((&param_324), (&param_325), (&param_326));
phi_6826_ = ((_e726 * mix(vec3<f32>(1f, 1f, 1f), ((_e815 + (_e816 * _e814)) / _e819), vec3(_e821))) * (1f - (0.55f * _e828)));
}
let _e833 = phi_6826_;
let _e835 = (*p_5)[1u];
let _e836 = (1f - _e835);
let _e837 = (_e836 * 0.33333334f);
let _e843 = ((sqrt(max((1f - (_e722 * _e722)), 0f)) * _e719) * _e837);
let _e844 = g[1u];
let _e845 = (_e844 + _e843);
let _e846 = g[1u];
let _e847 = (_e846 - _e843);
let _e848 = (_e723 * -1.4f);
let _e849 = abs(_e722);
param_327 = _e848;
param_328 = _e724;
param_329 = ((1f - _e849) * _e719);
let _e852 = fzS_f((&param_327), (&param_328), (&param_329));
param_330 = _e848;
param_331 = _e724;
param_332 = _e845;
let _e853 = fzS_f((&param_330), (&param_331), (&param_332));
let _e855 = fzTall;
param_333 = _e724;
param_334 = _e848;
param_335 = (_e847 - _e855);
let _e857 = fzS_f((&param_333), (&param_334), (&param_335));
let _e858 = ((_e852 * _e853) * _e857);
phi_6847_ = _e833;
if (_e858 > 0f) {
let _e860 = clamp(_e722, -0.999f, 0.999f);
let _e863 = sqrt((1f - (_e860 * _e860)));
let _e864 = fzFull;
let _e865 = g[0u];
let _e872 = given.uLow;
let _e876 = fzBob;
let _e880 = (_e864 + (((0.007f * sin(((_e865 * 23f) + (_e657 * 0.7f)))) * (0.25f + (0.5f * _e872))) * (1f + (2f * _e876))));
let _e881 = (_e845 - _e880);
param_336 = _e724;
param_337 = _e848;
param_338 = _e881;
let _e882 = fzS_f((&param_336), (&param_337), (&param_338));
let _e883 = abs(_e860);
param_339 = 0.88f;
param_340 = 1f;
param_341 = _e883;
let _e884 = fzS_f((&param_339), (&param_340), (&param_341));
let _e887 = (_e833 * (1f - (0.5f * _e884)));
if (_e845 < (_e880 + _e724)) {
let _e896 = (*p_5)[0u];
let _e901 = (*p_5)[1u];
let _e903 = g[1u];
param_342 = vec2<f32>((_e896 - (0.8f * tan(clamp((2f * (asin(_e860) - asin((_e860 * 0.74626863f)))), -1.25f, 1.25f)))), ((_e901 + 0.1f) + (0.1f * _e903)));
param_343 = false;
let _e907 = fzBack_f((&param_342), (&param_343));
let _e908 = fzTint;
let _e917 = fzAll;
let _e918 = fzTint;
let _e920 = fzLight;
param_344 = 0f;
param_345 = 0.6f;
let _e922 = g[1u];
param_346 = _e922;
let _e923 = fzS_f((&param_344), (&param_345), (&param_346));
let _e929 = fzLeaf;
let _e931 = fzAll;
param_347 = 0.86f;
param_348 = 1f;
param_349 = _e883;
let _e933 = fzS_f((&param_347), (&param_348), (&param_349));
phi_6827_ = mix(_e887, mix((((_e907 * pow(_e908, vec3((0.4f + (1.5f * _e863))))) * mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(0.74f, 0.9f, 0.93f), vec3(_e863))) + (((_e917 * _e918) * (0.05f + ((0.1f * _e920) * _e923))) * _e863)), ((_e929 * 0.1f) * _e931), vec3((0.9f * _e933))), vec3(_e882));
} else {
let _e939 = g[0u];
let _e943 = g[1u];
param_350 = vec2<f32>(((_e939 * 16f) + (_e657 * 0.3f)), (((_e943 - _e880) * 55f) - (_e657 * 0.2f)));
let _e949 = noise_f((&param_350));
let _e950 = (*p_5);
param_351 = (_e950 - vec2<f32>(0f, 0.1f));
param_352 = false;
let _e952 = fzBack_f((&param_351), (&param_352));
let _e953 = fzAll;
let _e959 = fzTint;
let _e961 = fzAll;
let _e964 = given.uLevel;
param_353 = 0.55f;
param_354 = 0.9f;
param_355 = (_e949 + (0.2f * _e964));
let _e967 = fzS_f((&param_353), (&param_354), (&param_355));
param_356 = _e724;
param_357 = _e848;
param_358 = (_e847 - _e880);
let _e971 = fzS_f((&param_356), (&param_357), (&param_358));
phi_6827_ = mix(_e887, ((mix(_e952, (_e953 * vec3<f32>(0.8f, 0.92f, 1f)), vec3((0.35f + (0.3f * _e949)))) * _e959) + ((_e961 * 0.5f) * _e967)), vec3(_e971));
}
let _e975 = phi_6827_;
let _e977 = (_e723 * 21.538462f);
param_359 = (1f + _e977);
param_360 = (1f - _e977);
param_361 = (_e845 * 15.384616f);
let _e980 = fzS_f((&param_359), (&param_360), (&param_361));
let _e981 = fzLeaf;
let _e983 = fzFill;
let _e986 = fzAll;
param_362 = -0.3f;
param_363 = 0.8f;
param_364 = sin((((_e845 * 138.46155f) + (3f * _e863)) + (1.5f * _e722)));
let _e994 = fzS_f((&param_362), (&param_363), (&param_364));
param_365 = 0.6f;
let _e1000 = fzDye_f((&param_365));
let _e1005 = fzAll;
param_366 = 0.012f;
param_367 = 0f;
param_368 = abs((_e847 - 0.065f));
let _e1009 = fzS_f((&param_366), (&param_367), (&param_368));
let _e1014 = g[0u];
let _e1016 = (_e1014 * mix(1f, 0.78f, _e882));
let _e1017 = fzTall;
let _e1020 = fzBroad;
param_369 = (-0.35f + (0.05f * sin((_e657 * 0.13f))));
let _e1027 = rot_f((&param_369));
let _e1028 = g[1u];
let _e1030 = fzTall;
lq_1 = ((_e1027 * (vec2<f32>(_e1016, _e1028) - vec2<f32>(-0.035f, ((0.43f * _e1030) + (0.006f * sin((_e657 * 0.23f))))))) / vec2((0.129f * (min(1f, (_e1017 * 1.6666666f)) * min(1f, _e1020)))));
let _e1043 = lq_1[0u];
lq_1[0u] = (_e1043 * 1.14f);
let _e1045 = fzPx;
let _e1047 = lq_1;
param_370 = _e1047;
param_371 = (_e1045 * 9f);
let _e1048 = fzSlice_f((&param_370), (&param_371));
le_1 = _e1048;
let _e1049 = fzAll;
let _e1050 = lq_1[0u];
let _e1054 = fzLamp;
let _e1058 = given.uPhrase;
let _e1060 = (1f + (0.3f * _e1058));
let _e1063 = (_e1048.xyz * (((_e1049 * (0.85f + (0.2f * _e1050))) + (_e1054 * 0.2f)) * _e1060));
le_1[0u] = _e1063.x;
le_1[1u] = _e1063.y;
le_1[2u] = _e1063.z;
let _e1070 = (_e689 < 0f);
if _e1070 {
let _e1072 = max(-(_e689), 0f);
let _e1075 = lq_1;
let _e1077 = (_e1075 / vec2(max((1f - _e1072), 0.02f)));
lq_1 = _e1077;
let _e1078 = fzPx;
param_372 = _e1077;
param_373 = (_e1078 * 9f);
let _e1080 = fzSlice_f((&param_372), (&param_373));
le_1 = _e1080;
let _e1084 = le_1[3u];
le_1[3u] = (_e1084 * (1f - step(0.97f, _e1072)));
let _e1086 = fzAll;
let _e1087 = lq_1[0u];
let _e1092 = le_1;
let _e1094 = (_e1092.xyz * ((_e1086 * (0.85f + (0.2f * _e1087))) * _e1060));
le_1[0u] = _e1094.x;
le_1[1u] = _e1094.y;
le_1[2u] = _e1094.z;
}
let _e1098 = fzRind;
let _e1099 = fzAll;
let _e1102 = lq_1;
param_374 = 1.01f;
param_375 = 0.99f;
param_376 = length((_e1102 - vec2<f32>(0.05f, -0.07f)));
let _e1105 = fzS_f((&param_374), (&param_375), (&param_376));
let _e1108 = max(-(_e689), 0f);
let _e1114 = le_1;
let _e1117 = le_1[3u];
let _e1121 = mix(mix((mix(_e975, (mix(((_e981 * 0.2f) + (_e983 * 0.25f)), (_e986 * 0.95f), vec3((_e994 * (0.7f - (0.3f * _e722))))) * _e1000), vec3((_e980 * 0.85f))) + (((_e1005 * 0.22f) * _e1009) * (1f - _e980))), ((_e1098 * _e1099) * 0.55f), vec3(((_e1105 * _e882) * (1f - step(0.97f, _e1108))))), _e1114.xyz, vec3(((_e1117 * _e882) * 0.96f)));
phi_6834_ = _e1121;
if _e1070 {
phi_6835_ = _e1121;
phi_6829_ = 0i;
loop {
let _e1123 = phi_6835_;
let _e1125 = phi_6829_;
local_13 = _e1123;
if (_e1125 < 16i) {
let _e1127 = f32(_e1125);
param_377 = (_e1127 + 2.2f);
let _e1129 = hash11_f((&param_377));
param_378 = ((_e1127 * 1.7f) + 11f);
let _e1132 = hash11_f((&param_378));
let _e1138 = fzBroad;
if (_e1125 < 7i) {
phi_6861_ = ((0.1f + (0.07f * _e1132)) + (_e1127 * 0.0071428576f));
} else {
let _e1147 = fzFull;
phi_6861_ = ((_e1147 * (0.45f + (0.5f * _e1132))) + (0.012f * sin(((_e657 * (0.3f + (0.2f * _e1129))) + _e1127))));
}
let _e1159 = phi_6861_;
let _e1161 = g[1u];
let _e1164 = max(((0.034f + (0.022f * _e1132)) * _e1108), 0.001f);
let _e1167 = fzPx;
param_379 = ((vec2<f32>(_e1016, _e1161) - vec2<f32>(((((_e1129 - 0.5f) * 1.5f) * _e1138) * 0.19f), _e1159)) / vec2(_e1164));
param_380 = ((_e1167 * 1.3f) / _e1164);
param_381 = _e1132;
let _e1170 = fzBerry_f((&param_379), (&param_380), (&param_381));
be_1 = _e1170;
let _e1176 = (_e1170.xyz * (1f + ((0.45f * _e1058) * step(0.5f, _e1129))));
be_1[0u] = _e1176.x;
be_1[1u] = _e1176.y;
be_1[2u] = _e1176.z;
let _e1183 = be_1;
let _e1186 = be_1[3u];
local_12 = mix(_e1123, _e1183.xyz, vec3(((_e1186 * _e882) * 0.94f)));
continue;
} else {
break;
}
continuing {
let _e1714 = local_12;
phi_6835_ = _e1714;
phi_6829_ = (_e1125 + 1i);
}
}
let _e1719 = local_13;
phi_6834_ = _e1719;
}
let _e1193 = phi_6834_;
phi_6833_ = _e1193;
phi_6830_ = 0i;
loop {
let _e1195 = phi_6833_;
let _e1197 = phi_6830_;
local_14 = _e1195;
local_15 = _e1195;
if (_e1197 < 3i) {
let _e1199 = f32(_e1197);
let _e1200 = fzBroad;
param_382 = -0.8f;
param_383 = 0f;
let _e1204 = fzIce;
param_384 = _e1204;
let _e1205 = fzS_f((&param_382), (&param_383), (&param_384));
let _e1206 = ((0.08f * min(1f, (_e1200 * 1.1f))) * _e1205);
let _e1208 = table_0[_e1197];
let _e1209 = fzBroad;
at = (_e1208 * vec3<f32>(_e1209, 1f, 1f));
let _e1212 = fzFull;
let _e1219 = (_e1197 == 1i);
let _e1221 = fzBob;
let _e1225 = at[1u];
at[1u] = (_e1225 + ((_e1212 + (0.006f * sin(((_e657 * 0.5f) + (_e1199 * 2f))))) - (select(0.012f, 0.09f, _e1219) * _e1221)));
let _e1227 = g[1u];
let _e1230 = at;
ro = (vec3<f32>(_e1016, (_e1227 + _e837), -1f) - _e1230);
rd = vec3<f32>(0f, (_e836 * -0.33333334f), 1f);
let _e1234 = (_e1206 < 0.004f);
phi_3635_ = _e1234;
if !(_e1234) {
let _e1236 = ro;
let _e1239 = at[2u];
phi_3635_ = (length((_e1236.xy - vec2<f32>(0f, (_e837 * (1f + _e1239))))) > (_e1206 * 1.85f));
}
let _e1248 = phi_3635_;
if _e1248 {
phi_6866_ = _e1195;
continue;
}
let _e1255 = (((_e1199 * 1.9f) + 0.5f) + (0.1f * sin(((_e657 * 0.11f) + _e1199))));
let _e1258 = (0.5f * sin((_e1199 * 2.3f)));
let _e1259 = (0.35f + _e1258);
param_385 = _e1255;
let _e1260 = rot_f((&param_385));
let _e1261 = ro;
let _e1263 = (_e1261.xz * _e1260);
ro[0u] = _e1263.x;
ro[2u] = _e1263.y;
param_386 = _e1255;
let _e1268 = rot_f((&param_386));
let _e1269 = rd;
let _e1271 = (_e1269.xz * _e1268);
rd[0u] = _e1271.x;
rd[2u] = _e1271.y;
param_387 = _e1259;
let _e1276 = rot_f((&param_387));
let _e1277 = ro;
let _e1279 = (_e1277.xy * _e1276);
ro[0u] = _e1279.x;
ro[1u] = _e1279.y;
param_388 = _e1259;
let _e1283 = rot_f((&param_388));
let _e1284 = rd;
let _e1286 = (_e1284.xy * _e1283);
rd[0u] = _e1286.x;
rd[1u] = _e1286.y;
let _e1290 = ro;
let _e1292 = (_e1290 / vec3(_e1206));
ro = _e1292;
let _e1293 = rd;
let _e1296 = (vec3<f32>(1f, 1f, 1f) / max(abs(_e1293), vec3<f32>(0.0001f, 0.0001f, 0.0001f)));
let _e1300 = ((-(_e1292) * sign(_e1293)) * _e1296);
let _e1301 = (_e1300 - _e1296);
t1_ = _e1301;
t2_ = (_e1300 + _e1296);
let _e1304 = t1_[0u];
let _e1306 = t1_[1u];
let _e1309 = t1_[2u];
let _e1310 = max(max(_e1304, _e1306), _e1309);
let _e1312 = t2_[0u];
let _e1314 = t2_[1u];
let _e1317 = t2_[2u];
let _e1318 = min(min(_e1312, _e1314), _e1317);
if (_e1310 >= _e1318) {
phi_6866_ = _e1195;
continue;
}
let _e1320 = ro;
let _e1321 = rd;
let _e1323 = (_e1320 + (_e1321 * _e1310));
let _e1325 = (_e1320 + (_e1321 * _e1318));
let _e1327 = ((_e1323 + _e1325) * 0.5f);
let _e1335 = ((-(sign(_e1321)) * step(_e1301.yzx, _e1301)) * step(_e1301.zxy, _e1301));
nw = _e1335;
param_389 = (-0.35f - _e1258);
let _e1338 = rot_f((&param_389));
let _e1339 = (_e1335.xy * _e1338);
nw[0u] = _e1339.x;
nw[1u] = _e1339.y;
let _e1344 = nw;
param_390 = -(_e1255);
let _e1347 = rot_f((&param_390));
let _e1348 = (_e1344.xz * _e1347);
nw[0u] = _e1348.x;
nw[2u] = _e1348.y;
let _e1352 = nw;
let _e1354 = clamp(dot(_e1352, vec3<f32>(0.53f, 0.79f, -0.31f)), 0f, 1f);
param_391 = _e1323;
let _e1355 = fzEdge_f((&param_391));
param_392 = 0.8f;
param_393 = 0.95f;
param_394 = _e1355;
let _e1356 = fzS_f((&param_392), (&param_393), (&param_394));
let _e1357 = dot(_e1327, _e1327);
let _e1362 = (*p_5);
let _e1363 = nw;
param_395 = ((_e1362 + (_e1363.xy * 0.22f)) + ((_e1325.xy - _e1323.xy) * 0.004f));
param_396 = false;
let _e1372 = fzBack_f((&param_395), (&param_396));
param_397 = 0.5f;
let _e1373 = fzDye_f((&param_397));
let _e1376 = fzAll;
let _e1382 = (((_e1372 * _e1373) * 0.86f) + (_e1376 * ((0.06f + ((0.35f * _e1354) * _e1354)) + (exp((_e1357 * -2.2f)) * 0.25f))));
let _e1384 = fzAll;
param_398 = _e1325;
let _e1387 = fzEdge_f((&param_398));
param_399 = 0.86f;
param_400 = 0.97f;
param_401 = _e1387;
let _e1388 = fzS_f((&param_399), (&param_400), (&param_401));
let _e1392 = fzAll;
let _e1393 = nw[1u];
let _e1394 = nw[0u];
param_402 = -0.2f;
param_403 = 0.6f;
param_404 = (_e1393 + (0.4f * _e1394));
let _e1397 = fzS_f((&param_402), (&param_403), (&param_404));
let _e1403 = mix(mix(_e1382, ((_e1382 * 0.5f) + (_e1384 * 0.08f)), vec3((_e1388 * 0.7f))), (_e1392 * (0.35f + (0.85f * _e1397))), vec3((_e1356 * 0.75f)));
phi_6858_ = _e1403;
if _e1219 {
let _e1404 = fzKey;
let _e1406 = given.uCue;
phi_6858_ = (_e1403 + ((_e1404 * _e1406) * (0.25f + (0.6f * _e1356))));
}
let _e1413 = phi_6858_;
phi_6866_ = mix(_e1195, _e1413, vec3(mix(0.82f, 0.5f, _e882)));
continue;
} else {
break;
}
continuing {
let _e1418 = phi_6866_;
phi_6833_ = _e1418;
phi_6830_ = (_e1197 + 1i);
}
}
let _e1421 = (_e880 - (_e843 * 0.6f));
let _e1422 = g[1u];
let _e1735 = local_15;
phi_6836_ = _e1735;
if (_e1422 < _e1421) {
let _e1727 = local_14;
phi_6832_ = _e1727;
phi_6831_ = 0i;
loop {
let _e1425 = phi_6832_;
let _e1427 = phi_6831_;
local_9 = _e1425;
if (_e1427 < 14i) {
let _e1429 = f32(_e1427);
param_405 = (_e1429 + 3.1f);
let _e1431 = hash11_f((&param_405));
param_406 = (_e1429 + 8.7f);
let _e1433 = hash11_f((&param_406));
let _e1436 = (0.05f + ((0.2f * _e1433) * _e1433));
let _e1437 = g[1u];
let _e1439 = (_e1421 - _e1436);
let _e1440 = ((_e1437 - _e1436) / _e1439);
let _e1441 = g[0u];
let _e1442 = (_e1429 + 0.5f);
let _e1445 = (_e1442 + (1.6f * (_e1431 - 0.5f)));
let _e1451 = g[1u];
let _e1460 = ((_e1441 - ((-0.88f + (_e1445 * 0.12571429f)) * _e719)) - ((0.006f * sin((((_e1451 * 19f) - (_e657 * 0.5f)) + (_e1429 * 1.7f)))) * _e1440));
let _e1461 = (_e1440 <= 0f);
phi_4004_ = _e1461;
if !(_e1461) {
phi_4004_ = (abs(_e1460) > 0.02f);
}
let _e1466 = phi_4004_;
if _e1466 {
phi_6867_ = _e1425;
continue;
}
let _e1469 = ((_e1427 == 4i) || (_e1427 == 9i));
param_407 = (_e1442 * 0.071428575f);
let _e1471 = band_f((&param_407));
let _e1474 = (10f + floor((_e1431 * 8f)));
let _e1475 = pow(_e1440, 0.6f);
let _e1480 = ((_e657 * _e1474) / (7.5f + (2.5f * _e1433)));
let _e1484 = (_e1480 - (floor((_e1480 / 64f)) * 64f));
let _e1485 = ((_e1475 * _e1474) - _e1484);
let _e1486 = floor(_e1485);
if _e1469 {
phi_6850_ = 1.25f;
} else {
phi_6850_ = (0.6f + (0.7f * _e1433));
}
let _e1499 = phi_6850_;
let _e1503 = fzFizz;
param_408 = _e1486;
param_409 = _e1471;
let _e1508 = fzFed_f((&param_408), (&param_409));
param_410 = 1f;
param_411 = 0.97f;
param_412 = _e1440;
let _e1510 = fzS_f((&param_410), (&param_411), (&param_412));
param_413 = 0.4f;
param_414 = 3f;
param_415 = ((_e1486 + 0.5f) + _e1484);
let _e1515 = fzS_f((&param_413), (&param_414), (&param_415));
let _e1518 = given.uOwn[2i];
let _e1522 = given.uOwn[3i];
param_416 = (_e1429 * 0.3030303f);
let _e1535 = kindColour_f((&param_416));
param_417 = _e1425;
param_418 = vec2<f32>(_e1460, (((((fract(_e1485) - 0.5f) / _e1474) * 1.667f) * pow(_e1475, 0.667f)) * _e1439));
param_419 = ((((mix(0.0029f, 0.0088f, (_e1475 * _e1475)) * _e1499) * ((0.8f + (0.5f * _e1471)) + (0.4f * _e1503))) * (max(select(0f, 1f, _e1469), _e1508) * _e1510)) * mix(1f, _e1515, min((4f * ((abs(_e1518) + abs(_e1522)) + abs(_e660))), 1f)));
param_420 = (0.7f + (0.6f * _e1471));
param_421 = vec2<f32>(0.6f, 0.8f);
param_422 = (_e1535 * _e1471);
let _e1537 = fzBubble_f((&param_417), (&param_418), (&param_419), (&param_420), (&param_421), (&param_422));
phi_6867_ = _e1537;
continue;
} else {
break;
}
continuing {
let _e1539 = phi_6867_;
phi_6832_ = _e1539;
phi_6831_ = (_e1427 + 1i);
}
}
let _e1541 = fzBroad;
let _e1544 = fzBroad;
let _e1548 = local_9;
param_423 = _e1548;
param_424 = _e716;
param_425 = vec2<f32>((0.08f * _e1541), 0.1f);
param_426 = vec2<f32>((0.06f * _e1544), 0.36f);
param_427 = 0.18f;
param_428 = vec2<f32>(0.6f, 0.8f);
let _e1549 = fzBurst_f((&param_423), (&param_424), (&param_425), (&param_426), (&param_427), (&param_428));
phi_6836_ = _e1549;
}
let _e1551 = phi_6836_;
let _e1552 = fzAll;
param_429 = 0.004f;
param_430 = 0f;
param_431 = abs(_e881);
let _e1555 = fzS_f((&param_429), (&param_430), (&param_431));
let _e1558 = fzTall;
param_432 = _e724;
param_433 = _e848;
param_434 = (_e845 - _e1558);
let _e1560 = fzS_f((&param_432), (&param_433), (&param_434));
param_435 = 0.035f;
param_436 = 0.015f;
param_437 = abs((_e722 - 0.66f));
let _e1563 = fzS_f((&param_435), (&param_436), (&param_437));
param_438 = 0.09f;
param_439 = 0.02f;
param_440 = abs((_e722 + 0.8f));
let _e1566 = fzS_f((&param_438), (&param_439), (&param_440));
param_441 = 0.02f;
param_442 = 0.15f;
param_443 = _e845;
let _e1569 = fzS_f((&param_441), (&param_442), (&param_443));
let _e1571 = fzAll;
let _e1577 = fzTall;
param_444 = 0.0075f;
param_445 = 0.004f;
param_446 = abs((_e845 - _e1577));
let _e1580 = fzS_f((&param_444), (&param_445), (&param_446));
let _e1581 = fzTall;
param_447 = 0.006f;
param_448 = 0.003f;
param_449 = abs(((_e847 - _e1581) + 0.004f));
let _e1585 = fzS_f((&param_447), (&param_448), (&param_449));
let _e1588 = fzLeaf;
let _e1590 = fzFill;
let _e1593 = fzAll;
let _e1596 = g[1u];
param_450 = vec2<f32>((_e722 * 5f), (_e1596 * 9f));
let _e1599 = noise_f((&param_450));
param_451 = 0.35f;
param_452 = 0.6f;
param_453 = _e1599;
let _e1600 = fzS_f((&param_451), (&param_452), (&param_453));
phi_6847_ = mix(_e833, mix(mix((_e1551 + ((_e1552 * 0.5f) * _e1555)), (_e1571 * 1.5f), vec3(((((_e1563 + (0.28f * _e1566)) * _e1569) * _e1560) * 0.6f))), mix(((_e1588 * 0.3f) + (_e1590 * 0.5f)), (_e1593 * 1.25f), vec3(_e1600)), vec3((max(_e1580, (0.8f * _e1585)) * 0.8f))), vec3(_e858));
}
let _e1609 = phi_6847_;
let _e1610 = (_e849 < 1.4f);
phi_4293_ = _e1610;
if _e1610 {
let _e1611 = g[1u];
let _e1612 = fzFull;
phi_4293_ = (_e1611 > (_e1612 - 0.06f));
}
let _e1616 = phi_4293_;
phi_6845_ = _e1609;
if _e1616 {
phi_6848_ = _e1609;
phi_6844_ = 0i;
loop {
let _e1618 = phi_6848_;
let _e1620 = phi_6844_;
local_17 = _e1618;
if (_e1620 < 18i) {
let _e1622 = f32(_e1620);
param_454 = (_e1622 + 0.3f);
let _e1624 = hash11_f((&param_454));
param_455 = (_e1622 + 5f);
let _e1629 = hash11_f((&param_455));
let _e1630 = ((_e657 / (2.6f + (1.8f * _e1624))) + _e1629);
let _e1631 = fract(_e1630);
let _e1632 = floor(_e1630);
let _e1638 = ((_e1632 - (floor((_e1632 / 97f)) * 97f)) + (_e1622 * 13f));
param_456 = _e1638;
let _e1639 = hash11_f((&param_456));
param_457 = (_e1638 + 31f);
let _e1641 = hash11_f((&param_457));
let _e1647 = fzBroad;
let _e1649 = fzFull;
let _e1651 = (1f - _e1631);
param_458 = (_e1638 + 77f);
let _e1661 = hash11_f((&param_458));
let _e1665 = given.uTexture;
let _e1669 = given.uKeys;
let _e1680 = fzFizz;
param_459 = 0f;
param_460 = 0.3f;
param_461 = ((((0.14f + (0.9f * _e1665)) + (0.7f * _e1669)) + (0.4f * _e1680)) - (0.02f * _e1622));
let _e1685 = fzS_f((&param_459), (&param_460), (&param_461));
let _e1691 = given.uKind[2i];
param_462 = _e1618;
param_463 = (_e716 - vec2<f32>(((((_e1639 - 0.5f) * 0.42f) * (0.8f + (0.6f * _e1631))) * _e1647), (_e1649 + (((4f * _e1631) * _e1651) * (0.07f + ((0.3f * _e1641) * _e1641))))));
param_464 = (((((0.0045f + ((0.009f * _e1641) * _e1661)) + (0.0015f * _e1665)) + (0.002f * _e1669)) * clamp(((12f * _e1631) * _e1651), 0f, 1f)) * _e1685);
param_465 = (1.3f + _e1669);
param_466 = vec2<f32>(0.6f, 0.8f);
param_467 = ((_e1691 * _e1665) * 0.8f);
let _e1694 = fzBubble_f((&param_462), (&param_463), (&param_464), (&param_465), (&param_466), (&param_467));
local_16 = _e1694;
continue;
} else {
break;
}
continuing {
let _e1740 = local_16;
phi_6848_ = _e1740;
phi_6844_ = (_e1620 + 1i);
}
}
let _e1744 = local_17;
phi_6845_ = _e1744;
}
let _e1697 = phi_6845_;
return _e1697;
}
fn fzSet_f() {
var param_468: f32;
var param_469: f32;
var param_470: f32;
let _e495 = given.uOwn[0i];
fzNight = max(-(_e495), 0f);
fzGold = max(_e495, 0f);
let _e501 = given.uOwn[3i];
fzFizz = _e501;
let _e502 = fzFizz;
fzHaze = max(-(_e502), 0f);
let _e505 = fzFizz;
fzHard = max(_e505, 0f);
let _e509 = given.uOwn[2i];
fzIce = _e509;
let _e510 = fzGold;
fzSun = mix(vec3<f32>(0.96f, 0.87f, 0.7f), vec3<f32>(1f, 0.5f, 0.18f), vec3(_e510));
let _e513 = fzGold;
fzFill = mix(vec3<f32>(0.13f, 0.205f, 0.36f), vec3<f32>(0.17f, 0.12f, 0.24f), vec3(_e513));
let _e516 = fzGold;
fzWarm = mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(1.2f, 0.69f, 0.39f), vec3(_e516));
let _e519 = fzSun;
let _e521 = fzHaze;
let _e523 = fzFill;
fzFill = (_e523 + ((_e519 * 0.3f) * _e521));
let _e525 = fzHaze;
let _e528 = fzSun;
fzSun = (_e528 * (1f - (0.55f * _e525)));
let _e532 = given.uOwn[6i];
let _e534 = max(-(_e532), 0f);
let _e537 = fzSun;
fzSun = (_e537 * (1f - (0.45f * _e534)));
let _e541 = fzFill;
fzFill = (_e541 * (1f - (0.75f * _e534)));
let _e543 = fzSun;
let _e544 = fzNight;
fzSun = mix(_e543, vec3<f32>(0.05f, 0.085f, 0.18f), vec3(_e544));
let _e547 = fzFill;
let _e548 = fzNight;
fzFill = mix(_e547, vec3<f32>(0.018f, 0.028f, 0.07f), vec3(_e548));
let _e551 = fzSun;
let _e552 = fzFill;
fzAll = (_e551 + _e552);
let _e554 = fzNight;
fzLamp = (vec3<f32>(1f, 0.6f, 0.26f) * _e554);
let _e556 = fzSun;
let _e557 = fzLamp;
fzKey = (_e556 + _e557);
let _e561 = given.uOwn[1i];
let _e565 = vec3(max(-(_e561), 0f));
let _e567 = vec3(max(_e561, 0f));
fzTint = mix(mix(vec3<f32>(0.86f, 0.965f, 0.95f), vec3<f32>(0.93f, 0.3f, 0.34f), _e565), vec3<f32>(0.95f, 0.58f, 0.17f), _e567);
fzPulp = mix(mix(vec3<f32>(1f, 0.8f, 0.14f), vec3<f32>(0.95f, 0.16f, 0.08f), _e565), vec3<f32>(0.5f, 0.78f, 0.14f), _e567);
let _e571 = fzPulp;
fzRind = mix((_e571 * vec3<f32>(0.95f, 0.82f, 0.25f)), vec3<f32>(0.12f, 0.4f, 0.05f), _e567);
let _e576 = given.uOwn[5i];
fzLeaf = mix(vec3<f32>(0.17f, 0.36f, 0.06f), vec3<f32>(0.6f, 0.15f, 0.03f), vec3(max(_e576, 0f)));
let _e580 = fzLeaf;
fzLeaf = mix(_e580, vec3<f32>(0.02f, 0.2f, 0.5f), vec3(max(-(_e576), 0f)));
let _e585 = fzLeaf;
let _e588 = given.uKind[0i];
let _e592 = given.uDrone;
fzLeaf = mix(_e585, ((_e588 * _e588) * 0.6f), vec3((0.4f * _e592)));
let _e597 = given.uPad;
let _e600 = given.uLevel;
let _e604 = given.uMic;
let _e608 = given.uEnergy;
fzLight = (0.6f + ((((0.75f * _e597) + (0.25f * _e600)) + (0.4f * _e604)) * (0.6f + _e608)));
let _e614 = given.uRes[0u];
let _e618 = given.uRes[1u];
param_468 = 0.3f;
param_469 = 0.8f;
param_470 = ((0.5f * _e614) / _e618);
let _e620 = fzS_f((&param_468), (&param_469), (&param_470));
fzRoom = _e620;
let _e622 = given.uCue;
fzBob = ((4f * _e622) * (1f - _e622));
let _e626 = fzIce;
let _e627 = max(_e626, 0f);
let _e628 = fzIce;
let _e630 = max(-(_e628), 0f);
fzTall = ((0.69f + (0.06f * _e627)) - (0.21f * _e630));
let _e635 = fzTall;
fzFull = (_e635 * 0.79f);
fzBroad = ((1f - (0.28f * _e627)) + (0.25f * _e630));
return;
}
fn render_f(p_6: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_471: vec2<f32>;
var param_472: vec2<f32>;
var phi_6922_: vec3<f32>;
fzSet_f();
let _e494 = given.uVar;
if (_e494 < 0.5f) {
let _e496 = (*p_6);
param_471 = _e496;
let _e497 = fzNoon_f((&param_471));
phi_6922_ = _e497;
} else {
let _e498 = (*p_6);
param_472 = _e498;
let _e499 = fzGlassFloor_f((&param_472));
phi_6922_ = _e499;
}
let _e501 = phi_6922_;
return pow((vec3<f32>(1f, 1f, 1f) - exp((max(_e501, vec3<f32>(0f, 0f, 0f)) * -1.9f))), vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn worldStand_f(p_7: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_473: f32;
var phi_6923_: f32;
let _e494 = given.uStand[0u];
param_473 = _e494;
let _e495 = rot_f((&param_473));
let _e496 = (*p_7);
(*p_7) = (_e495 * _e496);
let _e500 = given.uBend[0u];
if (_e500 > 1.5f) {
let _e502 = (6.2831855f / _e500);
let _e503 = (*p_7);
let _e504 = length(_e503);
if (_e504 > 0.00001f) {
let _e507 = (*p_7)[1u];
let _e509 = (*p_7)[0u];
phi_6923_ = atan2(_e507, _e509);
} else {
phi_6923_ = 0f;
}
let _e512 = phi_6923_;
let _e519 = abs(((_e512 - (floor((_e512 / _e502)) * _e502)) - (3.1415927f / _e500)));
(*p_7) = (vec2<f32>(cos(_e519), sin(_e519)) * _e504);
}
let _e526 = given.uBend[1u];
let _e528 = (*p_7);
let _e529 = (*p_7);
let _e534 = (*p_7);
(*p_7) = (_e534 * max(0.2f, (1f + ((0.55f * _e526) * dot(_e528, _e529)))));
let _e538 = given.uBend[2u];
let _e541 = (*p_7)[1u];
let _e544 = given.uTime;
let _e548 = (*p_7)[1u];
let _e556 = (*p_7)[0u];
let _e561 = (*p_7)[0u];
let _e570 = (*p_7);
(*p_7) = (_e570 + (vec2<f32>((sin(((_e541 * 9f) + (_e544 * 0.53f))) + (0.6f * sin(((_e548 * 21f) - (_e544 * 0.71f))))), (sin(((_e556 * 8f) - (_e544 * 0.47f))) + (0.6f * sin(((_e561 * 19f) + (_e544 * 0.67f)))))) * (0.02f * _e538)));
let _e572 = (*p_7);
let _e575 = given.uStand[3u];
let _e579 = given.uStand;
return ((_e572 / vec2(_e575)) + _e579.yz);
}
fn main_1() {
var param_474: vec2<f32>;
var param_475: vec2<f32>;
var param_476: vec3<f32>;
var param_477: vec2<f32>;
var param_478: vec3<f32>;
var param_479: f32;
var param_480: vec3<f32>;
var param_481: vec2<f32>;
var phi_6791_: vec2<f32>;
var phi_6792_: vec3<f32>;
let _e499 = gl_FragCoord_1[0u];
let _e502 = given.uRes[1u];
let _e504 = gl_FragCoord_1[1u];
let _e506 = gl_FragCoord_1;
let _e511 = vec4<f32>(_e499, (_e502 - _e504), _e506.z, _e506.w).xy;
let _e513 = given.uRes;
let _e517 = ((_e511 - (_e513 * 0.5f)) / vec2(_e502));
let _e519 = given.uSize;
let _e522 = (_e517 / vec2((0.5f + _e519)));
let _e524 = given.uWorld;
let _e525 = (_e524 > 0.5f);
phi_6791_ = _e522;
if _e525 {
param_474 = _e522;
let _e526 = worldStand_f((&param_474));
phi_6791_ = _e526;
}
let _e528 = phi_6791_;
param_475 = _e528;
let _e529 = render_f((&param_475));
let _e530 = max(_e529, vec3<f32>(0f, 0f, 0f));
phi_6792_ = _e530;
if _e525 {
param_476 = _e530;
param_477 = _e517;
let _e531 = worldColour_f((&param_476), (&param_477));
phi_6792_ = _e531;
}
let _e533 = phi_6792_;
param_478 = _e533;
let _e535 = given.uHue;
param_479 = _e535;
let _e536 = hueShift_f((&param_478), (&param_479));
param_480 = _e536;
let _e537 = grade_f((&param_480));
let _e539 = given.uTime;
param_481 = (_e511 + vec2((fract(_e539) * 91.7f)));
let _e544 = hash21_f((&param_481));
let _e549 = clamp((_e537 + vec3(((_e544 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e549.x, _e549.y, _e549.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
