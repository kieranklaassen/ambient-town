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
var<private> taPx: f32;
var<private> taDark: f32;
var<private> taGold: f32;
var<private> taFull: f32;
var<private> taSunA: f32;
var<private> taDown: vec3<f32>;
var<private> taUp: vec3<f32>;
var<private> taSun: vec3<f32>;
var<private> taBack: vec3<f32>;
var<private> taTall: f32;
var<private> taNight: f32;
var<private> taRed: f32;
var<private> taSlack: f32;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e517 = (*p);
(*p) = fract((_e517 * vec2<f32>(105.354f, 406.228f)));
let _e520 = (*p);
let _e521 = (*p);
let _e524 = (*p);
(*p) = (_e524 + vec2(dot(_e520, (_e521 + vec2<f32>(47.04f, 47.04f)))));
let _e528 = (*p)[0u];
let _e530 = (*p)[1u];
return fract((_e528 * _e530));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e517 = (*c);
let _e525 = (*c)[2u];
let _e529 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e517.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e529)) * _e525);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e519 = (*c_1);
let _e524 = (*c_1);
let _e530 = (*c_1)[2u];
let _e532 = (*c_1)[1u];
let _e535 = mix(vec4<f32>(_e519.z, _e519.y, -1f, 0.6666667f), vec4<f32>(_e524.y, _e524.z, 0f, -0.33333334f), vec4(step(_e530, _e532)));
q = _e535;
let _e538 = (*c_1)[0u];
let _e543 = (*c_1)[0u];
let _e548 = q[0u];
let _e549 = (*c_1)[0u];
r = mix(vec4<f32>(_e535.x, _e535.y, _e535.w, _e538), vec4<f32>(_e543, _e535.y, _e535.z, _e535.x), vec4(step(_e548, _e549)));
let _e554 = r[0u];
let _e556 = r[3u];
let _e558 = r[1u];
let _e560 = (_e554 - min(_e556, _e558));
let _e562 = r[2u];
let _e563 = r[3u];
let _e564 = r[1u];
let _e571 = r[0u];
let _e574 = r[0u];
return vec3<f32>(abs((_e562 + ((_e563 - _e564) / ((6f * _e560) + 0.000001f)))), (_e560 / (_e571 + 0.000001f)), _e574);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_6791_: bool;
let _e521 = given.uCalm;
let _e522 = (_e521 <= 0f);
phi_6791_ = _e522;
if _e522 {
let _e524 = given.uPull;
phi_6791_ = (_e524 <= 0f);
}
let _e527 = phi_6791_;
if _e527 {
let _e528 = (*c_2);
return _e528;
}
let _e529 = (*c_2);
param = _e529;
let _e530 = gradeToHsv_f((&param));
h = _e530;
let _e532 = given.uArcMid;
let _e534 = given.uArcWide;
let _e536 = h[0u];
let _e544 = h[1u];
let _e547 = h[2u];
param_1 = vec3<f32>(fract((_e532 + (_e534 * sin((6.2831855f * (_e536 - 0.32f)))))), (_e544 * 0.9f), _e547);
let _e549 = gradeToRgb_f((&param_1));
let _e550 = (*c_2);
let _e552 = given.uPull;
(*c_2) = mix(_e550, _e549, vec3(_e552));
let _e555 = (*c_2);
let _e557 = (*c_2);
(*c_2) = mix(_e557, vec3(dot(_e555, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e521));
let _e561 = min(_e521, 0.5f);
let _e562 = (*c_2);
return ((_e562 * (1f - (0.2f * _e561))) + vec3((0.024f * _e561)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e518 = (*turn);
let _e519 = (_e518 * 6.2831855f);
let _e520 = cos(_e519);
let _e521 = (*c_3);
let _e523 = (*c_3);
let _e528 = (*c_3);
return (((_e521 * _e520) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e523) * sin(_e519))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e528)) * (1f - _e520)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e517 = (*c_4);
return dot(_e517, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_7165_: f32;
var phi_7166_: vec3<f32>;
var phi_7167_: f32;
let _e521 = (*c_5);
let _e525 = given.uTouch[0u];
(*c_5) = (min(_e521, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e525)));
let _e529 = (*c_5);
let _e532 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e529, vec3((1f + (select(1.1f, 0.7f, (_e532 < 0f)) * _e532)))), vec3<f32>(0f, 0f, 0f));
let _e540 = (*c_5);
param_2 = _e540;
let _e541 = worldLight_f((&param_2));
let _e544 = given.uTouch[3u];
phi_7165_ = _e541;
if (_e544 > 0f) {
let _e546 = (*c_5);
(*c_5) = max((_e546 + vec3((_e544 * (1f - (2f * min(_e541, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e554 = (*c_5);
param_3 = _e554;
let _e555 = worldLight_f((&param_3));
phi_7165_ = _e555;
}
let _e557 = phi_7165_;
let _e559 = given.uToned;
if (_e559 > 0f) {
let _e561 = clamp(_e557, 0f, 1f);
if (_e561 < 0.5f) {
let _e565 = given.uTones[0i];
let _e568 = given.uTones[1i];
phi_7166_ = mix(_e565, _e568, vec3(smoothstep(0f, 0.5f, _e561)));
} else {
let _e574 = given.uTones[1i];
let _e577 = given.uTones[2i];
phi_7166_ = mix(_e574, _e577, vec3(smoothstep(0.5f, 1f, _e561)));
}
let _e582 = phi_7166_;
let _e583 = (*c_5);
(*c_5) = mix(_e583, _e582, vec3(_e559));
}
let _e586 = (*c_5);
param_4 = _e586;
let _e587 = worldLight_f((&param_4));
let _e589 = (*c_5);
let _e592 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e587), _e589, vec3((1f + (select(1.2f, 1f, (_e592 < 0f)) * _e592)))), vec3<f32>(0f, 0f, 0f));
let _e602 = given.uMist[3u];
if (_e602 > 0f) {
let _e605 = (*p_1)[1u];
let _e607 = clamp((0.5f + _e605), 0f, 1f);
let _e609 = given.uMistFrom;
if (_e609 < 0f) {
phi_7167_ = mix(1f, (1f - _e607), -(_e609));
} else {
phi_7167_ = mix(1f, _e607, _e609);
}
let _e616 = phi_7167_;
let _e617 = (*c_5);
let _e619 = given.uMist;
(*c_5) = mix(_e617, _e619.xyz, vec3(clamp((_e602 * mix(1f, (1.4f * _e616), abs(_e609))), 0f, 1f)));
}
let _e628 = (*c_5);
let _e630 = given.uEdge;
let _e631 = (*p_1);
return (_e628 * (1f - (_e630 * smoothstep(0.3f, 1.05f, length((_e631 * vec2<f32>(0.8f, 1.1f)))))));
}
fn screenOf_f(light: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e517 = (*light);
(*light) = max(_e517, vec3<f32>(0f, 0f, 0f));
let _e519 = (*light);
let _e520 = (*light);
let _e524 = (*light);
(*light) = ((_e519 * (vec3<f32>(1f, 1f, 1f) + (_e520 * 0.18f))) / (vec3<f32>(1f, 1f, 1f) + _e524));
let _e527 = (*light);
return pow(_e527, vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn kindColour_f(k: ptr<function, f32>) -> vec3<f32> {
let _e517 = (*k);
(*k) = clamp(_e517, 0f, 4f);
let _e519 = (*k);
let _e521 = i32(floor(_e519));
let _e524 = given.uKind[_e521];
let _e529 = given.uKind[min((_e521 + 1i), 4i)];
let _e530 = (*k);
return mix(_e524, _e529, vec3(fract(_e530)));
}
fn taOff_f(lo: ptr<function, f32>, hi: ptr<function, f32>, x: ptr<function, f32>) -> f32 {
let _e519 = (*lo);
let _e520 = (*hi);
let _e521 = (*x);
return (1f - smoothstep(_e519, _e520, _e521));
}
fn taIn_f(d: ptr<function, f32>, w: ptr<function, f32>) -> f32 {
var param_5: f32;
var param_6: f32;
var param_7: f32;
let _e521 = (*w);
param_5 = -(_e521);
let _e523 = (*w);
param_6 = _e523;
let _e524 = (*d);
param_7 = _e524;
let _e525 = taOff_f((&param_5), (&param_6), (&param_7));
return _e525;
}
fn hash11_f(n: ptr<function, f32>) -> f32 {
let _e517 = (*n);
return fract((sin((_e517 * 127.1f)) * 43758.547f));
}
fn taBunch_f(col: ptr<function, vec3<f32>>, p_2: ptr<function, vec2<f32>>, mid: ptr<function, vec2<f32>>, size: ptr<function, f32>, hand: ptr<function, vec2<f32>>) {
var param_8: f32;
var o: vec2<f32>;
var param_9: f32;
var param_10: f32;
var n_1: vec3<f32>;
var param_11: f32;
var param_12: f32;
var param_13: f32;
var phi_6983_: i32;
var phi_6984_: vec3<f32>;
phi_6983_ = 18i;
loop {
let _e530 = phi_6983_;
if (_e530 >= 0i) {
let _e532 = f32(_e530);
let _e534 = ((_e532 * 2.39996f) + 0.6f);
param_8 = (_e532 + 2.3f);
let _e536 = hash11_f((&param_8));
let _e539 = sqrt(((_e532 + 0.4f) * 0.05263158f));
let _e540 = (*mid);
let _e541 = (*size);
let _e551 = (*size);
let _e554 = given.uTime;
let _e564 = ((_e540 + (vec2<f32>(((1.05f * _e539) * cos(_e534)), ((0.95f * _e539) * sin(_e534))) * _e541)) + (vec2<f32>(sin(((_e554 * 0.21f) + _e532)), sin(((_e554 * 0.17f) + (_e532 * 1.7f)))) * (_e551 * 0.04f)));
let _e565 = (*size);
let _e573 = given.uBands[select(_e530, 3i, (_e530 > 15i))];
let _e579 = given.uOwn[6i];
let _e581 = max(-(_e579), 0f);
let _e584 = (*hand);
let _e585 = (_e584 - _e564);
let _e586 = (*p_2);
let _e587 = (_e586 - _e564);
o = _e587;
let _e592 = clamp((dot(_e587, _e585) / max(dot(_e585, _e585), 0.0001f)), 0f, 1f);
let _e603 = (*col);
let _e605 = given.uVar;
if (_e605 < 0.5f) {
let _e607 = taSun;
phi_6984_ = (_e607 * 0.7f);
} else {
let _e609 = taUp;
phi_6984_ = (_e609 * 0.25f);
}
let _e612 = phi_6984_;
param_9 = (length(((_e587 - (_e585 * _e592)) - vec2<f32>(((0.012f * sin((_e592 * 3.1415927f))) * sin(_e532)), 0f))) - 0.0009f);
let _e614 = taPx;
param_10 = _e614;
let _e615 = taIn_f((&param_9), (&param_10));
(*col) = mix(_e603, _e612, vec3(((_e615 * 0.6f) * _e581)));
let _e620 = max((((_e565 * (0.22f + (0.11f * _e536))) * (1f + (0.1f * _e573))) * smoothstep(0f, 0.6f, _e581)), 0.001f);
let _e621 = o;
o = (_e621 / vec2(_e620));
let _e625 = o[1u];
let _e628 = o[1u];
o[1u] = (_e628 * select(1f, 0.82f, (_e625 < 0f)));
let _e630 = o;
let _e631 = dot(_e630, _e630);
if (_e631 > 1.2f) {
continue;
}
let _e635 = sqrt(max((1f - _e631), 0f));
let _e636 = taSunA;
let _e637 = sign(_e636);
let _e638 = (1f - _e635);
let _e639 = o;
let _e642 = vec3<f32>(_e639.x, _e639.y, _e635);
n_1 = _e642;
let _e643 = (_e532 * 2f);
param_11 = (_e643 - (floor((_e643 / 5f)) * 5f));
let _e648 = kindColour_f((&param_11));
let _e651 = taDark;
let _e654 = taGold;
let _e656 = mix(mix((_e648 * (_e648 * 1.1f)), vec3<f32>(0.2f, 0.19f, 0.22f), vec3(_e651)), vec3<f32>(1f, 0.72f, 0.3f), vec3(_e654));
let _e666 = given.uTone;
let _e669 = taUp;
let _e671 = taDown;
let _e674 = n_1[1u];
let _e679 = taSun;
let _e684 = taBack;
let _e686 = given.uPad;
let _e695 = taSun;
let _e699 = o[0u];
let _e703 = o[1u];
let _e710 = taSun;
let _e713 = given.uHits;
let _e720 = given.uKind[4i];
let _e726 = (*col);
let _e729 = taPx;
param_12 = (sqrt(_e631) - 1f);
param_13 = (_e729 / _e620);
let _e731 = taIn_f((&param_12), (&param_13));
(*col) = mix(_e726, ((_e656 * ((((_e669 * 0.8f) + ((_e671 * 0.35f) * clamp(-(_e674), 0f, 1f))) + (_e679 * (0.15f + (0.75f * clamp(dot(_e642, vec3<f32>((0.72f * _e637), 0.35f, 0.6f)), 0f, 1f))))) + ((_e684 * (1f + (2f * _e686))) * (1f - (0.5f * _e635))))) + (((((_e656 * _e695) * 0.5f) * pow(clamp(((((-(_e699) * _e637) * 0.6f) - (_e703 * 0.5f)) + 0.2f), 0f, 1f), 2f)) + ((_e710 * pow(clamp(dot(_e642, vec3<f32>((0.5f * _e637), 0.52f, 0.69f)), 0f, 1f), mix(20f, 60f, _e666))) * (0.55f + (1.2f * _e713)))) + (((_e720 * 0.25f) * _e713) * _e638))), vec3((_e731 * (0.8f + (0.2f * _e638)))));
continue;
} else {
break;
}
continuing {
phi_6983_ = (_e530 - 1i);
}
}
return;
}
fn taDip_f(i: ptr<function, f32>) -> vec3<f32> {
var param_14: f32;
let _e518 = (*i);
param_14 = (_e518 - (floor((_e518 / 5f)) * 5f));
let _e523 = kindColour_f((&param_14));
return (pow(_e523, vec3<f32>(1.7f, 1.7f, 1.7f)) * 1.3f);
}
fn taDye_f(u: ptr<function, f32>, soft: ptr<function, f32>, all_: ptr<function, f32>) -> vec3<f32> {
var param_15: f32;
var param_16: f32;
let _e521 = (*u);
let _e522 = floor(_e521);
let _e523 = (*u);
let _e525 = ((_e523 - _e522) - 0.5f);
let _e526 = (*soft);
let _e528 = (*all_);
param_15 = (_e522 - (floor((_e522 / _e528)) * _e528));
let _e533 = taDip_f((&param_15));
let _e536 = (_e522 + select(1f, -1f, (_e525 < 0f)));
let _e537 = (*all_);
param_16 = (_e536 - (floor((_e536 / _e537)) * _e537));
let _e542 = taDip_f((&param_16));
let _e551 = given.uKind[0i];
let _e554 = given.uKind[1i];
let _e558 = given.uKind[2i];
let _e562 = given.uKind[3i];
let _e566 = given.uKind[4i];
let _e571 = (*soft);
return mix(mix(_e533, _e542, vec3((0.5f * smoothstep((0.5f - min(_e526, 0.5f)), 0.5f, abs(_e525))))), (pow((((((_e551 + _e554) + _e558) + _e562) + _e566) * 0.2f), vec3<f32>(1.7f, 1.7f, 1.7f)) * 1.3f), vec3(smoothstep(0.35f, 1f, _e571)));
}
fn noise_f(p_3: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_17: vec2<f32>;
var param_18: vec2<f32>;
var param_19: vec2<f32>;
var param_20: vec2<f32>;
let _e522 = (*p_3);
let _e523 = floor(_e522);
let _e524 = (*p_3);
let _e525 = fract(_e524);
f = ((_e525 * _e525) * (vec2<f32>(3f, 3f) - (_e525 * 2f)));
param_17 = _e523;
let _e530 = hash21_f((&param_17));
param_18 = (_e523 + vec2<f32>(1f, 0f));
let _e532 = hash21_f((&param_18));
let _e534 = f[0u];
param_19 = (_e523 + vec2<f32>(0f, 1f));
let _e537 = hash21_f((&param_19));
param_20 = (_e523 + vec2<f32>(1f, 1f));
let _e539 = hash21_f((&param_20));
let _e540 = f[0u];
let _e543 = f[1u];
return mix(mix(_e530, _e532, _e534), mix(_e537, _e539, _e540), _e543);
}
fn taFilm_f(col_1: ptr<function, vec3<f32>>, x_1: ptr<function, f32>, v: ptr<function, f32>, r_1: ptr<function, f32>, up: ptr<function, f32>, loose: ptr<function, f32>, cover: ptr<function, f32>, glintAt: ptr<function, f32>) {
var c_6: vec2<f32>;
var param_21: vec2<f32>;
var param_22: vec2<f32>;
var param_23: f32;
var param_24: f32;
var param_25: f32;
var param_26: f32;
var param_27: f32;
var param_28: f32;
var param_29: f32;
var param_30: f32;
var param_31: f32;
var param_32: vec2<f32>;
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
var param_49: vec2<f32>;
var param_50: f32;
var param_51: f32;
var param_52: f32;
var param_53: f32;
var param_54: f32;
var param_55: f32;
var phi_6976_: vec3<f32>;
var phi_6966_: i32;
var phi_6967_: f32;
var phi_6968_: f32;
var phi_6972_: f32;
var phi_6979_: vec3<f32>;
var phi_6978_: f32;
var phi_6977_: vec3<f32>;
var local: vec3<f32>;
let _e560 = (*cover);
if (_e560 <= 0f) {
return;
}
let _e562 = (*x_1);
(*x_1) = clamp(_e562, -0.999f, 0.999f);
let _e564 = (*x_1);
let _e565 = asin(_e564);
let _e566 = (*x_1);
let _e567 = (*x_1);
let _e571 = (*up);
let _e572 = (*up);
let _e577 = taPx;
let _e578 = (*r_1);
let _e582 = (_e577 / (max(_e578, 0.002f) * max(sqrt((1f - (_e566 * _e567))), 0.12f)));
let _e583 = taDark;
let _e586 = taGold;
phi_6976_ = mix(mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(0.1f, 0.095f, 0.12f), vec3(_e583)), vec3<f32>(1.1f, 0.68f, 0.22f), vec3(_e586));
phi_6966_ = 0i;
loop {
let _e590 = phi_6976_;
let _e592 = phi_6966_;
if (_e592 < 2i) {
let _e594 = f32(_e592);
let _e595 = (_e592 == 0i);
if _e595 {
phi_6967_ = (3.1415927f - _e565);
} else {
phi_6967_ = _e565;
}
let _e598 = phi_6967_;
let _e600 = given.uTime;
let _e604 = (_e598 + (0.1f * sin((_e600 * 0.05f))));
let _e607 = vec2<f32>(cos(_e604), sin(_e604));
c_6 = _e607;
let _e609 = (*v);
let _e611 = (*v);
param_21 = (((_e607 * 1.7f) + vec2<f32>((_e609 * 2.3f), (_e611 * -1.6f))) + vec2<f32>(9f, 9f));
let _e617 = noise_f((&param_21));
let _e618 = (_e617 - 0.5f);
let _e620 = (*v);
let _e623 = (*v);
param_22 = (((_e607 * 5f) + vec2<f32>((_e620 * -5f), ((_e623 * 4.1f) + (_e600 * 0.02f)))) + vec2<f32>(31f, 31f));
let _e630 = noise_f((&param_22));
let _e631 = (_e630 - 0.5f);
let _e633 = c_6[1u];
let _e635 = (0.65f - (0.35f * _e633));
let _e638 = (*loose);
let _e645 = (*loose);
let _e647 = (((_e604 * 9f) + ((_e618 * 6.5f) * _e638)) + ((2f * sin(((_e604 * 2f) + 1f))) * _e645));
let _e652 = (((_e604 * 23f) + (_e618 * 9f)) + (_e631 * 5f));
let _e653 = (_e582 * 9f);
param_23 = 0.7f;
param_24 = 2.6f;
param_25 = _e653;
let _e654 = taOff_f((&param_23), (&param_24), (&param_25));
param_26 = 0.6f;
param_27 = 2.4f;
param_28 = (_e582 * 23f);
let _e656 = taOff_f((&param_26), (&param_27), (&param_28));
let _e657 = (*loose);
let _e668 = (*loose);
let _e682 = ((_e604 * 5.092958f) + 0.5f);
let _e684 = (fract(_e682) - 0.5f);
let _e686 = (_e582 * 5.092958f);
param_29 = 0.35f;
param_30 = 1f;
param_31 = _e686;
let _e687 = taOff_f((&param_29), (&param_30), (&param_31));
let _e690 = given.uOwn[6i];
let _e691 = (_e690 > 0f);
phi_6968_ = _e684;
if _e691 {
phi_6968_ = (_e684 * (1f - (clamp((6f * _e690), 0f, 1f) * smoothstep((0.5f - min((_e582 * 7.6394367f), 0.4f)), 0.5f, abs(_e684)))));
}
let _e703 = phi_6968_;
let _e704 = taFull;
let _e713 = (((((_e657 * _e635) * ((1.05f * sin(_e647)) + (0.35f * sin(((2f * _e647) + 1f))))) * _e654) + (((0.16f + ((0.42f * _e668) * (_e617 + 0.39999998f))) * sin((_e652 + (0.6f * sin(_e652))))) * _e656)) + (((((0.3f + (0.35f * _e704)) + (0.75f * max(_e690, 0f))) * _e703) * 2f) * _e687));
let _e715 = (*v);
param_32 = (vec2<f32>((_e604 * 17f), (_e715 * 11f)) + vec2((5f * _e618)));
let _e721 = noise_f((&param_32));
let _e724 = given.uTexture;
param_33 = 0.3f;
param_34 = 1.2f;
param_35 = (_e582 * 17f);
let _e729 = taOff_f((&param_33), (&param_34), (&param_35));
if _e595 {
phi_6972_ = -(_e713);
} else {
phi_6972_ = _e713;
}
let _e733 = phi_6972_;
let _e737 = ((_e565 + (_e733 * 0.8f)) + ((((_e721 - 0.5f) * (0.22f + (0.9f * _e724))) * _e729) * 0.6f));
let _e741 = ((abs(cos(_e737)) * sqrt(max((1f - (_e571 * _e572)), 0.02f))) + 0.1f);
let _e743 = floor(_e682);
let _e747 = (_e743 - (floor((_e743 / 16f)) * 16f));
let _e751 = given.uBands[i32(_e747)];
let _e753 = abs(_e684);
param_36 = (0.4f - _e686);
param_37 = 0.5f;
param_38 = _e753;
let _e754 = taOff_f((&param_36), (&param_37), (&param_38));
param_39 = 0f;
param_40 = (0.02f + _e686);
param_41 = (0.5f - _e753);
let _e759 = taOff_f((&param_39), (&param_40), (&param_41));
let _e763 = taSunA;
let _e766 = abs(cos((_e737 - _e763)));
let _e768 = given.uTone;
let _e771 = (*up);
let _e773 = (*up);
let _e779 = taSunA;
let _e782 = (0.5f + ((0.5f * sin(_e565)) * sign(_e779)));
let _e783 = taDown;
let _e784 = taUp;
let _e785 = (*up);
let _e786 = (*v);
let _e796 = taSun;
let _e814 = (*loose);
let _e827 = max(clamp((((clamp((0.008f + (0.03f * max(((1f / _e741) - 1f), 0f))), 0f, 1f) * mix(0.75f, 1f, _e594)) + (0.4f * ((_e759 * _e687) * mix(0.35f, 1f, _e594)))) + ((((0.1f * _e814) * _e635) * (0.5f + (0.5f * sin((_e647 + 1.8f))))) * _e654)), 0f, 1f), (0.35f * smoothstep(0.9f, 2.6f, _e653)));
let _e828 = taBack;
let _e830 = given.uPad;
let _e841 = given.uKind[1i];
let _e843 = given.uVar;
let _e844 = (_e843 < 0.5f);
let _e848 = (*v);
let _e855 = (((((mix(_e783, _e784, vec3(smoothstep(-0.7f, 0.9f, ((_e785 + (_e786 * 0.5f)) - 0.2f)))) * (0.55f + (0.1f / _e741))) + ((_e796 * (0.1f + ((0.55f * _e782) * _e782))) * (0.35f + (0.65f * _e766)))) + ((_e828 * (0.25f + (0.5f * _e830))) * (0.3f + ((0.9f * _e782) * _e782)))) + (((_e841 * select(0.5f, 0.12f, _e844)) * _e830) * clamp((1f - abs((_e848 - 0.7f))), 0f, 1f))) * _e590);
phi_6979_ = _e855;
phi_6978_ = _e827;
phi_6977_ = _e590;
if _e691 {
param_42 = _e682;
param_43 = _e686;
param_44 = 640f;
let _e856 = taDye_f((&param_42), (&param_43), (&param_44));
let _e857 = vec3(_e690);
let _e858 = mix(_e590, _e856, _e857);
phi_6979_ = mix(_e855, ((_e855 + vec3<f32>(0.12f, 0.12f, 0.12f)) * _e858), _e857);
phi_6978_ = mix(_e827, max(_e827, 0.72f), _e690);
phi_6977_ = _e858;
}
let _e865 = phi_6979_;
let _e867 = phi_6978_;
let _e869 = phi_6977_;
let _e870 = taSun;
let _e881 = taUp;
param_45 = (_e747 * 0.25f);
let _e884 = kindColour_f((&param_45));
let _e888 = given.uEnergy;
let _e895 = taDark;
let _e900 = (*v);
let _e901 = (*glintAt);
let _e902 = (_e900 - _e901);
let _e903 = taSunA;
let _e909 = (*v);
param_46 = -0.1f;
param_47 = 0.1f;
param_48 = _e902;
let _e918 = taOff_f((&param_46), (&param_47), (&param_48));
let _e924 = given.uHits;
let _e928 = given.uKind[4i];
let _e936 = (*v);
param_49 = vec2<f32>((_e604 * 60f), (_e936 * 90f));
let _e939 = noise_f((&param_49));
param_50 = 0f;
param_51 = 0.2f;
param_52 = abs((_e631 + (0.1f * _e939)));
let _e943 = taOff_f((&param_50), (&param_51), (&param_52));
param_53 = 0.3f;
param_54 = 0.75f;
let _e945 = (*v);
param_55 = _e945;
let _e946 = taOff_f((&param_53), (&param_54), (&param_55));
let _e949 = (*loose);
let _e951 = (*loose);
let _e954 = ((_e867 + (((0.1f * _e724) * _e943) * _e946)) + (((0.045f * _e949) * _e951) * _e635));
let _e956 = taDark;
let _e957 = mix(_e954, max(_e954, 0.85f), _e956);
let _e959 = taGold;
let _e961 = (*col_1);
let _e962 = (*col_1);
let _e963 = (*col_1);
let _e968 = (*cover);
(*col_1) = mix(_e961, ((_e962 + ((_e865 - _e963) * mix(_e957, max(_e957, 0.5f), _e959))) + (((((((_e870 * _e869) * (pow(_e766, mix(21f, 39f, _e768)) * (1f - ((0.6f * _e771) * _e773)))) * (0.4f + (0.16f / _e741))) * mix(0.4f, 0.85f, _e594)) * (0.3f + (0.8f * _e782))) + (((((mix((_e881 * 2f), _e884, vec3<f32>(0.65f, 0.65f, 0.65f)) * ((_e751 * _e754) * _e687)) * (0.3f + _e888)) * mix(0.05f, 0.12f, _e594)) * select(2.2f, 1f, _e844)) * (1f - (0.7f * _e895)))) + ((((_e928 * 0.5f) + vec3<f32>(0.8f, 0.8f, 0.8f)) * (((exp((-(abs((_e604 - (0.35f * sign(_e903))))) * mix(3.5f, 14f, clamp(_e909, 0f, 1f)))) * (exp(((-(_e902) * _e902) * 45f)) + (0.16f * _e918))) * _e594) * _e924)) * 2.2f))), vec3(_e968));
local = _e869;
continue;
} else {
break;
}
continuing {
let _e974 = local;
phi_6976_ = _e974;
phi_6966_ = (_e592 + 1i);
}
}
return;
}
fn smin_f(a: ptr<function, f32>, b: ptr<function, f32>, k_1: ptr<function, f32>) -> f32 {
let _e519 = (*b);
let _e520 = (*a);
let _e523 = (*k_1);
let _e526 = clamp((0.5f + ((0.5f * (_e519 - _e520)) / _e523)), 0f, 1f);
let _e527 = (*b);
let _e528 = (*a);
let _e530 = (*k_1);
return (mix(_e527, _e528, _e526) - ((_e530 * _e526) * (1f - _e526)));
}
fn taWide_f(s: ptr<function, f32>) -> f32 {
var param_56: vec2<f32>;
var param_57: vec2<f32>;
let _e519 = taSlack;
let _e522 = (*s);
param_56 = vec2<f32>((_e522 * 11f), 3f);
let _e525 = noise_f((&param_56));
let _e528 = (*s);
let _e531 = given.uTime;
param_57 = vec2<f32>((_e528 * 37f), (_e531 * 0.11f));
let _e534 = noise_f((&param_57));
return ((0.013f + ((0.016f + (0.024f * _e519)) * _e525)) + (0.006f * _e534));
}
fn taPear_f(y: ptr<function, f32>, len: ptr<function, f32>, fill: ptr<function, f32>) -> f32 {
var phi_6982_: f32;
let _e519 = (*y);
let _e520 = (*len);
let _e523 = clamp((1f + (_e519 / _e520)), 0f, 1f);
let _e532 = (*fill);
let _e534 = (*y);
if (_e534 > 0f) {
let _e536 = (*y);
let _e537 = (*y);
let _e539 = taTall;
let _e540 = taTall;
phi_6982_ = sqrt(max((1f - ((_e536 * _e537) / (_e539 * _e540))), 0f));
} else {
phi_6982_ = mix(0.028f, 1f, mix((0.5f - (0.5f * cos((3.1415927f * pow(_e523, 1.25f))))), sin((1.5707964f * pow(_e523, 1.1f))), _e532));
}
let _e548 = phi_6982_;
return _e548;
}
fn taFleet_f(col_2: ptr<function, vec3<f32>>, p_4: ptr<function, vec2<f32>>, lift: ptr<function, f32>, from_: ptr<function, f32>) {
var param_58: f32;
var param_59: f32;
var q_1: vec2<f32>;
var param_60: f32;
var param_61: f32;
var param_62: f32;
var param_63: f32;
var param_64: f32;
var param_65: f32;
var param_66: f32;
var param_67: f32;
var param_68: f32;
var param_69: f32;
var param_70: f32;
var phi_6990_: i32;
var phi_2664_: bool;
var phi_6992_: vec2<f32>;
var phi_2707_: bool;
var phi_2770_: bool;
var phi_2778_: bool;
let _e536 = given.uOwn[5i];
phi_6990_ = 0i;
loop {
let _e539 = phi_6990_;
if (_e539 < 7i) {
let _e541 = f32(_e539);
let _e544 = clamp(((max(_e536, 0f) * 7f) - _e541), 0f, 1f);
if (_e544 <= 0f) {
break;
}
param_58 = (_e541 + 3.7f);
let _e547 = hash11_f((&param_58));
param_59 = (_e541 + 9.1f);
let _e549 = hash11_f((&param_59));
let _e550 = mix(0.1f, 0.026f, _e549);
let _e551 = (*from_);
let _e552 = (_e541 * 0.618f);
let _e557 = (*lift);
let _e562 = given.uTime;
let _e569 = vec2<f32>((_e551 + (0.82f * fract((_e552 + 0.22f)))), (((_e557 + 0.1f) + (0.22f * _e547)) + (0.006f * sin(((_e562 * 0.09f) + (_e541 * 2f))))));
let _e571 = given.uVar;
let _e572 = (_e571 < 0.5f);
phi_2664_ = _e572;
if _e572 {
let _e575 = given.uOwn[7i];
phi_2664_ = (_e575 > 0f);
}
let _e578 = phi_2664_;
phi_6992_ = _e569;
if _e578 {
let _e593 = given.uOwn[7i];
phi_6992_ = mix(_e569, vec2<f32>((-0.8f + (1.6f * fract((_e552 + 0.5f)))), (-0.42f + (0.84f * fract((((_e541 * 0.382f) + 0.31f) + (0.1f * _e547)))))), vec2(_e593));
}
let _e597 = phi_6992_;
let _e598 = (*p_4);
let _e601 = ((_e598 - _e597) / vec2(_e550));
q_1 = _e601;
phi_2707_ = _e572;
if _e572 {
let _e604 = given.uOwn[7i];
phi_2707_ = (_e604 > 0.5f);
}
let _e607 = phi_2707_;
if _e607 {
let _e608 = length(_e601);
let _e610 = q_1[1u];
let _e612 = q_1[0u];
let _e615 = (*col_2);
let _e616 = taUp;
let _e617 = taSun;
let _e618 = q_1[0u];
let _e631 = taPx;
param_60 = (_e608 - 0.8f);
param_61 = (_e631 / _e550);
let _e633 = taIn_f((&param_60), (&param_61));
(*col_2) = mix(_e615, ((mix(_e616, _e617, vec3((0.5f + (0.4f * _e618)))) + vec3<f32>(0.1f, 0.1f, 0.1f)) * (0.8f + ((0.2f * cos((atan2(_e610, (_e612 + 0.000001f)) * 12f))) * _e608))), vec3(((_e633 * _e544) * (0.45f + ((0.5f * _e608) * _e608)))));
continue;
}
let _e642 = q_1[0u];
let _e644 = (abs(_e642) > 1.1f);
phi_2770_ = _e644;
if !(_e644) {
let _e647 = q_1[1u];
let _e648 = taTall;
phi_2770_ = (_e647 > _e648);
}
let _e651 = phi_2770_;
phi_2778_ = _e651;
if !(_e651) {
let _e654 = q_1[1u];
phi_2778_ = (_e654 < -4.6f);
}
let _e657 = phi_2778_;
if _e657 {
continue;
}
let _e659 = q_1[1u];
param_62 = _e659;
param_63 = 1.9f;
param_64 = 0.25f;
let _e660 = taPear_f((&param_62), (&param_63), (&param_64));
let _e661 = q_1[0u];
let _e664 = taPx;
param_65 = (abs(_e661) - _e660);
param_66 = (_e664 / _e550);
let _e666 = taIn_f((&param_65), (&param_66));
let _e667 = q_1[1u];
let _e671 = q_1[0u];
let _e674 = clamp((_e671 / max(_e660, 0.01f)), -1f, 1f);
let _e676 = taSunA;
let _e679 = (0.5f + ((0.5f * _e674) * sign(_e676)));
let _e680 = (*col_2);
let _e681 = taUp;
let _e682 = taSun;
let _e689 = q_1[1u];
(*col_2) = mix(_e680, (mix(_e681, _e682, vec3((_e679 * _e679))) * (0.8f + (0.2f * sin((((asin(_e674) * 9f) + _e541) + _e689))))), vec3((((_e666 * step(-1.9f, _e667)) * _e544) * ((0.25f + (0.5f * pow(abs(_e674), 3f))) + ((0.3f * _e679) * _e679)))));
let _e705 = q_1[0u];
let _e708 = taPx;
param_67 = (abs(_e705) - 0.02f);
param_68 = (_e708 / _e550);
let _e710 = taIn_f((&param_67), (&param_68));
let _e711 = q_1[1u];
let _e714 = q_1[1u];
let _e717 = q_1[0u];
let _e719 = q_1[1u];
let _e724 = taPx;
param_69 = (max(abs(_e717), abs((_e719 + 4.25f))) - 0.12f);
param_70 = (_e724 / _e550);
let _e726 = taIn_f((&param_69), (&param_70));
let _e727 = (*col_2);
let _e728 = taSun;
(*col_2) = mix(_e727, (_e728 * 0.8f), vec3((max((((_e710 * step(_e711, -1.9f)) * step(-4.2f, _e714)) * 0.35f), _e726) * _e544)));
continue;
} else {
break;
}
continuing {
phi_6990_ = (_e539 + 1i);
}
}
return;
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_364_: bool;
var phi_371_: bool;
var phi_378_: bool;
let _e518 = (*uv)[0u];
let _e519 = (_e518 < 0f);
phi_364_ = _e519;
if !(_e519) {
let _e521 = (*uv)[0u];
phi_364_ = (_e521 > 1f);
}
let _e524 = phi_364_;
phi_371_ = _e524;
if !(_e524) {
let _e527 = (*uv)[1u];
phi_371_ = (_e527 < 0f);
}
let _e530 = phi_371_;
phi_378_ = _e530;
if !(_e530) {
let _e533 = (*uv)[1u];
phi_378_ = (_e533 > 1f);
}
let _e536 = phi_378_;
if _e536 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e537 = (*uv);
let _e538 = textureSample(uMapT, uMapS, _e537);
return _e538;
}
fn rot_f(a_1: ptr<function, f32>) -> mat2x2<f32> {
let _e517 = (*a_1);
let _e518 = cos(_e517);
let _e519 = (*a_1);
let _e520 = sin(_e519);
return mat2x2<f32>(vec2<f32>(_e518, -(_e520)), vec2<f32>(_e520, _e518));
}
fn taNoise_f(p_5: ptr<function, vec2<f32>>) -> f32 {
var i_1: vec2<f32>;
var f_1: vec2<f32>;
var j: vec2<f32>;
var param_71: vec2<f32>;
var param_72: vec2<f32>;
var param_73: vec2<f32>;
var param_74: vec2<f32>;
let _e524 = (*p_5);
let _e525 = floor(_e524);
let _e526 = (*p_5);
let _e527 = (_e526 - _e525);
let _e528 = (_e525 + vec2<f32>(1f, 1f));
let _e532 = (_e528 - (floor((_e528 / vec2<f32>(512f, 512f))) * vec2<f32>(512f, 512f)));
j = _e532;
let _e536 = (_e525 - (floor((_e525 / vec2<f32>(512f, 512f))) * vec2<f32>(512f, 512f)));
i_1 = _e536;
f_1 = ((_e527 * _e527) * (vec2<f32>(3f, 3f) - (_e527 * 2f)));
param_71 = _e536;
let _e541 = hash21_f((&param_71));
let _e543 = j[0u];
let _e545 = i_1[1u];
param_72 = vec2<f32>(_e543, _e545);
let _e547 = hash21_f((&param_72));
let _e549 = f_1[0u];
let _e552 = i_1[0u];
let _e554 = j[1u];
param_73 = vec2<f32>(_e552, _e554);
let _e556 = hash21_f((&param_73));
param_74 = _e532;
let _e557 = hash21_f((&param_74));
let _e558 = f_1[0u];
let _e561 = f_1[1u];
return mix(mix(_e541, _e547, _e549), mix(_e556, _e557, _e558), _e561);
}
fn taFbm_f(p_6: ptr<function, vec2<f32>>, fine: ptr<function, f32>) -> f32 {
var param_75: vec2<f32>;
var param_76: f32;
var param_77: vec2<f32>;
var param_78: f32;
var param_79: vec2<f32>;
var param_80: f32;
var param_81: vec2<f32>;
let _e525 = (*p_6);
param_75 = _e525;
let _e526 = taNoise_f((&param_75));
param_76 = 0.6f;
let _e528 = rot_f((&param_76));
let _e529 = (*p_6);
(*p_6) = (((_e528 * _e529) * 2.03f) + vec2<f32>(5.3f, 5.3f));
let _e533 = (*p_6);
param_77 = _e533;
let _e534 = taNoise_f((&param_77));
param_78 = 0.6f;
let _e537 = rot_f((&param_78));
let _e538 = (*p_6);
(*p_6) = (((_e537 * _e538) * 2.07f) + vec2<f32>(3.1f, 3.1f));
let _e542 = (*p_6);
param_79 = _e542;
let _e543 = taNoise_f((&param_79));
let _e544 = (*fine);
let _e547 = (((0.5f * _e526) + (0.27f * _e534)) + (0.15f * mix(0.5f, _e543, _e544)));
let _e548 = (*fine);
if (_e548 <= 0.1f) {
return (_e547 + 0.04f);
}
param_80 = 0.6f;
let _e551 = rot_f((&param_80));
let _e552 = (*p_6);
(*p_6) = (((_e551 * _e552) * 2.11f) + vec2<f32>(1.7f, 1.7f));
let _e556 = (*p_6);
param_81 = _e556;
let _e557 = taNoise_f((&param_81));
let _e558 = (*fine);
let _e559 = (*fine);
return (_e547 + (0.08f * mix(0.5f, _e557, ((_e558 * _e559) - 0.01f))));
}
fn taAurora_f(x_2: ptr<function, f32>, y_1: ptr<function, f32>) -> vec3<f32> {
var param_82: vec2<f32>;
var param_83: vec2<f32>;
var phi_6989_: vec3<f32>;
var phi_6988_: i32;
var local_1: vec3<f32>;
var local_2: vec3<f32>;
let _e522 = given.uOwn[5i];
let _e524 = max(-(_e522), 0f);
let _e526 = (*y_1);
if ((_e524 <= 0f) || (_e526 < -0.05f)) {
return vec3<f32>(0f, 0f, 0f);
}
phi_6989_ = vec3<f32>(0f, 0f, 0f);
phi_6988_ = 0i;
loop {
let _e530 = phi_6989_;
let _e532 = phi_6988_;
local_1 = _e530;
if (_e532 < 2i) {
let _e534 = f32(_e532);
let _e535 = (*x_2);
let _e539 = given.uTime;
let _e546 = (*x_2);
let _e553 = ((0.1f * sin((((_e535 * (3.1f + _e534)) + (0.05f * _e539)) + (2f * _e534)))) + (0.05f * sin((((_e546 * 7.3f) - (0.07f * _e539)) + _e534))));
let _e554 = (*y_1);
let _e559 = (((_e554 - 0.05f) - (0.05f * _e534)) - (0.35f * _e553));
let _e560 = (*x_2);
param_82 = vec2<f32>(((_e560 * 34f) + (60f * _e553)), ((0.16f * _e539) + (_e534 * 9f)));
let _e568 = noise_f((&param_82));
let _e569 = (*x_2);
param_83 = vec2<f32>(((_e569 * 3f) + (0.04f * _e539)), (_e534 + 4f));
let _e575 = noise_f((&param_83));
local_2 = (_e530 + (mix(vec3<f32>(0.16f, 0.9f, 0.5f), vec3<f32>(0.65f, 0.2f, 0.6f), vec3(smoothstep(0.02f, 0.22f, _e559))) * (((smoothstep(-0.012f, 0.02f, _e559) * exp((-(max(_e559, 0f)) * (7f + (6f * _e568))))) * (0.25f + (0.75f * _e568))) * smoothstep(0.15f, 0.75f, _e575))));
continue;
} else {
break;
}
continuing {
let _e605 = local_2;
phi_6989_ = _e605;
phi_6988_ = (_e532 + 1i);
}
}
let _e596 = local_1;
let _e599 = given.uPhrase;
return ((_e596 * _e524) * (0.5f + (0.35f * _e599)));
}
fn hash22_f(p_7: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_84: vec2<f32>;
var param_85: vec2<f32>;
let _e519 = (*p_7);
param_84 = _e519;
let _e520 = hash21_f((&param_84));
let _e521 = (*p_7);
param_85 = ((_e521 + vec2(_e520)) + vec2<f32>(17.3f, 17.3f));
let _e525 = hash21_f((&param_85));
return vec2<f32>(_e520, _e525);
}
fn taStars_f(p_8: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_86: vec2<f32>;
var param_87: vec2<f32>;
var param_88: f32;
var param_89: f32;
var param_90: f32;
var param_91: vec2<f32>;
let _e523 = (*p_8);
let _e524 = floor(_e523);
let _e525 = (*p_8);
param_86 = (_e524 + vec2<f32>(3f, 3f));
let _e529 = hash22_f((&param_86));
param_87 = _e524;
let _e533 = hash21_f((&param_87));
param_88 = 0.02f;
param_89 = 0.22f;
param_90 = length(((fract(_e525) - vec2<f32>(0.5f, 0.5f)) - ((_e529 - vec2<f32>(0.5f, 0.5f)) * 0.3f)));
let _e537 = taOff_f((&param_88), (&param_89), (&param_90));
param_91 = (_e524 + vec2<f32>(8f, 8f));
let _e540 = hash21_f((&param_91));
return (((vec3<f32>(0.8f, 0.9f, 1f) * step(0.97f, _e533)) * _e537) * _e540);
}
fn taBy_f(low: ptr<function, vec3<f32>>, mid_1: ptr<function, vec3<f32>>, high: ptr<function, vec3<f32>>, q_2: ptr<function, f32>) -> vec3<f32> {
var phi_6964_: vec3<f32>;
let _e520 = (*q_2);
if (_e520 < 0f) {
let _e522 = (*mid_1);
let _e523 = (*low);
let _e524 = (*q_2);
phi_6964_ = mix(_e522, _e523, vec3(-(_e524)));
} else {
let _e528 = (*mid_1);
let _e529 = (*high);
let _e530 = (*q_2);
phi_6964_ = mix(_e528, _e529, vec3(_e530));
}
let _e534 = phi_6964_;
return _e534;
}
fn taBy_ff(low_1: ptr<function, f32>, mid_2: ptr<function, f32>, high_1: ptr<function, f32>, q_3: ptr<function, f32>) -> f32 {
var phi_6965_: f32;
let _e520 = (*q_3);
if (_e520 < 0f) {
let _e522 = (*mid_2);
let _e523 = (*low_1);
let _e524 = (*q_3);
phi_6965_ = mix(_e522, _e523, -(_e524));
} else {
let _e527 = (*mid_2);
let _e528 = (*high_1);
let _e529 = (*q_3);
phi_6965_ = mix(_e527, _e528, _e529);
}
let _e532 = phi_6965_;
return _e532;
}
fn taLaunch_f(p_9: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_92: f32;
var param_93: f32;
var param_94: f32;
var param_95: f32;
var param_96: f32;
var param_97: f32;
var param_98: f32;
var param_99: f32;
var param_100: vec3<f32>;
var param_101: vec3<f32>;
var param_102: vec3<f32>;
var param_103: f32;
var param_104: vec3<f32>;
var param_105: vec3<f32>;
var param_106: vec3<f32>;
var param_107: f32;
var param_108: vec3<f32>;
var param_109: vec3<f32>;
var param_110: vec3<f32>;
var param_111: f32;
var param_112: vec3<f32>;
var param_113: vec3<f32>;
var param_114: vec3<f32>;
var param_115: f32;
var param_116: vec3<f32>;
var param_117: vec3<f32>;
var param_118: vec3<f32>;
var param_119: f32;
var param_120: vec3<f32>;
var param_121: vec3<f32>;
var param_122: vec3<f32>;
var param_123: f32;
var param_124: vec3<f32>;
var param_125: vec3<f32>;
var param_126: vec3<f32>;
var param_127: f32;
var param_128: vec2<f32>;
var param_129: f32;
var param_130: f32;
var param_131: vec2<f32>;
var param_132: vec2<f32>;
var param_133: f32;
var param_134: f32;
var param_135: vec2<f32>;
var param_136: vec2<f32>;
var param_137: vec2<f32>;
var param_138: vec2<f32>;
var param_139: vec2<f32>;
var param_140: vec2<f32>;
var param_141: vec2<f32>;
var param_142: f32;
var param_143: f32;
var param_144: vec3<f32>;
var param_145: vec3<f32>;
var param_146: vec3<f32>;
var param_147: f32;
var param_148: vec3<f32>;
var param_149: vec3<f32>;
var param_150: vec3<f32>;
var param_151: f32;
var param_152: f32;
var param_153: f32;
var param_154: f32;
var param_155: f32;
var param_156: vec2<f32>;
var param_157: f32;
var param_158: vec2<f32>;
var param_159: f32;
var param_160: vec2<f32>;
var param_161: vec2<f32>;
var param_162: f32;
var param_163: f32;
var param_164: f32;
var param_165: vec2<f32>;
var param_166: vec2<f32>;
var m: vec4<f32>;
var param_167: vec2<f32>;
var param_168: vec3<f32>;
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
var param_184: vec2<f32>;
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
var param_195: f32;
var param_196: f32;
var param_197: f32;
var param_198: f32;
var param_199: f32;
var param_200: f32;
var param_201: vec2<f32>;
var param_202: vec2<f32>;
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
var param_213: f32;
var param_214: vec3<f32>;
var param_215: f32;
var param_216: f32;
var param_217: f32;
var param_218: f32;
var param_219: f32;
var param_220: f32;
var param_221: f32;
var o_1: vec2<f32>;
var param_222: f32;
var param_223: f32;
var param_224: f32;
var param_225: vec3<f32>;
var param_226: f32;
var param_227: f32;
var param_228: f32;
var param_229: f32;
var param_230: f32;
var param_231: f32;
var param_232: f32;
var param_233: vec3<f32>;
var param_234: vec2<f32>;
var param_235: vec2<f32>;
var param_236: f32;
var param_237: vec2<f32>;
var bp: vec2<f32>;
var param_238: f32;
var param_239: f32;
var param_240: f32;
var param_241: f32;
var param_242: f32;
var param_243: f32;
var d_1: vec2<f32>;
var param_244: f32;
var param_245: f32;
var param_246: f32;
var param_247: f32;
var param_248: f32;
var param_249: f32;
var param_250: f32;
var param_251: f32;
var param_252: f32;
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
var param_265: vec3<f32>;
var phi_7055_: vec3<f32>;
var phi_7054_: vec3<f32>;
var phi_7053_: vec3<f32>;
var phi_7091_: vec3<f32>;
var phi_7056_: i32;
var phi_7092_: vec3<f32>;
var phi_7057_: i32;
var phi_7153_: f32;
var phi_7152_: f32;
var phi_7145_: f32;
var phi_7144_: i32;
var local_3: f32;
var local_4: f32;
var phi_7158_: vec3<f32>;
var phi_7090_: vec3<f32>;
var phi_7065_: vec3<f32>;
var phi_7062_: vec3<f32>;
var phi_7058_: f32;
var phi_7059_: f32;
var phi_7088_: vec3<f32>;
var phi_7106_: f32;
var phi_7105_: f32;
var phi_7102_: f32;
var phi_7100_: f32;
var phi_7098_: f32;
var phi_7096_: f32;
var phi_7095_: f32;
var phi_7109_: vec3<f32>;
var phi_7110_: vec3<f32>;
var phi_7116_: vec3<f32>;
var phi_7115_: vec3<f32>;
var phi_7114_: i32;
var phi_7134_: f32;
var phi_7135_: f32;
var local_5: vec3<f32>;
var phi_7117_: vec3<f32>;
var phi_7133_: vec3<f32>;
var local_6: vec3<f32>;
var local_7: vec3<f32>;
var local_8: f32;
var local_9: f32;
var local_10: f32;
var local_11: vec3<f32>;
var local_12: vec3<f32>;
var local_13: vec3<f32>;
var local_14: vec3<f32>;
let _e697 = given.uOwn[4i];
let _e700 = given.uRes[0u];
let _e704 = given.uRes[1u];
let _e706 = smoothstep(0.25f, 0.8f, ((0.5f * _e700) / _e704));
let _e707 = mix(0.06f, 0.2f, _e706);
param_92 = 0.6f;
param_93 = 1f;
param_94 = 1.5f;
param_95 = _e697;
let _e708 = taBy_ff((&param_92), (&param_93), (&param_94), (&param_95));
let _e710 = given.uPad;
let _e713 = given.uDrone;
let _e715 = (_e710 + _e713);
param_96 = -0.12f;
param_97 = 0f;
param_98 = 0.1f;
param_99 = _e697;
let _e717 = taBy_ff((&param_96), (&param_97), (&param_98), (&param_99));
let _e718 = vec2<f32>(_e707, _e717);
let _e719 = (*p_9);
(*p_9) = (((_e719 - _e718) / vec2(_e708)) + _e718);
let _e724 = taPx;
taPx = (_e724 / _e708);
let _e726 = taNight;
let _e728 = (1f - (0.8f * _e726));
param_100 = vec3<f32>(0.3f, 0.38f, 0.6f);
param_101 = vec3<f32>(1f, 0.56f, 0.46f);
param_102 = vec3<f32>(1f, 0.52f, 0.2f);
let _e731 = given.uOwn[0i];
param_103 = _e731;
let _e732 = taBy_f((&param_100), (&param_101), (&param_102), (&param_103));
param_104 = vec3<f32>(0.008f, 0.013f, 0.035f);
param_105 = vec3<f32>(0.035f, 0.075f, 0.19f);
param_106 = vec3<f32>(0.09f, 0.19f, 0.34f);
param_107 = _e731;
let _e733 = taBy_f((&param_104), (&param_105), (&param_106), (&param_107));
param_108 = vec3<f32>(0.02f, 0.035f, 0.08f);
param_109 = vec3<f32>(0.24f, 0.24f, 0.37f);
param_110 = vec3<f32>(0.5f, 0.42f, 0.4f);
param_111 = _e731;
let _e734 = taBy_f((&param_108), (&param_109), (&param_110), (&param_111));
param_112 = vec3<f32>(0.05f, 0.1f, 0.15f);
param_113 = vec3<f32>(0.95f, 0.46f, 0.36f);
param_114 = vec3<f32>(1f, 0.62f, 0.28f);
param_115 = _e731;
let _e735 = taBy_f((&param_112), (&param_113), (&param_114), (&param_115));
let _e738 = given.uOwn[7i];
let _e739 = (_e738 < 0f);
phi_7055_ = _e735;
phi_7054_ = _e734;
phi_7053_ = _e733;
if _e739 {
param_116 = vec3<f32>(0.05f, 0.07f, 0.12f);
param_117 = vec3<f32>(0.4f, 0.52f, 0.68f);
param_118 = vec3<f32>(0.4f, 0.5f, 0.6f);
param_119 = _e731;
let _e740 = taBy_f((&param_116), (&param_117), (&param_118), (&param_119));
let _e743 = vec3(max(-(_e738), 0f));
param_120 = vec3<f32>(0.06f, 0.08f, 0.13f);
param_121 = vec3<f32>(0.72f, 0.78f, 0.84f);
param_122 = vec3<f32>(0.85f, 0.74f, 0.6f);
param_123 = _e731;
let _e745 = taBy_f((&param_120), (&param_121), (&param_122), (&param_123));
param_124 = vec3<f32>(0.1f, 0.1f, 0.1f);
param_125 = vec3<f32>(0.72f, 0.76f, 0.8f);
param_126 = vec3<f32>(0.6f, 0.6f, 0.6f);
param_127 = _e731;
let _e748 = taBy_f((&param_124), (&param_125), (&param_126), (&param_127));
phi_7055_ = mix(_e735, ((_e735 * 0.25f) + _e748), _e743);
phi_7054_ = mix(_e734, _e745, _e743);
phi_7053_ = mix(_e733, _e740, _e743);
}
let _e752 = phi_7055_;
let _e754 = phi_7054_;
let _e756 = phi_7053_;
let _e758 = (*p_9)[1u];
let _e760 = max((_e758 - -0.16f), 0f);
let _e761 = (*p_9);
let _e764 = length(((_e761 - vec2<f32>(-0.8f, -0.16f)) * vec2<f32>(0.7f, 1.6f)));
let _e767 = exp((_e764 * -1.6f));
let _e788 = (*p_9);
param_128 = (_e788 * 66f);
let _e790 = taStars_f((&param_128));
let _e791 = taNight;
let _e798 = given.uOwn[5i];
let _e805 = (*p_9)[0u];
let _e807 = (*p_9)[1u];
param_129 = (_e805 + 0.4f);
param_130 = (((_e807 - -0.16f) * 0.7f) - 0.02f);
let _e811 = taAurora_f((&param_129), (&param_130));
let _e812 = ((((mix(mix(_e756, _e754, vec3(exp((_e760 * -4.5f)))), _e752, vec3((exp((-(_e760) * (8f - (2.5f * _e713)))) * ((0.2f + (0.75f * _e767)) + (0.35f * _e713))))) + (((_e732 * 0.22f) * _e767) * _e728)) + ((_e790 * _e791) * smoothstep(0.02f, 0.25f, _e760))) * (1f - (0.6f * max(-(_e798), 0f)))) + _e811);
phi_7091_ = _e812;
phi_7056_ = 0i;
loop {
let _e814 = phi_7091_;
let _e816 = phi_7056_;
local_7 = _e814;
local_11 = _e814;
if (_e816 < 2i) {
let _e818 = f32(_e816);
let _e821 = (*p_9)[0u];
param_131 = vec2<f32>(((_e821 * (2.2f + (2f * _e818))) + (7f * _e818)), _e818);
let _e828 = noise_f((&param_131));
let _e831 = (*p_9)[0u];
param_132 = vec2<f32>((_e831 * 14f), (_e818 + 4f));
let _e835 = noise_f((&param_132));
let _e845 = (*p_9)[1u];
param_133 = (_e845 - ((-0.16f + ((0.05f - (0.026f * _e818)) * _e828)) + (0.008f * _e835)));
let _e847 = taPx;
param_134 = _e847;
let _e848 = taIn_f((&param_133), (&param_134));
local_6 = mix(_e814, (mix((_e754 * 0.75f), _e812, vec3((0.55f - (0.25f * _e818)))) * mix(1f, 0.8f, _e818)), vec3(_e848));
continue;
} else {
break;
}
continuing {
let _e1761 = local_6;
phi_7091_ = _e1761;
phi_7056_ = (_e816 + 1i);
}
}
let _e1782 = local_11;
phi_7090_ = _e1782;
if (_e738 > 0f) {
let _e1765 = local_7;
phi_7092_ = _e1765;
phi_7057_ = 0i;
loop {
let _e854 = phi_7092_;
let _e856 = phi_7057_;
local_12 = _e854;
if (_e856 < 3i) {
let _e858 = f32(_e856);
let _e859 = (*p_9)[0u];
let _e866 = (*p_9)[1u];
let _e867 = (_e866 - -0.16f);
phi_7153_ = (((_e859 * (2.1f + (0.5f * _e858))) + (5.3f * _e858)) + 1.1f);
phi_7152_ = 0.5f;
phi_7145_ = 0f;
phi_7144_ = 0i;
loop {
let _e869 = phi_7153_;
let _e871 = phi_7152_;
let _e873 = phi_7145_;
let _e875 = phi_7144_;
local_3 = _e873;
local_4 = _e873;
if (_e875 < 4i) {
param_135 = vec2<f32>(_e869, ((_e858 * 7f) + (f32(_e875) * 3f)));
let _e882 = noise_f((&param_135));
local_8 = ((_e869 * 2.17f) + 3f);
local_9 = (_e871 * 0.46f);
local_10 = (_e873 + (_e871 * (1f - abs(((2f * _e882) - 1f)))));
continue;
} else {
break;
}
continuing {
let _e1769 = local_8;
phi_7153_ = _e1769;
let _e1772 = local_9;
phi_7152_ = _e1772;
let _e1775 = local_10;
phi_7145_ = _e1775;
phi_7144_ = (_e875 + 1i);
}
}
let _e895 = local_3;
let _e898 = local_4;
let _e903 = (*p_9)[0u];
let _e907 = pow(abs(((_e903 - _e707) + 0.1f)), 2f);
let _e919 = ((max(_e738, 0f) * (0.13f + ((((0.62f * _e895) * _e898) * (0.95f - (0.24f * _e858))) * (1f - ((0.55f * exp((_e907 * -9f))) * (0.4f + (0.3f * _e858))))))) - _e867);
let _e920 = taPx;
if (_e919 < -(_e920)) {
phi_7158_ = _e854;
continue;
}
let _e923 = (*p_9)[0u];
param_136 = vec2<f32>(((_e923 * 5f) + (_e858 * 3f)), (_e919 * 4f));
let _e929 = noise_f((&param_136));
let _e930 = (*p_9)[0u];
let _e933 = ((_e930 * 9f) + (3f * _e929));
let _e934 = (_e919 * 7f);
let _e937 = ((_e919 * 2f) + _e858);
param_137 = vec2<f32>((_e933 + _e934), _e937);
let _e939 = noise_f((&param_137));
param_138 = vec2<f32>(((_e933 + 0.3f) + _e934), _e937);
let _e946 = noise_f((&param_138));
let _e951 = (*p_9)[0u];
param_139 = vec2<f32>((_e951 * 60f), (_e919 * 24f));
let _e955 = noise_f((&param_139));
let _e959 = smoothstep(-0.14f, 0.2f, ((abs(((2f * _e946) - 1f)) - abs(((2f * _e939) - 1f))) + (0.06f * (_e955 - 0.5f))));
let _e960 = (*p_9)[0u];
param_140 = vec2<f32>(((_e960 * 46f) + (_e919 * 20f)), ((_e867 * 11f) + _e858));
let _e967 = noise_f((&param_140));
let _e969 = (*p_9)[0u];
param_141 = vec2<f32>(((_e969 * 17f) - (_e919 * 9f)), (_e867 * 7f));
let _e975 = noise_f((&param_141));
let _e1008 = (0.27f * _e858);
let _e1011 = max(_e867, 0f);
param_142 = -(_e919);
let _e1019 = taPx;
param_143 = _e1019;
let _e1020 = taIn_f((&param_142), (&param_143));
phi_7158_ = mix(_e854, mix(mix(mix(mix((_e754 * 0.38f), (_e756 * 0.5f), vec3<f32>(0.5f, 0.5f, 0.5f)), (mix(_e754, ((_e752 * 1.1f) + vec3<f32>(0.06f, 0.06f, 0.06f)), vec3<f32>(0.55f, 0.55f, 0.55f)) + ((_e732 * 0.3f) * _e728)), vec3(_e959)), (((_e754 * 0.12f) + vec3<f32>(0.012f, 0.012f, 0.012f)) * (0.7f + (0.9f * _e959))), vec3((smoothstep(0.5f, 0.72f, (((((0.55f * _e967) + (0.45f * _e975)) + (0.16f * (0.5f - _e959))) - (0.3f * exp((_e919 * -12f)))) + 0.05f)) * 0.85f))), mix(_e754, _e752, vec3<f32>(0.5f, 0.5f, 0.5f)), vec3(((0.62f - _e1008) + ((0.38f + _e1008) * exp((_e1011 * -26f)))))), vec3(_e1020));
continue;
} else {
break;
}
continuing {
let _e1024 = phi_7158_;
phi_7092_ = _e1024;
phi_7057_ = (_e856 + 1i);
}
}
let _e1784 = local_12;
phi_7090_ = _e1784;
}
let _e1027 = phi_7090_;
param_144 = vec3<f32>(0.03f, 0.045f, 0.09f);
param_145 = vec3<f32>(0.21f, 0.25f, 0.41f);
param_146 = vec3<f32>(0.27f, 0.24f, 0.34f);
param_147 = _e731;
let _e1028 = taBy_f((&param_144), (&param_145), (&param_146), (&param_147));
param_148 = vec3<f32>(0.1f, 0.14f, 0.24f);
param_149 = vec3<f32>(0.86f, 0.54f, 0.5f);
param_150 = vec3<f32>(1f, 0.68f, 0.42f);
param_151 = _e731;
let _e1029 = taBy_f((&param_148), (&param_149), (&param_150), (&param_151));
phi_7065_ = _e1029;
phi_7062_ = _e1028;
if _e739 {
let _e1034 = vec3(max(-(_e738), 0f));
phi_7065_ = mix(_e1029, ((_e1029 * 0.3f) + vec3<f32>(0.7f, 0.7f, 0.7f)), _e1034);
phi_7062_ = mix(_e1028, ((_e1028 * 0.6f) + vec3<f32>(0.36f, 0.36f, 0.36f)), _e1034);
}
let _e1040 = phi_7065_;
let _e1042 = phi_7062_;
let _e1043 = (*p_9)[1u];
phi_7088_ = _e1027;
if (_e1043 < -0.16f) {
let _e1045 = (*p_9)[1u];
let _e1047 = (-0.156f - _e1045);
let _e1048 = (0.12f / _e1047);
let _e1049 = (*p_9)[0u];
param_152 = 0.35f;
let _e1054 = rot_f((&param_152));
let _e1055 = (_e1054 * vec2<f32>(((_e1049 * _e1048) * 2.2f), (0.192f / _e1047)));
param_153 = 0.4f;
param_154 = 2.6f;
param_155 = _e1048;
let _e1056 = taOff_f((&param_153), (&param_154), (&param_155));
param_156 = (_e1055 * vec2<f32>(1.2f, 7.5f));
param_157 = _e1056;
let _e1058 = taFbm_f((&param_156), (&param_157));
param_158 = ((_e1055 + vec2<f32>(-0.11f, 0.035f)) * vec2<f32>(1.2f, 7.5f));
param_159 = _e1056;
let _e1061 = taFbm_f((&param_158), (&param_159));
let _e1067 = (_e1055 * vec2<f32>(4f, 27f));
let _e1068 = (_e1055 * vec2<f32>(9f, 80f));
let _e1073 = (*p_9)[0u];
let _e1075 = (((0.3f + (0.3f * (clamp(((_e1058 - _e1061) * 4f), -1f, 1f) * mix(0.35f, 1f, _e1056)))) + (0.34f * _e767)) - (0.12f * _e1073));
phi_7058_ = _e1075;
if (_e1056 > 0f) {
let _e1078 = given.uTexture;
param_160 = _e1067;
let _e1082 = noise_f((&param_160));
param_161 = (_e1067 + vec2<f32>(-0.2f, 0.35f));
let _e1084 = noise_f((&param_161));
phi_7058_ = (_e1075 + (((0.55f + (0.6f * _e1078)) * _e1056) * (_e1082 - _e1084)));
}
let _e1089 = phi_7058_;
phi_7059_ = _e1089;
if (_e1048 < 1.1f) {
param_162 = 0.4f;
param_163 = 1.1f;
param_164 = _e1048;
let _e1091 = taOff_f((&param_162), (&param_163), (&param_164));
param_165 = _e1068;
let _e1093 = noise_f((&param_165));
param_166 = (_e1068 + vec2<f32>(-0.2f, 0.35f));
let _e1095 = noise_f((&param_166));
phi_7059_ = (_e1089 + ((0.5f * _e1091) * (_e1093 - _e1095)));
}
let _e1100 = phi_7059_;
let _e1101 = clamp(_e1100, 0f, 1f);
let _e1115 = given.uOwn[1i];
let _e1122 = mix(mix(_e1042, _e1040, vec3(_e1101)), ((mix(vec3<f32>(0.07f, 0.055f, 0.06f), vec3<f32>(0.4f, 0.24f, 0.16f), vec3(((_e1101 * _e1101) + (0.25f * _e1058)))) * mix(vec3<f32>(1f, 1f, 1f), (_e732 * 1.3f), vec3<f32>(0.4f, 0.4f, 0.4f))) * _e728), vec3((max(-(_e1115), 0f) * smoothstep(0.15f, 0.4f, (_e1058 + 0.2f)))));
let _e1123 = (*p_9)[0u];
let _e1127 = (*p_9)[1u];
param_167 = vec2<f32>(clamp((0.5f + (_e1123 * 0.58823526f)), 0f, 1f), clamp(((-0.16f - _e1127) * 2.9411764f), 0f, 1f));
let _e1132 = piece_f((&param_167));
m = _e1132;
let _e1135 = m[3u];
let _e1138 = (_e1132.xyz / vec3(max(_e1135, 0.05f)));
let _e1144 = m[3u];
let _e1148 = given.uEnergy;
let _e1157 = (*p_9)[1u];
phi_7088_ = mix(mix(_e1122, ((_e1122 * (vec3<f32>(0.35f, 0.35f, 0.35f) + (_e1138 * 1.2f))) + (_e1138 * 0.06f)), vec3((clamp((_e1144 * 1.6f), 0f, 1f) * (0.5f + (0.45f * _e1148))))), ((_e752 * 0.75f) + (_e754 * 0.2f)), vec3(exp(((_e1157 - -0.16f) * 26f))));
}
let _e1165 = phi_7088_;
taSunA = -0.95f;
taSun = (_e732 * 1.5f);
taUp = ((_e756 * 0.8f) + (_e754 * 0.75f));
taDown = mix(_e1042, _e1040, vec3<f32>(0.3f, 0.3f, 0.3f));
taBack = ((_e732 * 0.24f) * _e728);
let _e1173 = (*p_9);
let _e1179 = given.uOwn[6i];
param_168 = _e1165;
param_169 = (_e1173 - vec2<f32>((_e707 - 0.15f), 0f));
param_170 = 0.02f;
param_171 = (-0.75f - (0.3f * max(_e1179, 0f)));
taFleet_f((&param_168), (&param_169), (&param_170), (&param_171));
let _e1183 = param_168;
param_172 = 0.78f;
param_173 = 1f;
param_174 = 2f;
let _e1186 = given.uOwn[2i];
param_175 = _e1186;
let _e1187 = taBy_ff((&param_172), (&param_173), (&param_174), (&param_175));
let _e1188 = (0.142f * _e1187);
param_176 = 0.1f;
param_177 = 0.272f;
param_178 = 0.22f;
param_179 = _e1186;
let _e1189 = taBy_ff((&param_176), (&param_177), (&param_178), (&param_179));
let _e1190 = taSlack;
let _e1193 = taFull;
let _e1195 = ((1.9f + (0.2f * _e1190)) - (0.5f * _e1193));
param_180 = 1.6f;
param_181 = 1.25f;
param_182 = 0.9f;
param_183 = _e1186;
let _e1196 = taBy_ff((&param_180), (&param_181), (&param_182), (&param_183));
taTall = _e1196;
let _e1199 = taSlack;
let _e1202 = taFull;
let _e1205 = clamp((((0.06f + (_e715 * 0.06f)) - (0.2f * _e1199)) + (0.8f * _e1202)), 0f, 1f);
let _e1208 = taSlack;
let _e1211 = taFull;
let _e1214 = clamp((((0.85f - (_e715 * 0.125f)) + (0.2f * _e1208)) - (0.5f * _e1211)), 0f, 1f);
phi_7106_ = _e1205;
phi_7105_ = _e1214;
phi_7102_ = _e1195;
phi_7100_ = _e1188;
phi_7098_ = _e1189;
if (_e1179 > 0f) {
let _e1221 = taTall;
taTall = mix(_e1221, 0.68f, _e1179);
phi_7106_ = mix(_e1205, 1f, _e1179);
phi_7105_ = (_e1214 * (1f - (0.85f * _e1179)));
phi_7102_ = mix(_e1195, 0.85f, _e1179);
phi_7100_ = (_e1188 * (1f + (0.6f * _e1179)));
phi_7098_ = (_e1189 - (0.07f * _e1179));
}
let _e1229 = phi_7106_;
let _e1231 = phi_7105_;
let _e1233 = phi_7102_;
let _e1235 = phi_7100_;
let _e1237 = phi_7098_;
let _e1239 = given.uHits;
let _e1240 = mix(1.2f, -1.2f, _e1239);
let _e1242 = given.uTime;
let _e1247 = given.uPhrase;
let _e1254 = (*p_9)[0u];
param_184 = vec2<f32>((_e1254 * 5f), 1f);
let _e1257 = noise_f((&param_184));
let _e1260 = (_e707 - 0.085f);
let _e1261 = (*p_9)[0u];
let _e1265 = (-0.29f + ((0.018f * (_e1257 - 0.5f)) * smoothstep(0f, 0.2f, (_e1260 - _e1261))));
let _e1266 = (*p_9)[1u];
let _e1268 = ((_e1266 - _e1265) + 0.02f);
let _e1275 = (*p_9)[0u];
param_185 = (_e707 - 0.05f);
param_186 = (_e707 + 0.28f);
let _e1280 = (*p_9)[0u];
param_187 = _e1280;
let _e1281 = taOff_f((&param_185), (&param_186), (&param_187));
let _e1285 = -(_e1179);
let _e1287 = (1f - max(_e1285, 0f));
let _e1290 = mix(_e1183, (_e1042 * 0.5f), vec3(((0.75f * ((exp(((_e1268 * -62.499996f) * (_e1268 * 62.499996f))) * smoothstep((_e707 - 0.75f), (_e707 + -0.67f), _e1275)) * _e1281)) * _e1287)));
let _e1291 = (*p_9)[1u];
if (_e1291 > -0.205f) {
let _e1293 = (*p_9)[1u];
let _e1295 = taSlack;
let _e1299 = clamp(((_e1293 - -0.205f) / (0.34f - (0.16f * _e1295))), 0f, 1f);
let _e1302 = (1f - _e1299);
let _e1305 = taFull;
let _e1309 = taSlack;
let _e1324 = (_e707 + ((((((16f * _e1299) * _e1299) * _e1302) * _e1302) * (1f - (0.75f * _e1305))) * (((0.04f * (1f - (0.3f * _e1309))) * sin(((6.2831855f * _e1299) + 0.4f))) + (((0.018f * sin((_e1242 * 0.23f))) + ((0.05f * _e1247) * sin((_e1242 * 0.55f)))) * sin(((4f * _e1299) + (0.3f * _e1242)))))));
let _e1325 = (*p_9)[1u];
let _e1327 = ((_e1325 - _e1237) / _e1235);
let _e1328 = (*p_9)[1u];
param_188 = _e1327;
param_189 = _e1233;
param_190 = _e1229;
let _e1330 = taPear_f((&param_188), (&param_189), (&param_190));
param_191 = (_e1327 + 0.02f);
param_192 = _e1233;
param_193 = _e1229;
let _e1332 = taPear_f((&param_191), (&param_192), (&param_193));
param_194 = (_e1327 - 0.02f);
param_195 = _e1233;
param_196 = _e1229;
let _e1334 = taPear_f((&param_194), (&param_195), (&param_196));
let _e1335 = (_e1332 - _e1334);
let _e1336 = (_e1335 * 25f);
param_197 = (-0.205f - _e1328);
let _e1337 = taWide_f((&param_197));
param_198 = 0f;
param_199 = 0.95f;
param_200 = (_e1327 + (_e1233 * 0.5f));
let _e1340 = taOff_f((&param_198), (&param_199), (&param_200));
let _e1342 = (*p_9)[1u];
let _e1344 = (_e1242 * 0.03f);
param_201 = vec2<f32>((_e1342 * 17f), (3f + _e1344));
let _e1347 = noise_f((&param_201));
let _e1349 = (*p_9)[1u];
param_202 = vec2<f32>((_e1349 * 14f), (17f - _e1344));
let _e1353 = noise_f((&param_202));
param_203 = (-(_e1330) * _e1235);
param_204 = -((_e1337 * _e1340));
param_205 = 0.012f;
let _e1358 = smin_f((&param_203), (&param_204), (&param_205));
let _e1360 = taTall;
let _e1363 = (-(_e1358) * step(0f, (_e1360 - _e1327)));
let _e1365 = (*p_9)[0u];
param_206 = -0.4f;
param_207 = 0.5f;
param_208 = _e1327;
let _e1372 = taOff_f((&param_206), (&param_207), (&param_208));
let _e1375 = (_e1363 * (1f + (((_e1231 * 0.3f) * mix((_e1347 - 0.5f), (_e1353 - 0.5f), smoothstep(-1f, 1f, ((_e1365 - _e1324) / max(_e1363, 0.002f))))) * _e1372)));
let _e1376 = (*p_9)[0u];
let _e1385 = clamp(((_e1335 * -25f) / sqrt((1f + (_e1336 * _e1336)))), -0.97f, 0.97f);
let _e1386 = (*p_9)[0u];
param_209 = ((abs((_e1386 - _e1324)) - _e1375) * sqrt((1f - (_e1385 * _e1385))));
let _e1394 = taPx;
param_210 = _e1394;
let _e1395 = taIn_f((&param_209), (&param_210));
let _e1400 = taTall;
let _e1402 = ((_e1327 + _e1233) / (_e1233 + _e1400));
param_211 = 0.25f;
param_212 = 0.75f;
param_213 = _e1402;
let _e1403 = taOff_f((&param_211), (&param_212), (&param_213));
param_214 = _e1290;
param_215 = ((_e1376 - _e1324) / max(_e1375, 0.001f));
param_216 = _e1402;
param_217 = _e1375;
param_218 = _e1385;
param_219 = (_e1231 * mix(0.12f, 1f, _e1403));
param_220 = ((_e1395 * step(0.0004f, _e1375)) * _e1287);
param_221 = _e1240;
taFilm_f((&param_214), (&param_215), (&param_216), (&param_217), (&param_218), (&param_219), (&param_220), (&param_221));
let _e1406 = param_214;
phi_7109_ = _e1406;
} else {
let _e1407 = (*p_9);
let _e1409 = (_e1407 - vec2<f32>(_e1260, -0.205f));
o_1 = _e1409;
let _e1411 = o_1[0u];
if (_e1411 > 0f) {
let _e1414 = o_1[1u];
let _e1416 = o_1[0u];
phi_7096_ = (length(_e1409) - 0.085f);
phi_7095_ = (atan2(-(_e1414), (_e1416 + 0.00001f)) * 0.085f);
} else {
let _e1422 = (*p_9)[1u];
let _e1424 = o_1[0u];
phi_7096_ = (_e1265 - _e1422);
phi_7095_ = (0.133518f - _e1424);
}
let _e1427 = phi_7096_;
let _e1429 = phi_7095_;
param_222 = _e1429;
let _e1430 = taWide_f((&param_222));
let _e1437 = (*p_9)[0u];
let _e1439 = ((_e1430 * (1f + (0.3f * smoothstep(0.1f, 0.3f, _e1429)))) * smoothstep((_e707 - 0.73f), (_e707 + -0.66f), _e1437));
param_223 = (abs(_e1427) - _e1439);
let _e1442 = taPx;
param_224 = _e1442;
let _e1443 = taIn_f((&param_223), (&param_224));
let _e1450 = taTall;
let _e1453 = taTall;
param_225 = _e1290;
param_226 = (_e1427 / max(_e1439, 0.001f));
param_227 = (((((-0.205f - _e1237) / _e1235) + _e1233) / (_e1233 + _e1450)) - ((_e1429 / (_e1235 * (_e1233 + _e1453))) * 0.5f));
param_228 = _e1439;
param_229 = 0f;
param_230 = _e1231;
param_231 = ((_e1443 * step(0.0008f, _e1439)) * _e1287);
param_232 = _e1240;
taFilm_f((&param_225), (&param_226), (&param_227), (&param_228), (&param_229), (&param_230), (&param_231), (&param_232));
let _e1461 = param_225;
phi_7109_ = _e1461;
}
let _e1463 = phi_7109_;
phi_7110_ = _e1463;
if (_e1179 < 0f) {
param_233 = _e1463;
let _e1471 = (*p_9);
param_234 = _e1471;
param_235 = vec2<f32>(mix(_e707, (_e707 + -0.30000004f), _e1285), (_e1237 - 0.06f));
param_236 = (_e1235 * 1.5f);
param_237 = vec2<f32>((_e707 - 0.72f), -0.26999998f);
taBunch_f((&param_233), (&param_234), (&param_235), (&param_236), (&param_237));
let _e1472 = param_233;
phi_7110_ = _e1472;
}
let _e1474 = phi_7110_;
let _e1475 = (*p_9);
let _e1478 = (_e1475 - vec2<f32>((_e707 - 0.725f), -0.28399998f));
bp = _e1478;
let _e1482 = bp[0u];
let _e1486 = bp[0u];
let _e1490 = bp[1u];
param_238 = max((abs(_e1486) - 0.012f), (abs(_e1490) - 0.012f));
let _e1494 = taPx;
param_239 = _e1494;
let _e1495 = taIn_f((&param_238), (&param_239));
let _e1499 = bp[0u];
let _e1502 = bp[1u];
param_240 = max((abs(_e1499) - 0.0012f), (abs((_e1502 - 0.024f)) - 0.014f));
let _e1507 = taPx;
param_241 = _e1507;
let _e1508 = taIn_f((&param_240), (&param_241));
let _e1515 = (0.65f + (0.35f * sin((_e1242 * 0.8f))));
let _e1516 = length((_e1478 - vec2<f32>(0f, 0.04f)));
param_242 = (_e1516 - 0.0042f);
let _e1521 = taPx;
param_243 = _e1521;
let _e1522 = taIn_f((&param_242), (&param_243));
let _e1532 = length(((_e1478 * vec2<f32>(1f, 3f)) + vec2<f32>(0f, 0.06f)));
let _e1540 = given.uMic;
let _e1546 = given.uKind[4i];
let _e1551 = length(_e1478);
let _e1556 = length((_e1478 * vec2<f32>(1f, 2f)));
let _e1563 = ((mix(mix(mix(_e1474, mix((_e1042 * 0.35f), (_e732 * 0.7f), vec3(step(_e1482, -0.006f))), vec3(_e1495)), (_e1042 * 0.4f), vec3(_e1508)), (vec3<f32>(1f, 0.12f, 0.06f) * (0.7f + (0.8f * _e1515))), vec3(_e1522)) + (((vec3<f32>(1f, 0.1f, 0.05f) * _e1515) * ((0.5f * exp((_e1516 * -60f))) + (0.13f * exp((_e1532 * -18f))))) * (1f + _e1540))) + (((((_e1546 * 0.7f) + vec3<f32>(0.5f, 0.5f, 0.5f)) * _e1239) * _e1239) * (exp((_e1551 * -34f)) + (0.35f * exp((_e1556 * -8f))))));
phi_7116_ = _e1563;
if _e739 {
let _e1571 = length((_e1478 * vec2<f32>(0.2f, 1.6f)));
phi_7116_ = mix(_e1563, (_e1546 * _e1546), vec3(clamp(((max(-(_e738), 0f) * _e1239) * (exp((_e1551 * -14f)) + (0.8f * exp((_e1571 * -8f))))), 0f, 1f)));
}
let _e1582 = phi_7116_;
phi_7115_ = _e1582;
phi_7114_ = 0i;
loop {
let _e1584 = phi_7115_;
let _e1586 = phi_7114_;
local_5 = _e1584;
local_14 = _e1584;
if (_e1586 < 3i) {
if (_e1586 == 0i) {
phi_7135_ = (_e707 - 0.77000004f);
} else {
if (_e1586 == 1i) {
phi_7134_ = (_e707 + -0.65500003f);
} else {
phi_7134_ = (_e707 - 0.16f);
}
let _e1595 = phi_7134_;
phi_7135_ = _e1595;
}
let _e1597 = phi_7135_;
let _e1601 = (*p_9);
let _e1602 = (_e1601 - vec2<f32>(_e1597, (-0.306f - (0.008f * f32(_e1586)))));
d_1 = _e1602;
let _e1604 = d_1[0u];
let _e1606 = d_1[1u];
let _e1618 = d_1[0u];
let _e1623 = d_1[1u];
let _e1630 = taPx;
param_244 = (length(vec2<f32>(max((abs((_e1618 - 0.024f)) - 0.022f), 0f), ((_e1623 + 0.001f) * 1.6f))) - 0.002f);
param_245 = (2f * _e1630);
let _e1632 = taIn_f((&param_244), (&param_245));
param_246 = -0.003f;
param_247 = 0f;
let _e1637 = d_1[0u];
param_248 = _e1637;
let _e1638 = taOff_f((&param_246), (&param_247), (&param_248));
param_249 = min((length(vec2<f32>(_e1604, max((abs((_e1606 - 0.009f)) - 0.007f), 0f))) - 0.0036f), (length((_e1602 - vec2<f32>(0f, 0.0215f))) - 0.003f));
let _e1641 = taPx;
param_250 = _e1641;
let _e1642 = taIn_f((&param_249), (&param_250));
local_13 = mix(mix(_e1584, (_e1042 * 0.55f), vec3((0.6f * _e1632))), mix(vec3<f32>(0.03f, 0.03f, 0.05f), (_e732 * 0.8f), vec3(_e1638)), vec3(_e1642));
continue;
} else {
break;
}
continuing {
let _e1802 = local_13;
phi_7115_ = _e1802;
phi_7114_ = (_e1586 + 1i);
}
}
let _e1646 = (*p_9)[0u];
let _e1648 = ((_e1646 - _e707) * 8.333334f);
let _e1649 = floor(_e1648);
let _e1653 = (*p_9)[1u];
let _e1656 = vec2<f32>((((_e1648 - _e1649) - 0.5f) * 0.12f), (_e1653 + 0.345f));
let _e1809 = local_14;
phi_7117_ = _e1809;
if ((_e1649 < 3f) && (_e1649 > -6f)) {
let _e1661 = dot((_e1656 * vec2<f32>(1f, 1.4f)), _e1656);
let _e1667 = given.uKeys;
let _e1679 = local_5;
phi_7117_ = (_e1679 + ((vec3<f32>(1f, 0.75f, 0.4f) * exp((_e1661 * -22000f))) * (0.06f + ((1.6f * _e1667) * (0.5f + (0.5f * sin(((_e1242 * 1.7f) + (_e1649 * 2.1f)))))))));
}
let _e1682 = phi_7117_;
param_251 = 0.012f;
param_252 = 0.036f;
param_253 = 0.1f;
let _e1685 = given.uOwn[1i];
param_254 = _e1685;
let _e1686 = taBy_ff((&param_251), (&param_252), (&param_253), (&param_254));
param_255 = 0f;
param_256 = -0.004f;
param_257 = -0.06f;
param_258 = _e1685;
let _e1687 = taBy_ff((&param_255), (&param_256), (&param_257), (&param_258));
let _e1689 = (*p_9)[1u];
let _e1691 = ((_e1689 - (-0.16f + _e1687)) / _e1686);
let _e1694 = exp((-(_e1691) * _e1691));
phi_7133_ = _e1682;
if (_e1694 > 0.01f) {
let _e1696 = (*p_9)[0u];
let _e1700 = (*p_9)[1u];
param_259 = vec2<f32>(((_e1696 * 2.2f) + (0.012f * _e1242)), ((_e1700 * 9f) - (0.006f * _e1242)));
param_260 = 1f;
let _e1705 = taFbm_f((&param_259), (&param_260));
let _e1708 = given.uSpace;
param_261 = 0.3f;
param_262 = 0.95f;
param_263 = 1.2f;
param_264 = _e1685;
let _e1721 = taBy_ff((&param_261), (&param_262), (&param_263), (&param_264));
phi_7133_ = mix(_e1682, ((mix(_e754, _e752, vec3((0.4f + (0.4f * _e767)))) * 1.15f) + vec3((0.07f * _e728))), vec3(clamp(((_e1694 * smoothstep(0.2f, 0.75f, ((_e1705 + 0.1f) + (0.1f * _e1708)))) * _e1721), 0f, 1f)));
}
let _e1727 = phi_7133_;
let _e1728 = (*p_9);
let _e1732 = (_e1728 - vec2<f32>(((-0.66f * _e706) - 0.12f), -0.144f));
let _e1733 = length(_e1732);
let _e1735 = given.uCue;
let _e1736 = taRed;
let _e1745 = length((_e1732 * vec2<f32>(0.5f, 1.5f)));
param_265 = ((_e1727 + (((_e732 * (_e1735 + (0.75f * _e1736))) * ((1.6f * exp((_e1733 * -34f))) + (0.5f * exp((_e1745 * -6f))))) * vec3<f32>(1f, 0.9f, 0.75f))) * 1.45f);
let _e1755 = screenOf_f((&param_265));
return _e1755;
}
fn taBalloon_f(col_3: ptr<function, vec3<f32>>, q_4: ptr<function, vec2<f32>>, size_1: ptr<function, f32>, len_1: ptr<function, f32>, fill_1: ptr<function, f32>, loose_1: ptr<function, f32>, lean: ptr<function, f32>, glintAt_1: ptr<function, f32>) {
var param_266: f32;
var param_267: f32;
var param_268: f32;
var param_269: f32;
var param_270: f32;
var param_271: f32;
var param_272: f32;
var param_273: f32;
var param_274: f32;
var param_275: f32;
var param_276: f32;
var param_277: f32;
var param_278: f32;
var param_279: f32;
var param_280: f32;
var param_281: vec2<f32>;
var param_282: vec2<f32>;
var param_283: f32;
var param_284: f32;
var param_285: f32;
var param_286: f32;
var param_287: f32;
var param_288: f32;
var param_289: f32;
var param_290: f32;
var param_291: vec3<f32>;
var param_292: f32;
var param_293: f32;
var param_294: f32;
var param_295: f32;
var param_296: f32;
var param_297: f32;
var param_298: f32;
var phi_2176_: bool;
var phi_2185_: bool;
let _e558 = (*q_4)[1u];
let _e559 = taTall;
let _e560 = (_e558 > _e559);
phi_2176_ = _e560;
if !(_e560) {
let _e562 = (*q_4)[1u];
let _e563 = (*len_1);
phi_2176_ = (_e562 < (-0.05f - _e563));
}
let _e568 = phi_2176_;
phi_2185_ = _e568;
if !(_e568) {
let _e571 = (*q_4)[0u];
phi_2185_ = (abs(_e571) > 1.35f);
}
let _e575 = phi_2185_;
if _e575 {
return;
}
let _e576 = (*q_4)[1u];
let _e577 = (*len_1);
let _e579 = (*len_1);
let _e580 = taTall;
let _e583 = clamp(((_e576 + _e577) / (_e579 + _e580)), 0f, 1f);
param_266 = -0.5f;
param_267 = 0.1f;
let _e584 = (*q_4)[1u];
param_268 = _e584;
let _e585 = taOff_f((&param_266), (&param_267), (&param_268));
let _e587 = (*q_4)[0u];
let _e588 = (*lean);
let _e590 = (*len_1);
let _e592 = (*len_1);
param_269 = -(_e590);
param_270 = (-0.8f * _e592);
let _e594 = (*q_4)[1u];
param_271 = _e594;
let _e595 = taOff_f((&param_269), (&param_270), (&param_271));
let _e599 = (*q_4)[1u];
let _e602 = given.uTime;
let _e609 = (_e587 - (((_e588 * _e585) * (1f - (0.8f * _e595))) * (1f + (0.6f * sin(((_e599 * 3f) + (0.15f * _e602)))))));
let _e610 = (*q_4)[1u];
param_272 = _e610;
let _e611 = (*len_1);
param_273 = _e611;
let _e612 = (*fill_1);
param_274 = _e612;
let _e613 = taPear_f((&param_272), (&param_273), (&param_274));
let _e614 = (*q_4)[1u];
param_275 = (_e614 + 0.02f);
let _e616 = (*len_1);
param_276 = _e616;
let _e617 = (*fill_1);
param_277 = _e617;
let _e618 = taPear_f((&param_275), (&param_276), (&param_277));
let _e619 = (*q_4)[1u];
param_278 = (_e619 - 0.02f);
let _e621 = (*len_1);
param_279 = _e621;
let _e622 = (*fill_1);
param_280 = _e622;
let _e623 = taPear_f((&param_278), (&param_279), (&param_280));
let _e624 = (_e618 - _e623);
let _e625 = (_e624 * 25f);
let _e627 = (_e602 * 0.03f);
param_281 = vec2<f32>((_e583 * 9f), (3f + _e627));
let _e630 = noise_f((&param_281));
param_282 = vec2<f32>((_e583 * 7f), (17f - _e627));
let _e635 = noise_f((&param_282));
let _e637 = (*loose_1);
param_283 = 0.35f;
param_284 = 0.7f;
param_285 = _e583;
let _e645 = taOff_f((&param_283), (&param_284), (&param_285));
let _e650 = (_e613 * (1f + (((_e637 * (0.5f * mix((_e630 + -0.4f), (_e635 - 0.54f), smoothstep(-1f, 1f, (_e609 / _e613))))) * _e645) * smoothstep(0f, 0.1f, _e583))));
let _e654 = (1f / sqrt((1f + (_e625 * _e625))));
let _e658 = taPx;
let _e659 = (*size_1);
param_286 = ((abs(_e609) - _e650) * _e654);
param_287 = (_e658 / _e659);
let _e661 = taIn_f((&param_286), (&param_287));
let _e664 = given.uOwn[6i];
let _e669 = given.uOwn[7i];
let _e674 = (*loose_1);
param_288 = 0.25f;
param_289 = 0.75f;
param_290 = _e583;
let _e675 = taOff_f((&param_288), (&param_289), (&param_290));
let _e680 = (*size_1);
let _e685 = (*col_3);
param_291 = _e685;
param_292 = (_e609 / max(_e650, 0.004f));
param_293 = _e583;
param_294 = (_e650 * _e680);
param_295 = clamp(((_e624 * -25f) * _e654), -0.97f, 0.97f);
param_296 = (_e674 * mix(0.12f, 1f, _e675));
param_297 = (_e661 * (1f - max(max(-(_e664), 0f), max(_e669, 0f))));
let _e686 = (*glintAt_1);
param_298 = _e686;
taFilm_f((&param_291), (&param_292), (&param_293), (&param_294), (&param_295), (&param_296), (&param_297), (&param_298));
let _e687 = param_291;
(*col_3) = _e687;
return;
}
fn taCrown_f(col_4: ptr<function, vec3<f32>>, q_5: ptr<function, vec2<f32>>, size_2: ptr<function, f32>, glint: ptr<function, f32>) {
var param_299: vec2<f32>;
var param_300: vec2<f32>;
var param_301: f32;
var param_302: f32;
var param_303: f32;
var param_304: vec2<f32>;
var param_305: f32;
var param_306: f32;
var param_307: f32;
var param_308: f32;
var param_309: f32;
var param_310: f32;
var param_311: f32;
var param_312: f32;
var param_313: f32;
var param_314: f32;
var param_315: f32;
var param_316: f32;
var param_317: f32;
var param_318: f32;
var param_319: f32;
var param_320: f32;
var param_321: f32;
var param_322: f32;
var phi_6987_: vec3<f32>;
let _e544 = (*q_5);
let _e545 = length(_e544);
let _e547 = (*q_5)[1u];
let _e549 = (*q_5)[0u];
let _e553 = given.uTime;
let _e555 = (atan2(_e547, (_e549 + 0.000001f)) + (0.02f * _e553));
let _e558 = given.uOwn[7i];
if (_e545 > 1.1f) {
return;
}
let _e562 = (_e555 * 3.8197184f);
let _e564 = (fract(_e562) - 0.5f);
let _e565 = taPx;
let _e567 = (*size_2);
let _e571 = ((_e565 * 24f) / ((6.2831855f * _e567) * max(_e545, 0.03f)));
let _e572 = floor(_e562);
let _e576 = (_e572 - (floor((_e572 / 24f)) * 24f));
let _e577 = taFull;
let _e582 = vec2<f32>(cos(_e555), sin(_e555));
param_299 = ((_e582 * 3f) + vec2<f32>(4f, 4f));
let _e585 = noise_f((&param_299));
param_300 = (_e582 * 7f);
let _e587 = noise_f((&param_300));
let _e599 = sqrt(max((1f - (_e545 * _e545)), 0f));
param_301 = 0.3f;
param_302 = 1f;
param_303 = _e571;
let _e600 = taOff_f((&param_301), (&param_302), (&param_303));
param_304 = ((_e582 * 4f) + vec2((_e545 * 2f)));
let _e605 = noise_f((&param_304));
let _e607 = taFull;
let _e622 = (((((1f - (0.7f * _e607)) * _e545) * sin(((_e555 * 11.999999f) + (9f * (_e605 - 0.5f))))) * 0.5f) + (((_e564 * 1.6f) * _e600) * sqrt(_e545)));
let _e623 = (*q_5);
let _e624 = (*q_5)[1u];
let _e626 = (*q_5)[0u];
let _e630 = (_e623 + ((vec2<f32>(-(_e624), _e626) * _e622) * 0.8f));
let _e635 = normalize(vec3<f32>(_e630.x, _e630.y, (_e599 + 0.25f)));
let _e636 = taDark;
let _e639 = taGold;
let _e641 = mix(mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(0.1f, 0.095f, 0.12f), vec3(_e636)), vec3<f32>(1.1f, 0.68f, 0.22f), vec3(_e639));
let _e644 = given.uOwn[6i];
phi_6987_ = _e641;
if (_e644 > 0f) {
param_305 = _e562;
param_306 = (_e571 * 1.5f);
param_307 = 24f;
let _e647 = taDye_f((&param_305), (&param_306), (&param_307));
phi_6987_ = mix(_e641, _e647, vec3(_e644));
}
let _e651 = phi_6987_;
let _e653 = clamp(dot(_e635, vec3<f32>(0.75f, 0.3f, 0.5f)), 0f, 1f);
let _e657 = given.uTone;
let _e663 = (_e576 - (floor((_e576 / 16f)) * 16f));
let _e667 = given.uBands[i32(_e663)];
let _e669 = abs(_e564);
param_308 = (0.4f - _e571);
param_309 = 0.5f;
param_310 = _e669;
let _e670 = taOff_f((&param_308), (&param_309), (&param_310));
let _e673 = taUp;
let _e674 = taDown;
let _e677 = taSun;
param_311 = (_e663 * 0.25f);
let _e683 = kindColour_f((&param_311));
let _e687 = given.uEnergy;
let _e691 = taBack;
let _e693 = given.uPad;
param_312 = 0f;
param_313 = (0.03f + _e571);
param_314 = (0.5f - _e669);
let _e699 = taOff_f((&param_312), (&param_313), (&param_314));
let _e702 = ((_e699 * _e600) * smoothstep(0.06f, 0.2f, _e545));
let _e703 = (_e599 + 0.12f);
param_315 = 0.085f;
param_316 = 0.095f;
param_317 = _e545;
let _e719 = taOff_f((&param_315), (&param_316), (&param_317));
let _e721 = max(clamp(((((0.2f + (0.06f / _e703)) + (0.45f * _e702)) + ((0.3f * _e653) * _e545)) + ((0.55f * smoothstep(0f, 0.5f, (abs(_e622) - 0.2f))) * _e545)), 0f, 1f), (0.85f * _e719));
let _e723 = taDark;
let _e724 = taGold;
param_318 = 0.004f;
param_319 = 0.02f;
param_320 = abs((_e545 - 0.1f));
let _e732 = taOff_f((&param_318), (&param_319), (&param_320));
let _e736 = (*glint);
let _e737 = (_e545 - _e736);
let _e738 = (*col_4);
let _e741 = taSun;
let _e748 = given.uKind[4i];
let _e750 = given.uHits;
let _e761 = (*col_4);
let _e763 = taPx;
let _e764 = (*size_2);
param_321 = (_e545 - ((1f - ((0.03f * (1f - _e577)) * (_e585 + _e587))) - (0.015f * (1f - ((4f * _e564) * _e564)))));
param_322 = (_e763 / _e764);
let _e766 = taIn_f((&param_321), (&param_322));
(*col_4) = mix(_e761, mix((mix(_e738, ((((((_e673 + (_e674 * 0.4f)) + (_e677 * (0.12f + (0.8f * _e653)))) + (((_e683 * ((_e667 * _e670) * _e600)) * 0.5f) * (0.3f + _e687))) + (_e691 * _e693)) * _e651) * (1f - (0.5f * _e732))), vec3(mix(_e721, max(_e721, 0.85f), max(_e723, max((_e724 * 0.8f), max(_e644, 0f)))))) + (((_e741 * _e651) * pow(clamp(dot(_e635, vec3<f32>(0.51847583f, 0.20739034f, 0.82956135f)), 0f, 1f), mix(24f, 50f, _e657))) * 0.6f)), _e748, vec3(((_e750 * exp(((-(_e737) * _e737) * 14f))) * (0.6f + (0.4f * _e702))))), vec3((_e766 * max(_e558, 0f))));
return;
}
fn taEdge_f(p_10: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_323: vec3<f32>;
var param_324: vec3<f32>;
var param_325: vec3<f32>;
var param_326: f32;
var param_327: f32;
var param_328: f32;
var param_329: f32;
var param_330: f32;
var rd: vec3<f32>;
var param_331: f32;
var param_332: vec3<f32>;
var param_333: vec3<f32>;
var param_334: vec3<f32>;
var param_335: f32;
var param_336: vec3<f32>;
var param_337: vec3<f32>;
var param_338: vec3<f32>;
var param_339: f32;
var param_340: vec3<f32>;
var param_341: vec3<f32>;
var param_342: vec3<f32>;
var param_343: f32;
var param_344: vec3<f32>;
var param_345: vec3<f32>;
var param_346: vec3<f32>;
var param_347: f32;
var param_348: vec2<f32>;
var param_349: f32;
var param_350: f32;
var P: vec3<f32>;
var param_351: f32;
var param_352: f32;
var param_353: f32;
var param_354: vec2<f32>;
var param_355: vec2<f32>;
var param_356: vec2<f32>;
var param_357: vec2<f32>;
var r_2: vec2<f32>;
var param_358: f32;
var param_359: vec2<f32>;
var param_360: f32;
var param_361: f32;
var param_362: f32;
var param_363: f32;
var param_364: vec2<f32>;
var param_365: f32;
var param_366: vec2<f32>;
var param_367: f32;
var param_368: f32;
var param_369: f32;
var param_370: f32;
var param_371: vec3<f32>;
var param_372: vec3<f32>;
var param_373: vec3<f32>;
var param_374: f32;
var param_375: vec2<f32>;
var param_376: vec3<f32>;
var param_377: vec3<f32>;
var param_378: vec3<f32>;
var param_379: f32;
var param_380: vec3<f32>;
var param_381: vec3<f32>;
var param_382: vec3<f32>;
var param_383: f32;
var m_1: vec4<f32>;
var param_384: vec2<f32>;
var param_385: vec2<f32>;
var param_386: f32;
var param_387: f32;
var param_388: f32;
var param_389: vec2<f32>;
var param_390: vec3<f32>;
var param_391: vec3<f32>;
var param_392: vec3<f32>;
var param_393: f32;
var param_394: vec3<f32>;
var param_395: vec2<f32>;
var param_396: f32;
var param_397: f32;
var param_398: f32;
var param_399: f32;
var param_400: f32;
var param_401: f32;
var mid_3: vec2<f32>;
var param_402: f32;
var param_403: f32;
var param_404: f32;
var param_405: f32;
var param_406: f32;
var param_407: f32;
var param_408: f32;
var param_409: f32;
var foot: vec2<f32>;
var param_410: f32;
var param_411: f32;
var param_412: f32;
var param_413: f32;
var param_414: f32;
var param_415: f32;
var param_416: f32;
var param_417: f32;
var param_418: f32;
var param_419: f32;
var param_420: f32;
var param_421: f32;
var bq: vec2<f32>;
var param_422: f32;
var param_423: f32;
var param_424: f32;
var param_425: f32;
var param_426: f32;
var param_427: f32;
var param_428: f32;
var param_429: vec3<f32>;
var param_430: vec2<f32>;
var param_431: vec2<f32>;
var param_432: f32;
var param_433: vec2<f32>;
var param_434: vec3<f32>;
var param_435: vec2<f32>;
var param_436: f32;
var param_437: f32;
var param_438: vec3<f32>;
var param_439: vec2<f32>;
var param_440: f32;
var param_441: f32;
var param_442: f32;
var param_443: f32;
var param_444: f32;
var param_445: f32;
var sp: vec2<f32>;
var param_446: vec3<f32>;
var phi_6999_: f32;
var phi_7000_: f32;
var phi_7004_: vec3<f32>;
var phi_7002_: vec3<f32>;
var phi_7001_: vec3<f32>;
var phi_3236_: bool;
var phi_7005_: vec3<f32>;
var phi_7012_: vec3<f32>;
var phi_7021_: vec3<f32>;
var phi_7024_: f32;
var phi_7052_: f32;
var phi_7047_: f32;
var phi_7026_: f32;
var phi_7025_: f32;
var phi_7032_: vec3<f32>;
var phi_7030_: i32;
var local_15: vec3<f32>;
var phi_7036_: vec3<f32>;
var phi_4200_: bool;
var phi_7038_: vec3<f32>;
var local_16: vec3<f32>;
var local_17: vec3<f32>;
let _e651 = given.uOwn[4i];
let _e654 = given.uRes[0u];
let _e658 = given.uRes[1u];
let _e660 = smoothstep(0.25f, 0.8f, ((0.5f * _e654) / _e658));
let _e662 = given.uPad;
let _e665 = given.uDrone;
let _e667 = (_e662 + _e665);
param_323 = vec3<f32>(0.5f, 0.6f, 0.85f);
param_324 = vec3<f32>(1f, 0.78f, 0.62f);
param_325 = vec3<f32>(1f, 0.5f, 0.25f);
let _e671 = given.uOwn[0i];
param_326 = _e671;
let _e672 = taBy_f((&param_323), (&param_324), (&param_325), (&param_326));
let _e673 = taNight;
let _e675 = (1f - (0.8f * _e673));
let _e683 = given.uOwn[7i];
let _e685 = max(-(_e683), 0f);
let _e687 = (((0.307f + (_e667 * 0.003f)) + ((0.05f * _e651) * _e651)) - (0.11f * _e685));
let _e689 = (1f / cos(_e687));
param_327 = 0.1f;
param_328 = 0f;
param_329 = -0.08f;
param_330 = _e651;
let _e691 = taBy_ff((&param_327), (&param_328), (&param_329), (&param_330));
let _e692 = (-0.15f + _e691);
let _e695 = (-(_e687) - atan(_e692));
let _e696 = (_e683 > 0f);
phi_6999_ = _e695;
if _e696 {
phi_6999_ = mix(_e695, -1.47f, _e683);
}
let _e699 = phi_6999_;
let _e700 = (*p_10);
rd = normalize(vec3<f32>(_e700.x, _e700.y, 1f));
param_331 = _e699;
let _e705 = rot_f((&param_331));
let _e706 = rd;
let _e708 = (_e705 * _e706.yz);
rd[1u] = _e708.x;
rd[2u] = _e708.y;
let _e713 = rd[1u];
let _e714 = (_e689 * _e713);
let _e715 = (_e714 * _e714);
let _e716 = (_e689 * _e689);
let _e717 = (_e716 - 1f);
let _e718 = (_e715 - _e717);
let _e721 = sqrt(max((_e716 - _e715), 0f));
let _e722 = (_e721 - 1f);
let _e723 = rd[1u];
phi_7000_ = _e722;
if (_e723 > 0f) {
let _e725 = rd[1u];
let _e727 = rd[1u];
phi_7000_ = ((_e689 - 1f) + ((0.5f * _e725) * _e727));
}
let _e731 = phi_7000_;
let _e732 = max(_e731, 0f);
let _e734 = sqrt(max(_e717, 0f));
param_332 = vec3<f32>(0.006f, 0.009f, 0.025f);
param_333 = vec3<f32>(0.005f, 0.012f, 0.042f);
param_334 = vec3<f32>(0.014f, 0.01f, 0.05f);
param_335 = _e671;
let _e735 = taBy_f((&param_332), (&param_333), (&param_334), (&param_335));
param_336 = vec3<f32>(0.05f, 0.12f, 0.3f);
param_337 = vec3<f32>(0.12f, 0.34f, 0.8f);
param_338 = vec3<f32>(0.4f, 0.2f, 0.42f);
param_339 = _e671;
let _e736 = taBy_f((&param_336), (&param_337), (&param_338), (&param_339));
param_340 = vec3<f32>(0.2f, 0.42f, 0.7f);
param_341 = vec3<f32>(0.75f, 0.92f, 1f);
param_342 = vec3<f32>(1f, 0.62f, 0.3f);
param_343 = _e671;
let _e737 = taBy_f((&param_340), (&param_341), (&param_342), (&param_343));
phi_7004_ = _e737;
phi_7002_ = _e736;
phi_7001_ = _e735;
if (_e683 < 0f) {
param_344 = vec3<f32>(0.02f, 0.04f, 0.1f);
param_345 = vec3<f32>(0.12f, 0.27f, 0.55f);
param_346 = vec3<f32>(0.35f, 0.3f, 0.42f);
param_347 = _e671;
let _e739 = taBy_f((&param_344), (&param_345), (&param_346), (&param_347));
let _e740 = vec3(_e685);
phi_7004_ = mix(_e737, ((_e737 * 0.5f) + vec3<f32>(0.35f, 0.35f, 0.35f)), _e740);
phi_7002_ = mix(_e736, ((_e736 * 0.6f) + vec3<f32>(0.22f, 0.22f, 0.22f)), _e740);
phi_7001_ = mix(_e735, _e739, _e740);
}
let _e749 = phi_7004_;
let _e751 = phi_7002_;
let _e753 = phi_7001_;
let _e755 = given.uLevel;
let _e771 = given.uKind[0i];
let _e773 = (0.35f * _e665);
let _e775 = mix(_e749, (_e771 + vec3<f32>(0.3f, 0.3f, 0.3f)), vec3(_e773));
let _e783 = (*p_10);
param_348 = (_e783 * 70f);
let _e785 = taStars_f((&param_348));
let _e788 = taNight;
let _e795 = given.uOwn[5i];
let _e802 = (*p_10)[1u];
let _e805 = (*p_10)[0u];
let _e807 = (*p_10)[0u];
let _e810 = (*p_10)[0u];
param_349 = _e810;
param_350 = ((_e802 - _e692) + ((0.17f * _e805) * _e807));
let _e811 = taAurora_f((&param_349), (&param_350));
let _e812 = ((((((_e753 * (1.15f - (0.6f * _e755))) + (_e751 * ((0.2f * exp((_e732 * -45f))) + (0.6f * exp((_e732 * -130f)))))) + ((_e775 * exp((_e732 * -330f))) * (0.75f + (1.1f * _e665)))) + ((_e785 * smoothstep(0.02f, 0.12f, _e732)) * (0.1f + (0.8f * _e788)))) * (1f - (0.5f * max(-(_e795), 0f)))) + _e811);
let _e813 = (_e718 > 0f);
phi_3236_ = _e813;
if _e813 {
let _e814 = rd[1u];
phi_3236_ = (_e814 < 0f);
}
let _e817 = phi_3236_;
phi_7021_ = _e812;
if _e817 {
let _e820 = (-(_e714) - sqrt(_e718));
let _e822 = rd;
P = (vec3<f32>(0f, _e689, 0f) + (_e822 * _e820));
let _e826 = P[2u];
let _e828 = P[1u];
let _e831 = clamp((_e820 / _e734), 0f, 1f);
param_351 = 0.35f;
param_352 = 0.95f;
param_353 = _e831;
let _e832 = taOff_f((&param_351), (&param_352), (&param_353));
let _e834 = P[0u];
let _e836 = given.uTravel;
let _e840 = given.uTime;
let _e844 = (vec2<f32>(_e834, ((atan2(_e826, _e828) + (0.0016f * _e836)) + (0.0004f * _e840))) * 120f);
let _e845 = (_e844 * 0.22f);
param_354 = _e845;
let _e846 = noise_f((&param_354));
param_355 = (_e845 + vec2<f32>(40f, 40f));
let _e849 = noise_f((&param_355));
let _e853 = (_e844 + (vec2<f32>((_e846 - 0.5f), (_e849 - 0.5f)) * 1.6f));
param_356 = ((_e853 * 0.11f) + vec2<f32>(3f, 3f));
let _e856 = noise_f((&param_356));
param_357 = ((_e853 * 0.27f) + vec2<f32>(8f, 8f));
let _e860 = noise_f((&param_357));
let _e862 = ((_e856 * 0.65f) + (_e860 * 0.35f));
param_358 = 0.55f;
let _e863 = rot_f((&param_358));
let _e864 = (_e863 * _e853);
r_2 = _e864;
let _e866 = r_2[0u];
param_359 = (_e864 * vec2<f32>(0.3f, 0.12f));
let _e869 = noise_f((&param_359));
param_360 = 0.74f;
param_361 = 0.47f;
param_362 = 0.18f;
let _e877 = given.uOwn[1i];
param_363 = _e877;
let _e878 = taBy_ff((&param_360), (&param_361), (&param_362), (&param_363));
param_364 = (_e864 * vec2<f32>(1.3f, 0.9f));
param_365 = _e832;
let _e880 = taFbm_f((&param_364), (&param_365));
param_366 = ((_e864 + vec2<f32>(0.22f, 0.12f)) * vec2<f32>(1.3f, 0.9f));
param_367 = _e832;
let _e883 = taFbm_f((&param_366), (&param_367));
param_368 = 0.35f;
param_369 = 0.75f;
param_370 = _e862;
let _e885 = taOff_f((&param_368), (&param_369), (&param_370));
let _e894 = mix(smoothstep(_e878, (_e878 + 0.2f), (_e880 + (((0.2f * (0.5f + (0.5f * sin(((_e866 * 2.3f) + (3f * _e869)))))) * _e885) + (0.36f * (_e862 - 0.5f))))), 0.45f, smoothstep(0.55f, 0.9f, _e831));
let _e900 = (clamp(((_e880 - _e883) * 4.5f), -1f, 1f) * (1f - smoothstep(0.5f, 0.9f, _e831)));
param_371 = vec3<f32>(0.008f, 0.016f, 0.04f);
param_372 = vec3<f32>(0.018f, 0.085f, 0.2f);
param_373 = vec3<f32>(0.1f, 0.05f, 0.11f);
param_374 = _e671;
let _e901 = taBy_f((&param_371), (&param_372), (&param_373), (&param_374));
phi_7005_ = _e901;
if (_e877 < 0f) {
param_375 = ((_e864 * vec2<f32>(0.5f, 0.3f)) + vec2<f32>(20f, 20f));
let _e905 = noise_f((&param_375));
phi_7005_ = mix(_e901, (((mix(vec3<f32>(0.3f, 0.15f, 0.08f), vec3<f32>(0.62f, 0.4f, 0.23f), vec3(_e905)) * (0.8f + (0.5f * _e900))) * (vec3<f32>(0.5f, 0.5f, 0.5f) + (_e672 * 0.5f))) * _e675), vec3(-(_e877)));
}
let _e919 = phi_7005_;
param_376 = vec3<f32>(0.16f, 0.21f, 0.33f);
param_377 = vec3<f32>(0.8f, 0.86f, 0.92f);
param_378 = vec3<f32>(0.95f, 0.56f, 0.4f);
param_379 = _e671;
let _e920 = taBy_f((&param_376), (&param_377), (&param_378), (&param_379));
param_380 = vec3<f32>(0.03f, 0.05f, 0.1f);
param_381 = vec3<f32>(0.22f, 0.36f, 0.56f);
param_382 = vec3<f32>(0.22f, 0.13f, 0.26f);
param_383 = _e671;
let _e921 = taBy_f((&param_380), (&param_381), (&param_382), (&param_383));
let _e928 = mix(_e921, _e920, vec3(clamp(((0.45f + (0.9f * _e900)) + (0.25f * _e894)), 0f, 1f)));
let _e929 = (*p_10)[0u];
let _e933 = (*p_10)[1u];
param_384 = vec2<f32>(clamp((0.5f + (_e929 * 0.58823526f)), 0f, 1f), clamp((0.08f + (0.95f * (1f - ((_e692 - _e933) / (_e691 + 0.36999997f))))), 0f, 1f));
let _e942 = piece_f((&param_384));
m_1 = _e942;
let _e943 = _e942.xyz;
let _e945 = m_1[3u];
let _e948 = (_e943 / vec3(max(_e945, 0.05f)));
let _e954 = m_1[3u];
let _e958 = given.uEnergy;
let _e968 = mix((_e919 + (_e943 * 0.05f)), mix(_e928, ((_e928 * (vec3<f32>(0.45f, 0.45f, 0.45f) + (_e948 * 1.1f))) + (_e948 * 0.08f)), vec3((clamp((_e954 * 1.3f), 0f, 1f) * (0.5f + (0.5f * _e958))))), vec3((_e894 * 0.96f)));
let _e969 = taNight;
phi_7012_ = _e968;
if (_e969 > 0f) {
let _e971 = (_e844 * 5f);
let _e972 = taNight;
param_385 = floor(_e971);
let _e977 = hash21_f((&param_385));
param_386 = 0.1f;
param_387 = 0.5f;
param_388 = length((fract(_e971) - vec2<f32>(0.5f, 0.5f)));
let _e983 = taOff_f((&param_386), (&param_387), (&param_388));
param_389 = ((_e844 * 0.4f) + vec2<f32>(60f, 60f));
let _e987 = noise_f((&param_389));
phi_7012_ = (_e968 + ((((((vec3<f32>(1f, 0.7f, 0.35f) * _e972) * (1f - _e894)) * step(0.9f, _e977)) * _e983) * smoothstep(0.5f, 0.7f, _e987)) * _e832));
}
let _e993 = phi_7012_;
let _e995 = given.uSpace;
let _e1010 = (*p_10)[0u];
let _e1024 = taPx;
phi_7021_ = mix(_e812, ((mix(_e993, (mix((_e751 * 1.2f), _e749, vec3((0.25f + (0.5f * _e831)))) * (0.75f + _e773)), vec3((pow(_e831, mix(5f, 2.6f, _e995)) * 0.9f))) * mix(vec3<f32>(0.72f, 0.78f, 0.9f), (vec3<f32>(1f, 1f, 1f) + (_e672 * 0.45f)), vec3(smoothstep(-0.7f, 0.8f, _e1010)))) + ((_e775 * exp((_e722 * 260f))) * (0.4f + (0.6f * _e665)))), vec3(smoothstep(0f, ((2.2f * _e734) * _e1024), (1f - _e721))));
}
let _e1030 = phi_7021_;
taSunA = 0.95f;
let _e1031 = taNight;
taSun = ((_e672 * mix(1f, 0.55f, _e1031)) * 1.15f);
taUp = ((_e753 * 3f) + (_e751 * 0.35f));
param_390 = vec3<f32>(0.1f, 0.15f, 0.28f);
param_391 = vec3<f32>(0.5f, 0.66f, 0.85f);
param_392 = vec3<f32>(0.6f, 0.36f, 0.36f);
param_393 = _e671;
let _e1038 = taBy_f((&param_390), (&param_391), (&param_392), (&param_393));
taDown = _e1038;
taBack = ((_e672 * 0.22f) * _e675);
param_394 = _e1030;
let _e1041 = (*p_10);
param_395 = _e1041;
param_396 = -0.02f;
param_397 = 0f;
taFleet_f((&param_394), (&param_395), (&param_396), (&param_397));
let _e1042 = param_394;
param_398 = 0.5f;
param_399 = 1f;
param_400 = 1.55f;
param_401 = _e651;
let _e1043 = taBy_ff((&param_398), (&param_399), (&param_400), (&param_401));
let _e1044 = (0.31f * _e1043);
param_402 = 0.06f;
param_403 = 0f;
param_404 = 0.04f;
param_405 = _e651;
let _e1046 = taBy_ff((&param_402), (&param_403), (&param_404), (&param_405));
param_406 = 0.22f;
param_407 = 0.3f;
param_408 = 0.47f;
param_409 = _e651;
let _e1048 = taBy_ff((&param_406), (&param_407), (&param_408), (&param_409));
mid_3 = vec2<f32>((mix(-0.02f, -0.25f, _e660) + _e1046), _e1048);
phi_7024_ = _e1044;
if _e696 {
let _e1050 = mid_3;
mid_3 = mix(_e1050, vec2<f32>(((-0.1f * _e660) + (0.28f * _e651)), (0.02f + (0.1f * _e651))), vec2(_e683));
phi_7024_ = (_e1044 * (1f + (0.12f * _e683)));
}
let _e1063 = phi_7024_;
let _e1066 = given.uOwn[6i];
let _e1067 = (_e1066 < 0f);
if _e1067 {
let _e1068 = mid_3;
let _e1070 = mid_3[0u];
let _e1072 = mid_3[1u];
mid_3 = mix(_e1068, vec2<f32>(_e1070, ((_e1072 - 0.1f) + (0.03f * _e651))), vec2(-(_e1066)));
}
let _e1081 = given.uTime;
let _e1086 = mid_3[0u];
mid_3[0u] = (_e1086 + (0.004f * sin((_e1081 * 0.07f))));
let _e1089 = taSlack;
let _e1092 = taFull;
let _e1095 = clamp((((_e667 * 0.08f) - (0.22f * _e1089)) + (0.75f * _e1092)), 0f, 1f);
let _e1098 = taSlack;
let _e1101 = taFull;
let _e1104 = clamp((((0.82f - (_e667 * 0.15f)) + (0.3f * _e1098)) - (0.6f * _e1101)), 0f, 1f);
let _e1105 = taSlack;
let _e1108 = taFull;
let _e1110 = ((1.6f + (0.45f * _e1105)) - (0.3f * _e1108));
phi_7052_ = _e1104;
phi_7047_ = _e1095;
phi_7026_ = _e1110;
phi_7025_ = _e1063;
if (_e1066 > 0f) {
let _e1117 = taTall;
taTall = mix(_e1117, 0.66f, _e1066);
let _e1119 = (0.12f * _e1066);
let _e1123 = mid_3[1u];
mid_3[1u] = (_e1123 - _e1119);
phi_7052_ = (_e1104 * (1f - (0.85f * _e1066)));
phi_7047_ = mix(_e1095, 1f, _e1066);
phi_7026_ = mix(_e1110, 0.8f, _e1066);
phi_7025_ = (_e1063 * (1f + _e1119));
}
let _e1126 = phi_7052_;
let _e1128 = phi_7047_;
let _e1130 = phi_7026_;
let _e1132 = phi_7025_;
let _e1133 = mid_3;
let _e1136 = (_e1133 - vec2<f32>(0f, (_e1132 * _e1130)));
foot = _e1136;
param_410 = 0.8f;
param_411 = 1f;
param_412 = 0.75f;
param_413 = _e651;
let _e1137 = taBy_ff((&param_410), (&param_411), (&param_412), (&param_413));
let _e1139 = taSlack;
let _e1142 = ((0.2f * _e1137) * (1f - (0.5f * _e1139)));
let _e1144 = foot[1u];
let _e1145 = (*p_10)[1u];
let _e1147 = ((_e1144 - _e1145) / _e1142);
let _e1149 = given.uPhrase;
let _e1154 = ((0.012f + (0.05f * _e1149)) * sin((_e1081 * 0.5f)));
let _e1155 = (_e1154 * _e1147);
let _e1158 = (_e1081 * 0.31f);
let _e1161 = (0.01f * sin(((_e1147 * 4f) + _e1158)));
let _e1164 = (_e1147 * (_e1155 + _e1161));
let _e1165 = (*p_10)[0u];
let _e1167 = foot[0u];
let _e1170 = abs(((_e1165 - _e1167) - _e1164));
param_414 = 0.75f;
param_415 = 1f;
param_416 = 1.4f;
param_417 = _e651;
let _e1171 = taBy_ff((&param_414), (&param_415), (&param_416), (&param_417));
let _e1172 = (0.017f * _e1171);
let _e1174 = (1f - max(_e683, 0f));
let _e1175 = taSun;
param_418 = (_e1170 - 0.0011f);
let _e1178 = taPx;
param_419 = _e1178;
let _e1179 = taIn_f((&param_418), (&param_419));
let _e1198 = (*p_10)[0u];
let _e1199 = foot[0u];
param_420 = max(((_e1170 - 0.0045f) - (0.002f * sin((_e1147 * 60f)))), ((abs((_e1147 - 0.16f)) * _e1142) - 0.022f));
let _e1206 = taPx;
param_421 = _e1206;
let _e1207 = taIn_f((&param_420), (&param_421));
let _e1211 = (*p_10);
bq = ((_e1211 - _e1136) + vec2<f32>((-(_e1154) - (0.01f * sin((4f + _e1158)))), (_e1142 + (_e1171 * 0.010200001f))));
param_422 = ((0.16f * sin((_e1081 * 0.23f))) + (_e1154 * 2f));
let _e1227 = rot_f((&param_422));
let _e1228 = bq;
bq = ((_e1227 * _e1228) / vec2(_e1172));
let _e1233 = bq[0u];
let _e1237 = bq[1u];
let _e1241 = taDown;
let _e1243 = taSun;
let _e1245 = bq[0u];
let _e1247 = bq[1u];
let _e1253 = bq[1u];
param_423 = (abs((_e1253 + 0.1f)) - 0.1f);
param_424 = 0.08f;
let _e1257 = taIn_f((&param_423), (&param_424));
let _e1261 = bq[0u];
let _e1265 = bq[1u];
let _e1267 = bq[0u];
let _e1273 = taSun;
let _e1275 = bq[0u];
let _e1279 = taPx;
param_425 = max((abs((_e1261 + 0.02f)) - 1.75f), (abs(((_e1265 + 0.2f) + (0.05f * _e1267))) - 0.26f));
param_426 = (_e1279 / _e1172);
let _e1281 = taIn_f((&param_425), (&param_426));
let _e1285 = taPx;
param_427 = max((abs(_e1233) - 0.62f), (abs(_e1237) - 0.55f));
param_428 = (_e1285 / _e1172);
let _e1287 = taIn_f((&param_427), (&param_428));
phi_7032_ = mix(mix(mix(mix(_e1042, (_e1175 * 0.95f), vec3(((((_e1179 * step(0f, _e1147)) * step(_e1147, 1f)) * 0.8f) * _e1174))), ((vec3<f32>(0.8f, 0.34f, 0.16f) * (1f + (70f * ((_e1198 - _e1199) - _e1164)))) * _e675), vec3((_e1207 * _e1174))), mix(vec3<f32>(0.05f, 0.09f, 0.2f), (_e1273 * 0.7f), vec3(smoothstep(0.6f, 1.8f, _e1275))), vec3((_e1281 * _e1174))), (mix((_e1241 * 0.55f), (_e1243 * 0.95f), vec3((step(0.22f, _e1245) * (0.9f - (0.2f * _e1247))))) * (1f - (0.5f * _e1257))), vec3((_e1287 * _e1174)));
phi_7030_ = 0i;
loop {
let _e1292 = phi_7032_;
let _e1294 = phi_7030_;
local_15 = _e1292;
local_17 = _e1292;
if (_e1294 < 3i) {
let _e1296 = bq;
let _e1297 = f32(_e1294);
let _e1301 = (_e1296 - vec2<f32>((-0.4f + (0.4f * _e1297)), -0.62f));
let _e1304 = given.uKind[3i];
let _e1307 = dot(_e1301, _e1301);
let _e1313 = given.uKeys;
let _e1324 = given.uMic;
local_16 = (_e1292 + (((((_e1304 * 0.6f) + vec3<f32>(0.5f, 0.5f, 0.5f)) * exp((_e1307 * -5f))) * ((0.12f + ((1.5f * _e1313) * (0.5f + (0.5f * sin(((_e1081 * 2f) + (2.1f * _e1297))))))) + _e1324)) * _e1174));
continue;
} else {
break;
}
continuing {
let _e1449 = local_16;
phi_7032_ = _e1449;
phi_7030_ = (_e1294 + 1i);
}
}
let _e1454 = local_17;
phi_7036_ = _e1454;
if _e1067 {
let _e1332 = local_15;
param_429 = _e1332;
let _e1333 = (*p_10);
param_430 = _e1333;
let _e1334 = mid_3;
param_431 = _e1334;
param_432 = (_e1132 * 1.02f);
param_433 = _e1136;
taBunch_f((&param_429), (&param_430), (&param_431), (&param_432), (&param_433));
let _e1335 = param_429;
phi_7036_ = _e1335;
}
let _e1337 = phi_7036_;
phi_4200_ = _e696;
if _e696 {
phi_4200_ = (_e1066 >= 0f);
}
let _e1340 = phi_4200_;
phi_7038_ = _e1337;
if _e1340 {
let _e1341 = (*p_10);
let _e1342 = mid_3;
let _e1347 = given.uHits;
param_434 = _e1337;
param_435 = ((_e1341 - _e1342) / vec2(_e1132));
param_436 = _e1132;
param_437 = mix(1.2f, 0.1f, _e1347);
taCrown_f((&param_434), (&param_435), (&param_436), (&param_437));
let _e1349 = param_434;
phi_7038_ = _e1349;
}
let _e1351 = phi_7038_;
let _e1352 = (*p_10);
let _e1353 = mid_3;
let _e1357 = taSlack;
let _e1361 = given.uHits;
param_438 = _e1351;
param_439 = ((_e1352 - _e1353) / vec2(_e1132));
param_440 = _e1132;
param_441 = _e1130;
param_442 = _e1128;
param_443 = _e1126;
param_444 = (-0.12f - (0.1f * _e1357));
param_445 = mix(1.2f, 0.12f, _e1361);
taBalloon_f((&param_438), (&param_439), (&param_440), (&param_441), (&param_442), (&param_443), (&param_444), (&param_445));
let _e1363 = param_438;
let _e1364 = (*p_10);
let _e1367 = length(((_e1364 - _e1136) - vec2<f32>(0f, 0.02f)));
let _e1370 = given.uKind[4i];
let _e1386 = (*p_10);
let _e1387 = mid_3;
let _e1390 = ((_e1386 - _e1387) - (vec2<f32>(0.9f, 0.48f) * _e1132));
sp = _e1390;
let _e1391 = length(_e1390);
let _e1393 = sp[0u];
let _e1396 = sp[1u];
let _e1399 = abs(((_e1393 * 0.8f) + (_e1396 * 0.6f)));
let _e1403 = sp[0u];
let _e1405 = sp[1u];
let _e1408 = abs(((_e1403 * 0.6f) - (_e1405 * 0.8f)));
let _e1414 = given.uCue;
param_446 = (((_e1363 + ((((((_e1370 * 0.6f) + vec3<f32>(0.6f, 0.6f, 0.6f)) * _e1361) * _e1361) * ((0.8f * exp((_e1367 * -45f))) + (0.22f * exp((_e1367 * -10f))))) * _e1174)) + ((_e672 * _e1414) * (((1.2f * exp((_e1391 * -38f))) + (0.3f * exp((_e1391 * -7f)))) + ((0.35f * (exp((_e1399 * -90f)) + exp((_e1408 * -120f)))) * exp((_e1391 * -11f)))))) * 1.55f);
let _e1432 = screenOf_f((&param_446));
return _e1432;
}
fn taWorld_f() {
let _e518 = given.uRes[1u];
taPx = (1f / _e518);
let _e522 = given.uOwn[0i];
taNight = max(-(_e522), 0f);
taRed = max(_e522, 0f);
let _e528 = given.uOwn[2i];
taSlack = max(-(_e528), 0f);
taFull = max(_e528, 0f);
let _e534 = given.uOwn[3i];
taDark = max(-(_e534), 0f);
taGold = max(_e534, 0f);
return;
}
fn render_f(p_11: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_447: vec2<f32>;
var param_448: vec2<f32>;
var phi_7163_: vec3<f32>;
taWorld_f();
let _e520 = given.uVar;
let _e521 = (_e520 < 0.5f);
taTall = select(1.25f, 0.92f, _e521);
if _e521 {
let _e523 = (*p_11);
param_447 = _e523;
let _e524 = taEdge_f((&param_447));
phi_7163_ = _e524;
} else {
let _e525 = (*p_11);
param_448 = _e525;
let _e526 = taLaunch_f((&param_448));
phi_7163_ = _e526;
}
let _e528 = phi_7163_;
return _e528;
}
fn worldStand_f(p_12: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_449: f32;
var phi_7164_: f32;
let _e520 = given.uStand[0u];
param_449 = _e520;
let _e521 = rot_f((&param_449));
let _e522 = (*p_12);
(*p_12) = (_e521 * _e522);
let _e526 = given.uBend[0u];
if (_e526 > 1.5f) {
let _e528 = (6.2831855f / _e526);
let _e529 = (*p_12);
let _e530 = length(_e529);
if (_e530 > 0.00001f) {
let _e533 = (*p_12)[1u];
let _e535 = (*p_12)[0u];
phi_7164_ = atan2(_e533, _e535);
} else {
phi_7164_ = 0f;
}
let _e538 = phi_7164_;
let _e545 = abs(((_e538 - (floor((_e538 / _e528)) * _e528)) - (3.1415927f / _e526)));
(*p_12) = (vec2<f32>(cos(_e545), sin(_e545)) * _e530);
}
let _e552 = given.uBend[1u];
let _e554 = (*p_12);
let _e555 = (*p_12);
let _e560 = (*p_12);
(*p_12) = (_e560 * max(0.2f, (1f + ((0.55f * _e552) * dot(_e554, _e555)))));
let _e564 = given.uBend[2u];
let _e567 = (*p_12)[1u];
let _e570 = given.uTime;
let _e574 = (*p_12)[1u];
let _e582 = (*p_12)[0u];
let _e587 = (*p_12)[0u];
let _e596 = (*p_12);
(*p_12) = (_e596 + (vec2<f32>((sin(((_e567 * 9f) + (_e570 * 0.53f))) + (0.6f * sin(((_e574 * 21f) - (_e570 * 0.71f))))), (sin(((_e582 * 8f) - (_e570 * 0.47f))) + (0.6f * sin(((_e587 * 19f) + (_e570 * 0.67f)))))) * (0.02f * _e564)));
let _e598 = (*p_12);
let _e601 = given.uStand[3u];
let _e605 = given.uStand;
return ((_e598 / vec2(_e601)) + _e605.yz);
}
fn main_1() {
var param_450: vec2<f32>;
var param_451: vec2<f32>;
var param_452: vec3<f32>;
var param_453: vec2<f32>;
var param_454: vec3<f32>;
var param_455: f32;
var param_456: vec3<f32>;
var param_457: vec2<f32>;
var phi_6962_: vec2<f32>;
var phi_6963_: vec3<f32>;
let _e525 = gl_FragCoord_1[0u];
let _e528 = given.uRes[1u];
let _e530 = gl_FragCoord_1[1u];
let _e532 = gl_FragCoord_1;
let _e537 = vec4<f32>(_e525, (_e528 - _e530), _e532.z, _e532.w).xy;
let _e539 = given.uRes;
let _e543 = ((_e537 - (_e539 * 0.5f)) / vec2(_e528));
let _e545 = given.uSize;
let _e548 = (_e543 / vec2((0.5f + _e545)));
let _e550 = given.uWorld;
let _e551 = (_e550 > 0.5f);
phi_6962_ = _e548;
if _e551 {
param_450 = _e548;
let _e552 = worldStand_f((&param_450));
phi_6962_ = _e552;
}
let _e554 = phi_6962_;
param_451 = _e554;
let _e555 = render_f((&param_451));
let _e556 = max(_e555, vec3<f32>(0f, 0f, 0f));
phi_6963_ = _e556;
if _e551 {
param_452 = _e556;
param_453 = _e543;
let _e557 = worldColour_f((&param_452), (&param_453));
phi_6963_ = _e557;
}
let _e559 = phi_6963_;
param_454 = _e559;
let _e561 = given.uHue;
param_455 = _e561;
let _e562 = hueShift_f((&param_454), (&param_455));
param_456 = _e562;
let _e563 = grade_f((&param_456));
let _e565 = given.uTime;
param_457 = (_e537 + vec2((fract(_e565) * 91.7f)));
let _e570 = hash21_f((&param_457));
let _e575 = clamp((_e563 + vec3(((_e570 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e575.x, _e575.y, _e575.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
