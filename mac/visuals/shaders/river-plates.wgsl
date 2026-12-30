const table_0: array<vec4<f32>, 5> = array<vec4<f32>, 5>(vec4<f32>(0f, 0f, 1f, 0.9f), vec4<f32>(-1.82f, 0.5f, 0.72f, 1.35f), vec4<f32>(1.75f, 0.35f, 0.62f, 0.95f), vec4<f32>(-3.4f, 0.2f, 0.86f, 0.8f), vec4<f32>(3.15f, 0.7f, 0.8f, 1.5f));
const table_1: array<vec4<f32>, 11> = array<vec4<f32>, 11>(vec4<f32>(0.05f, 0f, 0.148f, 0.2f), vec4<f32>(0.7f, 0f, 0.165f, 0.7f), vec4<f32>(-0.31f, 1f, 0.15f, 0.5f), vec4<f32>(0.415f, 1f, 0.165f, 0.9f), vec4<f32>(-0.25f, 0f, 0.262f, 0.3f), vec4<f32>(0.37f, 0f, 0.245f, 0.6f), vec4<f32>(1f, 0f, 0.235f, 0.1f), vec4<f32>(-0.68f, 0f, 0.215f, 0.8f), vec4<f32>(0.05f, 1f, 0.218f, 0.4f), vec4<f32>(-0.66f, 1f, 0.205f, 0f), vec4<f32>(0.8f, 1f, 0.222f, 1f));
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
var<private> rpPx: f32;
var<private> rpD: f32;
var<private> rpN: vec3<f32>;
var<private> rpM: vec3<f32>;
var<private> rpK: vec3<f32>;
var<private> rpTint: vec3<f32>;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e527 = (*p);
(*p) = fract((_e527 * vec2<f32>(105.354f, 406.228f)));
let _e530 = (*p);
let _e531 = (*p);
let _e534 = (*p);
(*p) = (_e534 + vec2(dot(_e530, (_e531 + vec2<f32>(47.04f, 47.04f)))));
let _e538 = (*p)[0u];
let _e540 = (*p)[1u];
return fract((_e538 * _e540));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e527 = (*c);
let _e535 = (*c)[2u];
let _e539 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e527.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e539)) * _e535);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e529 = (*c_1);
let _e534 = (*c_1);
let _e540 = (*c_1)[2u];
let _e542 = (*c_1)[1u];
let _e545 = mix(vec4<f32>(_e529.z, _e529.y, -1f, 0.6666667f), vec4<f32>(_e534.y, _e534.z, 0f, -0.33333334f), vec4(step(_e540, _e542)));
q = _e545;
let _e548 = (*c_1)[0u];
let _e553 = (*c_1)[0u];
let _e558 = q[0u];
let _e559 = (*c_1)[0u];
r = mix(vec4<f32>(_e545.x, _e545.y, _e545.w, _e548), vec4<f32>(_e553, _e545.y, _e545.z, _e545.x), vec4(step(_e558, _e559)));
let _e564 = r[0u];
let _e566 = r[3u];
let _e568 = r[1u];
let _e570 = (_e564 - min(_e566, _e568));
let _e572 = r[2u];
let _e573 = r[3u];
let _e574 = r[1u];
let _e581 = r[0u];
let _e584 = r[0u];
return vec3<f32>(abs((_e572 + ((_e573 - _e574) / ((6f * _e570) + 0.000001f)))), (_e570 / (_e581 + 0.000001f)), _e584);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_6629_: bool;
let _e531 = given.uCalm;
let _e532 = (_e531 <= 0f);
phi_6629_ = _e532;
if _e532 {
let _e534 = given.uPull;
phi_6629_ = (_e534 <= 0f);
}
let _e537 = phi_6629_;
if _e537 {
let _e538 = (*c_2);
return _e538;
}
let _e539 = (*c_2);
param = _e539;
let _e540 = gradeToHsv_f((&param));
h = _e540;
let _e542 = given.uArcMid;
let _e544 = given.uArcWide;
let _e546 = h[0u];
let _e554 = h[1u];
let _e557 = h[2u];
param_1 = vec3<f32>(fract((_e542 + (_e544 * sin((6.2831855f * (_e546 - 0.32f)))))), (_e554 * 0.9f), _e557);
let _e559 = gradeToRgb_f((&param_1));
let _e560 = (*c_2);
let _e562 = given.uPull;
(*c_2) = mix(_e560, _e559, vec3(_e562));
let _e565 = (*c_2);
let _e567 = (*c_2);
(*c_2) = mix(_e567, vec3(dot(_e565, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e531));
let _e571 = min(_e531, 0.5f);
let _e572 = (*c_2);
return ((_e572 * (1f - (0.2f * _e571))) + vec3((0.024f * _e571)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e528 = (*turn);
let _e529 = (_e528 * 6.2831855f);
let _e530 = cos(_e529);
let _e531 = (*c_3);
let _e533 = (*c_3);
let _e538 = (*c_3);
return (((_e531 * _e530) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e533) * sin(_e529))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e538)) * (1f - _e530)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e527 = (*c_4);
return dot(_e527, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_7175_: f32;
var phi_7176_: vec3<f32>;
var phi_7177_: f32;
let _e531 = (*c_5);
let _e535 = given.uTouch[0u];
(*c_5) = (min(_e531, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e535)));
let _e539 = (*c_5);
let _e542 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e539, vec3((1f + (select(1.1f, 0.7f, (_e542 < 0f)) * _e542)))), vec3<f32>(0f, 0f, 0f));
let _e550 = (*c_5);
param_2 = _e550;
let _e551 = worldLight_f((&param_2));
let _e554 = given.uTouch[3u];
phi_7175_ = _e551;
if (_e554 > 0f) {
let _e556 = (*c_5);
(*c_5) = max((_e556 + vec3((_e554 * (1f - (2f * min(_e551, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e564 = (*c_5);
param_3 = _e564;
let _e565 = worldLight_f((&param_3));
phi_7175_ = _e565;
}
let _e567 = phi_7175_;
let _e569 = given.uToned;
if (_e569 > 0f) {
let _e571 = clamp(_e567, 0f, 1f);
if (_e571 < 0.5f) {
let _e575 = given.uTones[0i];
let _e578 = given.uTones[1i];
phi_7176_ = mix(_e575, _e578, vec3(smoothstep(0f, 0.5f, _e571)));
} else {
let _e584 = given.uTones[1i];
let _e587 = given.uTones[2i];
phi_7176_ = mix(_e584, _e587, vec3(smoothstep(0.5f, 1f, _e571)));
}
let _e592 = phi_7176_;
let _e593 = (*c_5);
(*c_5) = mix(_e593, _e592, vec3(_e569));
}
let _e596 = (*c_5);
param_4 = _e596;
let _e597 = worldLight_f((&param_4));
let _e599 = (*c_5);
let _e602 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e597), _e599, vec3((1f + (select(1.2f, 1f, (_e602 < 0f)) * _e602)))), vec3<f32>(0f, 0f, 0f));
let _e612 = given.uMist[3u];
if (_e612 > 0f) {
let _e615 = (*p_1)[1u];
let _e617 = clamp((0.5f + _e615), 0f, 1f);
let _e619 = given.uMistFrom;
if (_e619 < 0f) {
phi_7177_ = mix(1f, (1f - _e617), -(_e619));
} else {
phi_7177_ = mix(1f, _e617, _e619);
}
let _e626 = phi_7177_;
let _e627 = (*c_5);
let _e629 = given.uMist;
(*c_5) = mix(_e627, _e629.xyz, vec3(clamp((_e612 * mix(1f, (1.4f * _e626), abs(_e619))), 0f, 1f)));
}
let _e638 = (*c_5);
let _e640 = given.uEdge;
let _e641 = (*p_1);
return (_e638 * (1f - (_e640 * smoothstep(0.3f, 1.05f, length((_e641 * vec2<f32>(0.8f, 1.1f)))))));
}
fn rot_f(a: ptr<function, f32>) -> mat2x2<f32> {
let _e527 = (*a);
let _e528 = cos(_e527);
let _e529 = (*a);
let _e530 = sin(_e529);
return mat2x2<f32>(vec2<f32>(_e528, -(_e530)), vec2<f32>(_e530, _e528));
}
fn rpPig_f() -> vec3<f32> {
var phi_6878_: vec3<f32>;
let _e528 = given.uOwn[0i];
let _e535 = mix(mix(vec3<f32>(2.35f, 1.6f, 0.72f), vec3<f32>(0.55f, 1.75f, 2.1f), vec3(max(-(_e528), 0f))), vec3<f32>(2.4f, 0.85f, 1.35f), vec3(max(_e528, 0f)));
let _e538 = given.uOwn[7i];
phi_6878_ = _e535;
if (_e538 > 0f) {
let _e540 = rpK;
phi_6878_ = mix(_e535, _e540, vec3(_e538));
}
let _e544 = phi_6878_;
return _e544;
}
fn rpGlaze_f() -> vec3<f32> {
let _e528 = given.uOwn[1i];
return mix(vec3<f32>(0.925f, 0.94f, 0.945f), vec3<f32>(0.66f, 0.8f, 0.7f), vec3(max(-(_e528), 0f)));
}
fn rpFired_f(dip: ptr<function, f32>) -> vec3<f32> {
let _e527 = rpGlaze_f();
let _e528 = rpTint;
let _e530 = rpD;
let _e531 = rpD;
let _e535 = (*dip);
let _e538 = rpPig_f();
return ((_e527 * _e528) * exp((_e538 * -(mix(_e530, max((1.4f - (1.25f * _e531)), 0.02f), _e535)))));
}
fn rpWash_f(d: ptr<function, f32>) -> f32 {
let _e527 = rpPx;
let _e529 = rpPx;
let _e530 = (*d);
return smoothstep(-(_e527), _e529, _e530);
}
fn rpLine_f(d_1: ptr<function, f32>, w: ptr<function, f32>) -> f32 {
let _e528 = (*w);
let _e529 = rpPx;
let _e532 = (*w);
let _e533 = rpPx;
let _e535 = (*d_1);
let _e539 = (*w);
let _e540 = rpPx;
return ((1f - smoothstep(max((_e528 - _e529), 0f), (_e532 + _e533), abs(_e535))) * min(1f, (0.3f + (_e539 / (1.6f * _e540)))));
}
fn rpBirds_f(o: ptr<function, vec2<f32>>) -> f32 {
var q_1: vec2<f32>;
var param_5: f32;
var param_6: f32;
var phi_1118_: bool;
var phi_1127_: bool;
var phi_6807_: f32;
var phi_6803_: i32;
var phi_6804_: f32;
var local: f32;
var local_1: f32;
let _e531 = given.uHits;
let _e532 = (1f - _e531);
let _e533 = (_e531 > 0.003f);
phi_1118_ = _e533;
if _e533 {
let _e535 = (*o)[0u];
phi_1118_ = (abs(_e535) < 0.4f);
}
let _e539 = phi_1118_;
phi_1127_ = _e539;
if _e539 {
let _e541 = (*o)[1u];
phi_1127_ = (abs((_e541 - 0.17f)) < 0.2f);
}
let _e546 = phi_1127_;
phi_6804_ = 0f;
if _e546 {
phi_6807_ = 0f;
phi_6803_ = 0i;
loop {
let _e548 = phi_6807_;
let _e550 = phi_6803_;
local_1 = _e548;
if (_e550 < 5i) {
let _e552 = f32(_e550);
let _e553 = (*o);
q_1 = (_e553 - vec2<f32>(((-0.13f + (0.066f * _e552)) + ((0.05f * (_e552 - 1.5f)) * _e532)), ((0.085f + (0.06f * fract((_e552 * 0.618f)))) + ((0.1f * _e532) * (0.7f + (0.5f * fract((_e552 * 0.37f))))))));
let _e574 = q_1[0u];
let _e576 = q_1[1u];
q_1[0u] = abs((_e574 + (0.25f * _e576)));
let _e580 = q_1[1u];
let _e581 = q_1[0u];
let _e584 = q_1[0u];
let _e586 = q_1[0u];
let _e589 = q_1[0u];
param_5 = ((_e580 - (0.6f * _e581)) + ((11f * _e584) * _e586));
param_6 = max((0.0062f - (0.2f * _e589)), 0f);
let _e593 = rpLine_f((&param_5), (&param_6));
let _e594 = q_1[0u];
local = max(_e548, (_e593 * step(_e594, 0.031f)));
continue;
} else {
break;
}
continuing {
let _e608 = local;
phi_6807_ = _e608;
phi_6803_ = (_e550 + 1i);
}
}
let _e612 = local_1;
phi_6804_ = _e612;
}
let _e600 = phi_6804_;
return (_e600 * clamp((_e531 * 1.6f), 0f, 1f));
}
fn rpSeg_f(p_2: ptr<function, vec2<f32>>, a_1: ptr<function, vec2<f32>>, b: ptr<function, vec2<f32>>, wa: ptr<function, f32>, wb: ptr<function, f32>) -> f32 {
var param_7: f32;
var param_8: f32;
let _e533 = (*b);
let _e534 = (*a_1);
let _e535 = (_e533 - _e534);
let _e536 = (*p_2);
let _e537 = (*a_1);
let _e538 = (_e536 - _e537);
let _e542 = clamp((dot(_e538, _e535) / dot(_e535, _e535)), 0f, 1f);
let _e546 = (*wa);
let _e547 = (*wb);
param_7 = length((_e538 - (_e535 * _e542)));
param_8 = mix(_e546, _e547, _e542);
let _e549 = rpLine_f((&param_7), (&param_8));
return _e549;
}
fn rpBoatAt_f(o_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_9: vec2<f32>;
var param_10: vec2<f32>;
var param_11: vec2<f32>;
var param_12: f32;
var param_13: f32;
var param_14: vec2<f32>;
var param_15: vec2<f32>;
var param_16: vec2<f32>;
var param_17: f32;
var param_18: f32;
var param_19: f32;
var param_20: f32;
var phi_1012_: bool;
let _e540 = (*o_1)[0u];
let _e542 = (abs(_e540) > 0.075f);
phi_1012_ = _e542;
if !(_e542) {
let _e545 = (*o_1)[1u];
phi_1012_ = (abs(_e545) > 0.08f);
}
let _e549 = phi_1012_;
if _e549 {
return vec3<f32>(0f, 0f, 0f);
}
let _e550 = (*o_1)[0u];
let _e552 = (*o_1)[0u];
let _e553 = ((7f * _e550) * _e552);
let _e555 = (*o_1)[1u];
let _e557 = (*o_1)[1u];
let _e562 = (*o_1)[0u];
let _e566 = (*o_1)[0u];
let _e569 = (*o_1)[0u];
let _e573 = (*o_1)[1u];
let _e575 = (*o_1)[1u];
let _e578 = (*o_1);
param_9 = _e578;
param_10 = vec2<f32>(0.026f, 0.054f);
param_11 = vec2<f32>(0.046f, -0.022f);
param_12 = 0.0012f;
param_13 = 0.001f;
let _e579 = rpSeg_f((&param_9), (&param_10), (&param_11), (&param_12), (&param_13));
let _e580 = (*o_1);
param_14 = _e580;
param_15 = vec2<f32>(0.031f, 0.004f);
param_16 = vec2<f32>(0.0315f, 0.026f);
param_17 = 0.0036f;
param_18 = 0.0022f;
let _e581 = rpSeg_f((&param_14), (&param_15), (&param_16), (&param_17), (&param_18));
param_19 = min(min((_e553 - _e555), ((_e557 - (0.55f * _e553)) + 0.0115f)), (0.05f - abs(_e562)));
let _e583 = rpWash_f((&param_19));
param_20 = min(((0.022f - ((34f * (_e566 + 0.006f)) * (_e569 + 0.006f))) - _e573), (_e575 - 0.001f));
let _e584 = rpWash_f((&param_20));
return vec3<f32>(_e583, _e584, max(_e579, _e581));
}
fn rpLay_f(d_2: ptr<function, f32>, tone: ptr<function, f32>, pool: ptr<function, f32>, hold: ptr<function, f32>) {
var param_21: f32;
let _e531 = rpD;
let _e532 = (*tone);
let _e533 = (*pool);
let _e534 = (*d_2);
let _e535 = max(_e534, 0f);
let _e541 = (*d_2);
param_21 = _e541;
let _e542 = rpWash_f((&param_21));
let _e543 = (*hold);
rpD = mix(_e531, (_e532 + (_e533 * exp((_e535 * -160f)))), (_e542 * _e543));
return;
}
fn rpScales_f(s: ptr<function, vec2<f32>>) -> f32 {
var q_2: vec2<f32>;
var phi_6809_: i32;
var phi_6813_: f32;
var phi_6811_: f32;
var phi_6812_: f32;
var phi_6810_: f32;
var local_2: f32;
var local_3: f32;
let _e528 = (*s);
let _e531 = given.uTravel;
q_2 = ((_e528 * vec2<f32>(23.809525f, 23.809525f)) + vec2<f32>((_e531 * 0.05f), 0f));
let _e536 = q_2[1u];
phi_6809_ = -1i;
phi_6813_ = 0f;
phi_6811_ = 0f;
loop {
let _e539 = phi_6809_;
let _e541 = phi_6813_;
let _e543 = phi_6811_;
phi_6812_ = _e541;
phi_6810_ = _e543;
if (_e539 < 2i) {
let _e546 = (floor(_e536) + f32(_e539));
let _e551 = (2f * (_e546 - (floor((_e546 / 2f)) * 2f)));
let _e553 = q_2[0u];
let _e557 = floor((((_e553 - _e551) * 0.25f) + 0.5f));
let _e558 = q_2[0u];
let _e562 = q_2[1u];
let _e565 = length(vec2<f32>(((_e558 - _e551) - (4f * _e557)), (_e562 - _e546)));
let _e568 = ((_e557 * 5f) + (_e546 * 3f));
let _e572 = (_e568 - (floor((_e568 / 16f)) * 16f));
local_2 = _e565;
local_3 = _e572;
if (_e565 < 2f) {
phi_6812_ = _e565;
phi_6810_ = _e572;
break;
}
continue;
} else {
break;
}
continuing {
phi_6809_ = (_e539 + 1i);
let _e620 = local_2;
phi_6813_ = _e620;
let _e623 = local_3;
phi_6811_ = _e623;
}
}
let _e576 = phi_6812_;
let _e578 = phi_6810_;
let _e582 = given.uBands[i32(_e578)];
let _e585 = given.uTime;
let _e589 = rpPx;
return ((((0.18f + (((0.2f * _e576) * _e576) * 0.5f)) + ((0.45f * _e582) * smoothstep(0.2f, 2f, _e576))) + ((0.4f * (1f - smoothstep(0.1f, (0.1f + (_e589 * 35.714287f)), (abs((fract(((_e576 * 1.5f) - (_e585 * 0.05f))) - 0.5f)) - 0.06f)))) * smoothstep(0.2f, 0.6f, _e576))) - (0.3f * (1f - smoothstep(0.08f, (0.08f + (_e589 * 25f)), (2f - _e576)))));
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_328_: bool;
var phi_335_: bool;
var phi_342_: bool;
let _e528 = (*uv)[0u];
let _e529 = (_e528 < 0f);
phi_328_ = _e529;
if !(_e529) {
let _e531 = (*uv)[0u];
phi_328_ = (_e531 > 1f);
}
let _e534 = phi_328_;
phi_335_ = _e534;
if !(_e534) {
let _e537 = (*uv)[1u];
phi_335_ = (_e537 < 0f);
}
let _e540 = phi_335_;
phi_342_ = _e540;
if !(_e540) {
let _e543 = (*uv)[1u];
phi_342_ = (_e543 > 1f);
}
let _e546 = phi_342_;
if _e546 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e547 = (*uv);
let _e548 = textureSample(uMapT, uMapS, _e547);
return _e548;
}
fn rpAlong_f(x: ptr<function, f32>) -> f32 {
var phi_6808_: f32;
let _e528 = given.uVar;
if (_e528 > 0.5f) {
let _e530 = (*x);
phi_6808_ = abs(((fract((_e530 * 0.45f)) * 2f) - 1f));
} else {
let _e536 = (*x);
phi_6808_ = clamp(((_e536 + 0.95f) * 0.4761905f), 0f, 1f);
}
let _e541 = phi_6808_;
return _e541;
}
fn rpInk_f(i: ptr<function, i32>) -> vec3<f32> {
let _e527 = (*i);
let _e530 = given.uKind[_e527];
return (log(clamp(_e530, vec3<f32>(0.03f, 0.03f, 0.03f), vec3<f32>(0.97f, 0.97f, 0.97f))) * -1.2f);
}
fn rpHill_f(s_1: ptr<function, vec2<f32>>, at: ptr<function, f32>, wide: ptr<function, f32>, base: ptr<function, f32>, high: ptr<function, f32>, seed: ptr<function, f32>, tone_1: ptr<function, f32>, ink: ptr<function, f32>) {
var param_22: f32;
var param_23: i32;
var param_24: f32;
var param_25: f32;
var param_26: f32;
var param_27: f32;
var phi_561_: bool;
var phi_6802_: f32;
let _e541 = (*s_1)[0u];
let _e542 = (*at);
let _e544 = (*wide);
let _e545 = ((_e541 - _e542) / _e544);
let _e548 = (*seed);
let _e554 = (_e545 / (1f + ((sign(_e545) * 0.45f) * (fract((_e548 * 0.731f)) - 0.5f))));
let _e555 = abs(_e554);
let _e556 = (1f - _e555);
let _e557 = (_e556 <= 0f);
phi_561_ = _e557;
if !(_e557) {
let _e560 = (*s_1)[1u];
let _e561 = (*base);
let _e562 = (*high);
phi_561_ = (_e560 > (_e561 + (_e562 * 1.15f)));
}
let _e567 = phi_561_;
if _e567 {
return;
}
let _e568 = (*seed);
let _e572 = (0.15f + (0.5f * fract((_e568 * 0.37f))));
let _e573 = smoothstep(0f, 0.2f, _e556);
let _e575 = (*seed);
let _e580 = rpN[0u];
let _e585 = rpM[0u];
let _e589 = (*base);
let _e590 = (*high);
let _e600 = (*high);
let _e601 = (*wide);
let _e610 = (*s_1)[1u];
let _e612 = (((_e589 + (_e590 * (mix(((_e556 * _e556) * (3f - (2f * _e556))), _e556, _e572) + ((((0.05f * sin(((_e554 * 9f) + _e575))) + (0.1f * (_e580 - 0.5f))) + (0.05f * (_e585 - 0.5f))) * _e573)))) - _e610) / length(vec2<f32>(1f, ((_e600 / _e601) * mix(((6f * _e556) * _e555), 1f, _e572)))));
if (_e612 < -0.015f) {
return;
}
let _e614 = (*s_1)[1u];
let _e615 = (*base);
let _e618 = (*high);
if (_e618 < 0f) {
let _e620 = (*high);
phi_6802_ = min((0.5f * _e620), -0.0001f);
} else {
let _e623 = (*high);
phi_6802_ = max((0.5f * _e623), 0.0001f);
}
let _e627 = phi_6802_;
let _e629 = clamp((((_e614 - _e615) - 0.02f) / _e627), 0f, 1f);
let _e630 = max(_e612, 0f);
let _e635 = (((_e629 * _e629) * (3f - (2f * _e629))) * _e573);
let _e638 = given.uOwn[5i];
let _e643 = (*seed);
let _e650 = rpN[1u];
let _e654 = (*wide);
let _e655 = ((((_e554 + 0.1f) - (0.13f * sin(((_e630 * 26f) + (_e643 * 5f))))) - (0.16f * (_e650 - 0.5f))) * _e654);
let _e656 = rpPx;
let _e658 = rpPx;
let _e659 = smoothstep(-(_e656), _e658, _e655);
let _e670 = (*tone_1);
let _e672 = max(_e655, 0f);
let _e680 = (*ink);
let _e683 = (1f - _e659);
let _e688 = rpM[1u];
let _e693 = rpN[1u];
let _e696 = (*seed);
let _e698 = (*ink);
let _e700 = (*tone_1);
let _e710 = rpN[2u];
let _e717 = rpD;
param_22 = _e612;
let _e718 = rpWash_f((&param_22));
rpD = mix(_e717, ((((_e670 * mix(exp((_e630 * -5f)), (0.15f + ((0.85f * smoothstep(0f, 0.09f, _e630)) * exp((_e630 * -2f)))), max(-(_e638), 0f))) * ((0.25f + (_e659 * (0.75f + (0.35f * exp((_e672 * -130f)))))) + ((0.35f * (1f - _e680)) * _e683))) * (0.8f + (0.4f * _e688))) + ((((((_e698 * 0.4f) * _e700) * _e683) * (1f - smoothstep(0.06f, 0.2f, abs((fract((((_e630 * 34f) + (1.2f * _e693)) + _e696)) - 0.5f))))) * smoothstep(0.5f, 0.75f, _e710)) * (1f - smoothstep(0.02f, 0.16f, _e630)))), (_e718 * _e635));
let _e723 = given.uOwn[7i];
if (_e723 > 0f) {
let _e725 = rpK;
param_23 = 0i;
let _e726 = rpInk_f((&param_23));
param_24 = (_e612 + 0.004f);
let _e728 = rpWash_f((&param_24));
rpK = mix(_e725, _e726, vec3((_e728 * _e635)));
}
let _e732 = (*ink);
let _e735 = rpM[0u];
param_25 = (_e612 - 0.002f);
param_26 = (0.0011f + ((0.0036f * _e735) * (0.35f + _e659)));
let _e740 = rpLine_f((&param_25), (&param_26));
let _e742 = (*tone_1);
let _e746 = rpD;
rpD = (_e746 + (((_e732 * _e635) * _e740) * (0.3f + (0.8f * _e742))));
let _e748 = (*ink);
param_27 = _e612;
let _e751 = rpWash_f((&param_27));
let _e753 = (*tone_1);
let _e759 = rpD;
rpD = (_e759 + ((((((1f - _e748) * _e635) * _e751) * _e753) * 0.5f) * exp((_e630 * -190f))));
return;
}
fn hash11_f(n: ptr<function, f32>) -> f32 {
let _e527 = (*n);
return fract((sin((_e527 * 127.1f)) * 43758.547f));
}
fn rpRiver_f(x_1: ptr<function, f32>) -> vec2<f32> {
var phi_897_: bool;
let _e529 = given.uOwn[5i];
let _e532 = (1f + (0.5f * max(_e529, 0f)));
let _e535 = given.uOwn[7i];
let _e537 = max(-(_e535), 0f);
let _e538 = (_e537 > 0f);
phi_897_ = _e538;
if _e538 {
let _e540 = given.uVar;
phi_897_ = (_e540 > 0.5f);
}
let _e543 = phi_897_;
if _e543 {
let _e544 = (*x_1);
return mix(vec2<f32>((-0.09f + (0.04f * sin((_e544 * 2.1f)))), 0.15f), vec2<f32>(-0.3f, 0.4f), vec2(_e537));
}
if _e538 {
let _e552 = (*x_1);
return mix(vec2<f32>((-0.235f + (0.24f * smoothstep(-0.2f, 1.2f, _e552))), 0.1f), vec2<f32>(-0.3f, 0.37f), vec2(_e537));
}
let _e560 = given.uVar;
if (_e560 > 0.5f) {
let _e562 = (*x_1);
let _e567 = (*x_1);
let _e573 = (*x_1);
return vec2<f32>(((-0.09f + (0.04f * sin((_e562 * 2.1f)))) + (0.025f * sin(((_e567 * 3.7f) + 1f)))), ((0.15f + (0.035f * sin(((_e573 * 1.7f) + 2f)))) * _e532));
}
let _e581 = (*x_1);
let _e582 = smoothstep(-0.2f, 1.2f, _e581);
let _e585 = (*x_1);
let _e592 = (*x_1);
return vec2<f32>(((-0.235f + (0.24f * _e582)) + (0.05f * sin(((_e585 * 4.6f) + 1.2f)))), ((mix(0.115f, 0.06f, _e582) * (1f + (0.2f * sin(((_e592 * 6f) + 2f))))) * _e532));
}
fn rpRand_f(p_3: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_28: vec2<f32>;
let _e528 = (*p_3);
param_28 = _e528;
let _e529 = hash21_f((&param_28));
return fract((vec3<f32>(1f, 57.31f, 131.7f) * _e529));
}
fn rpNoise_f(p_4: ptr<function, vec2<f32>>) -> vec3<f32> {
var f: vec2<f32>;
var param_29: vec2<f32>;
var param_30: vec2<f32>;
var param_31: vec2<f32>;
var param_32: vec2<f32>;
let _e532 = (*p_4);
let _e533 = floor(_e532);
let _e534 = (*p_4);
let _e535 = fract(_e534);
f = ((_e535 * _e535) * (vec2<f32>(3f, 3f) - (_e535 * 2f)));
param_29 = _e533;
let _e540 = rpRand_f((&param_29));
param_30 = (_e533 + vec2<f32>(1f, 0f));
let _e542 = rpRand_f((&param_30));
let _e544 = f[0u];
param_31 = (_e533 + vec2<f32>(0f, 1f));
let _e548 = rpRand_f((&param_31));
param_32 = (_e533 + vec2<f32>(1f, 1f));
let _e550 = rpRand_f((&param_32));
let _e551 = f[0u];
let _e555 = f[1u];
return mix(mix(_e540, _e542, vec3(_e544)), mix(_e548, _e550, vec3(_e551)), vec3(_e555));
}
fn rpPaint_f(s_2: ptr<function, vec2<f32>>, boat: ptr<function, vec2<f32>>) {
var param_33: i32;
var param_34: vec2<f32>;
var param_35: vec2<f32>;
var rv: vec2<f32>;
var param_36: f32;
var sky: vec3<f32>;
var param_37: vec2<f32>;
var param_38: f32;
var param_39: f32;
var param_40: f32;
var param_41: vec2<f32>;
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
var param_56: f32;
var param_57: f32;
var param_58: vec2<f32>;
var run: vec3<f32>;
var param_59: vec2<f32>;
var param_60: vec2<f32>;
var param_61: f32;
var param_62: f32;
var param_63: i32;
var param_64: f32;
var param_65: f32;
var param_66: f32;
var param_67: f32;
var param_68: vec2<f32>;
var param_69: f32;
var param_70: f32;
var param_71: f32;
var param_72: f32;
var param_73: f32;
var param_74: f32;
var param_75: f32;
var param_76: f32;
var r_1: vec2<f32>;
var param_77: f32;
var m: vec4<f32>;
var param_78: f32;
var param_79: vec2<f32>;
var o_2: vec2<f32>;
var param_80: f32;
var param_81: f32;
var param_82: f32;
var param_83: f32;
var param_84: f32;
var param_85: f32;
var param_86: f32;
var tr: vec2<f32>;
var param_87: f32;
var param_88: f32;
var param_89: f32;
var param_90: f32;
var param_91: f32;
var param_92: f32;
var param_93: i32;
var param_94: f32;
var param_95: f32;
var param_96: f32;
var param_97: f32;
var param_98: f32;
var o_3: vec2<f32>;
var param_99: i32;
var param_100: f32;
var param_101: f32;
var param_102: f32;
var param_103: f32;
var b_1: vec3<f32>;
var param_104: vec2<f32>;
var param_105: vec2<f32>;
var q_3: vec2<f32>;
var param_106: f32;
var c_6: vec2<f32>;
var param_107: vec2<f32>;
var phi_6814_: f32;
var phi_6815_: f32;
var phi_6816_: f32;
var phi_6849_: f32;
var phi_6817_: i32;
var phi_6844_: bool;
var phi_1689_: bool;
var phi_6847_: f32;
var phi_6853_: i32;
var phi_6863_: f32;
var phi_6857_: f32;
var phi_6869_: f32;
var phi_6818_: f32;
var phi_6819_: i32;
var phi_6841_: f32;
var phi_6820_: i32;
var phi_6824_: f32;
var phi_2423_: bool;
var phi_6825_: vec3<f32>;
var phi_6827_: f32;
var phi_6826_: i32;
var phi_6830_: f32;
var local_4: f32;
var phi_2754_: bool;
var phi_6821_: i32;
var local_5: f32;
rpTint = vec3<f32>(1f, 1f, 1f);
let _e616 = given.uOwn[7i];
let _e617 = (_e616 > 0f);
if _e617 {
param_33 = 2i;
let _e618 = rpInk_f((&param_33));
rpK = _e618;
}
let _e620 = given.uVar;
let _e621 = (_e620 > 0.5f);
let _e624 = given.uOwn[5i];
let _e625 = max(_e624, 0f);
let _e627 = max(-(_e624), 0f);
let _e628 = (*s_2);
param_34 = (_e628 * 8f);
let _e630 = rpNoise_f((&param_34));
rpN = _e630;
let _e631 = (*s_2);
param_35 = ((_e631 * vec2<f32>(27f, 21f)) + vec2<f32>(5f, 5f));
let _e634 = rpNoise_f((&param_35));
rpM = _e634;
let _e635 = rpN;
let _e639 = (*s_2);
(*s_2) = (_e639 + ((_e635.xz - vec2<f32>(0.5f, 0.5f)) * 0.005f));
let _e642 = (*s_2)[0u];
let _e644 = (*s_2)[1u];
param_36 = _e642;
let _e645 = rpRiver_f((&param_36));
rv = _e645;
rpD = 0f;
if (_e644 > 0f) {
let _e649 = given.uTime;
param_37 = vec2<f32>(((_e642 * 1.7f) + (_e649 * 0.006f)), ((_e644 * 13f) + 3f));
let _e655 = rpNoise_f((&param_37));
sky = _e655;
let _e657 = sky[0u];
let _e660 = rpN[0u];
let _e664 = rpM[0u];
let _e669 = given.uPad;
let _e673 = ((((((_e657 * 0.8f) + (_e660 * 0.14f)) + (_e664 * 0.06f)) - 0.68f) + (0.22f * _e669)) + (0.1f * _e625));
let _e689 = sky[1u];
rpD = ((((0.07f + (0.2f * _e669)) * smoothstep(0f, 0.016f, _e673)) * (0.65f + (0.7f * (1f - smoothstep(0f, 0.045f, _e673))))) + ((((0.4f * _e627) + (0.36f * _e625)) * smoothstep(-0.1f, 0.4f, _e644)) * (0.7f + (0.6f * _e689))));
if _e621 {
let _e694 = rpD;
let _e695 = sky[1u];
let _e699 = rpN[1u];
let _e703 = given.uCue;
rpD = mix(_e694, ((0.75f + (0.5f * _e695)) + (0.3f * _e699)), (clamp((1.2f * _e703), 0f, 1f) * 0.9f));
}
let _e709 = max(-(_e616), 0f);
if (_e709 > 0f) {
if _e621 {
let _e712 = (_e642 + 0.6f);
phi_6814_ = ((_e712 - (floor((_e712 / 1.7f)) * 1.7f)) - 0.85f);
} else {
phi_6814_ = (_e642 - 0.15f);
}
let _e720 = phi_6814_;
let _e725 = rpM[0u];
let _e728 = ((length(vec2<f32>(_e720, (_e644 - 0.235f))) - 0.1f) + (0.003f * (_e725 - 0.5f)));
let _e729 = sky[1u];
let _e731 = rpN[0u];
let _e735 = given.uDrone;
let _e741 = rpD;
rpD = (_e741 + ((_e709 * ((0.3f + ((0.4f * _e729) * _e731)) + (0.2f * _e735))) * smoothstep(0f, 0.3f, _e644)));
let _e743 = rpPx;
let _e745 = rpPx;
let _e748 = rpD;
rpD = (_e748 * mix(1f, smoothstep(-(_e743), _e745, _e728), _e709));
param_38 = _e728;
param_39 = 0.0016f;
let _e750 = rpLine_f((&param_38), (&param_39));
let _e752 = max(_e728, 0f);
let _e761 = rpD;
rpD = (_e761 + (_e709 * ((0.6f * _e750) + ((0.3f * exp((_e752 * -22f))) * step(0f, _e728)))));
}
let _e764 = rpD;
rpD = (_e764 * smoothstep(0f, 0.12f, _e644));
}
if _e621 {
phi_6815_ = -0.02f;
} else {
phi_6815_ = (-0.17f + (0.24f * smoothstep(-0.2f, 1.2f, _e642)));
}
let _e770 = phi_6815_;
let _e772 = max(-(_e616), 0f);
let _e774 = (1f - (0.85f * _e772));
let _e775 = (_e772 > 0f);
phi_6816_ = _e770;
if _e775 {
phi_6816_ = mix(_e770, 0.07f, _e772);
}
let _e778 = phi_6816_;
let _e780 = rv[0u];
let _e782 = rv[1u];
if (_e644 > min(_e778, (_e780 + (0.4f * _e782)))) {
phi_6849_ = 0.16f;
phi_6817_ = 0i;
loop {
let _e788 = phi_6849_;
let _e790 = phi_6817_;
if (_e790 < 2i) {
let _e792 = !(_e621);
phi_1689_ = _e792;
if _e792 {
if (_e790 == 0i) {
phi_6844_ = (_e644 < 0.13f);
} else {
phi_6844_ = (_e644 > (_e778 + 0.36f));
}
let _e798 = phi_6844_;
phi_1689_ = _e798;
}
let _e800 = phi_1689_;
if _e800 {
phi_6869_ = _e788;
continue;
}
let _e801 = f32(_e790);
phi_6847_ = _e788;
if _e792 {
phi_6847_ = select(0.115f, 0.07f, (_e790 == 0i));
}
let _e805 = phi_6847_;
phi_6853_ = -1i;
loop {
let _e813 = phi_6853_;
if (_e813 < 2i) {
let _e818 = ((2f * (floor(((((_e642 + 1.02f) / _e805) * 0.5f) - (0.5f * _e801))) + f32(_e813))) + _e801);
param_40 = ((_e818 - (floor((_e818 / 97f)) * 97f)) + 4.1f);
let _e824 = hash11_f((&param_40));
let _e826 = fract((_e824 * 37.7f));
let _e834 = given.uBands[i32((_e818 - (floor((_e818 / 16f)) * 16f)))];
let _e840 = (-1.02f + (((_e818 + 1f) + (0.6f * (_e824 - 0.5f))) * _e805));
if (_e790 == 0i) {
if _e621 {
phi_6863_ = (((0.18f + (0.17f * _e824)) + (0.14f * _e834)) * _e774);
} else {
phi_6863_ = (((0.04f + ((0.1f * _e824) * _e824)) + (0.11f * _e834)) * _e774);
}
let _e858 = phi_6863_;
let _e864 = given.uDrone;
let _e868 = given.uSpace;
let _e873 = (*s_2);
param_41 = _e873;
param_42 = _e840;
param_43 = (_e805 * (1.35f + (0.6f * _e826)));
param_44 = select(0.13f, _e778, _e621);
param_45 = _e858;
param_46 = ((_e824 * 91f) + 3f);
param_47 = (((0.15f + (0.12f * _e826)) + (0.28f * _e864)) * (1.2f - (0.4f * _e868)));
param_48 = select(0.5f, 0f, _e621);
rpHill_f((&param_41), (&param_42), (&param_43), (&param_44), (&param_45), (&param_46), (&param_47), (&param_48));
} else {
if _e621 {
phi_6857_ = (0.1f + ((0.15f * _e826) * _e826));
} else {
phi_6857_ = (0.08f + ((0.1f * _e826) * _e826));
}
let _e884 = phi_6857_;
let _e894 = given.uDrone;
let _e897 = (*s_2);
param_49 = _e897;
param_50 = _e840;
param_51 = (_e805 * (0.8f + (0.8f * _e826)));
param_52 = _e778;
param_53 = ((_e884 + (select(0.11f, 0.15f, _e621) * _e834)) * _e774);
param_54 = ((_e824 * 77f) + 8f);
param_55 = ((0.45f + (0.25f * _e824)) + (0.4f * _e894));
param_56 = 1f;
rpHill_f((&param_49), (&param_50), (&param_51), (&param_52), (&param_53), (&param_54), (&param_55), (&param_56));
}
continue;
} else {
break;
}
continuing {
phi_6853_ = (_e813 + 1i);
}
}
phi_6869_ = _e805;
continue;
} else {
break;
}
continuing {
let _e900 = phi_6869_;
phi_6849_ = _e900;
phi_6817_ = (_e790 + 1i);
}
}
}
let _e902 = rv[0u];
let _e904 = rv[1u];
let _e905 = ((_e644 - _e902) / _e904);
let _e906 = (0.1f * _e905);
let _e909 = rpN[2u];
param_57 = ((_e642 + _e906) + (0.12f * (_e909 - 0.5f)));
let _e913 = rpAlong_f((&param_57));
param_58 = vec2<f32>(_e913, select(0.85f, 0.2f, (_e905 > 0f)));
let _e917 = piece_f((&param_58));
let _e920 = given.uEnergy;
let _e921 = (0.6f * _e920);
let _e927 = (1f - (0.8f * _e772));
let _e931 = rpN[0u];
let _e936 = rpM[0u];
let _e940 = abs(_e905);
let _e942 = rv[1u];
let _e943 = (((((1f - ((0.45f * clamp((_e917.w * (0.5f + _e921)), 0f, 1f)) * _e927)) + (0.16f * (_e931 - 0.5f))) + (0.1f * (_e936 - 0.5f))) - _e940) * _e942);
if (_e943 > -0.02f) {
let _e947 = given.uTravel;
param_59 = vec2<f32>(((_e642 * 3f) - (_e947 * 0.04f)), ((_e905 * 1.7f) + 4f));
let _e953 = rpNoise_f((&param_59));
run = _e953;
let _e958 = run[0u];
let _e964 = (max((((0.85f - ((0.85f * _e905) * _e905)) + (0.95f * (_e958 - 0.5f))) - _e906), 0f) * 4.2f);
let _e966 = min(floor(_e964), 4f);
let _e967 = (_e964 - _e966);
let _e968 = rpPx;
let _e970 = rv[1u];
let _e988 = rpM[1u];
let _e992 = (((0.09f + (0.18f * (_e966 + smoothstep(0f, (0.05f + ((_e968 * 4.2f) / _e970)), _e967)))) + (((0.14f * (1f - smoothstep(0.02f, 0.3f, _e967))) * smoothstep(0f, 0.05f, _e967)) * min(_e966, 1f))) * ((1f - (0.55f * _e627)) * (0.85f + (0.3f * _e988))));
phi_6818_ = _e992;
if _e775 {
let _e993 = (*s_2);
param_60 = _e993;
let _e994 = rpScales_f((&param_60));
phi_6818_ = mix(_e992, _e994, _e772);
}
let _e997 = phi_6818_;
let _e1002 = ((_e644 + (0.004f * sin((_e642 * 13f)))) * 120f);
let _e1003 = floor(_e1002);
param_61 = _e1003;
let _e1004 = hash11_f((&param_61));
let _e1010 = fract((((_e642 * 2.3f) + (_e1004 * 9f)) - (_e947 * 0.015f)));
let _e1019 = given.uTexture;
let _e1020 = (0.2f * _e1019);
let _e1035 = (*s_2);
let _e1036 = (*boat);
let _e1042 = given.uHits;
let _e1045 = ((length(((_e1035 - _e1036) * vec2<f32>(0.7f, 1.5f))) - 0.13f) - (0.22f * (1f - _e1042)));
let _e1055 = rpD;
param_62 = _e943;
let _e1056 = rpWash_f((&param_62));
rpD = mix(_e1055, mix((_e997 + ((((((1f - smoothstep(0.08f, 0.26f, abs(((_e1002 - _e1003) - 0.5f)))) * smoothstep(0f, 0.12f, _e1010)) * (1f - smoothstep((0.2f + _e1020), (0.4f + _e1020), _e1010))) * step(0.45f, fract((_e1004 * 7.7f)))) * (0.14f + (0.4f * _e1019))) * _e927)), 0.04f, ((clamp((_e1042 * 1.3f), 0f, 1f) * 0.75f) * exp(((-(_e1045) * _e1045) * 420f)))), _e1056);
if _e617 {
let _e1058 = rpK;
param_63 = 1i;
let _e1059 = rpInk_f((&param_63));
param_64 = (_e943 + 0.004f);
let _e1061 = rpWash_f((&param_64));
rpK = mix(_e1058, _e1059, vec3(_e1061));
}
let _e1065 = rpM[2u];
param_65 = _e943;
param_66 = (0.001f + (0.003f * _e1065));
let _e1068 = rpLine_f((&param_65), (&param_66));
let _e1069 = rpN[2u];
let _e1073 = rpD;
rpD = (_e1073 + (_e1068 * (0.35f + (0.5f * _e1069))));
}
let _e1075 = rv[0u];
if (_e644 < _e1075) {
phi_6819_ = -1i;
loop {
let _e1078 = phi_6819_;
if (_e1078 < 2i) {
let _e1084 = (floor(((_e642 * 4.7619047f) + 0.5f)) + f32(_e1078));
param_67 = ((_e1084 - (floor((_e1084 / 61f)) * 61f)) + 6.6f);
let _e1090 = hash11_f((&param_67));
let _e1097 = rv[0u];
let _e1098 = rv[1u];
if _e621 {
phi_6841_ = (0.3f + (0.75f * _e1090));
} else {
phi_6841_ = (0.35f + (0.35f * _e1090));
}
let _e1106 = phi_6841_;
let _e1113 = given.uLow;
let _e1116 = (*s_2);
param_68 = _e1116;
param_69 = ((_e1084 + (0.3f * (_e1090 - 0.5f))) * 0.21f);
param_70 = (0.2f + (0.16f * _e1090));
param_71 = -0.56f;
param_72 = ((((_e1097 - _e1098) + 0.56f) * _e1106) + 0.04f);
param_73 = (_e1090 * 63f);
param_74 = ((0.5f + (0.3f * _e1090)) + (0.2f * _e1113));
param_75 = 1f;
rpHill_f((&param_68), (&param_69), (&param_70), (&param_71), (&param_72), (&param_73), (&param_74), (&param_75));
continue;
} else {
break;
}
continuing {
phi_6819_ = (_e1078 + 1i);
}
}
}
let _e1118 = select(0.235f, 0.3f, _e621);
let _e1119 = (_e642 / _e1118);
if (_e940 < 1.6f) {
phi_6820_ = 0i;
loop {
let _e1123 = phi_6820_;
if (_e1123 < 2i) {
if (fract(_e1119) < 0.5f) {
phi_6824_ = -(f32(_e1123));
} else {
phi_6824_ = f32(_e1123);
}
let _e1131 = phi_6824_;
let _e1132 = (floor(_e1119) + _e1131);
param_76 = ((_e1132 - (floor((_e1132 / 83f)) * 83f)) + 2.7f);
let _e1138 = hash11_f((&param_76));
let _e1140 = fract((_e1138 * 91.3f));
let _e1143 = (0.3f * (_e1138 - 0.5f));
let _e1145 = (((_e1132 + 0.5f) + _e1143) * _e1118);
param_77 = _e1145;
let _e1150 = rpRiver_f((&param_77));
r_1 = _e1150;
param_78 = _e1145;
let _e1151 = rpAlong_f((&param_78));
let _e1152 = ((_e1132 - (floor((_e1132 / 2f)) * 2f)) < 0.5f);
param_79 = vec2<f32>(_e1151, select(0.68f, 0.34f, _e1152));
let _e1155 = piece_f((&param_79));
m = _e1155;
let _e1159 = m[3u];
let _e1164 = ((0.35f * smoothstep(0.35f, 0.8f, _e1140)) + (1.1f * clamp((_e1159 * (0.6f + _e921)), 0f, 1f)));
if (_e1164 < 0.02f) {
continue;
}
let _e1166 = smoothstep(0.1f, 0.35f, _e1164);
let _e1167 = smoothstep(0f, 0.2f, _e1164);
let _e1170 = (min(_e1164, 1f) * select(1f, 1.25f, _e621));
let _e1171 = (*s_2);
let _e1173 = r_1[0u];
let _e1175 = r_1[1u];
let _e1180 = (_e1171 - vec2<f32>(_e1145, (_e1173 + (_e1175 * select(-0.45f, 0.3f, _e1152)))));
o_2 = _e1180;
let _e1182 = (0.035f + (0.075f * _e1170));
let _e1185 = ((0.012f + (0.032f * _e1170)) * _e1167);
let _e1187 = o_2[0u];
let _e1188 = o_2[0u];
let _e1192 = (1f - ((_e1187 * _e1188) / (_e1182 * _e1182)));
let _e1193 = (_e1192 < -0.6f);
phi_2423_ = _e1193;
if !(_e1193) {
let _e1196 = o_2[1u];
phi_2423_ = (abs(_e1196) > 0.14f);
}
let _e1200 = phi_2423_;
if _e1200 {
continue;
}
let _e1202 = rpN[0u];
let _e1205 = rpM[0u];
let _e1210 = o_2[1u];
let _e1212 = o_2[1u];
let _e1216 = min((((_e1185 * _e1192) * ((0.75f + (0.5f * _e1202)) + (0.3f * _e1205))) - _e1210), (_e1212 + ((0.008f * _e1192) * _e1167)));
let _e1217 = o_2[0u];
let _e1219 = rpN[1u];
param_80 = (_e1217 - (_e1182 * (0.1f + (0.5f * (_e1219 - 0.5f)))));
let _e1225 = rpWash_f((&param_80));
let _e1229 = o_2[1u];
let _e1232 = o_2[1u];
let _e1237 = rpD;
rpD = (_e1237 * (1f - ((((0.7f * _e1167) * smoothstep(0f, 0.6f, _e1192)) * smoothstep(-0.02f, -0.004f, _e1229)) * (1f - smoothstep(0f, 0.012f, _e1232)))));
param_81 = _e1216;
param_82 = (0.06f + (0.5f * _e1225));
param_83 = 0.2f;
param_84 = _e1167;
rpLay_f((&param_81), (&param_82), (&param_83), (&param_84));
let _e1242 = rpM[0u];
param_85 = _e1216;
param_86 = (0.0012f + (0.002f * _e1242));
let _e1245 = rpLine_f((&param_85), (&param_86));
let _e1247 = rpD;
rpD = (_e1247 + ((0.9f * _e1167) * _e1245));
let _e1249 = m[3u];
if (_e1249 > 0.01f) {
let _e1252 = m[3u];
phi_6825_ = (_e1155.xyz / vec3(_e1252));
} else {
phi_6825_ = vec3<f32>(1f, 1f, 1f);
}
let _e1256 = phi_6825_;
tr = (_e1180 - vec2<f32>((-0.2f * _e1182), (_e1185 * 0.7f)));
let _e1264 = (((0.03f + (0.04f * _e1140)) * _e1166) + 0.001f);
let _e1266 = given.uTime;
let _e1273 = tr[1u];
let _e1276 = tr[0u];
tr[0u] = (_e1276 - ((_e1143 + (0.05f * sin(((_e1266 * 0.31f) + _e1132)))) * _e1273));
let _e1278 = tr[1u];
if (_e1278 < _e1264) {
let _e1280 = tr[0u];
param_87 = _e1280;
param_88 = 0.0018f;
let _e1281 = rpLine_f((&param_87), (&param_88));
let _e1283 = tr[1u];
let _e1287 = rpD;
rpD = (_e1287 + (((0.9f * _e1281) * smoothstep(0f, 0.004f, _e1283)) * _e1166));
}
phi_6827_ = 1000f;
phi_6826_ = 0i;
loop {
let _e1290 = phi_6827_;
let _e1292 = phi_6826_;
local_4 = _e1290;
if (_e1292 < 3i) {
let _e1294 = tr;
if (_e1292 == 1i) {
phi_6830_ = 1.15f;
} else {
phi_6830_ = (0.8f + (0.2f * _e1138));
}
let _e1302 = phi_6830_;
local_5 = min(_e1290, (length(((_e1294 - (vec2<f32>(((0.55f * f32(_e1292)) - 0.5f), _e1302) * _e1264)) * vec2<f32>(0.62f, 1.5f))) - (_e1264 * 0.36f)));
continue;
} else {
break;
}
continuing {
let _e1561 = local_5;
phi_6827_ = _e1561;
phi_6826_ = (_e1292 + 1i);
}
}
let _e1313 = rpM[1u];
let _e1316 = rpN[1u];
let _e1321 = local_4;
let _e1322 = (_e1321 + ((0.012f * (_e1313 - 0.5f)) + (0.006f * (_e1316 - 0.5f))));
let _e1323 = -(_e1322);
let _e1325 = rpM[2u];
param_89 = _e1323;
param_90 = (0.75f + (0.5f * _e1325));
param_91 = 0.3f;
param_92 = _e1166;
rpLay_f((&param_89), (&param_90), (&param_91), (&param_92));
if _e617 {
let _e1328 = rpK;
param_93 = 3i;
let _e1329 = rpInk_f((&param_93));
param_94 = (_e1216 + 0.003f);
let _e1331 = rpWash_f((&param_94));
param_95 = (0.003f - _e1322);
let _e1333 = rpWash_f((&param_95));
rpK = mix(_e1328, _e1329, vec3(max(_e1331, (_e1333 * _e1166))));
}
let _e1338 = rpTint;
param_96 = _e1216;
let _e1344 = rpWash_f((&param_96));
param_97 = _e1323;
let _e1345 = rpWash_f((&param_97));
let _e1348 = m[3u];
rpTint = mix(_e1338, mix(vec3<f32>(1f, 1f, 1f), _e1256, vec3((0.6f * (1f - max(_e616, 0f))))), vec3(((max(_e1344, (_e1345 * _e1166)) * clamp(_e1348, 0f, 1f)) * 0.9f)));
continue;
} else {
break;
}
continuing {
phi_6820_ = (_e1123 + 1i);
}
}
}
if (_e644 < select(-0.17f, 0f, _e621)) {
let _e1357 = select(0.2f, 0.26f, _e621);
let _e1359 = floor((_e642 / _e1357));
param_98 = ((_e1359 - (floor((_e1359 / 71f)) * 71f)) + 8.8f);
let _e1365 = hash11_f((&param_98));
o_3 = vec2<f32>((_e642 - (((_e1359 + 0.4f) + (0.2f * _e1365)) * _e1357)), ((_e644 + select(0.46f, 0.5f, _e621)) - (0.03f * _e1365)));
let _e1380 = (smoothstep(0.1f, 0.2f, fract((_e1365 * 17.3f))) * (1f - _e772));
let _e1381 = (_e1380 > 0f);
phi_2754_ = _e1381;
if _e1381 {
let _e1383 = o_3[1u];
phi_2754_ = (_e1383 > -0.03f);
}
let _e1386 = phi_2754_;
if _e1386 {
phi_6821_ = 0i;
loop {
let _e1388 = phi_6821_;
if (_e1388 < 6i) {
let _e1390 = f32(_e1388);
let _e1394 = fract(((_e1365 * 13.1f) + (_e1390 * 0.618f)));
let _e1400 = given.uPhrase;
let _e1405 = o_3[1u];
let _e1406 = (_e1405 / (((0.1f + (0.13f * _e1394)) * select(1f, 1.35f, _e621)) * (0.85f + (0.2f * _e1400))));
if (_e1406 > 1f) {
continue;
}
let _e1417 = given.uTime;
let _e1425 = ((((_e1390 - 2.5f) * 0.006f) + ((((_e1394 - 0.5f) * 0.16f) * _e1406) * _e1406)) + (((0.012f * _e1406) * sin((((_e1417 * 0.4f) + _e1390) + _e1359))) * (0.4f + _e1400)));
if _e617 {
let _e1426 = rpK;
param_99 = 3i;
let _e1427 = rpInk_f((&param_99));
let _e1429 = o_3[0u];
param_100 = (_e1429 - _e1425);
param_101 = 0.005f;
let _e1431 = rpLine_f((&param_100), (&param_101));
rpK = mix(_e1426, _e1427, vec3(((_e1380 * _e1431) * step(_e1406, 1f))));
}
let _e1437 = rpD;
let _e1439 = o_3[0u];
param_102 = (_e1439 - _e1425);
param_103 = (((0.0046f * (1f - _e1406)) * smoothstep(-0.2f, 0.3f, _e1406)) + 0.0006f);
let _e1446 = rpLine_f((&param_102), (&param_103));
rpD = max(_e1437, (((_e1380 * _e1446) * (0.5f + (0.7f * _e1400))) * (0.55f + (0.45f * _e1394))));
continue;
} else {
break;
}
continuing {
phi_6821_ = (_e1388 + 1i);
}
}
}
}
let _e1456 = (*s_2);
let _e1457 = (*boat);
let _e1461 = ((_e1456 - _e1457) / vec2(select(1f, 1.4f, _e621)));
param_104 = _e1461;
let _e1462 = rpBoatAt_f((&param_104));
b_1 = _e1462;
let _e1466 = rpM[0u];
let _e1474 = rpD;
rpD = (_e1474 * (1f - (0.9f * (1f - smoothstep(0.034f, 0.042f, (length(((_e1461 * vec2<f32>(0.6f, 1.5f)) + vec2<f32>(0f, -0.004f))) + (0.02f * (_e1466 - 0.5f))))))));
let _e1476 = rpD;
let _e1478 = b_1[1u];
let _e1481 = b_1[0u];
let _e1483 = b_1[2u];
rpD = mix(mix(_e1476, 0.42f, _e1478), 1.5f, max(_e1481, _e1483));
let _e1486 = rpD;
param_105 = _e1461;
let _e1487 = rpBirds_f((&param_105));
rpD = mix(_e1486, 1.4f, _e1487);
if (_e625 > 0f) {
param_106 = -0.25f;
let _e1490 = rot_f((&param_106));
let _e1491 = (*s_2);
let _e1495 = given.uTravel;
let _e1496 = (_e1495 * 0.25f);
let _e1502 = (((_e1490 * _e1491) * vec2<f32>(85f, 9f)) + vec2<f32>(0f, (_e1496 - (floor((_e1496 / 64f)) * 64f))));
q_3 = _e1502;
c_6 = floor(_e1502);
let _e1506 = c_6[0u];
let _e1508 = c_6[1u];
param_107 = vec2<f32>(_e1506, (_e1508 - (floor((_e1508 / 64f)) * 64f)));
let _e1514 = hash21_f((&param_107));
let _e1517 = rpPx;
let _e1521 = q_3[0u];
let _e1529 = q_3[1u];
let _e1533 = q_3[1u];
let _e1538 = rpD;
rpD = (_e1538 + (((((0.3f * _e625) * step(0.68f, _e1514)) * (1f - smoothstep(0.05f, (0.05f + (85f * _e1517)), abs((fract(_e1521) - 0.5f))))) * smoothstep(0f, 0.2f, fract(_e1529))) * (1f - smoothstep(0.5f, 0.9f, fract(_e1533)))));
}
return;
}
fn rpBoat_f() -> vec2<f32> {
var r_2: vec2<f32>;
var param_108: f32;
var phi_6879_: f32;
let _e529 = given.uVar;
if (_e529 > 0.5f) {
let _e532 = given.uTravel;
let _e536 = given.uLoop;
phi_6879_ = (((_e532 * 0.006f) + 0.12f) - (0.2f * cos((6.2831855f * _e536))));
} else {
let _e542 = given.uLoop;
phi_6879_ = (-0.2f - (0.34f * cos((6.2831855f * _e542))));
}
let _e548 = phi_6879_;
param_108 = _e548;
let _e549 = rpRiver_f((&param_108));
r_2 = _e549;
let _e551 = r_2[0u];
let _e553 = r_2[1u];
let _e557 = given.uTime;
return vec2<f32>(_e548, ((_e551 - (0.02f * _e553)) + (0.0015f * sin((_e557 * 0.7f)))));
}
fn rpPigBase_f() -> vec3<f32> {
let _e528 = given.uOwn[0i];
return mix(mix(vec3<f32>(2.35f, 1.6f, 0.72f), vec3<f32>(0.55f, 1.75f, 2.1f), vec3(max(-(_e528), 0f))), vec3<f32>(2.4f, 0.85f, 1.35f), vec3(max(_e528, 0f)));
}
fn noise_f(p_5: ptr<function, vec2<f32>>) -> f32 {
var f_1: vec2<f32>;
var param_109: vec2<f32>;
var param_110: vec2<f32>;
var param_111: vec2<f32>;
var param_112: vec2<f32>;
let _e532 = (*p_5);
let _e533 = floor(_e532);
let _e534 = (*p_5);
let _e535 = fract(_e534);
f_1 = ((_e535 * _e535) * (vec2<f32>(3f, 3f) - (_e535 * 2f)));
param_109 = _e533;
let _e540 = hash21_f((&param_109));
param_110 = (_e533 + vec2<f32>(1f, 0f));
let _e542 = hash21_f((&param_110));
let _e544 = f_1[0u];
param_111 = (_e533 + vec2<f32>(0f, 1f));
let _e547 = hash21_f((&param_111));
param_112 = (_e533 + vec2<f32>(1f, 1f));
let _e549 = hash21_f((&param_112));
let _e550 = f_1[0u];
let _e553 = f_1[1u];
return mix(mix(_e540, _e542, _e544), mix(_e547, _e549, _e550), _e553);
}
fn rpJar_f(p_6: ptr<function, vec2<f32>>) -> vec3<f32> {
var ro: vec3<f32>;
var rd: vec3<f32>;
var jc: vec3<f32>;
var jr: vec3<f32>;
var g: vec2<f32>;
var k: vec4<f32>;
var param_113: vec2<f32>;
var k_1: vec4<f32>;
var rr: vec3<f32>;
var param_114: i32;
var P: vec3<f32>;
var n_1: vec3<f32>;
var s_3: vec2<f32>;
var boat_1: vec2<f32>;
var param_115: f32;
var param_116: vec2<f32>;
var param_117: vec2<f32>;
var param_118: f32;
var param_119: f32;
var param_120: i32;
var param_121: f32;
var param_122: f32;
var param_123: f32;
var param_124: f32;
var param_125: f32;
var param_126: f32;
var param_127: f32;
var param_128: f32;
var param_129: f32;
var param_130: f32;
var param_131: f32;
var param_132: f32;
var r_3: vec3<f32>;
var g_1: vec2<f32>;
var phi_6991_: f32;
var phi_6990_: vec3<f32>;
var phi_6993_: f32;
var phi_6992_: vec3<f32>;
var phi_7001_: vec3<f32>;
var phi_4826_: bool;
var phi_6996_: f32;
var phi_6994_: i32;
var phi_7146_: vec4<f32>;
var phi_6997_: vec3<f32>;
var local_6: f32;
var phi_7074_: vec3<f32>;
var phi_7075_: vec3<f32>;
var phi_7032_: f32;
var phi_7003_: f32;
var phi_7002_: i32;
var phi_7134_: vec4<f32>;
var phi_7136_: vec3<f32>;
var phi_7165_: vec3<f32>;
var phi_7163_: f32;
var phi_7151_: f32;
var phi_7159_: f32;
var phi_7150_: f32;
var local_7: f32;
var local_8: vec3<f32>;
var phi_7073_: vec3<f32>;
var phi_7027_: f32;
var phi_7005_: vec3<f32>;
var phi_7004_: vec3<f32>;
var phi_7129_: f32;
var phi_7011_: f32;
var phi_7006_: f32;
var phi_5438_: bool;
var phi_7126_: f32;
var phi_7097_: f32;
var phi_7036_: f32;
var phi_7008_: f32;
var phi_7038_: vec2<f32>;
var phi_7049_: f32;
var phi_7046_: f32;
var phi_7051_: f32;
var phi_5831_: bool;
var phi_7056_: f32;
var phi_7058_: f32;
var phi_7060_: vec3<f32>;
var phi_7086_: vec3<f32>;
var phi_7113_: vec3<f32>;
var local_9: f32;
var local_10: vec3<f32>;
var local_11: vec3<f32>;
var local_12: f32;
let _e565 = given.uOwn[3i];
let _e567 = max(-(_e565), 0f);
let _e568 = max(_e565, 0f);
let _e571 = given.uOwn[2i];
let _e573 = max(-(_e571), 0f);
let _e574 = max(_e571, 0f);
let _e576 = given.uTravel;
let _e577 = (_e576 * 0.006f);
let _e579 = given.uLoop;
let _e583 = (_e577 + (0.1f * sin((6.2831855f * _e579))));
let _e585 = (1.9f + (0.9f * _e567));
ro = vec3<f32>((-0.07f - (0.1f * _e567)), (0.72f + (0.75f * _e568)), -2f);
let _e592 = ro[0u];
let _e597 = vec3<f32>(_e592, ((0.19f + (0.2f * _e568)) - (0.02f * _e567)), 0f);
let _e600 = given.uOwn[6i];
let _e601 = max(_e600, 0f);
let _e603 = max(-(_e600), 0f);
let _e604 = (_e601 > 0f);
phi_6991_ = _e585;
phi_6990_ = _e597;
if _e604 {
let _e605 = ro;
let _e609 = vec3(_e601);
ro = mix(_e605, vec3<f32>(-0.5f, (0.95f + (1.2f * _e568)), -6.6f), _e609);
phi_6991_ = mix(_e585, (2.9f + (1.6f * _e567)), _e601);
phi_6990_ = mix(_e597, vec3<f32>(-0.05f, -0.02f, 0f), _e609);
}
let _e616 = phi_6991_;
let _e618 = phi_6990_;
let _e619 = (_e603 > 0f);
phi_6993_ = _e616;
phi_6992_ = _e618;
if _e619 {
let _e620 = ro;
let _e624 = vec3(_e603);
ro = mix(_e620, vec3<f32>(-0.1f, (1.75f + (0.7f * _e568)), -1.6f), _e624);
phi_6993_ = mix(_e616, (1.36f + (0.6f * _e567)), _e603);
phi_6992_ = mix(_e618, vec3<f32>(0f, -0.32f, -0.02f), _e624);
}
let _e631 = phi_6993_;
let _e633 = phi_6992_;
let _e634 = ro;
let _e636 = normalize((_e633 - _e634));
let _e638 = normalize(cross(vec3<f32>(0f, 1f, 0f), _e636));
let _e642 = (*p_6)[0u];
let _e646 = (*p_6)[1u];
let _e649 = normalize((((_e636 * _e631) + (_e638 * _e642)) + (cross(_e636, _e638) * _e646)));
rd = _e649;
let _e650 = vec3(_e574);
let _e652 = vec3(_e573);
let _e655 = given.uLevel;
let _e657 = (1f + (0.1f * _e655));
let _e658 = (mix(mix(vec3<f32>(1f, 0.93f, 0.82f), vec3<f32>(1f, 1f, 1f), _e650), vec3<f32>(1.05f, 0.76f, 0.5f), _e652) * _e657);
let _e664 = given.uMic;
let _e666 = (mix((vec3<f32>(0.8f, 0.88f, 1f) * (0.26f + (0.22f * _e574))), vec3<f32>(0.1f, 0.13f, 0.2f), _e652) + (vec3<f32>(0.12f, 0.07f, 0.03f) * _e664));
let _e668 = normalize(mix(vec3<f32>(-0.75f, 0.42f, -0.55f), vec3<f32>(0.75f, 0.15f, -0.5f), _e652));
let _e669 = (*p_6);
let _e671 = (*p_6);
let _e673 = dot((_e669 - vec2<f32>(-1f, 0.35f)), (_e671 - vec2<f32>(-1f, 0.35f)));
let _e676 = exp((_e673 * -1.6f));
let _e680 = (1f - (0.8f * _e573));
let _e683 = ((mix(vec3<f32>(0.085f, 0.065f, 0.052f), vec3<f32>(0.46f, 0.37f, 0.28f), vec3(_e676)) * _e680) + (vec3<f32>(0.42f, 0.4f, 0.37f) * _e574));
let _e686 = given.uOwn[7i];
let _e687 = (_e686 > 0f);
phi_7001_ = _e683;
if _e687 {
let _e690 = given.uKind[4i];
phi_7001_ = mix(_e683, ((_e690 * _e690) * ((0.12f + (_e676 * 0.8f)) + (0.55f * _e574))), vec3(((0.9f * _e686) * (1f - (0.6f * _e573)))));
}
let _e704 = phi_7001_;
jc = vec3<f32>(0f, 0f, 0f);
jr = vec3<f32>(1f, 0.9f, 1f);
let _e705 = max(_e601, _e603);
let _e706 = (_e705 > 0f);
phi_4826_ = _e706;
if _e706 {
let _e708 = rd[1u];
phi_4826_ = (_e708 < -0.01f);
}
let _e711 = phi_4826_;
phi_7074_ = _e704;
if _e711 {
let _e713 = ro[1u];
let _e716 = rd[1u];
let _e718 = ro;
let _e722 = (_e718.xz + (_e649.xz * ((-0.8f - _e713) / _e716)));
g = _e722;
phi_6996_ = 1f;
phi_6994_ = 0i;
loop {
let _e724 = phi_6996_;
let _e726 = phi_6994_;
local_6 = _e724;
if (_e726 < select(1i, 5i, (_e600 > 0f))) {
if (_e726 == 0i) {
phi_7146_ = vec4<f32>(0f, 0f, 1f, 0f);
} else {
let _e732 = table_0[_e726];
phi_7146_ = _e732;
}
let _e734 = phi_7146_;
k = _e734;
let _e738 = k[0u];
k[0u] = (_e738 * (3f - (2f * _e601)));
let _e740 = k;
let _e742 = (_e722 - _e740.xy);
let _e743 = dot(_e742, vec2<f32>(0.78f, 0.62f));
let _e746 = k[2u];
let _e748 = k[2u];
let _e761 = k[2u];
let _e763 = k[2u];
local_9 = ((_e724 * (1f - (0.75f * (1f - smoothstep((0.3f * _e746), (0.75f * _e748), length(_e742)))))) * (1f - (((0.5f * smoothstep(-0.3f, 0.3f, _e743)) * (1f - smoothstep(0.7f, 2.2f, _e743))) * (1f - smoothstep((0.35f * _e761), (0.95f * _e763), abs(dot(_e742, vec2<f32>(0.62f, -0.78f))))))));
continue;
} else {
break;
}
continuing {
let _e1576 = local_9;
phi_6996_ = _e1576;
phi_6994_ = (_e726 + 1i);
}
}
let _e773 = (_e722 - vec2<f32>(2.2f, -1.4f));
let _e774 = dot(_e773, _e773);
let _e784 = g[0u];
let _e787 = g[1u];
param_113 = vec2<f32>((_e784 * 2f), (_e787 * 26f));
let _e790 = noise_f((&param_113));
let _e793 = (mix(vec3<f32>(0.4f, 0.31f, 0.23f), vec3<f32>(0.66f, 0.64f, 0.6f), _e650) * (0.85f + (0.3f * _e790)));
phi_6997_ = _e793;
if _e687 {
let _e796 = given.uKind[4i];
phi_6997_ = mix(_e793, (((_e796 * _e796) * 0.9f) + vec3<f32>(0.03f, 0.03f, 0.03f)), vec3((0.9f * _e686)));
}
let _e804 = phi_6997_;
let _e806 = local_6;
let _e812 = g[1u];
let _e816 = rd[1u];
phi_7074_ = mix(_e704, (_e804 * (mix(vec3<f32>(1f, 0.96f, 0.9f), vec3<f32>(1.1f, 0.8f, 0.55f), _e652) * (((mix(0.42f, 1.25f, _e574) * mix(1f, ((0.4f * exp((_e774 * -0.12f))) + 0.06f), _e573)) * _e806) * _e657))), vec3(((_e705 * (1f - smoothstep(1.6f, 4.5f, _e812))) * smoothstep(0.01f, 0.06f, -(_e816)))));
}
let _e823 = phi_7074_;
phi_7073_ = _e823;
phi_7027_ = 0f;
if _e604 {
phi_7075_ = _e823;
phi_7032_ = 0f;
phi_7003_ = 10000f;
phi_7002_ = 0i;
loop {
let _e825 = phi_7075_;
let _e827 = phi_7032_;
let _e829 = phi_7003_;
let _e831 = phi_7002_;
local_7 = _e829;
local_8 = _e825;
local_11 = _e825;
local_12 = _e827;
if (_e831 < 5i) {
let _e833 = (_e831 == 0i);
if _e833 {
phi_7134_ = vec4<f32>(0f, 0f, 1f, 0.9f);
} else {
let _e835 = table_0[_e831];
phi_7134_ = _e835;
}
let _e837 = phi_7134_;
k_1 = _e837;
let _e841 = k_1[0u];
k_1[0u] = (_e841 * (3f - (2f * _e601)));
let _e844 = k_1[2u];
let _e846 = k_1[3u];
let _e848 = (vec3<f32>(1f, _e846, 1f) * _e844);
rr = _e848;
let _e849 = k_1[0u];
let _e851 = rr[1u];
let _e857 = k_1[1u];
let _e858 = vec3<f32>(_e849, mix(0f, (-0.8f + (0.92f * _e851)), select(1f, _e601, _e833)), _e857);
let _e859 = ro;
let _e861 = rr[1u];
let _e865 = k_1[2u];
let _e868 = (((_e859 - _e858) - vec3<f32>(0f, (_e861 * 1.06f), 0f)) / vec3((0.115f * _e865)));
let _e869 = k_1[2u];
let _e872 = (_e649 / vec3((0.115f * _e869)));
let _e873 = dot(_e872, _e872);
let _e874 = dot(_e868, _e872);
let _e879 = ((_e874 * _e874) - (_e873 * (dot(_e868, _e868) - 1f)));
phi_7165_ = _e825;
if (_e879 > 0f) {
let _e885 = (_e868 - (_e872 * ((_e874 + sqrt(_e879)) / _e873)));
if _e687 {
let _e886 = rpPigBase_f();
param_114 = 0i;
let _e887 = rpInk_f((&param_114));
phi_7136_ = mix(_e886, _e887, vec3(_e686));
} else {
let _e890 = rpPigBase_f();
phi_7136_ = _e890;
}
let _e892 = phi_7136_;
let _e893 = rpGlaze_f();
let _e897 = given.uOwn[1i];
phi_7165_ = mix(_e825, (((_e893 * exp((-(_e892) * mix(1.1f, 0.1f, max(_e897, 0f))))) * ((_e666 * 1.2f) + (_e658 * max(dot(_e885, _e668), 0f)))) + ((_e658 * 0.5f) * pow(max(dot(_e885, normalize((_e668 - _e649))), 0f), 40f))), vec3((_e601 * smoothstep(0f, 0.5f, (_e879 / max((_e873 * 0.06f), 0.0001f))))));
}
let _e925 = phi_7165_;
let _e926 = ro;
let _e928 = ((_e926 - _e858) / _e848);
let _e929 = (_e649 / _e848);
let _e930 = dot(_e929, _e929);
let _e931 = dot(_e928, _e929);
let _e936 = ((_e931 * _e931) - (_e930 * (dot(_e928, _e928) - 1f)));
local_10 = _e925;
if (_e936 <= 0f) {
phi_7159_ = _e827;
phi_7150_ = _e829;
continue;
}
let _e941 = ((-(_e931) - sqrt(_e936)) / _e930);
phi_7163_ = _e827;
phi_7151_ = _e829;
if (_e941 < _e829) {
jc = _e858;
jr = _e848;
phi_7163_ = f32(_e831);
phi_7151_ = _e941;
}
let _e945 = phi_7163_;
let _e947 = phi_7151_;
phi_7159_ = _e945;
phi_7150_ = _e947;
continue;
} else {
break;
}
continuing {
let _e949 = phi_7159_;
let _e951 = phi_7150_;
let _e1584 = local_10;
phi_7075_ = _e1584;
phi_7032_ = _e949;
phi_7003_ = _e951;
phi_7002_ = (_e831 + 1i);
}
}
let _e954 = local_7;
if (_e954 > 9000f) {
let _e957 = local_8;
return _e957;
}
let _e1599 = local_11;
phi_7073_ = _e1599;
let _e1602 = local_12;
phi_7027_ = _e1602;
}
let _e959 = phi_7073_;
let _e961 = phi_7027_;
let _e962 = ro[0u];
let _e964 = ro[1u];
let _e967 = ro[2u];
let _e970 = rd[0u];
let _e972 = rd[1u];
let _e975 = rd[2u];
phi_7005_ = vec3<f32>(_e962, (_e964 * 1.1111112f), _e967);
phi_7004_ = vec3<f32>(_e970, (_e972 * 1.1111112f), _e975);
if _e604 {
let _e977 = ro;
let _e978 = jc;
let _e980 = jr;
phi_7005_ = ((_e977 - _e978) / _e980);
phi_7004_ = (_e649 / _e980);
}
let _e984 = phi_7005_;
let _e986 = phi_7004_;
let _e987 = dot(_e986, _e986);
let _e988 = dot(_e984, _e986);
let _e993 = ((_e988 * _e988) - (_e987 * (dot(_e984, _e984) - 1f)));
if (_e993 <= 0f) {
return _e959;
}
let _e995 = -(_e988);
let _e996 = sqrt(_e993);
let _e998 = ((_e995 - _e996) / _e987);
let _e999 = ro;
let _e1001 = (_e999 + (_e649 * _e998));
P = _e1001;
n_1 = normalize((_e1001 * vec3<f32>(1f, 1.2345679f, 1f)));
let _e1004 = mix(0.87f, 0.02f, _e603);
if _e604 {
let _e1005 = jc;
let _e1006 = P;
let _e1007 = (_e1006 - _e1005);
P = _e1007;
let _e1008 = jr;
n_1 = normalize((_e1007 / (_e1008 * _e1008)));
let _e1013 = P[1u];
let _e1015 = jc[1u];
if ((_e1013 + _e1015) < -0.8f) {
return _e959;
}
let _e1019 = jr[1u];
let _e1022 = P;
let _e1023 = (_e1022 * vec3<f32>(1f, (0.9f / _e1019), 1f));
P = _e1023;
let _e1025 = jr[0u];
let _e1028 = (_e1023.xz / vec2(_e1025));
P[0u] = _e1028.x;
P[2u] = _e1028.y;
}
phi_7126_ = 1f;
phi_7097_ = 1f;
phi_7036_ = 0f;
phi_7008_ = _e998;
if _e619 {
let _e1034 = P[1u];
let _e1036 = ((_e1034 * 1.1111112f) - _e1004);
if (_e1036 > 0f) {
let _e1040 = ((_e995 + _e996) / _e987);
let _e1041 = ro;
P = (_e1041 + (_e649 * _e1040));
let _e1044 = P[1u];
if ((_e1044 * 1.1111112f) > _e1004) {
return _e959;
}
let _e1047 = P;
n_1 = -(normalize((_e1047 * vec3<f32>(1f, 1.2345679f, 1f))));
let _e1051 = P[1u];
phi_7129_ = (_e1004 - (_e1051 * 1.1111112f));
phi_7011_ = _e1040;
phi_7006_ = 1f;
} else {
phi_7129_ = 1f;
phi_7011_ = _e998;
phi_7006_ = 0f;
}
let _e1055 = phi_7129_;
let _e1057 = phi_7011_;
let _e1059 = phi_7006_;
let _e1060 = (_e1059 < 0.5f);
phi_5438_ = _e1060;
if _e1060 {
let _e1061 = P[1u];
phi_5438_ = (_e1061 < -0.8f);
}
let _e1064 = phi_5438_;
if _e1064 {
return _e959;
}
phi_7126_ = _e1055;
phi_7097_ = abs(_e1036);
phi_7036_ = _e1059;
phi_7008_ = _e1057;
}
let _e1066 = phi_7126_;
let _e1068 = phi_7097_;
let _e1070 = phi_7036_;
let _e1072 = phi_7008_;
let _e1074 = P[0u];
let _e1076 = P[2u];
let _e1078 = atan2(_e1074, -(_e1076));
let _e1080 = P[1u];
let _e1083 = asin(clamp((_e1080 * 1.1111112f), -1f, 1f));
let _e1084 = n_1;
let _e1087 = max(dot(_e1084, -(_e649)), 0f);
let _e1091 = given.uRes[1u];
rpPx = (((1.04f * _e1072) / (_e631 * _e1091)) / max(_e1087, 0.25f));
s_3 = vec2<f32>(((_e1078 * 1.3f) + _e583), ((_e1083 - 0.47f) * 1.3f));
if _e604 {
let _e1102 = jr[0u];
let _e1103 = rpPx;
rpPx = (_e1103 / _e1102);
let _e1107 = s_3[0u];
s_3[0u] = (_e1107 + (_e961 * 1.7f));
}
let _e1109 = (_e1070 > 0.5f);
phi_7049_ = 1f;
phi_7046_ = 1f;
if _e1109 {
let _e1110 = (_e1083 + 0.9f);
let _e1113 = ((_e1078 + (0.35f * _e583)) * 0.95492965f);
let _e1116 = (fract(_e1113) - 0.5f);
let _e1120 = cos(_e1083);
if (_e1110 > 0f) {
phi_7038_ = vec2<f32>(((((_e1116 * 0.9948377f) * (0.35f + (0.65f * _e1120))) + (floor(_e1113) * 0.62f)) + _e583), (0.36f + (_e1083 * 0.92f)));
} else {
let _e1134 = P[0u];
let _e1137 = P[2u];
phi_7038_ = vec2<f32>(((_e1134 * 0.8f) + _e577), ((_e1137 * 0.8f) + 0.04f));
}
let _e1142 = phi_7038_;
s_3 = _e1142;
let _e1143 = rpPx;
rpPx = (_e1143 * 0.9f);
phi_7049_ = ((0.5235988f - abs((_e1116 * 1.0471976f))) * max(_e1120, 0.1f));
phi_7046_ = _e1110;
}
let _e1146 = phi_7049_;
let _e1148 = phi_7046_;
let _e1149 = rpBoat_f();
boat_1 = _e1149;
if _e604 {
let _e1152 = boat_1[0u];
boat_1[0u] = (_e1152 + (_e961 * 1.7f));
let _e1154 = boat_1[0u];
param_115 = _e1154;
let _e1155 = rpRiver_f((&param_115));
boat_1[1u] = _e1155.x;
}
let _e1158 = s_3;
param_116 = _e1158;
let _e1159 = boat_1;
param_117 = _e1159;
rpPaint_f((&param_116), (&param_117));
if _e1109 {
let _e1161 = max((_e1004 - _e1083), 0f);
if (_e1148 > 0f) {
phi_7051_ = min(min((_e1146 - 0.028f), (_e1148 - 0.07f)), (_e1161 - 0.09f));
} else {
phi_7051_ = (0.05f - _e1148);
}
let _e1170 = phi_7051_;
let _e1172 = rpN[0u];
let _e1175 = rpD;
let _e1176 = rpPx;
let _e1178 = rpPx;
rpD = mix((0.75f + (0.35f * _e1172)), _e1175, smoothstep(-(_e1176), _e1178, _e1170));
param_118 = (_e1170 - 0.014f);
param_119 = 0.0022f;
let _e1182 = rpLine_f((&param_118), (&param_119));
let _e1184 = rpD;
rpD = (_e1184 + (0.8f * _e1182));
let _e1186 = rpPx;
let _e1188 = rpPx;
let _e1191 = rpPx;
let _e1193 = rpPx;
let _e1199 = rpD;
rpD = (_e1199 * (smoothstep((0.012f - _e1186), (0.012f + _e1188), _e1161) * smoothstep((0.004f - _e1191), (0.004f + _e1193), abs((_e1148 - 0.012f)))));
let _e1201 = rpD;
let _e1203 = given.uCue;
let _e1209 = rpPx;
let _e1211 = rpPx;
rpD = mix(_e1201, 1.4f, ((((clamp((_e1203 * 1.2f), 0f, 1f) * 0.8f) * step(0f, _e1148)) * smoothstep(-(_e1209), _e1211, _e1170)) * step(0.5f, fract((floor(((_e1078 + (0.35f * _e583)) * 0.95492965f)) * 0.5f)))));
if _e687 {
param_120 = 0i;
let _e1223 = rpInk_f((&param_120));
let _e1224 = rpK;
let _e1225 = rpPx;
let _e1227 = rpPx;
rpK = mix(_e1223, _e1224, vec3(smoothstep(-(_e1225), _e1227, _e1170)));
}
s_3[1u] = -0.3f;
}
if (_e706 && (_e1070 < 0.5f)) {
let _e1234 = rpD;
let _e1236 = s_3[1u];
param_121 = (_e1236 + 0.52f);
param_122 = 0.004f;
let _e1238 = rpLine_f((&param_121), (&param_122));
let _e1240 = s_3[1u];
param_123 = (_e1240 + 0.55f);
param_124 = 0.0015f;
let _e1242 = rpLine_f((&param_123), (&param_124));
let _e1245 = s_3[1u];
param_125 = (-0.95f - _e1245);
let _e1247 = rpWash_f((&param_125));
let _e1250 = s_3[1u];
param_126 = (-0.5f - _e1250);
let _e1252 = rpWash_f((&param_126));
rpD = mix(_e1234, (((0.7f * _e1238) + (0.6f * _e1242)) + (0.8f * _e1247)), (_e705 * _e1252));
}
let _e1255 = rpPx;
let _e1257 = rpPx;
let _e1260 = s_3[1u];
let _e1263 = rpD;
rpD = (_e1263 * (1f - smoothstep((0.455f - _e1255), (0.455f + _e1257), _e1260)));
let _e1265 = s_3[1u];
param_127 = (_e1265 - 0.46f);
param_128 = 0.004f;
let _e1267 = rpLine_f((&param_127), (&param_128));
let _e1269 = s_3[1u];
param_129 = (_e1269 - 0.476f);
param_130 = 0.0015f;
let _e1271 = rpLine_f((&param_129), (&param_130));
let _e1274 = rpD;
rpD = (_e1274 + ((0.9f * _e1267) + (0.5f * _e1271)));
let _e1276 = rpPx;
let _e1278 = rpPx;
let _e1280 = s_3[1u];
let _e1282 = rpPx;
let _e1284 = rpPx;
let _e1286 = s_3[1u];
let _e1291 = rpN[0u];
let _e1294 = s_3[1u];
let _e1296 = abs((_e1294 - 0.49f));
let _e1303 = rpD;
rpD = (_e1303 + ((smoothstep((0.49f - _e1276), (0.49f + _e1278), _e1280) * (1f - smoothstep((0.71f - _e1282), (0.71f + _e1284), _e1286))) * ((0.75f + (0.4f * _e1291)) + (0.3f * exp((_e1296 * -60f))))));
let _e1305 = rpPx;
let _e1307 = rpPx;
let _e1310 = given.uOwn[1i];
let _e1314 = s_3[1u];
let _e1317 = s_3[0u];
let _e1322 = s_3[0u];
phi_5831_ = _e706;
if _e706 {
phi_5831_ = (_e1310 <= 0f);
}
let _e1330 = phi_5831_;
phi_7056_ = smoothstep(-(_e1305), _e1307, (((((1.3f * max(_e1310, 0f)) - 0.62f) - _e1314) + (0.03f * sin((_e1317 * 4f)))) + (0.02f * sin((_e1322 * 11f)))));
if _e1330 {
phi_7056_ = 0f;
}
let _e1332 = phi_7056_;
param_131 = _e1332;
let _e1333 = rpFired_f((&param_131));
let _e1335 = (_e1078 + (_e583 * 0.7692308f));
let _e1340 = ((_e1335 - (floor((_e1335 / 0.5235988f)) * 0.5235988f)) - 0.2617994f);
let _e1343 = given.uOwn[4i];
if (_e1343 > 0f) {
phi_7058_ = ((-(_e1343) * _e1340) * (1f - smoothstep(0.225f, 0.2618f, abs(_e1340))));
} else {
phi_7058_ = ((_e1343 * -0.32f) * sin((_e1335 * 12f)));
}
let _e1357 = phi_7058_;
param_132 = _e1357;
let _e1358 = rot_f((&param_132));
let _e1359 = n_1;
let _e1361 = (_e1359.xz * _e1358);
n_1[0u] = _e1361.x;
n_1[2u] = _e1361.y;
let _e1366 = n_1;
let _e1367 = P[1u];
let _e1372 = rpN[1u];
let _e1378 = normalize((_e1366 + vec3<f32>(0f, ((0.012f * sin((_e1367 * 90f))) + (0.02f * (_e1372 - 0.5f))), 0f)));
n_1 = _e1378;
let _e1391 = max(dot(_e1378, _e668), 0f);
let _e1393 = n_1[1u];
let _e1400 = ((_e1333 * mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(0.75f, 0.87f, 0.93f), vec3(((0.6f * max(-(_e1343), 0f)) * smoothstep(0.4f, 1f, -(cos((_e1335 * 12f)))))))) * ((_e666 * (0.8f + (0.4f * _e1393))) + ((_e658 * 0.9f) * _e1391)));
r_3 = reflect(_e649, _e1378);
let _e1403 = r_3[0u];
phi_7060_ = _e1400;
if (_e1403 < -0.05f) {
let _e1406 = r_3[2u];
let _e1408 = r_3[1u];
let _e1410 = r_3[0u];
g_1 = (abs(((vec2<f32>(_e1406, _e1408) / vec2(-(_e1410))) - vec2<f32>(0.12f, 0.95f))) * vec2<f32>(2.9411764f, 2.5f));
let _e1418 = given.uTone;
let _e1419 = mix(0.3f, 0.06f, _e1418);
let _e1423 = g_1[0u];
let _e1425 = g_1[1u];
let _e1429 = g_1[0u];
let _e1430 = g_1[1u];
let _e1435 = given.uKeys;
let _e1439 = given.uHigh;
phi_7060_ = (_e1400 + ((vec3<f32>(0.9f, 0.96f, 1f) * (((1f - smoothstep((1f - _e1419), (1f + _e1419), max(_e1423, _e1425))) * smoothstep(0.03f, 0.08f, min(_e1429, _e1430))) * ((0.19f + (0.4f * _e1435)) + (0.1f * _e1439)))) * _e680));
}
let _e1447 = phi_7060_;
let _e1451 = n_1;
let _e1463 = ((_e1447 + ((_e658 * ((0.25f * _e573) + 0.06f)) * pow(max(dot(_e1451, normalize((_e668 - _e649))), 0f), 60f))) + ((_e959 * (1f - smoothstep(0f, 0.5f, _e1087))) * 0.5f));
phi_7113_ = _e1463;
if _e619 {
if _e1109 {
phi_7086_ = _e1463;
} else {
let _e1465 = P[1u];
phi_7086_ = (_e1463 * (1f - ((0.55f * _e603) * (1f - smoothstep(-0.6f, 0f, _e1465)))));
}
let _e1472 = phi_7086_;
let _e1473 = rpGlaze_f();
let _e1477 = rpPx;
phi_7113_ = mix(_e1472, (_e1473 * (_e666 + (_e658 * 0.55f))), vec3((_e603 * (1f - smoothstep(0.012f, (0.012f + (3f * _e1477)), _e1068)))));
}
let _e1486 = phi_7113_;
if _e1109 {
let _e1491 = P;
return mix(_e959, (_e1486 * (1f - ((0.35f * exp((_e1066 * -5f))) * smoothstep(-0.2f, 0.6f, dot(normalize((_e1491.xz + vec2<f32>(0.0001f, 0.0001f))), _e668.xz))))), vec3(smoothstep(0f, 0.014f, _e1066)));
}
if _e604 {
let _e1504 = rpPx;
let _e1506 = rpPx;
let _e1508 = s_3[1u];
let _e1510 = s_3[1u];
let _e1521 = P[1u];
let _e1524 = max(((_e1521 * 1.1111112f) + 0.9f), 0f);
let _e1532 = given.uHits;
return mix(_e959, mix(((mix(_e1486, (_e1486 * 0.35f), vec3((((1f - smoothstep(0.004f, 0.022f, abs((_e1510 - 0.775f)))) * 0.8f) * _e601))) * (1f - ((0.55f * _e601) * exp((_e1524 * -7f))))) + ((_e666 + (_e658 * _e1391)) * ((0.13f * _e1532) * _e601))), vec3<f32>(0.02f, 0.02f, 0.02f), vec3((smoothstep((0.765f - _e1504), (0.765f + _e1506), _e1508) * (1f - _e601)))), vec3(smoothstep(0f, (6f / _e1091), _e993)));
}
let _e1548 = s_3[1u];
let _e1552 = rpPx;
let _e1554 = rpPx;
let _e1556 = s_3[1u];
let _e1562 = rpPx;
return mix(_e959, mix(_e1486, (vec3<f32>(0.02f, 0.022f, 0.03f) + ((_e658 * 0.05f) * smoothstep(0.82f, 0.9f, _e1548))), vec3(smoothstep((0.765f - _e1552), (0.765f + _e1554), _e1556))), vec3((smoothstep(0f, (6f / _e1091), _e993) * smoothstep(0f, (_e1562 * 2f), _e1066))));
}
fn rpWood_f(w_1: ptr<function, vec2<f32>>, along: ptr<function, f32>) -> vec3<f32> {
var f_2: vec3<f32>;
var param_133: vec2<f32>;
var param_134: vec2<f32>;
var phi_6882_: vec3<f32>;
let _e531 = (*w_1);
let _e533 = (*along);
param_133 = ((_e531 * vec2<f32>(80f, 2.6f)) + vec2(_e533));
let _e536 = rpNoise_f((&param_133));
f_2 = _e536;
let _e538 = f_2[0u];
let _e542 = (*w_1)[0u];
let _e544 = (*along);
let _e547 = (*w_1)[1u];
param_134 = vec2<f32>(((_e542 * 23f) + _e544), (_e547 * 1.6f));
let _e550 = noise_f((&param_134));
let _e554 = mix(vec3<f32>(0.16f, 0.105f, 0.065f), vec3<f32>(0.34f, 0.235f, 0.15f), vec3(((0.1f + (0.4f * _e538)) + (0.45f * _e550))));
let _e557 = given.uOwn[7i];
phi_6882_ = _e554;
if (_e557 > 0f) {
let _e561 = given.uKind[4i];
phi_6882_ = mix(_e554, ((_e561 * _e561) * (0.45f + (1.6f * dot(_e554, vec3<f32>(0.6f, 0.6f, 0.6f))))), vec3((0.9f * _e557)));
}
let _e571 = phi_6882_;
let _e579 = given.uOwn[2i];
return mix(_e571, (_e571 + (vec3<f32>(0.44f, 0.42f, 0.38f) * (1f - (0.6f * max(_e557, 0f))))), vec3(max(_e579, 0f)));
}
fn rpShelf_f(row: ptr<function, f32>) -> f32 {
let _e527 = (*row);
let _e530 = (*row);
let _e535 = given.uOwn[6i];
return (select(0.125f, -0.445f, (_e527 < 0.5f)) + (select(0.75f, -0.75f, (_e530 < 0.5f)) * max(max(_e535, 0f), max(-(_e535), 0f))));
}
fn rpMid_f(i_1: ptr<function, i32>, k_2: ptr<function, vec4<f32>>) -> vec2<f32> {
var param_135: f32;
var phi_3246_: bool;
var phi_6881_: vec2<f32>;
let _e530 = (*k_2)[0u];
let _e532 = (*k_2)[1u];
param_135 = _e532;
let _e533 = rpShelf_f((&param_135));
let _e535 = (*k_2)[2u];
let _e538 = vec2<f32>(_e530, (_e533 + (_e535 * 0.985f)));
let _e539 = (*i_1);
let _e540 = (_e539 == 4i);
phi_3246_ = _e540;
if _e540 {
let _e543 = given.uOwn[6i];
phi_3246_ = (_e543 > 0f);
}
let _e546 = phi_3246_;
if _e546 {
let _e549 = given.uOwn[6i];
phi_6881_ = mix(_e538, vec2<f32>(0.02f, 0f), vec2(_e549));
} else {
phi_6881_ = _e538;
}
let _e553 = phi_6881_;
return _e553;
}
fn rpDish_f(i_2: ptr<function, i32>, w_2: ptr<function, vec2<f32>>, k_3: ptr<function, vec4<f32>>) -> vec3<f32> {
var q_4: vec2<f32>;
var param_136: i32;
var param_137: vec4<f32>;
var phi_6883_: f32;
var phi_6885_: f32;
let _e532 = (*w_2);
let _e533 = (*i_2);
param_136 = _e533;
let _e534 = (*k_3);
param_137 = _e534;
let _e535 = rpMid_f((&param_136), (&param_137));
let _e538 = (*k_3)[2u];
let _e540 = ((_e532 - _e535) / vec2(_e538));
q_4 = _e540;
let _e542 = (length(_e540) + 0.00001f);
let _e545 = given.uOwn[4i];
phi_6885_ = _e542;
if ((abs(_e545) > 0.001f) && (_e542 < 1.3f)) {
let _e551 = q_4[1u];
let _e553 = q_4[0u];
let _e557 = (*k_3)[3u];
let _e559 = (atan2(_e551, (_e553 + 0.000001f)) + (_e557 * 2f));
if (_e545 > 0f) {
let _e566 = cos(((_e559 - (floor((_e559 / 0.7853982f)) * 0.7853982f)) - 0.3926991f));
phi_6883_ = mix(1f, (_e566 * 1.1256878f), _e545);
} else {
phi_6883_ = (1f + ((_e545 * 0.09f) * (abs(sin((_e559 * 6f))) - 0.7f)));
}
let _e578 = phi_6883_;
phi_6885_ = (_e542 * _e578);
}
let _e581 = phi_6885_;
return vec3<f32>(_e540.x, _e540.y, _e581);
}
fn rpPut_f(i_3: ptr<function, i32>) -> vec4<f32> {
var k_4: vec4<f32>;
var phi_6880_: vec4<f32>;
let _e529 = (*i_3);
let _e531 = table_1[_e529];
k_4 = _e531;
let _e534 = given.uOwn[6i];
if (_e534 > 0f) {
let _e536 = (*i_3);
if (_e536 == 4i) {
let _e538 = k_4;
let _e540 = k_4[3u];
phi_6880_ = mix(_e538, vec4<f32>(0.02f, 0f, 0.425f, _e540), vec4(_e534));
} else {
let _e545 = k_4[0u];
let _e546 = k_4[0u];
let _e553 = k_4[1u];
let _e555 = k_4[2u];
let _e557 = k_4[3u];
phi_6880_ = vec4<f32>((_e545 + (select(-2.2f, 2.2f, ((_e546 + 0.25f) > 0f)) * _e534)), _e553, _e555, _e557);
}
let _e560 = phi_6880_;
k_4 = _e560;
}
if (_e534 < 0f) {
let _e566 = k_4[2u];
k_4[2u] = (_e566 * max((1f + (1.5f * _e534)), 0.001f));
}
let _e568 = k_4;
return _e568;
}
fn rpGlazed_f(i_4: ptr<function, i32>, w_3: ptr<function, vec2<f32>>, light: ptr<function, vec3<f32>>, sh: ptr<function, f32>) -> vec3<f32> {
var k_5: vec4<f32>;
var param_138: i32;
var at_1: vec3<f32>;
var param_139: i32;
var param_140: vec2<f32>;
var param_141: vec4<f32>;
var q_5: vec2<f32>;
var n_2: vec3<f32>;
var param_142: f32;
var param_143: f32;
var param_144: f32;
var param_145: f32;
var param_146: f32;
var g_2: vec2<f32>;
var phi_6886_: f32;
let _e544 = (*i_4);
param_138 = _e544;
let _e545 = rpPut_f((&param_138));
k_5 = _e545;
let _e546 = (*i_4);
param_139 = _e546;
let _e547 = (*w_3);
param_140 = _e547;
param_141 = _e545;
let _e548 = rpDish_f((&param_139), (&param_140), (&param_141));
at_1 = _e548;
let _e549 = _e548.xy;
q_5 = _e549;
let _e555 = at_1[2u];
let _e556 = rpPx;
let _e558 = k_5[2u];
let _e559 = (_e556 / _e558);
let _e560 = rpD;
let _e562 = k_5[3u];
let _e567 = (0.12f + (0.35f * fract(((_e562 * 7.3f) + 0.2f))));
let _e568 = (_e555 - 0.69f);
if (_e555 < 0.69f) {
phi_6886_ = (_e567 * _e555);
} else {
phi_6886_ = (_e567 * 0.5f);
}
let _e574 = phi_6886_;
let _e584 = k_5[3u];
let _e589 = (((_e549 / vec2((length(_e549) + 0.00001f))) * -(mix((_e574 + (0.62f * exp(((_e568 * -18.181818f) * (_e568 * 18.181818f))))), -0.9f, smoothstep(0.955f, 1f, _e555)))) + ((fract((vec2<f32>(3.7f, 5.9f) * _e584)) - vec2<f32>(0.5f, 0.5f)) * 0.1f));
let _e593 = normalize(vec3<f32>(_e589.x, _e589.y, 1f));
n_2 = _e593;
let _e595 = k_5[2u];
param_142 = ((_e555 - 0.965f) * _e595);
param_143 = 0.0032f;
let _e597 = rpLine_f((&param_142), (&param_143));
let _e599 = (_e555 - 0.735f);
let _e600 = k_5[2u];
param_144 = (_e599 * _e600);
param_145 = 0.0014f;
let _e602 = rpLine_f((&param_144), (&param_145));
let _e605 = rpD;
rpD = (_e605 + ((0.75f * _e597) + (0.6f * _e602)));
let _e607 = (*i_4);
if (_e607 < 4i) {
let _e609 = rpD;
let _e611 = rpN[0u];
let _e614 = abs(_e599);
let _e621 = abs((0.95f - _e555));
rpD = mix(_e609, (((0.62f + (0.25f * _e611)) + (0.25f * exp((_e614 * -70f)))) + (0.3f * exp((_e621 * -60f)))), (smoothstep((0.735f - _e559), (0.735f + _e559), _e555) * (1f - smoothstep(0.945f, 0.955f, _e555))));
}
let _e634 = (*i_4);
if (_e634 == 4i) {
let _e636 = rpD;
let _e638 = rpN[0u];
let _e642 = abs((1f - _e555));
let _e649 = given.uCue;
rpD = mix(_e636, ((1.05f + (0.5f * _e638)) + (0.3f * exp((_e642 * -14f)))), ((clamp((1.3f * _e649), 0f, 1f) * 0.92f) * (1f - smoothstep(0.93f, 0.95f, _e555))));
}
let _e660 = given.uOwn[1i];
let _e665 = q_5[1u];
let _e668 = q_5[0u];
let _e670 = k_5[3u];
let _e677 = (_e555 - 0.655f);
param_146 = smoothstep(-(_e559), _e559, ((((2.4f * max(_e660, 0f)) - 1.22f) - _e665) + (0.07f * sin(((_e668 * 3f) + (_e670 * 9f))))));
let _e679 = rpFired_f((&param_146));
let _e687 = (*light);
let _e693 = (*sh);
let _e700 = n_2[2u];
g_2 = (abs((((_e593.xy * 2f) * _e700) - vec2<f32>(-0.44f, 0.24f))) * vec2<f32>(7.692308f, 5f));
let _e706 = given.uTone;
let _e707 = mix(0.4f, 0.1f, _e706);
let _e711 = g_2[0u];
let _e713 = g_2[1u];
let _e717 = g_2[0u];
let _e718 = g_2[1u];
rpD = _e560;
let _e725 = given.uKeys;
let _e729 = given.uHigh;
let _e733 = (*light);
let _e736 = (*sh);
return (((_e679 * mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(0.78f, 0.9f, 0.955f), vec3((0.75f * exp(((_e677 * -20f) * (_e677 * 20f))))))) * ((_e687 * (0.6f + (0.8f * max(dot(_e593, vec3<f32>(-0.634f, 0.346f, 0.692f)), 0f)))) * mix(0.4f, 1f, _e693))) + (((_e733 + vec3<f32>(0.15f, 0.15f, 0.15f)) * (((1f - smoothstep((1f - _e707), (1f + _e707), max(_e711, _e713))) * (0.35f + (0.65f * smoothstep(0.06f, 0.13f, min(_e717, _e718))))) * ((0.15f + (0.4f * _e725)) + (0.1f * _e729)))) * mix(0.5f, 1f, _e736)));
}
fn rpTiled_f(w_4: ptr<function, vec2<f32>>, light_1: ptr<function, vec3<f32>>, px: ptr<function, f32>, cov: ptr<function, f32>) -> vec3<f32> {
var f_3: vec2<f32>;
var param_147: vec2<f32>;
var param_148: vec2<f32>;
var param_149: f32;
var phi_6887_: f32;
var phi_6888_: f32;
let _e534 = (*w_4);
let _e536 = ((_e534 * vec2<f32>(3.3333333f, 3.3333333f)) + vec2<f32>(0.5f, 0.35f));
let _e537 = floor(_e536);
let _e538 = (_e536 - _e537);
let _e539 = (_e538 - vec2<f32>(0.5f, 0.5f));
f_3 = _e539;
let _e543 = (_e537 - (floor((_e537 / vec2<f32>(64f, 64f))) * vec2<f32>(64f, 64f)));
param_147 = (_e543 + vec2<f32>(3f, 3f));
let _e545 = hash21_f((&param_147));
param_148 = (_e543 + vec2<f32>(31f, 31f));
let _e547 = hash21_f((&param_148));
let _e550 = given.uOwn[6i];
let _e552 = max(-(_e550), 0f);
let _e553 = (0.49f * _e552);
let _e555 = f_3[0u];
let _e558 = f_3[1u];
let _e561 = (_e553 - max(abs(_e555), abs(_e558)));
let _e564 = given.uOwn[4i];
phi_6888_ = _e561;
if (abs(_e564) > 0.001f) {
if (_e564 > 0f) {
let _e569 = f_3[0u];
let _e571 = f_3[1u];
phi_6887_ = mix(1f, ((0.68f * _e552) - (abs(_e569) + abs(_e571))), _e564);
} else {
phi_6887_ = mix(1f, ((_e552 * 0.5635f) - length(_e539)), -(_e564));
}
let _e582 = phi_6887_;
phi_6888_ = min(_e561, _e582);
}
let _e585 = phi_6888_;
let _e586 = (*px);
let _e589 = (*px);
(*cov) = smoothstep((_e586 * -3.3333333f), (_e589 * 3.3333333f), _e585);
let _e592 = max(_e585, 0f);
let _e598 = rpN[0u];
let _e600 = rpD;
rpD = (_e600 + ((0.3f * exp((_e592 * -60f))) * _e598));
let _e602 = rpD;
let _e603 = rpN[0u];
let _e607 = given.uCue;
rpD = mix(_e602, (1f + (0.5f * _e603)), ((clamp((1.3f * _e607), 0f, 1f) * 0.9f) * step(_e545, 0.14f)));
let _e614 = (*px);
let _e617 = (*px);
let _e621 = given.uOwn[1i];
let _e622 = max(_e621, 0f);
let _e625 = f_3[1u];
let _e633 = f_3[0u];
let _e656 = ((((vec2<f32>(_e545, _e547) - vec2<f32>(0.5f, 0.5f)) * 0.16f) + (_e539 * 0.12f)) + ((sign(_e539) * 0.5f) * exp((-(max((vec2(_e553) - abs(_e539)), vec2<f32>(0f, 0f))) * 45f))));
param_149 = smoothstep((_e614 * -3.3333333f), (_e617 * 3.3333333f), (((((2.4f * _e622) - 1.22f) - (2f * _e625)) + ((0.3f * (_e547 - 0.5f)) * (1f - _e622))) + (0.07f * sin(((_e633 * 6f) + (_e545 * 9f))))));
let _e661 = rpFired_f((&param_149));
let _e662 = (*light_1);
let _e676 = ((_e538 + vec2<f32>(-0.34f, -0.65999997f)) + ((vec2<f32>(_e547, _e545) - vec2<f32>(0.5f, 0.5f)) * 0.6f));
let _e678 = given.uKeys;
let _e682 = given.uHigh;
let _e685 = (*light_1);
let _e690 = given.uTone;
return ((((_e661 * _e662) * (0.62f + (0.72f * max(dot(normalize(vec3<f32>(_e656.x, _e656.y, 1f)), vec3<f32>(-0.634f, 0.346f, 0.692f)), 0f)))) * (0.93f + (0.1f * _e545))) + ((_e685 * ((0.03f + (0.1f * _e678)) + (0.04f * _e682))) * exp((-(dot(_e676, _e676)) * mix(9f, 24f, _e690)))));
}
fn rpLight_f(w_5: ptr<function, vec2<f32>>) -> vec3<f32> {
let _e528 = (*w_5)[0u];
let _e530 = (*w_5)[1u];
let _e534 = given.uTime;
let _e538 = ((_e528 + (0.42f * _e530)) - (0.03f * sin((_e534 * 0.021f))));
let _e539 = (*w_5)[1u];
let _e540 = (*w_5)[0u];
let _e542 = (_e539 - (0.2f * _e540));
let _e562 = (*w_5)[0u];
let _e571 = given.uOwn[2i];
let _e576 = (*w_5);
let _e577 = (_e576 - vec2<f32>(0.42f, -0.3f));
let _e578 = dot(_e577, _e577);
let _e590 = given.uLevel;
let _e595 = given.uMic;
return ((mix(mix(((vec3<f32>(0.8f, 0.88f, 1f) * mix(0.68f, 0.48f, smoothstep(-0.8f, 1.2f, _e562))) + ((vec3<f32>(1f, 0.91f, 0.76f) * (((smoothstep(-0.66f, -0.54f, _e538) * (1f - smoothstep(0.42f, 0.62f, _e538))) * (0.25f + (0.75f * smoothstep(0.012f, 0.05f, abs((_e538 + 0.07f)))))) * ((1f - smoothstep(0.36f, 0.46f, _e542)) * (0.3f + (0.7f * smoothstep(0.012f, 0.05f, abs((_e542 + 0.02f)))))))) * 0.38f)), vec3<f32>(0.97f, 0.98f, 0.97f), vec3((max(_e571, 0f) * 0.75f))), ((vec3<f32>(1.1f, 0.84f, 0.58f) * (0.12f + exp((_e578 * -1.7f)))) + vec3<f32>(0.03f, 0.05f, 0.11f)), vec3(max(-(_e571), 0f))) * (1f + (0.1f * _e590))) + (vec3<f32>(0.13f, 0.07f, 0.02f) * _e595));
}
fn rpRack_f(p_7: ptr<function, vec2<f32>>) -> vec3<f32> {
var z: vec2<f32>;
var w_6: vec2<f32>;
var param_150: vec2<f32>;
var k_6: vec4<f32>;
var param_151: i32;
var param_152: i32;
var param_153: vec2<f32>;
var param_154: vec4<f32>;
var param_155: i32;
var param_156: vec4<f32>;
var param_157: f32;
var param_158: vec2<f32>;
var param_159: vec2<f32>;
var param_160: vec2<f32>;
var param_161: vec3<f32>;
var param_162: f32;
var param_163: f32;
var param_164: vec2<f32>;
var param_165: vec2<f32>;
var param_166: i32;
var param_167: vec2<f32>;
var param_168: vec3<f32>;
var param_169: f32;
var param_170: i32;
var param_171: vec2<f32>;
var param_172: vec3<f32>;
var param_173: f32;
var param_174: f32;
var param_175: vec2<f32>;
var param_176: f32;
var param_177: f32;
var b_2: vec3<f32>;
var param_178: vec2<f32>;
var param_179: vec2<f32>;
var phi_6895_: i32;
var phi_6892_: f32;
var phi_6891_: f32;
var phi_6890_: i32;
var phi_6889_: i32;
var phi_6923_: f32;
var phi_6916_: f32;
var phi_6911_: f32;
var phi_6906_: f32;
var phi_6925_: f32;
var phi_6918_: f32;
var phi_6913_: f32;
var phi_6908_: f32;
var phi_6902_: i32;
var phi_6894_: i32;
var phi_6989_: i32;
var phi_6988_: f32;
var phi_6987_: i32;
var phi_6924_: f32;
var phi_6917_: f32;
var phi_6912_: f32;
var phi_6907_: f32;
var phi_6928_: f32;
var phi_6922_: f32;
var phi_6920_: i32;
var phi_6915_: f32;
var phi_6910_: f32;
var phi_6905_: f32;
var phi_6901_: i32;
var local_13: f32;
var phi_6969_: vec3<f32>;
var phi_6903_: f32;
var phi_6963_: vec3<f32>;
var phi_6957_: vec3<f32>;
var phi_6933_: vec2<f32>;
var phi_6934_: f32;
var local_14: f32;
var phi_6941_: f32;
var phi_6943_: vec3<f32>;
var phi_6944_: vec3<f32>;
var local_15: f32;
var phi_6951_: vec3<f32>;
var phi_6966_: vec3<f32>;
var phi_6965_: vec3<f32>;
var phi_6986_: vec3<f32>;
var local_16: i32;
var local_17: f32;
var local_18: f32;
var local_19: i32;
var local_20: f32;
var local_21: f32;
var local_22: f32;
var local_23: f32;
let _e563 = given.uOwn[3i];
let _e565 = max(-(_e563), 0f);
let _e566 = max(_e563, 0f);
let _e568 = (1f - (0.42f * _e565));
let _e569 = (*p_7);
let _e572 = ((_e569 * _e568) - (vec2<f32>(0.1f, 0.1f) * _e565));
z = _e572;
let _e576 = z[0u];
let _e580 = z[1u];
let _e584 = (1f / max(((1f - ((0.2f + (0.22f * _e566)) * _e576)) + (0.05f * _e580)), 0.3f));
let _e588 = ((_e572 * _e584) + vec2<f32>((-0.12f * _e566), 0f));
w_6 = _e588;
let _e589 = rpBoat_f();
let _e594 = given.uRes[1u];
let _e595 = (((_e584 * _e584) * _e568) / _e594);
rpPx = (_e595 * 0.8f);
param_150 = _e588;
let _e597 = rpLight_f((&param_150));
phi_6895_ = -1i;
phi_6892_ = 1f;
phi_6891_ = 1f;
phi_6890_ = -1i;
phi_6889_ = 0i;
phi_6923_ = 1f;
phi_6916_ = 0f;
phi_6911_ = 1f;
phi_6906_ = 0f;
loop {
let _e599 = phi_6895_;
let _e601 = phi_6892_;
let _e603 = phi_6891_;
let _e605 = phi_6890_;
let _e607 = phi_6889_;
let _e609 = phi_6923_;
let _e611 = phi_6916_;
let _e613 = phi_6911_;
let _e615 = phi_6906_;
local_14 = _e601;
let _e618 = given.uOwn[6i];
phi_6928_ = _e603;
phi_6922_ = _e609;
phi_6920_ = _e599;
phi_6915_ = _e611;
phi_6910_ = _e613;
phi_6905_ = _e615;
phi_6901_ = _e605;
local_13 = _e618;
local_15 = _e618;
if (_e607 < select(11i, 0i, (_e618 < -0.9f))) {
param_151 = _e607;
let _e622 = rpPut_f((&param_151));
k_6 = _e622;
param_152 = _e607;
param_153 = _e588;
param_154 = _e622;
let _e623 = rpDish_f((&param_152), (&param_153), (&param_154));
let _e628 = k_6[2u];
let _e630 = smoothstep(-(_e595), _e595, ((1f - _e623.z) * _e628));
phi_6989_ = _e599;
phi_6988_ = _e603;
phi_6987_ = _e605;
phi_6924_ = _e609;
phi_6917_ = _e611;
phi_6912_ = _e613;
phi_6907_ = _e615;
if (_e630 > 0f) {
if (_e605 < 0i) {
phi_6925_ = _e609;
phi_6918_ = _e611;
phi_6913_ = _e601;
phi_6908_ = _e630;
phi_6902_ = _e607;
phi_6894_ = _e599;
} else {
phi_6925_ = _e601;
phi_6918_ = (_e603 * _e630);
phi_6913_ = _e613;
phi_6908_ = _e615;
phi_6902_ = _e605;
phi_6894_ = _e607;
}
let _e635 = phi_6925_;
let _e637 = phi_6918_;
let _e639 = phi_6913_;
let _e641 = phi_6908_;
let _e643 = phi_6902_;
let _e645 = phi_6894_;
let _e647 = (_e603 * (1f - _e630));
if ((_e647 < 0.01f) || (_e645 >= 0i)) {
phi_6928_ = _e647;
phi_6922_ = _e635;
phi_6920_ = _e645;
phi_6915_ = _e637;
phi_6910_ = _e639;
phi_6905_ = _e641;
phi_6901_ = _e643;
break;
}
phi_6989_ = _e645;
phi_6988_ = _e647;
phi_6987_ = _e643;
phi_6924_ = _e635;
phi_6917_ = _e637;
phi_6912_ = _e639;
phi_6907_ = _e641;
}
let _e652 = phi_6989_;
let _e654 = phi_6988_;
let _e656 = phi_6987_;
let _e658 = phi_6924_;
let _e660 = phi_6917_;
let _e662 = phi_6912_;
let _e664 = phi_6907_;
param_155 = _e607;
param_156 = _e622;
let _e665 = rpMid_f((&param_155), (&param_156));
let _e668 = k_6[2u];
let _e670 = k_6[2u];
local_16 = _e652;
local_17 = (_e601 * (1f - (0.8f * (1f - smoothstep((_e668 - 0.03f), (_e670 + 0.03f), length(((_e588 - _e665) - vec2<f32>(0.045f, -0.026f))))))));
local_18 = _e654;
local_19 = _e656;
local_20 = _e658;
local_21 = _e660;
local_22 = _e662;
local_23 = _e664;
continue;
} else {
break;
}
continuing {
let _e879 = local_16;
phi_6895_ = _e879;
let _e882 = local_17;
phi_6892_ = _e882;
let _e885 = local_18;
phi_6891_ = _e885;
let _e888 = local_19;
phi_6890_ = _e888;
phi_6889_ = (_e607 + 1i);
let _e892 = local_20;
phi_6923_ = _e892;
let _e895 = local_21;
phi_6916_ = _e895;
let _e898 = local_22;
phi_6911_ = _e898;
let _e901 = local_23;
phi_6906_ = _e901;
}
}
let _e680 = phi_6928_;
let _e682 = phi_6922_;
let _e684 = phi_6920_;
let _e686 = phi_6915_;
let _e688 = phi_6910_;
let _e690 = phi_6905_;
let _e692 = phi_6901_;
let _e694 = w_6[1u];
let _e695 = w_6[1u];
param_157 = select(0f, 1f, (_e695 > -0.15f));
let _e698 = rpShelf_f((&param_157));
let _e699 = (_e694 - _e698);
let _e700 = -(_e595);
let _e706 = (1.27f - _e595);
let _e707 = (1.27f + _e595);
let _e709 = w_6[0u];
let _e712 = ((smoothstep(_e700, _e595, (0.012f - _e699)) * smoothstep(_e700, _e595, (_e699 + 0.03f))) * (1f - smoothstep(_e706, _e707, _e709)));
let _e714 = local_13;
let _e715 = (_e714 < 0f);
phi_6969_ = vec3<f32>(0f, 0f, 0f);
phi_6903_ = 0f;
if _e715 {
param_158 = _e588;
param_159 = _e589;
rpPaint_f((&param_158), (&param_159));
param_160 = _e588;
param_161 = _e597;
param_162 = _e595;
let _e716 = rpTiled_f((&param_160), (&param_161), (&param_162), (&param_163));
let _e717 = param_163;
phi_6969_ = _e716;
phi_6903_ = _e717;
}
let _e719 = phi_6969_;
let _e721 = phi_6903_;
phi_6957_ = vec3<f32>(0f, 0f, 0f);
if (((_e692 >= 0i) && (_e712 < 0.99f)) && (_e721 < 0.99f)) {
param_164 = _e588;
param_165 = _e589;
rpPaint_f((&param_164), (&param_165));
param_166 = _e692;
param_167 = _e588;
param_168 = _e597;
param_169 = _e688;
let _e727 = rpGlazed_f((&param_166), (&param_167), (&param_168), (&param_169));
let _e728 = (_e727 * _e690);
phi_6963_ = _e728;
if (_e686 > 0f) {
param_170 = _e684;
param_171 = _e588;
param_172 = _e597;
param_173 = _e682;
let _e730 = rpGlazed_f((&param_170), (&param_171), (&param_172), (&param_173));
phi_6963_ = (_e728 + (_e730 * _e686));
}
let _e734 = phi_6963_;
phi_6957_ = _e734;
}
let _e736 = phi_6957_;
phi_6965_ = _e736;
if (((_e680 > 0.01f) || (_e712 > 0f)) && (_e721 < 0.995f)) {
let _e742 = (_e712 > 0.5f);
let _e743 = w_6[0u];
let _e744 = (_e743 * 5.263158f);
let _e745 = floor(_e744);
param_174 = 1f;
let _e746 = rpShelf_f((&param_174));
let _e748 = w_6[1u];
let _e749 = ((_e746 - 0.03f) - _e748);
if _e742 {
phi_6933_ = _e588.yx;
} else {
phi_6933_ = _e588;
}
let _e752 = phi_6933_;
if _e742 {
phi_6934_ = 3f;
} else {
phi_6934_ = (_e745 * 9.7f);
}
let _e755 = phi_6934_;
param_175 = _e752;
param_176 = _e755;
let _e756 = rpWood_f((&param_175), (&param_176));
let _e757 = (_e756 * _e597);
if _e742 {
phi_6943_ = (_e757 * ((1f + (0.8f * smoothstep(0.004f, 0.012f, _e699))) - (0.5f * (1f - smoothstep(-0.03f, -0.018f, _e699)))));
} else {
param_177 = (_e745 + 3f);
let _e767 = hash11_f((&param_177));
let _e779 = local_14;
if (_e749 > 0f) {
phi_6941_ = (1f - (0.7f * exp((_e749 * -14f))));
} else {
phi_6941_ = 1f;
}
let _e790 = phi_6941_;
phi_6943_ = (_e757 * ((((0.8f + (0.35f * _e767)) * (0.3f + (0.7f * smoothstep(0.006f, 0.02f, (0.5f - abs((fract(_e744) - 0.5f))))))) * (0.5f + (0.6f * _e779))) * _e790));
}
let _e794 = phi_6943_;
let _e795 = w_6[0u];
phi_6944_ = _e794;
if (_e795 > 1.24f) {
let _e797 = w_6[0u];
let _e799 = w_6[0u];
let _e806 = w_6[0u];
let _e808 = max((_e806 - 1.34f), 0f);
let _e817 = w_6[0u];
phi_6944_ = mix((_e794 * (1f - (0.5f * smoothstep(1.24f, 1.27f, _e799)))), mix((_e794 * 2f), ((vec3<f32>(0.8f, 0.74f, 0.64f) * _e597) * (1f - (0.6f * exp((_e808 * -14f))))), vec3(smoothstep((1.34f - _e595), (1.34f + _e595), _e817))), vec3(smoothstep(_e706, _e707, _e797)));
}
let _e824 = phi_6944_;
phi_6951_ = _e824;
if _e715 {
let _e827 = given.uOwn[1i];
let _e834 = rpM[0u];
let _e839 = local_15;
phi_6951_ = mix(_e824, (((vec3<f32>(0.62f, 0.58f, 0.52f) - vec3((0.3f * max(_e827, 0f)))) * _e597) * (0.9f + (0.2f * _e834))), vec3(smoothstep(0.5f, 0.9f, max(-(_e839), 0f))));
}
let _e846 = phi_6951_;
let _e847 = (_e588 - _e589);
param_178 = _e847;
let _e848 = rpBoatAt_f((&param_178));
b_2 = _e848;
if _e742 {
phi_6966_ = mix(_e736, _e846, vec3(_e712));
} else {
let _e851 = rpGlaze_f();
let _e855 = b_2[0u];
let _e857 = b_2[1u];
let _e861 = b_2[2u];
param_179 = _e847;
let _e862 = rpBirds_f((&param_179));
phi_6966_ = (_e736 + (mix(_e846, ((_e851 * _e597) * 0.85f), vec3(max(max(_e855, (0.7f * _e857)), max(_e861, _e862)))) * _e680));
}
let _e870 = phi_6966_;
phi_6965_ = _e870;
}
let _e872 = phi_6965_;
if _e715 {
phi_6986_ = mix(_e872, _e719, vec3(_e721));
} else {
phi_6986_ = _e872;
}
let _e876 = phi_6986_;
return _e876;
}
fn render_f(p_8: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_180: vec2<f32>;
var param_181: vec2<f32>;
var phi_7173_: vec3<f32>;
let _e530 = given.uVar;
if (_e530 < 0.5f) {
let _e532 = (*p_8);
param_180 = _e532;
let _e533 = rpRack_f((&param_180));
phi_7173_ = _e533;
} else {
let _e534 = (*p_8);
param_181 = _e534;
let _e535 = rpJar_f((&param_181));
phi_7173_ = _e535;
}
let _e537 = phi_7173_;
return _e537;
}
fn worldStand_f(p_9: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_182: f32;
var phi_7174_: f32;
let _e530 = given.uStand[0u];
param_182 = _e530;
let _e531 = rot_f((&param_182));
let _e532 = (*p_9);
(*p_9) = (_e531 * _e532);
let _e536 = given.uBend[0u];
if (_e536 > 1.5f) {
let _e538 = (6.2831855f / _e536);
let _e539 = (*p_9);
let _e540 = length(_e539);
if (_e540 > 0.00001f) {
let _e543 = (*p_9)[1u];
let _e545 = (*p_9)[0u];
phi_7174_ = atan2(_e543, _e545);
} else {
phi_7174_ = 0f;
}
let _e548 = phi_7174_;
let _e555 = abs(((_e548 - (floor((_e548 / _e538)) * _e538)) - (3.1415927f / _e536)));
(*p_9) = (vec2<f32>(cos(_e555), sin(_e555)) * _e540);
}
let _e562 = given.uBend[1u];
let _e564 = (*p_9);
let _e565 = (*p_9);
let _e570 = (*p_9);
(*p_9) = (_e570 * max(0.2f, (1f + ((0.55f * _e562) * dot(_e564, _e565)))));
let _e574 = given.uBend[2u];
let _e577 = (*p_9)[1u];
let _e580 = given.uTime;
let _e584 = (*p_9)[1u];
let _e592 = (*p_9)[0u];
let _e597 = (*p_9)[0u];
let _e606 = (*p_9);
(*p_9) = (_e606 + (vec2<f32>((sin(((_e577 * 9f) + (_e580 * 0.53f))) + (0.6f * sin(((_e584 * 21f) - (_e580 * 0.71f))))), (sin(((_e592 * 8f) - (_e580 * 0.47f))) + (0.6f * sin(((_e597 * 19f) + (_e580 * 0.67f)))))) * (0.02f * _e574)));
let _e608 = (*p_9);
let _e611 = given.uStand[3u];
let _e615 = given.uStand;
return ((_e608 / vec2(_e611)) + _e615.yz);
}
fn main_1() {
var param_183: vec2<f32>;
var param_184: vec2<f32>;
var param_185: vec3<f32>;
var param_186: vec2<f32>;
var param_187: vec3<f32>;
var param_188: f32;
var param_189: vec3<f32>;
var param_190: vec2<f32>;
var phi_6800_: vec2<f32>;
var phi_6801_: vec3<f32>;
let _e535 = gl_FragCoord_1[0u];
let _e538 = given.uRes[1u];
let _e540 = gl_FragCoord_1[1u];
let _e542 = gl_FragCoord_1;
let _e547 = vec4<f32>(_e535, (_e538 - _e540), _e542.z, _e542.w).xy;
let _e549 = given.uRes;
let _e553 = ((_e547 - (_e549 * 0.5f)) / vec2(_e538));
let _e555 = given.uSize;
let _e558 = (_e553 / vec2((0.5f + _e555)));
let _e560 = given.uWorld;
let _e561 = (_e560 > 0.5f);
phi_6800_ = _e558;
if _e561 {
param_183 = _e558;
let _e562 = worldStand_f((&param_183));
phi_6800_ = _e562;
}
let _e564 = phi_6800_;
param_184 = _e564;
let _e565 = render_f((&param_184));
let _e566 = max(_e565, vec3<f32>(0f, 0f, 0f));
phi_6801_ = _e566;
if _e561 {
param_185 = _e566;
param_186 = _e553;
let _e567 = worldColour_f((&param_185), (&param_186));
phi_6801_ = _e567;
}
let _e569 = phi_6801_;
param_187 = _e569;
let _e571 = given.uHue;
param_188 = _e571;
let _e572 = hueShift_f((&param_187), (&param_188));
param_189 = _e572;
let _e573 = grade_f((&param_189));
let _e575 = given.uTime;
param_190 = (_e547 + vec2((fract(_e575) * 91.7f)));
let _e580 = hash21_f((&param_190));
let _e585 = clamp((_e573 + vec3(((_e580 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e585.x, _e585.y, _e585.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
