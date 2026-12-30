const table_0: array<vec3<f32>, 32> = array<vec3<f32>, 32>(vec3<f32>(0.98f, 0.95f, 0.86f), vec3<f32>(0.62f, 0.73f, 0.8f), vec3<f32>(0.87f, 0.8f, 0.82f), vec3<f32>(0.8f, 0.86f, 0.78f), vec3<f32>(0.98f, 0.86f, 0.68f), vec3<f32>(0.45f, 0.5f, 0.7f), vec3<f32>(0.84f, 0.5f, 0.36f), vec3<f32>(0.54f, 0.6f, 0.36f), vec3<f32>(0.5f, 0.48f, 0.2f), vec3<f32>(0.22f, 0.36f, 0.28f), vec3<f32>(0.45f, 0.24f, 0.15f), vec3<f32>(0.3f, 0.4f, 0.2f), vec3<f32>(0.95f, 0.93f, 0.86f), vec3<f32>(0.55f, 0.62f, 0.7f), vec3<f32>(0.78f, 0.72f, 0.75f), vec3<f32>(0.7f, 0.76f, 0.7f), vec3<f32>(0.8f, 0.84f, 0.82f), vec3<f32>(0.3f, 0.4f, 0.46f), vec3<f32>(0.66f, 0.6f, 0.64f), vec3<f32>(0.5f, 0.6f, 0.52f), vec3<f32>(0.95f, 0.86f, 0.58f), vec3<f32>(0.16f, 0.22f, 0.24f), vec3<f32>(0.62f, 0.68f, 0.56f), vec3<f32>(0.68f, 0.48f, 0.28f), vec3<f32>(0.08f, 0.13f, 0.14f), vec3<f32>(0.13f, 0.22f, 0.15f), vec3<f32>(0.11f, 0.13f, 0.22f), vec3<f32>(0.2f, 0.26f, 0.13f), vec3<f32>(0.22f, 0.32f, 0.25f), vec3<f32>(0.48f, 0.52f, 0.28f), vec3<f32>(0.82f, 0.72f, 0.44f), vec3<f32>(0.4f, 0.52f, 0.47f));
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
var<private> tsIn: f32;
var<private> tpLong: f32;
var<private> tsD: vec2<f32>;
var<private> tsH: vec2<f32>;
var<private> tsW: f32;
var<private> tsS: vec2<f32>;
var<private> tsN: f32;
var<private> tsDa: f32;
var<private> tsRow: f32;
var<private> tsZ: f32;
var<private> tpQ: array<vec4<f32>, 4>;
var<private> tpE: array<vec4<f32>, 4>;
var<private> tpR: array<vec4<f32>, 4>;
var<private> tpM: array<vec4<f32>, 4>;
var<private> tpL: vec2<f32>;
var<private> tpPx: f32;
var<private> tpTop: vec3<f32>;
var<private> tpK2_: i32;
var<private> tpK1_: i32;
var<private> tpZs: f32;
var<private> tpSh: f32;
var<private> tpCloud: f32;
var<private> tpFar: f32;
var<private> tpGreen: f32;
var<private> tpHi: f32;
var<private> tpC: vec2<f32>;
var<private> tpAt: vec2<f32>;
var<private> tpWarm: f32;
var<private> tpDeep: vec3<f32>;
var<private> tpLight: f32;
var<private> tpHere: vec4<f32>;
var<private> tpGust: f32;
var<private> tpHit: vec3<f32>;
var<private> tpUnder: f32;
var<private> tpBig: f32;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e501 = (*p);
(*p) = fract((_e501 * vec2<f32>(105.354f, 406.228f)));
let _e504 = (*p);
let _e505 = (*p);
let _e508 = (*p);
(*p) = (_e508 + vec2(dot(_e504, (_e505 + vec2<f32>(47.04f, 47.04f)))));
let _e512 = (*p)[0u];
let _e514 = (*p)[1u];
return fract((_e512 * _e514));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e501 = (*c);
let _e509 = (*c)[2u];
let _e513 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e501.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e513)) * _e509);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e503 = (*c_1);
let _e508 = (*c_1);
let _e514 = (*c_1)[2u];
let _e516 = (*c_1)[1u];
let _e519 = mix(vec4<f32>(_e503.z, _e503.y, -1f, 0.6666667f), vec4<f32>(_e508.y, _e508.z, 0f, -0.33333334f), vec4(step(_e514, _e516)));
q = _e519;
let _e522 = (*c_1)[0u];
let _e527 = (*c_1)[0u];
let _e532 = q[0u];
let _e533 = (*c_1)[0u];
r = mix(vec4<f32>(_e519.x, _e519.y, _e519.w, _e522), vec4<f32>(_e527, _e519.y, _e519.z, _e519.x), vec4(step(_e532, _e533)));
let _e538 = r[0u];
let _e540 = r[3u];
let _e542 = r[1u];
let _e544 = (_e538 - min(_e540, _e542));
let _e546 = r[2u];
let _e547 = r[3u];
let _e548 = r[1u];
let _e555 = r[0u];
let _e558 = r[0u];
return vec3<f32>(abs((_e546 + ((_e547 - _e548) / ((6f * _e544) + 0.000001f)))), (_e544 / (_e555 + 0.000001f)), _e558);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_5162_: bool;
let _e505 = given.uCalm;
let _e506 = (_e505 <= 0f);
phi_5162_ = _e506;
if _e506 {
let _e508 = given.uPull;
phi_5162_ = (_e508 <= 0f);
}
let _e511 = phi_5162_;
if _e511 {
let _e512 = (*c_2);
return _e512;
}
let _e513 = (*c_2);
param = _e513;
let _e514 = gradeToHsv_f((&param));
h = _e514;
let _e516 = given.uArcMid;
let _e518 = given.uArcWide;
let _e520 = h[0u];
let _e528 = h[1u];
let _e531 = h[2u];
param_1 = vec3<f32>(fract((_e516 + (_e518 * sin((6.2831855f * (_e520 - 0.32f)))))), (_e528 * 0.9f), _e531);
let _e533 = gradeToRgb_f((&param_1));
let _e534 = (*c_2);
let _e536 = given.uPull;
(*c_2) = mix(_e534, _e533, vec3(_e536));
let _e539 = (*c_2);
let _e541 = (*c_2);
(*c_2) = mix(_e541, vec3(dot(_e539, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e505));
let _e545 = min(_e505, 0.5f);
let _e546 = (*c_2);
return ((_e546 * (1f - (0.2f * _e545))) + vec3((0.024f * _e545)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e502 = (*turn);
let _e503 = (_e502 * 6.2831855f);
let _e504 = cos(_e503);
let _e505 = (*c_3);
let _e507 = (*c_3);
let _e512 = (*c_3);
return (((_e505 * _e504) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e507) * sin(_e503))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e512)) * (1f - _e504)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e501 = (*c_4);
return dot(_e501, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_5602_: f32;
var phi_5603_: vec3<f32>;
var phi_5604_: f32;
let _e505 = (*c_5);
let _e509 = given.uTouch[0u];
(*c_5) = (min(_e505, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e509)));
let _e513 = (*c_5);
let _e516 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e513, vec3((1f + (select(1.1f, 0.7f, (_e516 < 0f)) * _e516)))), vec3<f32>(0f, 0f, 0f));
let _e524 = (*c_5);
param_2 = _e524;
let _e525 = worldLight_f((&param_2));
let _e528 = given.uTouch[3u];
phi_5602_ = _e525;
if (_e528 > 0f) {
let _e530 = (*c_5);
(*c_5) = max((_e530 + vec3((_e528 * (1f - (2f * min(_e525, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e538 = (*c_5);
param_3 = _e538;
let _e539 = worldLight_f((&param_3));
phi_5602_ = _e539;
}
let _e541 = phi_5602_;
let _e543 = given.uToned;
if (_e543 > 0f) {
let _e545 = clamp(_e541, 0f, 1f);
if (_e545 < 0.5f) {
let _e549 = given.uTones[0i];
let _e552 = given.uTones[1i];
phi_5603_ = mix(_e549, _e552, vec3(smoothstep(0f, 0.5f, _e545)));
} else {
let _e558 = given.uTones[1i];
let _e561 = given.uTones[2i];
phi_5603_ = mix(_e558, _e561, vec3(smoothstep(0.5f, 1f, _e545)));
}
let _e566 = phi_5603_;
let _e567 = (*c_5);
(*c_5) = mix(_e567, _e566, vec3(_e543));
}
let _e570 = (*c_5);
param_4 = _e570;
let _e571 = worldLight_f((&param_4));
let _e573 = (*c_5);
let _e576 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e571), _e573, vec3((1f + (select(1.2f, 1f, (_e576 < 0f)) * _e576)))), vec3<f32>(0f, 0f, 0f));
let _e586 = given.uMist[3u];
if (_e586 > 0f) {
let _e589 = (*p_1)[1u];
let _e591 = clamp((0.5f + _e589), 0f, 1f);
let _e593 = given.uMistFrom;
if (_e593 < 0f) {
phi_5604_ = mix(1f, (1f - _e591), -(_e593));
} else {
phi_5604_ = mix(1f, _e591, _e593);
}
let _e600 = phi_5604_;
let _e601 = (*c_5);
let _e603 = given.uMist;
(*c_5) = mix(_e601, _e603.xyz, vec3(clamp((_e586 * mix(1f, (1.4f * _e600), abs(_e593))), 0f, 1f)));
}
let _e612 = (*c_5);
let _e614 = given.uEdge;
let _e615 = (*p_1);
return (_e612 * (1f - (_e614 * smoothstep(0.3f, 1.05f, length((_e615 * vec2<f32>(0.8f, 1.1f)))))));
}
fn tpTri_f(x: ptr<function, f32>) -> f32 {
let _e501 = (*x);
return (abs((fract(_e501) - 0.5f)) * 2f);
}
fn tpEdge_f(u: ptr<function, f32>, b: ptr<function, f32>, asp: ptr<function, f32>, n: ptr<function, f32>, taper: ptr<function, f32>) -> f32 {
var param_5: f32;
var phi_5335_: f32;
let _e506 = (*u);
if (_e506 > 0f) {
let _e508 = (*n);
let _e511 = (*b);
let _e512 = (*n);
let _e515 = (*n);
param_5 = ((_e511 * (0.5f + _e512)) + (_e515 * 9.7f));
let _e518 = tpTri_f((&param_5));
phi_5335_ = (0.15f + ((0.35f + (0.5f * _e508)) * _e518));
} else {
let _e521 = (*n);
let _e524 = (*b);
let _e526 = (*b);
phi_5335_ = (((0.3f + (0.4f * _e521)) * _e524) * _e526);
}
let _e529 = phi_5335_;
let _e530 = (*taper);
let _e531 = (*u);
let _e535 = (*b);
let _e538 = (*u);
let _e541 = (*asp);
let _e544 = (*u);
return min(((1f - (_e530 * max(_e531, 0f))) - abs(_e535)), ((((1f - abs(_e538)) * _e541) - _e529) * select(1f, 0.6f, (_e544 > 0f))));
}
fn tpN1_f(x_1: ptr<function, vec2<f32>>) -> vec4<f32> {
let _e501 = (*x_1);
let _e502 = floor(_e501);
let _e503 = (*x_1);
let _e504 = (_e503 - _e502);
let _e505 = (_e502 + vec2<f32>(1f, 1f));
let _e512 = fract((vec4<f32>(_e502.x, _e502.y, _e505.x, _e505.y) * 0.1031f));
let _e514 = (_e512 * (_e512 + vec4<f32>(33.33f, 33.33f, 33.33f, 33.33f)));
let _e517 = fract(((_e514 * 2f) * _e514));
let _e518 = _e517.xy;
let _e519 = _e517.zw;
let _e524 = mix(_e518, _e519, ((_e504 * _e504) * (vec2<f32>(3f, 3f) - (_e504 * 2f))));
let _e529 = ((((_e519 - _e518) * 6f) * _e504) * (vec2<f32>(1f, 1f) - _e504));
return vec4<f32>(_e524.x, _e524.y, _e529.x, _e529.y);
}
fn tpTaper_f(reg: ptr<function, f32>) -> f32 {
var phi_628_: bool;
let _e501 = (*reg);
let _e502 = (_e501 > 4.5f);
phi_628_ = _e502;
if _e502 {
let _e504 = given.uVar;
phi_628_ = (_e504 > 0.5f);
}
let _e507 = phi_628_;
return select(0.15f, 0.85f, _e507);
}
fn tpTint_f(c_6: ptr<function, vec3<f32>>, k: ptr<function, vec3<f32>>, m: ptr<function, f32>, full: ptr<function, f32>) -> vec3<f32> {
let _e504 = (*c_6);
let _e505 = (*m);
let _e506 = (*k);
let _e507 = (*c_6);
let _e510 = (*c_6);
let _e511 = (*full);
return clamp((_e504 + (((_e506 * dot(_e507, vec3<f32>(0.54f, 1.06f, 0.2f))) - (_e510 * _e511)) * _e505)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
}
fn tpPaint_f(reg_1: ptr<function, f32>, cy: ptr<function, f32>, h_1: ptr<function, f32>, v: ptr<function, f32>, a: ptr<function, vec3<f32>>, b_1: ptr<function, vec3<f32>>) {
var param_6: f32;
var w: vec4<f32>;
var off: vec2<f32>;
var param_7: vec3<f32>;
var param_8: vec3<f32>;
var param_9: f32;
var param_10: f32;
var phi_1548_: bool;
var phi_5409_: f32;
var phi_5357_: vec3<f32>;
var phi_5358_: vec3<f32>;
var phi_5359_: vec3<f32>;
var phi_5360_: vec3<f32>;
var phi_5361_: vec3<f32>;
var phi_5362_: vec3<f32>;
var phi_5363_: vec3<f32>;
var phi_5371_: vec3<f32>;
var phi_5367_: f32;
var phi_5368_: f32;
var phi_5379_: vec3<f32>;
var phi_5372_: f32;
var phi_5380_: vec3<f32>;
var phi_5381_: vec3<f32>;
var phi_5391_: vec3<f32>;
var phi_2248_: bool;
var phi_5392_: vec3<f32>;
var phi_2288_: bool;
var phi_2325_: bool;
var phi_5393_: bool;
var phi_2335_: bool;
var phi_5418_: f32;
var phi_5419_: f32;
var phi_5420_: f32;
var phi_5421_: f32;
var phi_5422_: f32;
var phi_5423_: f32;
var phi_5433_: f32;
var phi_5426_: vec3<f32>;
var phi_5427_: vec3<f32>;
var phi_5428_: vec3<f32>;
var phi_5430_: vec3<f32>;
var phi_5437_: f32;
var phi_5438_: vec3<f32>;
var phi_5439_: vec3<f32>;
var phi_5440_: vec3<f32>;
var phi_5441_: f32;
var phi_5442_: f32;
let _e516 = given.uVar;
let _e517 = (_e516 < 0.5f);
let _e518 = (*reg_1);
let _e520 = (*reg_1);
let _e522 = ((_e518 == 0f) || (_e520 == 3f));
let _e523 = (*reg_1);
let _e525 = (*reg_1);
let _e527 = ((_e523 == 2f) || (_e525 > 4.5f));
phi_1548_ = _e527;
if !(_e527) {
let _e529 = (*reg_1);
let _e531 = (*reg_1);
phi_1548_ = ((_e529 > 2.1f) && (_e531 < 2.9f));
}
let _e535 = phi_1548_;
let _e536 = (*reg_1);
let _e538 = (fract(_e536) > 0.3f);
let _e539 = (*h_1);
let _e541 = fract((_e539 * 57.3f));
let _e542 = (*h_1);
let _e544 = fract((_e542 * 191.7f));
let _e545 = tpCloud;
let _e550 = clamp((((_e545 + (0.3f * _e541)) - 0.56f) * 3.2f), 0f, 1f);
if _e517 {
let _e551 = (*v);
param_6 = ((_e551 * 8.77193f) + 0.75f);
let _e554 = tpTri_f((&param_6));
let _e559 = (((2.2f * _e554) - 1.1f) + (0.35f * (_e541 - 0.5f)));
let _e566 = tpFar;
let _e567 = tpGreen;
w = vec4<f32>(clamp(((_e559 * 2.6f) + 1.9f), 0f, 1f), clamp(((_e559 * 1.8f) - 0.1f), 0f, 1f), _e566, _e567);
phi_5409_ = 0f;
} else {
let _e571 = given.uOwn[7i];
if (_e571 < 0f) {
let _e573 = (*cy);
let _e574 = (*cy);
(*cy) = mix(_e573, ((_e574 * 0.24f) + 0.004f), -(_e571));
}
let _e579 = (*cy);
let _e585 = (*cy);
let _e592 = (*cy);
let _e602 = clamp((((max((1.1f - (60f * abs((_e579 + 0.035f)))), 0f) + max((0.9f - (80f * abs((_e585 + 0.005f)))), 0f)) + max((0.8f - (60f * abs((_e592 + 0.085f)))), 0f)) * (0.6f + (0.8f * _e541))), 0f, 1f);
let _e603 = (*cy);
let _e607 = (*cy);
let _e611 = (*cy);
w = vec4<f32>(clamp((1f - (17f * _e603)), 0f, 1f), clamp(((-25f * _e607) - 1.5f), 0f, 1f), clamp(((-17f * _e611) - 1.9f), 0f, 1f), _e602);
phi_5409_ = _e602;
}
let _e617 = phi_5409_;
let _e618 = vec3(_e517);
let _e621 = tpHi;
let _e626 = tpHi;
let _e630 = mix(mix(select(vec3<f32>(0.95f, 0.89f, 0.76f), vec3<f32>(0.76f, 0.82f, 0.8f), _e618), select(vec3<f32>(0.57f, 0.61f, 0.66f), vec3<f32>(0.5f, 0.65f, 0.76f), _e618), vec3(_e621)), mix(select(vec3<f32>(0.97f, 0.92f, 0.8f), vec3<f32>(0.97f, 0.89f, 0.68f), _e618), select(vec3<f32>(0.8f, 0.8f, 0.79f), vec3<f32>(0.92f, 0.91f, 0.86f), _e618), vec3(_e626)), vec3(_e550));
let _e633 = given.uOwn[4i];
let _e634 = (_e633 > 0f);
phi_5357_ = _e630;
if _e634 {
let _e637 = given.uKind[1i];
let _e640 = given.uKind[4i];
let _e643 = given.uOwn[6i];
let _e644 = max(_e643, 0f);
let _e650 = mix(_e637, mix(_e640, vec3<f32>(1f, 0.97f, 0.92f), vec3(_e644)), vec3((0.75f - (0.2f * _e644))));
let _e653 = tpHi;
phi_5357_ = mix(mix(_e630, (mix(mix(_e637, _e650, vec3<f32>(0.55f, 0.55f, 0.55f)), (_e637 * 0.86f), vec3(_e653)) * (0.94f + (0.14f * _e544))), vec3(_e633)), _e650, vec3(((_e633 * _e550) * 0.75f)));
}
let _e666 = phi_5357_;
let _e667 = (_e633 < 0f);
phi_5358_ = _e666;
if _e667 {
let _e668 = (*h_1);
let _e672 = tpHi;
let _e683 = -(_e633);
let _e688 = given.uHigh;
phi_5358_ = mix((_e666 * mix(vec3<f32>(1f, 1f, 1f), ((vec3<f32>(0.16f, 0.22f, 0.4f) * (0.7f + (0.6f * _e541))) * (1f + (0.7f * _e550))), vec3(_e683))), (vec3<f32>(0.9f, 0.8f, 0.5f) * (0.8f + (0.3f * _e688))), vec3(((smoothstep(0.935f, 0.955f, fract((_e668 * 313.7f))) * clamp(((_e672 * 3f) + 0.2f), 0f, 1f)) * _e683)));
}
let _e696 = phi_5358_;
let _e697 = tpC;
let _e698 = tpAt;
let _e699 = mix(_e697, _e698, vec2<f32>(0.55f, 0.55f));
off = _e699;
let _e702 = given.uOwn[6i];
let _e703 = (_e702 > 0f);
phi_5359_ = _e696;
if (_e703 && _e522) {
let _e708 = length((_e699 - select(vec2<f32>(0.2f, 0.17f), vec2<f32>(-0.36f, 0.2f), vec2(_e517))));
let _e711 = given.uKind[4i];
let _e712 = max(_e633, 0f);
let _e713 = vec3(_e712);
let _e717 = given.uKind[3i];
let _e722 = min(_e633, 0f);
let _e740 = given.uLevel;
phi_5359_ = mix(mix(_e696, mix(vec3<f32>(0.93f, 0.6f, 0.34f), mix(_e711, _e717, vec3<f32>(0.85f, 0.85f, 0.85f)), _e713), vec3(((_e702 * clamp(((((0.95f - (0.45f * _e712)) - (_e722 * -0.5f)) * exp((_e708 * -2.6f))) + ((0.14f * sin((_e708 * 42f))) * exp((_e708 * -2.5f)))), 0f, 1f)) * (0.75f + (0.3f * _e740))))), mix(vec3<f32>(1f, 0.93f, 0.66f), _e711, _e713), vec3((_e702 * (1f - smoothstep(0.105f, 0.125f, _e708)))));
}
let _e752 = phi_5359_;
let _e753 = tpWarm;
let _e756 = tpDeep;
let _e759 = w[0u];
let _e764 = w[1u];
let _e769 = w[2u];
if _e517 {
phi_5360_ = (vec3<f32>(0.42f, 0.52f, 0.25f) + (vec3<f32>(0.28f, 0.24f, 0.12f) * _e541));
} else {
phi_5360_ = vec3<f32>(0.97f, 0.97f, 0.94f);
}
let _e775 = phi_5360_;
let _e777 = w[3u];
let _e779 = mix(mix(mix(mix(_e756, select(vec3<f32>(0.42f, 0.55f, 0.51f), vec3<f32>(0.76f, 0.45f, 0.29f), _e618), vec3(_e759)), select(vec3<f32>(0.62f, 0.6f, 0.58f), vec3<f32>(1f, 0.8f, 0.49f), _e618), vec3(_e764)), select(vec3<f32>(0.82f, 0.73f, 0.6f), vec3<f32>(0.94f, 0.82f, 0.68f), _e618), vec3(_e769)), _e775, vec3(_e777));
phi_5371_ = _e779;
if _e634 {
let _e782 = given.uKind[0i];
let _e786 = given.uKind[3i];
let _e790 = w[0u];
if _e517 {
let _e795 = given.uKind[4i];
phi_5361_ = mix(_e786, _e795, vec3<f32>(0.45f, 0.45f, 0.45f));
} else {
let _e799 = given.uKind[4i];
phi_5361_ = mix(_e782, _e799, vec3<f32>(0.5f, 0.5f, 0.5f));
}
let _e802 = phi_5361_;
let _e803 = w[1u];
if _e517 {
let _e808 = given.uKind[1i];
phi_5362_ = _e808;
} else {
let _e811 = given.uKind[4i];
phi_5362_ = mix(_e786, _e811, vec3<f32>(0.3f, 0.3f, 0.3f));
}
let _e814 = phi_5362_;
let _e815 = w[2u];
if _e517 {
let _e822 = given.uKind[2i];
phi_5363_ = mix(_e822, _e786, vec3(_e541));
} else {
let _e827 = given.uKind[4i];
phi_5363_ = mix(vec3<f32>(1f, 1f, 1f), _e827, vec3<f32>(0.7f, 0.7f, 0.7f));
}
let _e830 = phi_5363_;
let _e831 = w[3u];
phi_5371_ = mix(_e779, (mix(mix(mix(mix((_e782 * 0.62f), mix(_e782, _e786, vec3(select(0.12f, 0.3f, _e517))), vec3(_e790)), _e802, vec3(_e803)), _e814, vec3((_e815 * select(1f, 0.6f, _e517)))), _e830, vec3(_e831)) * (0.88f + (0.24f * _e544))), vec3(_e633));
}
let _e840 = phi_5371_;
phi_5379_ = _e840;
phi_5372_ = 0f;
if (_e703 && !(_e522)) {
let _e844 = off[0u];
let _e846 = (_e844 - select(0.2f, -0.36f, _e517));
if _e517 {
phi_5367_ = 0.16f;
} else {
let _e848 = off[1u];
phi_5367_ = (0.05f + (0.25f * max((0.06f - _e848), 0f)));
}
let _e854 = phi_5367_;
if _e517 {
let _e862 = off[1u];
phi_5368_ = (0.5f * clamp((1f + (_e862 * 2f)), 0f, 1f));
} else {
phi_5368_ = (step(0.25f, _e541) * 0.95f);
}
let _e870 = phi_5368_;
let _e871 = ((_e702 * exp(((-(_e846) * _e846) / (_e854 * _e854)))) * _e870);
let _e874 = given.uKind[4i];
phi_5379_ = mix(_e840, mix(vec3<f32>(1f, 0.88f, 0.62f), mix(_e874, vec3<f32>(1f, 1f, 1f), vec3<f32>(0.2f, 0.2f, 0.2f)), vec3(max(_e633, 0f))), vec3(_e871));
phi_5372_ = _e871;
}
let _e882 = phi_5379_;
let _e884 = phi_5372_;
phi_5380_ = _e882;
if _e667 {
phi_5380_ = (_e882 * mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(0.34f, 0.42f, 0.58f), vec3((-(_e633) * (1f - (0.6f * _e884))))));
}
let _e893 = phi_5380_;
if _e522 {
phi_5391_ = mix(_e752, vec3<f32>(1f, 0.82f, 0.56f), vec3(_e753));
} else {
if _e535 {
let _e899 = table_0[(select(28i, 24i, _e517) + i32((_e541 * 3.99f)))];
phi_5381_ = _e899;
} else {
phi_5381_ = _e893;
}
let _e901 = phi_5381_;
phi_5391_ = _e901;
}
let _e903 = phi_5391_;
(*a) = _e903;
phi_2248_ = _e535;
if _e535 {
phi_2248_ = _e634;
}
let _e905 = phi_2248_;
if _e905 {
let _e906 = (*a);
let _e909 = given.uKind[2i];
if (_e544 > 0.6f) {
let _e914 = given.uKind[3i];
phi_5392_ = _e914;
} else {
let _e917 = given.uKind[0i];
phi_5392_ = _e917;
}
let _e919 = phi_5392_;
(*a) = mix(_e906, mix((_e909 * 0.42f), mix(_e909, _e919, vec3<f32>(0.3f, 0.3f, 0.3f)), vec3((_e541 * select(1f, 0.55f, (_e517 || _e538))))), vec3(_e633));
}
phi_2288_ = _e535;
if _e535 {
phi_2288_ = _e667;
}
let _e929 = phi_2288_;
if _e929 {
let _e933 = (*a);
(*a) = (_e933 * mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(0.42f, 0.5f, 0.66f), vec3(-(_e633))));
}
if _e538 {
let _e936 = (*a);
(*a) = (_e936 * select(0.45f, 0.8f, _e517));
}
if _e535 {
phi_5393_ = (!(_e517) && (_e544 < 0.3f));
} else {
phi_2325_ = _e517;
if _e517 {
let _e942 = tpGreen;
phi_2325_ = ((_e544 > 0.8f) || (_e942 > 0.5f));
}
let _e946 = phi_2325_;
phi_5393_ = _e946;
}
let _e948 = phi_5393_;
phi_2335_ = _e535;
if _e535 {
phi_2335_ = (_e517 || (_e544 < 0.7f));
}
let _e952 = phi_2335_;
let _e955 = (!(_e517) && !(_e535));
if _e522 {
let _e957 = given.uPad;
phi_5421_ = (0.3f * _e957);
} else {
if _e948 {
let _e959 = tpGreen;
let _e963 = given.uPhrase;
phi_5420_ = ((0.5f - (0.2f * _e959)) * _e963);
} else {
if _e952 {
let _e966 = given.uTexture;
phi_5419_ = (0.55f * _e966);
} else {
if _e955 {
let _e969 = given.uDrone;
let _e971 = (*cy);
phi_5418_ = (((0.5f * _e969) * clamp(((20f * _e971) + 1.8f), 0f, 1f)) * (1f - _e617));
} else {
phi_5418_ = 0.4f;
}
let _e979 = phi_5418_;
phi_5419_ = _e979;
}
let _e981 = phi_5419_;
phi_5420_ = _e981;
}
let _e983 = phi_5420_;
phi_5421_ = _e983;
}
let _e985 = phi_5421_;
let _e986 = (_e522 || _e955);
if _e986 {
phi_5423_ = 1f;
} else {
if (_e535 && _e517) {
let _e989 = given.uTexture;
phi_5422_ = (1f + (0.5f * _e989));
} else {
let _e992 = tpLight;
phi_5422_ = _e992;
}
let _e994 = phi_5422_;
phi_5423_ = _e994;
}
let _e996 = phi_5423_;
phi_5433_ = _e985;
if _e634 {
phi_5433_ = (_e985 * (1f - (0.5f * _e633)));
}
let _e1001 = phi_5433_;
if _e522 {
let _e1007 = given.uKind[1i];
phi_5430_ = _e1007;
} else {
if _e948 {
let _e1010 = given.uKind[3i];
phi_5428_ = _e1010;
} else {
if _e952 {
let _e1013 = given.uKind[2i];
phi_5427_ = _e1013;
} else {
if _e955 {
let _e1016 = given.uKind[0i];
phi_5426_ = _e1016;
} else {
let _e1017 = tpHere;
phi_5426_ = _e1017.xyz;
}
let _e1020 = phi_5426_;
phi_5427_ = _e1020;
}
let _e1022 = phi_5427_;
phi_5428_ = _e1022;
}
let _e1024 = phi_5428_;
phi_5430_ = _e1024;
}
let _e1026 = phi_5430_;
if (((_e522 || _e948) || _e952) || _e955) {
phi_5437_ = 1f;
} else {
let _e1028 = tpHere[3u];
phi_5437_ = _e1028;
}
let _e1030 = phi_5437_;
let _e1031 = (*a);
param_7 = _e1031;
param_8 = _e1026;
param_9 = _e1001;
param_10 = _e1030;
let _e1032 = tpTint_f((&param_7), (&param_8), (&param_9), (&param_10));
(*a) = _e1032;
let _e1033 = (*a);
let _e1034 = (*reg_1);
let _e1042 = table_0[((i32(min(_e1034, 5f)) * 4i) + i32((_e544 * 3.99f)))];
let _e1043 = (*reg_1);
if (_e1043 == 1f) {
let _e1045 = tpGreen;
phi_5438_ = (vec3<f32>(1f, 1f, 1f) - (vec3<f32>(0.25f, 0f, 0.35f) * _e1045));
} else {
phi_5438_ = vec3<f32>(1f, 1f, 1f);
}
let _e1049 = phi_5438_;
(*b_1) = (mix(_e1033, (_e1042 * _e1049), vec3(select(0.45f, 0.3f, _e955))) * (0.15f + (0.85f * _e996)));
if _e634 {
let _e1057 = (*b_1);
let _e1058 = (*a);
if _e522 {
let _e1061 = given.uKind[1i];
let _e1064 = given.uKind[4i];
phi_5440_ = mix(_e1061, _e1064, vec3(_e544));
} else {
if _e535 {
let _e1069 = given.uKind[2i];
phi_5439_ = _e1069;
} else {
let _e1075 = given.uKind[i32(min((_e544 * 5f), 4f))];
let _e1078 = given.uKind[0i];
phi_5439_ = mix(_e1075, _e1078, vec3<f32>(0.4f, 0.4f, 0.4f));
}
let _e1081 = phi_5439_;
phi_5440_ = _e1081;
}
let _e1083 = phi_5440_;
(*b_1) = mix(_e1057, (mix(_e1058, _e1083, vec3<f32>(0.38f, 0.38f, 0.38f)) * (0.3f + (0.7f * _e996))), vec3(_e633));
}
if _e667 {
let _e1090 = (*b_1);
let _e1091 = (*a);
(*b_1) = mix(_e1090, (_e1091 * 1.25f), vec3((-0.85f * _e633)));
}
let _e1096 = (*a);
if _e986 {
phi_5442_ = 0f;
} else {
if (_e535 && _e517) {
let _e1099 = tpGust;
phi_5441_ = (0.3f * _e1099);
} else {
let _e1101 = tpGust;
phi_5441_ = (0.6f * _e1101);
}
let _e1104 = phi_5441_;
phi_5442_ = _e1104;
}
let _e1106 = phi_5442_;
(*a) = mix((_e1096 * _e996), vec3<f32>(1f, 0.96f, 0.82f), vec3(_e1106));
let _e1109 = (*reg_1);
if (_e1109 == 9f) {
let _e1111 = tpHit;
(*a) = mix(_e1111, vec3<f32>(1f, 0.8f, 0.5f), vec3<f32>(0.12f, 0.12f, 0.12f));
let _e1113 = (*a);
(*b_1) = mix(_e1113, vec3<f32>(1f, 0.93f, 0.74f), vec3(select(0.65f, 0.45f, _e517)));
}
return;
}
fn tpShade_f(p_2: ptr<function, vec2<f32>>, reg_2: ptr<function, f32>, dir: ptr<function, vec2<f32>>) -> vec3<f32> {
var A: vec2<f32>;
var H: vec2<f32>;
var pp: vec2<f32>;
var param_11: f32;
var param_12: f32;
var param_13: f32;
var param_14: f32;
var param_15: vec3<f32>;
var param_16: vec3<f32>;
var param_17: f32;
var param_18: f32;
var l: vec4<f32>;
var param_19: vec2<f32>;
var param_20: f32;
var param_21: f32;
var param_22: f32;
var param_23: f32;
var param_24: f32;
var phi_5443_: vec2<f32>;
let _e521 = tsD;
A = _e521;
let _e522 = tsH;
H = _e522;
let _e524 = (*dir)[1u];
let _e527 = (*dir)[0u];
let _e528 = vec2<f32>(-(_e524), _e527);
pp = _e528;
let _e529 = tpL;
let _e530 = (*dir);
let _e531 = dot(_e529, _e530);
let _e532 = tpL;
let _e533 = dot(_e532, _e528);
let _e535 = (*p_2);
let _e536 = (*dir);
let _e538 = A[0u];
let _e542 = A[1u];
tpC = ((_e535 - (_e536 * _e538)) - (_e528 * _e542));
let _e545 = (*p_2);
tpAt = _e545;
let _e547 = (*p_2)[1u];
let _e548 = (*dir)[1u];
let _e549 = A[0u];
let _e553 = pp[1u];
let _e554 = A[1u];
let _e557 = (*reg_2);
param_11 = _e557;
param_12 = ((_e547 - (_e548 * _e549)) - (_e553 * _e554));
let _e558 = tsN;
param_13 = _e558;
let _e559 = tsRow;
param_14 = _e559;
tpPaint_f((&param_11), (&param_12), (&param_13), (&param_14), (&param_15), (&param_16));
let _e560 = param_15;
let _e561 = param_16;
let _e562 = (*reg_2);
let _e564 = tpUnder;
let _e566 = vec3(select(0f, _e564, (_e562 < 1.5f)));
let _e569 = tsN;
let _e570 = A[1u];
let _e572 = H[1u];
let _e573 = (_e570 / _e572);
let _e574 = A[0u];
let _e575 = H[1u];
let _e576 = (_e574 / _e575);
let _e577 = (*reg_2);
param_17 = _e577;
let _e578 = tpTaper_f((&param_17));
param_18 = ((_e576 * 0.13f) + (_e569 * 50f));
let _e582 = tpTri_f((&param_18));
param_19 = (vec2<f32>(((_e573 * 2.6f) + (0.5f * _e582)), ((_e573 * 7f) + _e582)) + (vec2<f32>(91f, 530f) * _e569));
let _e591 = tpN1_f((&param_19));
l = _e591;
let _e592 = A[0u];
let _e594 = H[0u];
let _e596 = H[0u];
let _e597 = H[1u];
param_20 = (_e592 / _e594);
param_21 = _e573;
param_22 = (_e596 / _e597);
param_23 = _e569;
param_24 = _e578;
let _e599 = tpEdge_f((&param_20), (&param_21), (&param_22), (&param_23), (&param_24));
let _e603 = clamp((_e599 * 3f), 0f, 1f);
let _e604 = A[0u];
let _e605 = H[0u];
let _e612 = H[0u];
let _e613 = A[0u];
let _e616 = H[1u];
let _e620 = (1.5f * (1f - clamp((_e599 * 2.3809524f), 0f, 1f)));
let _e622 = l[2u];
let _e625 = l[3u];
let _e627 = H[1u];
let _e631 = given.uRes[1u];
if (((1f - (_e578 * max((_e604 / _e605), 0f))) - abs(_e573)) < (((_e612 - abs(_e613)) / _e616) - 0.3f)) {
phi_5443_ = vec2<f32>(0f, (_e620 * sign(_e573)));
} else {
phi_5443_ = vec2<f32>((_e620 * select(-0.85f, 0.35f, (_e576 > 0f))), 0f);
}
let _e648 = phi_5443_;
let _e650 = (*reg_2);
let _e652 = (*reg_2);
let _e657 = given.uTone;
let _e661 = (((vec2<f32>(0f, ((0.72f * _e622) + ((0.8f * _e625) * clamp((((_e627 * 0.07f) * _e631) - 0.5f), 0f, 1f)))) * _e603) - _e648) * (select(0.65f, 0.5f, ((_e650 == 0f) || (_e652 == 3f))) * (0.75f + (0.5f * _e657))));
let _e662 = -(_e661);
let _e666 = normalize(vec3<f32>(_e662.x, _e662.y, 1f));
let _e668 = l[0u];
let _e671 = l[1u];
let _e680 = max((dot(_e666, vec3<f32>(_e531, _e533, 1.1f)) * 0.9090909f), 0f);
let _e693 = (vec2<f32>(_e531, _e533) * 0.35f);
let _e698 = clamp(dot(_e666, vec3<f32>(_e693.x, _e693.y, 0.937f)), 0f, 1f);
let _e699 = (_e698 * _e698);
let _e700 = (_e699 * _e699);
let _e701 = (_e700 * _e700);
let _e703 = H[1u];
let _e717 = given.uHigh;
return ((mix(mix(_e560, vec3<f32>(0.1f, 0.15f, 0.14f), _e566), mix(_e561, vec3<f32>(0.14f, 0.2f, 0.17f), _e566), vec3(clamp((((3.2f * _e668) + _e671) - 1.75f), 0f, 1f))) * ((mix(vec3<f32>(0.5f, 0.5f, 0.62f), vec3<f32>(1f, 1f, 1f), vec3(clamp(_e680, 0f, 1f))) * (1f + (0.2f * max((_e680 - 1f), 0f)))) * (0.94f + (0.12f * _e657)))) + ((((vec3<f32>(1f, 0.97f, 0.9f) * ((_e701 * _e701) * clamp((((_e703 * _e631) * 0.14f) - 0.3f), 0f, 1f))) * clamp(((2.2f * dot(_e661, _e661)) - 0.09f), 0f, 1f)) * _e603) * (0.08f + (0.6f * _e717))));
}
fn tpStroke_f(k_1: ptr<function, i32>, q_1: ptr<function, vec2<f32>>, sc: ptr<function, vec2<f32>>, cell: ptr<function, vec2<f32>>, ql: ptr<function, vec2<f32>>, M: ptr<function, vec4<f32>>, R: ptr<function, vec4<f32>>, ifx: ptr<function, f32>) {
var ce: vec2<f32>;
var g: vec2<f32>;
var id: vec2<f32>;
var m_1: vec4<f32>;
var h_2: vec2<f32>;
var c_7: vec2<f32>;
var d: vec2<f32>;
var hf: vec2<f32>;
var phi_5336_: vec2<f32>;
var phi_5337_: vec2<f32>;
var phi_5338_: f32;
var phi_5339_: f32;
var phi_5340_: f32;
var phi_5341_: f32;
var phi_5342_: f32;
var phi_5343_: f32;
var phi_5344_: f32;
let _e516 = (*k_1);
let _e517 = (_e516 > 5i);
let _e518 = select(0f, 1f, _e517);
let _e519 = (*cell);
let _e520 = (*sc);
if _e517 {
let _e522 = (*cell);
phi_5336_ = (_e522 * vec2<f32>(1.8f, 2.2f));
} else {
let _e524 = (*cell);
phi_5336_ = _e524;
}
let _e526 = phi_5336_;
ce = _e526;
if _e517 {
let _e527 = (*q_1);
phi_5337_ = ((_e527 * vec2<f32>(0.5556f, 0.4545f)) + vec2<f32>(0.37f, 0.71f));
} else {
let _e530 = (*q_1);
phi_5337_ = _e530;
}
let _e532 = phi_5337_;
g = _e532;
let _e534 = g[1u];
if _e517 {
phi_5338_ = 0f;
} else {
let _e536 = (*k_1);
phi_5338_ = (f32((_e536 / 2i)) - 1f);
}
let _e541 = phi_5338_;
let _e542 = (floor(_e534) + _e541);
let _e544 = fract((_e542 * 0.381966f));
let _e546 = g[0u];
let _e547 = (_e546 + _e544);
if _e517 {
phi_5339_ = floor(_e547);
} else {
let _e551 = (*k_1);
phi_5339_ = (floor((_e547 - 0.5f)) + f32((_e551 & 1i)));
}
let _e556 = phi_5339_;
let _e557 = vec2<f32>(_e556, _e542);
id = _e557;
let _e560 = (*R)[2u];
let _e568 = fract((((_e557.xyxy + vec4((_e560 * 37f))) + vec4((_e518 * 51f))) * vec4<f32>(0.1031f, 0.103f, 0.0973f, 0.1099f)));
let _e573 = (_e568 + vec4(dot(_e568, (_e568.wzxy + vec4<f32>(33.33f, 33.33f, 33.33f, 33.33f)))));
let _e579 = fract(((_e573.xxyz + _e573.yzzw) * _e573.zywx));
m_1 = _e579;
let _e585 = fract(((_e579.xy * 91.7f) + (_e579.zw * 37.3f)));
h_2 = _e585;
let _e587 = id[0u];
let _e595 = ((vec2<f32>((_e587 - _e544), _e542) + vec2<f32>(0.5f, 0.5f)) + ((_e585 - vec2<f32>(0.5f, 0.5f)) * select(vec2<f32>(0.36f, 0.6f), vec2<f32>(0.16f, 0.14f), vec2(_e517))));
c_7 = _e595;
let _e598 = (*sc);
let _e599 = (((_e532 - _e595) * _e526) * _e598);
d = _e599;
let _e601 = m_1[0u];
if _e517 {
let _e604 = (*R)[0u];
phi_5340_ = (0.5f * _e604);
} else {
let _e607 = (*R)[0u];
phi_5340_ = _e607;
}
let _e609 = phi_5340_;
let _e610 = ((_e601 - 0.5f) * _e609);
let _e612 = given.uTime;
let _e615 = m_1[2u];
let _e617 = fract(((_e612 * 0.015625f) + _e615));
if _e517 {
let _e622 = (*R)[3u];
let _e626 = m_1[1u];
phi_5341_ = (clamp((12f - (12f * _e617)), 0f, 1f) * clamp(((1f + (3f * _e622)) - (2.7f * _e626)), 0f, 1f));
} else {
phi_5341_ = 1f;
}
let _e632 = phi_5341_;
let _e634 = (*M)[0u];
let _e635 = (*M);
let _e640 = (*R)[1u];
let _e645 = c_7[0u];
let _e647 = ce[0u];
let _e650 = (*M)[3u];
tsIn = (900f * min(((_e634 - dot(_e635.yz, _e599)) + (_e640 * (_e544 - 0.5f))), ((_e645 * _e647) + _e650)));
let _e654 = tpLong;
let _e656 = m_1[1u];
let _e660 = m_1[0u];
hf = ((_e519 * _e520) * vec2<f32>((_e654 * (0.82f + (0.18f * _e656))), (0.68f + (0.22f * _e660))));
let _e667 = given.uOwn[5i];
if (_e667 != 0f) {
let _e675 = m_1[2u];
let _e681 = hf;
hf = (_e681 * (vec2<f32>(1f, (1f - (0.36f * abs(_e667)))) * (1f - ((max(_e667, 0f) * 0.85f) * (1f - smoothstep(0.35f, 0.5f, _e675))))));
}
if _e517 {
phi_5342_ = (0.85f * min((0.12f + (20f * _e617)), 1f));
} else {
phi_5342_ = 1f;
}
let _e688 = phi_5342_;
let _e690 = d[0u];
let _e692 = d[1u];
let _e694 = (_e690 + (_e610 * _e692));
if _e517 {
let _e697 = hf[0u];
phi_5343_ = (_e694 + ((0.85f - _e688) * _e697));
} else {
phi_5343_ = _e694;
}
let _e701 = phi_5343_;
let _e702 = d[1u];
let _e703 = d[0u];
let _e707 = m_1[3u];
let _e712 = (*ifx);
tsD = vec2<f32>(_e701, ((_e702 - (_e610 * _e703)) + (((((_e707 - 0.5f) * 0.65f) * _e694) * _e694) * _e712)));
let _e716 = hf;
if _e517 {
phi_5344_ = (0.5f + (0.3f * _e632));
} else {
phi_5344_ = 1f;
}
let _e720 = phi_5344_;
tsH = (_e716 * vec2<f32>(_e688, _e720));
tsW = _e632;
let _e723 = tsD;
let _e725 = (*ql)[0u];
let _e727 = (*ql)[1u];
let _e730 = (*ql)[1u];
let _e731 = (*ql)[0u];
let _e736 = tsH[1u];
tsS = (_e723 + ((vec2<f32>((_e725 + (_e610 * _e727)), (_e730 - (_e610 * _e731))) * _e736) * 0.3f));
let _e740 = m_1[3u];
tsN = _e740;
tsDa = _e610;
let _e742 = c_7[1u];
let _e744 = ce[1u];
tsRow = (_e742 * _e744);
let _e746 = (*R)[2u];
let _e750 = h_2[0u];
tsZ = (((_e746 * 3f) + _e518) + (0.98f * _e750));
return;
}
fn tpLay_f(y: ptr<function, i32>) {
var Q: vec4<f32>;
var E: vec4<f32>;
var R_1: vec4<f32>;
var M_1: vec4<f32>;
var param_25: f32;
var param_26: i32;
var param_27: vec2<f32>;
var param_28: vec2<f32>;
var param_29: vec2<f32>;
var param_30: vec2<f32>;
var param_31: vec4<f32>;
var param_32: vec4<f32>;
var param_33: f32;
var ih: vec2<f32>;
var us: vec2<f32>;
var ub: vec2<f32>;
var param_34: f32;
var param_35: f32;
var param_36: f32;
var param_37: f32;
var param_38: f32;
var phi_5345_: i32;
var phi_1354_: bool;
var phi_1355_: bool;
var phi_1399_: bool;
var phi_1408_: bool;
var phi_5350_: i32;
var phi_5351_: vec3<f32>;
var phi_5352_: vec3<f32>;
let _e522 = (*y);
let _e524 = tpQ[_e522];
Q = _e524;
let _e525 = (*y);
let _e527 = tpE[_e525];
E = _e527;
let _e528 = (*y);
let _e530 = tpR[_e528];
R_1 = _e530;
let _e531 = (*y);
let _e533 = tpM[_e531];
M_1 = _e533;
let _e535 = R_1[2u];
param_25 = _e535;
let _e536 = tpTaper_f((&param_25));
let _e538 = E[0u];
let _e540 = Q[2u];
let _e544 = _e527.xy;
let _e547 = E[3u];
let _e550 = E[2u];
let _e551 = vec2<f32>(-(_e547), _e550);
let _e552 = tpL;
let _e553 = _e527.zw;
let _e555 = tpL;
let _e558 = M_1;
let _e559 = _e558.yz;
let _e560 = dot(_e559, _e553);
let _e561 = dot(_e559, _e551);
M_1[1u] = _e560;
M_1[2u] = _e561;
phi_5345_ = 0i;
loop {
let _e566 = phi_5345_;
if (_e566 < 7i) {
param_26 = _e566;
param_27 = (_e524.xy / _e544);
param_28 = _e524.zw;
param_29 = _e544;
param_30 = vec2<f32>(dot(_e552, _e553), dot(_e555, _e551));
let _e569 = M_1;
param_31 = _e569;
param_32 = _e530;
param_33 = (1f / (_e538 * _e540));
tpStroke_f((&param_26), (&param_27), (&param_28), (&param_29), (&param_30), (&param_31), (&param_32), (&param_33));
let _e570 = tsH;
let _e571 = (vec2<f32>(1f, 1f) / _e570);
ih = _e571;
let _e572 = tsS;
let _e573 = (_e572 * _e571);
us = _e573;
let _e574 = tsD;
let _e575 = (_e574 * _e571);
ub = _e575;
let _e577 = tsH[0u];
let _e579 = ih[1u];
let _e580 = (_e577 * _e579);
let _e581 = tsIn;
let _e583 = tsW;
let _e585 = ((_e581 <= 0f) || (_e583 <= 0f));
phi_1355_ = _e585;
if !(_e585) {
let _e589 = any((abs(_e573) > vec2<f32>(1f, 1f)));
phi_1354_ = _e589;
if _e589 {
let _e591 = tpPx;
phi_1354_ = any((abs(_e575) > (vec2<f32>(1f, 1f) + (_e571 * _e591))));
}
let _e597 = phi_1354_;
phi_1355_ = _e597;
}
let _e599 = phi_1355_;
if _e599 {
continue;
}
let _e601 = ub[0u];
param_34 = _e601;
let _e603 = ub[1u];
param_35 = _e603;
param_36 = _e580;
let _e604 = tsN;
param_37 = _e604;
param_38 = _e536;
let _e605 = tpEdge_f((&param_34), (&param_35), (&param_36), (&param_37), (&param_38));
let _e607 = tsH[1u];
let _e611 = given.uRes[1u];
let _e614 = tsIn;
let _e617 = tsW;
let _e618 = (clamp(min((((_e605 * _e607) * _e611) + 0.5f), _e614), 0f, 1f) * _e617);
let _e619 = (_e618 > 0.004f);
phi_1399_ = _e619;
if _e619 {
let _e620 = tsZ;
let _e622 = tpTop[0u];
phi_1399_ = (_e620 > _e622);
}
let _e625 = phi_1399_;
phi_1408_ = _e619;
if _e619 {
let _e626 = tsZ;
let _e628 = tpTop[1u];
phi_1408_ = (_e626 > _e628);
}
let _e631 = phi_1408_;
let _e632 = (*y);
let _e634 = ((_e632 * 8i) + _e566);
if _e625 {
let _e635 = tpK1_;
phi_5350_ = _e635;
} else {
let _e636 = tpK2_;
phi_5350_ = select(_e636, _e634, _e631);
}
let _e639 = phi_5350_;
tpK2_ = _e639;
let _e640 = tpK1_;
tpK1_ = select(_e640, _e634, _e625);
if _e625 {
let _e642 = tsZ;
let _e644 = tpTop[0u];
phi_5352_ = vec3<f32>(_e642, _e644, _e618);
} else {
if _e631 {
let _e647 = tpTop[0u];
let _e648 = tsZ;
let _e650 = tpTop[2u];
phi_5351_ = vec3<f32>(_e647, _e648, _e650);
} else {
let _e652 = tpTop;
phi_5351_ = _e652;
}
let _e654 = phi_5351_;
phi_5352_ = _e654;
}
let _e656 = phi_5352_;
tpTop = _e656;
let _e657 = tsW;
let _e659 = us[1u];
let _e663 = us[0u];
let _e667 = us[0u];
let _e674 = tsIn;
let _e677 = (_e657 * clamp(min((min(((1f - abs(_e659)) - (_e536 * max(_e663, 0f))), (((1f - abs(_e667)) * _e580) - 0.4f)) * 4f), _e674), 0f, 1f));
let _e679 = tsZ;
let _e680 = tpZs;
let _e682 = ((_e677 > 0f) && (_e679 > _e680));
let _e683 = tsZ;
let _e684 = tpZs;
tpZs = select(_e684, _e683, _e682);
let _e686 = tpSh;
tpSh = select(_e686, _e677, _e682);
continue;
} else {
break;
}
continuing {
phi_5345_ = (_e566 + 1i);
}
}
return;
}
fn hash11_f(n_1: ptr<function, f32>) -> f32 {
let _e501 = (*n_1);
return fract((sin((_e501 * 127.1f)) * 43758.547f));
}
fn tpTrees_f(p_3: ptr<function, vec2<f32>>, foot: ptr<function, f32>) -> vec4<f32> {
var param_39: f32;
var param_40: f32;
var phi_5334_: f32;
let _e505 = (*p_3)[0u];
let _e508 = floor(((_e505 + 0.07f) * 3.2258065f));
param_39 = ((_e508 * 3.1f) + 2f);
let _e511 = hash11_f((&param_39));
let _e513 = (0.05f + (0.035f * _e511));
param_40 = ((_e508 * 7.3f) + 1f);
let _e516 = hash11_f((&param_40));
let _e521 = given.uOwn[6i];
let _e531 = (*p_3)[1u];
let _e532 = (*foot);
let _e535 = max(((0.28f + (0.3f * _e516)) * min(1f, (-1.6f * _e521))), 0.01f);
let _e536 = (((_e531 - _e532) + 0.05f) / _e535);
let _e537 = (*p_3)[0u];
let _e539 = (*p_3)[1u];
let _e545 = ((_e537 - ((((_e508 + 0.36f) + (0.28f * _e511)) * 0.31f) - 0.07f)) - (0.012f * sin(((_e539 * 22f) + (_e508 * 2f)))));
let _e548 = sqrt((max(_e536, 0f) + 0.02f));
let _e549 = (1.75f * _e548);
let _e550 = (1f - _e536);
if (_e536 < 0f) {
phi_5334_ = -0.05f;
} else {
phi_5334_ = ((_e513 * (_e549 * _e550)) - abs(_e545));
}
let _e562 = phi_5334_;
return vec4<f32>(_e562, select(1f, -1f, (_e545 > 0f)), (((((0.875f * _e550) / _e548) - _e549) * _e513) / _e535), _e508);
}
fn tpLean_f(h_3: ptr<function, f32>, k_2: ptr<function, f32>) -> f32 {
let _e502 = (*k_2);
let _e503 = (*h_3);
let _e505 = (*h_3);
let _e507 = (*h_3);
return (_e502 * ((0.2f * _e503) + ((0.9f * _e505) * _e507)));
}
fn tpGrass_f(x_2: ptr<function, f32>) -> vec2<f32> {
let _e501 = (*x_2);
let _e504 = (*x_2);
let _e509 = given.uOwn[2i];
let _e514 = (*x_2);
let _e520 = (*x_2);
return vec2<f32>(((((((0.15f * _e501) + 0.13f) * _e504) - 0.185f) + (select(0.3f, 0.34f, (_e509 > 0f)) * _e509)) + (0.045f * sin(((_e514 * 6.1f) + 2f)))), ((0.3f * _e520) + 0.13f));
}
fn rot_f(a_1: ptr<function, f32>) -> mat2x2<f32> {
let _e501 = (*a_1);
let _e502 = cos(_e501);
let _e503 = (*a_1);
let _e504 = sin(_e503);
return mat2x2<f32>(vec2<f32>(_e502, -(_e504)), vec2<f32>(_e504, _e502));
}
fn tpTurn_f(p_4: ptr<function, vec2<f32>>) {
var c_8: vec2<f32>;
var w_1: vec2<f32>;
var d_1: vec2<f32>;
var g_1: vec2<f32>;
var h_4: vec2<f32>;
var q_2: vec2<f32>;
var param_41: f32;
var b_2: vec2<f32>;
var d_2: vec2<f32>;
let _e512 = given.uOwn[3i];
let _e515 = (max(-(_e512), 0f) * 1.12f);
let _e516 = max(_e512, 0f);
if (_e516 > 0f) {
let _e518 = (*p_4);
let _e520 = given.uVar;
let _e524 = (_e518 - select(vec2<f32>(0.2f, 0.17f), vec2<f32>(-0.36f, 0.2f), vec2((_e520 < 0.5f))));
c_8 = _e524;
let _e525 = (*p_4);
w_1 = ((_e525 * vec2<f32>(6.2f, 4f)) + vec2<f32>(0.6f, 1f));
let _e528 = dot(_e524, _e524);
let _e531 = exp((_e528 * -5f));
let _e534 = tpQ[0i][1u];
let _e536 = w_1[0u];
let _e540 = w_1[1u];
let _e544 = (1f - _e531);
let _e546 = (2f * _e531);
let _e548 = c_8[0u];
let _e550 = c_8[0u];
let _e556 = tpE[0i];
d_1 = _e556.zw;
let _e559 = d_1[1u];
let _e562 = d_1[0u];
let _e566 = ((_e524 * -10f) * _e531);
let _e567 = w_1[0u];
let _e569 = w_1[1u];
let _e573 = c_8[0u];
let _e574 = c_8[0u];
h_4 = vec2<f32>((sin(_e567) * cos((_e569 * 1.1f))), (_e573 * _e574));
let _e577 = w_1[0u];
let _e580 = w_1[1u];
let _e584 = w_1[0u];
let _e587 = w_1[1u];
let _e595 = h_4[0u];
let _e600 = h_4[1u];
let _e602 = c_8[0u];
g_1 = (vec2<f32>((-(_e559) / _e562), 1f) + (((((vec2<f32>(((6.2f * cos(_e577)) * cos((_e580 * 1.1f))), ((-4.4f * sin(_e584)) * sin((_e587 * 1.1f)))) * 0.15f) * _e544) - (_e566 * (0.15f * _e595))) + (((_e566 * _e600) + vec2<f32>((_e546 * _e602), 0f)) * 2f)) * _e516));
let _e611 = g_1[1u];
g_1[1u] = max(_e611, 0.35f);
let _e613 = g_1;
let _e614 = length(_e613);
let _e617 = tpQ[0i][0u];
let _e618 = g_1[1u];
tpQ[0i] = vec4<f32>(_e617, (_e534 + (_e516 * ((((0.15f * sin(_e536)) * cos((_e540 * 1.1f))) * _e544) + ((_e546 * _e548) * _e550)))), clamp((_e614 / _e618), 1f, 2.2f), (1f / _e614));
let _e624 = g_1[1u];
let _e626 = g_1[0u];
let _e630 = (vec2<f32>(_e624, -(_e626)) / vec2(_e614));
tpE[0i][2u] = _e630.x;
tpE[0i][3u] = _e630.y;
}
if (_e515 > 0f) {
param_41 = _e515;
let _e638 = rot_f((&param_41));
let _e639 = (*p_4);
q_2 = (_e638 * _e639);
let _e642 = given.uVar;
b_2 = select(vec2<f32>(0.14f, -0.04f), vec2<f32>(0.065f, -0.08f), vec2((_e642 < 0.5f)));
let _e648 = tpQ[0i];
let _e651 = q_2[0u];
let _e653 = q_2[1u];
let _e655 = b_2[0u];
let _e656 = q_2[0u];
let _e659 = b_2[1u];
let _e661 = q_2[0u];
let _e665 = vec2(smoothstep(0f, 0.5f, _e515));
let _e666 = mix(_e648.xy, vec2<f32>(_e651, (_e653 + (((_e655 * _e656) + _e659) * _e661))), _e665);
q_2 = _e666;
let _e667 = b_2[0u];
let _e669 = q_2[0u];
let _e671 = b_2[1u];
d_2 = normalize(vec2<f32>(1f, -((((2f * _e667) * _e669) + _e671))));
tpQ[0i][0u] = _e666.x;
tpQ[0i][1u] = _e666.y;
let _e683 = tpE[0i];
let _e686 = d_2[0u];
let _e687 = cos(_e515);
let _e690 = d_2[1u];
let _e691 = sin(_e515);
let _e694 = d_2[0u];
let _e696 = d_2[1u];
let _e700 = mix(_e683.zw, vec2<f32>(((_e686 * _e687) - (_e690 * _e691)), ((_e694 * _e691) + (_e696 * _e687))), _e665);
tpE[0i][2u] = _e700.x;
tpE[0i][3u] = _e700.y;
let _e707 = tpE[0i];
let _e709 = normalize(_e707.zw);
tpE[0i][2u] = _e709.x;
tpE[0i][3u] = _e709.y;
}
return;
}
fn tpHedge_f(x_3: ptr<function, f32>) -> vec2<f32> {
var y_1: vec4<f32>;
let _e502 = (*x_3);
let _e505 = ((vec4(_e502) - vec4<f32>(0.49f, 0.28f, -0.62f, -0.2f)) * vec4<f32>(7.5f, 8f, 8f, 7f));
let _e509 = (vec4<f32>(1f, 1f, 1f, 1f) / (vec4<f32>(1f, 1f, 1f, 1f) + ((_e505 * 0.6f) * _e505)));
y_1 = _e509;
let _e510 = (*x_3);
let _e516 = _e509.xyz;
let _e528 = y_1[3u];
let _e529 = y_1[3u];
return (vec2<f32>(((0.036f + (0.014f * sin(((_e510 * 9f) + 1f)))) + dot(vec3<f32>(0.11f, 0.065f, 0.03f), (_e516 * _e516))), (-19f * dot(vec3<f32>(0.11f, 0.065f, 0.03f), (((_e505.xyz * _e516) * _e516) * _e516)))) * (1f - (_e528 * _e529)));
}
fn tpCrestWas_f(x_4: ptr<function, f32>) -> vec2<f32> {
let _e501 = (*x_4);
(*x_4) = ((_e501 * 1.5f) - 0.25f);
let _e504 = (*x_4);
let _e507 = (*x_4);
let _e509 = (*x_4);
let _e511 = (*x_4);
let _e514 = (*x_4);
let _e516 = (*x_4);
return vec2<f32>(((0.135f + (0.13f * _e504)) - (((0.0205f * _e507) * _e509) * _e511)), (0.195f - ((0.092f * _e514) * _e516)));
}
fn tpCrest_f(x_5: ptr<function, f32>) -> vec2<f32> {
var param_42: f32;
var e: vec2<f32>;
var phi_5332_: vec2<f32>;
var phi_5333_: vec2<f32>;
let _e503 = (*x_5);
param_42 = _e503;
let _e504 = tpCrestWas_f((&param_42));
let _e507 = given.uOwn[2i];
phi_5332_ = _e504;
if (_e507 < 0f) {
let _e509 = (*x_5);
let _e514 = (*x_5);
phi_5332_ = mix(_e504, vec2<f32>((-0.13f + (0.012f * sin((_e509 * 3f)))), (0.036f * cos((_e514 * 3f)))), vec2(-(_e507)));
}
let _e523 = phi_5332_;
phi_5333_ = _e523;
if (_e507 > 0f) {
let _e525 = (*x_5);
let _e528 = ((vec2(_e525) + vec2<f32>(0.1f, -0.52f)) * vec2<f32>(3f, 4.2f));
let _e531 = sqrt(((_e528 * _e528) + vec2<f32>(0.02f, 0.02f)));
let _e535 = (vec2<f32>(0.5f, 0.27f) * exp((-(_e531) * 1.15f)));
e = _e535;
let _e537 = e[0u];
let _e540 = e[1u];
let _e542 = (*x_5);
let _e551 = (*x_5);
phi_5333_ = mix(_e523, vec2<f32>((((-0.1f + _e537) + _e540) + (0.016f * sin((_e542 * 13f)))), ((-1.15f * dot(_e535, ((_e528 / _e531) * vec2<f32>(3f, 4.2f)))) + (0.208f * cos((_e551 * 13f))))), vec2(_e507));
}
let _e560 = phi_5333_;
return _e560;
}
fn tpBump_f(x_6: ptr<function, f32>) -> f32 {
let _e501 = (*x_6);
let _e503 = (*x_6);
let _e506 = (1f / (1f + ((0.6f * _e501) * _e503)));
return (_e506 * _e506);
}
fn band_f(x_7: ptr<function, f32>) -> f32 {
let _e501 = (*x_7);
let _e503 = (clamp(_e501, 0f, 1f) * 15f);
let _e505 = i32(floor(_e503));
let _e508 = given.uBands[_e505];
let _e513 = given.uBands[min((_e505 + 1i), 15i)];
return mix(_e508, _e513, fract(_e503));
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_327_: bool;
var phi_334_: bool;
var phi_341_: bool;
let _e502 = (*uv)[0u];
let _e503 = (_e502 < 0f);
phi_327_ = _e503;
if !(_e503) {
let _e505 = (*uv)[0u];
phi_327_ = (_e505 > 1f);
}
let _e508 = phi_327_;
phi_334_ = _e508;
if !(_e508) {
let _e511 = (*uv)[1u];
phi_334_ = (_e511 < 0f);
}
let _e514 = phi_334_;
phi_341_ = _e514;
if !(_e514) {
let _e517 = (*uv)[1u];
phi_341_ = (_e517 > 1f);
}
let _e520 = phi_341_;
if _e520 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e521 = (*uv);
let _e522 = textureSample(uMapT, uMapS, _e521);
return _e522;
}
fn noise_f(p_5: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_43: vec2<f32>;
var param_44: vec2<f32>;
var param_45: vec2<f32>;
var param_46: vec2<f32>;
let _e506 = (*p_5);
let _e507 = floor(_e506);
let _e508 = (*p_5);
let _e509 = fract(_e508);
f = ((_e509 * _e509) * (vec2<f32>(3f, 3f) - (_e509 * 2f)));
param_43 = _e507;
let _e514 = hash21_f((&param_43));
param_44 = (_e507 + vec2<f32>(1f, 0f));
let _e516 = hash21_f((&param_44));
let _e518 = f[0u];
param_45 = (_e507 + vec2<f32>(0f, 1f));
let _e521 = hash21_f((&param_45));
param_46 = (_e507 + vec2<f32>(1f, 1f));
let _e523 = hash21_f((&param_46));
let _e524 = f[0u];
let _e527 = f[1u];
return mix(mix(_e514, _e516, _e518), mix(_e521, _e523, _e524), _e527);
}
fn render_f(p_6: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_47: vec3<f32>;
var param_48: vec3<f32>;
var param_49: f32;
var param_50: f32;
var param_51: vec2<f32>;
var param_52: vec2<f32>;
var param_53: f32;
var param_54: f32;
var param_55: f32;
var param_56: f32;
var cr: vec2<f32>;
var param_57: f32;
var hg: vec2<f32>;
var param_58: f32;
var ground: vec3<f32>;
var s: vec2<f32>;
var w_2: vec2<f32>;
var param_59: vec2<f32>;
var gg: vec2<f32>;
var param_60: f32;
var param_61: f32;
var ca: vec2<f32>;
var param_62: vec2<f32>;
var param_63: f32;
var param_64: f32;
var param_65: f32;
var param_66: f32;
var f_1: vec2<f32>;
var param_67: f32;
var param_68: f32;
var tr: vec4<f32>;
var param_69: vec2<f32>;
var param_70: f32;
var param_71: vec2<f32>;
var param_72: vec2<f32>;
var param_73: i32;
var hd: vec2<f32>;
var hh: vec2<f32>;
var param_74: f32;
var param_75: f32;
var param_76: f32;
var param_77: f32;
var param_78: f32;
var E_1: vec4<f32>;
var R_2: vec4<f32>;
var dir_1: vec2<f32>;
var param_79: i32;
var param_80: vec2<f32>;
var param_81: vec2<f32>;
var param_82: vec2<f32>;
var param_83: vec2<f32>;
var param_84: vec4<f32>;
var param_85: vec4<f32>;
var param_86: f32;
var param_87: vec2<f32>;
var param_88: f32;
var param_89: vec2<f32>;
var phi_3317_: bool;
var phi_5445_: f32;
var phi_5446_: vec3<f32>;
var phi_5457_: vec3<f32>;
var phi_5465_: vec2<f32>;
var phi_5462_: vec2<f32>;
var phi_5458_: i32;
var phi_5468_: i32;
var phi_3810_: bool;
var phi_5478_: i32;
var phi_5447_: vec3<f32>;
var phi_5448_: vec3<f32>;
var phi_3973_: bool;
var phi_3974_: bool;
var phi_5450_: i32;
var phi_4035_: bool;
var phi_5456_: i32;
var phi_5479_: i32;
var phi_5540_: vec2<f32>;
var phi_5519_: vec2<f32>;
var phi_5504_: vec2<f32>;
var phi_5477_: i32;
var phi_5475_: vec2<f32>;
var phi_5484_: i32;
var phi_5483_: i32;
var phi_4310_: bool;
var phi_5480_: i32;
var phi_4344_: bool;
var phi_5574_: vec2<f32>;
var phi_4383_: bool;
var phi_4390_: bool;
var phi_5485_: vec3<f32>;
var phi_5486_: vec3<f32>;
var phi_5487_: vec3<f32>;
var phi_5488_: i32;
var phi_5528_: i32;
var phi_5567_: vec3<f32>;
var phi_5530_: vec3<f32>;
var phi_5529_: i32;
var phi_5549_: f32;
var phi_5551_: f32;
var phi_4666_: bool;
var phi_5563_: vec3<f32>;
var phi_5584_: vec3<f32>;
var phi_5586_: vec3<f32>;
var phi_5585_: vec3<f32>;
var phi_5597_: vec3<f32>;
var phi_5583_: vec3<f32>;
var local: vec3<f32>;
var local_1: vec3<f32>;
var local_2: vec3<f32>;
var local_3: vec3<f32>;
let _e560 = given.uRes[1u];
tpPx = (1f / _e560);
let _e564 = given.uOwn[0i];
let _e565 = (_e564 == 0f);
phi_3317_ = _e565;
if _e565 {
let _e568 = given.uOwn[1i];
phi_3317_ = (_e568 == 0f);
}
let _e571 = phi_3317_;
if _e571 {
phi_5445_ = 1f;
} else {
let _e575 = given.uOwn[1i];
phi_5445_ = max(1f, exp2(((_e564 * 1.15f) + (max(_e575, 0f) * 0.8f))));
}
let _e582 = phi_5445_;
tpBig = _e582;
let _e584 = given.uLow;
tpLong = (0.68f + (0.16f * _e584));
let _e588 = given.uLoop;
tpL = (vec2<f32>(-0.82f, 0.57f) + (vec2<f32>(0.57f, 0.82f) * (0.2f * cos((6.2831855f * _e588)))));
tpTop = vec3<f32>(-1f, -1f, 1f);
tpK2_ = -1i;
tpK1_ = -1i;
tpZs = -1f;
tpSh = 0f;
tpUnder = 0f;
let _e596 = given.uKind[4i];
let _e600 = given.uKind[4i][0u];
let _e604 = given.uKind[4i][1u];
let _e608 = given.uKind[4i][2u];
tpHit = (_e596 / vec3(max(max(_e600, max(_e604, _e608)), 0.1f)));
let _e614 = tpHit;
let _e617 = tpHit;
tpHit = (_e617 * (vec3<f32>(0.25f, 0.25f, 0.25f) + (_e614 * 0.75f)));
let _e620 = given.uVar;
let _e621 = (_e620 < 0.5f);
if _e621 {
let _e623 = given.uDrone;
param_47 = vec3<f32>(0.36f, 0.27f, 0.44f);
let _e627 = given.uKind[0i];
param_48 = _e627;
param_49 = (_e623 * 0.8f);
param_50 = 1f;
let _e628 = tpTint_f((&param_47), (&param_48), (&param_49), (&param_50));
phi_5446_ = _e628;
} else {
phi_5446_ = vec3<f32>(0.28f, 0.42f, 0.46f);
}
let _e630 = phi_5446_;
tpDeep = _e630;
let _e632 = (*p_6)[0u];
let _e635 = clamp(((_e632 * 0.5555556f) + 0.5f), 0f, 1f);
let _e636 = (*p_6);
let _e639 = given.uTime;
param_51 = ((_e636 * vec2<f32>(2f, 4.4f)) + vec2<f32>((_e639 * -0.012f), 3f));
let _e644 = noise_f((&param_51));
let _e646 = (*p_6)[1u];
param_52 = vec2<f32>(_e635, clamp((0.6f - (1.1f * _e646)), 0f, 1f));
let _e651 = piece_f((&param_52));
tpHere = _e651;
tpCloud = _e644;
let _e653 = given.uEnergy;
param_53 = _e635;
let _e655 = band_f((&param_53));
let _e659 = (*p_6)[0u];
param_54 = ((_e659 - 0.3f) * 1.6f);
let _e662 = tpBump_f((&param_54));
tpLight = ((1f + ((0.2f * _e653) * _e655)) * (0.76f + (0.32f * clamp((((2.8f * _e644) + (0.84f * _e662)) - 1.1f), 0f, 1f))));
let _e671 = given.uCue;
let _e672 = (*p_6)[0u];
let _e673 = (*p_6)[1u];
param_55 = ((((_e672 - (0.3f * _e673)) + 0.6f) - (1.6f * (1f - _e671))) * 4f);
let _e681 = tpBump_f((&param_55));
tpGust = (_e671 * _e681);
tpGreen = 0f;
tpFar = 0f;
param_56 = (_e639 * 0.0173f);
let _e684 = tpTri_f((&param_56));
let _e685 = (_e684 - 0.5f);
if _e621 {
let _e686 = (*p_6)[0u];
param_57 = _e686;
let _e687 = tpCrest_f((&param_57));
cr = _e687;
let _e688 = (*p_6)[1u];
let _e690 = cr[0u];
let _e691 = (_e688 - _e690);
let _e693 = cr[1u];
let _e694 = (*p_6)[0u];
param_58 = _e694;
let _e695 = tpHedge_f((&param_58));
hg = _e695;
let _e697 = hg[0u];
let _e699 = hg[1u];
if (_e691 > 0f) {
phi_5457_ = select(vec3<f32>(0.74f, 0.76f, 0.74f), vec3<f32>(0.1f, 0.14f, 0.13f), vec3((_e691 < (_e697 - 0.008f))));
} else {
phi_5457_ = vec3<f32>(0.3f, 0.2f, 0.22f);
}
let _e706 = phi_5457_;
ground = _e706;
tpUnder = (smoothstep(-0.012f, -0.004f, _e691) * (1f - smoothstep(-0.014f, -0.006f, (_e691 - _e697))));
let _e714 = clamp((_e691 * -1.67f), 0f, 1f);
tpHi = clamp((_e691 * 2f), 0f, 1f);
let _e718 = given.uSpace;
tpFar = ((0.08f + (0.4f * _e718)) * clamp((1f - (3f * _e714)), 0f, 1f));
let _e730 = (*p_6)[0u];
let _e735 = (*p_6)[0u];
tpGreen = ((clamp(((25f * _e714) - 0.5f), 0f, 1f) * clamp(((4.2f - (16f * _e714)) - (0.8f * _e730)), 0f, 1f)) * clamp((0.9f - (5.5f * _e735)), 0f, 1f));
let _e740 = (*p_6)[0u];
let _e742 = (*p_6)[1u];
let _e745 = (*p_6)[0u];
let _e747 = (*p_6)[1u];
s = vec2<f32>(((0.9801f * _e740) + (0.1987f * _e742)), ((-0.1987f * _e745) + (0.9801f * _e747)));
let _e751 = (*p_6);
let _e755 = given.uOwn[2i];
let _e762 = given.uOwn[7i];
let _e763 = max(_e762, 0f);
let _e767 = (((_e751 - vec2<f32>(0.36f, 0.66f)) - vec2<f32>(0f, (0.3f * min(_e755, 0f)))) + vec2<f32>((0.36f * _e763), (0.2f * _e763)));
w_2 = _e767;
let _e769 = max(length(_e767), 0.05f);
let _e770 = log(_e769);
let _e772 = w_2[0u];
let _e774 = w_2[1u];
let _e776 = atan2(_e772, (0.00001f - _e774));
let _e778 = s[0u];
let _e789 = w_2[1u];
let _e790 = w_2[0u];
let _e795 = vec2(_e769);
phi_5465_ = (((_e767 * 0.91309f) + (vec2<f32>(_e789, -(_e790)) * 0.40776f)) / _e795);
phi_5462_ = vec2<f32>(((_e770 * 0.91309f) - (_e776 * 0.40776f)), ((_e770 * 0.40776f) + (_e776 * 0.91309f)));
if (_e762 != 0f) {
let _e803 = ((0.42f - (0.42f * _e763)) + (0.95f * max(-(_e762), 0f)));
let _e804 = cos(_e803);
let _e805 = sin(_e803);
let _e814 = w_2[1u];
let _e815 = w_2[0u];
phi_5465_ = (((_e767 * _e804) + (vec2<f32>(_e814, -(_e815)) * _e805)) / _e795);
phi_5462_ = vec2<f32>(((_e770 * _e804) - (_e776 * _e805)), ((_e770 * _e805) + (_e776 * _e804)));
}
let _e822 = phi_5465_;
let _e824 = phi_5462_;
let _e825 = tpBig;
phi_5458_ = 0i;
if (_e691 > (-0.015f * _e825)) {
let _e828 = s[0u];
let _e830 = s[1u];
let _e831 = s[0u];
let _e834 = s[0u];
tpQ[0i] = vec4<f32>(_e828, (_e830 + (((0.065f * _e831) - 0.08f) * _e834)), 1f, 1f);
let _e840 = normalize(vec2<f32>(1f, (0.28f - (0.13f * _e778))));
tpE[0i] = vec4<f32>(0.15f, 0.04f, _e840.x, _e840.y);
let _e847 = given.uOwn[3i];
if (_e847 != 0f) {
let _e849 = (*p_6);
param_59 = _e849;
tpTurn_f((&param_59));
}
tpM[0i] = vec4<f32>((_e691 + 0.03f), -(_e693), 1f, 99f);
let _e855 = given.uPad;
tpR[0i] = vec4<f32>(0.3f, 0f, 0f, _e855);
phi_5458_ = 1i;
}
let _e859 = phi_5458_;
let _e860 = tpBig;
phi_5468_ = _e859;
if (_e691 < (0.025f * _e860)) {
tpQ[_e859] = vec4<f32>(_e824.x, _e824.y, _e769, _e769);
tpE[_e859] = vec4<f32>(0.17f, 0.038f, _e822.x, _e822.y);
tpM[_e859] = vec4<f32>((-0.004f - _e691), _e693, -1f, 99f);
let _e875 = given.uDrone;
tpR[_e859] = vec4<f32>(0.22f, 0f, 1f, _e875);
phi_5468_ = (_e859 + 1i);
}
let _e880 = phi_5468_;
let _e881 = tpBig;
let _e883 = (_e691 > (-0.035f * _e881));
phi_3810_ = _e883;
if _e883 {
let _e884 = tpBig;
phi_3810_ = (_e691 < (_e697 + (0.02f * _e884)));
}
let _e889 = phi_3810_;
phi_5478_ = _e880;
if _e889 {
let _e890 = (*p_6)[0u];
tpQ[_e880] = vec4<f32>(_e691, (_e890 - (0.25f * _e691)), 1f, 1f);
tpE[_e880] = vec4<f32>(0.04f, 0.026f, 0.24f, 0.97f);
tpM[_e880] = vec4<f32>(((_e697 - _e691) - 0.006f), (_e699 + _e693), -1f, 0.012f);
let _e902 = given.uTexture;
tpR[_e880] = vec4<f32>(1.1f, 0.02f, 2f, _e902);
phi_5478_ = (_e880 + 1i);
}
let _e907 = phi_5478_;
phi_5540_ = _e822;
phi_5519_ = _e795;
phi_5504_ = (_e824 - vec2<f32>(-0.2f, (-0.1f + (0.8f * _e685))));
phi_5477_ = _e907;
} else {
let _e912 = (*p_6)[0u];
param_60 = _e912;
let _e913 = tpGrass_f((&param_60));
gg = _e913;
let _e915 = gg[0u];
let _e917 = gg[1u];
let _e918 = (*p_6)[1u];
let _e919 = (_e918 - _e915);
let _e920 = (*p_6)[1u];
let _e926 = given.uOwn[7i];
let _e930 = (1f - (select(0.9f, 0.92f, (_e926 > 0f)) * _e926));
let _e931 = ((0.2f + (1.8f * (_e920 + 0.6f))) * _e930);
let _e935 = (*p_6)[1u];
let _e937 = (*p_6)[0u];
param_61 = ((_e937 - 0.15f) * 2.2f);
let _e940 = tpBump_f((&param_61));
let _e944 = given.uSpace;
tpHi = clamp((((_e935 - 0.05f) - (0.12f * _e940)) * (7f - (4f * _e944))), 0f, 1f);
let _e951 = tpLight;
tpLight = (_e951 * (0.42f + (0.55f * clamp(((_e919 * 2.5f) + 1f), 0f, 1f))));
ca = inverseSqrt((vec2<f32>(1f, 1f) + (vec2<f32>(0.64f, 1.69f) * (_e931 * _e931))));
if (_e919 < -0.12f) {
phi_5448_ = vec3<f32>(0.16f, 0.19f, 0.16f);
} else {
let _e958 = (*p_6)[1u];
if (_e958 > 0.05f) {
phi_5447_ = vec3<f32>(0.72f, 0.73f, 0.74f);
} else {
let _e960 = (*p_6)[1u];
phi_5447_ = select(vec3<f32>(0.7f, 0.64f, 0.56f), vec3<f32>(0.42f, 0.52f, 0.52f), vec3((_e960 > -0.06f)));
}
let _e965 = phi_5447_;
phi_5448_ = _e965;
}
let _e967 = phi_5448_;
ground = _e967;
let _e968 = (*p_6)[1u];
let _e969 = (_e968 > 0.05f);
phi_3974_ = _e969;
if !(_e969) {
let _e971 = (*p_6)[1u];
let _e972 = tpBig;
let _e975 = (_e971 > (0.05f - (0.03f * _e972)));
phi_3973_ = _e975;
if _e975 {
let _e976 = tpBig;
phi_3973_ = (_e919 > (-0.1f * _e976));
}
let _e980 = phi_3973_;
phi_3974_ = _e980;
}
let _e982 = phi_3974_;
phi_5450_ = 0i;
if _e982 {
let _e983 = (*p_6)[0u];
let _e984 = (*p_6)[1u];
let _e986 = (_e983 + (0.3f * _e984));
let _e987 = (*p_6)[0u];
let _e988 = (*p_6)[1u];
tpQ[0i] = vec4<f32>(_e987, (_e988 + (((0.14f * _e986) - 0.04f) * _e986)), 1f, 1f);
let _e998 = normalize(vec2<f32>(1f, (0.04f - (0.28f * _e986))));
tpE[0i] = vec4<f32>(0.16f, 0.044f, _e998.x, _e998.y);
let _e1005 = given.uOwn[3i];
if (_e1005 != 0f) {
let _e1007 = (*p_6);
param_62 = _e1007;
tpTurn_f((&param_62));
}
let _e1008 = (*p_6)[1u];
tpM[0i] = vec4<f32>((_e1008 - 0.05f), 0f, 1f, 99f);
let _e1013 = given.uPad;
tpR[0i] = vec4<f32>(0.35f, 0f, 3f, _e1013);
phi_5450_ = 1i;
}
let _e1017 = phi_5450_;
let _e1018 = (*p_6)[1u];
let _e1019 = tpBig;
let _e1022 = (_e1018 < (0.05f + (0.03f * _e1019)));
phi_4035_ = _e1022;
if _e1022 {
let _e1023 = tpBig;
phi_4035_ = (_e919 > (-0.13f * _e1023));
}
let _e1027 = phi_4035_;
phi_5456_ = _e1017;
if _e1027 {
let _e1028 = (*p_6);
tpQ[_e1017] = vec4<f32>(_e1028.x, _e1028.y, 1f, 1f);
tpE[_e1017] = vec4<f32>(0.14f, 0.026f, 1f, 0f);
if (_e926 < 0f) {
let _e1036 = (*p_6)[1u];
let _e1040 = ((-0.02f * _e926) * clamp((8f * (0.05f - _e1036)), 0f, 1f));
let _e1041 = (*p_6)[0u];
let _e1043 = (*p_6)[1u];
let _e1050 = tpQ[_e1017][1u];
tpQ[_e1017][1u] = (_e1050 + (_e1040 * sin(((_e1041 * 9f) + (_e1043 * 24f)))));
let _e1053 = (*p_6)[0u];
let _e1055 = (*p_6)[1u];
let _e1063 = (*p_6)[0u];
let _e1065 = (*p_6)[1u];
let _e1071 = normalize(vec2<f32>((1f + ((_e1040 * 24f) * cos(((_e1053 * 9f) + (_e1055 * 24f))))), ((_e1040 * -9f) * cos(((_e1063 * 9f) + (_e1065 * 24f))))));
tpE[_e1017][2u] = _e1071.x;
tpE[_e1017][3u] = _e1071.y;
}
let _e1078 = (*p_6)[1u];
tpM[_e1017] = vec4<f32>((0.065f - _e1078), 0f, -1f, 99f);
let _e1083 = given.uDrone;
tpR[_e1017] = vec4<f32>(0.24f, 0f, 4f, _e1083);
phi_5456_ = (_e1017 + 1i);
}
let _e1088 = phi_5456_;
let _e1089 = tpBig;
phi_5479_ = _e1088;
if (_e919 < (0.16f * _e1089)) {
let _e1092 = (*p_6)[1u];
let _e1093 = (*p_6)[0u];
let _e1094 = (*p_6)[1u];
param_63 = (_e1094 + 0.6f);
param_64 = _e930;
let _e1096 = tpLean_f((&param_63), (&param_64));
let _e1099 = ca[0u];
let _e1101 = ca[0u];
tpQ[_e1088] = vec4<f32>(_e1092, (_e1093 - _e1096), (1f / _e1099), _e1101);
let _e1104 = ca[0u];
let _e1106 = ca[0u];
tpE[_e1088] = vec4<f32>(0.17f, 0.032f, (_e931 * _e1104), _e1106);
tpM[_e1088] = vec4<f32>(-(_e919), _e917, -1f, 99f);
let _e1113 = given.uTexture;
tpR[_e1088] = vec4<f32>(0.2f, 0.1f, 5f, _e1113);
phi_5479_ = (_e1088 + 1i);
}
let _e1118 = phi_5479_;
let _e1119 = (*p_6)[1u];
let _e1121 = (*p_6)[0u];
let _e1122 = (*p_6)[1u];
param_65 = (_e1122 + 0.6f);
param_66 = _e930;
let _e1124 = tpLean_f((&param_65), (&param_66));
let _e1130 = ca[0u];
let _e1132 = ca[0u];
let _e1134 = ca[0u];
let _e1136 = ca[0u];
phi_5540_ = vec2<f32>((_e931 * _e1134), _e1136);
phi_5519_ = vec2<f32>((1f / _e1130), _e1132);
phi_5504_ = vec2<f32>((_e1119 + 0.06f), (((_e1121 - _e1124) - _e685) + 0.1f));
phi_5477_ = _e1118;
}
let _e1139 = phi_5540_;
let _e1141 = phi_5519_;
let _e1143 = phi_5504_;
let _e1145 = phi_5477_;
let _e1148 = given.uOwn[6i];
phi_5483_ = _e1145;
if (_e1148 < 0f) {
if _e621 {
let _e1150 = (*p_6)[0u];
param_67 = _e1150;
let _e1151 = tpCrest_f((&param_67));
phi_5475_ = _e1151;
} else {
let _e1152 = (*p_6)[0u];
param_68 = _e1152;
let _e1153 = tpGrass_f((&param_68));
phi_5475_ = vec2<f32>((_e1153.x - 0.03f), 0f);
}
let _e1158 = phi_5475_;
f_1 = _e1158;
let _e1159 = (*p_6);
param_69 = _e1159;
let _e1161 = f_1[0u];
param_70 = _e1161;
let _e1162 = tpTrees_f((&param_69), (&param_70));
tr = _e1162;
let _e1163 = (*p_6)[1u];
let _e1166 = tr[3u];
let _e1172 = tr[0u];
let _e1173 = tpBig;
phi_5484_ = _e1145;
if (_e1172 > (-0.03f * _e1173)) {
let _e1176 = (*p_6)[1u];
let _e1177 = (*p_6)[0u];
let _e1178 = (*p_6)[1u];
let _e1180 = tr[3u];
tpQ[_e1145] = vec4<f32>(_e1176, (_e1177 + (0.0156f * cos(((_e1178 * 16f) + (_e1180 * 2f))))), 1f, 1f);
let _e1189 = normalize(vec2<f32>((0.25f * sin(((_e1163 * 16f) + (_e1166 * 2f)))), 1f));
tpE[_e1145] = vec4<f32>(0.075f, 0.021f, _e1189.x, _e1189.y);
let _e1194 = tr[0u];
tpM[_e1145] = vec4<f32>(_e1194, _e1162.y, _e1162.z, 99f);
let _e1202 = given.uTexture;
tpR[_e1145] = vec4<f32>(0.4f, 0.012f, select(4.6f, 2.5f, _e621), _e1202);
phi_5484_ = (_e1145 + 1i);
}
let _e1207 = phi_5484_;
phi_5483_ = _e1207;
}
let _e1209 = phi_5483_;
let _e1210 = (_e564 != 0f);
phi_4310_ = _e1210;
if !(_e1210) {
let _e1214 = given.uOwn[1i];
phi_4310_ = (_e1214 != 0f);
}
let _e1217 = phi_4310_;
if _e1217 {
let _e1221 = given.uOwn[1i];
let _e1224 = exp2(((vec2<f32>(1f, 1.15f) * _e564) + (vec2<f32>(0.8f, -0.75f) * _e1221)));
phi_5480_ = 0i;
loop {
let _e1226 = phi_5480_;
if (_e1226 < _e1209) {
let _e1228 = (_e1221 < 0f);
phi_4344_ = _e1228;
if _e1228 {
let _e1231 = tpR[_e1226][2u];
phi_4344_ = (_e1231 > 4.5f);
}
let _e1234 = phi_4344_;
if _e1234 {
phi_5574_ = sqrt(_e1224);
} else {
phi_5574_ = _e1224;
}
let _e1237 = phi_5574_;
let _e1239 = tpE[_e1226];
let _e1241 = (_e1239.xy * _e1237);
tpE[_e1226][0u] = _e1241.x;
tpE[_e1226][1u] = _e1241.y;
let _e1250 = tpM[_e1226][3u];
tpM[_e1226][3u] = max(_e1250, 0.03f);
continue;
} else {
break;
}
continuing {
phi_5480_ = (_e1226 + 1i);
}
}
}
let _e1255 = given.uOwn[4i];
if (_e1255 > 0f) {
let _e1257 = ground;
let _e1258 = (*p_6)[1u];
let _e1259 = (_e1258 > 0.05f);
phi_4383_ = _e1259;
if _e1259 {
phi_4383_ = (_e620 > 0.5f);
}
let _e1262 = phi_4383_;
phi_4390_ = _e1262;
if !(_e1262) {
let _e1265 = ground[2u];
phi_4390_ = (_e1265 > 0.7f);
}
let _e1268 = phi_4390_;
if _e1268 {
let _e1271 = given.uKind[1i];
phi_5486_ = (_e1271 * 0.9f);
} else {
let _e1274 = ground[1u];
if (_e1274 < 0.18f) {
let _e1278 = given.uKind[2i];
phi_5485_ = (_e1278 * 0.4f);
} else {
let _e1282 = given.uKind[0i];
phi_5485_ = (_e1282 * 0.6f);
}
let _e1285 = phi_5485_;
phi_5486_ = _e1285;
}
let _e1287 = phi_5486_;
ground = mix(_e1257, _e1287, vec3(_e1255));
}
let _e1292 = given.uOwn[5i];
if (_e1292 != 0f) {
let _e1294 = ground;
if (_e1292 > 0f) {
let _e1296 = (*p_6);
param_71 = (_e1296 * 190f);
let _e1298 = noise_f((&param_71));
let _e1301 = (*p_6);
param_72 = (_e1301 * vec2<f32>(8f, 300f));
let _e1303 = noise_f((&param_72));
phi_5487_ = (vec3<f32>(0.85f, 0.8f, 0.7f) * ((0.9f + (0.08f * _e1298)) + (0.08f * _e1303)));
} else {
phi_5487_ = vec3<f32>(0.035f, 0.034f, 0.042f);
}
let _e1308 = phi_5487_;
ground = mix(_e1294, _e1308, vec3(min(1f, (1.6f * abs(_e1292)))));
}
let _e1315 = given.uKeys;
let _e1317 = given.uMic;
let _e1320 = tpHi;
tpWarm = ((0.7f * max(_e1315, _e1317)) * (1f - _e1320));
phi_5488_ = 0i;
loop {
let _e1324 = phi_5488_;
if (_e1324 < _e1209) {
param_73 = _e1324;
tpLay_f((&param_73));
continue;
} else {
break;
}
continuing {
phi_5488_ = (_e1324 + 1i);
}
}
let _e1327 = (_e1143 * _e1141);
hd = _e1327;
let _e1329 = given.uHits;
let _e1333 = vec2<f32>((0.1f + (0.07f * (1f - _e1329))), 0.024f);
hh = _e1333;
let _e1335 = hd[0u];
let _e1337 = hh[0u];
let _e1340 = hd[1u];
let _e1342 = hh[1u];
let _e1344 = hh[0u];
let _e1345 = hh[1u];
param_74 = (_e1335 / _e1337);
param_75 = (_e1340 / _e1342);
param_76 = (_e1344 / _e1345);
param_77 = 0.37f;
param_78 = (0.15f + (0.7f * _e620));
let _e1349 = tpEdge_f((&param_74), (&param_75), (&param_76), (&param_77), (&param_78));
let _e1350 = hh[1u];
let _e1352 = tpPx;
let _e1357 = (clamp((((_e1349 * _e1350) / _e1352) + 0.5f), 0f, 1f) * smoothstep(0.02f, 0.4f, _e1329));
let _e1358 = ground;
let _e1359 = tpK1_;
if (_e1359 < 0i) {
phi_5528_ = 0i;
} else {
let _e1362 = tpTop[2u];
let _e1364 = tpK2_;
phi_5528_ = select(2i, 1i, ((_e1362 > 0.85f) || (_e1364 < 0i)));
}
let _e1369 = phi_5528_;
phi_5567_ = _e1358;
phi_5530_ = _e1358;
phi_5529_ = 0i;
loop {
let _e1372 = phi_5567_;
let _e1374 = phi_5530_;
let _e1376 = phi_5529_;
local = _e1374;
local_1 = _e1374;
if (_e1376 < max(_e1369, select(0i, 3i, (_e1357 > 0.004f)))) {
let _e1380 = (_e1376 == 1i);
let _e1381 = tpK2_;
let _e1382 = tpK1_;
let _e1384 = max(select(_e1382, _e1381, _e1380), 0i);
let _e1385 = (_e1384 / 8i);
let _e1387 = tpE[_e1385];
E_1 = _e1387;
let _e1389 = tpR[_e1385];
R_2 = _e1389;
dir_1 = _e1387.zw;
let _e1392 = R_2[2u];
let _e1401 = tpQ[_e1385];
let _e1403 = _e1387.xy;
let _e1406 = E_1[0u];
let _e1409 = tpQ[_e1385][2u];
param_79 = (_e1384 - (i32(floor((f32(_e1384) / f32(8i)))) * 8i));
param_80 = (_e1401.xy / _e1403);
let _e1412 = tpQ[_e1385];
param_81 = _e1412.zw;
param_82 = _e1403;
param_83 = vec2<f32>(0f, 0f);
param_84 = vec4<f32>(0f, 0f, 0f, 0f);
param_85 = _e1389;
param_86 = (1f / (_e1406 * _e1409));
tpStroke_f((&param_79), (&param_80), (&param_81), (&param_82), (&param_83), (&param_84), (&param_85), (&param_86));
let _e1414 = tsDa;
let _e1416 = dir_1[1u];
let _e1419 = dir_1[0u];
let _e1422 = dir_1;
dir_1 = (_e1422 + (vec2<f32>(-(_e1416), _e1419) * _e1414));
phi_5549_ = _e1392;
if (_e1376 == 2i) {
tsD = _e1327;
tsH = _e1333;
tsN = 0.37f;
dir_1 = _e1139;
phi_5549_ = 9f;
}
let _e1426 = phi_5549_;
let _e1427 = (*p_6);
param_87 = _e1427;
param_88 = _e1426;
let _e1428 = dir_1;
param_89 = _e1428;
let _e1429 = tpShade_f((&param_87), (&param_88), (&param_89));
let _e1430 = (_e1376 < 2i);
phi_4666_ = _e1430;
if _e1430 {
let _e1431 = tpZs;
if (_e1376 == 0i) {
let _e1434 = tpTop[0u];
phi_5551_ = _e1434;
} else {
let _e1436 = tpTop[1u];
phi_5551_ = _e1436;
}
let _e1438 = phi_5551_;
phi_4666_ = (_e1431 > _e1438);
}
let _e1441 = phi_4666_;
phi_5563_ = _e1429;
if _e1441 {
let _e1447 = tpSh;
phi_5563_ = (_e1429 * mix(vec3<f32>(1f, 1f, 1f), select(vec3<f32>(0.66f, 0.64f, 0.74f), vec3<f32>(0.84f, 0.83f, 0.88f), vec3(((_e1426 == 0f) || (_e1426 == 3f)))), vec3(_e1447)));
}
let _e1452 = phi_5563_;
if (_e1376 == 0i) {
phi_5584_ = _e1374;
if (_e1369 > 0i) {
let _e1455 = ground;
let _e1457 = tpTop[2u];
phi_5584_ = mix(_e1455, _e1452, vec3(_e1457));
}
let _e1461 = phi_5584_;
phi_5597_ = _e1452;
phi_5583_ = _e1461;
} else {
if _e1380 {
phi_5586_ = _e1374;
if (_e1369 > 1i) {
let _e1464 = tpTop[2u];
phi_5586_ = mix(_e1452, _e1372, vec3(_e1464));
}
let _e1468 = phi_5586_;
phi_5585_ = _e1468;
} else {
phi_5585_ = mix(_e1374, _e1452, vec3(_e1357));
}
let _e1472 = phi_5585_;
phi_5597_ = _e1372;
phi_5583_ = _e1472;
}
let _e1474 = phi_5597_;
let _e1476 = phi_5583_;
local_2 = _e1474;
local_3 = _e1476;
continue;
} else {
break;
}
continuing {
let _e1532 = local_2;
phi_5567_ = _e1532;
let _e1535 = local_3;
phi_5530_ = _e1535;
phi_5529_ = (_e1376 + 1i);
}
}
let _e1479 = local;
let _e1483 = dot(_e1327, _e1327);
let _e1492 = local_1;
return mix(_e1492, ((_e1479 * 1.15f) + (_e596 * 0.22f)), vec3(((_e1329 * exp((_e1483 * -45f))) * (1f - _e1357))));
}
fn worldStand_f(p_7: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_90: f32;
var phi_5601_: f32;
let _e504 = given.uStand[0u];
param_90 = _e504;
let _e505 = rot_f((&param_90));
let _e506 = (*p_7);
(*p_7) = (_e505 * _e506);
let _e510 = given.uBend[0u];
if (_e510 > 1.5f) {
let _e512 = (6.2831855f / _e510);
let _e513 = (*p_7);
let _e514 = length(_e513);
if (_e514 > 0.00001f) {
let _e517 = (*p_7)[1u];
let _e519 = (*p_7)[0u];
phi_5601_ = atan2(_e517, _e519);
} else {
phi_5601_ = 0f;
}
let _e522 = phi_5601_;
let _e529 = abs(((_e522 - (floor((_e522 / _e512)) * _e512)) - (3.1415927f / _e510)));
(*p_7) = (vec2<f32>(cos(_e529), sin(_e529)) * _e514);
}
let _e536 = given.uBend[1u];
let _e538 = (*p_7);
let _e539 = (*p_7);
let _e544 = (*p_7);
(*p_7) = (_e544 * max(0.2f, (1f + ((0.55f * _e536) * dot(_e538, _e539)))));
let _e548 = given.uBend[2u];
let _e551 = (*p_7)[1u];
let _e554 = given.uTime;
let _e558 = (*p_7)[1u];
let _e566 = (*p_7)[0u];
let _e571 = (*p_7)[0u];
let _e580 = (*p_7);
(*p_7) = (_e580 + (vec2<f32>((sin(((_e551 * 9f) + (_e554 * 0.53f))) + (0.6f * sin(((_e558 * 21f) - (_e554 * 0.71f))))), (sin(((_e566 * 8f) - (_e554 * 0.47f))) + (0.6f * sin(((_e571 * 19f) + (_e554 * 0.67f)))))) * (0.02f * _e548)));
let _e582 = (*p_7);
let _e585 = given.uStand[3u];
let _e589 = given.uStand;
return ((_e582 / vec2(_e585)) + _e589.yz);
}
fn main_1() {
var param_91: vec2<f32>;
var param_92: vec2<f32>;
var param_93: vec3<f32>;
var param_94: vec2<f32>;
var param_95: vec3<f32>;
var param_96: f32;
var param_97: vec3<f32>;
var param_98: vec2<f32>;
var phi_5330_: vec2<f32>;
var phi_5331_: vec3<f32>;
let _e509 = gl_FragCoord_1[0u];
let _e512 = given.uRes[1u];
let _e514 = gl_FragCoord_1[1u];
let _e516 = gl_FragCoord_1;
let _e521 = vec4<f32>(_e509, (_e512 - _e514), _e516.z, _e516.w).xy;
let _e523 = given.uRes;
let _e527 = ((_e521 - (_e523 * 0.5f)) / vec2(_e512));
let _e529 = given.uSize;
let _e532 = (_e527 / vec2((0.5f + _e529)));
let _e534 = given.uWorld;
let _e535 = (_e534 > 0.5f);
phi_5330_ = _e532;
if _e535 {
param_91 = _e532;
let _e536 = worldStand_f((&param_91));
phi_5330_ = _e536;
}
let _e538 = phi_5330_;
param_92 = _e538;
let _e539 = render_f((&param_92));
let _e540 = max(_e539, vec3<f32>(0f, 0f, 0f));
phi_5331_ = _e540;
if _e535 {
param_93 = _e540;
param_94 = _e527;
let _e541 = worldColour_f((&param_93), (&param_94));
phi_5331_ = _e541;
}
let _e543 = phi_5331_;
param_95 = _e543;
let _e545 = given.uHue;
param_96 = _e545;
let _e546 = hueShift_f((&param_95), (&param_96));
param_97 = _e546;
let _e547 = grade_f((&param_97));
let _e549 = given.uTime;
param_98 = (_e521 + vec2((fract(_e549) * 91.7f)));
let _e554 = hash21_f((&param_98));
let _e559 = clamp((_e547 + vec3(((_e554 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e559.x, _e559.y, _e559.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
