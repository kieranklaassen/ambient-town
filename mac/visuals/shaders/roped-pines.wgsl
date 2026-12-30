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
var<private> rpAmb: vec3<f32>;
var<private> rpBlue: f32;
var<private> rpEve: f32;
var<private> rpNight: f32;
var<private> rpPx: f32;
var<private> rpW: f32;
var<private> rpSnow: f32;
var<private> rpIce: f32;
var<private> rpWet: f32;
var<private> rpRoom: f32;
var<private> rpOff: f32;
var<private> rpClose: f32;
var<private> rpFog: f32;
var<private> rpHaze: vec3<f32>;
var<private> rpTop: vec3<f32>;
var<private> rpSun: vec3<f32>;
var<private> rpWhite: vec3<f32>;
var<private> rpSunAt: vec2<f32>;
var<private> rpMist: f32;
var<private> rpMv: vec2<f32>;
var<private> rpEdge: f32;
var<private> rpSc: f32;
var<private> rpUnder: f32;
var<private> rpBough: vec2<f32>;
var<private> rpRing: f32;
var<private> rpWv: vec2<f32>;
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
var phi_6525_: bool;
let _e521 = given.uCalm;
let _e522 = (_e521 <= 0f);
phi_6525_ = _e522;
if _e522 {
let _e524 = given.uPull;
phi_6525_ = (_e524 <= 0f);
}
let _e527 = phi_6525_;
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
var phi_6844_: f32;
var phi_6845_: vec3<f32>;
var phi_6846_: f32;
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
phi_6844_ = _e541;
if (_e544 > 0f) {
let _e546 = (*c_5);
(*c_5) = max((_e546 + vec3((_e544 * (1f - (2f * min(_e541, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e554 = (*c_5);
param_3 = _e554;
let _e555 = worldLight_f((&param_3));
phi_6844_ = _e555;
}
let _e557 = phi_6844_;
let _e559 = given.uToned;
if (_e559 > 0f) {
let _e561 = clamp(_e557, 0f, 1f);
if (_e561 < 0.5f) {
let _e565 = given.uTones[0i];
let _e568 = given.uTones[1i];
phi_6845_ = mix(_e565, _e568, vec3(smoothstep(0f, 0.5f, _e561)));
} else {
let _e574 = given.uTones[1i];
let _e577 = given.uTones[2i];
phi_6845_ = mix(_e574, _e577, vec3(smoothstep(0.5f, 1f, _e561)));
}
let _e582 = phi_6845_;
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
phi_6846_ = mix(1f, (1f - _e607), -(_e609));
} else {
phi_6846_ = mix(1f, _e607, _e609);
}
let _e616 = phi_6846_;
let _e617 = (*c_5);
let _e619 = given.uMist;
(*c_5) = mix(_e617, _e619.xyz, vec3(clamp((_e602 * mix(1f, (1.4f * _e616), abs(_e609))), 0f, 1f)));
}
let _e628 = (*c_5);
let _e630 = given.uEdge;
let _e631 = (*p_1);
return (_e628 * (1f - (_e630 * smoothstep(0.3f, 1.05f, length((_e631 * vec2<f32>(0.8f, 1.1f)))))));
}
fn rot_f(a: ptr<function, f32>) -> mat2x2<f32> {
let _e517 = (*a);
let _e518 = cos(_e517);
let _e519 = (*a);
let _e520 = sin(_e519);
return mat2x2<f32>(vec2<f32>(_e518, -(_e520)), vec2<f32>(_e520, _e518));
}
fn rpFall_f(col: ptr<function, vec3<f32>>, p_2: ptr<function, vec2<f32>>) -> vec3<f32> {
var q_1: vec2<f32>;
var id: vec2<f32>;
var param_5: vec2<f32>;
var param_6: f32;
var phi_6750_: i32;
var phi_6751_: f32;
var phi_6753_: vec3<f32>;
let _e524 = given.uOwn[5i];
let _e526 = clamp(-(_e524), 0f, 1f);
let _e527 = clamp(_e524, 0f, 1f);
let _e530 = given.uOwn[1i];
let _e532 = clamp((-1.5f * _e530), 0f, 1f);
let _e534 = given.uTexture;
let _e540 = given.uLevel;
let _e543 = rpIce;
phi_6750_ = 0i;
loop {
let _e547 = phi_6750_;
if (_e547 < 3i) {
let _e549 = f32(_e547);
let _e550 = (_e547 == 0i);
if _e550 {
phi_6751_ = 6f;
} else {
phi_6751_ = select(21f, 12f, (_e547 == 1i));
}
let _e554 = phi_6751_;
let _e557 = (_e554 * (1f - (0.35f * _e527)));
let _e559 = (*p_2)[0u];
let _e563 = (*p_2)[1u];
let _e567 = given.uTime;
let _e569 = (*p_2)[1u];
let _e579 = (*p_2)[1u];
q_1 = (vec2<f32>((((_e559 + ((0.12f + (1.5f * _e526)) * _e563)) + (0.02f * sin((((_e567 * 0.3f) + (_e569 * 4f)) + (_e549 * 2f))))) + (_e549 * 3.3f)), _e579) * _e557);
let _e583 = q_1[1u];
let _e589 = given.uTravel;
let _e594 = ((0.05f * (_e567 + _e589)) * (10f - _e549));
q_1[1u] = ((_e583 * (1f - (0.6f * _e526))) + (_e594 - (floor((_e594 / 64f)) * 64f)));
let _e600 = q_1;
let _e601 = floor(_e600);
id = _e601;
let _e605 = id[1u];
id[1u] = (_e605 - (floor((_e605 / 64f)) * 64f));
let _e610 = id;
param_5 = (_e610 + vec2((_e549 * 17f)));
let _e614 = hash21_f((&param_5));
let _e616 = fract((_e614 * 57.7f));
let _e622 = (((_e600 - _e601) - vec2<f32>(0.5f, 0.5f)) - ((vec2<f32>(_e616, fract((_e614 * 311f))) - vec2<f32>(0.5f, 0.5f)) * 0.6f));
param_6 = ((_e614 * 9f) + (_e567 * 0.6f));
let _e626 = rot_f((&param_6));
let _e629 = (1f - _e526);
let _e640 = ((0.03f + (0.026f * _e616)) * ((1f + (0.9f * _e527)) + ((0.4f * _e532) * _e629)));
let _e641 = rpPx;
let _e649 = max(((_e641 * _e557) * 0.9f), ((select(0.35f, 0.8f, _e550) * _e640) * (1f - (0.6f * _e532))));
let _e655 = (_e614 * 1.02f);
let _e661 = given.uKind[2i];
let _e669 = given.uKind[1i];
let _e673 = given.uOwn[6i];
let _e679 = rpAmb;
let _e681 = rpNight;
let _e685 = (mix(mix(vec3<f32>(0.99f, 0.99f, 0.985f), _e661, vec3((0.12f * _e534))), mix(mix(vec3<f32>(0.62f, 0.17f, 0.08f), vec3<f32>(0.75f, 0.42f, 0.12f), vec3(_e616)), mix(vec3<f32>(0.96f, 0.74f, 0.78f), _e669, vec3<f32>(0.75f, 0.75f, 0.75f)), vec3(max(_e673, 0f))), vec3(_e532)) * mix(vec3<f32>(1f, 1f, 1f), (_e679 * 1.25f), vec3(max(_e681, _e532))));
let _e686 = rpNight;
phi_6753_ = _e685;
if (_e686 > 0f) {
let _e688 = (*col);
let _e690 = rpNight;
phi_6753_ = mix(_e685, max(_e685, _e688), vec3(_e690));
}
let _e694 = phi_6753_;
let _e695 = (*col);
(*col) = mix(_e695, _e694, vec3((((1f - smoothstep((_e640 - _e649), (_e640 + _e649), length(mix(_e622, ((_e626 * _e622) * vec2<f32>(0.6f, 1.6f)), vec2((_e532 * _e629)))))) * smoothstep(_e655, (_e655 + 0.12f), ((((0.1f + (0.45f * _e534)) + (0.55f * _e526)) + (0.12f * _e540)) + (0.1f * _e543)))) * select(0.9f, 0.65f, _e550))));
continue;
} else {
break;
}
continuing {
phi_6750_ = (_e547 + 1i);
}
}
let _e701 = (*col);
let _e702 = rpHaze;
return mix(_e701, (_e702 * 1.04f), vec3((0.3f * _e526)));
}
fn rpPetal_f() -> vec3<f32> {
let _e518 = given.uKind[1i];
let _e520 = rpAmb;
return (mix(vec3<f32>(0.96f, 0.74f, 0.78f), _e518, vec3<f32>(0.75f, 0.75f, 0.75f)) * _e520);
}
fn rpSq_f(x: ptr<function, f32>) -> f32 {
let _e517 = (*x);
let _e518 = (*x);
return (_e517 * _e518);
}
fn noise_f(p_3: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_7: vec2<f32>;
var param_8: vec2<f32>;
var param_9: vec2<f32>;
var param_10: vec2<f32>;
let _e522 = (*p_3);
let _e523 = floor(_e522);
let _e524 = (*p_3);
let _e525 = fract(_e524);
f = ((_e525 * _e525) * (vec2<f32>(3f, 3f) - (_e525 * 2f)));
param_7 = _e523;
let _e530 = hash21_f((&param_7));
param_8 = (_e523 + vec2<f32>(1f, 0f));
let _e532 = hash21_f((&param_8));
let _e534 = f[0u];
param_9 = (_e523 + vec2<f32>(0f, 1f));
let _e537 = hash21_f((&param_9));
param_10 = (_e523 + vec2<f32>(1f, 1f));
let _e539 = hash21_f((&param_10));
let _e540 = f[0u];
let _e543 = f[1u];
return mix(mix(_e530, _e532, _e534), mix(_e537, _e539, _e540), _e543);
}
fn rpLoad_f(q_2: ptr<function, vec2<f32>>, wide: ptr<function, f32>, drop: ptr<function, f32>, s: ptr<function, f32>) -> f32 {
var param_11: f32;
var param_12: vec2<f32>;
var param_13: f32;
var param_14: vec2<f32>;
var param_15: f32;
var param_16: f32;
let _e526 = (*drop);
let _e527 = (*s);
let _e529 = (*s);
let _e531 = (*s);
let _e536 = (*q_2)[1u];
(*q_2)[1u] = (_e536 + (_e526 * ((0.3f * _e527) + ((0.7f * _e529) * _e531))));
let _e538 = (*wide);
param_11 = 0.6f;
let _e541 = rot_f((&param_11));
let _e542 = (*q_2);
let _e545 = vec2((0.4f + (4f * _e538)));
param_12 = (((_e541 * _e542) * 24f) / _e545);
let _e547 = noise_f((&param_12));
param_13 = 1.2f;
let _e549 = rot_f((&param_13));
let _e550 = (*q_2);
let _e554 = (*s);
param_14 = ((((_e549 * _e550) * 60f) / _e545) + vec2((5f * _e554)));
let _e558 = noise_f((&param_14));
let _e562 = (*q_2)[1u];
let _e563 = (*wide);
let _e566 = (*drop);
let _e568 = (*s);
param_15 = (_e562 / ((0.02f + (0.14f * _e563)) + ((0.25f * _e566) * _e568)));
let _e572 = rpSq_f((&param_15));
let _e575 = (*q_2)[1u];
let _e577 = (*drop);
let _e578 = (*s);
let _e581 = (*q_2)[1u];
let _e586 = (*q_2)[0u];
let _e587 = (*wide);
param_16 = (_e586 / _e587);
let _e589 = rpSq_f((&param_16));
return clamp(((exp((_e589 * -1.4f)) * (exp(-(_e572)) + (0.6f * (smoothstep(-0.02f, 0.02f, _e575) * (1f - smoothstep(0f, (0.03f + (_e577 * _e578)), _e581)))))) * (0.1f + (1.5f * smoothstep(0.15f, 0.85f, (0.5f * (_e547 + _e558)))))), 0f, 1f);
}
fn rpOver_f(i: ptr<function, i32>) -> vec3<f32> {
var phi_6758_: vec3<f32>;
var phi_6756_: vec3<f32>;
var phi_6755_: vec3<f32>;
var phi_6757_: vec3<f32>;
var phi_6759_: vec3<f32>;
let _e517 = (*i);
if (_e517 < 3i) {
let _e519 = (*i);
if (_e519 < 1i) {
phi_6758_ = vec3<f32>(-0.28f, -0.15f, 0.11f);
} else {
let _e521 = (*i);
phi_6758_ = select(vec3<f32>(-0.13f, 0.33f, 0.14f), vec3<f32>(0.32f, -0.07f, 0.12f), vec3((_e521 < 2i)));
}
let _e526 = phi_6758_;
phi_6759_ = _e526;
} else {
let _e527 = (*i);
if (_e527 < 6i) {
let _e529 = (*i);
if (_e529 < 4i) {
phi_6756_ = vec3<f32>(-0.8f, 0.26f, 0.2f);
} else {
let _e531 = (*i);
phi_6756_ = select(vec3<f32>(-0.64f, -0.27f, 0.27f), vec3<f32>(0.46f, 0.29f, 0.2f), vec3((_e531 < 5i)));
}
let _e536 = phi_6756_;
phi_6757_ = _e536;
} else {
let _e537 = (*i);
if (_e537 < 7i) {
phi_6755_ = vec3<f32>(0.88f, 0.02f, 0.18f);
} else {
let _e539 = (*i);
phi_6755_ = select(vec3<f32>(0.66f, -0.36f, 0.28f), vec3<f32>(0.27f, -0.4f, 0.17f), vec3((_e539 < 8i)));
}
let _e544 = phi_6755_;
phi_6757_ = _e544;
}
let _e546 = phi_6757_;
phi_6759_ = _e546;
}
let _e548 = phi_6759_;
let _e549 = rpRoom;
let _e551 = rpRoom;
return (_e548 * vec3<f32>(mix(0.45f, 1f, _e549), 1f, mix(0.6f, 1f, _e551)));
}
fn rpIn_f(d: ptr<function, f32>, px: ptr<function, f32>) -> f32 {
let _e518 = (*d);
let _e519 = (*px);
return clamp(((_e518 / _e519) + 0.5f), 0f, 1f);
}
fn rpLine_f(d_1: ptr<function, f32>, w: ptr<function, f32>, px_1: ptr<function, f32>) -> f32 {
let _e519 = (*w);
let _e520 = (*px_1);
let _e522 = max(_e519, (0.55f * _e520));
let _e523 = (*d_1);
let _e526 = (*px_1);
let _e530 = (*w);
return (clamp((((_e522 - abs(_e523)) / _e526) + 0.5f), 0f, 1f) * min(1f, (_e530 / _e522)));
}
fn rpTuft_f(q_3: ptr<function, vec2<f32>>, env: ptr<function, vec2<f32>>, px_2: ptr<function, f32>) -> vec2<f32> {
var got: vec2<f32>;
var param_17: vec2<f32>;
var d_2: vec2<f32>;
var param_18: f32;
var param_19: f32;
var param_20: f32;
var param_21: f32;
var param_22: f32;
var phi_6700_: i32;
let _e527 = (*q_3);
got = vec2<f32>(0f, 0f);
phi_6700_ = 0i;
loop {
let _e531 = phi_6700_;
if (_e531 < 4i) {
let _e539 = (floor((_e527 - vec2<f32>(0.5f, 0.5f))) + vec2<f32>(f32((_e531 & 1i)), f32((_e531 >> u32(1i)))));
param_17 = (_e539 + vec2<f32>(3.7f, 3.7f));
let _e541 = hash21_f((&param_17));
let _e543 = fract((_e541 * 91.7f));
let _e548 = ((_e539 + vec2<f32>(0.5f, 0.5f)) + ((vec2<f32>(_e541, _e543) - vec2<f32>(0.5f, 0.5f)) * 0.5f));
let _e549 = (*q_3);
let _e550 = (_e549 - _e548);
d_2 = _e550;
let _e551 = (*env);
let _e555 = (_e543 - 0.5f);
let _e557 = ((1f - length((_e548 / _e551))) + (0.3f * _e555));
let _e558 = length(_e550);
let _e560 = d_2[1u];
let _e562 = d_2[0u];
let _e566 = ((atan2(_e560, (_e562 + 0.00001f)) * 0.15915494f) + _e541);
let _e577 = (((_e566 + (0.025f * sin((6.2831855f * ((_e566 * 3f) + (_e543 * 9f)))))) + ((0.13f * _e558) * _e555)) * 19f);
let _e580 = abs((fract(_e577) - 0.5f));
param_18 = ((_e580 * 0.330694f) * _e558);
param_19 = (0.05f * (1f - (0.8f * _e558)));
let _e587 = (*px_2);
param_20 = _e587;
let _e588 = rpLine_f((&param_18), (&param_19), (&param_20));
param_21 = (((0.4f + (0.5f * fract(((_e541 * 37f) + (floor(_e577) * 0.37f))))) * clamp((0.6f + (5f * _e557)), 0f, 1f)) - _e558);
let _e601 = (*px_2);
param_22 = _e601;
let _e602 = rpIn_f((&param_21), (&param_22));
let _e605 = ((_e588 * _e602) * step(0f, _e557));
let _e607 = got[0u];
if (_e605 > _e607) {
got = vec2<f32>(_e605, _e543);
}
continue;
} else {
break;
}
continuing {
phi_6700_ = (_e531 + 1i);
}
}
let _e611 = got;
return _e611;
}
fn rpH_f(n: ptr<function, f32>) -> f32 {
let _e517 = (*n);
(*n) = fract((_e517 * 0.1031f));
let _e520 = (*n);
let _e522 = (*n);
(*n) = (_e522 * (_e520 + 33.33f));
let _e524 = (*n);
let _e525 = (*n);
let _e526 = (*n);
return fract((_e524 * (_e525 + _e526)));
}
fn rpTwig_f(g: ptr<function, vec2<f32>>, seed: ptr<function, f32>, px_3: ptr<function, f32>) -> f32 {
var q_4: vec2<f32>;
var param_23: f32;
var param_24: f32;
var param_25: f32;
var param_26: f32;
var phi_6703_: f32;
var phi_6702_: i32;
var local: f32;
var local_1: f32;
phi_6703_ = 0f;
phi_6702_ = 0i;
loop {
let _e525 = phi_6703_;
let _e527 = phi_6702_;
local = _e525;
if (_e527 < 2i) {
let _e529 = (*g);
let _e530 = (_e527 < 1i);
let _e534 = (_e529 - vec2<f32>(select(0.25f, -0.3f, _e530), select(-0.5f, -0.4f, _e530)));
q_4 = _e534;
let _e535 = length(_e534);
let _e537 = q_4[0u];
let _e539 = q_4[1u];
let _e543 = (*seed);
let _e546 = f32(_e527);
let _e551 = (atan2(_e537, (_e539 + 0.00001f)) + (0.16f * sin((((_e535 * 5f) + (_e543 * 9f)) + (_e546 * 3f)))));
let _e553 = round((_e551 * 2.4f));
let _e554 = (*seed);
param_23 = (((_e553 + (_e554 * 57f)) + (_e546 * 31f)) + 60f);
let _e560 = rpH_f((&param_23));
param_24 = ((abs((abs((_e551 - ((_e553 + (0.3f * (_e560 - 0.5f))) * 0.41666666f))) - (0.36f * max(((_e535 - 0.2f) - (0.2f * _e560)), 0f)))) - (0.22f * max((_e535 - 0.6f), 0f))) * _e535);
param_25 = (0.034f * (1f - (0.8f * _e535)));
let _e582 = (*px_3);
param_26 = _e582;
let _e583 = rpLine_f((&param_24), (&param_25), (&param_26));
local_1 = max(_e525, ((_e583 * step(_e535, (0.6f + (0.45f * _e560)))) * step(abs(_e553), 4f)));
continue;
} else {
break;
}
continuing {
let _e597 = local_1;
phi_6703_ = _e597;
phi_6702_ = (_e527 + 1i);
}
}
let _e594 = local;
return _e594;
}
fn rpN_f(x_1: ptr<function, f32>) -> f32 {
var param_27: f32;
var param_28: f32;
let _e519 = (*x_1);
let _e520 = floor(_e519);
let _e521 = (*x_1);
let _e522 = (_e521 - _e520);
param_27 = _e520;
let _e523 = rpH_f((&param_27));
param_28 = (_e520 + 1f);
let _e525 = rpH_f((&param_28));
return mix(_e523, _e525, ((_e522 * _e522) * (3f - (2f * _e522))));
}
fn rpDim_f(k: ptr<function, f32>) -> vec3<f32> {
let _e517 = rpAmb;
let _e518 = (*k);
return mix(vec3<f32>(1f, 1f, 1f), _e517, vec3(_e518));
}
fn rpStraw_f(m: ptr<function, vec4<f32>>, bd: ptr<function, f32>) -> vec3<f32> {
var param_29: f32;
var phi_6704_: vec3<f32>;
let _e519 = (*bd);
let _e521 = given.uEnergy;
let _e522 = (0.5f * _e521);
let _e527 = mix(vec3<f32>(0.56f, 0.43f, 0.26f), vec3<f32>(0.8f, 0.64f, 0.38f), vec3(clamp((_e519 * (0.4f + _e522)), 0f, 1f)));
let _e529 = (*m)[3u];
if (_e529 > 0.004f) {
let _e531 = (*m);
let _e533 = (*m)[3u];
phi_6704_ = (_e531.xyz / vec3(_e533));
} else {
phi_6704_ = _e527;
}
let _e537 = phi_6704_;
let _e539 = (*m)[3u];
let _e545 = rpWet;
param_29 = 0.8f;
let _e549 = rpDim_f((&param_29));
return ((mix(_e527, mix(_e527, _e537, vec3<f32>(0.45f, 0.45f, 0.45f)), vec3(clamp((_e539 * (0.7f + _e522)), 0f, 1f))) + vec3((0.3f * _e545))) * _e549);
}
fn rpLv_f(k_1: ptr<function, i32>) -> f32 {
var phi_6696_: f32;
var phi_6697_: f32;
var phi_6698_: f32;
var phi_6699_: f32;
let _e517 = (*k_1);
if (_e517 == 0i) {
let _e520 = given.uDrone;
phi_6699_ = _e520;
} else {
let _e521 = (*k_1);
if (_e521 == 1i) {
let _e524 = given.uPad;
phi_6698_ = _e524;
} else {
let _e525 = (*k_1);
if (_e525 == 2i) {
let _e528 = given.uTexture;
phi_6697_ = _e528;
} else {
let _e529 = (*k_1);
if (_e529 == 3i) {
let _e532 = given.uPhrase;
phi_6696_ = _e532;
} else {
let _e534 = given.uHits;
phi_6696_ = _e534;
}
let _e536 = phi_6696_;
phi_6697_ = _e536;
}
let _e538 = phi_6697_;
phi_6698_ = _e538;
}
let _e540 = phi_6698_;
phi_6699_ = _e540;
}
let _e542 = phi_6699_;
return _e542;
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_331_: bool;
var phi_338_: bool;
var phi_345_: bool;
let _e518 = (*uv)[0u];
let _e519 = (_e518 < 0f);
phi_331_ = _e519;
if !(_e519) {
let _e521 = (*uv)[0u];
phi_331_ = (_e521 > 1f);
}
let _e524 = phi_331_;
phi_338_ = _e524;
if !(_e524) {
let _e527 = (*uv)[1u];
phi_338_ = (_e527 < 0f);
}
let _e530 = phi_338_;
phi_345_ = _e530;
if !(_e530) {
let _e533 = (*uv)[1u];
phi_345_ = (_e533 > 1f);
}
let _e536 = phi_345_;
if _e536 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e537 = (*uv);
let _e538 = textureSample(uMapT, uMapS, _e537);
return _e538;
}
fn rpStem_f(s_1: ptr<function, f32>) -> vec2<f32> {
let _e517 = (*s_1);
let _e519 = (*s_1);
let _e524 = (*s_1);
let _e529 = (*s_1);
return vec2<f32>((mix(-0.24f, -0.03f, _e517) + ((0.05f * sin(((_e519 * 5.4f) + 0.5f))) * (1f - (_e524 * 0.6f)))), mix(-0.85f, -0.05f, _e529));
}
fn rpB_f(col_1: ptr<function, vec3<f32>>, p_4: ptr<function, vec2<f32>>, C: ptr<function, vec2<f32>>) -> vec3<f32> {
var v: vec2<f32>;
var param_30: vec2<f32>;
var param_31: f32;
var param_32: f32;
var d_3: vec2<f32>;
var bent: vec2<f32>;
var arm: vec3<f32>;
var o: vec3<f32>;
var param_33: i32;
var la: vec2<f32>;
var param_34: f32;
var ab: vec2<f32>;
var e: vec2<f32>;
var m_1: vec4<f32>;
var param_35: vec2<f32>;
var param_36: f32;
var param_37: i32;
var param_38: i32;
var param_39: vec4<f32>;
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
var param_50: i32;
var param_51: f32;
var param_52: f32;
var param_53: f32;
var param_54: f32;
var param_55: f32;
var param_56: f32;
var param_57: f32;
var param_58: f32;
var param_59: f32;
var param_60: f32;
var param_61: f32;
var param_62: f32;
var param_63: f32;
var param_64: f32;
var param_65: f32;
var param_66: vec2<f32>;
var param_67: vec2<f32>;
var param_68: f32;
var param_69: f32;
var param_70: f32;
var o_1: vec3<f32>;
var param_71: i32;
var param_72: f32;
var rad: vec2<f32>;
var tn: vec2<f32>;
var g_1: vec2<f32>;
var param_73: vec2<f32>;
var param_74: f32;
var param_75: f32;
var param_76: f32;
var param_77: f32;
var param_78: vec2<f32>;
var param_79: f32;
var param_80: vec2<f32>;
var param_81: f32;
var param_82: f32;
var param_83: f32;
var param_84: f32;
var tuft: vec2<f32>;
var param_85: vec2<f32>;
var param_86: vec2<f32>;
var param_87: f32;
var param_88: vec2<f32>;
var phi_6788_: f32;
var phi_6777_: i32;
var phi_6773_: i32;
var phi_6769_: i32;
var phi_6761_: f32;
var phi_6760_: i32;
var phi_6786_: f32;
var phi_4592_: bool;
var phi_6824_: f32;
var phi_6814_: i32;
var phi_6808_: i32;
var phi_6802_: i32;
var local_2: f32;
var phi_6763_: f32;
var phi_6765_: i32;
var local_3: i32;
var local_4: i32;
var phi_6778_: i32;
var phi_6779_: f32;
var phi_6780_: vec3<f32>;
var local_5: f32;
var local_6: i32;
var local_7: i32;
var local_8: i32;
var local_9: f32;
var local_10: i32;
let _e594 = given.uOwn[3i];
let _e598 = (1f + (select(0.3f, 0.13f, (_e594 < 0f)) * _e594));
let _e599 = rpClose;
let _e601 = (1f + (0.45f * _e599));
let _e602 = (*p_4);
let _e603 = (*C);
let _e606 = ((_e602 - _e603) / vec2(_e601));
v = _e606;
let _e607 = rpPx;
let _e608 = (_e607 / _e601);
let _e609 = length(_e606);
let _e611 = v[1u];
let _e613 = v[0u];
let _e619 = floor((((atan2(_e611, (_e613 + 0.000001f)) * 0.15915494f) + 0.5f) * 34f));
param_30 = vec2<f32>(_e619, 4f);
let _e621 = hash21_f((&param_30));
let _e622 = (_e619 + 0.5f);
let _e628 = ((((_e622 + (0.55f * (_e621 - 0.5f))) * 0.029411765f) - 0.5f) * 6.2831855f);
let _e630 = given.uCue;
param_31 = ((_e609 - (1.1f * (1f - _e630))) * 2.857143f);
let _e635 = rpSq_f((&param_31));
let _e640 = given.uHits;
let _e643 = given.uOwn[1i];
let _e647 = given.uOwn[6i];
let _e648 = max(_e647, 0f);
param_32 = ((_e609 - (0.8f * (1f - _e640))) * 3.3333333f);
let _e655 = rpSq_f((&param_32));
let _e659 = ((exp(-(_e635)) * _e630) + ((_e640 * (max(_e643, 0f) + _e648)) * exp(-(_e655))));
let _e662 = vec2<f32>(cos(_e628), sin(_e628));
d_3 = _e662;
bent = vec2<f32>(0f, 0f);
arm = vec3<f32>(0f, 0f, 0f);
phi_6788_ = 9f;
phi_6777_ = -1i;
phi_6773_ = -1i;
phi_6769_ = -1i;
phi_6761_ = 3f;
phi_6760_ = 0i;
loop {
let _e664 = phi_6788_;
let _e666 = phi_6777_;
let _e668 = phi_6773_;
let _e670 = phi_6769_;
let _e672 = phi_6761_;
let _e674 = phi_6760_;
local_2 = _e672;
local_3 = _e670;
local_4 = _e668;
local_10 = _e666;
if (_e674 < 9i) {
param_33 = _e674;
let _e676 = rpOver_f((&param_33));
o = _e676;
let _e677 = _e676.xy;
let _e678 = dot(_e677, _e662);
let _e681 = o[0u];
let _e683 = d_3[1u];
let _e686 = o[1u];
let _e688 = d_3[0u];
let _e693 = o[2u];
if ((fract((_e621 * 41f)) < 0.5f) || (_e672 > 2f)) {
phi_6786_ = _e678;
} else {
phi_6786_ = max(_e672, _e678);
}
let _e704 = phi_6786_;
param_34 = (0.92f - (0.6f * clamp(length(_e677), 0f, 1f)));
let _e710 = rpStem_f((&param_34));
la = _e710;
let _e711 = (_e677 * _e598);
let _e712 = (_e711 - _e710);
ab = _e712;
e = (_e606 - _e711);
let _e714 = length(_e712);
let _e718 = (dot((_e606 - _e710), _e712) / (_e714 * _e714));
let _e720 = (_e718 * (1f - _e718));
let _e721 = v[0u];
let _e723 = la[0u];
let _e726 = ab[1u];
let _e728 = v[1u];
let _e730 = la[1u];
let _e733 = ab[0u];
let _e738 = o[0u];
let _e747 = (((((_e721 - _e723) * _e726) - ((_e728 - _e730) * _e733)) / _e714) + ((_e714 * _e720) * (select(-0.24f, 0.24f, (_e738 > 0f)) + ((1.1f * (0.5f - _e718)) * (_e718 - 0.8f)))));
let _e750 = (abs((_e720 - 0.125f)) < 0.125f);
local_9 = mix(_e672, _e704, (step(0f, _e678) * step(abs(((_e681 * _e683) - (_e686 * _e688))), (0.7f * _e693))));
phi_4592_ = _e750;
if _e750 {
phi_4592_ = (abs(_e747) < _e664);
}
let _e754 = phi_4592_;
phi_6824_ = _e664;
if _e754 {
let _e760 = o[2u];
arm = vec3<f32>((_e718 * _e714), _e747, (mix(0.13f, 0.035f, sqrt(clamp(_e718, 0f, 1f))) * _e760));
bent = (_e712 / vec2(_e714));
phi_6824_ = abs(_e747);
}
let _e766 = phi_6824_;
let _e768 = e[0u];
let _e772 = e[1u];
let _e776 = o[2u];
local_5 = _e766;
phi_6814_ = _e666;
phi_6808_ = _e668;
phi_6802_ = _e670;
if (max((abs(_e768) * 0.57f), (abs(_e772) * 0.75f)) < _e776) {
phi_6814_ = _e670;
phi_6808_ = _e674;
phi_6802_ = _e668;
}
let _e779 = phi_6814_;
let _e781 = phi_6808_;
let _e783 = phi_6802_;
local_6 = _e779;
local_7 = _e781;
local_8 = _e783;
continue;
} else {
break;
}
continuing {
let _e1543 = local_5;
phi_6788_ = _e1543;
let _e1546 = local_6;
phi_6777_ = _e1546;
let _e1549 = local_7;
phi_6773_ = _e1549;
let _e1552 = local_8;
phi_6769_ = _e1552;
let _e1555 = local_9;
phi_6761_ = _e1555;
phi_6760_ = (_e674 + 1i);
}
}
let _e786 = local_2;
let _e787 = (_e786 * _e598);
let _e788 = dot(_e606, _e662);
let _e789 = v[1u];
let _e791 = d_3[0u];
let _e793 = v[0u];
let _e795 = d_3[1u];
let _e800 = clamp((_e788 / min(_e787, 1f)), 0f, 1f);
param_35 = vec2<f32>((_e622 * 0.029411765f), (0.1f + (0.8f * _e800)));
let _e805 = piece_f((&param_35));
m_1 = _e805;
let _e813 = given.uBands[i32((_e619 - (floor((_e619 / 16f)) * 16f)))];
let _e817 = m_1[3u];
let _e820 = given.uEnergy;
let _e823 = ((sin((3.1415927f * _e800)) * _e817) * (0.4f + (0.8f * _e820)));
let _e831 = given.uTime;
let _e837 = (((_e789 * _e791) - (_e793 * _e795)) + (((_e823 * 0.0035f) * sin(((_e788 * 25f) + (_e621 * 40f)))) * sin(((_e831 * 5.1f) + (_e621 * 30f)))));
let _e838 = max(_e788, 0f);
let _e841 = given.uOwn[7i];
let _e843 = max(-(_e841), 0f);
phi_6763_ = _e787;
if (_e843 > 0f) {
let _e848 = (_e619 + select(0f, 1f, (_e837 > 0f)));
param_36 = (((_e848 - (floor((_e848 / 34f)) * 34f)) * 3f) + 5f);
let _e855 = rpH_f((&param_36));
let _e857 = i32((4.99f * _e855));
let _e858 = (*col_1);
let _e867 = given.uKind[_e857];
let _e868 = mix(vec3<f32>(0.8f, 0.68f, 0.46f), _e867, vec3<f32>(0.85f, 0.85f, 0.85f));
let _e869 = (*col_1);
let _e878 = m_1[3u];
param_37 = _e857;
let _e881 = rpLv_f((&param_37));
let _e885 = rpNight;
param_38 = _e857;
let _e892 = rpLv_f((&param_38));
(*col_1) = mix(_e869, (((mix(_e868, (_e868 * _e868), vec3<f32>(0.5f, 0.5f, 0.5f)) * (0.16f + ((0.72f * dot(_e858, vec3<f32>(0.3f, 0.6f, 0.1f))) * (0.75f + (0.3f * clamp((abs(_e837) / ((0.09f * _e838) + 0.001f)), 0f, 1f)))))) * ((1f + (0.35f * _e878)) + (0.25f * _e881))) + (((vec3<f32>(1f, 0.7f, 0.32f) * _e885) * _e868) * ((0.5f * exp((_e609 * -1.2f))) + (0.25f * _e892)))), vec3((_e843 * 0.94f)));
phi_6763_ = mix(_e787, 3f, _e843);
}
let _e901 = phi_6763_;
let _e907 = (0.0011f + ((0.0044f * _e838) * (1f + ((0.35f * _e813) * _e820))));
let _e910 = (step(0.0001f, _e838) * step(_e838, _e901));
let _e911 = d_3[0u];
param_39 = _e805;
param_40 = _e813;
let _e925 = rpStraw_f((&param_39), (&param_40));
let _e927 = (_e837 * select(-1f, 1f, (_e911 >= 0f)));
let _e935 = rpNight;
let _e943 = d_3[0u];
let _e945 = rpSnow;
let _e948 = (abs(_e943) * clamp((_e945 * 1.7f), 0f, 1f));
let _e950 = (_e619 * 7f);
param_41 = (((_e838 * 30f) + _e950) + 60f);
let _e953 = rpN_f((&param_41));
let _e956 = rpIce;
let _e960 = ((_e907 * ((0.35f + (0.5f * _e953)) + (0.6f * _e956))) * _e948);
let _e961 = (*col_1);
let _e962 = rpWhite;
param_42 = ((_e927 - _e907) - (_e960 * 0.6f));
param_43 = (_e960 + 0.00001f);
param_44 = _e608;
let _e967 = rpLine_f((&param_42), (&param_43), (&param_44));
(*col_1) = mix(_e961, _e962, vec3(((_e967 * smoothstep(0f, 0.1f, _e948)) * _e910)));
let _e973 = (*col_1);
let _e974 = rpHaze;
let _e979 = rpFog;
param_45 = _e837;
param_46 = (_e907 + (0.002f * _e823));
param_47 = _e608;
let _e986 = rpLine_f((&param_45), (&param_46), (&param_47));
(*col_1) = mix(_e973, mix(mix(((_e925 * (0.9f + ((0.16f * sin((((_e838 * 260f) / (0.4f + _e838)) + ((_e837 / _e907) * 1.9f)))) * smoothstep(0.0015f, 0.003f, _e907)))) * (1f - (0.35f * clamp((0.3f - (_e927 / _e907)), 0f, 1f)))), vec3<f32>(1f, 0.7f, 0.32f), vec3(clamp(((0.85f * _e659) + ((_e935 * 0.6f) * smoothstep(0.1f, 0.7f, _e838))), 0f, 1f))), _e974, vec3(((0.2f * (1f - clamp((_e838 * 2f), 0f, 1f))) + (0.4f * _e979)))), vec3((_e986 * _e910)));
let _e990 = (*col_1);
param_48 = ((_e838 - (_e901 * 0.6f)) * 33.333336f);
let _e994 = rpSq_f((&param_48));
let _e999 = given.uKeys;
(*col_1) = mix(_e990, vec3<f32>(1f, 0.95f, 0.8f), vec3((((exp(-(_e994)) * _e910) * clamp(((_e999 * 1.5f) - (0.8f * _e621)), 0f, 1f)) * (1f - smoothstep(0f, (3f * _e907), abs(_e837))))));
let _e1012 = max(_e841, 0f);
if (_e1012 > 0f) {
let _e1018 = (_e621 * 0.8f);
let _e1019 = ((log((max(_e838, 0.02f) * 10f)) * 3.3333333f) + _e1018);
let _e1022 = (0.055f * _e838);
let _e1023 = floor(_e1019);
param_49 = (((_e1023 * 5f) + _e950) + 90f);
let _e1027 = rpH_f((&param_49));
let _e1029 = i32((4.99f * _e1027));
let _e1036 = length((vec2<f32>((_e837 + (_e838 * 0.0165f)), (((fract(_e1019) - 0.5f) * 0.3f) * _e838)) * vec2<f32>(1f, 0.85f)));
let _e1037 = m_1[3u];
param_50 = _e1029;
let _e1040 = rpLv_f((&param_50));
let _e1045 = min((((0.55f + (0.5f * _e1037)) + (0.5f * _e1040)) + (0.5f * _e630)), 1.35f);
let _e1050 = (0.1f * exp((0.3f * ((_e1023 + 0.5f) - _e1018))));
let _e1057 = given.uKind[_e1029];
let _e1059 = (*col_1);
let _e1060 = rpNight;
let _e1064 = rpNight;
param_51 = (_e1022 - _e1036);
param_52 = _e608;
let _e1077 = rpIn_f((&param_51), (&param_52));
let _e1078 = rpNight;
(*col_1) = mix(_e1059, (mix(vec3<f32>(1f, 0.8f, 0.5f), _e1057, vec3<f32>(0.7f, 0.7f, 0.7f)) * ((0.6f + (0.2f * (1f - _e1060))) + (((0.35f + (0.4f * _e1064)) * _e1045) * (1f - (0.6f * clamp((_e1036 / (_e1022 + 0.0001f)), 0f, 1f)))))), vec3((((_e1012 * step(0.12f, _e1050)) * step(_e1050, _e901)) * max(_e1077, ((((0.18f + (0.4f * _e1078)) * _e1045) * 0.5f) * clamp((1f - (_e1036 / ((_e838 * 0.082499996f) + 0.0001f))), 0f, 1f))))));
}
let _e1093 = v[1u];
let _e1096 = clamp(((_e1093 + 0.9f) * 1.1111112f), 0f, 1f);
let _e1097 = (*col_1);
let _e1098 = rpAmb;
let _e1100 = v[0u];
param_53 = (_e1100 - (0.03f * (1f - _e1096)));
param_54 = mix(0.016f, 0.0022f, sqrt(_e1096));
param_55 = _e608;
let _e1106 = rpLine_f((&param_53), (&param_54), (&param_55));
let _e1107 = v[1u];
(*col_1) = mix(_e1097, (vec3<f32>(0.36f, 0.28f, 0.19f) * _e1098), vec3((_e1106 * step(_e1107, 0f))));
let _e1112 = (*col_1);
let _e1113 = rpAmb;
param_56 = (0.012f - _e609);
param_57 = _e608;
let _e1116 = rpIn_f((&param_56), (&param_57));
(*col_1) = mix(_e1112, (vec3<f32>(0.5f, 0.38f, 0.22f) * _e1113), vec3(_e1116));
let _e1119 = rpAmb;
let _e1121 = rpHaze;
let _e1123 = rpFog;
let _e1126 = mix((vec3<f32>(0.12f, 0.1f, 0.09f) * _e1119), (_e1121 * 0.8f), vec3((0.55f * _e1123)));
let _e1128 = arm[2u];
let _e1129 = (_e1128 + 0.0001f);
let _e1131 = arm[0u];
let _e1134 = arm[1u];
param_58 = (((_e1131 * 50f) + (_e1134 / _e1129)) + 20f);
let _e1138 = rpN_f((&param_58));
let _e1139 = arm[1u];
let _e1142 = bent[0u];
let _e1146 = bent[0u];
let _e1150 = arm[0u];
let _e1154 = arm[1u];
arm[1u] = (_e1154 + ((_e1129 * 0.5f) * sin((_e1150 * 45f))));
let _e1156 = (*col_1);
let _e1163 = arm[1u];
param_59 = ((_e1129 * (0.9f + (0.2f * _e1138))) - abs(_e1163));
param_60 = _e608;
let _e1166 = rpIn_f((&param_59), (&param_60));
let _e1167 = arm[2u];
(*col_1) = mix(_e1156, (_e1126 * (0.6f + (0.8f * _e1138))), vec3((_e1166 * step(0.001f, _e1167))));
let _e1172 = (*col_1);
let _e1173 = rpWhite;
param_61 = (((-(_e1139) * select(-1f, 1f, (_e1142 > 0f))) * abs(_e1146)) - (_e1129 * (0.4f + (0.5f * _e1138))));
param_62 = _e608;
let _e1179 = rpIn_f((&param_61), (&param_62));
let _e1180 = rpIce;
let _e1184 = arm[1u];
param_63 = ((_e1129 * (1.2f + (0.5f * _e1180))) - abs(_e1184));
param_64 = _e608;
let _e1187 = rpIn_f((&param_63), (&param_64));
let _e1189 = rpSnow;
let _e1193 = arm[2u];
(*col_1) = mix(_e1172, (_e1173 * 0.93f), vec3((((_e1179 * _e1187) * clamp((_e1189 * 2f), 0f, 1f)) * step(0.001f, _e1193))));
let _e1198 = v[1u];
let _e1201 = clamp(((_e1198 + 0.85f) * 1.25f), 0f, 1f);
let _e1203 = mix(0.13f, 0.001f, pow(_e1201, 0.6f));
let _e1204 = v[0u];
param_65 = _e1201;
let _e1205 = rpStem_f((&param_65));
let _e1208 = ((_e1204 - _e1205.x) / _e1203);
param_66 = vec2<f32>((3f * (_e1208 + _e1201)), ((_e1201 * _e1201) * 30f));
let _e1216 = noise_f((&param_66));
param_67 = vec2<f32>((_e1208 * 7f), (_e1201 * 60f));
let _e1221 = noise_f((&param_67));
let _e1233 = rpWhite;
param_68 = (_e1201 * 22f);
let _e1236 = rpN_f((&param_68));
let _e1240 = rpIce;
let _e1244 = rpSnow;
let _e1250 = (*col_1);
param_69 = ((1f - abs(_e1208)) * _e1203);
param_70 = _e608;
let _e1254 = rpIn_f((&param_69), (&param_70));
let _e1255 = v[1u];
(*col_1) = mix(_e1250, mix(((_e1126 * (0.5f + (1.3f * smoothstep(0.3f, 0.65f, ((_e1216 * 0.6f) + (0.4f * _e1221)))))) * (0.75f + (0.6f * clamp(-(_e1208), 0f, 1f)))), _e1233, vec3((smoothstep(0.1f, 0.25f, (((-0.68f - _e1208) + (0.3f * (_e1236 - 0.5f))) + (0.25f * _e1240))) * clamp((_e1244 * 1.5f), 0f, 1f)))), vec3((_e1254 * step(_e1255, -0.05f))));
phi_6765_ = 0i;
loop {
let _e1261 = phi_6765_;
if (_e1261 < 3i) {
if (_e1261 < 1i) {
let _e1570 = local_10;
phi_6778_ = _e1570;
} else {
let _e1266 = local_3;
let _e1268 = local_4;
phi_6778_ = select(_e1268, _e1266, (_e1261 < 2i));
}
let _e1271 = phi_6778_;
if (_e1271 < 0i) {
continue;
}
param_71 = _e1271;
let _e1273 = rpOver_f((&param_71));
o_1 = _e1273;
let _e1274 = f32(_e1271);
param_72 = ((_e1274 * 3f) + 2f);
let _e1277 = rpH_f((&param_72));
let _e1278 = _e1273.xy;
let _e1292 = given.uLow;
let _e1295 = ((_e606 - (_e1278 * _e598)) - ((vec2<f32>(sin(((_e831 * 0.4f) + (_e1277 * 9f))), cos(((_e831 * 0.33f) + (_e1277 * 20f)))) * 0.004f) * (0.4f + _e1292)));
let _e1297 = o_1[0u];
let _e1300 = o_1[1u];
let _e1301 = o_1[1u];
let _e1306 = normalize(vec2<f32>((0.2f * _e1297), (_e1300 + select(0.15f, -0.15f, (_e1301 < 0f)))));
rad = _e1306;
let _e1308 = rad[1u];
let _e1311 = rad[0u];
let _e1312 = vec2<f32>(-(_e1308), _e1311);
tn = _e1312;
let _e1317 = o_1[2u];
let _e1319 = (vec2<f32>(dot(_e1295, _e1312), dot(_e1295, _e1306)) / vec2(_e1317));
g_1 = _e1319;
let _e1321 = max(-(_e647), 0f);
if (_e1321 > 0f) {
let _e1323 = (*col_1);
let _e1325 = o_1[2u];
param_73 = _e1319;
param_74 = _e1274;
param_75 = (_e608 / _e1325);
let _e1327 = rpTwig_f((&param_73), (&param_74), (&param_75));
(*col_1) = mix(_e1323, (_e1126 * 1.1f), vec3((_e1327 * clamp((_e1321 * 2f), 0f, 1f))));
}
let _e1333 = o_1[2u];
let _e1334 = (_e608 / _e1333);
let _e1335 = o_1[2u];
let _e1337 = (3.4f + (11f * _e1335));
if (_e1271 == 5i) {
phi_6779_ = smoothstep(0f, 0.3f, _e640);
} else {
phi_6779_ = 0f;
}
let _e1341 = phi_6779_;
let _e1343 = g_1[0u];
let _e1346 = g_1[1u];
param_76 = ((((_e1343 * 9f) + (_e1346 * 4f)) + (_e1277 * 90f)) + 40f);
let _e1352 = rpN_f((&param_76));
param_77 = 0.6f;
let _e1353 = rot_f((&param_77));
param_78 = (((_e1353 * _e1319) * 2.3f) + vec2((_e1277 * 30f)));
let _e1359 = noise_f((&param_78));
param_79 = 1.1f;
let _e1361 = rot_f((&param_79));
param_80 = (((_e1361 * _e1319) * 5.6f) + vec2((_e1277 * 70f)));
let _e1367 = noise_f((&param_80));
let _e1370 = (((0.9f * _e1359) + (0.35f * _e1367)) - 0.62f);
let _e1375 = g_1[0u];
param_81 = max((abs(_e1375) - 0.95f), 0f);
let _e1379 = rpSq_f((&param_81));
let _e1382 = g_1[1u];
param_82 = max((abs(_e1382) - 0.5f), 0f);
let _e1386 = rpSq_f((&param_82));
let _e1388 = ((((1f - length((_e1319 * vec2<f32>(0.8333333f, 1.4705882f)))) + _e1370) - (5f * _e1379)) - (8f * _e1386));
let _e1390 = rpIce;
let _e1394 = tn[1u];
let _e1395 = rad[1u];
let _e1401 = rpIce;
let _e1404 = rpSnow;
let _e1412 = ((((_e1388 - 0.1f) + ((0.3f + (0.14f * _e1390)) * clamp(dot(vec2<f32>(_e1394, _e1395), _e1319), -0.5f, 0.7f))) + (0.08f * _e1401)) - (0.3f * (1f - (clamp((_e1404 * 2f), 0f, 1f) * (1f - (0.8f * _e1341))))));
let _e1416 = rpAmb;
let _e1418 = rpPetal_f();
let _e1420 = vec3(_e648);
let _e1428 = (*col_1);
let _e1429 = rpHaze;
let _e1430 = rpFog;
param_83 = _e1412;
param_84 = (_e1334 * 2f);
let _e1435 = rpIn_f((&param_83), (&param_84));
let _e1436 = rpSnow;
(*col_1) = mix(_e1428, mix((mix((mix(vec3<f32>(1f, 0.99f, 0.97f), vec3<f32>(0.17f, 0.2f, 0.21f), vec3(smoothstep(0.02f, 0.24f, _e1412))) * _e1416), (_e1418 * 1.05f), _e1420) * mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(1.06f, 0.95f, 0.74f), vec3(clamp((_e659 + (0.4f * _e630)), 0f, 1f)))), _e1429, vec3((0.3f * _e1430))), vec3(((_e1435 * smoothstep(0f, 0.15f, max(_e1436, _e648))) * (1f - _e1321))));
let _e1447 = smoothstep(0f, 0.14f, ((_e1388 - 0.16f) - (0.36f * _e1352)));
param_85 = ((_e1319 * _e1337) + vec2(_e1370));
param_86 = ((vec2<f32>(1.2f, 0.68f) * _e1337) * 1.1f);
param_87 = (_e1334 * _e1337);
let _e1454 = rpTuft_f((&param_85), (&param_86), (&param_87));
tuft = _e1454;
let _e1459 = (*p_4);
let _e1460 = rpSunAt;
let _e1462 = (*p_4);
let _e1463 = rpSunAt;
let _e1465 = dot((_e1459 - _e1460), (_e1462 - _e1463));
let _e1473 = tuft[1u];
let _e1478 = tuft[0u];
let _e1484 = rpAmb;
let _e1487 = rpNight;
let _e1491 = tuft[0u];
let _e1493 = ((mix(vec3<f32>(0.04f, 0.056f, 0.05f), (mix(mix(vec3<f32>(0.13f, 0.18f, 0.13f), vec3<f32>(0.25f, 0.29f, 0.11f), vec3(clamp(-(_e643), 0f, 1f))), vec3<f32>(0.27f, 0.27f, 0.15f), vec3((0.5f * exp((_e1465 * -5f))))) * (0.4f + (0.85f * _e1473))), vec3((_e1478 * (1f - (0.3f * _e1447))))) * _e1484) + ((vec3<f32>(1f, 0.7f, 0.32f) * ((0.2f * _e630) + (0.12f * _e1487))) * _e1491));
phi_6780_ = _e1493;
if (_e648 > 0f) {
let _e1495 = rpPetal_f();
param_88 = ((_e1319 * 7f) + vec2((_e1277 * 40f)));
let _e1500 = noise_f((&param_88));
let _e1503 = tuft[0u];
let _e1505 = tuft[1u];
let _e1510 = o_1[2u];
phi_6780_ = mix(_e1493, ((_e1495 * ((0.6f + (0.22f * _e1500)) + ((0.4f * _e1503) * _e1505))) * (0.82f + (0.3f * clamp(((dot(_e1295, vec2<f32>(-0.6f, 0.5f)) / _e1510) + 0.4f), 0f, 1f)))), _e1420);
}
let _e1519 = phi_6780_;
let _e1520 = (*col_1);
let _e1521 = rpHaze;
let _e1522 = rpFog;
let _e1532 = tuft[0u];
(*col_1) = mix(_e1520, mix(_e1519, _e1521, vec3(((0.42f * _e1522) + (0.1f * (1f - clamp((length(_e1278) * 1.5f), 0f, 1f)))))), vec3((max(_e1447, _e1532) * (1f - smoothstep(0.4f, 1f, _e1321)))));
continue;
} else {
break;
}
continuing {
phi_6765_ = (_e1261 + 1i);
}
}
let _e1540 = (*col_1);
return _e1540;
}
fn rpGround_f(p_5: ptr<function, vec2<f32>>, shade: ptr<function, f32>) -> vec3<f32> {
var param_89: vec2<f32>;
var param_90: f32;
var param_91: vec2<f32>;
var param_92: vec2<f32>;
var param_93: vec2<f32>;
var phi_6743_: f32;
var phi_6744_: vec3<f32>;
let _e523 = rpSnow;
phi_6744_ = vec3<f32>(0.3f, 0.3f, 0.16f);
if (_e523 < 0.35f) {
let _e527 = given.uOwn[6i];
let _e528 = max(_e527, 0f);
let _e529 = vec3(_e528);
let _e531 = rpPetal_f();
let _e533 = (*p_5);
param_89 = (_e533 * vec2<f32>(9f, 40f));
let _e535 = noise_f((&param_89));
if (_e528 > 0f) {
param_90 = 0.6f;
let _e537 = rot_f((&param_90));
let _e538 = (*p_5);
param_91 = ((_e537 * _e538) * vec2<f32>(70f, 190f));
let _e541 = noise_f((&param_91));
let _e543 = (*p_5);
param_92 = ((_e543 * vec2<f32>(8f, 22f)) + vec2<f32>(4f, 4f));
let _e546 = noise_f((&param_92));
phi_6743_ = (smoothstep(0.45f, 0.8f, _e541) * smoothstep(0.2f, 0.7f, _e546));
} else {
let _e549 = (*p_5);
param_93 = (_e549 * 70f);
let _e551 = noise_f((&param_93));
phi_6743_ = _e551;
}
let _e553 = phi_6743_;
phi_6744_ = mix(mix(vec3<f32>(0.3f, 0.3f, 0.16f), vec3<f32>(0.3f, 0.38f, 0.2f), _e529), mix(vec3<f32>(0.55f, 0.27f, 0.1f), _e531, _e529), vec3((_e535 * _e553)));
}
let _e558 = phi_6744_;
let _e559 = (*shade);
let _e562 = rpSnow;
let _e566 = rpAmb;
return (mix(_e558, mix(vec3<f32>(0.76f, 0.8f, 0.86f), vec3<f32>(0.97f, 0.97f, 0.965f), vec3(_e559)), vec3(smoothstep(0f, 0.35f, _e562))) * _e566);
}
fn rpPlate_f(i_1: ptr<function, f32>, seed_1: ptr<function, f32>, h_1: ptr<function, f32>) -> vec4<f32> {
var param_94: f32;
var phi_6712_: vec4<f32>;
let _e520 = (*i_1);
let _e522 = floor((_e520 * 0.5f));
let _e523 = (*i_1);
let _e529 = (((_e523 - (floor((_e523 / 2f)) * 2f)) * 2f) - 1f);
let _e530 = (_e522 - 4f);
let _e531 = (*i_1);
let _e533 = (*seed_1);
param_94 = (((_e531 * 7.1f) + (_e533 * 31.7f)) + 3f);
let _e537 = rpH_f((&param_94));
(*h_1) = _e537;
if (_e530 < -0.5f) {
phi_6712_ = vec4<f32>((_e529 * (0.14f + (0.155f * _e522))), (0.695f - (0.137f * _e522)), (0.165f + (0.014f * _e522)), (0.33f - (0.02f * _e522)));
} else {
phi_6712_ = vec4<f32>((_e529 * (0.17f + (0.13f * _e530))), (0.365f - (0.15f * _e530)), 0.23f, 0.27f);
}
let _e556 = phi_6712_;
let _e557 = (*h_1);
let _e559 = fract((_e557 * 73.1f));
let _e560 = (*h_1);
let _e566 = given.uTime;
let _e568 = (*h_1);
let _e574 = given.uLow;
return (_e556 + vec4<f32>((0.1f * (_e560 - 0.5f)), ((0.07f * (_e559 - 0.5f)) + ((0.004f * sin(((_e566 * 0.5f) + (_e568 * 20f)))) * (0.3f + _e574))), (0.04f * (_e559 - 0.4f)), 0f));
}
fn rpLay_f(col_2: ptr<function, vec3<f32>>, c_6: ptr<function, vec3<f32>>, a_1: ptr<function, f32>) {
let _e519 = (*col_2);
let _e520 = (*c_6);
let _e521 = rpHaze;
let _e522 = rpMist;
let _e525 = (*a_1);
(*col_2) = mix(_e519, mix(_e520, _e521, vec3(_e522)), vec3(_e525));
return;
}
fn rpCone_f(v_1: ptr<function, vec2<f32>>, seed_2: ptr<function, f32>, px_4: ptr<function, f32>, back: ptr<function, vec4<f32>>, front: ptr<function, vec4<f32>>, glint: ptr<function, f32>, lamp: ptr<function, vec4<f32>>) {
var param_95: vec2<f32>;
var m_2: vec4<f32>;
var param_96: vec2<f32>;
var param_97: vec4<f32>;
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
var param_109: i32;
var param_110: f32;
var param_111: f32;
var param_112: f32;
var param_113: i32;
var param_114: f32;
var param_115: f32;
var param_116: vec2<f32>;
var param_117: f32;
var param_118: f32;
var param_119: f32;
var param_120: f32;
var param_121: f32;
var param_122: f32;
var phi_6706_: f32;
let _e553 = (*v_1)[1u];
let _e555 = max(-(_e553), 0.001f);
let _e557 = (*v_1)[0u];
let _e558 = (_e555 * 1.117f);
let _e560 = clamp((_e557 / _e558), -0.9999f, 0.9999f);
let _e561 = acos(_e560);
let _e563 = (*v_1)[0u];
let _e567 = (*v_1)[1u];
let _e569 = (step(abs(_e563), (1.13934f * _e555)) * step(_e567, -0.004f));
let _e570 = (_e561 * 5.092958f);
let _e571 = floor(_e570);
let _e572 = (*seed_2);
param_95 = vec2<f32>(_e571, _e572);
let _e574 = hash21_f((&param_95));
let _e576 = fract((_e574 * 57.3f));
let _e577 = (_e571 + 0.5f);
let _e580 = (_e577 + (0.5f * (_e574 - 0.5f)));
let _e583 = cos((_e580 * 0.19634955f));
let _e584 = (_e583 * 1.117f);
let _e585 = abs(_e583);
if ((_e576 < 0.56f) || (_e585 > 0.88f)) {
phi_6706_ = 0.26f;
} else {
phi_6706_ = select(0.57f, 0.43f, ((_e576 < 0.8f) || (_e585 > 0.66f)));
}
let _e594 = phi_6706_;
let _e599 = (1.02f - ((_e594 + (0.01f * _e585)) - (0.02f * _e574)));
let _e600 = (_e555 / _e599);
param_96 = vec2<f32>((_e577 * 0.0625f), (0.12f + (0.8f * clamp(_e600, 0f, 1f))));
let _e606 = piece_f((&param_96));
m_2 = _e606;
let _e611 = given.uBands[i32(clamp(_e571, 0f, 15f))];
let _e616 = m_2[3u];
let _e619 = given.uEnergy;
let _e622 = ((sin((3.1415927f * min(_e600, 1f))) * _e616) * (0.4f + (0.8f * _e619)));
let _e623 = (*v_1)[0u];
let _e637 = given.uTime;
let _e643 = (((_e623 - (_e584 * _e555)) * inverseSqrt((1f + (_e584 * _e584)))) + (((_e622 * 0.005f) * sin(((_e600 * 19f) + (_e574 * 40f)))) * sin(((_e637 * 5.3f) + (_e574 * 30f)))));
let _e644 = (1f - _e600);
let _e646 = vec2<f32>(_e643, (_e644 * _e599));
param_97 = _e606;
param_98 = _e611;
let _e647 = rpStraw_f((&param_97), (&param_98));
param_99 = _e643;
param_100 = ((0.0026f * (1f + ((0.5f * _e611) * _e619))) + (0.0016f * _e622));
let _e654 = (*px_4);
param_101 = _e654;
let _e655 = rpLine_f((&param_99), (&param_100), (&param_101));
let _e659 = (*px_4);
param_102 = _e644;
param_103 = (_e659 / _e599);
let _e661 = rpIn_f((&param_102), (&param_103));
param_104 = (0.0068f - length((_e646 * vec2<f32>(1f, 0.7f))));
let _e666 = (*px_4);
param_105 = _e666;
let _e667 = rpIn_f((&param_104), (&param_105));
(*front) = vec4<f32>(_e647.x, _e647.y, _e647.z, (_e569 * max(((_e655 * (1f - (0.3f * _e622))) * _e661), _e667)));
let _e674 = dot(_e646, _e646);
let _e680 = given.uKeys;
(*glint) = ((_e569 * exp((_e674 * -5000f))) * clamp(((_e680 * 1.6f) - (1.2f * _e576)), 0f, 1f));
(*lamp) = vec4<f32>(0f, 0f, 0f, 0f);
let _e688 = given.uOwn[7i];
let _e690 = max(-(_e688), 0f);
if (_e690 > 0f) {
let _e692 = (*seed_2);
param_106 = ((_e571 + (_e692 * 13f)) + 2f);
let _e696 = rpH_f((&param_106));
let _e699 = i32((_e696 * 4.995f));
let _e701 = (fract(_e570) - 0.5f);
let _e706 = (*v_1)[0u];
let _e708 = (*seed_2);
param_107 = (((_e706 * 3f) + (_e708 * 5f)) + 20f);
let _e712 = rpN_f((&param_107));
let _e717 = given.uKind[_e699];
let _e719 = rpAmb;
let _e731 = rpNight;
param_108 = (_e555 - 0.75f);
let _e734 = rpSq_f((&param_108));
param_109 = _e699;
let _e740 = rpLv_f((&param_109));
let _e746 = m_2[3u];
let _e751 = given.uCue;
let _e753 = (((mix(vec3<f32>(0.72f, 0.58f, 0.38f), _e717, vec3<f32>(0.8f, 0.8f, 0.8f)) * (((_e719 * (0.62f + (0.5f * clamp(((-0.6f * _e560) + 0.55f), 0f, 1f)))) * (0.8f + (0.2f * cos((_e701 * 3.1415927f))))) + (((vec3<f32>(1f, 0.7f, 0.32f) * _e731) * (0.75f * exp((_e734 * -5f)))) * (0.7f + (0.6f * _e740))))) * (1f + (0.5f * _e746))) + (vec3<f32>(0.2f, 0.14f, 0.064f) * _e751));
param_110 = (((0.89f + (((0.02f * _e701) * _e701) * 4f)) + (0.05f * _e712)) - _e555);
let _e756 = (*px_4);
param_111 = _e756;
let _e757 = rpIn_f((&param_110), (&param_111));
let _e759 = (*v_1)[0u];
let _e766 = rpNight;
(*lamp) = vec4<f32>(_e753.x, _e753.y, _e753.z, ((((_e569 * _e690) * _e757) * (1f - smoothstep(0.985f, 1f, (abs(_e759) / (1.117f * _e555))))) * (0.96f - (0.22f * _e766))));
}
let _e774 = max(_e688, 0f);
if (_e774 > 0f) {
let _e778 = ((_e600 * 5f) + (_e576 * 0.5f));
let _e788 = min(0.024f, ((_e558 * sqrt(max((1f - (_e583 * _e583)), 0f))) * 0.08f));
let _e792 = (*seed_2);
param_112 = (((_e571 * 3f) + (floor(_e778) * 7f)) + (_e792 * 5f));
let _e795 = rpH_f((&param_112));
let _e797 = i32((4.99f * _e795));
let _e803 = length((vec2<f32>(_e643, ((((fract(_e778) - 0.5f) * _e599) * 0.2f) + 0.012f)) * vec2<f32>(1f, 0.8f)));
let _e811 = m_2[3u];
param_113 = _e797;
let _e814 = rpLv_f((&param_113));
let _e818 = given.uCue;
let _e821 = min((((0.55f + (0.5f * _e811)) + (0.5f * _e814)) + (0.5f * _e818)), 1.35f);
let _e824 = given.uKind[_e797];
let _e826 = rpNight;
let _e829 = rpAmb;
let _e832 = rpNight;
let _e844 = (mix(vec3<f32>(1f, 0.8f, 0.5f), _e824, vec3<f32>(0.7f, 0.7f, 0.7f)) * ((vec3<f32>(0.55f, 0.55f, 0.55f) + (_e829 * (0.25f * (1f - _e826)))) + vec3((((0.35f + (0.45f * _e832)) * _e821) * (1f - (0.6f * clamp((_e803 / max(_e788, 0.001f)), 0f, 1f)))))));
param_114 = (_e788 - _e803);
let _e846 = (*px_4);
param_115 = _e846;
let _e847 = rpIn_f((&param_114), (&param_115));
let _e848 = rpNight;
(*lamp) = vec4<f32>(_e844.x, _e844.y, _e844.z, (((((_e569 * _e774) * step(0.3f, _e600)) * step(_e600, 0.97f)) * smoothstep(0.006f, 0.012f, _e788)) * max(_e847, ((((0.18f + (0.4f * _e848)) * _e821) * 0.5f) * clamp((1f - (_e803 / ((_e788 * 2.2f) + 0.0001f))), 0f, 1f)))));
}
let _e866 = floor((_e561 * 4.138028f));
let _e867 = (*seed_2);
param_116 = vec2<f32>(_e866, (_e867 + 40f));
let _e870 = hash21_f((&param_116));
let _e874 = ((_e866 + 0.5f) + (0.5f * (_e870 - 0.5f)));
let _e878 = (1.117f * cos((_e874 * 0.24166098f)));
let _e879 = (*v_1)[0u];
let _e886 = rpWet;
param_117 = 0.8f;
let _e890 = rpDim_f((&param_117));
let _e891 = ((vec3<f32>(0.56f, 0.43f, 0.26f) + vec3((0.3f * _e886))) * _e890);
param_118 = ((_e879 - (_e878 * _e555)) * inverseSqrt((1f + (_e878 * _e878))));
param_119 = 0.0019f;
let _e892 = (*px_4);
param_120 = _e892;
let _e893 = rpLine_f((&param_118), (&param_119), (&param_120));
param_121 = (0.97f - (_e555 * 1.3513514f));
let _e897 = (*px_4);
param_122 = _e897;
let _e898 = rpIn_f((&param_121), (&param_122));
(*back) = vec4<f32>(_e891.x, _e891.y, _e891.z, (((_e569 * _e893) * _e898) * 0.75f));
return;
}
fn rpTree_f(col_3: ptr<function, vec3<f32>>, q_5: ptr<function, vec2<f32>>, seed_3: ptr<function, f32>, px_5: ptr<function, f32>, near: ptr<function, f32>) -> vec3<f32> {
var v_2: vec2<f32>;
var back_1: vec4<f32>;
var front_1: vec4<f32>;
var hung: vec4<f32>;
var param_123: vec2<f32>;
var param_124: f32;
var param_125: f32;
var param_126: vec4<f32>;
var param_127: vec4<f32>;
var param_128: f32;
var param_129: vec4<f32>;
var param_130: vec3<f32>;
var param_131: vec3<f32>;
var param_132: f32;
var param_133: f32;
var param_134: f32;
var param_135: f32;
var param_136: f32;
var param_137: f32;
var param_138: f32;
var param_139: f32;
var param_140: vec3<f32>;
var param_141: vec3<f32>;
var param_142: f32;
var param_143: vec3<f32>;
var param_144: vec3<f32>;
var param_145: f32;
var param_146: f32;
var param_147: f32;
var param_148: f32;
var param_149: f32;
var a_2: vec4<f32>;
var param_150: f32;
var param_151: f32;
var param_152: f32;
var ab_1: vec2<f32>;
var lp: vec2<f32>;
var g_2: vec2<f32>;
var param_153: f32;
var param_154: f32;
var param_155: f32;
var param_156: f32;
var param_157: vec3<f32>;
var param_158: vec3<f32>;
var param_159: f32;
var param_160: vec3<f32>;
var param_161: vec3<f32>;
var param_162: f32;
var a_3: vec4<f32>;
var param_163: f32;
var param_164: f32;
var param_165: f32;
var g_3: vec2<f32>;
var param_166: f32;
var param_167: f32;
var param_168: f32;
var param_169: f32;
var param_170: vec2<f32>;
var param_171: vec2<f32>;
var param_172: f32;
var param_173: f32;
var param_174: f32;
var param_175: vec2<f32>;
var param_176: f32;
var param_177: f32;
var param_178: vec3<f32>;
var param_179: vec3<f32>;
var param_180: f32;
var param_181: vec3<f32>;
var param_182: vec3<f32>;
var param_183: f32;
var param_184: vec2<f32>;
var param_185: f32;
var param_186: f32;
var param_187: f32;
var param_188: f32;
var param_189: vec3<f32>;
var param_190: vec3<f32>;
var param_191: f32;
var param_192: vec3<f32>;
var param_193: vec3<f32>;
var param_194: f32;
var param_195: vec3<f32>;
var param_196: vec3<f32>;
var param_197: f32;
var param_198: vec3<f32>;
var param_199: vec3<f32>;
var param_200: f32;
var phi_6720_: f32;
var phi_6718_: f32;
var phi_6715_: f32;
var phi_6714_: f32;
var phi_6713_: i32;
var phi_2434_: bool;
var phi_2447_: bool;
var phi_6740_: f32;
var phi_6735_: f32;
var local_11: f32;
var local_12: f32;
var phi_6716_: i32;
var local_13: f32;
var local_14: f32;
var phi_6721_: f32;
var local_15: f32;
var local_16: f32;
var local_17: f32;
var local_18: f32;
let _e609 = (*q_5);
let _e610 = (_e609 - vec2<f32>(0.02f, 1.02f));
v_2 = _e610;
let _e611 = (*q_5);
let _e612 = (_e611 - vec2<f32>(0f, 0.2f));
let _e613 = dot(_e612, _e612);
let _e616 = exp((_e613 * -3f));
let _e618 = (*q_5)[1u];
param_123 = _e610;
let _e619 = (*seed_3);
param_124 = _e619;
let _e620 = (*px_5);
param_125 = _e620;
rpCone_f((&param_123), (&param_124), (&param_125), (&param_126), (&param_127), (&param_128), (&param_129));
let _e621 = param_126;
back_1 = _e621;
let _e622 = param_127;
front_1 = _e622;
let _e623 = param_128;
let _e624 = param_129;
hung = _e624;
let _e626 = v_2[0u];
let _e629 = v_2[1u];
let _e638 = v_2[1u];
let _e640 = (((1f - smoothstep(0.92f, 1f, (abs(_e626) / (max(-(_e629), 0.001f) * 1.117f)))) * smoothstep(0.1f, 0.3f, _e618)) * step(_e638, 0f));
let _e641 = rpNight;
let _e644 = (_e641 * (0.3f + (0.7f * _e616)));
let _e645 = (*col_3);
let _e646 = rpHaze;
let _e648 = rpWet;
let _e652 = rpNight;
(*col_3) = mix(_e645, (_e646 * 1.08f), vec3((((0.12f + (0.22f * _e648)) * _e640) * (1f - _e652))));
let _e659 = given.uCue;
let _e662 = given.uHits;
let _e665 = given.uOwn[1i];
let _e669 = given.uOwn[6i];
let _e670 = max(_e669, 0f);
let _e672 = (_e662 * (max(_e665, 0f) + _e670));
let _e675 = rpNight;
let _e680 = rpMist;
let _e684 = (*col_3);
(*col_3) = (_e684 + (((vec3<f32>(1f, 0.7f, 0.32f) * _e640) * (((0.17f * _e659) + (0.2f * _e672)) + ((_e675 * 0.5f) * _e616))) * (1f - (0.6f * _e680))));
let _e693 = (*col_3);
param_130 = _e693;
param_131 = (mix(_e621.xyz, vec3<f32>(1f, 0.7f, 0.32f), vec3(clamp(((0.6f * _e659) + _e644), 0f, 1f))) * 0.95f);
let _e695 = back_1[3u];
param_132 = _e695;
rpLay_f((&param_130), (&param_131), (&param_132));
let _e696 = param_130;
(*col_3) = _e696;
let _e697 = v_2[0u];
param_133 = _e697;
param_134 = 0.0062f;
let _e698 = (*px_5);
param_135 = _e698;
let _e699 = rpLine_f((&param_133), (&param_134), (&param_135));
let _e700 = v_2[1u];
param_136 = (0.012f - _e700);
let _e702 = (*px_5);
param_137 = _e702;
let _e703 = rpIn_f((&param_136), (&param_137));
let _e707 = v_2[1u];
let _e713 = v_2[1u];
let _e717 = v_2[0u];
let _e720 = v_2[1u];
param_138 = min((((0.016f + (0.2f * max((-0.004f - _e707), 0f))) + (0.6f * max(_e713, 0f))) - abs(_e717)), (0.034f - abs(_e720)));
let _e724 = (*px_5);
param_139 = _e724;
let _e725 = rpIn_f((&param_138), (&param_139));
let _e726 = rpAmb;
let _e728 = (*col_3);
param_140 = _e728;
param_141 = (vec3<f32>(0.3f, 0.235f, 0.18f) * _e726);
param_142 = ((_e699 * _e703) * step(0f, _e618));
rpLay_f((&param_140), (&param_141), (&param_142));
let _e729 = param_140;
(*col_3) = _e729;
let _e730 = rpAmb;
let _e732 = (*col_3);
param_143 = _e732;
param_144 = (vec3<f32>(0.62f, 0.47f, 0.27f) * _e730);
param_145 = _e725;
rpLay_f((&param_143), (&param_144), (&param_145));
let _e733 = param_143;
(*col_3) = _e733;
let _e737 = max(_e618, 0f);
let _e742 = (((0.034f * (1f - _e618)) + 0.008f) + (0.02f * exp((_e737 * -18f))));
let _e744 = (*seed_3);
let _e749 = ((0.075f * sin(((_e618 * 7.6f) + _e744))) * smoothstep(0f, 0.2f, _e618));
let _e752 = (*q_5)[0u];
param_146 = (((_e618 * 90f) + (_e752 * 60f)) + 80f);
let _e756 = rpN_f((&param_146));
let _e757 = (*q_5)[0u];
param_147 = min((_e742 - abs((_e757 - _e749))), (0.7f - _e618));
let _e763 = (*px_5);
param_148 = _e763;
let _e764 = rpIn_f((&param_147), (&param_148));
let _e770 = rpAmb;
let _e771 = ((vec3<f32>(0.15f, 0.125f, 0.115f) * (0.7f + (0.6f * _e756))) * _e770);
let _e772 = rpWhite;
let _e774 = (*q_5)[0u];
param_149 = ((_e618 * 22f) + 9f);
let _e779 = rpN_f((&param_149));
let _e784 = (*q_5)[0u];
let _e789 = rpSnow;
phi_6720_ = -1f;
phi_6718_ = -1f;
phi_6715_ = 0f;
phi_6714_ = (_e764 * smoothstep(-0.02f, 0.005f, _e618));
phi_6713_ = 0i;
loop {
let _e797 = phi_6720_;
let _e799 = phi_6718_;
let _e801 = phi_6715_;
let _e803 = phi_6714_;
let _e805 = phi_6713_;
local_11 = _e803;
local_12 = _e801;
local_13 = _e799;
local_14 = _e797;
if (_e805 < 12i) {
let _e807 = f32(_e805);
param_150 = _e807;
let _e808 = (*seed_3);
param_151 = _e808;
let _e809 = rpPlate_f((&param_150), (&param_151), (&param_152));
let _e810 = param_152;
a_2 = _e809;
let _e812 = a_2[0u];
let _e816 = a_2[1u];
let _e819 = vec2<f32>(select(-0.02f, 0.02f, (_e812 > 0f)), max((_e816 - 0.1f), 0.06f));
let _e820 = a_2[0u];
let _e822 = a_2[1u];
ab_1 = (vec2<f32>((_e820 * 0.85f), (_e822 - 0.02f)) - _e819);
let _e826 = (*q_5);
lp = (_e826 - _e819);
let _e828 = (*q_5);
let _e832 = a_2[2u];
g_2 = ((_e828 - _e809.xy) / vec2(_e832));
let _e836 = lp[0u];
let _e838 = ab_1[0u];
let _e840 = clamp((_e836 / _e838), 0f, 1f);
let _e842 = (_e840 * (1f - _e840));
let _e844 = lp[1u];
let _e846 = ab_1[1u];
let _e857 = (((_e844 - (_e846 * _e840)) - (0.12f * _e842)) + (((0.1f * (_e810 - 0.5f)) * _e842) * (1f - (2f * _e840))));
let _e858 = lp[0u];
let _e859 = ab_1[0u];
let _e862 = lp[0u];
let _e863 = ab_1[0u];
let _e866 = (step(0f, (_e858 * _e859)) * step((_e862 / _e863), 1f));
let _e869 = (0.015f * (1f - (0.6f * _e840)));
param_153 = (_e869 - abs(_e857));
let _e872 = (*px_5);
param_154 = _e872;
let _e873 = rpIn_f((&param_153), (&param_154));
param_155 = (0.006f - abs(((_e857 - _e869) - 0.003f)));
let _e880 = (*px_5);
param_156 = _e880;
let _e881 = rpIn_f((&param_155), (&param_156));
let _e885 = g_2[0u];
let _e886 = g_2[0u];
let _e888 = (1f - (_e885 * _e886));
let _e889 = (_e888 > -0.25f);
local_17 = max(_e801, (_e881 * _e866));
local_18 = max(_e803, (_e873 * _e866));
phi_2434_ = _e889;
if _e889 {
let _e891 = g_2[1u];
let _e893 = a_2[3u];
phi_2434_ = (_e891 < (0.08f + ((_e893 * 2.3f) * max(_e888, 0f))));
}
let _e900 = phi_2434_;
phi_2447_ = _e900;
if _e900 {
let _e902 = g_2[1u];
let _e904 = a_2[3u];
phi_2447_ = (_e902 > (-0.15f - (_e904 * max(_e888, 0f))));
}
let _e910 = phi_2447_;
phi_6740_ = _e797;
phi_6735_ = _e799;
if _e910 {
phi_6740_ = _e807;
phi_6735_ = _e797;
}
let _e912 = phi_6740_;
let _e914 = phi_6735_;
local_15 = _e912;
local_16 = _e914;
continue;
} else {
break;
}
continuing {
let _e1256 = local_15;
phi_6720_ = _e1256;
let _e1259 = local_16;
phi_6718_ = _e1259;
let _e1262 = local_17;
phi_6715_ = _e1262;
let _e1265 = local_18;
phi_6714_ = _e1265;
phi_6713_ = (_e805 + 1i);
}
}
let _e916 = rpNight;
let _e923 = (*col_3);
param_157 = _e923;
param_158 = (mix(_e771, (_e772 * 0.86f), vec3((((smoothstep(0.25f, 0.75f, (((_e749 - _e774) / _e742) + (0.5f * (_e779 - 0.5f)))) * step((_e749 - _e784), (1.3f * _e742))) * clamp((_e789 * 1.5f), 0f, 1f)) * 0.85f))) + (((vec3<f32>(1f, 0.7f, 0.32f) * _e916) * 0.22f) * exp((_e737 * -3f))));
let _e925 = local_11;
param_159 = _e925;
rpLay_f((&param_157), (&param_158), (&param_159));
let _e926 = param_157;
(*col_3) = _e926;
let _e927 = rpWhite;
let _e929 = rpSnow;
let _e933 = local_12;
let _e935 = (*col_3);
param_160 = _e935;
param_161 = (_e927 * 0.9f);
param_162 = (_e933 * clamp((_e929 * 2f), 0f, 1f));
rpLay_f((&param_160), (&param_161), (&param_162));
let _e936 = param_160;
(*col_3) = _e936;
phi_6716_ = 0i;
loop {
let _e938 = phi_6716_;
if (_e938 < 2i) {
let _e942 = local_13;
let _e944 = local_14;
let _e945 = select(_e944, _e942, (_e938 < 1i));
param_163 = max(_e945, 0f);
let _e947 = (*seed_3);
param_164 = _e947;
let _e948 = rpPlate_f((&param_163), (&param_164), (&param_165));
a_3 = _e948;
let _e949 = (*q_5);
let _e953 = a_3[2u];
let _e955 = ((_e949 - _e948.xy) / vec2(_e953));
g_3 = _e955;
let _e956 = (*px_5);
let _e957 = a_3[2u];
let _e958 = (_e956 / _e957);
let _e960 = g_3[0u];
let _e961 = g_3[0u];
let _e965 = sqrt(max((1f - (_e960 * _e961)), 0f));
let _e967 = a_3[3u];
let _e968 = g_3[0u];
let _e972 = (*seed_3);
let _e974 = (((_e968 + 20f) + (_e945 * 7.3f)) + (_e972 * 3.1f));
param_166 = (_e974 * 3.1f);
let _e976 = rpN_f((&param_166));
param_167 = (_e974 * 8f);
let _e978 = rpN_f((&param_167));
param_168 = (_e974 * 17f);
let _e980 = rpN_f((&param_168));
let _e981 = (0.6f * _e976);
let _e986 = (_e965 * ((_e967 * (0.5f + _e981)) + (0.04f * _e978)));
let _e992 = (-(_e965) * ((_e967 * (0.25f + (0.6f * _e978))) + 0.03f));
param_169 = (_e974 * 46f);
let _e994 = rpN_f((&param_169));
let _e996 = ((0.12f * _e994) * _e965);
let _e997 = rpSnow;
let _e998 = rpSnow;
if (_e945 == 10f) {
let _e1002 = (*near);
phi_6721_ = ((0.75f * _e1002) * smoothstep(0f, 0.3f, _e662));
} else {
phi_6721_ = 0f;
}
let _e1007 = phi_6721_;
let _e1009 = (mix(_e997, max(_e998, 0.8f), _e670) * (1f - _e1007));
let _e1014 = rpIce;
let _e1018 = (_e986 + ((((_e1009 * _e965) * _e967) * (0.65f + _e981)) * (1.1f + (0.5f * _e1014))));
let _e1032 = (_e986 - (((clamp((_e1009 * 2f), 0f, 1f) * _e967) * _e965) * (0.05f + ((0.35f + (0.8f * _e1009)) * smoothstep(0.2f, 0.85f, ((_e978 * 0.65f) + (_e980 * 0.35f)))))));
let _e1035 = (*seed_3);
param_170 = ((_e955 * 8.5f) + vec2<f32>((_e945 * 7f), (_e1035 * 5f)));
param_171 = vec2<f32>(10000f, 10000f);
param_172 = (_e958 * 8.5f);
let _e1040 = rpTuft_f((&param_170), (&param_171), (&param_172));
let _e1043 = mix(_e1040.x, 0.35f, smoothstep(0.02f, 0.04f, _e958));
let _e1047 = g_3[1u];
let _e1049 = g_3[1u];
param_173 = min(((_e986 + (0.6f * _e996)) - _e1047), ((_e1049 - _e992) + _e996));
param_174 = _e958;
let _e1053 = rpIn_f((&param_173), (&param_174));
let _e1055 = max(-(_e669), 0f);
if (_e1055 > 0f) {
let _e1058 = rpWhite;
let _e1060 = rpSnow;
let _e1064 = g_3[0u];
let _e1073 = (*seed_3);
param_175 = _e955;
param_176 = (_e945 + _e1073);
param_177 = _e958;
let _e1075 = rpTwig_f((&param_175), (&param_176), (&param_177));
let _e1076 = g_3[1u];
let _e1078 = g_3[0u];
let _e1090 = (*col_3);
param_178 = _e1090;
param_179 = mix((_e771 * 1.1f), (_e1058 * 0.9f), vec3(((clamp((_e1060 * 1.6f), 0f, 1f) * 0.55f) * smoothstep(-0.1f, 0.1f, (sin(((_e1064 * 23f) + _e945)) - 0.2f)))));
param_180 = (((_e1075 * smoothstep(-0.34f, -0.08f, (_e1076 - ((0.3f * _e978) * step(0.2f, abs(_e1078)))))) * step(0f, _e945)) * clamp((_e1055 * 2f), 0f, 1f));
rpLay_f((&param_178), (&param_179), (&param_180));
let _e1091 = param_178;
(*col_3) = _e1091;
}
let _e1092 = g_3[1u];
let _e1097 = clamp(((_e1092 - _e992) / max((_e986 - _e992), 0.02f)), 0f, 1f);
let _e1101 = given.uOwn[7i];
let _e1107 = (step(0f, _e945) * (1f - smoothstep(0.4f, 1f, max(_e1055, max(-(_e1101), 0f)))));
let _e1117 = rpAmb;
let _e1119 = rpPetal_f();
let _e1125 = vec3(_e670);
let _e1127 = rpNight;
let _e1137 = (mix((mix(vec3<f32>(0.045f, 0.065f, 0.062f), mix(vec3<f32>(0.16f, 0.215f, 0.17f), vec3<f32>(0.2f, 0.27f, 0.13f), vec3(clamp(-(_e665), 0f, 1f))), vec3((_e1043 * (0.3f + (0.7f * _e1097))))) * _e1117), (_e1119 * ((0.34f + (0.22f * _e1097)) + (0.2f * _e1043))), _e1125) + (vec3<f32>(1f, 0.7f, 0.32f) * ((((_e1127 * 0.2f) * (1f - _e1097)) * (0.3f + _e1043)) + ((0.13f * _e659) * _e1043))));
let _e1139 = (*col_3);
param_181 = _e1139;
param_182 = _e1137;
param_183 = (_e1053 * _e1107);
rpLay_f((&param_181), (&param_182), (&param_183));
let _e1140 = param_181;
(*col_3) = _e1140;
let _e1141 = g_3[1u];
let _e1146 = clamp(((_e1141 - _e1032) / max((_e1018 - _e1032), 0.02f)), 0f, 1f);
let _e1147 = g_3[0u];
let _e1160 = rpAmb;
let _e1162 = rpPetal_f();
let _e1164 = rpPetal_f();
let _e1166 = rpWhite;
param_184 = ((_e955 * 19f) + vec2((_e945 * 5f)));
let _e1176 = noise_f((&param_184));
let _e1184 = rpNight;
let _e1196 = g_3[1u];
param_185 = ((_e1032 + 0.1f) - _e1196);
param_186 = (_e958 * 8f);
let _e1199 = rpIn_f((&param_185), (&param_186));
let _e1203 = g_3[1u];
let _e1205 = g_3[1u];
param_187 = min((_e1018 - _e1203), (_e1205 - _e1032));
param_188 = _e958;
let _e1208 = rpIn_f((&param_187), (&param_188));
let _e1212 = (*col_3);
param_189 = _e1212;
param_190 = mix((mix((mix(vec3<f32>(0.66f, 0.71f, 0.78f), vec3<f32>(1f, 0.995f, 0.975f), vec3((smoothstep(0f, 0.75f, (_e1146 + (0.25f * (_e980 - 0.5f)))) * (0.72f + (0.28f * clamp((0.5f - (0.5f * _e1147)), 0f, 1f)))))) * _e1160), mix((_e1162 * 0.8f), mix((_e1164 * 1.12f), _e1166, vec3((0.25f + (0.5f * clamp(_e665, 0f, 1f))))), vec3(smoothstep(0f, 0.8f, (_e1146 + (0.5f * (_e1176 - 0.5f)))))), _e1125) + (((vec3<f32>(1f, 0.7f, 0.32f) * _e1184) * 0.25f) * (1f - _e1146))), (_e1137 * 1.3f), vec3((((0.75f * _e1043) * (1f - smoothstep(0.2f, 0.55f, _e1146))) * _e1199)));
param_191 = ((_e1208 * smoothstep(0f, 0.02f, _e1009)) * _e1107);
rpLay_f((&param_189), (&param_190), (&param_191));
let _e1213 = param_189;
(*col_3) = _e1213;
continue;
} else {
break;
}
continuing {
phi_6716_ = (_e938 + 1i);
}
}
let _e1217 = given.uOwn[7i];
if (max(-(_e1217), 0f) > 0f) {
let _e1221 = (*col_3);
param_192 = _e1221;
param_193 = _e624.xyz;
let _e1224 = hung[3u];
param_194 = _e1224;
rpLay_f((&param_192), (&param_193), (&param_194));
let _e1225 = param_192;
(*col_3) = _e1225;
}
let _e1235 = front_1[3u];
let _e1236 = rpMist;
let _e1240 = (*col_3);
param_195 = _e1240;
param_196 = mix(_e622.xyz, vec3<f32>(1f, 0.7f, 0.32f), vec3(clamp((((0.75f * _e659) + _e644) + (0.9f * _e672)), 0f, 1f)));
param_197 = (_e1235 * (0.97f - (0.3f * _e1236)));
rpLay_f((&param_195), (&param_196), (&param_197));
let _e1241 = param_195;
(*col_3) = _e1241;
if (max(_e1217, 0f) > 0f) {
let _e1244 = (*col_3);
param_198 = _e1244;
param_199 = _e624.xyz;
let _e1247 = hung[3u];
param_200 = _e1247;
rpLay_f((&param_198), (&param_199), (&param_200));
let _e1248 = param_198;
(*col_3) = _e1248;
}
let _e1249 = (*col_3);
return mix(_e1249, vec3<f32>(1f, 0.95f, 0.8f), vec3(clamp((_e623 * 1.3f), 0f, 1f)));
}
fn rpShore_f(x_2: ptr<function, f32>) -> f32 {
let _e517 = rpW;
let _e518 = (*x_2);
(*x_2) = (_e518 / _e517);
let _e520 = (*x_2);
let _e524 = (*x_2);
let _e530 = (*x_2);
return (((-0.115f - (0.085f * smoothstep(0.08f, 0.62f, _e520))) + (0.008f * sin(((_e524 * 5f) + 1f)))) - (0.004f * sin((_e530 * 17f))));
}
fn rpGarden_f(col_4: ptr<function, vec3<f32>>, b: ptr<function, vec2<f32>>) -> vec3<f32> {
var p_6: vec2<f32>;
var param_201: f32;
var param_202: f32;
var param_203: vec2<f32>;
var param_204: f32;
var param_205: f32;
var param_206: vec2<f32>;
var param_207: f32;
var param_208: f32;
var param_209: f32;
var far: vec4<f32>;
var big: vec4<f32>;
var at: vec2<f32>;
var q_6: vec2<f32>;
var param_210: f32;
var param_211: f32;
var t: vec4<f32>;
var param_212: vec3<f32>;
var param_213: vec2<f32>;
var param_214: f32;
var param_215: f32;
var param_216: f32;
var phi_6745_: vec4<f32>;
var phi_6747_: f32;
var phi_6748_: f32;
let _e540 = rpMv;
p_6 = _e540;
let _e541 = rpEdge;
let _e542 = rpWet;
let _e544 = p_6[0u];
let _e545 = (_e544 + 9f);
param_201 = (_e545 * 2.2f);
let _e547 = rpN_f((&param_201));
param_202 = (_e545 * 9f);
let _e551 = rpN_f((&param_202));
let _e556 = given.uOwn[6i];
let _e562 = given.uOwn[1i];
let _e567 = rpAmb;
param_203 = (_e540 * vec2<f32>(40f, 30f));
let _e570 = noise_f((&param_203));
let _e574 = (*col_4);
let _e575 = rpHaze;
let _e576 = rpFog;
let _e579 = rpBlue;
let _e588 = (*b)[1u];
(*col_4) = mix(_e574, mix(((mix(vec3<f32>(0.5f, 0.53f, 0.55f), mix(vec3<f32>(0.6f, 0.28f, 0.14f), vec3<f32>(0.5f, 0.55f, 0.42f), vec3(max(_e556, 0f))), vec3(clamp(-(_e562), 0f, 1f))) * _e567) * (0.85f + (0.3f * _e570))), _e575, vec3(clamp((((0.45f + (0.4f * _e576)) - (0.15f * _e579)) + (0.2f * _e562)), 0f, 1f))), vec3(((1f - smoothstep(-0.02f, 0.012f, (_e588 - ((0.005f + (0.05f * _e547)) + (0.02f * _e551))))) * 0.85f)));
let _e596 = p_6[0u];
let _e597 = rpW;
let _e602 = rpIce;
let _e605 = p_6[0u];
param_204 = ((_e605 * 5f) + 20f);
let _e608 = rpN_f((&param_204));
let _e612 = p_6[1u];
let _e616 = p_6[0u];
let _e618 = p_6[1u];
param_205 = (((_e616 * 6f) + (_e618 * 40f)) + 70f);
let _e622 = rpN_f((&param_205));
param_206 = _e540;
param_207 = clamp(((0.35f + (14f * (_e612 - _e541))) + (0.4f * (_e622 - 0.5f))), 0f, 1f);
let _e627 = rpGround_f((&param_206), (&param_207));
let _e628 = rpHaze;
let _e629 = p_6[0u];
let _e630 = rpW;
let _e637 = (*col_4);
let _e638 = p_6[1u];
param_208 = ((((_e541 + 0.045f) + (0.03f * smoothstep(0f, 0.6f, (_e596 / _e597)))) + ((0.014f + (0.02f * _e602)) * _e608)) - _e638);
let _e640 = rpPx;
param_209 = _e640;
let _e641 = rpIn_f((&param_208), (&param_209));
(*col_4) = mix(_e637, mix(_e627, _e628, vec3((0.3f * (1f - smoothstep(0f, 0.5f, (_e629 / _e630)))))), vec3(_e641));
let _e646 = given.uOwn[3i];
let _e647 = (_e646 < 0f);
let _e650 = (1f - (select(0.22f, 0.35f, _e647) * _e646));
let _e653 = (1f + (select(0.5f, 0.4f, _e647) * _e646));
let _e654 = rpRoom;
let _e656 = (0.32f * (1f - _e654));
let _e657 = p_6[0u];
let _e658 = (_e657 - _e656);
if (_e658 < -0.865f) {
phi_6745_ = vec4<f32>(-1.1f, 0.2f, 0.5f, 5f);
} else {
phi_6745_ = select(vec4<f32>(-0.07f, 0.14f, 0.36f, 4f), vec4<f32>(-0.535f, 0.34f, 0.16f, 3f), vec4((_e658 < -0.21f)));
}
let _e664 = phi_6745_;
far = _e664;
let _e665 = rpW;
let _e667 = rpSc;
let _e669 = vec4<f32>((0.61f * _e665), (0.62f * _e667), 0f, 1f);
big = _e669;
let _e671 = big[0u];
at = vec2<f32>(_e671, -0.165f);
let _e673 = (2f * _e542);
let _e675 = at[0u];
param_210 = _e675;
let _e676 = rpShore_f((&param_210));
let _e681 = at;
let _e684 = big[1u];
q_6 = (((_e540 + vec2<f32>(0f, (_e673 * (_e676 - _e541)))) - _e681) / vec2(_e684));
let _e688 = q_6[0u];
let _e692 = q_6[1u];
let _e696 = given.uOwn[7i];
let _e704 = (((abs(_e688) / _e653) - (1.117f * (1.02f - max((_e692 / _e650), mix(0.25f, 0.08f, max(-(_e696), 0f)))))) - 0.07f);
let _e705 = step(_e704, 0f);
let _e707 = far[0u];
far[0u] = (_e707 + _e656);
let _e709 = far[0u];
let _e711 = far[2u];
at = vec2<f32>(_e709, (-0.095f + (0.07f * _e711)));
let _e715 = at[0u];
param_211 = _e715;
let _e716 = rpShore_f((&param_211));
let _e721 = at;
let _e724 = far[1u];
let _e727 = (_e705 > 0.5f);
let _e728 = far;
t = select(_e728, _e669, vec4(_e727));
if _e727 {
phi_6747_ = _e653;
} else {
phi_6747_ = min(_e653, 1f);
}
let _e733 = phi_6747_;
if _e727 {
let _e734 = rpFog;
phi_6748_ = (0.18f * _e734);
} else {
let _e737 = t[2u];
let _e739 = given.uSpace;
let _e743 = rpFog;
let _e744 = t[2u];
let _e749 = rpBlue;
let _e751 = t[2u];
phi_6748_ = clamp((((_e737 * (0.8f + (0.4f * _e739))) + (_e743 * (0.5f + (0.3f * _e744)))) - ((0.2f * _e749) * _e751)), 0f, 1f);
}
let _e756 = phi_6748_;
rpMist = _e756;
let _e757 = q_6;
let _e761 = (select((((_e540 + vec2<f32>(0f, (_e673 * (_e716 - _e541)))) - _e721) / vec2(_e724)), _e757, vec2(_e727)) / vec2<f32>(_e733, _e650));
q_6 = _e761;
let _e762 = rpPx;
let _e764 = t[1u];
let _e766 = (*col_4);
param_212 = _e766;
param_213 = _e761;
let _e768 = t[3u];
param_214 = _e768;
param_215 = (_e762 / _e764);
param_216 = _e705;
let _e769 = rpTree_f((&param_212), (&param_213), (&param_214), (&param_215), (&param_216));
let _e770 = (*col_4);
let _e773 = q_6[1u];
return mix(_e770, _e769, vec3((max(_e705, smoothstep(0f, 0.05f, _e704)) * step(-0.04f, _e773))));
}
fn rpA_f(col_5: ptr<function, vec3<f32>>, b_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var w_1: vec2<f32>;
var param_217: vec3<f32>;
var param_218: vec2<f32>;
var param_219: f32;
var param_220: f32;
var param_221: vec2<f32>;
var param_222: f32;
var param_223: f32;
var param_224: f32;
var param_225: vec2<f32>;
var param_226: f32;
var param_227: f32;
var param_228: f32;
let _e531 = rpWv;
w_1 = _e531;
let _e532 = (*col_5);
param_217 = _e532;
let _e533 = (*b_1);
param_218 = _e533;
let _e534 = rpGarden_f((&param_217), (&param_218));
(*col_5) = _e534;
let _e535 = rpBlue;
param_219 = 0.8f;
let _e538 = rpDim_f((&param_219));
let _e540 = (*col_5);
let _e542 = rpUnder;
let _e546 = rpUnder;
let _e551 = rpRing;
let _e556 = rpHaze;
let _e558 = given.uMic;
let _e560 = rpFog;
let _e563 = rpUnder;
param_220 = ((_e563 - 0.03f) * 14.285714f);
let _e566 = rpSq_f((&param_220));
let _e573 = w_1[0u];
let _e576 = w_1[1u];
param_221 = vec2<f32>((_e573 * 3f), (_e576 * 16f));
let _e579 = noise_f((&param_221));
let _e580 = rpAmb;
let _e585 = rpIce;
let _e589 = rpIce;
let _e597 = (*col_5);
let _e598 = rpUnder;
param_222 = _e598;
let _e599 = rpPx;
param_223 = _e599;
let _e600 = rpIn_f((&param_222), (&param_223));
(*col_5) = mix(_e597, mix(mix(((mix(vec3<f32>(0.03f, 0.04f, 0.045f), vec3<f32>(0.02f, 0.07f, 0.11f), vec3(_e535)) * _e538) + (((pow(_e540, vec3<f32>(1.6f, 1.6f, 1.6f)) * mix(0.58f, 0.22f, smoothstep(0f, 0.36f, _e542))) * (0.6f + (0.4f * smoothstep(0f, 0.02f, _e546)))) + vec3((0.1f * _e551)))), _e556, vec3((((0.3f * _e558) + (0.35f * _e560)) * exp(-(_e566))))), ((vec3<f32>(0.86f, 0.885f, 0.915f) * _e580) * (0.95f + (0.06f * _e579))), vec3(smoothstep(0f, 0.3f, (((_e585 * 1.25f) - 0.05f) - ((0.9f * _e579) * (1f - (0.6f * _e589))))))), vec3(_e600));
let _e603 = w_1[0u];
let _e604 = rpW;
let _e609 = rpIce;
let _e612 = w_1[0u];
param_224 = ((_e612 * 6f) + 30f);
let _e615 = rpN_f((&param_224));
let _e617 = (((-0.43f - (0.35f * smoothstep(-0.75f, 0.15f, (_e603 / _e604)))) + (0.03f * _e609)) + (0.018f * _e615));
let _e618 = (*col_5);
let _e619 = w_1[1u];
param_225 = _e531;
param_226 = smoothstep(0f, 0.09f, (_e617 - _e619));
let _e622 = rpGround_f((&param_225), (&param_226));
let _e623 = w_1[1u];
param_227 = (_e617 - _e623);
let _e625 = rpPx;
param_228 = _e625;
let _e626 = rpIn_f((&param_227), (&param_228));
(*col_5) = mix(_e618, _e622, vec3(_e626));
let _e629 = (*col_5);
return _e629;
}
fn rpBird_f(q_7: ptr<function, vec2<f32>>, px_6: ptr<function, f32>) -> f32 {
var param_229: f32;
var param_230: f32;
var param_231: f32;
var param_232: f32;
let _e523 = (*q_7)[0u];
let _e524 = abs(_e523);
let _e526 = given.uTime;
let _e530 = ((0.5f * sin((_e526 * 4.6f))) + 0.15f);
let _e537 = (*q_7)[1u];
param_229 = ((0.055f * sqrt(clamp((1f - (_e524 * 2f)), 0f, 1f))) - abs(((_e537 - (_e530 * _e524)) + (((0.6f + (0.8f * _e530)) * _e524) * _e524))));
let _e547 = (*px_6);
param_230 = _e547;
let _e548 = rpIn_f((&param_229), (&param_230));
let _e551 = (*q_7);
param_231 = (0.07f - length((_e551 * vec2<f32>(1.6f, 1f))));
let _e555 = (*px_6);
param_232 = _e555;
let _e556 = rpIn_f((&param_231), (&param_232));
return max((_e548 * step(_e524, 0.5f)), _e556);
}
fn rpSky_f(p_7: ptr<function, vec2<f32>>, low: ptr<function, f32>) -> vec3<f32> {
var param_233: vec2<f32>;
var param_234: vec2<f32>;
let _e520 = rpHaze;
let _e521 = rpTop;
let _e522 = (*low);
let _e527 = (*p_7)[0u];
let _e530 = given.uTime;
let _e534 = given.uTravel;
let _e538 = (*p_7)[1u];
let _e540 = (*p_7)[0u];
let _e543 = vec2<f32>((((_e527 * 1.4f) + (_e530 * 0.006f)) + (_e534 * 0.006f)), ((_e538 * 3.4f) + (0.4f * _e540)));
param_233 = _e543;
let _e544 = noise_f((&param_233));
param_234 = ((_e543 * 2.3f) + vec2<f32>(5f, 5f));
let _e548 = noise_f((&param_234));
let _e550 = ((0.62f * _e544) + (0.38f * _e548));
let _e551 = rpFog;
let _e554 = (_e550 - 0.5f);
let _e556 = rpBlue;
let _e562 = (*p_7);
let _e563 = rpSunAt;
let _e565 = length((_e562 - _e563));
let _e567 = given.uPad;
let _e571 = given.uCue;
let _e574 = rpSun;
let _e577 = given.uKind[1i];
let _e587 = (0.5f * _e550);
let _e591 = rpNight;
let _e597 = rpBlue;
let _e598 = rpNight;
let _e604 = rpBlue;
let _e610 = rpSun;
let _e618 = rpNight;
let _e621 = rpBlue;
let _e625 = rpFog;
return mix(mix((mix(_e520, _e521, vec3(smoothstep(0f, 1f, _e522))) * (1f + (((0.16f - (0.06f * _e551)) * _e554) * (1f - (0.5f * _e556))))), mix(_e574, _e577, vec3((0.18f * _e567))), vec3((clamp((((exp(((-(_e565) * _e565) * 7f)) * ((0.45f + (0.35f * _e567)) + (0.35f * _e571))) * 0.75f) * (0.8f + _e587)), 0f, 1f) * (1f - (0.45f * _e591))))), mix(vec3<f32>(1f, 0.975f, 0.89f), _e610, vec3<f32>(0.35f, 0.35f, 0.35f)), vec3((((1f - smoothstep(0.022f, (0.034f + (0.026f * (1f - max(_e597, _e598)))), (_e565 + ((0.03f * _e554) * (1f - _e604))))) * (((((0.2f + (_e587 * _e550)) + (0.2f * _e567)) + (0.3f * _e571)) + (0.45f * _e618)) + (0.2f * _e621))) * (1f - (0.6f * _e625)))));
}
fn rpPlan_f(p_8: ptr<function, vec2<f32>>) -> vec2<f32> {
var w_2: vec2<f32>;
var param_235: f32;
var param_236: f32;
let _e520 = rpOff;
let _e523 = rpClose;
let _e525 = ((1f + (0.5f * _e520)) - (0.42f * _e523));
let _e527 = given.uHits;
let _e528 = (1f - _e527);
let _e529 = (*p_8);
let _e530 = rpW;
let _e535 = rpOff;
let _e538 = rpClose;
let _e542 = rpW;
let _e545 = (((_e529 - vec2<f32>((0.33f * _e530), 0.1f)) * _e525) + (vec2<f32>(0.33f, ((0.1f - (0.06f * _e535)) - (0.1f * _e538))) * vec2<f32>(_e542, 1f)));
w_2 = _e545;
let _e546 = rpPx;
rpPx = (_e546 * _e525);
let _e548 = rpW;
let _e550 = rpEve;
rpSunAt = vec2<f32>((-0.2f * _e548), (0.22f - (0.06f * _e550)));
let _e555 = w_2[0u];
param_235 = _e555;
let _e556 = rpShore_f((&param_235));
rpEdge = _e556;
let _e557 = rpEdge;
let _e559 = w_2[1u];
rpUnder = (_e557 - _e559);
let _e561 = rpUnder;
rpWet = step(0f, _e561);
let _e563 = rpRoom;
rpSc = mix(0.55f, 1f, _e563);
let _e565 = rpW;
let _e567 = rpSc;
let _e570 = rpSc;
rpBough = vec2<f32>(((0.61f * _e565) - (0.186f * _e567)), (-0.165f + (0.1488f * _e570)));
let _e574 = rpUnder;
let _e576 = clamp((_e574 * 2.5f), 0f, 1f);
let _e578 = given.uLow;
let _e583 = rpUnder;
let _e586 = (_e583 / (0.12f + (0.5f * _e576)));
let _e588 = rpBough[0u];
let _e589 = rpBough[0u];
param_236 = _e589;
let _e590 = rpShore_f((&param_236));
let _e597 = (length(((_e545 - vec2<f32>(_e588, (_e590 - 0.1f))) * vec2<f32>(1f, 2.8f))) - (0.34f * _e528));
rpRing = (((_e527 * sin((_e597 * 90f))) * exp(((-(_e597) * _e597) * 500f))) * smoothstep(0f, 0.2f, _e528));
let _e608 = w_2[0u];
let _e609 = rpUnder;
let _e611 = rpEdge;
rpMv = vec2<f32>(_e608, (abs(_e609) + _e611));
let _e614 = rpWet;
let _e617 = given.uTime;
let _e624 = w_2[0u];
let _e633 = w_2[0u];
let _e638 = rpUnder;
let _e644 = rpRing;
let _e649 = rpMv;
rpMv = (_e649 + (((vec2<f32>((sin(((_e586 * 60f) + (_e617 * 0.9f))) + (0.6f * sin((((_e586 * 97f) - (_e617 * 0.7f)) + (_e624 * 9f))))), ((1.5f * sin((((_e586 * 41f) - (_e617 * 0.6f)) + (_e633 * 5f)))) * clamp((_e638 * 40f), 0f, 1f))) * ((0.0012f + (0.005f * _e578)) * (0.2f + _e576))) + vec2((0.011f * _e644))) * _e614));
rpWv = _e545;
let _e651 = rpMv;
let _e652 = rpWet;
let _e654 = rpEdge;
return (_e651 + vec2<f32>(0f, ((2f * _e652) * (-0.11f - _e654))));
}
fn rpHour_f(grey: ptr<function, vec3<f32>>, blue: ptr<function, vec3<f32>>, eve: ptr<function, vec3<f32>>, night: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e520 = (*grey);
let _e521 = (*blue);
let _e522 = rpBlue;
let _e525 = (*eve);
let _e526 = rpEve;
let _e529 = (*night);
let _e530 = rpNight;
return mix(mix(mix(_e520, _e521, vec3(_e522)), _e525, vec3(_e526)), _e529, vec3(_e530));
}
fn rpLight_f() {
var param_237: vec3<f32>;
var param_238: vec3<f32>;
var param_239: vec3<f32>;
var param_240: vec3<f32>;
var param_241: vec3<f32>;
var param_242: vec3<f32>;
var param_243: vec3<f32>;
var param_244: vec3<f32>;
var param_245: vec3<f32>;
var param_246: vec3<f32>;
var param_247: vec3<f32>;
var param_248: vec3<f32>;
var param_249: vec3<f32>;
var param_250: vec3<f32>;
var param_251: vec3<f32>;
var param_252: vec3<f32>;
let _e534 = given.uRes[1u];
rpPx = (1f / _e534);
let _e538 = given.uRes[0u];
rpW = (clamp(((0.5f * _e538) / _e534), 0.28f, 1f) * 1.1248595f);
let _e545 = given.uOwn[0i];
rpNight = clamp(-(_e545), 0f, 1f);
rpEve = clamp(_e545, 0f, 1f);
let _e550 = given.uDrone;
let _e555 = given.uOwn[1i];
rpSnow = clamp(((0.5f + (0.12f * _e550)) + (select(0.42f, 0.62f, (_e555 < 0f)) * _e555)), 0f, 1f);
rpIce = smoothstep(0.1f, 0.9f, _e555);
rpWet = 0f;
let _e562 = rpW;
rpRoom = smoothstep(0.31f, 1f, _e562);
let _e566 = given.uOwn[2i];
rpOff = clamp(-(_e566), 0f, 1f);
rpClose = clamp(_e566, 0f, 1f);
let _e572 = given.uOwn[4i];
rpFog = clamp(-(_e572), 0f, 1f);
rpBlue = clamp(_e572, 0f, 1f);
let _e579 = given.uTone;
let _e582 = ((0.93f + (0.07f * _e550)) + (0.1f * (_e579 - 0.5f)));
param_237 = vec3<f32>(0.97f, 0.985f, 1f);
param_238 = vec3<f32>(1.03f, 1.02f, 1.03f);
param_239 = vec3<f32>(1.02f, 0.84f, 0.74f);
param_240 = vec3<f32>(0.19f, 0.25f, 0.4f);
let _e583 = rpHour_f((&param_237), (&param_238), (&param_239), (&param_240));
rpAmb = (_e583 * _e582);
param_241 = vec3<f32>(0.83f, 0.835f, 0.83f);
param_242 = vec3<f32>(0.83f, 0.89f, 0.93f);
param_243 = vec3<f32>(0.93f, 0.7f, 0.5f);
param_244 = vec3<f32>(0.12f, 0.17f, 0.28f);
let _e585 = rpHour_f((&param_241), (&param_242), (&param_243), (&param_244));
rpHaze = (_e585 * _e582);
param_245 = vec3<f32>(0.66f, 0.685f, 0.71f);
param_246 = vec3<f32>(0.34f, 0.55f, 0.78f);
param_247 = vec3<f32>(0.58f, 0.48f, 0.6f);
param_248 = vec3<f32>(0.03f, 0.05f, 0.11f);
let _e587 = rpHour_f((&param_245), (&param_246), (&param_247), (&param_248));
rpTop = (_e587 * _e582);
param_249 = vec3<f32>(1f, 0.93f, 0.76f);
param_250 = vec3<f32>(1f, 0.93f, 0.76f);
param_251 = vec3<f32>(1f, 0.72f, 0.4f);
param_252 = vec3<f32>(0.8f, 0.87f, 1f);
let _e589 = rpHour_f((&param_249), (&param_250), (&param_251), (&param_252));
rpSun = _e589;
let _e590 = rpAmb;
rpWhite = (vec3<f32>(0.985f, 0.985f, 0.975f) * _e590);
return;
}
fn render_f(p_9: ptr<function, vec2<f32>>) -> vec3<f32> {
var b_2: vec2<f32>;
var param_253: vec2<f32>;
var param_254: vec2<f32>;
var param_255: f32;
var param_256: f32;
var param_257: vec2<f32>;
var param_258: f32;
var param_259: vec3<f32>;
var param_260: vec2<f32>;
var param_261: vec3<f32>;
var param_262: vec2<f32>;
var param_263: vec2<f32>;
var param_264: i32;
var param_265: i32;
var param_266: i32;
var param_267: vec2<f32>;
var param_268: f32;
var param_269: f32;
var param_270: f32;
var param_271: vec2<f32>;
var param_272: f32;
var param_273: f32;
var param_274: f32;
var param_275: f32;
var param_276: vec3<f32>;
var param_277: vec2<f32>;
var phi_6826_: f32;
var phi_6827_: f32;
var phi_6841_: vec3<f32>;
var phi_6829_: vec2<f32>;
var phi_6832_: vec2<f32>;
var phi_6834_: f32;
var phi_6835_: f32;
var phi_6842_: f32;
rpLight_f();
let _e544 = given.uVar;
let _e545 = (_e544 < 0.5f);
let _e546 = rpOff;
let _e549 = rpClose;
let _e552 = rpW;
let _e554 = rpOff;
let _e557 = rpClose;
let _e562 = given.uTime;
let _e569 = (vec2<f32>((((0.15f + (0.2f * _e546)) - (0.12f * _e549)) * _e552), ((0.13f + (0.2f * _e554)) - (0.1f * _e557))) + (vec2<f32>(sin((_e562 * 0.13f)), cos((_e562 * 0.11f))) * 0.004f));
let _e570 = (*p_9);
b_2 = _e570;
if _e545 {
let _e571 = (*p_9);
param_253 = _e571;
let _e572 = rpPlan_f((&param_253));
b_2 = _e572;
} else {
let _e573 = rpW;
rpSunAt = (_e569 + vec2<f32>((-0.48f * _e573), 0.07f));
}
if _e545 {
let _e578 = b_2[1u];
phi_6826_ = ((_e578 + 0.05f) * 1.6666666f);
} else {
let _e581 = (*p_9);
phi_6826_ = (0.75f - (0.9f * length((_e581 - _e569))));
}
let _e587 = phi_6826_;
let _e588 = b_2;
param_254 = _e588;
param_255 = _e587;
let _e589 = rpSky_f((&param_254), (&param_255));
let _e591 = fract((_e562 * 0.03846154f));
let _e592 = select(0.085f, 0.06f, _e545);
let _e593 = b_2;
let _e596 = rpW;
if _e545 {
phi_6827_ = 0.24f;
} else {
phi_6827_ = (0.04f + (0.3f * _e591));
}
let _e601 = phi_6827_;
param_256 = 0.5f;
let _e608 = rpDim_f((&param_256));
let _e612 = rpPx;
param_257 = ((_e593 - vec2<f32>((((_e591 * 2.6f) - 1.3f) * _e596), (_e601 + (0.06f * sin((_e591 * 9f)))))) / vec2(_e592));
param_258 = (_e612 / _e592);
let _e614 = rpBird_f((&param_257), (&param_258));
let _e616 = given.uPhrase;
let _e621 = mix(_e589, (vec3<f32>(0.13f, 0.13f, 0.13f) * _e608), vec3(((_e614 * smoothstep(0.02f, 0.2f, _e616)) * 0.85f)));
if _e545 {
param_259 = _e621;
let _e622 = b_2;
param_260 = _e622;
let _e623 = rpA_f((&param_259), (&param_260));
phi_6841_ = _e623;
} else {
param_261 = _e621;
let _e624 = (*p_9);
param_262 = _e624;
param_263 = _e569;
let _e625 = rpB_f((&param_261), (&param_262), (&param_263));
phi_6841_ = _e625;
}
let _e627 = phi_6841_;
let _e628 = (_e562 * 0.05882353f);
let _e629 = fract(_e628);
let _e630 = floor(_e628);
if ((_e630 - (floor((_e630 / 2f)) * 2f)) < 0.5f) {
param_264 = 8i;
let _e636 = rpOver_f((&param_264));
phi_6829_ = _e636.xy;
} else {
param_265 = 4i;
let _e638 = rpOver_f((&param_265));
phi_6829_ = _e638.xy;
}
let _e641 = phi_6829_;
if _e545 {
let _e642 = rpWv;
let _e643 = rpBough;
phi_6832_ = (_e642 - _e643);
} else {
let _e645 = (*p_9);
param_266 = 5i;
let _e647 = rpOver_f((&param_266));
phi_6832_ = ((_e645 - _e569) - _e647.xy);
}
let _e651 = phi_6832_;
if _e545 {
let _e652 = rpSc;
phi_6834_ = (0.17f * _e652);
} else {
phi_6834_ = 0.19f;
}
let _e655 = phi_6834_;
if _e545 {
let _e656 = rpSc;
phi_6835_ = (0.24f * _e656);
} else {
phi_6835_ = 0.28f;
}
let _e659 = phi_6835_;
let _e661 = given.uHits;
param_267 = _e651;
param_268 = _e655;
param_269 = _e659;
param_270 = (1f - _e661);
let _e663 = rpLoad_f((&param_267), (&param_268), (&param_269), (&param_270));
let _e665 = (_e663 * smoothstep(0f, 0.5f, _e661));
phi_6842_ = _e665;
if !(_e545) {
let _e667 = (*p_9);
param_271 = ((_e667 - _e569) - _e641);
param_272 = 0.13f;
param_273 = 0.35f;
param_274 = _e629;
let _e670 = rpLoad_f((&param_271), (&param_272), (&param_273), (&param_274));
param_275 = sin((3.1415927f * _e629));
let _e674 = rpSq_f((&param_275));
let _e676 = rpSnow;
phi_6842_ = max(_e665, (((_e670 * 0.6f) * _e674) * clamp((_e676 * 1.6f), 0f, 1f)));
}
let _e682 = phi_6842_;
let _e683 = rpWhite;
let _e684 = rpPetal_f();
let _e687 = given.uOwn[6i];
let _e691 = rpIce;
let _e700 = rpWv;
let _e701 = (*p_9);
param_276 = mix(_e627, (mix(_e683, _e684, vec3(max(_e687, 0f))) * mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(0.68f, 0.76f, 0.88f), vec3((_e691 * smoothstep(0f, 0.6f, dot(_e627, vec3<f32>(0.35f, 0.35f, 0.35f))))))), vec3(_e682));
param_277 = select(_e701, _e700, vec2(_e545));
let _e704 = rpFall_f((&param_276), (&param_277));
return _e704;
}
fn worldStand_f(p_10: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_278: f32;
var phi_6843_: f32;
let _e520 = given.uStand[0u];
param_278 = _e520;
let _e521 = rot_f((&param_278));
let _e522 = (*p_10);
(*p_10) = (_e521 * _e522);
let _e526 = given.uBend[0u];
if (_e526 > 1.5f) {
let _e528 = (6.2831855f / _e526);
let _e529 = (*p_10);
let _e530 = length(_e529);
if (_e530 > 0.00001f) {
let _e533 = (*p_10)[1u];
let _e535 = (*p_10)[0u];
phi_6843_ = atan2(_e533, _e535);
} else {
phi_6843_ = 0f;
}
let _e538 = phi_6843_;
let _e545 = abs(((_e538 - (floor((_e538 / _e528)) * _e528)) - (3.1415927f / _e526)));
(*p_10) = (vec2<f32>(cos(_e545), sin(_e545)) * _e530);
}
let _e552 = given.uBend[1u];
let _e554 = (*p_10);
let _e555 = (*p_10);
let _e560 = (*p_10);
(*p_10) = (_e560 * max(0.2f, (1f + ((0.55f * _e552) * dot(_e554, _e555)))));
let _e564 = given.uBend[2u];
let _e567 = (*p_10)[1u];
let _e570 = given.uTime;
let _e574 = (*p_10)[1u];
let _e582 = (*p_10)[0u];
let _e587 = (*p_10)[0u];
let _e596 = (*p_10);
(*p_10) = (_e596 + (vec2<f32>((sin(((_e567 * 9f) + (_e570 * 0.53f))) + (0.6f * sin(((_e574 * 21f) - (_e570 * 0.71f))))), (sin(((_e582 * 8f) - (_e570 * 0.47f))) + (0.6f * sin(((_e587 * 19f) + (_e570 * 0.67f)))))) * (0.02f * _e564)));
let _e598 = (*p_10);
let _e601 = given.uStand[3u];
let _e605 = given.uStand;
return ((_e598 / vec2(_e601)) + _e605.yz);
}
fn main_1() {
var param_279: vec2<f32>;
var param_280: vec2<f32>;
var param_281: vec3<f32>;
var param_282: vec2<f32>;
var param_283: vec3<f32>;
var param_284: f32;
var param_285: vec3<f32>;
var param_286: vec2<f32>;
var phi_6694_: vec2<f32>;
var phi_6695_: vec3<f32>;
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
phi_6694_ = _e548;
if _e551 {
param_279 = _e548;
let _e552 = worldStand_f((&param_279));
phi_6694_ = _e552;
}
let _e554 = phi_6694_;
param_280 = _e554;
let _e555 = render_f((&param_280));
let _e556 = max(_e555, vec3<f32>(0f, 0f, 0f));
phi_6695_ = _e556;
if _e551 {
param_281 = _e556;
param_282 = _e543;
let _e557 = worldColour_f((&param_281), (&param_282));
phi_6695_ = _e557;
}
let _e559 = phi_6695_;
param_283 = _e559;
let _e561 = given.uHue;
param_284 = _e561;
let _e562 = hueShift_f((&param_283), (&param_284));
param_285 = _e562;
let _e563 = grade_f((&param_285));
let _e565 = given.uTime;
param_286 = (_e537 + vec2((fract(_e565) * 91.7f)));
let _e570 = hash21_f((&param_286));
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
