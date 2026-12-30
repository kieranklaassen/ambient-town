const table_0: array<f32, 5> = array<f32, 5>(24f, 16f, 20f, 16f, 12f);
const table_1: array<vec3<f32>, 5> = array<vec3<f32>, 5>(vec3<f32>(-0.575f, 0.295f, 0.47f), vec3<f32>(0.165f, 0.175f, 0.122f), vec3<f32>(0.525f, 0.335f, 0.068f), vec3<f32>(0.385f, 0.045f, 0.036f), vec3<f32>(-0.045f, 0f, 0.04f));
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
var<private> bmPx: f32;
var<private> bmTall: f32;
var<private> bmHour: f32;
var<private> bmAir: f32;
var<private> bmCold: f32;
var<private> bmGold: f32;
var<private> bmCloth: f32;
var<private> bmMany: f32;
var<private> bmStand: f32;
var<private> bmTop: vec3<f32>;
var<private> bmLow: vec3<f32>;
var<private> bmSun: vec3<f32>;
var<private> bmMist: vec3<f32>;
var<private> bmDim: vec3<f32>;
var<private> bmDark: vec3<f32>;
var<private> bmDay: vec3<f32>;
var<private> bmEdge: f32;
var<private> bmId: f32;
var<private> bmMid: vec2<f32>;
var<private> bmBig: vec2<f32>;
var<private> bmTwo: f32;
var<private> bmBelt: f32;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e553 = (*p);
(*p) = fract((_e553 * vec2<f32>(105.354f, 406.228f)));
let _e556 = (*p);
let _e557 = (*p);
let _e560 = (*p);
(*p) = (_e560 + vec2(dot(_e556, (_e557 + vec2<f32>(47.04f, 47.04f)))));
let _e564 = (*p)[0u];
let _e566 = (*p)[1u];
return fract((_e564 * _e566));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e553 = (*c);
let _e561 = (*c)[2u];
let _e565 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e553.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e565)) * _e561);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e555 = (*c_1);
let _e560 = (*c_1);
let _e566 = (*c_1)[2u];
let _e568 = (*c_1)[1u];
let _e571 = mix(vec4<f32>(_e555.z, _e555.y, -1f, 0.6666667f), vec4<f32>(_e560.y, _e560.z, 0f, -0.33333334f), vec4(step(_e566, _e568)));
q = _e571;
let _e574 = (*c_1)[0u];
let _e579 = (*c_1)[0u];
let _e584 = q[0u];
let _e585 = (*c_1)[0u];
r = mix(vec4<f32>(_e571.x, _e571.y, _e571.w, _e574), vec4<f32>(_e579, _e571.y, _e571.z, _e571.x), vec4(step(_e584, _e585)));
let _e590 = r[0u];
let _e592 = r[3u];
let _e594 = r[1u];
let _e596 = (_e590 - min(_e592, _e594));
let _e598 = r[2u];
let _e599 = r[3u];
let _e600 = r[1u];
let _e607 = r[0u];
let _e610 = r[0u];
return vec3<f32>(abs((_e598 + ((_e599 - _e600) / ((6f * _e596) + 0.000001f)))), (_e596 / (_e607 + 0.000001f)), _e610);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_7202_: bool;
let _e557 = given.uCalm;
let _e558 = (_e557 <= 0f);
phi_7202_ = _e558;
if _e558 {
let _e560 = given.uPull;
phi_7202_ = (_e560 <= 0f);
}
let _e563 = phi_7202_;
if _e563 {
let _e564 = (*c_2);
return _e564;
}
let _e565 = (*c_2);
param = _e565;
let _e566 = gradeToHsv_f((&param));
h = _e566;
let _e568 = given.uArcMid;
let _e570 = given.uArcWide;
let _e572 = h[0u];
let _e580 = h[1u];
let _e583 = h[2u];
param_1 = vec3<f32>(fract((_e568 + (_e570 * sin((6.2831855f * (_e572 - 0.32f)))))), (_e580 * 0.9f), _e583);
let _e585 = gradeToRgb_f((&param_1));
let _e586 = (*c_2);
let _e588 = given.uPull;
(*c_2) = mix(_e586, _e585, vec3(_e588));
let _e591 = (*c_2);
let _e593 = (*c_2);
(*c_2) = mix(_e593, vec3(dot(_e591, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e557));
let _e597 = min(_e557, 0.5f);
let _e598 = (*c_2);
return ((_e598 * (1f - (0.2f * _e597))) + vec3((0.024f * _e597)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e554 = (*turn);
let _e555 = (_e554 * 6.2831855f);
let _e556 = cos(_e555);
let _e557 = (*c_3);
let _e559 = (*c_3);
let _e564 = (*c_3);
return (((_e557 * _e556) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e559) * sin(_e555))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e564)) * (1f - _e556)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e553 = (*c_4);
return dot(_e553, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_7689_: f32;
var phi_7690_: vec3<f32>;
var phi_7691_: f32;
let _e557 = (*c_5);
let _e561 = given.uTouch[0u];
(*c_5) = (min(_e557, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e561)));
let _e565 = (*c_5);
let _e568 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e565, vec3((1f + (select(1.1f, 0.7f, (_e568 < 0f)) * _e568)))), vec3<f32>(0f, 0f, 0f));
let _e576 = (*c_5);
param_2 = _e576;
let _e577 = worldLight_f((&param_2));
let _e580 = given.uTouch[3u];
phi_7689_ = _e577;
if (_e580 > 0f) {
let _e582 = (*c_5);
(*c_5) = max((_e582 + vec3((_e580 * (1f - (2f * min(_e577, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e590 = (*c_5);
param_3 = _e590;
let _e591 = worldLight_f((&param_3));
phi_7689_ = _e591;
}
let _e593 = phi_7689_;
let _e595 = given.uToned;
if (_e595 > 0f) {
let _e597 = clamp(_e593, 0f, 1f);
if (_e597 < 0.5f) {
let _e601 = given.uTones[0i];
let _e604 = given.uTones[1i];
phi_7690_ = mix(_e601, _e604, vec3(smoothstep(0f, 0.5f, _e597)));
} else {
let _e610 = given.uTones[1i];
let _e613 = given.uTones[2i];
phi_7690_ = mix(_e610, _e613, vec3(smoothstep(0.5f, 1f, _e597)));
}
let _e618 = phi_7690_;
let _e619 = (*c_5);
(*c_5) = mix(_e619, _e618, vec3(_e595));
}
let _e622 = (*c_5);
param_4 = _e622;
let _e623 = worldLight_f((&param_4));
let _e625 = (*c_5);
let _e628 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e623), _e625, vec3((1f + (select(1.2f, 1f, (_e628 < 0f)) * _e628)))), vec3<f32>(0f, 0f, 0f));
let _e638 = given.uMist[3u];
if (_e638 > 0f) {
let _e641 = (*p_1)[1u];
let _e643 = clamp((0.5f + _e641), 0f, 1f);
let _e645 = given.uMistFrom;
if (_e645 < 0f) {
phi_7691_ = mix(1f, (1f - _e643), -(_e645));
} else {
phi_7691_ = mix(1f, _e643, _e645);
}
let _e652 = phi_7691_;
let _e653 = (*c_5);
let _e655 = given.uMist;
(*c_5) = mix(_e653, _e655.xyz, vec3(clamp((_e638 * mix(1f, (1.4f * _e652), abs(_e645))), 0f, 1f)));
}
let _e664 = (*c_5);
let _e666 = given.uEdge;
let _e667 = (*p_1);
return (_e664 * (1f - (_e666 * smoothstep(0.3f, 1.05f, length((_e667 * vec2<f32>(0.8f, 1.1f)))))));
}
fn bmUp_f(a: ptr<function, f32>, b: ptr<function, f32>, x: ptr<function, f32>) -> f32 {
let _e555 = (*x);
let _e556 = (*a);
let _e558 = (*b);
let _e559 = (*a);
(*x) = clamp(((_e555 - _e556) / (_e558 - _e559)), 0f, 1f);
let _e563 = (*x);
let _e564 = (*x);
let _e566 = (*x);
return ((_e563 * _e564) * (3f - (2f * _e566)));
}
fn noise_f(p_2: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_5: vec2<f32>;
var param_6: vec2<f32>;
var param_7: vec2<f32>;
var param_8: vec2<f32>;
let _e558 = (*p_2);
let _e559 = floor(_e558);
let _e560 = (*p_2);
let _e561 = fract(_e560);
f = ((_e561 * _e561) * (vec2<f32>(3f, 3f) - (_e561 * 2f)));
param_5 = _e559;
let _e566 = hash21_f((&param_5));
param_6 = (_e559 + vec2<f32>(1f, 0f));
let _e568 = hash21_f((&param_6));
let _e570 = f[0u];
param_7 = (_e559 + vec2<f32>(0f, 1f));
let _e573 = hash21_f((&param_7));
param_8 = (_e559 + vec2<f32>(1f, 1f));
let _e575 = hash21_f((&param_8));
let _e576 = f[0u];
let _e579 = f[1u];
return mix(mix(_e566, _e568, _e570), mix(_e573, _e575, _e576), _e579);
}
fn bmGrey_f(c_6: ptr<function, vec3<f32>>) -> f32 {
let _e553 = (*c_6);
return dot(_e553, vec3<f32>(0.333f, 0.333f, 0.333f));
}
fn bmFire_f(k: ptr<function, i32>) -> vec3<f32> {
let _e553 = (*k);
let _e556 = given.uKind[_e553];
return mix(vec3<f32>(1f, 0.7f, 0.36f), _e556, vec3<f32>(0.33f, 0.33f, 0.33f));
}
fn band_f(x_1: ptr<function, f32>) -> f32 {
let _e553 = (*x_1);
let _e555 = (clamp(_e553, 0f, 1f) * 15f);
let _e557 = i32(floor(_e555));
let _e560 = given.uBands[_e557];
let _e565 = given.uBands[min((_e557 + 1i), 15i)];
return mix(_e560, _e565, fract(_e555));
}
fn bmLv_f(k_1: ptr<function, i32>) -> f32 {
var phi_7375_: f32;
var phi_7376_: f32;
var phi_7377_: f32;
var phi_7378_: f32;
let _e553 = (*k_1);
if (_e553 == 0i) {
let _e556 = given.uDrone;
phi_7378_ = _e556;
} else {
let _e557 = (*k_1);
if (_e557 == 1i) {
let _e560 = given.uPad;
phi_7377_ = _e560;
} else {
let _e561 = (*k_1);
if (_e561 == 2i) {
let _e564 = given.uTexture;
phi_7376_ = _e564;
} else {
let _e565 = (*k_1);
if (_e565 == 3i) {
let _e568 = given.uPhrase;
phi_7375_ = _e568;
} else {
let _e570 = given.uHits;
phi_7375_ = _e570;
}
let _e572 = phi_7375_;
phi_7376_ = _e572;
}
let _e574 = phi_7376_;
phi_7377_ = _e574;
}
let _e576 = phi_7377_;
phi_7378_ = _e576;
}
let _e578 = phi_7378_;
return _e578;
}
fn bmIn_f(d: ptr<function, f32>, w: ptr<function, f32>) -> f32 {
var param_9: f32;
var param_10: f32;
var param_11: f32;
let _e557 = (*w);
let _e559 = (*w);
param_9 = _e559;
param_10 = -(_e557);
let _e560 = (*d);
param_11 = _e560;
let _e561 = bmUp_f((&param_9), (&param_10), (&param_11));
return _e561;
}
fn rot_f(a_1: ptr<function, f32>) -> mat2x2<f32> {
let _e553 = (*a_1);
let _e554 = cos(_e553);
let _e555 = (*a_1);
let _e556 = sin(_e555);
return mat2x2<f32>(vec2<f32>(_e554, -(_e556)), vec2<f32>(_e556, _e554));
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_339_: bool;
var phi_346_: bool;
var phi_353_: bool;
let _e554 = (*uv)[0u];
let _e555 = (_e554 < 0f);
phi_339_ = _e555;
if !(_e555) {
let _e557 = (*uv)[0u];
phi_339_ = (_e557 > 1f);
}
let _e560 = phi_339_;
phi_346_ = _e560;
if !(_e560) {
let _e563 = (*uv)[1u];
phi_346_ = (_e563 < 0f);
}
let _e566 = phi_346_;
phi_353_ = _e566;
if !(_e566) {
let _e569 = (*uv)[1u];
phi_353_ = (_e569 > 1f);
}
let _e572 = phi_353_;
if _e572 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e573 = (*uv);
let _e574 = textureSample(uMapT, uMapS, _e573);
return _e574;
}
fn hash11_f(n: ptr<function, f32>) -> f32 {
let _e553 = (*n);
return fract((sin((_e553 * 127.1f)) * 43758.547f));
}
fn kindColour_f(k_2: ptr<function, f32>) -> vec3<f32> {
let _e553 = (*k_2);
(*k_2) = clamp(_e553, 0f, 4f);
let _e555 = (*k_2);
let _e557 = i32(floor(_e555));
let _e560 = given.uKind[_e557];
let _e565 = given.uKind[min((_e557 + 1i), 4i)];
let _e566 = (*k_2);
return mix(_e560, _e565, vec3(fract(_e566)));
}
fn bmCrop_f(id: ptr<function, f32>) -> vec3<f32> {
var param_12: f32;
var phi_7386_: vec3<f32>;
var phi_7387_: vec3<f32>;
var phi_7388_: vec3<f32>;
var phi_7389_: vec3<f32>;
let _e554 = (*id);
if (_e554 < 0.2f) {
phi_7388_ = vec3<f32>(0.46f, 0.5f, 0.29f);
} else {
let _e556 = (*id);
if (_e556 < 0.4f) {
phi_7387_ = vec3<f32>(0.76f, 0.65f, 0.39f);
} else {
let _e558 = (*id);
if (_e558 < 0.55f) {
phi_7386_ = vec3<f32>(0.33f, 0.42f, 0.27f);
} else {
let _e560 = (*id);
phi_7386_ = select(vec3<f32>(0.63f, 0.48f, 0.41f), vec3<f32>(0.5f, 0.38f, 0.29f), vec3((_e560 < 0.7f)));
}
let _e565 = phi_7386_;
phi_7387_ = _e565;
}
let _e567 = phi_7387_;
phi_7388_ = _e567;
}
let _e569 = phi_7388_;
let _e572 = given.uOwn[6i];
let _e576 = given.uOwn[7i];
let _e580 = clamp((4f * max(abs(_e572), abs(_e576))), 0f, 1f);
phi_7389_ = _e569;
if (_e580 > 0f) {
let _e582 = (*id);
param_12 = floor((_e582 * 5f));
let _e585 = kindColour_f((&param_12));
phi_7389_ = mix(_e569, (_e585 * 0.8f), vec3((_e580 * 0.8f)));
}
let _e591 = phi_7389_;
let _e592 = (*id);
let _e597 = bmCold;
let _e601 = (*id);
let _e606 = bmGold;
return (mix(mix(_e591, vec3<f32>(0.78f, 0.82f, 0.87f), vec3((0.92f * _e597))), mix(vec3<f32>(0.72f, 0.49f, 0.22f), vec3<f32>(0.47f, 0.22f, 0.15f), vec3(fract((_e601 * 11f)))), vec3((0.85f * _e606))) * (0.85f + (0.25f * fract((_e592 * 37f)))));
}
fn bmFields_f(w_1: ptr<function, vec2<f32>>) {
var param_13: f32;
var lo: vec2<f32>;
var hi: vec2<f32>;
var e: vec2<f32>;
var param_14: vec2<f32>;
var s: vec2<f32>;
var at: vec2<f32>;
var param_15: f32;
var phi_7380_: i32;
var phi_7381_: f32;
let _e562 = (*w_1)[0u];
let _e564 = floor((_e562 * 0.6666667f));
param_13 = (_e564 + 3f);
let _e566 = hash11_f((&param_13));
let _e567 = (1.5f * _e566);
let _e569 = (*w_1)[1u];
(*w_1)[1u] = (_e569 + _e567);
let _e571 = (*w_1)[1u];
let _e574 = vec2<f32>(_e564, floor((_e571 * 0.6666667f)));
let _e575 = (_e574 * 1.5f);
lo = _e575;
let _e576 = (_e575 + vec2<f32>(1.5f, 1.5f));
hi = _e576;
let _e577 = (*w_1);
let _e579 = (*w_1);
e = min((_e577 - _e575), (_e576 - _e579));
let _e583 = e[0u];
let _e585 = e[1u];
bmEdge = min(_e583, _e585);
param_14 = (_e574 + vec2<f32>(17f, 17f));
let _e588 = hash21_f((&param_14));
bmId = _e588;
phi_7380_ = 0i;
loop {
let _e590 = phi_7380_;
if (_e590 < 4i) {
let _e592 = hi;
let _e593 = lo;
s = (_e592 - _e593);
let _e595 = bmId;
param_15 = ((_e595 * 51f) + f32(_e590));
let _e599 = hash11_f((&param_15));
at = mix(_e593, _e592, vec2((0.32f + (0.36f * _e599))));
let _e605 = s[0u];
let _e607 = s[1u];
let _e609 = (_e605 > (_e607 * 0.8f));
if _e609 {
let _e610 = (*w_1)[0u];
let _e612 = at[0u];
phi_7381_ = (_e610 - _e612);
} else {
let _e614 = (*w_1)[1u];
let _e616 = at[1u];
phi_7381_ = (_e614 - _e616);
}
let _e619 = phi_7381_;
let _e620 = bmEdge;
bmEdge = min(_e620, abs(_e619));
if (_e619 < 0f) {
if _e609 {
let _e625 = at[0u];
hi[0u] = _e625;
} else {
let _e628 = at[1u];
hi[1u] = _e628;
}
let _e630 = bmId;
bmId = fract(((_e630 * 7.13f) + 0.217f));
} else {
if _e609 {
let _e635 = at[0u];
lo[0u] = _e635;
} else {
let _e638 = at[1u];
lo[1u] = _e638;
}
let _e640 = bmId;
bmId = fract(((_e640 * 5.31f) + 0.631f));
}
continue;
} else {
break;
}
continuing {
phi_7380_ = (_e590 + 1i);
}
}
let _e645 = lo;
let _e646 = hi;
bmMid = (((_e645 + _e646) * 0.5f) - vec2<f32>(0f, _e567));
bmBig = (_e646 - _e645);
return;
}
fn bmTree_f(w_2: ptr<function, vec2<f32>>, m: ptr<function, f32>) -> f32 {
var param_16: vec2<f32>;
var param_17: vec2<f32>;
var param_18: f32;
var param_19: vec2<f32>;
var param_20: f32;
var param_21: f32;
var param_22: f32;
let _e561 = (*w_2);
param_16 = _e561;
bmFields_f((&param_16));
let _e562 = (*w_2);
param_17 = (_e562 * 31f);
let _e564 = noise_f((&param_17));
param_18 = 0.6f;
let _e566 = rot_f((&param_18));
let _e567 = (*w_2);
param_19 = ((_e566 * _e567) * 67f);
let _e570 = noise_f((&param_19));
let _e572 = ((0.6f * _e564) + (0.4f * _e570));
let _e573 = (*m);
let _e577 = bmEdge;
let _e579 = bmId;
param_20 = 0f;
param_21 = 0.01f;
param_22 = max(((_e573 * (0.008f + (0.034f * _e572))) - _e577), (step(0.9f, fract((_e579 * 91.7f))) * ((0.05f * _e572) - 0.018f)));
let _e587 = bmUp_f((&param_20), (&param_21), (&param_22));
return _e587;
}
fn bmLie_f(w_3: ptr<function, vec2<f32>>) -> f32 {
var param_23: vec2<f32>;
var param_24: vec2<f32>;
let _e555 = (*w_3);
param_23 = ((_e555 * 0.9f) + vec2<f32>(3f, 3f));
let _e558 = noise_f((&param_23));
let _e560 = (*w_3);
param_24 = (_e560 * 2.2f);
let _e562 = noise_f((&param_24));
return ((_e558 * 0.7f) + (_e562 * 0.3f));
}
fn bmDown_f(p_3: ptr<function, vec2<f32>>) -> vec3<f32> {
var w_4: vec2<f32>;
var sd: vec2<f32>;
var param_25: vec2<f32>;
var param_26: vec2<f32>;
var param_27: f32;
var param_28: f32;
var param_29: f32;
var param_30: vec2<f32>;
var param_31: f32;
var param_32: vec2<f32>;
var param_33: f32;
var param_34: vec2<f32>;
var f_1: vec2<f32>;
var param_35: f32;
var param_36: f32;
var param_37: f32;
var param_38: f32;
var param_39: f32;
var param_40: f32;
var param_41: f32;
var param_42: f32;
var param_43: f32;
var param_44: vec2<f32>;
var param_45: vec2<f32>;
var param_46: f32;
var param_47: f32;
var param_48: f32;
var param_49: f32;
var param_50: f32;
var param_51: f32;
var param_52: vec2<f32>;
var param_53: vec2<f32>;
var param_54: vec2<f32>;
var param_55: f32;
var param_56: f32;
var param_57: f32;
var param_58: f32;
var param_59: f32;
var param_60: f32;
var param_61: vec2<f32>;
var at_1: vec2<f32>;
var snd: vec4<f32>;
var param_62: vec2<f32>;
var param_63: vec3<f32>;
var param_64: vec3<f32>;
var param_65: vec2<f32>;
var q_1: vec2<f32>;
var param_66: f32;
var qs: vec2<f32>;
var param_67: f32;
var param_68: f32;
var param_69: f32;
var param_70: f32;
var param_71: f32;
var param_72: f32;
var param_73: f32;
var bend: vec2<f32>;
var param_74: vec2<f32>;
var param_75: vec2<f32>;
var param_76: vec2<f32>;
var param_77: vec2<f32>;
var param_78: vec2<f32>;
var param_79: f32;
var param_80: f32;
var param_81: vec2<f32>;
var param_82: f32;
var param_83: f32;
var param_84: f32;
var param_85: f32;
var param_86: vec2<f32>;
var param_87: f32;
var param_88: f32;
var param_89: f32;
var param_90: vec2<f32>;
var param_91: f32;
var param_92: f32;
var param_93: f32;
var param_94: f32;
var param_95: vec2<f32>;
var param_96: f32;
var param_97: f32;
var param_98: f32;
var param_99: vec3<f32>;
var param_100: vec3<f32>;
var param_101: vec2<f32>;
var param_102: f32;
var param_103: vec2<f32>;
var param_104: f32;
var param_105: f32;
var param_106: f32;
var param_107: vec2<f32>;
var param_108: f32;
var param_109: f32;
var param_110: f32;
var param_111: f32;
var param_112: f32;
var param_113: f32;
var param_114: f32;
var param_115: f32;
var param_116: f32;
var param_117: vec2<f32>;
var param_118: vec2<f32>;
var param_119: f32;
var param_120: f32;
var param_121: f32;
var s_1: vec2<f32>;
var param_122: f32;
var param_123: f32;
var param_124: i32;
var param_125: f32;
var param_126: i32;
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
var f2_: vec2<f32>;
var param_137: i32;
var param_138: f32;
var param_139: f32;
var param_140: i32;
var param_141: i32;
var param_142: i32;
var param_143: i32;
var param_144: i32;
var param_145: f32;
var param_146: f32;
var param_147: f32;
var param_148: f32;
var param_149: f32;
var phi_7668_: f32;
var phi_7667_: vec3<f32>;
var phi_7669_: f32;
var phi_7670_: f32;
var phi_7671_: f32;
var phi_7676_: vec3<f32>;
var phi_7681_: vec3<f32>;
var phi_7677_: i32;
var phi_7680_: vec3<f32>;
var phi_7683_: f32;
var phi_7682_: vec3<f32>;
var phi_7684_: vec3<f32>;
var local: vec3<f32>;
var local_1: vec3<f32>;
let _e688 = bmMany;
let _e691 = (1.75f * exp2((0.85f * _e688)));
let _e692 = bmPx;
let _e693 = (_e692 * _e691);
let _e694 = bmStand;
let _e695 = max(_e694, 0f);
let _e696 = bmAir;
let _e697 = max(_e696, 0f);
let _e698 = bmHour;
let _e700 = max(-(_e698), 0f);
let _e702 = given.uTravel;
let _e705 = given.uTime;
let _e711 = vec2<f32>(0f, (2f + (40f * sin(((_e702 * 0.0004f) + (_e705 * 0.0001f))))));
let _e712 = (*p_3);
let _e714 = ((_e712 * _e691) + _e711);
w_4 = _e714;
sd = vec2<f32>(-0.622f, 0.783f);
let _e716 = w_4[1u];
let _e721 = w_4[0u];
let _e731 = ((_e714 + (vec2<f32>(sin(((_e716 * 1.7f) + 0.5f)), sin((_e721 * 1.9f))) * 0.1f)) + (sin((_e714.yx * 4.1f)) * 0.03f));
param_25 = _e714;
let _e732 = bmLie_f((&param_25));
let _e733 = (_e714 * 2.1f);
param_26 = (_e733 + vec2<f32>(5f, 5f));
let _e735 = noise_f((&param_26));
param_27 = 0.3f;
param_28 = 0.5f;
param_29 = _e735;
let _e736 = bmUp_f((&param_27), (&param_28), (&param_29));
param_30 = (_e731 - vec2<f32>(-0.021148f, 0.026622001f));
param_31 = _e736;
let _e738 = bmTree_f((&param_30), (&param_31));
param_32 = _e731;
param_33 = _e736;
let _e739 = bmTree_f((&param_32), (&param_33));
let _e742 = given.uOwn[6i];
let _e743 = clamp(_e742, 0f, 1f);
let _e744 = (1f - _e743);
let _e745 = (_e739 * _e744);
param_34 = (_e714 * 60f);
let _e747 = noise_f((&param_34));
let _e748 = bmMid;
let _e749 = (_e731 - _e748);
f_1 = _e749;
let _e750 = bmId;
let _e753 = step(0.5f, fract((_e750 * 71f)));
let _e755 = f_1[0u];
let _e757 = f_1[1u];
let _e759 = f_1[1u];
let _e760 = f_1[0u];
let _e763 = bmId;
param_35 = 0f;
param_36 = 1f;
param_37 = _e695;
let _e770 = bmUp_f((&param_35), (&param_36), (&param_37));
let _e772 = mix((mix(_e755, _e757, _e753) + (0.02f * sin(((mix(_e759, _e760, _e753) * 5f) + (_e763 * 40f))))), (_e732 * 0.8f), (0.95f * _e770));
let _e773 = (_e772 * 19.230768f);
let _e774 = bmId;
let _e777 = step(0.35f, fract((_e774 * 13f)));
let _e778 = bmId;
param_38 = _e778;
let _e779 = bmCrop_f((&param_38));
let _e781 = bmId;
param_39 = (floor(_e773) + (_e781 * 91f));
let _e784 = hash11_f((&param_39));
let _e786 = bmId;
param_40 = fract(((_e784 * 0.83f) + (_e786 * 0.17f)));
let _e790 = bmCrop_f((&param_40));
let _e795 = given.uTexture;
param_41 = (0.42f - (_e693 * 19.230768f));
param_42 = 0.5f;
param_43 = abs((fract(_e773) - 0.5f));
let _e804 = bmUp_f((&param_41), (&param_42), (&param_43));
let _e820 = ((mix(_e779, _e790, vec3((_e777 * 0.65f))) * (1f - (((0.25f + (0.25f * _e795)) * _e777) * _e804))) * (1f - (((0.06f + (0.2f * _e795)) * (0.5f + (0.5f * sin((_e772 * 740f))))) * clamp((1f - (_e693 * 200f)), 0f, 1f))));
let _e821 = (_e742 > 0f);
phi_7668_ = _e738;
phi_7667_ = _e820;
if _e821 {
let _e823 = w_4[0u];
let _e825 = w_4[1u];
param_44 = (_e714 * 0.8f);
let _e829 = noise_f((&param_44));
param_45 = (_e714 * 2.3f);
let _e833 = noise_f((&param_45));
let _e836 = fract(((((_e823 * 1.1f) + (_e825 * 0.75f)) + (0.9f * _e829)) + (0.25f * _e833)));
param_46 = 0f;
param_47 = 0.62f;
param_48 = _e836;
let _e837 = bmUp_f((&param_46), (&param_47), (&param_48));
param_49 = 1f;
param_50 = 0.9f;
param_51 = _e836;
let _e838 = bmUp_f((&param_49), (&param_50), (&param_51));
let _e840 = w_4[1u];
let _e842 = w_4[0u];
param_52 = (_e714 * 2.2f);
let _e846 = noise_f((&param_52));
param_53 = (_e714 * 9f);
let _e850 = noise_f((&param_53));
let _e854 = (0.5f * sin(((((_e840 * 150f) + (_e842 * 60f)) + (14f * _e846)) + (4f * _e850))));
let _e858 = given.uKind[1i];
let _e861 = given.uKind[2i];
param_54 = (_e714 * 1.3f);
let _e863 = noise_f((&param_54));
let _e877 = ((mix(_e858, _e861, vec3(_e863)) * (0.5f + (0.62f * (_e837 * _e838)))) * (0.92f + (((0.1f + (0.12f * _e795)) * _e854) * clamp((1f - (_e693 * 60f)), 0f, 1f))));
let _e881 = given.uKind[0i];
param_55 = 1f;
param_56 = 0.92f;
param_57 = _e836;
let _e886 = bmUp_f((&param_55), (&param_56), (&param_57));
param_58 = -0.02f;
param_59 = 0.16f;
param_60 = _e836;
let _e887 = bmUp_f((&param_58), (&param_59), (&param_60));
phi_7668_ = (_e738 * _e744);
phi_7667_ = mix(_e820, (mix(((_e877 * 0.62f) * mix(vec3<f32>(1f, 1f, 1f), ((_e881 * 1.6f) + vec3<f32>(0.2f, 0.2f, 0.2f)), vec3<f32>(0.5f, 0.5f, 0.5f))), _e877, vec3((_e886 * _e887))) * 0.95f), vec3(_e743));
}
let _e895 = phi_7668_;
let _e897 = phi_7667_;
let _e900 = (_e714 * 7f);
param_61 = _e900;
let _e901 = noise_f((&param_61));
let _e906 = bmId;
let _e912 = ((_e897 * ((0.84f + (0.14f * _e747)) + (0.2f * _e901))) * (1f - ((0.5f * _e744) * step(0.9f, fract((_e906 * 91.7f))))));
let _e913 = bmMid;
let _e917 = (*p_3);
at_1 = mix(((_e913 - _e711) / vec2(_e691)), _e917, vec2(step(0.01f, _e743)));
let _e922 = at_1[0u];
let _e927 = at_1[1u];
param_62 = vec2<f32>(clamp((0.5f + (_e922 * 0.5405405f)), 0f, 1f), clamp((0.5f - (_e927 * 0.85f)), 0f, 1f));
let _e932 = piece_f((&param_62));
snd = _e932;
param_63 = _e912;
let _e933 = bmGrey_f((&param_63));
let _e937 = snd[3u];
param_64 = _e912;
let _e942 = bmGrey_f((&param_64));
let _e946 = snd[3u];
param_65 = (_e714 + vec2<f32>(-0.07464f, 0.093959995f));
let _e955 = bmLie_f((&param_65));
let _e975 = bmGold;
let _e979 = bmCold;
let _e985 = bmId;
param_66 = (_e985 * 3f);
let _e987 = rot_f((&param_66));
let _e988 = bmBig;
let _e991 = (_e987 * (_e749 - (_e988 * 0.2f)));
q_1 = _e991;
qs = (abs(_e991) - vec2<f32>(0.03f, 0.018f));
let _e994 = bmId;
let _e1000 = bmBig[0u];
let _e1002 = bmBig[1u];
let _e1005 = ((_e744 * step(0.72f, fract((_e994 * 29f)))) * step(0.22f, min(_e1000, _e1002)));
let _e1007 = given.uKeys;
let _e1012 = dot(_e991, _e991);
let _e1018 = qs[0u];
let _e1020 = qs[1u];
let _e1021 = max(_e1018, _e1020);
param_67 = 0.02f;
param_68 = 0f;
param_69 = _e1021;
let _e1023 = bmUp_f((&param_67), (&param_68), (&param_69));
let _e1028 = q_1[1u];
param_70 = _e1028;
param_71 = _e693;
let _e1029 = bmIn_f((&param_70), (&param_71));
let _e1032 = bmCold;
param_72 = _e1021;
param_73 = _e693;
let _e1036 = bmIn_f((&param_72), (&param_73));
let _e1040 = w_4[1u];
let _e1043 = floor(((_e1040 * 0.6666667f) + 0.5f));
let _e1044 = (1.5f * _e1043);
let _e1045 = bmStand;
if (_e1045 < 0f) {
let _e1047 = bmStand;
let _e1049 = bmStand;
phi_7669_ = ((0.5f * _e1047) * _e1049);
} else {
phi_7669_ = (-0.063f * _e695);
}
let _e1053 = phi_7669_;
let _e1054 = (0.085f + _e1053);
let _e1055 = w_4[1u];
let _e1062 = w_4[1u];
bend = ((vec2<f32>(0.68f, 0.68f) + (sin(((vec2<f32>(_e1055, _e1044) * 1.1f) + vec2<f32>(0.2f, 0.2f))) * 0.26f)) + (sin(((vec2<f32>(_e1062, _e1044) * 2.3f) + vec2<f32>(1.6f, 1.6f))) * 0.14f));
let _e1069 = w_4[0u];
let _e1071 = bend[0u];
param_74 = _e900;
let _e1076 = noise_f((&param_74));
let _e1080 = bmStand;
param_75 = ((_e714 * 1.9f) + vec2<f32>(9f, 9f));
let _e1086 = noise_f((&param_75));
let _e1090 = ((((abs((_e1069 - _e1071)) * 0.84745765f) - _e1054) + (0.025f * (_e1076 - 0.5f))) + ((0.75f * max(-(_e1080), 0f)) * max((_e1086 - 0.5f), -0.1f)));
let _e1091 = (_e742 < 0f);
phi_7670_ = _e1090;
if _e1091 {
param_76 = ((_e714 * 0.85f) + vec2<f32>(1.7f, 1.7f));
let _e1094 = noise_f((&param_76));
param_77 = (_e733 + vec2<f32>(4f, 4f));
let _e1097 = noise_f((&param_77));
param_78 = (_e714 * 6f);
let _e1101 = noise_f((&param_78));
phi_7670_ = mix(_e1090, (((((_e1094 * 0.62f) + (_e1097 * 0.28f)) + (_e1101 * 0.1f)) - 0.52f) * 0.9f), clamp(-(_e742), 0f, 1f));
}
let _e1110 = phi_7670_;
phi_7671_ = _e1110;
if _e821 {
phi_7671_ = (_e1110 + (0.25f * _e743));
}
let _e1114 = phi_7671_;
param_79 = _e1114;
param_80 = _e693;
let _e1115 = bmIn_f((&param_79), (&param_80));
let _e1116 = bmTop;
let _e1118 = bmLow;
param_81 = (_e714 * vec2<f32>(3f, 1.1f));
let _e1120 = noise_f((&param_81));
param_82 = -0.05f;
param_83 = 0f;
param_84 = _e1114;
let _e1125 = bmUp_f((&param_82), (&param_83), (&param_84));
let _e1129 = bmSun;
let _e1131 = given.uHigh;
let _e1137 = given.uOwn[7i];
let _e1139 = clamp(-(_e1137), 0f, 1f);
param_85 = 0.7f;
let _e1143 = rot_f((&param_85));
let _e1149 = vec2((20f * sin((_e705 * 0.005f))));
param_86 = (((_e1143 * _e714) * vec2<f32>(80f, 34f)) + _e1149);
let _e1151 = noise_f((&param_86));
param_87 = 0.55f;
param_88 = 0.95f;
param_89 = _e1151;
let _e1152 = bmUp_f((&param_87), (&param_88), (&param_89));
let _e1154 = ((mix((_e1116 * vec3<f32>(0.66f, 0.8f, 0.84f)), _e1118, vec3((0.15f + (0.45f * _e1120)))) * (1f - (0.45f * _e1125))) + (((_e1129 * (0.06f + (0.2f * _e1131))) * (1f - (0.8f * _e1139))) * _e1152));
param_90 = (_e714 * 18f);
let _e1156 = noise_f((&param_90));
param_91 = 0.03f;
param_92 = 0.01f;
param_93 = (_e1114 + (0.02f * _e1156));
let _e1159 = bmUp_f((&param_91), (&param_92), (&param_93));
let _e1163 = bmDay;
let _e1164 = bmSun;
let _e1168 = (*p_3)[0u];
let _e1172 = (*p_3)[1u];
let _e1176 = given.uPad;
let _e1177 = (0.25f * _e1176);
phi_7676_ = _e1154;
if _e1091 {
param_94 = 0.4f;
let _e1184 = rot_f((&param_94));
param_95 = (((_e1184 * _e714) * vec2<f32>(3f, 11f)) + vec2<f32>(0f, (_e705 * 0.05f)));
let _e1190 = noise_f((&param_95));
param_96 = -0.22f;
param_97 = -0.01f;
param_98 = _e1114;
let _e1191 = bmUp_f((&param_96), (&param_97), (&param_98));
let _e1194 = given.uKind[0i];
let _e1196 = bmTop;
param_99 = _e1196;
let _e1197 = bmGrey_f((&param_99));
let _e1205 = given.uKind[1i];
let _e1207 = bmLow;
param_100 = _e1207;
let _e1208 = bmGrey_f((&param_100));
param_101 = (_e714 * 5f);
let _e1213 = noise_f((&param_101));
let _e1219 = bmSun;
param_102 = 0.25f;
let _e1223 = rot_f((&param_102));
param_103 = (((_e1223 * _e714) * vec2<f32>(18f, 74f)) + _e1149);
let _e1227 = noise_f((&param_103));
param_104 = 0.62f;
param_105 = 1.1f;
param_106 = _e1227;
let _e1228 = bmUp_f((&param_104), (&param_105), (&param_106));
let _e1231 = bmDay;
param_107 = (_e714 * 2f);
let _e1236 = noise_f((&param_107));
param_108 = 0.009f;
param_109 = 0f;
param_110 = abs(((_e1114 + 0.02f) + (0.012f * sin(((_e705 * 0.3f) + (9f * _e1236))))));
let _e1243 = bmUp_f((&param_108), (&param_109), (&param_110));
phi_7676_ = mix(_e1154, mix((mix((mix(vec3<f32>(0.1f, 0.24f, 0.34f), _e1194, vec3<f32>(0.6f, 0.6f, 0.6f)) * ((0.3f + (0.55f * _e1197)) + (0.16f * _e1190))), (mix(vec3<f32>(0.36f, 0.66f, 0.64f), _e1205, vec3<f32>(0.4f, 0.4f, 0.4f)) * (0.35f + (0.7f * _e1208))), vec3((_e1191 * (0.75f + (0.25f * _e1213))))) + ((_e1219 * (0.04f + (0.16f * _e1131))) * _e1228)), (vec3<f32>(0.95f, 0.95f, 0.95f) * _e1231), vec3((0.6f * _e1243))), vec3(clamp(-(_e742), 0f, 1f)));
}
let _e1252 = phi_7676_;
let _e1254 = mix((mix(mix((mix((mix(_e912, (mix(vec3(_e933), (_e932.xyz / vec3(max(_e937, 0.05f))), vec3<f32>(0.5f, 0.5f, 0.5f)) * (0.3f + (1.2f * _e942))), vec3((clamp((_e946 * 1.2f), 0f, 1f) * 0.7f))) * (mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(0.45f, 0.5f, 0.64f), vec3(((0.9f * _e895) * (1f - _e745)))) * (1f + ((1.2f + (5f * _e695)) * (_e732 - _e955))))), ((mix(vec3<f32>(0.15f, 0.21f, 0.14f), vec3<f32>(0.42f, 0.45f, 0.25f), vec3(clamp(((((_e745 * 0.5f) - (0.6f * _e895)) + 0.2f) + (0.35f * _e747)), 0f, 1f))) * mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(1.8f, 1.1f, 0.6f), vec3(_e975))) + vec3((0.2f * _e979))), vec3(_e745)) * (1f - ((0.4f * _e1005) * _e1023))), (mix(vec3<f32>(0.44f, 0.26f, 0.2f), vec3<f32>(0.74f, 0.45f, 0.32f), vec3(_e1029)) + vec3((0.4f * _e1032))), vec3((_e1005 * _e1036))), vec3<f32>(0.68f, 0.63f, 0.48f), vec3((_e1159 * 0.7f))) * (_e1163 * mix(vec3<f32>(0.76f, 0.81f, 0.94f), ((_e1164 * 0.65f) + vec3<f32>(0.53f, 0.53f, 0.53f)), vec3(clamp((((0.6f + (0.35f * _e1168)) - (0.2f * _e1172)) + _e1177), 0f, 1f))))), _e1252, vec3(_e1115));
let _e1255 = w_4[0u];
let _e1257 = bend[1u];
let _e1267 = w_4[1u];
q_1 = vec2<f32>(((_e1255 - _e1257) - ((0.6f * min(_e1054, 0.2f)) * sin(((_e705 * 0.1f) + (_e1043 * 3f))))), (_e1267 - _e1044));
let _e1271 = q_1[1u];
param_111 = (abs(_e1271) - 0.001f);
param_112 = _e693;
let _e1274 = bmIn_f((&param_111), (&param_112));
let _e1279 = bmStand;
let _e1287 = bmDay;
let _e1289 = q_1[0u];
let _e1292 = q_1[1u];
param_113 = max((abs(_e1289) - 0.013f), (abs(_e1292) - 0.009f));
param_114 = _e693;
let _e1296 = bmIn_f((&param_113), (&param_114));
let _e1300 = q_1[0u];
let _e1303 = q_1[1u];
let _e1305 = q_1[1u];
let _e1308 = q_1[1u];
param_115 = max(((abs(_e1300) - 0.04f) + ((8f * _e1303) * _e1305)), (abs(_e1308) - 0.017f));
param_116 = _e693;
let _e1312 = bmIn_f((&param_115), (&param_116));
param_117 = ((_e714 * 1.1f) + vec2<f32>((_e705 * 0.013f), 9f));
let _e1322 = noise_f((&param_117));
param_118 = ((_e714 * 2.7f) - vec2((0.01f * _e705)));
let _e1328 = noise_f((&param_118));
let _e1330 = ((_e1322 * 0.6f) + (_e1328 * 0.4f));
let _e1332 = given.uDrone;
let _e1337 = bmAir;
param_119 = 0.56f;
param_120 = 0.84f;
param_121 = (((_e1330 + (0.13f * _e1332)) + (0.26f * _e697)) + (0.3f * min(_e1337, 0f)));
let _e1341 = bmUp_f((&param_119), (&param_120), (&param_121));
let _e1343 = given.uSpace;
let _e1351 = (*p_3)[1u];
let _e1355 = clamp(((_e1341 * ((0.5f + (0.2f * _e1343)) + (0.4f * _e697))) + ((0.03f + (0.06f * _e1343)) * (_e1351 + 0.5f))), 0f, 1f);
let _e1356 = bmDim;
let _e1357 = bmMist;
let _e1365 = mix(mix(mix(mix(_e1254, (_e1254 * 0.35f), vec3((((_e1115 * _e1274) * 0.6f) * (1f - max(clamp(-(_e742), 0f, 1f), max(-(_e1279), 0f)))))), (_e1287 * mix(vec3<f32>(0.5f, 0.38f, 0.25f), vec3<f32>(0.88f, 0.84f, 0.74f), vec3(_e1296))), vec3((_e1115 * _e1312))), vec3<f32>(1f, 0.82f, 0.5f), vec3(((_e1005 * clamp((_e1007 + (0.7f * _e700)), 0f, 1f)) * exp((_e1012 * -900f))))), mix(_e1356, _e1357, vec3(clamp((0.2f + (1.3f * (_e1330 - 0.25f))), 0f, 1f))), vec3(_e1355));
let _e1367 = (1f - (0.55f * _e700));
let _e1368 = bmCloth;
let _e1369 = max(_e1368, 0f);
let _e1370 = bmCloth;
let _e1372 = max(-(_e1370), 0f);
let _e1374 = sd[1u];
let _e1376 = sd[0u];
let _e1377 = sd[0u];
let _e1379 = sd[1u];
let _e1383 = (*p_3);
let _e1389 = given.uPhrase;
let _e1401 = bmMany;
let _e1414 = (((mat2x2<f32>(vec2<f32>(_e1374, _e1376), vec2<f32>(-(_e1377), _e1379)) * ((_e1383 - vec2<f32>(-0.13f, 0.085f)) - vec2<f32>(((0.012f * sin((_e705 * 0.11f))) + ((0.01f * _e1389) * sin((_e705 * 0.4f)))), (0.012f * cos((_e705 * 0.083f)))))) / vec2((0.14f * exp2((-0.75f * _e1401))))) / vec2<f32>((1f - (0.1f * _e1369)), ((1.16f + (0.42f * _e1369)) - (0.14f * _e1372))));
s_1 = _e1414;
let _e1415 = length(_e1414);
let _e1418 = s_1[0u];
let _e1422 = s_1[1u];
let _e1426 = s_1[1u];
let _e1429 = s_1[1u];
let _e1433 = s_1[0u];
let _e1436 = s_1[1u];
let _e1441 = s_1[0u];
let _e1446 = s_1[1u];
param_122 = min(min((_e1415 - 1f), max(max(((abs(_e1418) * 0.8f) - ((_e1422 + 1.66f) * 0.6f)), (-1.16f - _e1426)), (_e1429 + 0.55f))), min(max((abs(_e1433) - 0.17f), (abs((_e1436 + 1.62f)) - 0.1f)), max((abs((abs(_e1441) - 0.13f)) - 0.01f), (abs((_e1446 + 1.3f)) - 0.3f))));
param_123 = 0.05f;
let _e1453 = bmIn_f((&param_122), (&param_123));
let _e1454 = s_1[0u];
let _e1455 = s_1[1u];
let _e1459 = given.uLoop;
let _e1463 = (atan2(_e1454, (_e1455 + 0.00001f)) + (0.35f * sin((6.2831855f * _e1459))));
let _e1466 = ((_e1463 * 2.546479f) + 16f);
let _e1467 = floor(_e1466);
let _e1471 = (_e1467 - (floor((_e1467 / 16f)) * 16f));
let _e1476 = i32((_e1471 - (floor((_e1471 / 5f)) * 5f)));
param_124 = _e1476;
let _e1477 = bmLv_f((&param_124));
param_125 = (_e1471 * 0.06666667f);
let _e1480 = band_f((&param_125));
let _e1484 = given.uCue;
let _e1488 = given.uMic;
let _e1492 = given.uHits;
let _e1495 = clamp((((((_e1477 * 0.7f) + (0.6f * _e1480)) + (0.8f * _e1484)) + (0.4f * _e1488)) + (0.6f * _e1492)), 0f, 1f);
let _e1502 = (_e1471 + floor((_e1415 * 4f)));
param_126 = _e1476;
let _e1510 = bmFire_f((&param_126));
let _e1518 = mix(mix(mix(vec3<f32>(0.98f, 0.82f, 0.5f), vec3<f32>(0.8f, 0.34f, 0.25f), vec3(mix((_e1471 - (floor((_e1471 / 2f)) * 2f)), (_e1502 - (floor((_e1502 / 2f)) * 2f)), _e1369))), (_e1510 * 1.1f), vec3((0.25f + (0.5f * _e1495)))), vec3<f32>(0.95f, 0.9f, 0.78f), vec3((0.9f * _e1372)));
param_127 = (0.5f - (0.05f / (_e1415 + 0.05f)));
param_128 = 0.5f;
param_129 = abs((fract(_e1466) - 0.5f));
let _e1525 = bmUp_f((&param_127), (&param_128), (&param_129));
param_130 = 1.04f;
param_131 = 0.75f;
param_132 = _e1415;
let _e1528 = bmUp_f((&param_130), (&param_131), (&param_132));
param_133 = 0f;
param_134 = 0.08f;
param_135 = _e1415;
let _e1530 = bmUp_f((&param_133), (&param_134), (&param_135));
let _e1531 = (((1f - (0.7f * _e1525)) * _e1528) * _e1530);
let _e1532 = (_e1137 < 0f);
phi_7680_ = _e1365;
if _e1532 {
phi_7681_ = _e1365;
phi_7677_ = 0i;
loop {
let _e1534 = phi_7681_;
let _e1536 = phi_7677_;
local_1 = _e1534;
if (_e1536 < 5i) {
let _e1538 = f32(_e1536);
param_136 = (_e1538 + 5f);
let _e1540 = hash11_f((&param_136));
param_137 = _e1536;
let _e1564 = bmLv_f((&param_137));
let _e1569 = (((_e1414 - vec2<f32>((-3.1f + (1.9f * _e1538)), ((2.3f * cos(((_e1538 * 2.1f) + 0.6f))) - select(0f, 3.6f, (_e1536 == 2i))))) - (vec2<f32>(sin(((_e705 * 0.07f) + _e1538)), cos(((_e705 * 0.05f) + (_e1538 * 2f)))) * 0.2f)) / vec2(((0.34f + (0.3f * _e1540)) * (1f + (0.1f * _e1564)))));
f2_ = _e1569;
let _e1573 = f2_[0u];
let _e1577 = f2_[1u];
let _e1581 = f2_[1u];
let _e1584 = f2_[1u];
param_138 = min((length(_e1569) - 1f), max(max(((abs(_e1573) * 0.8f) - ((_e1577 + 1.66f) * 0.6f)), (-1.7f - _e1581)), (_e1584 + 0.55f)));
param_139 = 0.09f;
let _e1588 = bmIn_f((&param_138), (&param_139));
let _e1589 = (_e1588 * _e1139);
let _e1590 = dot(_e1569, _e1569);
param_140 = _e1536;
let _e1595 = bmFire_f((&param_140));
param_141 = _e1536;
let _e1596 = bmLv_f((&param_141));
let _e1603 = f2_[0u];
let _e1604 = f2_[1u];
param_142 = _e1536;
let _e1616 = bmFire_f((&param_142));
param_143 = _e1536;
let _e1619 = bmLv_f((&param_143));
local = (mix(_e1534, ((_e1534 * vec3<f32>(0.3f, 0.33f, 0.46f)) + (((_e1595 * (0.6f + (0.5f * _e1596))) * exp((_e1590 * -0.8f))) * (0.7f + (0.35f * abs(cos((6f * atan2(_e1603, (_e1604 + 0.00001f))))))))), vec3(_e1589)) + ((((_e1616 * _e1139) * exp((_e1590 * -0.28f))) * (0.11f + (0.12f * _e1619))) * (1f - _e1589)));
continue;
} else {
break;
}
continuing {
let _e1835 = local;
phi_7681_ = _e1835;
phi_7677_ = (_e1536 + 1i);
}
}
let _e1839 = local_1;
phi_7680_ = _e1839;
}
let _e1628 = phi_7680_;
phi_7683_ = _e1495;
phi_7682_ = _e1628;
if _e1532 {
phi_7683_ = max(_e1495, (0.7f * _e1139));
phi_7682_ = (_e1628 + ((((_e1518 * (_e1139 * 0.45f)) * _e1531) * _e1453) * exp((-(_e1415) * _e1415))));
}
let _e1641 = phi_7683_;
let _e1643 = phi_7682_;
let _e1645 = bmCloth;
let _e1659 = given.uEnergy;
let _e1665 = mix(_e1643, ((_e1643 * mix(vec3<f32>(0.36f, 0.41f, 0.55f), (_e1518 * 0.85f), vec3((_e1531 * (0.5f + (0.4f * abs(_e1645))))))) + ((((((_e1643 * 0.5f) + vec3<f32>(0.2f, 0.2f, 0.2f)) * _e1518) * _e1531) * _e1641) * (0.4f + (0.8f * _e1659)))), vec3(_e1453));
let _e1666 = s_1[0u];
let _e1667 = s_1[1u];
let _e1672 = max((length(vec2<f32>(_e1666, (_e1667 + 0.22f))) - 1.12f), 0f);
let _e1679 = (_e1672 - (5f * (1f - _e1484)));
let _e1680 = (1f - _e1453);
let _e1681 = bmSun;
let _e1683 = ((_e1681 * 0.65f) + vec3<f32>(0.35f, 0.35f, 0.35f));
let _e1690 = given.uLevel;
let _e1719 = (mix(_e1665, (min(((_e1665 * 1.25f) + vec3<f32>(0.22f, 0.22f, 0.22f)), vec3<f32>(1f, 1f, 1f)) * _e1683), vec3((((exp(((-(_e1672) * _e1672) * 10f)) * ((0.62f + _e1177) + (0.13f * _e1690))) * _e1367) * _e1680))) + ((vec3<f32>(0.2f, 0.2f, 0.2f) + cos(((vec3((_e1672 * 1.2f)) - vec3<f32>(0.24f, 0.04f, -0.18f)) * 6.2831855f))) * (((((0.012f + (0.13f * _e1355)) * _e1367) * (0.6f + (0.6f * _e1690))) * exp(-(pow((abs((_e1672 - 0.55f)) * 2.6f), 2f)))) * _e1680)));
param_144 = 4i;
let _e1732 = bmFire_f((&param_144));
let _e1741 = (*p_3)[0u];
let _e1743 = (*p_3)[0u];
let _e1746 = (*p_3)[1u];
let _e1747 = ((-0.395f - ((0.085f * _e1741) * _e1743)) - _e1746);
let _e1748 = (_e1747 * 19.230768f);
let _e1749 = (*p_3)[0u];
let _e1754 = ((_e1747 - 0.052f) * 74.07407f);
let _e1755 = (*p_3)[0u];
let _e1757 = floor(_e1754);
phi_7684_ = mix(vec3<f32>(0.34f, 0.22f, 0.13f), vec3<f32>(0.8f, 0.6f, 0.38f), vec3((sqrt(clamp((1f - pow(abs(((_e1747 * 38.461536f) - 1f)), 2f)), 0f, 1f)) * (0.35f + (0.65f * sin((fract(((_e1749 * 34f) + (_e1747 * 10.576922f))) * 3.1415927f)))))));
if (_e1748 > 1f) {
param_145 = 1f;
param_146 = 1.5f;
param_147 = _e1748;
let _e1795 = bmUp_f((&param_145), (&param_146), (&param_147));
phi_7684_ = (mix(vec3<f32>(0.1f, 0.07f, 0.05f), vec3<f32>(0.58f, 0.41f, 0.25f), vec3((sin((fract(((_e1755 * 26f) + ((_e1757 - (floor((_e1757 / 2f)) * 2f)) * 0.5f))) * 3.1415927f)) * sin((fract(_e1754) * 3.1415927f))))) * (0.55f + (0.45f * _e1795)));
}
let _e1800 = phi_7684_;
let _e1801 = bmDay;
let _e1802 = (*p_3)[0u];
let _e1812 = (*p_3)[0u];
let _e1814 = (*p_3)[0u];
param_148 = -(_e1747);
let _e1823 = bmPx;
param_149 = _e1823;
let _e1824 = bmIn_f((&param_148), (&param_149));
return mix(((mix(_e1719, ((_e1719 * 0.5f) + (_e1683 * 0.6f)), vec3((((0.7f * _e1484) * exp(((-(_e1679) * _e1679) * 3f))) * _e1680))) + (((_e1732 * _e1492) * 0.5f) * exp(((-(_e1415) * _e1415) * 2.2f)))) * (1f - (0.2f * exp((min(_e1747, 0f) * 30f))))), (_e1800 * ((_e1801 * (0.92f + (0.16f * _e1802))) * (vec3<f32>(1f, 1f, 1f) + ((vec3<f32>(1.2f, 0.7f, 0.3f) * clamp(((_e1492 + (0.6f * _e1484)) + (0.5f * _e1488)), 0f, 1f)) * exp(((-(_e1812) * _e1814) * 5f)))))), vec3(_e1824));
}
fn bmDye_f(k_3: ptr<function, i32>, a_2: ptr<function, f32>, y: ptr<function, f32>, soft: ptr<function, f32>) -> vec3<f32> {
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
var param_180: f32;
var param_181: f32;
var param_182: f32;
var phi_7394_: vec3<f32>;
var phi_7393_: vec3<f32>;
var phi_7391_: vec3<f32>;
var phi_7390_: vec3<f32>;
var phi_7392_: vec3<f32>;
var phi_7395_: vec3<f32>;
var phi_7402_: vec3<f32>;
var phi_7407_: f32;
var phi_7415_: vec3<f32>;
let _e592 = given.uOwn[6i];
let _e596 = given.uOwn[7i];
let _e600 = clamp((4f * max(abs(_e592), abs(_e596))), 0f, 1f);
phi_7394_ = vec3<f32>(0.83f, 0.67f, 0.36f);
phi_7393_ = vec3<f32>(0.17f, 0.27f, 0.4f);
phi_7391_ = vec3<f32>(0.89f, 0.82f, 0.68f);
phi_7390_ = vec3<f32>(0.6f, 0.22f, 0.17f);
if (_e600 > 0f) {
let _e604 = given.uKind[3i];
let _e606 = vec3(_e600);
let _e610 = given.uKind[2i];
let _e615 = given.uKind[0i];
let _e620 = given.uKind[1i];
phi_7394_ = mix(vec3<f32>(0.83f, 0.67f, 0.36f), (_e610 * 0.95f), _e606);
phi_7393_ = mix(vec3<f32>(0.17f, 0.27f, 0.4f), (_e615 * 0.7f), _e606);
phi_7391_ = mix(vec3<f32>(0.89f, 0.82f, 0.68f), _e620, _e606);
phi_7390_ = mix(vec3<f32>(0.6f, 0.22f, 0.17f), (_e604 * 0.85f), _e606);
}
let _e623 = phi_7394_;
let _e625 = phi_7393_;
let _e627 = phi_7391_;
let _e629 = phi_7390_;
let _e630 = (*k_3);
let _e632 = table_0[_e630];
let _e633 = (*a_2);
let _e634 = (_e633 * _e632);
let _e636 = (*soft);
let _e637 = (_e636 + 0.02f);
let _e638 = (*soft);
let _e640 = ((_e638 * 6.2831855f) / _e632);
let _e641 = (0.012f + _e640);
let _e642 = (-0.02f - _e636);
let _e644 = fract((_e634 * 0.07957747f));
param_150 = _e642;
param_151 = _e637;
param_152 = (0.5f - abs(((_e644 * 2f) - 1f)));
let _e649 = bmUp_f((&param_150), (&param_151), (&param_152));
bmTwo = _e649;
let _e650 = (*y);
param_153 = (abs(_e650) - 0.2f);
param_154 = _e641;
let _e653 = bmIn_f((&param_153), (&param_154));
bmBelt = _e653;
let _e654 = (*k_3);
if (_e654 == 3i) {
let _e656 = bmTwo;
phi_7395_ = mix(_e625, _e623, vec3(_e656));
} else {
let _e659 = (*k_3);
if (_e659 == 2i) {
let _e661 = bmTwo;
phi_7392_ = (_e627 * (1f - (0.1f * _e661)));
} else {
let _e665 = bmTwo;
phi_7392_ = mix(_e629, _e627, vec3(_e665));
}
let _e669 = phi_7392_;
phi_7395_ = _e669;
}
let _e671 = phi_7395_;
let _e672 = (*k_3);
if (_e672 == 0i) {
let _e674 = (*a_2);
let _e678 = abs(sin(((_e674 * _e632) * 0.125f)));
let _e679 = bmBelt;
let _e681 = (*y);
param_155 = (-0.012f - _e640);
param_156 = _e641;
param_157 = ((_e681 - 0.72f) - (0.06f * _e678));
let _e685 = bmUp_f((&param_155), (&param_156), (&param_157));
let _e689 = (*y);
param_158 = (abs(((_e689 + 0.35f) - ((0.15f * _e678) * _e678))) - 0.032f);
param_159 = _e641;
let _e696 = bmIn_f((&param_158), (&param_159));
let _e697 = (*y);
param_160 = (abs((abs(_e697) - 0.2f)) - 0.014f);
param_161 = _e641;
let _e702 = bmIn_f((&param_160), (&param_161));
let _e706 = bmBelt;
let _e710 = (*y);
param_162 = (abs((((abs((_e644 - 0.5f)) * 0.3f) + abs(_e710)) - 0.1f)) - 0.012f);
param_163 = _e641;
let _e716 = bmIn_f((&param_162), (&param_163));
phi_7415_ = mix(mix(mix(_e671, _e625, vec3(max(_e679, _e685))), _e623, vec3(max(_e696, _e702))), _e623, vec3((_e706 * _e716)));
} else {
let _e720 = (*a_2);
param_164 = _e642;
param_165 = _e637;
param_166 = (sin((_e720 * 2f)) * 4f);
let _e724 = bmUp_f((&param_164), (&param_165), (&param_166));
param_167 = (-0.012f - _e640);
param_168 = _e641;
let _e726 = (*y);
param_169 = _e726;
let _e727 = bmUp_f((&param_167), (&param_168), (&param_169));
let _e728 = (*k_3);
phi_7402_ = _e671;
if (_e728 == 1i) {
let _e734 = (*y);
param_170 = (abs(_e734) - 0.05f);
param_171 = _e641;
let _e737 = bmIn_f((&param_170), (&param_171));
phi_7402_ = mix(mix(_e623, _e625, vec3(mix(_e724, (1f - _e724), _e727))), _e627, vec3(_e737));
}
let _e741 = phi_7402_;
let _e742 = (*k_3);
let _e746 = (*k_3);
if (_e746 < 3i) {
let _e748 = (*y);
phi_7407_ = (_e748 + 0.62f);
} else {
let _e750 = (*y);
phi_7407_ = (abs(_e750) - 0.12f);
}
let _e754 = phi_7407_;
param_172 = _e754;
param_173 = _e641;
let _e755 = bmIn_f((&param_172), (&param_173));
phi_7415_ = mix(_e741, select(_e629, _e625, vec3((_e742 == 2i))), vec3(_e755));
}
let _e759 = phi_7415_;
let _e760 = (*k_3);
let _e762 = (*k_3);
let _e770 = (*y);
param_174 = _e642;
param_175 = _e637;
param_176 = (sin((_e634 * 0.5f)) * sin((_e770 * 15.7f)));
let _e774 = bmUp_f((&param_174), (&param_175), (&param_176));
param_177 = 0.1f;
param_178 = 1f;
let _e777 = bmCloth;
param_179 = _e777;
let _e778 = bmUp_f((&param_177), (&param_178), (&param_179));
let _e781 = bmCloth;
param_180 = 0.1f;
param_181 = 1f;
param_182 = -(_e781);
let _e783 = bmUp_f((&param_180), (&param_181), (&param_182));
return mix(mix(_e759, mix(select(_e625, _e629, vec3(((_e760 == 0i) || (_e762 == 4i)))), (_e623 * 1.08f), vec3(_e774)), vec3(_e778)), _e627, vec3((0.93f * _e783)));
}
fn bmN1_f(x_2: ptr<function, f32>) -> f32 {
var param_183: f32;
var param_184: f32;
let _e555 = (*x_2);
let _e556 = floor(_e555);
let _e557 = (*x_2);
let _e558 = fract(_e557);
param_183 = _e556;
let _e559 = hash11_f((&param_183));
param_184 = (_e556 + 1f);
let _e561 = hash11_f((&param_184));
return mix(_e559, _e561, ((_e558 * _e558) * (3f - (2f * _e558))));
}
fn bmNeedles_f(p_4: ptr<function, vec2<f32>>, base: ptr<function, f32>, pitch: ptr<function, f32>, tall: ptr<function, f32>, seed: ptr<function, f32>) -> f32 {
var param_185: f32;
var param_186: f32;
var param_187: f32;
var param_188: f32;
var param_189: f32;
var param_190: f32;
var param_191: vec2<f32>;
var param_192: f32;
var param_193: f32;
var param_194: f32;
var param_195: f32;
var param_196: f32;
let _e570 = (*p_4)[0u];
let _e571 = (*pitch);
let _e572 = (_e570 / _e571);
let _e574 = (*seed);
let _e576 = (floor(_e572) + (_e574 * 17f));
param_185 = _e576;
let _e577 = hash11_f((&param_185));
let _e578 = (*tall);
let _e584 = (*seed);
param_186 = ((_e572 * 0.19f) + (_e584 * 5f));
let _e587 = bmN1_f((&param_186));
param_187 = 0.46f;
param_188 = 0.56f;
param_189 = _e587;
let _e588 = bmUp_f((&param_187), (&param_188), (&param_189));
let _e589 = ((_e578 * (0.25f + ((1.1f * _e577) * _e577))) * _e588);
let _e591 = (*p_4)[1u];
let _e592 = (*base);
let _e595 = ((_e591 - _e592) / max(_e589, 0.001f));
if ((_e595 > 1f) || (_e589 < 0.004f)) {
return 0f;
}
let _e599 = (*pitch);
param_190 = (_e576 + 57f);
let _e601 = hash11_f((&param_190));
param_191 = vec2<f32>(_e576, (_e595 * 7f));
let _e612 = noise_f((&param_191));
param_192 = 1f;
param_193 = 0.9f;
param_194 = _e595;
let _e616 = bmUp_f((&param_192), (&param_193), (&param_194));
let _e621 = (*pitch);
param_195 = ((abs((fract(_e572) - 0.5f)) * _e621) - ((((_e599 * (0.1f + (0.3f * _e601))) * (1.15f - ((0.85f * _e595) * clamp(_e595, 0f, 1f)))) * (0.8f + (0.3f * _e612))) * _e616));
let _e624 = bmPx;
param_196 = _e624;
let _e625 = bmIn_f((&param_195), (&param_196));
return _e625;
}
fn bmPoplars_f(p_5: ptr<function, vec2<f32>>, base_1: ptr<function, f32>, pitch_1: ptr<function, f32>, tall_1: ptr<function, f32>, seed_1: ptr<function, f32>) -> f32 {
var param_197: f32;
var param_198: f32;
var param_199: f32;
var param_200: f32;
var param_201: f32;
var param_202: f32;
var param_203: f32;
var param_204: f32;
var param_205: f32;
var param_206: vec2<f32>;
var param_207: f32;
var param_208: f32;
var param_209: f32;
var phi_7472_: f32;
let _e571 = (*p_5)[0u];
let _e572 = (*pitch_1);
let _e573 = (_e571 / _e572);
let _e575 = (*seed_1);
let _e577 = (floor(_e573) + (_e575 * 17f));
let _e578 = (*tall_1);
param_197 = _e577;
let _e579 = hash11_f((&param_197));
let _e584 = (*seed_1);
param_198 = ((_e573 * 0.13f) + (_e584 * 5f));
let _e587 = bmN1_f((&param_198));
param_199 = 0.42f;
param_200 = 0.6f;
param_201 = _e587;
let _e588 = bmUp_f((&param_199), (&param_200), (&param_201));
let _e589 = ((_e578 * (0.3f + (0.7f * _e579))) * _e588);
let _e591 = (*p_5)[1u];
let _e592 = (*base_1);
let _e595 = ((_e591 - _e592) / max(_e589, 0.001f));
let _e596 = (*pitch_1);
param_202 = (_e577 + 57f);
let _e598 = hash11_f((&param_202));
param_203 = -0.05f;
param_204 = 0.3f;
param_205 = _e595;
let _e606 = bmUp_f((&param_203), (&param_204), (&param_205));
let _e610 = (*p_5);
let _e612 = (*pitch_1);
param_206 = ((_e610 * 5f) / vec2(_e612));
let _e615 = noise_f((&param_206));
if ((_e595 > 1f) || (_e589 < 0.002f)) {
phi_7472_ = 0f;
} else {
param_207 = (_e577 + 91f);
let _e625 = hash11_f((&param_207));
let _e630 = (*pitch_1);
param_208 = ((abs(((fract(_e573) - 0.5f) - (0.22f * (_e625 - 0.5f)))) * _e630) - ((((_e596 * (0.24f + (0.14f * _e598))) * pow(max((1f - _e595), 0f), 0.6f)) * (0.5f + (0.5f * _e606))) * (0.75f + (0.5f * _e615))));
let _e633 = bmPx;
param_209 = _e633;
let _e634 = bmIn_f((&param_208), (&param_209));
phi_7472_ = _e634;
}
let _e636 = phi_7472_;
return _e636;
}
fn bmOutline_f(q_2: ptr<function, vec2<f32>>, s_2: ptr<function, f32>, ce: ptr<function, f32>, se: ptr<function, f32>) -> f32 {
var l: vec2<f32>;
let _e557 = (*s_2);
let _e559 = (*ce);
let _e560 = ((-1.103f * _e557) * _e559);
let _e561 = (*s_2);
let _e562 = (*s_2);
let _e564 = (*ce);
let _e566 = (*ce);
let _e568 = (*se);
let _e569 = (*se);
let _e572 = sqrt(((((_e561 * _e562) * _e564) * _e566) + (_e568 * _e569)));
let _e573 = (*s_2);
let _e575 = (*ce);
let _e579 = (_e572 / max(((1.346f * _e573) * _e575), (_e572 * 1.02f)));
let _e580 = (*se);
let _e582 = max(abs(_e580), 0.06f);
let _e586 = (*s_2);
let _e587 = (*ce);
let _e593 = (*q_2)[0u];
let _e596 = (*q_2)[1u];
let _e598 = vec2<f32>(abs(_e593), (_e596 / _e572));
l = _e598;
let _e600 = l[0u];
let _e606 = l[1u];
let _e611 = l[1u];
let _e614 = l[1u];
let _e623 = (*q_2)[0u];
let _e624 = (*q_2)[1u];
return min(min(((length(_e598) - 1f) * min(_e572, 1f)), max(((_e600 * sqrt((1f - (_e579 * _e579)))) - ((_e606 + (1f / _e579)) * _e579)), max((_e611 + _e579), (((_e560 - min((_e582 * 0.27f), (((_e582 * _e582) * 0.3f) / (_e586 * _e587)))) / _e572) - _e614)))), ((length(vec2<f32>(_e623, ((_e624 - _e560) / _e582))) - 0.27f) * _e582));
}
fn bmBalloon_f(q_3: ptr<function, vec2<f32>>, k_4: ptr<function, i32>, size: ptr<function, f32>, tilt: ptr<function, f32>, spin: ptr<function, f32>, lit: ptr<function, f32>) -> vec4<f32> {
var param_210: i32;
var b_1: vec2<f32>;
var one: vec2<f32>;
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
var param_223: vec2<f32>;
var param_224: f32;
var param_225: f32;
var param_226: f32;
var param_227: f32;
var param_228: f32;
var o: vec3<f32>;
var d_1: vec3<f32>;
var P: vec3<f32>;
var n_1: vec3<f32>;
var param_229: i32;
var param_230: f32;
var param_231: f32;
var param_232: f32;
var m_1: vec4<f32>;
var param_233: vec2<f32>;
var param_234: vec3<f32>;
var param_235: vec2<f32>;
var param_236: vec3<f32>;
var view: vec3<f32>;
var param_237: f32;
var param_238: f32;
var param_239: f32;
var param_240: f32;
var param_241: f32;
var param_242: f32;
var param_243: f32;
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
var phi_7460_: vec4<f32>;
var phi_1911_: bool;
var phi_7426_: f32;
var phi_1995_: bool;
var phi_7434_: bool;
var phi_7428_: f32;
var phi_7423_: bool;
var phi_7419_: i32;
var phi_2041_: bool;
var phi_7468_: bool;
var phi_7466_: f32;
var phi_7464_: bool;
var phi_7431_: bool;
var phi_7424_: f32;
var phi_7420_: bool;
var phi_7430_: bool;
var phi_7435_: f32;
var phi_7442_: f32;
var phi_7438_: vec3<f32>;
var phi_7439_: f32;
var phi_7444_: vec3<f32>;
var phi_7443_: vec3<f32>;
var phi_7449_: f32;
var local_2: bool;
var local_3: f32;
var local_4: bool;
var local_5: bool;
var local_6: f32;
var local_7: bool;
let _e614 = bmTall;
let _e615 = bmPx;
let _e616 = (*size);
let _e617 = (_e615 / _e616);
let _e618 = (*tilt);
let _e619 = cos(_e618);
let _e620 = (*tilt);
let _e621 = sin(_e620);
let _e623 = ((-1.103f * _e614) * _e619);
let _e626 = ((-1.42f - (0.24f * _e614)) * _e619);
let _e627 = (*k_4);
param_210 = _e627;
let _e628 = bmFire_f((&param_210));
let _e629 = bmDay;
let _e630 = (_e629 * vec3<f32>(0.3f, 0.2f, 0.13f));
let _e632 = (*q_3)[0u];
let _e634 = (*q_3)[1u];
b_1 = vec2<f32>(_e632, (_e634 - _e626));
let _e638 = b_1[0u];
let _e643 = b_1[1u];
let _e644 = b_1[0u];
let _e647 = vec2<f32>((abs((_e638 - 0.01f)) - 0.07f), (_e643 + (0.1f * _e644)));
one = _e647;
let _e648 = (*q_3)[1u];
phi_7460_ = vec4<f32>(0f, 0f, 0f, 0f);
if (_e648 < (_e623 + 0.1f)) {
let _e651 = b_1[1u];
let _e658 = mix(0.2f, 0.27f, clamp(((_e651 - 0.1f) / max(((_e623 - _e626) - 0.1f), 0.01f)), 0f, 1f));
let _e659 = (*q_3)[0u];
let _e667 = (_e630 * 0.9f);
param_211 = (0.006f + _e617);
param_212 = 0.003f;
param_213 = abs((abs((abs(_e659) - (_e658 * 0.62f))) - (_e658 * 0.36f)));
let _e673 = bmUp_f((&param_211), (&param_212), (&param_213));
let _e674 = b_1[1u];
param_214 = (_e623 + 0.05f);
param_215 = _e623;
let _e678 = (*q_3)[1u];
param_216 = _e678;
let _e679 = bmUp_f((&param_214), (&param_215), (&param_216));
let _e691 = one[0u];
let _e693 = one[1u];
let _e700 = (*lit);
let _e703 = (vec3<f32>(0.17f, 0.14f, 0.17f) + ((_e628 * _e700) * 0.25f));
let _e708 = b_1[1u];
param_217 = max(min((length((_e647 - vec2<f32>(0f, 0.215f))) - 0.033f), (length(vec2<f32>(_e691, max((_e693 - 0.13f), 0f))) - 0.05f)), -(_e708));
param_218 = _e617;
let _e711 = bmIn_f((&param_217), (&param_218));
let _e714 = (*q_3)[0u];
let _e715 = (_e714 * 4f);
let _e716 = (_e715 * _e715);
let _e717 = (*q_3)[0u];
let _e720 = b_1[1u];
let _e723 = b_1[1u];
let _e725 = (0.05f * _e716);
let _e730 = b_1[1u];
let _e734 = (*q_3)[0u];
let _e736 = b_1[1u];
let _e743 = (*size);
let _e750 = bmDay;
let _e753 = b_1[1u];
let _e755 = (*q_3)[0u];
param_219 = (((0.02f + _e725) - _e753) - (0.05f * abs(sin((_e755 * 22f)))));
param_220 = _e617;
let _e761 = bmIn_f((&param_219), (&param_220));
let _e767 = (*lit);
let _e770 = ((mix((_e630 * (0.85f + ((0.25f * sin(((_e734 * 150f) + (3.1415927f * floor((_e736 * 42f)))))) * clamp(((_e743 * 8f) - 1f), 0f, 1f)))), (_e750 * vec3<f32>(0.4f, 0.17f, 0.13f)), vec3(_e761)) * (0.9f + (_e714 * 1.6f))) + ((_e628 * _e767) * 0.35f));
param_221 = max(((abs(_e717) - 0.25f) - (0.18f * _e720)), max(((_e723 - 0.08f) - _e725), ((-0.12f + ((0.07f * _e716) * _e716)) - _e730)));
param_222 = _e617;
let _e775 = bmIn_f((&param_221), (&param_222));
phi_7460_ = mix(mix(mix(vec4<f32>(0f, 0f, 0f, 0f), vec4<f32>(_e667.x, _e667.y, _e667.z, 1f), vec4((((_e673 * step(0.05f, _e674)) * _e679) * min(0.85f, ((0.01f / _e617) + 0.3f))))), vec4<f32>(_e703.x, _e703.y, _e703.z, 1f), vec4(_e711)), vec4<f32>(_e770.x, _e770.y, _e770.z, 1f), vec4(_e775));
}
let _e779 = phi_7460_;
let _e780 = (*q_3);
param_223 = _e780;
param_224 = _e614;
param_225 = _e619;
param_226 = _e621;
let _e781 = bmOutline_f((&param_223), (&param_224), (&param_225), (&param_226));
param_227 = _e781;
param_228 = _e617;
let _e782 = bmIn_f((&param_227), (&param_228));
if (_e782 <= 0f) {
return _e779;
}
let _e784 = (*q_3)[0u];
let _e785 = (*q_3)[1u];
let _e788 = (*q_3)[1u];
let _e791 = vec3<f32>(_e784, ((_e785 * _e619) / _e614), (-(_e788) * _e621));
o = _e791;
let _e793 = vec3<f32>(0f, (_e621 / _e614), _e619);
d_1 = _e793;
let _e794 = dot(_e793, _e793);
let _e795 = dot(_e791, _e793);
let _e802 = sqrt(max(((_e795 * _e795) - (_e794 * (dot(_e791, _e791) - 1f))), 0f));
let _e803 = -(_e795);
let _e805 = ((_e803 - _e802) / _e794);
let _e807 = ((_e803 + _e802) / _e794);
let _e809 = (_e802 > 0f);
phi_1911_ = _e809;
if _e809 {
let _e811 = o[1u];
let _e813 = d_1[1u];
let _e815 = d_1[1u];
phi_1911_ = ((_e811 + max((_e813 * _e805), (_e815 * _e807))) >= -0.743f);
}
let _e821 = phi_1911_;
phi_7426_ = (_e803 / _e794);
if _e821 {
let _e823 = o[1u];
let _e825 = d_1[1u];
phi_7426_ = select(_e807, _e805, ((_e823 + (_e825 * _e805)) >= -0.743f));
}
let _e831 = phi_7426_;
let _e833 = o[1u];
let _e834 = (_e833 - -1.346f);
let _e836 = d_1[2u];
let _e837 = d_1[2u];
let _e840 = d_1[1u];
let _e842 = d_1[1u];
let _e844 = ((_e836 * _e837) - ((1.234f * _e840) * _e842));
let _e846 = o[2u];
let _e847 = d_1[2u];
let _e849 = (1.234f * _e834);
let _e850 = d_1[1u];
let _e852 = ((_e846 * _e847) - (_e849 * _e850));
let _e855 = o[0u];
let _e856 = o[0u];
let _e858 = o[2u];
let _e859 = o[2u];
let _e865 = ((_e852 * _e852) - (_e844 * (((_e855 * _e856) + (_e858 * _e859)) - (_e849 * _e834))));
let _e866 = (_e865 > 0f);
phi_1995_ = _e866;
if _e866 {
phi_1995_ = (abs(_e844) > 0.0001f);
}
let _e870 = phi_1995_;
phi_7431_ = false;
phi_7424_ = _e831;
phi_7420_ = _e821;
if _e870 {
phi_7434_ = false;
phi_7428_ = _e831;
phi_7423_ = _e821;
phi_7419_ = 0i;
loop {
let _e872 = phi_7434_;
let _e874 = phi_7428_;
let _e876 = phi_7423_;
let _e878 = phi_7419_;
local_5 = _e872;
local_6 = _e874;
local_7 = _e876;
if (_e878 < 2i) {
let _e886 = ((-(_e852) + (select(1f, -1f, (_e878 == 0i)) * sqrt(_e865))) / _e844);
let _e887 = o[1u];
let _e888 = d_1[1u];
let _e890 = (_e887 + (_e888 * _e886));
let _e893 = ((_e890 > -1.103f) && (_e890 < -0.739f));
phi_2041_ = _e893;
if _e893 {
phi_2041_ = ((_e886 < _e874) || !(_e876));
}
let _e898 = phi_2041_;
phi_7468_ = _e872;
phi_7466_ = _e874;
phi_7464_ = _e876;
if _e898 {
phi_7468_ = true;
phi_7466_ = _e886;
phi_7464_ = true;
}
let _e900 = phi_7468_;
let _e902 = phi_7466_;
let _e904 = phi_7464_;
local_2 = _e900;
local_3 = _e902;
local_4 = _e904;
continue;
} else {
break;
}
continuing {
let _e1248 = local_2;
phi_7434_ = _e1248;
let _e1251 = local_3;
phi_7428_ = _e1251;
let _e1254 = local_4;
phi_7423_ = _e1254;
phi_7419_ = (_e878 + 1i);
}
}
let _e1262 = local_5;
phi_7431_ = _e1262;
let _e1265 = local_6;
phi_7424_ = _e1265;
let _e1268 = local_7;
phi_7420_ = _e1268;
}
let _e907 = phi_7431_;
let _e909 = phi_7424_;
let _e911 = phi_7420_;
phi_7430_ = _e907;
if !(_e911) {
let _e913 = o[1u];
let _e914 = d_1[1u];
phi_7430_ = ((_e913 + (_e914 * _e909)) < -0.743f);
}
let _e919 = phi_7430_;
let _e921 = (_e791 + (_e793 * _e909));
P = _e921;
let _e923 = P[0u];
if _e919 {
let _e925 = P[1u];
phi_7435_ = (-1.234f * (_e925 - -1.346f));
} else {
let _e929 = P[1u];
phi_7435_ = _e929;
}
let _e931 = phi_7435_;
let _e933 = P[2u];
let _e938 = normalize(((vec3<f32>(_e923, _e931, _e933) / vec3<f32>(1f, _e614, 1f)) + vec3<f32>(0.00001f, 0.00001f, 0.00001f)));
n_1 = _e938;
let _e940 = dot(_e938, vec3<f32>(0f, _e621, _e619));
let _e943 = max(length(_e921.xz), 0.02f);
let _e944 = (*k_4);
let _e946 = table_0[_e944];
let _e949 = abs(_e940);
let _e950 = P[0u];
let _e951 = P[2u];
let _e954 = atan2(_e950, (-0.00001f - _e951));
let _e955 = (*spin);
let _e957 = ((_e954 + _e955) * _e946);
let _e958 = (_e957 * 0.15915494f);
let _e960 = (fract(_e958) - 0.5f);
let _e966 = min((((_e617 / (_e943 * max(_e949, 0.08f))) * _e946) * 0.15915494f), 0.6f);
let _e967 = (*spin);
let _e969 = (*k_4);
param_229 = _e969;
param_230 = (_e954 + _e967);
let _e971 = P[1u];
param_231 = _e971;
param_232 = _e966;
let _e972 = bmDye_f((&param_229), (&param_230), (&param_231), (&param_232));
let _e973 = (*k_4);
phi_7442_ = 0f;
phi_7438_ = _e972;
if (_e973 == 0i) {
let _e978 = P[1u];
param_233 = vec2<f32>((0.5f + (0.4f * sin(_e954))), clamp((0.5f - (_e978 * 0.62f)), 0f, 1f));
let _e983 = piece_f((&param_233));
m_1 = _e983;
let _e987 = m_1[3u];
param_234 = _e972;
let _e991 = bmGrey_f((&param_234));
let _e996 = m_1[3u];
let _e999 = bmTwo;
let _e1000 = bmBelt;
let _e1007 = floor(_e958);
let _e1016 = given.uBands[i32(((_e1007 - (floor((_e1007 / 24f)) * 24f)) * 0.66f))];
phi_7442_ = _e1016;
phi_7438_ = mix(_e972, ((_e972 * 0.25f) + ((_e983.xyz / vec3(max(_e987, 0.05f))) * (0.15f + (0.55f * _e991)))), vec3((clamp((_e996 * 1.3f), 0f, 1f) * (0.2f + (0.6f * max(_e999, _e1000))))));
}
let _e1018 = phi_7442_;
let _e1020 = phi_7438_;
let _e1022 = P[1u];
let _e1024 = (*k_4);
param_235 = vec2<f32>((_e957 * 0.89126766f), ((_e1022 * 2.6f) + (f32(_e1024) * 7f)));
let _e1029 = noise_f((&param_235));
param_236 = _e1020;
let _e1030 = bmGrey_f((&param_236));
let _e1038 = (mix(_e1020, (vec3<f32>(1.12f, 1.06f, 0.94f) * _e1030), vec3((0.16f + (0.24f * _e1029)))) * (0.86f + (0.22f * _e1029)));
let _e1039 = n_1;
let _e1040 = P[2u];
let _e1041 = P[0u];
let _e1048 = (1f - _e966);
let _e1051 = (*size);
if (_e1051 > 0.2f) {
let _e1053 = P[1u];
phi_7439_ = ((sin(((_e1053 * 34f) + (2f * _e1029))) * 0.12f) * abs(_e960));
} else {
phi_7439_ = 0f;
}
let _e1062 = phi_7439_;
n_1 = normalize(((_e1039 - ((((vec3<f32>(_e1040, 0f, -(_e1041)) / vec3(_e943)) * _e960) * 0.85f) * _e1048)) + vec3<f32>(0f, _e1062, 0f)));
let _e1067 = n_1[0u];
let _e1069 = n_1[1u];
let _e1072 = n_1[2u];
let _e1075 = n_1[1u];
let _e1077 = n_1[2u];
let _e1081 = vec3<f32>(_e1067, ((_e1069 * _e619) - (_e1072 * _e621)), -(((_e1075 * _e621) + (_e1077 * _e619))));
view = _e1081;
let _e1082 = dot(_e1081, vec3<f32>(0.89f, 0.3f, -0.24f));
param_237 = (0.43f - _e966);
param_238 = 0.5f;
param_239 = abs(_e960);
let _e1085 = bmUp_f((&param_237), (&param_238), (&param_239));
let _e1087 = given.uTexture;
let _e1091 = ((_e1085 * (0.32f + (0.4f * _e1087))) * _e1048);
let _e1092 = bmDim;
let _e1093 = bmLow;
let _e1095 = bmTop;
let _e1098 = n_1[1u];
let _e1103 = bmMist;
let _e1105 = n_1[1u];
let _e1112 = bmSun;
let _e1117 = view[0u];
let _e1125 = given.uPad;
param_240 = 0f;
param_241 = 0.45f;
param_242 = _e949;
let _e1133 = bmUp_f((&param_240), (&param_241), (&param_242));
let _e1137 = (*k_4);
let _e1140 = bmCloth;
param_243 = 0.2f;
param_244 = 1f;
param_245 = -(_e1140);
let _e1142 = bmUp_f((&param_243), (&param_244), (&param_245));
param_246 = -0.08f;
param_247 = 0.02f;
let _e1144 = P[1u];
param_248 = _e1144;
let _e1145 = bmUp_f((&param_246), (&param_247), (&param_248));
let _e1150 = P[1u];
let _e1152 = ((_e1150 * _e946) * 0.28f);
let _e1154 = (0.02f + (_e966 * 0.3f));
param_249 = (min(abs((fract(((_e958 + _e1152) * 0.5f)) - 0.5f)), abs((fract(((_e958 - _e1152) * 0.5f)) - 0.5f))) - _e1154);
param_250 = _e1154;
let _e1169 = bmIn_f((&param_249), (&param_250));
let _e1173 = (_e921 + vec3<f32>(0f, 0.8f, 0f));
let _e1174 = dot(_e1173, _e1173);
let _e1177 = exp((_e1174 * -0.95f));
let _e1178 = (*lit);
let _e1183 = clamp((_e1178 * (0.8f + ((0.5f * _e1018) * _e1018))), 0f, 1f);
param_251 = 0f;
param_252 = 0.8f;
param_253 = _e949;
let _e1190 = bmUp_f((&param_251), (&param_252), (&param_253));
phi_7444_ = ((((_e628 * ((_e1038 * 1.3f) + vec3<f32>(0.05f, 0.05f, 0.05f))) * (0.22f + (1.15f * _e1177))) * mix(0.45f, 1f, _e1190)) * (1f - (0.6f * _e1091)));
phi_7443_ = (((_e1038 * ((mix(mix(mix(_e1092, _e1093, vec3<f32>(0.3f, 0.3f, 0.3f)), ((_e1095 * 0.85f) + vec3<f32>(0.12f, 0.12f, 0.12f)), vec3((0.5f + (0.5f * _e1098)))), (_e1103 * 0.8f), vec3((0.5f * clamp(-(_e1105), 0f, 1f)))) * 0.6f) + ((_e1112 * (vec3((1.1f * clamp((_e1082 + 0.05f), 0f, 1f))) + (vec3<f32>(0.22f, 0.18f, 0.12f) * clamp((0.6f + _e1117), 0f, 1f)))) * (1f + (0.2f * _e1125))))) * ((1f - (0.55f * _e1091)) * mix(0.62f, 1f, _e1133))) * (1f - ((0.55f * clamp(((max(select(0f, 1f, (_e1137 == 2i)), _e1142) * _e1145) * (1f - (_e966 * 1.4f))), 0f, 1f)) * _e1169)));
if ((_e940 > 0.02f) && _e911) {
let _e1196 = bmDim;
let _e1198 = bmLow;
let _e1200 = view[0u];
phi_7444_ = ((_e628 * (_e1038 + vec3<f32>(0.2f, 0.2f, 0.2f))) * (0.25f + (1.1f * _e1177)));
phi_7443_ = ((_e1038 * mix((_e1196 * 0.1f), (_e1198 * 0.26f), vec3(clamp((0.3f + (0.5f * _e1200)), 0f, 1f)))) * (1f - (0.5f * _e1091)));
}
let _e1216 = phi_7444_;
let _e1218 = phi_7443_;
if _e919 {
let _e1228 = P[1u];
param_254 = 0.05f;
param_255 = 0.03f;
param_256 = (_e1228 - -1.103f);
let _e1230 = bmUp_f((&param_254), (&param_255), (&param_256));
phi_7449_ = (_e1230 * 0.75f);
} else {
phi_7449_ = 0f;
}
let _e1233 = phi_7449_;
let _e1235 = mix(((_e1218 * (1f - (0.4f * _e1183))) + (_e1216 * _e1183)), (_e630 * (0.6f + (0.5f * clamp(_e1082, 0f, 1f)))), vec3(_e1233));
return mix(_e779, vec4<f32>(_e1235.x, _e1235.y, _e1235.z, 1f), vec4(_e782));
}
fn bmOver_f(p_6: ptr<function, vec2<f32>>) -> vec3<f32> {
var sun: vec2<f32>;
var whoR: vec3<f32>;
var param_257: i32;
var at_2: vec2<f32>;
var g: vec2<f32>;
var q_4: vec2<f32>;
var param_258: f32;
var param_259: vec2<f32>;
var param_260: f32;
var param_261: f32;
var param_262: f32;
var param_263: i32;
var b_2: vec4<f32>;
var param_264: vec2<f32>;
var param_265: i32;
var param_266: f32;
var param_267: f32;
var param_268: f32;
var param_269: f32;
var param_270: f32;
var param_271: f32;
var param_272: f32;
var param_273: vec2<f32>;
var param_274: vec2<f32>;
var param_275: vec2<f32>;
var param_276: f32;
var param_277: f32;
var param_278: f32;
var param_279: f32;
var param_280: f32;
var param_281: vec2<f32>;
var param_282: f32;
var param_283: f32;
var param_284: f32;
var param_285: vec2<f32>;
var param_286: vec2<f32>;
var param_287: f32;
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
var param_300: f32;
var param_301: vec2<f32>;
var param_302: f32;
var param_303: f32;
var param_304: f32;
var param_305: f32;
var param_306: vec2<f32>;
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
var param_318: vec2<f32>;
var param_319: vec2<f32>;
var b_3: vec2<f32>;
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
var param_334: vec2<f32>;
var param_335: vec2<f32>;
var param_336: f32;
var param_337: f32;
var param_338: f32;
var param_339: f32;
var param_340: f32;
var param_341: f32;
var param_342: f32;
var param_343: f32;
var param_344: f32;
var param_345: f32;
var param_346: f32;
var param_347: f32;
var param_348: f32;
var param_349: vec2<f32>;
var param_350: f32;
var param_351: f32;
var param_352: f32;
var param_353: f32;
var param_354: f32;
var param_355: f32;
var param_356: f32;
var param_357: f32;
var param_358: f32;
var param_359: f32;
var param_360: vec2<f32>;
var param_361: vec2<f32>;
var mp: vec2<f32>;
var param_362: f32;
var param_363: f32;
var param_364: f32;
var param_365: f32;
var param_366: f32;
var param_367: f32;
var at_3: vec2<f32>;
var param_368: i32;
var q_5: vec2<f32>;
var param_369: vec2<f32>;
var param_370: f32;
var param_371: f32;
var param_372: f32;
var param_373: f32;
var param_374: f32;
var param_375: f32;
var param_376: i32;
var param_377: f32;
var param_378: f32;
var param_379: f32;
var param_380: i32;
var param_381: i32;
var param_382: vec2<f32>;
var param_383: f32;
var param_384: f32;
var param_385: f32;
var param_386: f32;
var param_387: f32;
var param_388: f32;
var phi_7527_: vec3<f32>;
var phi_7515_: f32;
var phi_7475_: vec2<f32>;
var phi_7474_: i32;
var phi_7473_: i32;
var phi_7582_: f32;
var phi_7584_: vec2<f32>;
var phi_7586_: vec2<f32>;
var phi_7588_: f32;
var phi_7589_: f32;
var phi_7592_: f32;
var phi_7593_: f32;
var phi_3127_: bool;
var phi_7631_: vec2<f32>;
var phi_7604_: i32;
var phi_7616_: f32;
var local_8: i32;
var local_9: i32;
var local_10: i32;
var local_11: vec2<f32>;
var local_12: i32;
var local_13: i32;
var phi_7476_: f32;
var phi_7495_: vec3<f32>;
var phi_7479_: f32;
var phi_7494_: vec3<f32>;
var phi_7478_: f32;
var phi_7477_: i32;
var phi_3347_: bool;
var phi_7539_: f32;
var phi_7538_: f32;
var phi_7537_: f32;
var phi_7536_: f32;
var phi_7535_: f32;
var phi_7542_: f32;
var phi_7543_: f32;
var phi_7558_: f32;
var phi_7553_: vec3<f32>;
var phi_3920_: bool;
var phi_3926_: bool;
var phi_7549_: f32;
var phi_7576_: vec3<f32>;
var phi_7575_: vec3<f32>;
var phi_7574_: f32;
var phi_7573_: f32;
var phi_7642_: vec3<f32>;
var phi_7640_: f32;
var phi_7484_: vec3<f32>;
var phi_7483_: vec3<f32>;
var phi_4330_: bool;
var phi_7485_: vec3<f32>;
var phi_7480_: i32;
var phi_7531_: f32;
var local_14: vec3<f32>;
var phi_7487_: vec3<f32>;
var phi_4627_: bool;
var phi_7506_: vec3<f32>;
var local_15: f32;
var local_16: vec3<f32>;
var local_17: f32;
var local_18: vec3<f32>;
var local_19: vec3<f32>;
var local_20: f32;
var local_21: vec2<f32>;
var local_22: i32;
var local_23: vec3<f32>;
let _e704 = bmStand;
let _e707 = bmStand;
let _e708 = (select(0.22f, 0.15f, (_e704 < 0f)) * _e707);
let _e709 = (-0.075f + _e708);
let _e710 = bmMany;
let _e712 = max(-(_e710), 0f);
let _e713 = bmMany;
let _e714 = max(_e713, 0f);
let _e715 = bmHour;
let _e717 = max(-(_e715), 0f);
let _e719 = bmHour;
let _e723 = vec2<f32>(0.6f, ((_e708 + 0.009999998f) + (0.17f * max(_e719, 0f))));
sun = _e723;
let _e724 = bmLow;
let _e725 = bmMist;
let _e726 = mix(_e724, _e725, vec3<f32>(0.35f, 0.35f, 0.35f));
let _e727 = bmTall;
whoR = vec3<f32>(1f, 1f, 1f);
phi_7527_ = vec3<f32>(0f, 0f, 0f);
phi_7515_ = 1f;
phi_7475_ = vec2<f32>(0f, 0f);
phi_7474_ = -1i;
phi_7473_ = 0i;
loop {
let _e729 = phi_7527_;
let _e731 = phi_7515_;
let _e733 = phi_7475_;
let _e735 = phi_7474_;
let _e737 = phi_7473_;
local_8 = _e735;
local_9 = _e735;
local_10 = _e735;
local_11 = _e733;
local_12 = _e735;
local_13 = _e735;
local_17 = _e731;
local_18 = _e729;
if (_e737 < 5i) {
let _e739 = f32(_e737);
param_257 = _e737;
let _e740 = bmLv_f((&param_257));
let _e742 = given.uTime;
let _e746 = sin(((_e742 * 0.33f) - (_e739 * 1.2f)));
let _e752 = sin(((_e742 * (0.21f + (0.03f * _e739))) + (_e739 * 2.1f)));
let _e753 = (_e737 == 0i);
let _e756 = table_1[_e737][2u];
if _e753 {
phi_7582_ = 0.66f;
} else {
let _e759 = table_1[_e737][2u];
phi_7582_ = (0.6f + (0.09f / _e759));
}
let _e763 = phi_7582_;
let _e770 = ((_e756 * mix(mix(1f, _e763, _e714), select(0.5f, 0.82f, _e753), _e712)) * (1f + (0.035f * _e740)));
let _e772 = table_1[_e737];
if _e753 {
phi_7584_ = vec2<f32>(-0.09f, 0.03f);
} else {
let _e775 = table_1[_e737];
phi_7584_ = (vec2<f32>(0.2f, 0.15f) * _e775.xy);
}
let _e779 = phi_7584_;
if _e753 {
phi_7586_ = vec2<f32>(0.41f, -0.05f);
} else {
phi_7586_ = vec2<f32>(select(1.5f, 0.24f, (_e737 < 2i)), -0.06f);
}
let _e786 = phi_7586_;
at_2 = ((_e772.xy + (_e779 * _e714)) + (_e786 * _e712));
if _e753 {
phi_7589_ = ((0.1f * _e740) + (0.02f * _e752));
} else {
if (_e737 == 4i) {
phi_7588_ = 0f;
} else {
phi_7588_ = ((0.7f * _e740) - 0.18f);
}
let _e797 = phi_7588_;
phi_7589_ = ((0.1f * _e752) + _e797);
}
let _e800 = phi_7589_;
let _e806 = at_2[1u];
at_2[1u] = (_e806 + ((_e770 * _e800) + (_e708 * select(0.35f, 0.14f, _e753))));
let _e814 = given.uPhrase;
let _e819 = at_2[0u];
at_2[0u] = (_e819 + ((_e770 * 0.1f) * (sin(((_e742 * 0.07f) + (_e739 * 1.7f))) + (_e814 * _e746))));
let _e822 = given.uEnergy;
let _e830 = given.uCue;
if _e753 {
let _e834 = given.uMic;
let _e837 = given.uHits;
phi_7592_ = (0.35f * (_e834 + _e837));
} else {
phi_7592_ = 0f;
}
let _e842 = phi_7592_;
let _e848 = given.uOwn[7i];
let _e853 = clamp(((((((_e740 * (0.5f + (0.7f * _e822))) * select(1f, 1.4f, (_e737 == 4i))) + (0.7f * _e830)) + _e842) + (0.16f * _e717)) + (0.75f * clamp(-(_e848), 0f, 1f))), 0f, 1f);
if _e753 {
phi_7593_ = 0.5f;
} else {
let _e854 = at_2[1u];
phi_7593_ = (0.2f + (0.25f * (_e854 - _e709)));
}
let _e859 = phi_7593_;
let _e860 = bmStand;
let _e864 = clamp((_e859 - (_e860 * select(0.45f, 0.6f, _e753))), -0.75f, 1f);
let _e865 = cos(_e864);
let _e866 = (*p_6);
let _e867 = at_2;
let _e870 = ((_e866 - _e867) / vec2(_e770));
g = _e870;
param_258 = ((0.02f + (0.07f * _e814)) * _e746);
let _e874 = rot_f((&param_258));
let _e875 = (_e874 * _e870);
q_4 = _e875;
let _e877 = q_4[0u];
let _e881 = q_4[1u];
let _e889 = (_e735 < 0i);
phi_3127_ = _e889;
if _e889 {
param_259 = _e875;
param_260 = _e727;
param_261 = _e865;
param_262 = sin(_e864);
let _e891 = bmOutline_f((&param_259), (&param_260), (&param_261), (&param_262));
let _e893 = bmPx;
phi_3127_ = (min(_e891, max((abs(_e877) - 0.28f), (abs((_e881 - (_e865 * ((-1.2f * _e727) - 0.3f)))) - 0.55f))) < ((1.5f * _e893) / _e770));
}
let _e898 = phi_3127_;
phi_7631_ = _e733;
phi_7604_ = _e735;
if _e898 {
whoR = vec3<f32>(_e770, _e864, _e853);
phi_7631_ = _e875;
phi_7604_ = _e737;
}
let _e901 = phi_7631_;
let _e903 = phi_7604_;
let _e907 = given.uHits;
let _e915 = ((_e870 + vec2<f32>(0f, (((1.1f * _e727) * _e865) - (0.12f * _e907)))) * vec2<f32>(9f, (6f - (2.5f * _e907))));
let _e919 = select(0f, 1f, ((_e903 < 0i) || (_e903 == _e737)));
let _e926 = g[1u];
let _e930 = (((_e919 * _e853) * select(0.28f, 0.08f, _e753)) * exp(((-0.4f * dot(_e870, _e870)) - (0.5f * _e926))));
param_263 = _e737;
let _e932 = bmFire_f((&param_263));
local_21 = _e901;
local_22 = _e903;
if _e753 {
phi_7616_ = _e907;
} else {
phi_7616_ = 0f;
}
let _e940 = phi_7616_;
local_19 = (_e729 + ((_e932 * (_e731 * _e930)) + (((vec3<f32>(0.6f, 0.5f, 0.3f) * _e919) * exp(-(dot(_e915, _e915)))) * max(_e853, _e940))));
local_20 = (_e731 * (1f - _e930));
continue;
} else {
break;
}
continuing {
let _e1844 = local_19;
phi_7527_ = _e1844;
let _e1847 = local_20;
phi_7515_ = _e1847;
let _e1850 = local_21;
phi_7475_ = _e1850;
let _e1853 = local_22;
phi_7474_ = _e1853;
phi_7473_ = (_e737 + 1i);
}
}
let _e949 = local_8;
phi_7495_ = vec3<f32>(0f, 0f, 0f);
phi_7479_ = 1f;
if (_e949 >= 0i) {
let _e952 = local_9;
let _e953 = (_e952 == 0i);
let _e955 = local_10;
let _e960 = given.uLoop;
let _e966 = given.uTime;
let _e972 = local_11;
param_264 = _e972;
let _e974 = local_12;
param_265 = _e974;
let _e976 = whoR[0u];
param_266 = _e976;
let _e978 = whoR[1u];
param_267 = _e978;
param_268 = (((0.3f * f32(_e955)) + (select(0f, 0.25f, _e953) * sin((6.2831855f * _e960)))) + (0.15f * sin((_e966 * 0.03f))));
let _e980 = whoR[2u];
param_269 = _e980;
let _e981 = bmBalloon_f((&param_264), (&param_265), (&param_266), (&param_267), (&param_268), (&param_269));
b_2 = _e981;
if _e953 {
phi_7476_ = 0f;
} else {
let _e983 = local_13;
let _e986 = table_1[_e983][2u];
param_270 = 0.12f;
param_271 = 0.028f;
param_272 = (_e986 + (0.04f * _e714));
let _e989 = bmUp_f((&param_270), (&param_271), (&param_272));
let _e992 = given.uSpace;
phi_7476_ = (mix(0.1f, 0.48f, _e989) * (0.6f + (0.4f * _e992)));
}
let _e997 = phi_7476_;
let _e1000 = b_2[3u];
let _e1004 = b_2[3u];
phi_7495_ = mix(_e981.xyz, (_e726 * _e1000), vec3(_e997));
phi_7479_ = (1f - _e1004);
}
let _e1007 = phi_7495_;
let _e1009 = phi_7479_;
let _e1011 = given.uTime;
let _e1014 = given.uTravel;
let _e1017 = sin(((_e1011 * 0.00013f) + (_e1014 * 0.0002f)));
let _e1020 = (*p_6)[0u];
let _e1022 = sun[0u];
let _e1024 = abs((_e1020 - _e1022));
let _e1027 = exp((_e1024 * -1.5f));
let _e1028 = bmAir;
let _e1030 = max(-(_e1028), 0f);
let _e1031 = bmAir;
let _e1032 = max(_e1031, 0f);
phi_7494_ = _e1007;
phi_7478_ = _e1009;
phi_7477_ = 4i;
loop {
let _e1034 = phi_7494_;
let _e1036 = phi_7478_;
let _e1038 = phi_7477_;
local_15 = _e1036;
local_16 = _e1034;
let _e1041 = ((_e1038 >= 0i) && (_e1036 > 0.02f));
phi_3347_ = _e1041;
if _e1041 {
let _e1043 = (*p_6)[1u];
phi_3347_ = (_e1043 < (_e708 + 0.004999995f));
}
let _e1047 = phi_3347_;
if _e1047 {
let _e1048 = f32(_e1038);
let _e1049 = (_e1048 * 0.25f);
let _e1054 = mix(0.22f, 1.45f, (((_e1049 * _e1049) * 0.6f) + (_e1048 * 0.1f)));
let _e1057 = mix((_e708 + -0.093f), -0.455f, pow(_e1049, 1.35f));
let _e1059 = (*p_6)[1u];
let _e1061 = ((_e1059 - _e1057) / _e1054);
if (_e1061 > 0.19f) {
phi_7642_ = _e1034;
phi_7640_ = _e1036;
continue;
}
let _e1063 = (*p_6)[0u];
let _e1072 = vec2<f32>(((((_e1063 / _e1054) * 1.7f) + ((30f * _e1017) * (1f + _e1048))) + (_e1048 * 5.3f)), (_e1061 * 4f));
param_273 = (_e1072 * vec2<f32>(1f, 0.6f));
let _e1074 = noise_f((&param_273));
param_274 = ((_e1072 * 2.7f) + vec2<f32>(0f, (_e1011 * 0.01f)));
let _e1079 = noise_f((&param_274));
param_275 = ((_e1072 * vec2<f32>(7f, 8f)) + vec2<f32>(3f, 3f));
let _e1082 = noise_f((&param_275));
let _e1083 = mix(0.004f, 0.035f, _e1074);
let _e1094 = given.uDrone;
let _e1098 = (((((((_e1074 - 0.45f) * 0.075f) + ((_e1079 - 0.5f) * 0.04f)) + ((_e1082 - 0.5f) * 0.012f)) + 0.0045f) + (0.018f * _e1094)) + (0.085f * _e1032));
param_276 = (_e1098 - 0.15f);
param_277 = _e1098;
param_278 = _e1061;
let _e1100 = bmUp_f((&param_276), (&param_277), (&param_278));
let _e1103 = given.uOwn[6i];
let _e1104 = (_e1103 > 0f);
phi_7539_ = _e1083;
phi_7538_ = _e1098;
phi_7537_ = _e1082;
phi_7536_ = _e1079;
phi_7535_ = _e1100;
if _e1104 {
let _e1105 = (*p_6)[0u];
param_279 = ((((_e1105 / _e1054) * 1.3f) + (_e1048 * 3.1f)) + (_e1017 * 6f));
let _e1112 = bmN1_f((&param_279));
let _e1115 = (*p_6)[0u];
param_280 = (((_e1115 / _e1054) * 3.4f) + _e1048);
let _e1119 = bmN1_f((&param_280));
let _e1127 = clamp(_e1103, 0f, 1f);
let _e1128 = mix(_e1098, (((((_e1112 - 0.4f) * 0.1f) + ((_e1119 - 0.5f) * 0.03f)) + (0.012f * _e1094)) + (0.06f * _e1032)), _e1127);
let _e1129 = bmPx;
let _e1133 = (*p_6)[0u];
param_281 = vec2<f32>(((_e1133 / _e1054) * 2f), _e1048);
let _e1137 = noise_f((&param_281));
param_282 = ((_e1128 - (0.16f * _e1137)) - 0.03f);
param_283 = _e1128;
param_284 = _e1061;
let _e1141 = bmUp_f((&param_282), (&param_283), (&param_284));
let _e1143 = (*p_6)[0u];
param_285 = vec2<f32>((((_e1143 / _e1054) * 4f) + (_e1061 * 22f)), ((_e1061 * 9f) + _e1048));
let _e1151 = noise_f((&param_285));
let _e1154 = (*p_6)[0u];
let _e1157 = (*p_6);
param_286 = (_e1157 * 5f);
let _e1159 = noise_f((&param_286));
phi_7539_ = mix(_e1083, ((1.5f * _e1129) / _e1054), _e1127);
phi_7538_ = _e1128;
phi_7537_ = mix(_e1082, (0.5f + (0.2f * sin((((_e1061 * 330f) + (_e1154 * 12f)) + (5f * _e1159))))), _e1127);
phi_7536_ = mix(_e1079, _e1151, _e1127);
phi_7535_ = mix(_e1100, _e1141, _e1127);
}
let _e1167 = phi_7539_;
let _e1169 = phi_7538_;
let _e1171 = phi_7537_;
let _e1173 = phi_7536_;
let _e1175 = phi_7535_;
let _e1176 = bmDim;
let _e1177 = bmMist;
let _e1191 = bmSun;
let _e1195 = given.uPad;
param_287 = (_e1169 + _e1167);
param_288 = (_e1169 - (_e1167 * 2f));
param_289 = _e1061;
let _e1204 = bmUp_f((&param_287), (&param_288), (&param_289));
param_290 = 0.3f;
param_291 = 0.8f;
param_292 = _e1074;
let _e1205 = bmUp_f((&param_290), (&param_291), (&param_292));
let _e1207 = clamp(_e1103, 0f, 1f);
let _e1213 = clamp(-(_e1103), 0f, 1f);
let _e1223 = ((_e1204 * mix(0.985f, (0.3f * _e1205), (_e1030 * (1f - _e1207)))) * (1f - ((_e1213 * (1f - (0.9f * _e1032))) * (0.97f - ((_e1048 * 0.055f) * step(0.5f, _e1074))))));
let _e1226 = (_e1034 + (mix(mix(_e1176, _e1177, vec3(clamp((((0.28f + (0.55f * _e1175)) + (0.65f * (((_e1173 * 0.6f) + (_e1171 * 0.4f)) - 0.5f))) + (0.22f * _e1027)), 0f, 1f))), _e1191, vec3((((0.45f * _e1027) * _e1175) * (0.7f + (0.5f * _e1195))))) * (_e1036 * _e1223)));
let _e1228 = (_e1036 * (1f - _e1223));
if (_e1061 < -0.12f) {
phi_7642_ = _e1226;
phi_7640_ = _e1228;
continue;
}
let _e1230 = (*p_6)[0u];
let _e1231 = (_e1230 / _e1054);
param_293 = ((_e1231 * 9f) + (_e1048 * 11f));
let _e1235 = bmN1_f((&param_293));
param_294 = ((_e1231 * 37f) + _e1048);
let _e1240 = bmN1_f((&param_294));
param_295 = ((_e1231 * 2f) + (_e1048 * 3.7f));
let _e1246 = bmN1_f((&param_295));
param_296 = 0.5f;
param_297 = 0.9f;
param_298 = _e1246;
let _e1247 = bmUp_f((&param_296), (&param_297), (&param_298));
let _e1251 = bmPx;
param_299 = (_e1061 - (((-0.02f + (0.03f * _e1235)) + (0.016f * _e1240)) + (0.04f * _e1247)));
param_300 = (_e1251 / _e1054);
let _e1253 = bmIn_f((&param_299), (&param_300));
if (_e1103 > 0.5f) {
phi_7542_ = 0f;
} else {
let _e1255 = (*p_6)[0u];
let _e1258 = (*p_6)[1u];
param_301 = vec2<f32>((_e1255 + (_e1048 * 0.37f)), _e1258);
param_302 = (_e1057 - (0.02f * _e1054));
param_303 = (0.028f * _e1054);
param_304 = ((0.155f * _e1054) * (1f - _e1213));
param_305 = (_e1048 + 2f);
let _e1267 = bmPoplars_f((&param_301), (&param_302), (&param_303), (&param_304), (&param_305));
phi_7542_ = _e1267;
}
let _e1269 = phi_7542_;
let _e1270 = max(_e1253, _e1269);
phi_7543_ = _e1270;
if _e1104 {
let _e1271 = (*p_6)[0u];
let _e1274 = (*p_6)[1u];
param_306 = vec2<f32>((_e1271 + (_e1048 * 0.37f)), _e1274);
param_307 = (_e1057 - (0.02f * _e1054));
param_308 = (0.075f * _e1054);
param_309 = ((0.24f * _e1054) * _e1207);
param_310 = (_e1048 + 2f);
let _e1282 = bmNeedles_f((&param_306), (&param_307), (&param_308), (&param_309), (&param_310));
phi_7543_ = max(_e1270, _e1282);
}
let _e1285 = phi_7543_;
phi_7558_ = _e1285;
if (_e1103 < 0f) {
param_311 = ((_e1231 * 1.1f) + (_e1048 * 7.7f));
let _e1294 = bmN1_f((&param_311));
param_312 = 0.6f;
param_313 = 0.95f;
param_314 = _e1294;
let _e1295 = bmUp_f((&param_312), (&param_313), (&param_314));
param_315 = (_e1231 * 23f);
let _e1298 = bmN1_f((&param_315));
let _e1303 = bmPx;
param_316 = ((_e1061 + 0.012f) - (((0.06f * _e1213) * _e1295) * (0.6f + (0.4f * _e1298))));
param_317 = (_e1303 / _e1054);
let _e1305 = bmIn_f((&param_316), (&param_317));
phi_7558_ = max((_e1285 * (1f - _e1213)), (_e1305 * step(_e1048, 2.5f)));
}
let _e1310 = phi_7558_;
let _e1311 = bmDark;
let _e1312 = bmDim;
let _e1314 = bmDark;
let _e1318 = bmSun;
let _e1323 = mix(mix(mix(_e1311, _e1312, vec3<f32>(0.8f, 0.8f, 0.8f)), _e1314, vec3(pow(_e1049, 0.8f))), _e1318, vec3(((0.3f * _e1027) * (1f - _e1049))));
phi_7553_ = _e1323;
if _e1104 {
let _e1324 = (*p_6)[0u];
let _e1326 = (*p_6)[1u];
param_318 = (vec2<f32>((_e1324 * 40f), (_e1326 * 190f)) / vec2(_e1054));
let _e1331 = noise_f((&param_318));
let _e1335 = (*p_6);
param_319 = (_e1335 * 14f);
let _e1337 = noise_f((&param_319));
phi_7553_ = (_e1323 * (1f + (_e1207 * (((0.5f * _e1331) - 0.25f) + (0.13f * sin(((_e1061 * 240f) + (3f * _e1337))))))));
}
let _e1347 = phi_7553_;
let _e1348 = (_e1038 == 2i);
phi_3920_ = _e1348;
if _e1348 {
phi_3920_ = (_e1103 >= -0.5f);
}
let _e1351 = phi_3920_;
phi_3926_ = _e1351;
if _e1351 {
phi_3926_ = (_e1103 <= 0.5f);
}
let _e1354 = phi_3926_;
phi_7576_ = _e1226;
phi_7575_ = _e1347;
phi_7574_ = _e1228;
phi_7573_ = _e1310;
if _e1354 {
let _e1355 = (*p_6)[0u];
let _e1357 = (*p_6)[1u];
b_3 = vec2<f32>((_e1355 - 0.325f), ((_e1357 - _e1057) + (0.02f * _e1054)));
let _e1363 = b_3[0u];
let _e1365 = abs((_e1363 + 0.034f));
let _e1368 = b_3[1u];
let _e1370 = b_3[1u];
let _e1376 = b_3[0u];
let _e1377 = b_3[0u];
let _e1379 = b_3[1u];
let _e1381 = b_3[1u];
let _e1390 = given.uKeys;
let _e1394 = (clamp((exp((-1000f * ((_e1365 * _e1365) + ((_e1368 - 0.022f) * (_e1370 - 0.022f))))) + exp((-1000f * ((_e1376 * _e1377) + ((_e1379 - 0.07f) * (_e1381 - 0.07f)))))), 0f, 1f) * clamp((_e1390 + (0.5f * _e717)), 0f, 1f));
let _e1395 = b_3[0u];
let _e1397 = b_3[1u];
if (_e1397 > 0.085f) {
let _e1399 = b_3[1u];
phi_7549_ = (0.28f * (0.135f - _e1399));
} else {
phi_7549_ = 0.0105f;
}
let _e1403 = phi_7549_;
let _e1405 = b_3[1u];
let _e1408 = bmLow;
let _e1409 = b_3[0u];
let _e1412 = b_3[1u];
param_320 = max((abs(_e1409) - 0.004f), (abs((_e1412 - 0.07f)) - 0.009f));
let _e1417 = bmPx;
param_321 = _e1417;
let _e1418 = bmIn_f((&param_320), (&param_321));
let _e1423 = b_3[1u];
param_322 = min(max((abs(_e1395) - _e1403), (_e1405 - 0.135f)), max((_e1365 - 0.03f), ((_e1423 - 0.034f) - (0.018f * clamp((1f - (_e1365 * 20f)), 0f, 1f)))));
let _e1432 = bmPx;
param_323 = _e1432;
let _e1433 = bmIn_f((&param_322), (&param_323));
phi_7576_ = (_e1226 + (vec3<f32>(1f, 0.76f, 0.42f) * (_e1228 * _e1394)));
phi_7575_ = mix(_e1347, _e1408, vec3((0.5f * _e1418)));
phi_7574_ = (_e1228 * (1f - _e1394));
phi_7573_ = max(_e1310, _e1433);
}
let _e1441 = phi_7576_;
let _e1443 = phi_7575_;
let _e1445 = phi_7574_;
let _e1447 = phi_7573_;
param_324 = -0.03f;
param_325 = 0.06f;
param_326 = _e1061;
let _e1448 = bmUp_f((&param_324), (&param_325), (&param_326));
let _e1451 = (_e1447 * (0.25f + (0.75f * _e1448)));
phi_7642_ = (_e1441 + (_e1443 * (_e1445 * _e1451)));
phi_7640_ = (_e1445 * (1f - _e1451));
continue;
} else {
break;
}
continuing {
let _e1458 = phi_7642_;
let _e1460 = phi_7640_;
phi_7494_ = _e1458;
phi_7478_ = _e1460;
phi_7477_ = (_e1038 - 1i);
}
}
let _e1462 = bmMist;
let _e1463 = bmDim;
let _e1464 = mix(_e1462, _e1463, vec3<f32>(0.35f, 0.35f, 0.35f));
let _e1466 = (*p_6)[1u];
if (_e1466 > _e709) {
let _e1468 = (*p_6)[1u];
let _e1469 = (_e1468 - _e709);
let _e1470 = (*p_6);
let _e1473 = length(((_e1470 - _e723) * vec2<f32>(0.75f, 1f)));
let _e1474 = (*p_6)[0u];
param_327 = ((_e1474 * 1.6f) + 20f);
let _e1477 = bmN1_f((&param_327));
param_328 = 1.1f;
param_329 = -0.4f;
let _e1480 = (*p_6)[0u];
param_330 = _e1480;
let _e1481 = bmUp_f((&param_328), (&param_329), (&param_330));
let _e1484 = (*p_6)[0u];
let _e1489 = (*p_6)[0u];
let _e1492 = vec2<f32>(((_e1484 * 1.3f) + (_e1011 * 0.004f)), ((_e1469 * 7f) - (_e1489 * 0.5f)));
let _e1493 = bmLow;
let _e1494 = bmTop;
let _e1495 = sun[0u];
let _e1496 = (*p_6)[0u];
param_331 = -0.06f;
param_332 = 0.58f;
param_333 = (_e1469 + (0.1f * (_e1495 - _e1496)));
let _e1500 = bmUp_f((&param_331), (&param_332), (&param_333));
param_334 = (_e1492 * 3f);
let _e1504 = noise_f((&param_334));
param_335 = (_e1492 + vec2((0.4f * _e1504)));
let _e1508 = noise_f((&param_335));
param_336 = 0.46f;
param_337 = 0.78f;
param_338 = _e1508;
let _e1509 = bmUp_f((&param_336), (&param_337), (&param_338));
param_339 = 0.04f;
param_340 = 0.2f;
param_341 = _e1469;
let _e1511 = bmUp_f((&param_339), (&param_340), (&param_341));
let _e1515 = bmSun;
let _e1517 = given.uPad;
let _e1530 = bmSun;
let _e1533 = (*p_6);
param_342 = (length((_e1533 - _e723)) - 0.029f);
param_343 = 0.0015f;
let _e1537 = bmIn_f((&param_342), (&param_343));
let _e1541 = bmMist;
let _e1542 = bmTop;
let _e1543 = bmDim;
let _e1546 = bmLow;
param_344 = -0.03f;
param_345 = 0.05f;
param_346 = _e1469;
let _e1551 = bmUp_f((&param_344), (&param_345), (&param_346));
param_347 = (_e1469 - (0.012f + ((0.06f * (_e1477 - 0.2f)) * _e1481)));
let _e1555 = bmPx;
param_348 = _e1555;
let _e1556 = bmIn_f((&param_347), (&param_348));
phi_7483_ = mix(mix(mix(mix(mix(_e1493, _e1494, vec3(_e1500)), _e726, vec3(((0.42f * _e1509) * _e1511))), _e1515, vec3((((0.45f + (0.25f * _e1517)) * exp((_e1473 * -3.4f))) + (0.5f * exp((_e1473 * -13f)))))), min((_e1530 + vec3<f32>(0.08f, 0.08f, 0.08f)), vec3<f32>(1f, 1f, 1f)), vec3((_e1537 * 0.95f))), mix(_e1541, mix((mix(_e1542, _e1543, vec3<f32>(0.5f, 0.5f, 0.5f)) * 0.82f), _e1546, vec3((0.24f + (0.4f * _e1027)))), vec3(_e1551)), vec3(_e1556));
} else {
phi_7484_ = _e1464;
if (_e1030 > 0f) {
let _e1560 = (*p_6)[1u];
let _e1562 = ((_e709 - _e1560) + 0.05f);
let _e1564 = (*p_6)[0u];
param_349 = vec2<f32>((((_e1564 * (0.5f / _e1562)) * 0.8f) + 3.3f), ((0.65f / _e1562) + 7f));
bmFields_f((&param_349));
let _e1571 = bmId;
param_350 = _e1571;
let _e1572 = bmCrop_f((&param_350));
let _e1573 = bmDay;
let _e1575 = bmDark;
param_351 = (0.02f + (0.003f / _e1562));
param_352 = 0.01f;
let _e1578 = bmEdge;
param_353 = _e1578;
let _e1579 = bmUp_f((&param_351), (&param_352), (&param_353));
let _e1583 = bmLow;
param_354 = 0f;
param_355 = 0.8f;
param_356 = _e1030;
let _e1590 = bmUp_f((&param_354), (&param_355), (&param_356));
let _e1591 = (*p_6)[1u];
param_357 = 0f;
param_358 = 0.02f;
param_359 = (_e709 - _e1591);
let _e1593 = bmUp_f((&param_357), (&param_358), (&param_359));
phi_7484_ = mix(_e1464, mix((_e1583 * 0.85f), mix((_e1572 * _e1573), _e1575, vec3((0.8f * _e1579))), vec3(exp((-0.05f / _e1562)))), vec3((_e1590 * _e1593)));
}
let _e1598 = phi_7484_;
phi_7483_ = _e1598;
}
let _e1600 = phi_7483_;
let _e1603 = given.uOwn[6i];
let _e1604 = (_e1603 < 0f);
phi_4330_ = _e1604;
if _e1604 {
let _e1605 = (*p_6)[1u];
phi_4330_ = (_e1605 < _e709);
}
let _e1608 = phi_4330_;
phi_7487_ = _e1600;
if _e1608 {
let _e1609 = (*p_6)[1u];
let _e1610 = (_e709 - _e1609);
let _e1611 = (_e1610 + 0.012f);
let _e1612 = (0.06f / _e1611);
let _e1613 = (*p_6)[0u];
param_360 = vec2<f32>(((_e1613 * _e1612) * 14f), ((3.6f / _e1611) + (_e1011 * 0.25f)));
let _e1620 = noise_f((&param_360));
let _e1622 = (*p_6)[0u];
param_361 = vec2<f32>(((_e1622 * _e1612) * 40f), ((9f / _e1611) - (_e1011 * 0.3f)));
let _e1629 = noise_f((&param_361));
let _e1631 = ((_e1620 * 0.6f) + (_e1629 * 0.4f));
let _e1632 = (_e1631 - 0.5f);
let _e1633 = (*p_6)[0u];
let _e1641 = (*p_6)[1u];
let _e1647 = vec2<f32>((_e1633 + ((_e1632 * 0.05f) * clamp(((_e1610 * 6f) + 0.1f), 0f, 1f))), (((2f * _e709) - _e1641) + (_e1632 * (0.06f + (0.1f * _e1610)))));
mp = _e1647;
let _e1650 = length(((_e1647 - _e723) * vec2<f32>(0.75f, 1f)));
let _e1651 = bmLow;
let _e1652 = bmTop;
let _e1654 = mp[1u];
param_362 = -0.02f;
param_363 = 0.4f;
param_364 = (_e1654 - _e709);
let _e1656 = bmUp_f((&param_362), (&param_363), (&param_364));
let _e1662 = bmSun;
let _e1664 = given.uPad;
let _e1672 = given.uHigh;
let _e1675 = (*p_6)[0u];
let _e1676 = sun[0u];
param_365 = 0.02f;
param_366 = 0.3f;
param_367 = (_e1631 + -0.4f);
let _e1686 = bmUp_f((&param_365), (&param_366), (&param_367));
phi_7485_ = mix((mix(_e1651, _e1652, vec3(_e1656)) * (0.96f - (0.5f * _e1610))), _e1662, vec3((((0.35f + (0.2f * _e1664)) * exp((_e1650 * -4f))) + (((0.35f + (0.3f * _e1672)) * exp((-(abs((_e1675 - _e1676))) * (4f + (12f * _e1610))))) * _e1686))));
phi_7480_ = 1i;
loop {
let _e1692 = phi_7485_;
let _e1694 = phi_7480_;
local_14 = _e1692;
if (_e1694 < 5i) {
let _e1699 = table_1[_e1694][2u];
let _e1702 = table_1[_e1694][2u];
let _e1707 = (_e1699 * mix(mix(1f, (0.6f + (0.09f / _e1702)), _e714), 0.5f, _e712));
let _e1709 = table_1[_e1694];
let _e1713 = table_1[_e1694];
at_3 = ((_e1709.xy + ((vec2<f32>(0.2f, 0.15f) * _e714) * _e1713.xy)) + (vec2<f32>(select(1.5f, 0.24f, (_e1694 < 2i)), -0.06f) * _e712));
if (_e1694 == 4i) {
phi_7531_ = 0f;
} else {
param_368 = _e1694;
let _e1723 = bmLv_f((&param_368));
phi_7531_ = ((0.7f * _e1723) - 0.18f);
}
let _e1727 = phi_7531_;
let _e1732 = at_3[1u];
at_3[1u] = (_e1732 + ((_e1707 * _e1727) + (_e708 * 0.35f)));
let _e1734 = at_3;
let _e1738 = (((_e1647 - _e1734) - vec2<f32>(0f, -0.05f)) / vec2(_e1707));
q_5 = _e1738;
param_369 = _e1738;
param_370 = _e727;
param_371 = 1f;
param_372 = 0.15f;
let _e1739 = bmOutline_f((&param_369), (&param_370), (&param_371), (&param_372));
param_373 = 0.14f;
param_374 = -0.06f;
param_375 = _e1739;
let _e1740 = bmUp_f((&param_373), (&param_374), (&param_375));
let _e1742 = q_5[0u];
param_376 = _e1694;
param_377 = (asin(clamp(_e1742, -1f, 1f)) + (0.3f * f32(_e1694)));
let _e1748 = q_5[1u];
param_378 = _e1748;
param_379 = 0.2f;
let _e1749 = bmDye_f((&param_376), (&param_377), (&param_378), (&param_379));
let _e1750 = bmLow;
param_380 = _e1694;
let _e1754 = bmFire_f((&param_380));
let _e1758 = given.uOwn[7i];
param_381 = _e1694;
let _e1761 = bmLv_f((&param_381));
local_23 = mix(_e1692, ((_e1749 * ((_e1750 * 0.55f) + vec3<f32>(0.1f, 0.1f, 0.1f))) + (((_e1754 * 0.35f) * (clamp(-(_e1758), 0f, 1f) + _e1761)) * exp(-(dot(_e1738, _e1738))))), vec3((_e1740 * 0.62f)));
continue;
} else {
break;
}
continuing {
let _e1902 = local_23;
phi_7485_ = _e1902;
phi_7480_ = (_e1694 + 1i);
}
}
let _e1779 = local_14;
phi_7487_ = mix(_e1600, mix(_e1779, _e726, vec3((0.5f * exp((_e1610 * -14f))))), vec3(clamp(-(_e1603), 0f, 1f)));
}
let _e1786 = phi_7487_;
let _e1789 = given.uOwn[7i];
let _e1790 = (_e1789 < 0f);
phi_4627_ = _e1790;
if _e1790 {
let _e1791 = (*p_6)[1u];
phi_4627_ = (_e1791 > _e709);
}
let _e1794 = phi_4627_;
phi_7506_ = _e1786;
if _e1794 {
let _e1795 = (*p_6);
let _e1796 = (_e1795 * 46f);
param_382 = floor(_e1796);
let _e1800 = hash21_f((&param_382));
let _e1807 = (_e1800 * 91f);
param_383 = 0.13f;
param_384 = 0.02f;
param_385 = length(((fract(_e1796) - vec2<f32>(0.5f, 0.5f)) + (vec2<f32>(sin(_e1807), cos(_e1807)) * 0.3f)));
let _e1814 = bmUp_f((&param_383), (&param_384), (&param_385));
let _e1823 = (*p_6)[1u];
param_386 = 0.05f;
param_387 = 0.3f;
param_388 = (_e1823 - _e709);
let _e1825 = bmUp_f((&param_386), (&param_387), (&param_388));
phi_7506_ = (_e1786 + (((((vec3<f32>(0.8f, 0.85f, 1f) * (clamp(-(_e1789), 0f, 1f) * _e717)) * step(0.88f, _e1800)) * _e1814) * (0.45f + (0.4f * sin(((_e1011 * 0.6f) + (_e1800 * 80f)))))) * _e1825));
}
let _e1829 = phi_7506_;
let _e1831 = local_15;
let _e1834 = local_16;
let _e1837 = local_17;
let _e1840 = local_18;
return (((_e1834 + (_e1829 * _e1831)) * _e1837) + _e1840);
}
fn bmBy_f(low: ptr<function, vec3<f32>>, mid: ptr<function, vec3<f32>>, high: ptr<function, vec3<f32>>, q_6: ptr<function, f32>) -> vec3<f32> {
var phi_7379_: vec3<f32>;
let _e556 = (*q_6);
if (_e556 < 0f) {
let _e558 = (*mid);
let _e559 = (*low);
let _e560 = (*q_6);
phi_7379_ = mix(_e558, _e559, vec3(-(_e560)));
} else {
let _e564 = (*mid);
let _e565 = (*high);
let _e566 = (*q_6);
phi_7379_ = mix(_e564, _e565, vec3(_e566));
}
let _e570 = phi_7379_;
return _e570;
}
fn bmWorld_f() {
var param_389: vec3<f32>;
var param_390: vec3<f32>;
var param_391: vec3<f32>;
var param_392: f32;
var param_393: vec3<f32>;
var param_394: vec3<f32>;
var param_395: vec3<f32>;
var param_396: f32;
var param_397: vec3<f32>;
var param_398: vec3<f32>;
var param_399: vec3<f32>;
var param_400: f32;
var param_401: vec3<f32>;
var param_402: vec3<f32>;
var param_403: vec3<f32>;
var param_404: f32;
var param_405: vec3<f32>;
var param_406: vec3<f32>;
var param_407: vec3<f32>;
var param_408: f32;
var param_409: vec3<f32>;
var param_410: vec3<f32>;
var param_411: vec3<f32>;
var param_412: f32;
var param_413: vec3<f32>;
var param_414: vec3<f32>;
var param_415: vec3<f32>;
var param_416: vec3<f32>;
var param_417: vec3<f32>;
let _e583 = given.uRes[1u];
bmPx = (1f / _e583);
let _e587 = given.uOwn[3i];
bmTall = (1f + (select(0.06f, 0.28f, (_e587 > 0f)) * _e587));
let _e594 = given.uOwn[0i];
bmHour = _e594;
let _e597 = given.uOwn[1i];
bmAir = _e597;
let _e600 = given.uOwn[2i];
bmCold = max(-(_e600), 0f);
bmGold = max(_e600, 0f);
bmCloth = _e587;
let _e606 = given.uOwn[4i];
bmMany = _e606;
let _e609 = given.uOwn[5i];
bmStand = _e609;
param_389 = vec3<f32>(0.07f, 0.11f, 0.22f);
param_390 = vec3<f32>(0.53f, 0.62f, 0.69f);
param_391 = vec3<f32>(0.27f, 0.49f, 0.74f);
let _e610 = bmHour;
param_392 = _e610;
let _e611 = bmBy_f((&param_389), (&param_390), (&param_391), (&param_392));
bmTop = _e611;
param_393 = vec3<f32>(0.4f, 0.31f, 0.36f);
param_394 = vec3<f32>(0.9f, 0.85f, 0.77f);
param_395 = vec3<f32>(0.8f, 0.89f, 0.94f);
let _e612 = bmHour;
param_396 = _e612;
let _e613 = bmBy_f((&param_393), (&param_394), (&param_395), (&param_396));
bmLow = _e613;
param_397 = vec3<f32>(0.95f, 0.55f, 0.38f);
param_398 = vec3<f32>(1f, 0.9f, 0.7f);
param_399 = vec3<f32>(1f, 0.98f, 0.9f);
let _e614 = bmHour;
param_400 = _e614;
let _e615 = bmBy_f((&param_397), (&param_398), (&param_399), (&param_400));
bmSun = _e615;
param_401 = vec3<f32>(0.38f, 0.41f, 0.52f);
param_402 = vec3<f32>(0.95f, 0.92f, 0.87f);
param_403 = vec3<f32>(0.98f, 0.98f, 0.98f);
let _e616 = bmHour;
param_404 = _e616;
let _e617 = bmBy_f((&param_401), (&param_402), (&param_403), (&param_404));
bmMist = _e617;
param_405 = vec3<f32>(0.13f, 0.17f, 0.28f);
param_406 = vec3<f32>(0.63f, 0.67f, 0.73f);
param_407 = vec3<f32>(0.6f, 0.71f, 0.83f);
let _e618 = bmHour;
param_408 = _e618;
let _e619 = bmBy_f((&param_405), (&param_406), (&param_407), (&param_408));
bmDim = _e619;
let _e620 = bmDim;
bmDark = (_e620 * vec3<f32>(0.25f, 0.31f, 0.28f));
param_409 = vec3<f32>(0.46f, 0.52f, 0.72f);
param_410 = vec3<f32>(1f, 1f, 1f);
param_411 = vec3<f32>(1.07f, 1.07f, 1.07f);
let _e622 = bmHour;
param_412 = _e622;
let _e623 = bmBy_f((&param_409), (&param_410), (&param_411), (&param_412));
bmDay = _e623;
let _e624 = bmGold;
let _e626 = mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(1.06f, 0.91f, 0.72f), vec3(_e624));
let _e627 = bmTop;
let _e629 = bmTop;
param_413 = _e629;
let _e630 = bmGrey_f((&param_413));
let _e632 = bmCold;
bmTop = mix((_e627 * _e626), (vec3<f32>(0.84f, 0.86f, 0.9f) * _e630), vec3(_e632));
let _e635 = bmLow;
let _e637 = bmLow;
param_414 = _e637;
let _e638 = bmGrey_f((&param_414));
let _e640 = bmCold;
bmLow = mix((_e635 * _e626), (vec3<f32>(0.94f, 0.94f, 0.94f) * _e638), vec3(_e640));
let _e643 = bmMist;
bmMist = (_e643 * _e626);
let _e645 = bmSun;
let _e646 = bmMist;
let _e647 = bmCold;
bmSun = mix(_e645, _e646, vec3((0.7f * _e647)));
let _e653 = given.uOwn[6i];
if (_e653 > 0f) {
let _e657 = given.uKind[1i];
let _e663 = given.uKind[0i];
let _e664 = mix(vec3<f32>(0.5f, 0.33f, 0.33f), _e663, vec3<f32>(0.4f, 0.4f, 0.4f));
let _e665 = bmMist;
let _e666 = bmMist;
param_415 = _e666;
let _e667 = bmGrey_f((&param_415));
let _e672 = vec3(clamp(_e653, 0f, 1f));
bmMist = mix(_e665, (mix(vec3<f32>(0.93f, 0.72f, 0.47f), min((_e657 * 1.1f), vec3<f32>(1f, 1f, 1f)), vec3<f32>(0.55f, 0.55f, 0.55f)) * (0.25f + (0.8f * _e667))), _e672);
let _e674 = bmDim;
let _e675 = bmDim;
param_416 = _e675;
let _e676 = bmGrey_f((&param_416));
bmDim = mix(_e674, (_e664 * (0.3f + (0.75f * _e676))), _e672);
let _e681 = bmDark;
let _e683 = bmDay;
param_417 = _e683;
let _e684 = bmGrey_f((&param_417));
bmDark = mix(_e681, ((_e664 * vec3<f32>(0.62f, 0.5f, 0.5f)) * (0.3f + (0.9f * _e684))), _e672);
}
let _e689 = bmDark;
let _e690 = bmGold;
let _e694 = bmMist;
let _e696 = bmCold;
bmDark = mix((_e689 * mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(2.6f, 1.15f, 0.55f), vec3(_e690))), (_e694 * 0.53f), vec3((0.9f * _e696)));
return;
}
fn render_f(p_7: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_418: vec2<f32>;
var param_419: vec2<f32>;
var param_420: vec3<f32>;
var q_7: vec2<f32>;
var param_421: vec2<f32>;
var param_422: vec2<f32>;
var a_3: vec3<f32>;
var param_423: vec2<f32>;
var param_424: f32;
var param_425: f32;
var param_426: f32;
var param_427: f32;
var param_428: f32;
var param_429: f32;
var param_430: vec2<f32>;
var param_431: vec3<f32>;
var param_432: vec2<f32>;
var phi_7686_: vec3<f32>;
var phi_7687_: vec3<f32>;
bmWorld_f();
let _e571 = given.uVar;
if (_e571 < 0.5f) {
let _e573 = (*p_7);
param_418 = _e573;
let _e574 = bmOver_f((&param_418));
phi_7686_ = _e574;
} else {
let _e575 = (*p_7);
param_419 = _e575;
let _e576 = bmDown_f((&param_419));
phi_7686_ = _e576;
}
let _e578 = phi_7686_;
let _e581 = given.uOwn[7i];
phi_7687_ = _e578;
if (_e581 > 0f) {
let _e583 = bmPx;
param_420 = _e578;
let _e585 = bmGrey_f((&param_420));
let _e588 = clamp((1.1f - (1.25f * _e585)), 0f, 1f);
let _e589 = (*p_7);
let _e590 = (*p_7);
param_421 = (_e590 * 9f);
let _e592 = noise_f((&param_421));
let _e593 = (*p_7);
param_422 = ((_e593 * 9f) + vec2<f32>(5f, 5f));
let _e596 = noise_f((&param_422));
let _e599 = (_e589 + (vec2<f32>(_e592, _e596) * 0.006f));
q_7 = _e599;
let _e601 = q_7[1u];
let _e604 = q_7[0u];
let _e609 = (*p_7);
param_423 = (_e609 * 3f);
let _e611 = noise_f((&param_423));
a_3 = (((abs((fract(vec3<f32>((((_e601 * 84f) + (0.6f * sin((_e604 * 5f)))) + ((1.6f * _e611) * _e588)), dot(_e599, vec2<f32>(62f, 54f)), dot(_e599, vec2<f32>(66f, -50f)))) - vec3<f32>(0.5f, 0.5f, 0.5f))) * 2f) - (vec3<f32>(1.3f, 1.7f, 2.2f) * _e588)) + vec3<f32>(0.12f, 0.85f, 1.45f));
let _e627 = a_3[0u];
let _e629 = a_3[1u];
let _e631 = a_3[2u];
param_424 = (_e583 * 130f);
param_425 = (_e583 * -130f);
param_426 = min(_e627, min(_e629, _e631));
let _e634 = bmUp_f((&param_424), (&param_425), (&param_426));
param_427 = 0.83f;
param_428 = 0.97f;
param_429 = _e588;
let _e635 = bmUp_f((&param_427), (&param_428), (&param_429));
let _e637 = (*p_7);
param_430 = (_e637 * 14f);
let _e639 = noise_f((&param_430));
param_431 = _e578;
let _e643 = bmGrey_f((&param_431));
phi_7687_ = mix(_e578, mix(((vec3<f32>(0.95f, 0.91f, 0.82f) * (0.95f + (0.07f * _e639))) * mix(vec3<f32>(1f, 1f, 1f), clamp((_e578 / vec3(max(_e643, 0.06f))), vec3<f32>(0.3f, 0.3f, 0.3f), vec3<f32>(1.25f, 1.25f, 1.25f)), vec3((0.7f * clamp(((_e588 * 1.6f) + 0.2f), 0f, 1f))))), vec3<f32>(0.1f, 0.095f, 0.11f), vec3((max(_e634, _e635) * 0.9f))), vec3(clamp(_e581, 0f, 1f)));
}
let _e662 = phi_7687_;
let _e668 = given.uTone;
let _e673 = (*p_7);
param_432 = (_e673 * 210f);
let _e675 = noise_f((&param_432));
return clamp((mix(_e662, ((_e662 * _e662) * (vec3<f32>(3f, 3f, 3f) - (_e662 * 2f))), vec3((0.1f + (0.2f * _e668)))) * (0.985f + (0.03f * _e675))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
}
fn worldStand_f(p_8: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_433: f32;
var phi_7688_: f32;
let _e556 = given.uStand[0u];
param_433 = _e556;
let _e557 = rot_f((&param_433));
let _e558 = (*p_8);
(*p_8) = (_e557 * _e558);
let _e562 = given.uBend[0u];
if (_e562 > 1.5f) {
let _e564 = (6.2831855f / _e562);
let _e565 = (*p_8);
let _e566 = length(_e565);
if (_e566 > 0.00001f) {
let _e569 = (*p_8)[1u];
let _e571 = (*p_8)[0u];
phi_7688_ = atan2(_e569, _e571);
} else {
phi_7688_ = 0f;
}
let _e574 = phi_7688_;
let _e581 = abs(((_e574 - (floor((_e574 / _e564)) * _e564)) - (3.1415927f / _e562)));
(*p_8) = (vec2<f32>(cos(_e581), sin(_e581)) * _e566);
}
let _e588 = given.uBend[1u];
let _e590 = (*p_8);
let _e591 = (*p_8);
let _e596 = (*p_8);
(*p_8) = (_e596 * max(0.2f, (1f + ((0.55f * _e588) * dot(_e590, _e591)))));
let _e600 = given.uBend[2u];
let _e603 = (*p_8)[1u];
let _e606 = given.uTime;
let _e610 = (*p_8)[1u];
let _e618 = (*p_8)[0u];
let _e623 = (*p_8)[0u];
let _e632 = (*p_8);
(*p_8) = (_e632 + (vec2<f32>((sin(((_e603 * 9f) + (_e606 * 0.53f))) + (0.6f * sin(((_e610 * 21f) - (_e606 * 0.71f))))), (sin(((_e618 * 8f) - (_e606 * 0.47f))) + (0.6f * sin(((_e623 * 19f) + (_e606 * 0.67f)))))) * (0.02f * _e600)));
let _e634 = (*p_8);
let _e637 = given.uStand[3u];
let _e641 = given.uStand;
return ((_e634 / vec2(_e637)) + _e641.yz);
}
fn main_1() {
var param_434: vec2<f32>;
var param_435: vec2<f32>;
var param_436: vec3<f32>;
var param_437: vec2<f32>;
var param_438: vec3<f32>;
var param_439: f32;
var param_440: vec3<f32>;
var param_441: vec2<f32>;
var phi_7373_: vec2<f32>;
var phi_7374_: vec3<f32>;
let _e561 = gl_FragCoord_1[0u];
let _e564 = given.uRes[1u];
let _e566 = gl_FragCoord_1[1u];
let _e568 = gl_FragCoord_1;
let _e573 = vec4<f32>(_e561, (_e564 - _e566), _e568.z, _e568.w).xy;
let _e575 = given.uRes;
let _e579 = ((_e573 - (_e575 * 0.5f)) / vec2(_e564));
let _e581 = given.uSize;
let _e584 = (_e579 / vec2((0.5f + _e581)));
let _e586 = given.uWorld;
let _e587 = (_e586 > 0.5f);
phi_7373_ = _e584;
if _e587 {
param_434 = _e584;
let _e588 = worldStand_f((&param_434));
phi_7373_ = _e588;
}
let _e590 = phi_7373_;
param_435 = _e590;
let _e591 = render_f((&param_435));
let _e592 = max(_e591, vec3<f32>(0f, 0f, 0f));
phi_7374_ = _e592;
if _e587 {
param_436 = _e592;
param_437 = _e579;
let _e593 = worldColour_f((&param_436), (&param_437));
phi_7374_ = _e593;
}
let _e595 = phi_7374_;
param_438 = _e595;
let _e597 = given.uHue;
param_439 = _e597;
let _e598 = hueShift_f((&param_438), (&param_439));
param_440 = _e598;
let _e599 = grade_f((&param_440));
let _e601 = given.uTime;
param_441 = (_e573 + vec2((fract(_e601) * 91.7f)));
let _e606 = hash21_f((&param_441));
let _e611 = clamp((_e599 + vec3(((_e606 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e611.x, _e611.y, _e611.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
