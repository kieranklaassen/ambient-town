const table_0: array<vec4<u32>, 5> = array<vec4<u32>, 5>(vec4<u32>(504629760u, 202052895u, 572596246u, 943142444u), vec4<u32>(1061175618u, 875773246u, 690629429u, 1178350120u), vec4<u32>(1246316615u, 1313688651u, 825967951u, 1128544816u), vec4<u32>(758001465u, 387455267u, 269422093u, 454824465u), vec4<u32>(639968282u, 152247591u, 84281096u, 16909060u));
const table_1: array<vec4<u32>, 5> = array<vec4<u32>, 5>(vec4<u32>(1296977664u, 1229605708u, 100747080u, 976828423u), vec4<u32>(1178418235u, 923272450u, 1061172534u, 67323198u), vec4<u32>(873138697u, 1145258561u, 421141276u, 825373452u), vec4<u32>(371010348u, 235739159u, 707604495u, 320083230u), vec4<u32>(789582098u, 538913070u, 606282273u, 673654309u));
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
var<private> etCell: f32;
var<private> etR: f32;
var<private> etShift: f32;
var<private> etPan: vec2<f32>;
var<private> etF: vec2<f32>;
var<private> etDim: vec3<f32>;
@group(0) @binding(0)
var<storage> given: U;
@group(0) @binding(1)
var uMapT: texture_2d<f32>;
@group(0) @binding(2)
var uMapS: sampler;
var<private> etLen: f32;
var<private> etPx: f32;
var<private> etTall: f32;
var<private> etPitch: f32;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e492 = (*p);
(*p) = fract((_e492 * vec2<f32>(105.354f, 406.228f)));
let _e495 = (*p);
let _e496 = (*p);
let _e499 = (*p);
(*p) = (_e499 + vec2(dot(_e495, (_e496 + vec2<f32>(47.04f, 47.04f)))));
let _e503 = (*p)[0u];
let _e505 = (*p)[1u];
return fract((_e503 * _e505));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e492 = (*c);
let _e500 = (*c)[2u];
let _e504 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e492.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e504)) * _e500);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e494 = (*c_1);
let _e499 = (*c_1);
let _e505 = (*c_1)[2u];
let _e507 = (*c_1)[1u];
let _e510 = mix(vec4<f32>(_e494.z, _e494.y, -1f, 0.6666667f), vec4<f32>(_e499.y, _e499.z, 0f, -0.33333334f), vec4(step(_e505, _e507)));
q = _e510;
let _e513 = (*c_1)[0u];
let _e518 = (*c_1)[0u];
let _e523 = q[0u];
let _e524 = (*c_1)[0u];
r = mix(vec4<f32>(_e510.x, _e510.y, _e510.w, _e513), vec4<f32>(_e518, _e510.y, _e510.z, _e510.x), vec4(step(_e523, _e524)));
let _e529 = r[0u];
let _e531 = r[3u];
let _e533 = r[1u];
let _e535 = (_e529 - min(_e531, _e533));
let _e537 = r[2u];
let _e538 = r[3u];
let _e539 = r[1u];
let _e546 = r[0u];
let _e549 = r[0u];
return vec3<f32>(abs((_e537 + ((_e538 - _e539) / ((6f * _e535) + 0.000001f)))), (_e535 / (_e546 + 0.000001f)), _e549);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_6184_: bool;
let _e496 = given.uCalm;
let _e497 = (_e496 <= 0f);
phi_6184_ = _e497;
if _e497 {
let _e499 = given.uPull;
phi_6184_ = (_e499 <= 0f);
}
let _e502 = phi_6184_;
if _e502 {
let _e503 = (*c_2);
return _e503;
}
let _e504 = (*c_2);
param = _e504;
let _e505 = gradeToHsv_f((&param));
h = _e505;
let _e507 = given.uArcMid;
let _e509 = given.uArcWide;
let _e511 = h[0u];
let _e519 = h[1u];
let _e522 = h[2u];
param_1 = vec3<f32>(fract((_e507 + (_e509 * sin((6.2831855f * (_e511 - 0.32f)))))), (_e519 * 0.9f), _e522);
let _e524 = gradeToRgb_f((&param_1));
let _e525 = (*c_2);
let _e527 = given.uPull;
(*c_2) = mix(_e525, _e524, vec3(_e527));
let _e530 = (*c_2);
let _e532 = (*c_2);
(*c_2) = mix(_e532, vec3(dot(_e530, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e496));
let _e536 = min(_e496, 0.5f);
let _e537 = (*c_2);
return ((_e537 * (1f - (0.2f * _e536))) + vec3((0.024f * _e536)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e493 = (*turn);
let _e494 = (_e493 * 6.2831855f);
let _e495 = cos(_e494);
let _e496 = (*c_3);
let _e498 = (*c_3);
let _e503 = (*c_3);
return (((_e496 * _e495) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e498) * sin(_e494))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e503)) * (1f - _e495)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e492 = (*c_4);
return dot(_e492, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_6628_: f32;
var phi_6629_: vec3<f32>;
var phi_6630_: f32;
let _e496 = (*c_5);
let _e500 = given.uTouch[0u];
(*c_5) = (min(_e496, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e500)));
let _e504 = (*c_5);
let _e507 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e504, vec3((1f + (select(1.1f, 0.7f, (_e507 < 0f)) * _e507)))), vec3<f32>(0f, 0f, 0f));
let _e515 = (*c_5);
param_2 = _e515;
let _e516 = worldLight_f((&param_2));
let _e519 = given.uTouch[3u];
phi_6628_ = _e516;
if (_e519 > 0f) {
let _e521 = (*c_5);
(*c_5) = max((_e521 + vec3((_e519 * (1f - (2f * min(_e516, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e529 = (*c_5);
param_3 = _e529;
let _e530 = worldLight_f((&param_3));
phi_6628_ = _e530;
}
let _e532 = phi_6628_;
let _e534 = given.uToned;
if (_e534 > 0f) {
let _e536 = clamp(_e532, 0f, 1f);
if (_e536 < 0.5f) {
let _e540 = given.uTones[0i];
let _e543 = given.uTones[1i];
phi_6629_ = mix(_e540, _e543, vec3(smoothstep(0f, 0.5f, _e536)));
} else {
let _e549 = given.uTones[1i];
let _e552 = given.uTones[2i];
phi_6629_ = mix(_e549, _e552, vec3(smoothstep(0.5f, 1f, _e536)));
}
let _e557 = phi_6629_;
let _e558 = (*c_5);
(*c_5) = mix(_e558, _e557, vec3(_e534));
}
let _e561 = (*c_5);
param_4 = _e561;
let _e562 = worldLight_f((&param_4));
let _e564 = (*c_5);
let _e567 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e562), _e564, vec3((1f + (select(1.2f, 1f, (_e567 < 0f)) * _e567)))), vec3<f32>(0f, 0f, 0f));
let _e577 = given.uMist[3u];
if (_e577 > 0f) {
let _e580 = (*p_1)[1u];
let _e582 = clamp((0.5f + _e580), 0f, 1f);
let _e584 = given.uMistFrom;
if (_e584 < 0f) {
phi_6630_ = mix(1f, (1f - _e582), -(_e584));
} else {
phi_6630_ = mix(1f, _e582, _e584);
}
let _e591 = phi_6630_;
let _e592 = (*c_5);
let _e594 = given.uMist;
(*c_5) = mix(_e592, _e594.xyz, vec3(clamp((_e577 * mix(1f, (1.4f * _e591), abs(_e584))), 0f, 1f)));
}
let _e603 = (*c_5);
let _e605 = given.uEdge;
let _e606 = (*p_1);
return (_e603 * (1f - (_e605 * smoothstep(0.3f, 1.05f, length((_e606 * vec2<f32>(0.8f, 1.1f)))))));
}
fn etBell_f(x: ptr<function, f32>) -> f32 {
let _e492 = (*x);
let _e494 = (*x);
return exp((-(_e492) * _e494));
}
fn etP_f(x_1: ptr<function, f32>) -> f32 {
let _e492 = (*x_1);
return max(_e492, 0f);
}
fn noise_f(p_2: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_5: vec2<f32>;
var param_6: vec2<f32>;
var param_7: vec2<f32>;
var param_8: vec2<f32>;
let _e497 = (*p_2);
let _e498 = floor(_e497);
let _e499 = (*p_2);
let _e500 = fract(_e499);
f = ((_e500 * _e500) * (vec2<f32>(3f, 3f) - (_e500 * 2f)));
param_5 = _e498;
let _e505 = hash21_f((&param_5));
param_6 = (_e498 + vec2<f32>(1f, 0f));
let _e507 = hash21_f((&param_6));
let _e509 = f[0u];
param_7 = (_e498 + vec2<f32>(0f, 1f));
let _e512 = hash21_f((&param_7));
param_8 = (_e498 + vec2<f32>(1f, 1f));
let _e514 = hash21_f((&param_8));
let _e515 = f[0u];
let _e518 = f[1u];
return mix(mix(_e505, _e507, _e509), mix(_e512, _e514, _e515), _e518);
}
fn etOff_f(a: ptr<function, f32>, b: ptr<function, f32>, x_2: ptr<function, f32>) -> f32 {
let _e494 = (*a);
let _e495 = (*b);
let _e496 = (*x_2);
return (1f - smoothstep(_e494, _e495, _e496));
}
fn etSide_f(at: ptr<function, vec3<f32>>, rd: ptr<function, vec3<f32>>, aa: ptr<function, f32>, burnt: ptr<function, f32>, stuff: ptr<function, vec3<f32>>, thick: ptr<function, f32>, glow: ptr<function, f32>, flush: ptr<function, f32>, keep: ptr<function, vec2<f32>>) -> vec4<f32> {
var param_9: f32;
var param_10: f32;
var param_11: f32;
var param_12: vec2<f32>;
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
var phi_3802_: bool;
var phi_6496_: f32;
var phi_6495_: f32;
var phi_6498_: vec3<f32>;
var phi_6500_: f32;
var phi_6499_: vec3<f32>;
let _e515 = (*at)[2u];
let _e517 = (*at)[0u];
let _e520 = (atan2(_e515, (_e517 + 0.00001f)) * 0.15915494f);
let _e522 = (*at)[1u];
let _e523 = etTall;
let _e526 = (((_e522 / _e523) * 8f) + _e520);
let _e527 = floor(_e526);
let _e529 = ((_e526 - _e527) - 0.5f);
let _e530 = (_e527 + 0.5f);
let _e531 = (_e530 - _e520);
let _e532 = (*at)[1u];
let _e533 = etTall;
let _e536 = max((1f - (_e532 / _e533)), 0.02f);
let _e537 = (*at)[0u];
let _e539 = etTall;
let _e541 = (*at)[2u];
let _e543 = etTall;
let _e546 = etPitch;
let _e549 = (*rd);
let _e550 = dot((vec3<f32>(((_e537 / _e536) * _e539), 1f, ((_e541 / _e536) * _e543)) / vec3(_e546)), _e549);
let _e551 = abs(_e550);
let _e552 = etPitch;
let _e554 = (*burnt);
let _e557 = (((_e531 - _e554) * 6.2831855f) * _e536);
param_9 = -0.03f;
param_10 = 0.03f;
param_11 = _e557;
let _e558 = etOff_f((&param_9), (&param_10), (&param_11));
let _e560 = (*keep)[1u];
let _e561 = (_e558 * _e560);
let _e562 = (*thick);
let _e564 = (0.14f + (0.05f * _e562));
let _e565 = (*aa);
let _e568 = (_e565 / ((_e552 * 0.125f) * max(_e551, 0.05f)));
let _e569 = smoothstep(0.2f, 0.55f, _e568);
let _e570 = (_e569 <= 0f);
phi_3802_ = _e570;
if _e570 {
phi_3802_ = (abs(_e529) > (0.1f + (2f * _e564)));
}
let _e576 = phi_3802_;
if ((_e576 || (_e531 < 0.34f)) || (_e531 > 7.7f)) {
return vec4<f32>(0f, 0f, 0f, 0f);
}
param_12 = vec2<f32>((_e531 * 150f), ((_e529 * 12f) + (_e527 * 5f)));
let _e586 = noise_f((&param_12));
let _e588 = given.uTexture;
let _e594 = (_e564 + ((_e561 * (0.015f + (0.1f * _e588))) * (_e586 - 0.5f)));
let _e597 = given.uOwn[4i];
param_13 = -(_e597);
let _e599 = etP_f((&param_13));
let _e600 = (_e599 > 0f);
phi_6496_ = 0f;
phi_6495_ = _e594;
if _e600 {
let _e603 = max((1f - (_e530 * 0.125f)), 0.05f);
let _e607 = (floor((_e603 * 59.839863f)) + 3f);
let _e615 = (((((fract((_e520 * _e607)) - 0.5f) * 6.2831855f) * _e603) / _e607) / (_e552 * 0.0425f));
param_14 = (1f - (_e615 * _e615));
let _e618 = etP_f((&param_14));
phi_6496_ = _e615;
phi_6495_ = mix(_e594, ((0.34f * sqrt(_e618)) + 0.02f), _e599);
}
let _e624 = phi_6496_;
let _e626 = phi_6495_;
let _e628 = (_e626 / max(_e551, 0.5f));
param_15 = (_e628 - _e568);
param_16 = (_e628 + _e568);
param_17 = abs(_e529);
let _e632 = etOff_f((&param_15), (&param_16), (&param_17));
let _e638 = (*aa);
let _e642 = ((mix(_e632, min((2f * _e628), 1f), _e569) * smoothstep(0.35f, 0.357f, _e531)) * clamp((_e551 / (6f * _e638)), 0f, 1f));
let _e649 = ((clamp((_e529 / _e628), -1f, 1f) * sign(-(_e550))) * (1f - _e569));
let _e655 = (*at)[0u];
let _e657 = (((0.5f + (0.42f * _e649)) - ((0.22f * _e649) * _e649)) - (0.2f * _e655));
let _e658 = (*stuff);
let _e672 = mix(((_e658 * (0.3f + (0.9f * _e657))) * (0.85f + (0.3f * _e586))), ((vec3<f32>(0.68f, 0.665f, 0.64f) * (0.75f + (0.35f * _e657))) * (0.88f + (0.24f * _e586))), vec3(_e561));
phi_6498_ = _e672;
if _e600 {
phi_6498_ = (_e672 * (1f - (((_e599 * 0.4f) * _e624) * _e624)));
}
let _e679 = phi_6498_;
phi_6500_ = _e642;
phi_6499_ = _e679;
if (_e597 > 0f) {
let _e682 = (_e649 * _e649);
let _e685 = (1f - _e561);
let _e689 = (*stuff);
param_18 = ((_e649 - 0.4f) * 5f);
let _e696 = etBell_f((&param_18));
phi_6500_ = (_e642 * (1f - (((0.6f * _e597) * (1f - _e682)) * _e685)));
phi_6499_ = mix(_e679, (((vec3<f32>(0.1f, 0.1f, 0.1f) + (_e689 * 1.3f)) * (1.3f - _e682)) + vec3((1.4f * _e696))), vec3((_e597 * _e685)));
}
let _e704 = phi_6500_;
let _e706 = phi_6499_;
let _e707 = etDim;
let _e710 = given.uOwn[3i];
param_19 = _e710;
let _e711 = etP_f((&param_19));
let _e713 = (*glow);
let _e715 = abs(_e557);
let _e722 = (*flush);
param_20 = 0.02f;
param_21 = 0.14f;
param_22 = _e715;
let _e729 = etOff_f((&param_20), (&param_21), (&param_22));
let _e732 = (*keep)[0u];
let _e736 = (*glow);
let _e738 = (*glow);
let _e743 = (*aa);
let _e744 = (*aa);
let _e755 = (*glow);
let _e759 = (*keep)[0u];
let _e762 = mix(mix(mix((_e706 * (_e707 + (((vec3<f32>(1.5f, 0.6f, 0.2f) * _e711) * _e713) * exp((_e715 * -1.5f))))), vec3<f32>(0.82f, 0.2f, 0.06f), vec3(clamp(((_e722 * _e561) * (0.2f + _e586)), 0f, 1f))), vec3<f32>(0.1f, 0.07f, 0.06f), vec3(((_e729 * 0.8f) * _e732))), (vec3<f32>(0.86f, 0.09f, 0.02f) + ((vec3<f32>(0.14f, 0.42f, 0.15f) * _e736) * _e738)), vec3(((clamp((1.8f * exp((((-(_e557) * _e557) / (0.0016f + ((_e743 * _e744) * 3f))) - ((_e649 * _e649) * 0.7f)))), 0f, 1f) * clamp((0.75f + _e755), 0f, 1f)) * _e759)));
return vec4<f32>(_e762.x, _e762.y, _e762.z, _e704);
}
fn etCoil_f(q_1: ptr<function, vec2<f32>>, ce: ptr<function, f32>, se: ptr<function, f32>, aa_1: ptr<function, f32>, burnt_1: ptr<function, f32>, stuff_1: ptr<function, vec3<f32>>, thick_1: ptr<function, f32>, glow_1: ptr<function, f32>, flush_1: ptr<function, f32>, keep_1: ptr<function, vec2<f32>>) -> vec4<f32> {
var sum: vec4<f32>;
var at_1: vec3<f32>;
var s: vec4<f32>;
var param_23: vec3<f32>;
var param_24: vec3<f32>;
var param_25: f32;
var param_26: f32;
var param_27: vec3<f32>;
var param_28: f32;
var param_29: f32;
var param_30: f32;
var param_31: vec2<f32>;
var phi_6501_: f32;
var phi_6502_: i32;
var phi_6505_: f32;
var phi_4252_: bool;
let _e513 = etTall;
let _e514 = etTall;
let _e516 = (1f / (_e513 * _e514));
let _e517 = etTall;
let _e519 = (*q_1)[1u];
let _e520 = (*ce);
let _e522 = (_e517 - (_e519 * _e520));
let _e523 = (*ce);
let _e524 = (*ce);
let _e526 = (*se);
let _e528 = (*se);
let _e530 = ((_e523 * _e524) - ((_e516 * _e526) * _e528));
let _e531 = (*q_1)[1u];
let _e533 = (*se);
let _e535 = (*ce);
let _e537 = (*se);
let _e540 = (((-(_e531) * _e533) * _e535) + ((_e516 * _e537) * _e522));
let _e542 = (*q_1)[0u];
let _e543 = (*q_1)[0u];
let _e545 = (*q_1)[1u];
let _e546 = (*q_1)[1u];
let _e548 = (*se);
let _e550 = (*se);
phi_6501_ = _e530;
if (abs(_e530) < 0.01f) {
phi_6501_ = 0.01f;
}
let _e559 = phi_6501_;
let _e562 = ((_e540 * _e540) - (_e559 * (((_e542 * _e543) + (((_e545 * _e546) * _e548) * _e550)) - ((_e516 * _e522) * _e522))));
sum = vec4<f32>(0f, 0f, 0f, 0f);
if (_e562 < 0f) {
let _e564 = sum;
return _e564;
}
let _e565 = sqrt(_e562);
phi_6502_ = 0i;
loop {
let _e567 = phi_6502_;
if (_e567 < 2i) {
if (_e567 == 0i) {
phi_6505_ = -(_e565);
} else {
phi_6505_ = _e565;
}
let _e574 = phi_6505_;
let _e577 = ((-(_e540) / _e559) + (_e574 / abs(_e559)));
let _e578 = (*q_1)[0u];
let _e579 = (*q_1)[1u];
let _e580 = (*ce);
let _e582 = (*se);
let _e585 = (*ce);
let _e587 = (*q_1)[1u];
let _e588 = (*se);
let _e591 = vec3<f32>(_e578, ((_e579 * _e580) + (_e577 * _e582)), ((_e577 * _e585) - (_e587 * _e588)));
at_1 = _e591;
let _e593 = at_1[1u];
let _e594 = (_e593 < -0.08f);
phi_4252_ = _e594;
if !(_e594) {
let _e596 = at_1[1u];
let _e597 = etTall;
phi_4252_ = (_e596 > _e597);
}
let _e600 = phi_4252_;
if _e600 {
continue;
}
let _e601 = (*se);
let _e602 = (*ce);
param_23 = _e591;
param_24 = vec3<f32>(0f, _e601, _e602);
let _e604 = (*aa_1);
param_25 = _e604;
let _e605 = (*burnt_1);
param_26 = _e605;
let _e606 = (*stuff_1);
param_27 = _e606;
let _e607 = (*thick_1);
param_28 = _e607;
let _e608 = (*glow_1);
param_29 = _e608;
let _e609 = (*flush_1);
param_30 = _e609;
let _e610 = (*keep_1);
param_31 = _e610;
let _e611 = etSide_f((&param_23), (&param_24), (&param_25), (&param_26), (&param_27), (&param_28), (&param_29), (&param_30), (&param_31));
s = _e611;
let _e618 = s[3u];
let _e621 = sum[3u];
let _e624 = sum;
sum = (_e624 + ((vec4<f32>(_e611.x, _e611.y, _e611.z, 1f) * _e618) * (1f - _e621)));
let _e626 = sum[3u];
if (_e626 > 0.98f) {
break;
}
continue;
} else {
break;
}
continuing {
phi_6502_ = (_e567 + 1i);
}
}
let _e629 = sum;
return _e629;
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_366_: bool;
var phi_373_: bool;
var phi_380_: bool;
let _e493 = (*uv)[0u];
let _e494 = (_e493 < 0f);
phi_366_ = _e494;
if !(_e494) {
let _e496 = (*uv)[0u];
phi_366_ = (_e496 > 1f);
}
let _e499 = phi_366_;
phi_373_ = _e499;
if !(_e499) {
let _e502 = (*uv)[1u];
phi_373_ = (_e502 < 0f);
}
let _e505 = phi_373_;
phi_380_ = _e505;
if !(_e505) {
let _e508 = (*uv)[1u];
phi_380_ = (_e508 > 1f);
}
let _e511 = phi_380_;
if _e511 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e512 = (*uv);
let _e513 = textureSample(uMapT, uMapS, _e512);
return _e513;
}
fn etHall_f(p_3: ptr<function, vec2<f32>>) -> vec3<f32> {
var vp: vec2<f32>;
var d: vec2<f32>;
var param_32: f32;
var param_33: f32;
var param_34: f32;
var param_35: f32;
var param_36: f32;
var param_37: f32;
var param_38: vec2<f32>;
var param_39: f32;
var param_40: f32;
var param_41: f32;
var param_42: f32;
var param_43: f32;
var param_44: f32;
var param_45: f32;
var param_46: vec2<f32>;
var param_47: vec2<f32>;
var param_48: vec2<f32>;
var param_49: vec2<f32>;
var param_50: f32;
var q_2: vec2<f32>;
var param_51: f32;
var param_52: f32;
var param_53: f32;
var here: vec4<f32>;
var param_54: vec2<f32>;
var param_55: f32;
var param_56: f32;
var param_57: f32;
var param_58: f32;
var param_59: f32;
var param_60: f32;
var param_61: f32;
var c_6: vec4<f32>;
var param_62: f32;
var param_63: f32;
var param_64: f32;
var param_65: f32;
var param_66: vec2<f32>;
var param_67: f32;
var param_68: f32;
var param_69: f32;
var param_70: f32;
var param_71: vec3<f32>;
var param_72: f32;
var param_73: f32;
var param_74: f32;
var param_75: vec2<f32>;
var s_1: vec2<f32>;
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
var kc: vec3<f32>;
var param_88: f32;
var param_89: f32;
var param_90: f32;
var param_91: f32;
var param_92: f32;
var param_93: f32;
var up: vec2<f32>;
var param_94: f32;
var param_95: f32;
var param_96: f32;
var param_97: f32;
var param_98: f32;
var param_99: f32;
var param_100: f32;
var param_101: f32;
var param_102: f32;
var phi_6515_: vec3<f32>;
var phi_6518_: vec3<f32>;
var phi_6519_: f32;
var phi_6517_: vec3<f32>;
var phi_6516_: i32;
var phi_6520_: f32;
var phi_4778_: bool;
var phi_4787_: bool;
var phi_6525_: f32;
var phi_6526_: f32;
var phi_6527_: f32;
var phi_6528_: f32;
var phi_6529_: f32;
var phi_6538_: f32;
var phi_5088_: bool;
var phi_6547_: vec4<f32>;
var phi_6568_: f32;
var phi_6566_: vec3<f32>;
var phi_6569_: vec3<f32>;
var phi_6570_: vec3<f32>;
var phi_6580_: vec3<f32>;
var phi_6585_: vec3<f32>;
var phi_5568_: bool;
var phi_5574_: bool;
var phi_5589_: bool;
var phi_6599_: vec3<f32>;
var phi_6598_: vec3<f32>;
var local: vec3<f32>;
var local_1: f32;
let _e573 = given.uRes[0u];
let _e576 = given.uRes[1u];
let _e581 = vec2<f32>((-0.32f * min(1f, ((_e573 / _e576) * 0.6666667f))), -0.775f);
vp = _e581;
let _e582 = (*p_3);
d = (_e582 - _e581);
let _e586 = given.uOwn[3i];
param_32 = _e586;
let _e587 = etP_f((&param_32));
param_33 = -(_e586);
let _e589 = etP_f((&param_33));
let _e592 = given.uOwn[2i];
param_34 = _e592;
let _e593 = etP_f((&param_34));
let _e596 = given.uOwn[0i];
let _e598 = exp2((0.95f * _e596));
let _e601 = given.uOwn[5i];
param_35 = -(_e601);
let _e603 = etP_f((&param_35));
param_36 = _e601;
let _e604 = etP_f((&param_36));
let _e605 = etTall;
param_37 = (_e605 - 0.6f);
let _e607 = etP_f((&param_37));
let _e608 = vec3(_e587);
etDim = (mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(0.17f, 0.19f, 0.25f), _e608) * (1f - (0.75f * _e589)));
let _e613 = (*p_3);
let _e615 = vp[0u];
let _e619 = length(((_e613 - vec2<f32>(_e615, -0.5f)) * vec2<f32>(0.75f, 1f)));
let _e622 = exp((_e619 * -2.1f));
let _e624 = given.uTone;
let _e630 = given.uLevel;
let _e635 = mix(vec3<f32>(0.43f, 0.395f, 0.35f), vec3<f32>(0.98f, 0.925f, 0.83f), vec3(clamp((((_e622 * (1.45f + (0.3f * _e624))) + 0.02f) + (0.05f * _e630)), 0f, 1f)));
phi_6515_ = _e635;
if (_e593 > 0f) {
let _e638 = (*p_3)[1u];
let _e639 = (*p_3);
let _e642 = given.uTime;
param_38 = ((_e639 * vec2<f32>(1.6f, 3f)) + vec2((0.01f * _e642)));
let _e646 = noise_f((&param_38));
phi_6515_ = mix(_e635, mix(vec3<f32>(0.96f, 0.93f, 0.87f), vec3<f32>(0.45f, 0.55f, 0.62f), vec3(smoothstep(-0.5f, 0.55f, (_e638 + (0.22f * (_e646 - 0.5f)))))), vec3(_e593));
}
let _e656 = phi_6515_;
let _e657 = -(_e592);
param_39 = _e657;
let _e658 = etP_f((&param_39));
let _e667 = mix((_e656 * (1f - (0.22f * _e658))), (vec3<f32>(0.035f, 0.04f, 0.06f) + ((vec3<f32>(0.15f, 0.12f, 0.1f) * _e622) * (1f - (0.5f * _e593)))), _e608);
let _e671 = mix(_e667, ((_e667 * 0.45f) + vec3<f32>(0.58f, 0.54f, 0.47f)), vec3(_e589));
let _e673 = d[1u];
let _e674 = max(_e673, 0.08f);
let _e675 = (1f / _e674);
let _e677 = d[0u];
let _e679 = ((_e677 * _e675) * 1.1f);
let _e684 = (1.9f / _e674);
let _e689 = etPx;
let _e691 = ((_e689 * _e675) * 1.6f);
let _e692 = etPx;
let _e695 = (((_e692 * _e675) * _e675) * 2.8f);
param_40 = (0.07f - _e691);
param_41 = (0.07f + _e691);
param_42 = abs((fract((_e679 + 0.2f)) - 0.5f));
let _e698 = etOff_f((&param_40), (&param_41), (&param_42));
param_43 = (0.1f - _e695);
param_44 = (0.1f + _e695);
param_45 = abs((fract((_e684 + 0.3f)) - 0.5f));
let _e702 = etOff_f((&param_43), (&param_44), (&param_45));
let _e703 = max((0.75f * _e698), _e702);
let _e708 = (mix(vec3<f32>(0.4f, 0.35f, 0.3f), vec3<f32>(0.15f, 0.115f, 0.095f), vec3(_e703)) * (1f - (0.8f * _e587)));
let _e719 = mix(_e671, _e708, vec3((((0.85f * exp((-0.75f / _e674))) * (1f - _e593)) * (1f - (0.6f * _e589)))));
phi_6518_ = _e719;
if (_e592 < 0f) {
param_46 = floor(vec2<f32>((_e679 + 0.7f), (_e684 + 0.8f)));
let _e728 = hash21_f((&param_46));
phi_6518_ = mix(_e719, mix((mix(vec3<f32>(0.93f, 0.96f, 0.94f), _e671, vec3((0.7f * _e587))) * (0.8f + (0.3f * _e728))), (_e708 * 0.4f), vec3(smoothstep(0.1f, 0.6f, _e703))), vec3((_e657 * exp((-0.2f / _e674)))));
}
let _e742 = phi_6518_;
let _e744 = given.uTime;
let _e745 = (_e744 * 0.012f);
let _e747 = given.uHits;
let _e748 = (1f - _e747);
phi_6519_ = 0.3147f;
phi_6517_ = _e742;
phi_6516_ = 3i;
loop {
let _e750 = phi_6519_;
let _e752 = phi_6517_;
let _e754 = phi_6516_;
local = _e752;
if (_e754 >= 0i) {
let _e756 = f32(_e754);
let _e758 = vp[1u];
local_1 = (_e750 * 1.5267177f);
if (_e754 == 3i) {
phi_6520_ = 0.5f;
} else {
let _e763 = (*p_3)[0u];
let _e773 = (*p_3)[1u];
let _e775 = (*p_3)[0u];
param_47 = vec2<f32>(((((_e763 * 3.4f) / (0.4f + _e750)) - (_e745 * (1f + _e750))) + (_e756 * 7f)), ((((_e773 * 6.5f) + (1.1f * sin((((_e775 * 2.6f) + (_e756 * 2f)) - _e745)))) + (_e756 * 3f)) - _e745));
let _e787 = noise_f((&param_47));
phi_6520_ = _e787;
}
let _e789 = phi_6520_;
let _e792 = given.uPad;
let _e796 = given.uSpace;
let _e803 = mix(_e752, (_e671 * 1.03f), vec3(((((0.22f + (0.24f * _e792)) + (0.16f * _e796)) * smoothstep(0.2f, 0.9f, _e789)) + 0.06f)));
let _e804 = d[0u];
let _e813 = ((((_e804 * _e598) / _e750) + (0.5f * (_e756 - (floor((_e756 / 2f)) * 2f)))) + 0.02f);
let _e814 = floor(_e813);
param_48 = vec2<f32>((_e814 + 40f), (_e756 + 3f));
let _e818 = hash21_f((&param_48));
param_49 = vec2<f32>((_e814 + 11f), (_e756 + 23f));
let _e822 = hash21_f((&param_49));
param_50 = _e596;
let _e827 = etP_f((&param_50));
let _e830 = ((((0.37f + (0.05f * _e822)) * _e750) / _e598) * (1f + (0.25f * _e827)));
let _e837 = (*p_3)[1u];
q_2 = (((vec2<f32>((((_e813 - _e814) - 0.5f) + (0.1f * (_e818 - 0.5f))), ((((_e837 - (_e758 + _e750)) * _e598) / _e750) - (0.1f * (_e822 - 0.5f)))) * _e750) / vec2(_e598)) / vec2(_e830));
let _e851 = q_2[0u];
let _e853 = (abs(_e851) > 1.3f);
phi_4778_ = _e853;
if !(_e853) {
let _e856 = q_2[1u];
phi_4778_ = (_e856 < (-1f - (1.6f * _e604)));
}
let _e861 = phi_4778_;
phi_4787_ = _e861;
if !(_e861) {
let _e864 = q_2[1u];
phi_4787_ = (_e864 > (1.6f + _e607));
}
let _e868 = phi_4787_;
if _e868 {
phi_6598_ = _e803;
continue;
}
let _e873 = given.uBands[i32((_e822 * 15.99f))];
let _e875 = given.uLow;
let _e881 = (_e818 * 20f);
let _e886 = q_2[1u];
let _e889 = q_2[0u];
q_2[0u] = (_e889 - (((0.006f + (0.006f * _e875)) * sin(((_e744 * (0.5f + (0.2f * _e818))) + _e881))) * (2f - _e886)));
let _e892 = i32((_e818 * 4.999f));
if (_e892 == 0i) {
let _e895 = given.uDrone;
phi_6528_ = _e895;
} else {
if (_e892 == 1i) {
phi_6527_ = _e792;
} else {
if (_e892 == 2i) {
let _e899 = given.uTexture;
phi_6526_ = _e899;
} else {
if (_e892 == 3i) {
let _e902 = given.uPhrase;
phi_6525_ = _e902;
} else {
phi_6525_ = _e747;
}
let _e904 = phi_6525_;
phi_6526_ = _e904;
}
let _e906 = phi_6526_;
phi_6527_ = _e906;
}
let _e908 = phi_6527_;
phi_6528_ = _e908;
}
let _e910 = phi_6528_;
let _e912 = given.uLoop;
let _e916 = fract(((_e912 + _e822) + (0.17f * _e756)));
param_51 = 0.93f;
param_52 = 1f;
param_53 = _e916;
let _e918 = etOff_f((&param_51), (&param_52), (&param_53));
let _e919 = (smoothstep(0f, 0.05f, _e916) * _e918);
let _e923 = given.uOwn[6i];
if (_e923 < 0f) {
phi_6529_ = (1f + (0.97f * _e923));
} else {
phi_6529_ = (1f + _e923);
}
let _e929 = phi_6529_;
let _e930 = ((2.7f * _e916) * _e929);
let _e931 = (0.34f + _e930);
param_54 = vec2<f32>(fract((((_e814 + 0.5f) * 0.19f) + (_e818 * 0.1f))), (0.95f - (0.22f * _e756)));
let _e940 = piece_f((&param_54));
here = _e940;
let _e943 = here[0u];
let _e945 = here[1u];
let _e947 = here[2u];
let _e952 = (_e940.xyz / vec3(max(max(_e943, max(_e945, _e947)), 0.05f)));
let _e956 = here[3u];
let _e962 = etPx;
let _e963 = (_e962 / _e830);
let _e966 = given.uOwn[7i];
let _e969 = (_e750 * exp2((1.3f * _e966)));
let _e972 = inverseSqrt((1f + (_e969 * _e969)));
let _e973 = (_e969 * _e972);
let _e975 = given.uCue;
param_55 = ((_e756 - (5f * (1f - _e975))) * 0.9090909f);
let _e980 = etBell_f((&param_55));
let _e981 = (_e980 * _e975);
let _e982 = (_e754 == 1i);
if _e982 {
phi_6538_ = _e747;
} else {
phi_6538_ = 0f;
}
let _e984 = phi_6538_;
let _e993 = given.uEnergy;
let _e997 = given.uDrone;
let _e1004 = (_e919 * ((((0.25f + (0.12f * sin(((_e744 * (0.7f + _e818)) + (_e822 * 30f))))) + ((0.4f + _e993) * ((0.8f * _e910) + (0.4f * _e997)))) + _e981) + _e984));
let _e1008 = (1f - exp((_e750 * -3f)));
let _e1009 = etTall;
let _e1010 = (_e1009 * _e972);
let _e1013 = q_2[0u];
param_56 = (0.012f - _e963);
param_57 = (0.012f + _e963);
param_58 = abs(_e1013);
let _e1015 = etOff_f((&param_56), (&param_57), (&param_58));
let _e1016 = q_2[1u];
param_59 = (0.8f + _e607);
param_60 = (1.6f + _e607);
let _e1021 = q_2[1u];
param_61 = _e1021;
let _e1022 = etOff_f((&param_59), (&param_60), (&param_61));
let _e1028 = q_2[1u];
let _e1031 = etTall;
let _e1034 = (_e1028 > max(select(0.75f, 1.05f, (_e966 > 0f)), (_e1031 * 1.1f)));
phi_5088_ = _e1034;
if !(_e1034) {
let _e1036 = q_2[0u];
phi_5088_ = (abs(_e1036) > 1.12f);
}
let _e1040 = phi_5088_;
if _e1040 {
phi_6547_ = vec4<f32>(0f, 0f, 0f, 0f);
} else {
let _e1041 = here[3u];
param_62 = _e923;
let _e1045 = etP_f((&param_62));
param_63 = 0.86f;
param_64 = 1f;
param_65 = _e916;
let _e1051 = etOff_f((&param_63), (&param_64), (&param_65));
let _e1053 = q_2;
param_66 = _e1053;
param_67 = _e972;
param_68 = _e973;
param_69 = _e963;
param_70 = _e931;
param_71 = mix(vec3<f32>(0.34f, 0.21f, 0.12f), ((_e952 * _e952) * vec3<f32>(0.46f, 0.36f, 0.3f)), vec3((0.6f * clamp((_e956 * 2f), 0f, 1f))));
param_72 = clamp((_e1041 * 1.6f), 0f, 1f);
param_73 = clamp(_e1004, 0f, 1f);
param_74 = (_e981 + ((0.75f * _e1045) * (0.4f + (0.6f * _e910))));
param_75 = vec2<f32>(_e919, _e1051);
let _e1054 = etCoil_f((&param_66), (&param_67), (&param_68), (&param_69), (&param_70), (&param_71), (&param_72), (&param_73), (&param_74), (&param_75));
phi_6547_ = _e1054;
}
let _e1056 = phi_6547_;
c_6 = _e1056;
let _e1058 = c_6[3u];
let _e1061 = c_6[3u];
let _e1064 = vec3(_e1008);
let _e1066 = ((mix(_e803, vec3<f32>(0.12f, 0.1f, 0.09f), vec3(((((_e1015 * step(_e1010, _e1016)) * _e1022) * _e1008) * 0.8f))) * (1f - _e1058)) + mix((_e671 * _e1061), _e1056.xyz, _e1064));
let _e1071 = (_e818 * 30f);
let _e1075 = q_2[0u];
let _e1076 = q_2[1u];
let _e1080 = q_2[1u];
s_1 = vec2<f32>((_e1075 - (((0.05f * (0.3f + (1.5f * _e873))) * sin(((_e744 * 0.6f) + _e1071))) * (_e1010 - _e1076))), _e1080);
if (_e604 > 0f) {
let _e1085 = s_1[1u];
let _e1088 = s_1[1u];
let _e1096 = s_1[0u];
s_1[0u] = (_e1096 - (((_e604 * 0.05f) * (_e1010 - _e1085)) * sin((((_e1088 * 3f) + (_e744 * 0.5f)) + _e1071))));
}
let _e1099 = s_1[0u];
phi_6569_ = _e1066;
if (abs(_e1099) < (0.1f + (0.25f * _e603))) {
let _e1106 = s_1[0u];
param_76 = (0.006f - _e963);
param_77 = (0.006f + _e963);
param_78 = abs(_e1106);
let _e1108 = etOff_f((&param_76), (&param_77), (&param_78));
let _e1110 = s_1[1u];
let _e1114 = s_1[1u];
let _e1117 = -(_e963);
let _e1118 = s_1[0u];
let _e1119 = s_1[1u];
let _e1121 = (_e818 * 9f);
param_79 = _e1117;
param_80 = _e963;
param_81 = (abs((_e1118 + (0.012f * sin(((_e1119 * 7f) + _e1121))))) - 0.058f);
let _e1128 = etOff_f((&param_79), (&param_80), (&param_81));
let _e1129 = s_1[1u];
let _e1130 = (0.8f * _e604);
param_82 = _e1117;
param_83 = _e963;
param_84 = (abs((_e1129 + ((0.42f + _e1130) * _e972))) - ((0.24f + _e1130) * _e972));
let _e1138 = etOff_f((&param_82), (&param_83), (&param_84));
let _e1139 = (_e1128 * _e1138);
let _e1140 = (_e603 > 0f);
phi_6568_ = _e1139;
if _e1140 {
let _e1143 = s_1;
param_85 = (0.2f - _e963);
param_86 = (0.2f + _e963);
param_87 = length(((_e1143 + vec2<f32>(0f, (0.5f * _e972))) * vec2<f32>(1f, 1.15f)));
let _e1149 = etOff_f((&param_85), (&param_86), (&param_87));
phi_6568_ = mix(_e1139, _e1149, _e603);
}
let _e1152 = phi_6568_;
let _e1155 = given.uKind[_e892];
kc = _e1155;
let _e1157 = kc[0u];
let _e1159 = kc[1u];
let _e1161 = kc[2u];
let _e1166 = (_e1155 / vec3(max(max(_e1157, max(_e1159, _e1161)), 0.05f)));
kc = _e1166;
let _e1169 = s_1[1u];
let _e1172 = s_1[0u];
let _e1174 = s_1[1u];
let _e1183 = given.uKeys;
let _e1193 = ((mix(vec3<f32>(0.72f, 0.16f, 0.1f), (_e1166 * vec3<f32>(0.8f, 0.62f, 0.55f)), vec3<f32>(0.45f, 0.45f, 0.45f)) * ((((0.78f - (0.35f * _e1169)) + ((2.2f * _e1172) * sin(((_e1174 * 5f) + _e1121)))) + (0.3f * _e910)) + ((0.3f * _e1183) * step(0.5f, _e822)))) * (1f - ((0.75f * _e587) * (1f - _e603))));
phi_6566_ = _e1193;
if _e1140 {
let _e1194 = kc;
let _e1202 = s_1;
let _e1205 = (_e1202 + vec2<f32>(0f, (0.5f * _e972)));
phi_6566_ = mix(_e1193, (((vec3<f32>(0.1f, 0.1f, 0.1f) + (_e1194 * 0.75f)) * ((0.5f + (0.5f * _e910)) + (0.35f * _e587))) * (1.15f - (9f * dot(_e1205, _e1205)))), vec3(_e603));
}
let _e1213 = phi_6566_;
phi_6569_ = mix(mix(_e1066, vec3<f32>(0.15f, 0.15f, 0.15f), vec3(((((_e1108 * step(_e1110, _e1010)) * step((-0.2f * _e972), _e1114)) * 0.6f) * _e1008))), mix(_e671, _e1213, _e1064), vec3(_e1152));
}
let _e1222 = phi_6569_;
let _e1224 = (-6.2831855f * (_e930 + -0.16f));
let _e1226 = (1f - (_e931 * 0.125f));
let _e1227 = etTall;
let _e1237 = vec2<f32>((_e1226 * cos(_e1224)), ((((_e1227 * _e931) * 0.125f) * _e972) - ((_e1226 * sin(_e1224)) * _e973)));
let _e1238 = q_2;
let _e1240 = length((_e1238 - _e1237));
let _e1241 = (_e1240 < 1.2f);
phi_6570_ = _e1222;
if _e1241 {
let _e1247 = (-(_e1240) * _e1240);
let _e1257 = q_2[0u];
param_88 = 1f;
param_89 = 1.2f;
param_90 = abs(_e1257);
let _e1259 = etOff_f((&param_88), (&param_89), (&param_90));
phi_6570_ = (_e1222 + (((((_e1222 * vec3<f32>(0.9f, 0.16f, 0f)) * clamp(_e1004, 0f, 1f)) * _e1008) * ((0.5f * exp((_e1247 * 40f))) + ((1.1f * _e984) * exp((_e1247 * 20f))))) * _e1259));
}
let _e1263 = phi_6570_;
phi_6580_ = _e1263;
if ((_e587 > 0f) && _e1241) {
let _e1277 = q_2[0u];
param_91 = 0.8f;
param_92 = 1.2f;
param_93 = abs(_e1277);
let _e1279 = etOff_f((&param_91), (&param_92), (&param_93));
phi_6580_ = (_e1263 + ((((((vec3<f32>(0.5f, 0.17f, 0.04f) * _e587) * clamp((0.25f + _e1004), 0f, 1f)) * _e1008) * _e919) * exp(((-(_e1240) * _e1240) * 12f))) * _e1279));
}
let _e1283 = phi_6580_;
let _e1284 = q_2;
let _e1285 = (_e1284 - _e1237);
up = _e1285;
phi_6585_ = _e1283;
if _e982 {
param_94 = 0.022f;
param_95 = 0.03f;
param_96 = length(((_e1285 - (vec2<f32>(0.12f, (-0.9f * _e748)) * _e748)) * vec2<f32>(1f, 1.8f)));
let _e1292 = etOff_f((&param_94), (&param_95), (&param_96));
phi_6585_ = mix(_e1283, vec3<f32>(0.42f, 0.4f, 0.38f), vec3(((_e1292 * smoothstep(0f, 0.2f, _e747)) * smoothstep(0f, 0.15f, _e748))));
}
let _e1300 = phi_6585_;
let _e1301 = (_e754 < 3i);
phi_5568_ = _e1301;
if _e1301 {
let _e1303 = up[1u];
phi_5568_ = (_e1303 > 0f);
}
let _e1306 = phi_5568_;
phi_5574_ = _e1306;
if _e1306 {
let _e1308 = up[1u];
phi_5574_ = (_e1308 < 1.8f);
}
let _e1311 = phi_5574_;
phi_5589_ = _e1311;
if _e1311 {
let _e1313 = up[0u];
let _e1315 = up[1u];
let _e1319 = up[1u];
phi_5589_ = (abs((_e1313 - (0.06f * _e1315))) < (0.12f + (0.12f * _e1319)));
}
let _e1324 = phi_5589_;
phi_6599_ = _e1300;
if _e1324 {
let _e1326 = up[1u];
let _e1328 = up[1u];
let _e1332 = given.uPhrase;
let _e1336 = up[1u];
let _e1344 = up[1u];
let _e1346 = up[1u];
let _e1357 = given.uMic;
let _e1360 = up[1u];
let _e1364 = up[0u];
let _e1366 = ((_e1364 - (((0.06f * _e1326) + ((_e1328 * ((0.025f + (0.05f * _e873)) + (0.07f * _e1332))) * sin((((_e1336 * 7f) - (_e744 * 0.8f)) + _e881)))) + ((_e1344 * 0.02f) * sin(((_e1346 * 15f) - (_e744 * 1.1f)))))) / ((0.008f + _e963) + (((0.018f + (0.05f * _e792)) + (0.03f * _e1357)) * _e1360)));
let _e1371 = up[1u];
let _e1384 = up[1u];
param_97 = 0.2f;
param_98 = 1.8f;
let _e1387 = up[1u];
param_99 = _e1387;
let _e1388 = etOff_f((&param_97), (&param_98), (&param_99));
param_100 = 0.9f;
param_101 = 1.6f;
let _e1390 = q_2[1u];
param_102 = _e1390;
let _e1391 = etOff_f((&param_100), (&param_101), (&param_102));
phi_6599_ = mix(_e1300, ((_e671 * 1.15f) + vec3<f32>(0.08f, 0.08f, 0.08f)), vec3(clamp(((((((_e1008 * _e919) * (exp((-(_e1366) * _e1366)) * (0.6f + (0.4f * sin((((_e1366 * 2.5f) + (_e1371 * 9f)) - (_e744 * 0.5f))))))) * smoothstep(0f, 0.05f, _e1384)) * _e1388) * _e1391) * 0.8f), 0f, 1f)));
}
let _e1398 = phi_6599_;
phi_6598_ = _e1398;
continue;
} else {
break;
}
continuing {
let _e1400 = phi_6598_;
let _e1408 = local_1;
phi_6519_ = _e1408;
phi_6517_ = _e1400;
phi_6516_ = (_e754 - 1i);
}
}
let _e1403 = local;
return _e1403;
}
fn band_f(x_3: ptr<function, f32>) -> f32 {
let _e492 = (*x_3);
let _e494 = (clamp(_e492, 0f, 1f) * 15f);
let _e496 = i32(floor(_e494));
let _e499 = given.uBands[_e496];
let _e504 = given.uBands[min((_e496 + 1i), 15i)];
return mix(_e499, _e504, fract(_e494));
}
fn etSmoke_f(q_3: ptr<function, vec2<f32>>, carry: ptr<function, f32>) -> f32 {
var param_103: f32;
var param_104: f32;
var param_105: f32;
var param_106: f32;
var param_107: f32;
var param_108: f32;
var param_109: f32;
var phi_6366_: f32;
var phi_6365_: i32;
var local_2: f32;
var local_3: f32;
let _e501 = (*q_3)[1u];
if ((_e501 < 0f) || (_e501 > 0.95f)) {
return 0f;
}
let _e506 = given.uTime;
let _e509 = (*q_3)[0u];
let _e510 = (*carry);
let _e515 = given.uLevel;
param_103 = (_e501 * 1.5f);
let _e519 = band_f((&param_103));
let _e521 = ((0.012f + (0.05f * _e515)) + (0.1f * _e519));
let _e523 = (0.22f * _e501);
let _e528 = given.uMic;
let _e549 = given.uPhrase;
let _e550 = (0.12f * _e501);
let _e568 = ((_e509 - ((_e510 * smoothstep(0f, 0.5f, _e501)) * 0.8f)) - (((((_e501 * (0.16f + _e523)) - ((0.06f * _e528) * _e501)) + ((_e501 * _e521) * sin(((_e501 * 8f) - (_e506 * 0.7f))))) + (((0.5f * _e501) * _e521) * sin((((_e501 * 17f) - (_e506 * 1.1f)) + 1.3f)))) + ((_e549 * (_e501 * (_e550 + 0.03f))) * sin((((_e501 * 24f) - (_e506 * 1.5f)) + (2f * sin(((_e501 * 7f) - (_e506 * 0.4f)))))))));
let _e570 = given.uPad;
let _e574 = given.uSpace;
let _e578 = (0.0025f + (((0.035f + (0.07f * _e570)) + (0.02f * _e574)) * _e501));
let _e580 = (0.0014f + (0.012f * _e501));
if (abs(_e568) > ((_e578 * 1.5f) + (_e580 * 3f))) {
return 0f;
}
phi_6366_ = 0f;
phi_6365_ = 0i;
loop {
let _e587 = phi_6366_;
let _e589 = phi_6365_;
local_2 = _e587;
if (_e589 < 2i) {
let _e591 = f32(_e589);
let _e600 = (((_e501 * (11f + (4f * _e591))) - (_e506 * (0.8f + (0.17f * _e591)))) + (_e591 * 2f));
let _e607 = (_e578 * (sin(_e600) + (0.35f * sin(((_e600 * 2.3f) + 1f)))));
let _e619 = (_e578 * (sin(((_e600 + 1.4f) + sin(((_e501 * 5f) - (_e506 * 0.31f))))) - (0.3f * sin((_e600 * 1.7f)))));
let _e620 = min(_e607, _e619);
let _e621 = max(_e607, _e619);
param_104 = (_e621 - _e580);
param_105 = (_e621 + _e580);
param_106 = _e568;
let _e627 = etOff_f((&param_104), (&param_105), (&param_106));
let _e630 = ((_e568 - _e607) / _e580);
let _e632 = ((_e568 - _e619) / _e580);
local_3 = (_e587 + ((((smoothstep((_e620 - _e580), (_e620 + _e580), _e568) * _e627) * (0.25f + ((0.6f * _e580) / ((_e621 - _e620) + _e580)))) + (0.42f * exp((-(_e630) * _e630)))) + (0.28f * exp((-(_e632) * _e632)))));
continue;
} else {
break;
}
continuing {
let _e664 = local_3;
phi_6366_ = _e664;
phi_6365_ = (_e589 + 1i);
}
}
let _e652 = local_2;
param_107 = 0.55f;
param_108 = 0.95f;
param_109 = _e501;
let _e660 = etOff_f((&param_107), (&param_108), (&param_109));
return ((((_e652 * 0.55f) * smoothstep(0f, 0.02f, _e501)) * exp((_e501 * -1.5f))) * _e660);
}
fn etFrom_f(u: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_110: f32;
let _e495 = given.uOwn[1i];
param_110 = _e495;
let _e496 = etP_f((&param_110));
let _e497 = (0.20944f * _e496);
let _e498 = etPan;
let _e500 = (*u);
(*u) = (_e500 - (vec2<f32>(5f, 4f) + _e498));
if (_e496 > 0f) {
let _e504 = (*u)[1u];
let _e508 = (*u)[0u];
let _e512 = (*u)[1u];
let _e515 = (*u)[0u];
(*u) = ((vec2<f32>((exp((_e497 * _e504)) * sin((_e497 * _e508))), (((exp((_e497 * _e512)) * cos((_e497 * _e515))) - 1f) + (_e496 * _e496))) / vec2(_e497)) / vec2((1f + (1.15f * _e496))));
}
let _e529 = (*u);
return _e529;
}
fn etScreen_f(u_1: ptr<function, vec2<f32>>, turn_1: ptr<function, mat2x2<f32>>, zoom: ptr<function, f32>) -> vec2<f32> {
var q_4: vec2<f32>;
var param_111: vec2<f32>;
var param_112: f32;
var param_113: f32;
var param_114: f32;
var param_115: f32;
let _e500 = (*u_1);
param_111 = _e500;
let _e501 = etFrom_f((&param_111));
let _e502 = etCell;
let _e504 = (*turn_1);
q_4 = (((_e501 * _e502) * _e504) + vec2<f32>(0.03f, 0f));
let _e509 = given.uOwn[7i];
if (_e509 != 0f) {
param_112 = _e509;
let _e511 = etP_f((&param_112));
let _e512 = (1.15f * _e511);
param_113 = -(_e509);
let _e514 = etP_f((&param_113));
let _e515 = (1f - _e514);
let _e518 = q_4[1u];
param_114 = _e509;
let _e519 = etP_f((&param_114));
let _e522 = (*zoom);
let _e524 = (_e518 / ((1.1f + (0.7f * _e519)) * _e522));
let _e527 = max((1f + (_e512 * _e524)), 0.05f);
param_115 = ((_e527 * _e527) + ((_e515 * 0.6f) * _e524));
let _e533 = etP_f((&param_115));
let _e536 = ((2f * _e524) / (_e527 + sqrt(_e533)));
let _e538 = q_4[0u];
let _e543 = (*zoom);
return vec2<f32>(((_e538 * max((1f - (_e512 * _e536)), 0.1f)) / (_e543 * (1f + ((0.15f * _e515) * _e536)))), _e536);
}
let _e550 = q_4[1u];
let _e552 = (*zoom);
let _e558 = (sqrt(max((1f + ((0.6f * _e550) / (1.1f * _e552))), 0f)) - 1f);
let _e561 = q_4[0u];
let _e562 = (*zoom);
return vec2<f32>((_e561 / (_e562 * (1f + (_e558 * 0.5f)))), (_e558 * 3.3333333f));
}
fn hash22_f(p_4: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_116: vec2<f32>;
var param_117: vec2<f32>;
let _e494 = (*p_4);
param_116 = _e494;
let _e495 = hash21_f((&param_116));
let _e496 = (*p_4);
param_117 = ((_e496 + vec2(_e495)) + vec2<f32>(17.3f, 17.3f));
let _e500 = hash21_f((&param_117));
return vec2<f32>(_e495, _e500);
}
fn etByte_f(four: ptr<function, u32>, i: ptr<function, i32>) -> i32 {
let _e493 = (*four);
let _e494 = (*i);
return bitcast<i32>(((_e493 >> u32(bitcast<u32>((8i * (_e494 & 3i))))) & 255u));
}
fn etStep_f(i_1: ptr<function, i32>) -> vec2<f32> {
var param_118: u32;
var param_119: i32;
let _e495 = (*i_1);
(*i_1) = (_e495 - (i32(floor((f32(_e495) / f32(80i)))) * 80i));
let _e503 = (*i_1);
let _e506 = (*i_1);
let _e512 = table_0[(_e503 >> u32(4i))][((_e506 >> u32(2i)) & 3i)];
param_118 = _e512;
let _e513 = (*i_1);
param_119 = _e513;
let _e514 = etByte_f((&param_118), (&param_119));
return vec2<f32>(f32((_e514 - (i32(floor((f32(_e514) / f32(10i)))) * 10i))), f32((_e514 / 10i)));
}
fn etLine_f(u_2: ptr<function, vec2<f32>>) -> vec2<f32> {
var c_7: vec2<f32>;
var param_120: u32;
var param_121: i32;
var a_1: vec2<f32>;
var param_122: i32;
var b_1: vec2<f32>;
var param_123: i32;
var f_1: vec2<f32>;
var phi_593_: bool;
var phi_601_: bool;
var phi_609_: bool;
var phi_6361_: f32;
var phi_6359_: f32;
var phi_6360_: f32;
var phi_6358_: f32;
let _e501 = (*u_2);
let _e502 = floor(_e501);
c_7 = _e502;
let _e504 = c_7[0u];
let _e505 = (_e504 < 0f);
phi_593_ = _e505;
if !(_e505) {
let _e508 = c_7[1u];
phi_593_ = (_e508 < 0f);
}
let _e511 = phi_593_;
phi_601_ = _e511;
if !(_e511) {
let _e513 = c_7[0u];
phi_601_ = (_e513 > 9f);
}
let _e516 = phi_601_;
phi_609_ = _e516;
if !(_e516) {
let _e519 = c_7[1u];
phi_609_ = (_e519 > 7f);
}
let _e522 = phi_609_;
if _e522 {
return vec2<f32>(9f, 0f);
}
let _e524 = c_7[1u];
let _e527 = c_7[0u];
let _e529 = ((i32(_e524) * 10i) + i32(_e527));
let _e537 = table_1[(_e529 >> u32(4i))][((_e529 >> u32(2i)) & 3i)];
param_120 = _e537;
param_121 = _e529;
let _e538 = etByte_f((&param_120), (&param_121));
param_122 = (_e538 + 79i);
let _e540 = etStep_f((&param_122));
let _e541 = (_e540 - _e502);
a_1 = _e541;
param_123 = (_e538 + 1i);
let _e543 = etStep_f((&param_123));
let _e544 = (_e543 - _e502);
b_1 = _e544;
let _e545 = (*u_2);
let _e547 = ((_e545 - _e502) - vec2<f32>(0.5f, 0.5f));
f_1 = _e547;
if (dot(_e541, _e544) < -0.5f) {
let _e551 = a_1[0u];
let _e553 = f_1[1u];
let _e556 = a_1[1u];
let _e558 = f_1[0u];
return vec2<f32>(((_e551 * _e553) - (_e556 * _e558)), ((f32(_e538) + 0.5f) + dot(_e547, _e544)));
}
let _e566 = dot(_e547, _e541);
let _e567 = dot(_e547, _e544);
let _e569 = a_1[0u];
let _e571 = b_1[1u];
let _e574 = a_1[1u];
let _e576 = b_1[0u];
let _e580 = etR;
let _e582 = etR;
if ((_e566 < _e580) && (_e567 < _e582)) {
let _e585 = etR;
let _e587 = etR;
let _e592 = etR;
let _e594 = etR;
let _e595 = etR;
let _e598 = etR;
phi_6360_ = ((0.5f - _e592) + (_e594 * atan2(((_e595 - _e566) + 0.0001f), ((_e598 - _e567) + 0.0001f))));
phi_6358_ = (_e585 - length((vec2<f32>(_e566, _e567) - vec2(_e587))));
} else {
if (_e566 > _e567) {
phi_6361_ = (0.5f - _e566);
phi_6359_ = _e567;
} else {
let _e606 = etLen;
phi_6361_ = ((_e606 - 0.5f) + _e567);
phi_6359_ = _e566;
}
let _e610 = phi_6361_;
let _e612 = phi_6359_;
phi_6360_ = _e610;
phi_6358_ = _e612;
}
let _e614 = phi_6360_;
let _e616 = phi_6358_;
let _e619 = etLen;
return vec2<f32>((_e616 * sign(((_e569 * _e571) - (_e574 * _e576)))), (f32(_e538) + (_e614 / _e619)));
}
fn etRake_f(v: ptr<function, vec2<f32>>) -> f32 {
var param_124: vec2<f32>;
var phi_6363_: f32;
let _e493 = (*v);
param_124 = _e493;
let _e494 = etLine_f((&param_124));
let _e496 = abs(_e494.x);
if (_e496 > 2f) {
let _e498 = (*v);
phi_6363_ = (0.5f + length(max((abs((_e498 - vec2<f32>(5f, 4f))) - vec2<f32>(5f, 4f)), vec2<f32>(0f, 0f))));
} else {
phi_6363_ = min(_e496, 0.5f);
}
let _e507 = phi_6363_;
return sin((_e507 * 25.132742f));
}
fn etBehind_f(s_2: ptr<function, f32>) -> f32 {
var phi_6362_: f32;
let _e493 = given.uLoop;
let _e495 = (*s_2);
let _e497 = etShift;
let _e498 = (((_e493 * 80f) - _e495) + _e497);
let _e502 = (_e498 - (floor((_e498 / 80f)) * 80f));
if (_e502 > 72f) {
phi_6362_ = (_e502 - 80f);
} else {
phi_6362_ = _e502;
}
let _e506 = phi_6362_;
return _e506;
}
fn etHigh_f(u_3: ptr<function, vec2<f32>>, w: ptr<function, f32>) -> f32 {
var l: vec2<f32>;
var param_125: vec2<f32>;
var param_126: f32;
var param_127: vec2<f32>;
var param_128: vec2<f32>;
var param_129: f32;
var param_130: f32;
var param_131: f32;
var param_132: f32;
var param_133: f32;
var param_134: vec2<f32>;
var phi_6364_: f32;
let _e504 = (*u_3);
param_125 = _e504;
let _e505 = etLine_f((&param_125));
l = _e505;
let _e507 = l[0u];
if (abs(_e507) > 0.5f) {
return 0f;
}
let _e511 = l[1u];
param_126 = _e511;
let _e512 = etBehind_f((&param_126));
let _e513 = (*u_3);
param_127 = (_e513 * 5f);
let _e515 = noise_f((&param_127));
let _e517 = (*u_3);
param_128 = (_e517 * 15f);
let _e519 = noise_f((&param_128));
let _e523 = (*w);
let _e525 = (*w);
let _e527 = l[0u];
param_129 = (_e523 - 0.065f);
param_130 = (_e525 + 0.075f);
param_131 = (abs(_e527) + (((_e515 * 0.04f) + (_e519 * 0.06f)) - 0.05f));
let _e530 = etOff_f((&param_129), (&param_130), (&param_131));
let _e533 = given.uOwn[6i];
param_132 = -(_e533);
let _e535 = etP_f((&param_132));
let _e536 = (1f - _e535);
let _e539 = given.uOwn[4i];
phi_6364_ = _e530;
if (_e539 < 0f) {
let _e541 = l[1u];
let _e546 = l[0u];
let _e548 = (*w);
let _e552 = (vec2<f32>(((fract((_e541 * 3f)) - 0.5f) * 0.33333334f), _e546) / vec2((0.13f + (0.15f * _e548))));
param_133 = (1f - dot(_e552, _e552));
let _e555 = etP_f((&param_133));
phi_6364_ = mix(_e530, sqrt(_e555), -(_e539));
}
let _e560 = phi_6364_;
let _e566 = l[1u];
let _e568 = l[0u];
param_134 = vec2<f32>((_e566 * 7f), (_e568 * 8f));
let _e571 = noise_f((&param_134));
let _e573 = given.uTexture;
return (_e560 * mix(mix(1f, (0.66f - (((0.2f + (0.4f * _e573)) * _e571) * _e571)), (_e536 * smoothstep(-0.1f, 0.5f, _e512))), mix(0.12f, 1f, smoothstep(53f, 64f, _e512)), (_e536 * smoothstep(46f, 52f, _e512))));
}
fn hash11_f(n: ptr<function, f32>) -> f32 {
let _e492 = (*n);
return fract((sin((_e492 * 127.1f)) * 43758.547f));
}
fn etHand_f(u_4: ptr<function, vec2<f32>>) -> vec2<f32> {
var phi_6357_: vec2<f32>;
let _e494 = given.uOwn[1i];
if (_e494 < 0f) {
let _e498 = (*u_4)[1u];
let _e502 = (*u_4)[0u];
let _e508 = (*u_4)[0u];
let _e511 = (*u_4)[1u];
phi_6357_ = (vec2<f32>(sin((((_e498 * 0.62f) + 2f) + (0.8f * sin((_e502 * 0.45f))))), sin((((_e508 * 0.57f) + 1f) + (0.7f * sin((_e511 * 0.5f)))))) * (-0.8f * _e494));
} else {
phi_6357_ = vec2<f32>(0f, 0f);
}
let _e520 = phi_6357_;
let _e522 = (*u_4)[1u];
let _e526 = (*u_4)[0u];
let _e532 = (*u_4)[0u];
let _e535 = (*u_4)[1u];
let _e544 = (*u_4)[1u];
let _e547 = (*u_4)[0u];
return ((_e520 + (vec2<f32>(sin((((_e522 * 1.7f) + 1f) + (0.6f * sin((_e526 * 0.9f))))), sin((((_e532 * 1.5f) + 0.4f) + (0.7f * sin((_e535 * 1.1f)))))) * 0.085f)) + (vec2<f32>(sin((_e544 * 4.1f)), sin(((_e547 * 3.7f) + 2f))) * 0.012f));
}
fn etTo_f(w_1: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_135: f32;
var param_136: f32;
var k: vec2<f32>;
let _e497 = given.uOwn[1i];
param_135 = _e497;
let _e498 = etP_f((&param_135));
let _e501 = given.uOwn[0i];
param_136 = _e501;
let _e502 = etP_f((&param_136));
let _e503 = (0.20944f * _e498);
if (_e498 > 0f) {
let _e505 = (*w_1);
(*w_1) = ((_e505 * (1f + (1.15f * _e498))) - vec2<f32>(0f, ((_e498 * _e498) / _e503)));
let _e514 = (*w_1)[1u];
let _e519 = (*w_1)[0u];
etF = vec2<f32>((1f + (_e503 * _e514)), ((_e498 * -0.20944f) * _e519));
let _e522 = etF;
let _e524 = max(length(_e522), 0.001f);
let _e526 = etF[1u];
let _e528 = etF[0u];
(*w_1) = (vec2<f32>(-(atan2(_e526, (_e528 + 0.000001f))), log(_e524)) / vec2(_e503));
let _e536 = etF;
etF = (_e536 / vec2(_e524));
}
if ((_e498 + _e502) > 0f) {
let _e542 = (1f - max(_e498, _e502));
let _e546 = (vec2<f32>(10f, 8f) + vec2(((7f * _e542) * _e542)));
let _e547 = (*w_1);
k = floor(((_e547 / _e546) + vec2<f32>(0.5f, 0.5f)));
if (_e502 == 0f) {
k[1u] = 0f;
}
let _e555 = given.uOwn[2i];
if (_e555 <= 0f) {
let _e557 = k;
k = clamp(_e557, vec2<f32>(-1f, -1f), vec2<f32>(1f, 1f));
}
let _e559 = k;
let _e561 = (*w_1);
(*w_1) = (_e561 - (_e559 * _e546));
let _e564 = k[0u];
let _e566 = k[1u];
let _e567 = (_e564 + _e566);
if ((_e567 - (floor((_e567 / 2f)) * 2f)) > 0.5f) {
let _e573 = (*w_1);
(*w_1) = -(_e573);
let _e575 = etF;
etF = -(_e575);
}
let _e577 = k;
let _e578 = dot(_e577, vec2<f32>(29f, 47f));
etShift = (_e578 - (floor((_e578 / 80f)) * 80f));
}
let _e583 = (*w_1);
let _e585 = etPan;
return ((_e583 + vec2<f32>(5f, 4f)) + _e585);
}
fn etPlace_f(s_3: ptr<function, f32>) -> vec2<f32> {
var param_137: i32;
var param_138: i32;
var param_139: i32;
let _e495 = (*s_3);
(*s_3) = (_e495 - (floor((_e495 / 80f)) * 80f));
let _e500 = (*s_3);
let _e501 = i32(_e500);
let _e502 = (*s_3);
let _e504 = (_e502 - f32(_e501));
param_137 = _e501;
let _e505 = etStep_f((&param_137));
param_138 = (_e501 + 79i);
let _e507 = etStep_f((&param_138));
let _e508 = (_e507 - _e505);
param_139 = (_e501 + 1i);
let _e510 = etStep_f((&param_139));
let _e511 = (_e510 - _e505);
if (dot(_e508, _e511) < -0.5f) {
return ((_e505 + vec2<f32>(0.5f, 0.5f)) + (_e511 * (_e504 - 0.5f)));
}
let _e518 = etLen;
let _e519 = (_e504 * _e518);
let _e520 = etR;
if (_e519 < (0.5f - _e520)) {
return ((_e505 + vec2<f32>(0.5f, 0.5f)) + (_e508 * (0.5f - _e519)));
}
let _e527 = etLen;
let _e529 = etR;
if (_e519 > ((_e527 - 0.5f) + _e529)) {
let _e533 = etLen;
return ((_e505 + vec2<f32>(0.5f, 0.5f)) + (_e511 * ((_e519 - _e533) + 0.5f)));
}
let _e539 = etR;
let _e541 = etR;
let _e542 = (((_e519 - 0.5f) + _e539) / _e541);
let _e544 = etR;
let _e545 = etR;
let _e551 = etR;
let _e552 = etR;
return (((_e505 + vec2<f32>(0.5f, 0.5f)) + (_e508 * (_e544 - (_e545 * sin(_e542))))) + (_e511 * (_e551 - (_e552 * cos(_e542)))));
}
fn rot_f(a_2: ptr<function, f32>) -> mat2x2<f32> {
let _e492 = (*a_2);
let _e493 = cos(_e492);
let _e494 = (*a_2);
let _e495 = sin(_e494);
return mat2x2<f32>(vec2<f32>(_e493, -(_e495)), vec2<f32>(_e495, _e493));
}
fn etMaze_f(p_5: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_140: f32;
var param_141: f32;
var param_142: f32;
var param_143: f32;
var param_144: f32;
var param_145: f32;
var param_146: f32;
var param_147: f32;
var param_148: f32;
var param_149: f32;
var param_150: f32;
var m: vec2<f32>;
var param_151: vec2<f32>;
var L: vec2<f32>;
var param_152: f32;
var bx: vec2<f32>;
var bl: vec2<f32>;
var param_153: f32;
var param_154: f32;
var param_155: f32;
var param_156: vec2<f32>;
var param_157: vec2<f32>;
var param_158: vec2<f32>;
var param_159: vec2<f32>;
var param_160: vec2<f32>;
var param_161: vec2<f32>;
var param_162: vec2<f32>;
var param_163: vec2<f32>;
var param_164: vec2<f32>;
var param_165: vec2<f32>;
var l_1: vec2<f32>;
var param_166: vec2<f32>;
var param_167: f32;
var here_1: vec4<f32>;
var gu: vec2<f32>;
var param_168: f32;
var param_169: vec2<f32>;
var param_170: vec2<f32>;
var param_171: f32;
var param_172: vec2<f32>;
var param_173: vec2<f32>;
var param_174: vec2<f32>;
var param_175: vec2<f32>;
var param_176: vec2<f32>;
var param_177: f32;
var param_178: vec2<f32>;
var param_179: f32;
var param_180: vec2<f32>;
var param_181: f32;
var param_182: vec2<f32>;
var param_183: f32;
var param_184: vec2<f32>;
var param_185: f32;
var param_186: f32;
var param_187: f32;
var lane: vec2<f32>;
var param_188: f32;
var param_189: f32;
var param_190: f32;
var param_191: vec2<f32>;
var param_192: vec2<f32>;
var param_193: f32;
var param_194: f32;
var param_195: f32;
var param_196: f32;
var param_197: vec2<f32>;
var param_198: vec2<f32>;
var param_199: f32;
var param_200: f32;
var param_201: f32;
var param_202: f32;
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
var param_213: vec2<f32>;
var param_214: vec2<f32>;
var param_215: vec2<f32>;
var param_216: vec2<f32>;
var param_217: f32;
var param_218: f32;
var param_219: f32;
var param_220: f32;
var param_221: f32;
var param_222: f32;
var param_223: f32;
var param_224: vec2<f32>;
var param_225: f32;
var param_226: vec2<f32>;
var param_227: vec2<f32>;
var param_228: f32;
var param_229: f32;
var w_2: vec2<f32>;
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
var param_240: f32;
var param_241: vec2<f32>;
var hh: vec2<f32>;
var param_242: vec2<f32>;
var param_243: vec2<f32>;
var param_244: vec2<f32>;
var f_2: vec2<f32>;
var param_245: f32;
var fs: vec2<f32>;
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
var param_256: vec2<f32>;
var param_257: vec2<f32>;
var e: vec2<f32>;
var param_258: vec2<f32>;
var param_259: mat2x2<f32>;
var param_260: f32;
var far: vec2<f32>;
var param_261: f32;
var param_262: vec2<f32>;
var param_263: mat2x2<f32>;
var param_264: f32;
var param_265: f32;
var param_266: vec2<f32>;
var param_267: f32;
var fl: vec2<f32>;
var param_268: vec2<f32>;
var param_269: f32;
var param_270: f32;
var param_271: f32;
var param_272: f32;
var param_273: f32;
var param_274: f32;
var phi_6368_: f32;
var phi_6371_: vec2<f32>;
var phi_6369_: i32;
var phi_6375_: vec2<f32>;
var phi_6373_: i32;
var phi_6374_: vec2<f32>;
var phi_6382_: f32;
var phi_6380_: f32;
var phi_6383_: f32;
var phi_6436_: f32;
var phi_2360_: bool;
var phi_6400_: f32;
var phi_6388_: vec2<f32>;
var phi_6396_: f32;
var phi_6415_: vec3<f32>;
var phi_6420_: vec3<f32>;
var phi_6445_: f32;
var phi_6443_: f32;
var phi_6440_: f32;
var phi_6429_: vec3<f32>;
var phi_6446_: f32;
var phi_6455_: f32;
var phi_6452_: vec3<f32>;
var phi_6448_: vec2<f32>;
var phi_6449_: vec2<f32>;
var phi_6486_: vec2<f32>;
var phi_6481_: vec3<f32>;
var phi_6458_: i32;
var phi_6492_: vec3<f32>;
var phi_6480_: vec3<f32>;
var phi_6459_: vec2<f32>;
var phi_6477_: i32;
var phi_6482_: vec3<f32>;
var phi_6485_: vec3<f32>;
var phi_6483_: i32;
var phi_6484_: vec3<f32>;
var local_4: vec2<f32>;
var local_5: vec2<f32>;
var local_6: vec2<f32>;
var local_7: vec3<f32>;
var local_8: vec3<f32>;
var local_9: vec3<f32>;
var local_10: vec3<f32>;
let _e644 = given.uRes[0u];
let _e647 = given.uRes[1u];
let _e648 = (_e644 / _e647);
let _e649 = (_e648 < 1f);
if _e649 {
phi_6368_ = max(1f, (1.16f / _e648));
} else {
phi_6368_ = max(1f, (1.35f / _e648));
}
let _e655 = phi_6368_;
let _e658 = given.uOwn[7i];
param_140 = -(_e658);
let _e660 = etP_f((&param_140));
let _e663 = given.uOwn[3i];
param_141 = -(_e663);
let _e665 = etP_f((&param_141));
param_142 = _e663;
let _e666 = etP_f((&param_142));
let _e669 = given.uOwn[2i];
param_143 = -(_e669);
let _e671 = etP_f((&param_143));
let _e674 = given.uOwn[4i];
param_144 = _e674;
let _e675 = etP_f((&param_144));
let _e678 = given.uOwn[5i];
param_145 = -(_e678);
let _e680 = etP_f((&param_145));
param_146 = (select(0.12f, 1.44f, _e649) + (0.66f * _e660));
let _e684 = rot_f((&param_146));
let _e685 = (*p_5);
let _e688 = (*p_5)[1u];
phi_6371_ = (((_e685 * vec2<f32>(1f, 1.1f)) * (1f + (0.15f * _e688))) * _e655);
if (_e658 != 0f) {
let _e694 = (*p_5);
param_147 = _e658;
let _e695 = etP_f((&param_147));
let _e702 = (*p_5)[1u];
param_148 = _e658;
let _e706 = etP_f((&param_148));
let _e708 = (*p_5)[1u];
phi_6371_ = ((((_e694 * vec2<f32>(1f, (1.1f + (0.7f * _e695)))) * (1f + ((0.15f * (1f - _e660)) * _e702))) / vec2(max((1f - ((1.15f * _e706) * _e708)), 0.1f))) * _e655);
}
let _e716 = phi_6371_;
let _e719 = given.uOwn[0i];
let _e720 = -(_e719);
let _e725 = etCell;
etCell = (_e725 * exp2((_e720 * select(1.15f, 1.45f, (_e719 > 0f)))));
if (_e719 < 0f) {
phi_6369_ = -3i;
loop {
let _e729 = phi_6369_;
if (_e729 < 4i) {
let _e732 = given.uLoop;
param_149 = (((_e732 * 80f) + (5f * f32(_e729))) + 80f);
let _e738 = etPlace_f((&param_149));
let _e741 = etPan;
etPan = (_e741 + ((_e738 - vec2<f32>(5f, 4f)) * vec2<f32>(0.14285715f, 0.14285715f)));
continue;
} else {
break;
}
continuing {
phi_6369_ = (_e729 + 1i);
}
}
let _e746 = given.uOwn[1i];
param_150 = _e746;
let _e747 = etP_f((&param_150));
let _e750 = etPan;
etPan = (_e750 * (_e720 * (1f - _e747)));
}
let _e753 = (_e684 * (_e716 - vec2<f32>(0.03f, 0f)));
m = _e753;
let _e754 = etCell;
param_151 = (_e753 / vec2(_e754));
let _e757 = etTo_f((&param_151));
let _e758 = (_e684 * vec2<f32>(-0.8240419f, 0.5665288f));
L = _e758;
let _e759 = etF;
let _e762 = L[1u];
let _e764 = etF[0u];
let _e767 = L[0u];
let _e769 = etF[1u];
let _e772 = vec2<f32>(dot(_e758, _e759), ((_e762 * _e764) - (_e767 * _e769)));
param_152 = _e669;
let _e773 = etP_f((&param_152));
let _e776 = (vec2<f32>(0.62f, 0.5f) + vec2((2f * _e773)));
let _e779 = length(_e753);
let _e782 = vec2(_e671);
let _e783 = mix((abs(_e753) - _e776), vec2((_e779 - 0.6f)), _e782);
bx = _e783;
let _e787 = bx[0u];
let _e789 = bx[1u];
let _e793 = ((length(max(_e783, vec2<f32>(0f, 0f))) + min(max(_e787, _e789), 0f)) - 0.02f);
let _e795 = (_e753 + (_e758 * 0.03f));
let _e801 = mix((abs(_e795) - _e776), vec2((length(_e795) - 0.6f)), _e782);
bl = _e801;
let _e805 = bl[0u];
let _e807 = bl[1u];
let _e810 = (length(max(_e801, vec2<f32>(0f, 0f))) + min(max(_e805, _e807), 0f));
let _e813 = (*p_5)[0u];
let _e815 = (*p_5)[1u];
let _e819 = given.uTime;
let _e823 = (((_e813 * 0.8f) - (_e815 * 0.62f)) + (0.012f * sin((_e819 * 0.05f))));
let _e825 = given.uSpace;
let _e827 = (0.05f + (0.05f * _e825));
param_153 = ((_e823 - 0.34f) / _e827);
let _e830 = etBell_f((&param_153));
param_154 = ((_e823 + 0.2f) / _e827);
let _e833 = etBell_f((&param_154));
let _e842 = given.uTone;
let _e847 = given.uLoop;
let _e848 = (_e847 * 80f);
let _e849 = etShift;
param_155 = (_e848 + _e849);
let _e851 = etPlace_f((&param_155));
param_156 = _e851;
let _e852 = etHand_f((&param_156));
param_157 = (_e851 - _e852);
let _e854 = etHand_f((&param_157));
let _e855 = (_e851 - _e854);
let _e858 = given.uOwn[1i];
phi_6374_ = _e855;
if (_e858 < 0f) {
phi_6375_ = _e855;
phi_6373_ = 0i;
loop {
let _e861 = phi_6375_;
let _e863 = phi_6373_;
local_5 = _e861;
if (_e863 < 6i) {
param_158 = _e861;
let _e865 = etHand_f((&param_158));
local_4 = (_e851 - _e865);
continue;
} else {
break;
}
continuing {
let _e1787 = local_4;
phi_6375_ = _e1787;
phi_6373_ = (_e863 + 1i);
}
}
let _e1791 = local_5;
phi_6374_ = _e1791;
}
let _e869 = phi_6374_;
let _e871 = length((_e757 - _e869));
let _e874 = exp((_e871 * -0.33f));
let _e875 = (*p_5)[1u];
let _e879 = given.uLevel;
let _e883 = given.uHits;
let _e893 = (mix((((1.06f - (0.52f * smoothstep(-0.4f, 0.95f, _e823))) * (1f - (0.16f * (_e830 + _e833)))) * (0.96f + (0.08f * _e842))), ((0.17f + (0.05f * _e875)) + (_e874 * ((0.8f + (0.5f * _e879)) + (0.7f * _e883)))), _e666) * (1f - ((0.25f * _e665) * smoothstep(0.1f, 0.6f, _e823))));
if (_e793 < 0f) {
let _e895 = etCell;
let _e898 = ((_e753 / vec2(_e895)) + vec2<f32>(5f, 4f));
let _e899 = (_e898 * 0.55f);
param_159 = _e899;
let _e900 = noise_f((&param_159));
param_160 = (_e899 + (_e758 * 0.35f));
let _e903 = noise_f((&param_160));
let _e906 = ((_e898 * 1.9f) + vec2<f32>(3f, 3f));
param_161 = _e906;
let _e907 = noise_f((&param_161));
param_162 = (_e906 + (_e758 * 0.3f));
let _e910 = noise_f((&param_162));
let _e914 = (_e898 * 22f);
param_163 = _e914;
let _e915 = noise_f((&param_163));
param_164 = (_e914 + (_e758 * 0.6f));
let _e918 = noise_f((&param_164));
let _e919 = (_e915 - _e918);
param_165 = _e757;
let _e920 = etHand_f((&param_165));
let _e921 = (_e757 + _e920);
param_166 = _e921;
let _e922 = etLine_f((&param_166));
l_1 = _e922;
let _e924 = l_1[1u];
param_167 = _e924;
let _e925 = etBehind_f((&param_167));
let _e926 = l_1[1u];
let _e928 = fract((_e926 * 0.0125f));
here_1 = vec4<f32>(0f, 0f, 0f, 0f);
param_168 = 0.6f;
let _e929 = rot_f((&param_168));
gu = ((_e929 * _e757) * 26f);
let _e933 = gu[1u];
let _e937 = gu[0u];
gu[0u] = (_e937 + (0.37f * floor(_e933)));
let _e939 = gu;
let _e940 = floor(_e939);
param_169 = _e940;
let _e941 = hash21_f((&param_169));
param_170 = (_e940 + vec2<f32>(71.3f, 71.3f));
let _e943 = hash21_f((&param_170));
let _e944 = gu;
let _e954 = (1f - (1.7f * length((((_e944 - _e940) - vec2<f32>(0.5f, 0.5f)) - (vec2<f32>((_e941 - 0.5f), (_e943 - 0.5f)) * 0.3f)))));
let _e955 = (_e674 < 0f);
phi_6382_ = _e941;
phi_6380_ = _e943;
if _e955 {
let _e956 = l_1[1u];
param_171 = (floor((_e956 * 3f)) + 9f);
let _e960 = hash11_f((&param_171));
let _e962 = mix(_e941, _e960, -(_e674));
phi_6382_ = _e962;
phi_6380_ = _e962;
}
let _e964 = phi_6382_;
let _e966 = phi_6380_;
let _e968 = l_1[0u];
phi_6383_ = 0.17f;
if (abs(_e968) < 0.5f) {
param_172 = vec2<f32>(_e928, 0.2f);
let _e972 = piece_f((&param_172));
param_173 = vec2<f32>(_e928, 0.5f);
let _e975 = piece_f((&param_173));
param_174 = vec2<f32>(_e928, 0.8f);
let _e979 = piece_f((&param_174));
let _e981 = ((_e972.w + _e975.w) + _e979.w);
let _e990 = l_1[0u];
param_175 = vec2<f32>(fract((_e928 + ((_e966 - 0.5f) * 0.004f))), clamp(((0.5f + (_e990 * 1.6470588f)) + (0.5f * (_e964 - 0.5f))), 0f, 1f));
let _e999 = piece_f((&param_175));
here_1 = _e999;
phi_6383_ = (0.17f + (0.11f * (1f - exp((_e981 * -1.2f)))));
}
let _e1003 = phi_6383_;
param_176 = _e921;
param_177 = _e1003;
let _e1004 = etHigh_f((&param_176), (&param_177));
param_178 = (_e921 + (_e772 * 0.1f));
param_179 = _e1003;
let _e1007 = etHigh_f((&param_178), (&param_179));
param_180 = (_e921 + (_e772 * 0.26f));
param_181 = _e1003;
let _e1010 = etHigh_f((&param_180), (&param_181));
let _e1013 = max((_e1010 - 0.25f), (_e1007 - 0.1f));
phi_6436_ = _e1013;
if (_e665 > 0f) {
param_182 = (_e921 + (_e772 * 0.42f));
param_183 = _e1003;
let _e1017 = etHigh_f((&param_182), (&param_183));
param_184 = (_e921 + (_e772 * 0.58f));
param_185 = _e1003;
let _e1020 = etHigh_f((&param_184), (&param_185));
phi_6436_ = max(_e1013, (_e665 * max(_e1017, _e1020)));
}
let _e1025 = phi_6436_;
let _e1026 = (_e666 > 0f);
phi_2360_ = _e1026;
if _e1026 {
let _e1029 = given.uOwn[6i];
phi_2360_ = (_e1029 > 0f);
}
let _e1032 = phi_2360_;
phi_6400_ = _e893;
if _e1032 {
let _e1035 = given.uOwn[6i];
let _e1038 = l_1[0u];
let _e1039 = abs(_e1038);
param_186 = _e925;
let _e1042 = etP_f((&param_186));
param_187 = -(_e925);
let _e1046 = etP_f((&param_187));
phi_6400_ = (_e893 + (((_e666 * _e1035) * 0.5f) * exp((((_e1039 * -5f) - (_e1042 * 0.14285715f)) - (9f * _e1046)))));
}
let _e1053 = phi_6400_;
let _e1054 = bx[0u];
let _e1055 = bx[1u];
if (_e1054 > _e1055) {
phi_6388_ = _e753.yx;
} else {
phi_6388_ = _e753;
}
let _e1059 = phi_6388_;
lane = _e1059;
let _e1060 = bx[0u];
let _e1061 = bx[1u];
let _e1062 = max(_e1060, _e1061);
param_188 = -0.014f;
param_189 = -0.004f;
param_190 = _e1062;
let _e1064 = etOff_f((&param_188), (&param_189), (&param_190));
if (_e671 > 0f) {
let _e1068 = lane[0u];
let _e1070 = m[1u];
let _e1072 = m[0u];
lane[0u] = mix(_e1068, (0.58f * atan2(_e1070, (_e1072 + 0.00001f))), _e671);
}
let _e1078 = lane[0u];
let _e1079 = lane;
param_191 = (_e1079 * 60f);
let _e1081 = noise_f((&param_191));
let _e1085 = lane[0u];
param_192 = vec2<f32>(floor((_e1085 * 12f)), 3f);
let _e1089 = noise_f((&param_192));
param_193 = ((_e1062 + 0.066f) * 285.71426f);
let _e1095 = etBell_f((&param_193));
phi_6396_ = _e919;
if (_e680 > 0f) {
let _e1098 = etPx;
let _e1101 = etCell;
param_194 = 0.1f;
param_195 = 0.35f;
param_196 = (((4f * _e1098) * _e655) / _e1101);
let _e1103 = etOff_f((&param_194), (&param_195), (&param_196));
param_197 = (_e921 + (_e772 * 0.03f));
let _e1107 = etRake_f((&param_197));
param_198 = _e921;
let _e1108 = etRake_f((&param_198));
param_199 = -0.1f;
param_200 = -0.06f;
param_201 = _e1062;
let _e1114 = etOff_f((&param_199), (&param_200), (&param_201));
phi_6396_ = (_e919 + (((((6f * _e680) * _e1103) * (_e1107 - _e1108)) * (1f - smoothstep(0f, 0.3f, _e1004))) * _e1114));
}
let _e1118 = phi_6396_;
let _e1128 = etPx;
param_202 = 0.8f;
param_203 = 2.2f;
param_204 = ((330f * _e1128) * _e655);
let _e1131 = etOff_f((&param_202), (&param_203), (&param_204));
param_205 = -0.04f;
param_206 = 0.03f;
param_207 = -(_e810);
let _e1140 = etOff_f((&param_205), (&param_206), (&param_207));
let _e1143 = (((vec3<f32>(0.885f, 0.875f, 0.86f) * _e1053) * ((((1f + ((0.28f * (1f + (1.8f * _e665))) * ((_e900 - _e903) + (0.5f * (_e907 - _e910))))) + (0.12f * _e1118)) + (((0.1f * (smoothstep(-0.062f, -0.054f, _e1062) * _e1064)) * sin((((_e1078 + (0.0016f * _e1081)) * 330f) + (2f * _e1089)))) * _e1131)) - (0.16f * _e1095))) * (vec3<f32>(1f, 1f, 1f) - (vec3<f32>(0.42f, 0.4f, 0.36f) * _e1140)));
let _e1144 = smoothstep(0.12f, 0.4f, _e1004);
phi_6445_ = 0f;
phi_6443_ = 0f;
phi_6440_ = 0f;
phi_6429_ = _e1143;
if (_e1144 > 0f) {
let _e1148 = given.uOwn[6i];
param_208 = -(_e1148);
let _e1150 = etP_f((&param_208));
let _e1151 = (1f - _e1150);
let _e1157 = (_e964 * 8f);
let _e1160 = smoothstep(_e1157, (_e1157 + 2f), (_e925 - 54f));
let _e1161 = (3f * _e964);
let _e1166 = here_1;
let _e1169 = here_1[0u];
let _e1171 = here_1[1u];
let _e1173 = here_1[2u];
let _e1178 = (_e1166.xyz / vec3(max(max(_e1169, max(_e1171, _e1173)), 0.05f)));
let _e1181 = (0.5f * _e966);
let _e1191 = here_1[3u];
let _e1196 = mix((mix(vec3<f32>(0.43f, 0.275f, 0.15f), vec3<f32>(0.25f, 0.14f, 0.07f), vec3(_e966)) * ((0.72f + (_e1181 * _e964)) + (0.3f * _e954))), ((_e1178 * vec3<f32>(0.8f, 0.7f, 0.62f)) * (0.5f + _e1181)), vec3((clamp((_e1191 * 2f), 0f, 1f) * 0.62f)));
phi_6415_ = _e1196;
if _e955 {
let _e1199 = here_1[3u];
let _e1205 = l_1[1u];
param_209 = (floor((_e1205 * 3f)) + 3f);
let _e1209 = hash11_f((&param_209));
let _e1216 = l_1[1u];
let _e1221 = l_1[0u];
param_210 = 0.02f;
param_211 = 0.055f;
param_212 = length((vec2<f32>(((fract((_e1216 * 3f)) - 0.5f) * 0.33333334f), _e1221) - vec2<f32>(0.02f, 0.04f)));
let _e1225 = etOff_f((&param_210), (&param_211), (&param_212));
phi_6415_ = mix(_e1196, (((mix(vec3<f32>(0.3f, 0.22f, 0.16f), ((_e1178 * _e1178) * 0.75f), vec3(clamp((0.3f + (_e1199 * 2f)), 0f, 1f))) * (0.45f + (0.75f * _e1209))) * (0.5f + (0.8f * _e1004))) + vec3((0.7f * _e1225))), vec3(-(_e674)));
}
let _e1233 = phi_6415_;
phi_6420_ = _e1233;
if (_e675 > 0f) {
param_213 = ((_e921 * 1.6f) + vec2<f32>((0.05f * _e819), 3f));
let _e1239 = noise_f((&param_213));
param_214 = ((_e921 * 5f) - vec2((0.07f * _e819)));
let _e1245 = noise_f((&param_214));
let _e1250 = here_1[3u];
phi_6420_ = mix(_e1233, mix((vec3<f32>(0.05f, 0.075f, 0.09f) + (((_e1178 * 0.4f) * _e1178) * clamp((_e1250 * 2f), 0f, 1f))), vec3<f32>(0.8f, 0.84f, 0.85f), vec3((smoothstep(0.42f, 0.75f, ((_e1239 * 0.7f) + (0.3f * _e1245))) * 0.75f))), vec3(_e675));
}
let _e1262 = phi_6420_;
let _e1273 = l_1[1u];
param_215 = (_e921 * 5f);
let _e1276 = noise_f((&param_215));
let _e1279 = l_1[0u];
param_216 = vec2<f32>(((_e1273 * 9f) + (2f * _e1276)), (_e1279 * 5f));
let _e1282 = noise_f((&param_216));
let _e1284 = given.uTexture;
let _e1300 = (_e1144 * mix(1f, (_e1160 * smoothstep(0f, 0.4f, (_e954 + smoothstep(56f, 66f, _e925)))), (_e1151 * smoothstep((46f + _e1161), (50f + _e1161), _e925))));
phi_6445_ = _e1282;
phi_6443_ = _e1160;
phi_6440_ = _e1300;
phi_6429_ = mix(_e1143, (mix(_e1262, ((mix(vec3<f32>(0.17f, 0.16f, 0.155f), vec3<f32>(0.69f, 0.68f, 0.665f), vec3(smoothstep(0.2f, 3.2f, (_e925 + _e964)))) * ((0.82f + ((0.28f * _e966) * _e964)) + (0.12f * _e954))) * (1f - ((0.1f + (0.3f * _e1284)) * smoothstep(0.6f, 0.8f, _e1282)))), vec3(((_e1151 * smoothstep(0.05f, 0.7f, (_e925 + (0.35f * (_e964 - 0.5f))))) * (1f - _e1160)))) * ((1f + (0.22f * _e1118)) * min((_e1053 * 1.06f), 1f))), vec3(_e1300));
}
let _e1310 = phi_6445_;
let _e1312 = phi_6443_;
let _e1314 = phi_6440_;
let _e1316 = phi_6429_;
param_217 = 0.5f;
param_218 = 1f;
param_219 = _e1007;
let _e1328 = etOff_f((&param_217), (&param_218), (&param_219));
let _e1343 = given.uEnergy;
let _e1346 = given.uDrone;
let _e1351 = given.uMic;
let _e1357 = (((0.5f + (0.05f * sin((_e819 * 0.8f)))) + ((0.5f + _e1343) * ((0.5f * (_e879 + _e1346)) + (0.2f * _e1351)))) + (1.2f * _e883));
param_220 = (((_e925 - 0.1f) + (0.25f * (_e964 - 0.5f))) / (0.2f + (0.18f * _e1346)));
let _e1365 = etBell_f((&param_220));
let _e1367 = l_1[0u];
param_221 = 0.1f;
param_222 = 0.35f;
param_223 = abs(_e1367);
let _e1369 = etOff_f((&param_221), (&param_222), (&param_223));
param_224 = ((_e757 * 7f) + (vec2<f32>(sin((_e819 * 0.19f)), cos((_e819 * 0.15f))) * 2f));
let _e1379 = noise_f((&param_224));
let _e1382 = (((_e1365 * _e1314) * _e1369) * (0.55f + (0.6f * _e1379)));
let _e1385 = given.uOwn[6i];
phi_6446_ = _e1382;
if (_e1385 > 0f) {
param_225 = _e925;
let _e1390 = etP_f((&param_225));
param_226 = (_e921 * 4f);
let _e1396 = noise_f((&param_226));
param_227 = (_e921 * 11f);
let _e1399 = noise_f((&param_227));
phi_6446_ = max(_e1382, ((((_e1385 * _e1314) * smoothstep(-0.3f, 0.1f, _e925)) * exp((_e1390 * -0.06666667f))) * (0.3f + (1.2f * smoothstep(0.35f, 0.75f, ((_e1396 * 0.6f) + (0.4f * _e1399)))))));
}
let _e1408 = phi_6446_;
let _e1410 = given.uCue;
param_228 = ((_e925 - (46f * (1f - _e1410))) * 0.2857143f);
let _e1415 = etBell_f((&param_228));
param_229 = (_e871 * 0.6f);
let _e1424 = etBell_f((&param_229));
let _e1425 = (_e883 * _e1424);
let _e1428 = clamp(((_e1408 * _e1357) * 1.1f), 0f, 1f);
let _e1443 = mix(mix(((_e1316 * clamp((1f + ((0.75f * (_e1004 - _e1007)) * (1f - (2f * _e675)))), 0.45f, 1.3f)) * (vec3<f32>(1f, 1f, 1f) - ((vec3<f32>(0.5f, 0.48f, 0.44f) + (vec3<f32>(0.25f, 0.22f, 0.16f) * _e665)) * smoothstep(0.02f, 0.5f, mix((_e1025 - _e1004), ((((_e1004 - _e1328) - 0.45f) * 1.2f) - 0.35f), _e675))))), ((vec3<f32>(0.75f, 0.1f, 0.02f) + (vec3<f32>(0.25f, 0.42f, 0.1f) * _e1428)) + ((((vec3<f32>(0f, 0.26f, 0.3f) * _e1428) * _e1428) * _e1428) * _e1428)), vec3(clamp((_e1408 * 1.8f), 0f, 1f))), vec3<f32>(0.86f, 0.23f, 0.06f), vec3(clamp((((((_e1415 * _e1410) * _e1314) * (1f - _e1312)) * (0.4f + (0.8f * _e1310))) * 1.1f), 0f, 1f)));
phi_6455_ = _e1053;
phi_6452_ = (_e1443 + (((_e1443 * vec3<f32>(0.5f, 0.13f, 0f)) * ((_e1357 * ((0.4f * exp(((-(_e871) * _e871) * 1.3f))) + (0.16f * exp((_e871 * -0.9f))))) + (0.9f * _e1425))) - ((_e1443 * vec3<f32>(0f, 0.25f, 0.42f)) * _e1425)));
} else {
param_230 = 0.12f;
let _e1461 = rot_f((&param_230));
w_2 = ((_e1461 * _e716) * 84f);
let _e1465 = w_2[1u];
let _e1471 = w_2[0u];
let _e1473 = w_2[1u];
let _e1477 = w_2[1u];
param_231 = vec2<f32>(((_e1471 * 0.5f) + (floor(_e1473) * 7.3f)), (floor(_e1477) * 3.1f));
let _e1481 = noise_f((&param_231));
let _e1487 = etPx;
param_232 = 0.3f;
param_233 = 0.9f;
param_234 = ((84f * _e1487) * _e655);
let _e1490 = etOff_f((&param_232), (&param_233), (&param_234));
param_235 = -0.02f;
param_236 = 0.05f;
param_237 = (_e810 - 0.048f);
let _e1495 = etOff_f((&param_235), (&param_236), (&param_237));
phi_6455_ = _e893;
phi_6452_ = (((mix(vec3<f32>(0.47f, 0.42f, 0.32f), vec3<f32>(0.57f, 0.515f, 0.4f), vec3(_e1481)) * mix(0.95f, (0.86f + (0.16f * smoothstep(0f, 0.8f, (abs((fract(_e1465) - 0.5f)) * 2f)))), _e1490)) * _e893) * (1f - (0.55f * _e1495)));
}
let _e1500 = phi_6455_;
let _e1502 = phi_6452_;
let _e1503 = etPx;
let _e1506 = etPx;
param_238 = (-(_e1503) * _e655);
param_239 = (_e1506 * _e655);
param_240 = (abs(_e793) - 0.017f);
let _e1510 = etOff_f((&param_238), (&param_239), (&param_240));
let _e1511 = bx[0u];
let _e1512 = bx[1u];
if (_e1511 > _e1512) {
let _e1515 = m[0u];
phi_6448_ = vec2<f32>(sign(_e1515), 0f);
} else {
let _e1519 = m[1u];
phi_6448_ = vec2<f32>(0f, sign(_e1519));
}
let _e1523 = phi_6448_;
phi_6449_ = _e1523;
if (_e671 > 0f) {
phi_6449_ = mix(_e1523, (_e753 / vec2(max(_e779, 0.01f))), _e782);
}
let _e1530 = phi_6449_;
let _e1532 = (dot(_e1530, _e758) * _e793);
param_241 = (_e753 * 90f);
let _e1537 = noise_f((&param_241));
let _e1558 = (((mix(_e1502, (((vec3<f32>(0.14f, 0.085f, 0.065f) * ((1f + (_e1532 * 41.176468f)) + (0.3f * _e1537))) + (vec3<f32>(0.9f, 0.9f, 1f) * (0.22f * smoothstep(0.35f, 0.8f, (_e1532 * 58.823524f))))) * _e1500), vec3(_e1510)) * mix(vec3<f32>(0.84f, 0.92f, 1.07f), vec3<f32>(1.05f, 1f, 0.93f), vec3(smoothstep(0.5f, 1.05f, _e1500)))) * mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(1.3f, 0.84f, 0.5f), vec3((_e666 * _e874)))) * mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(1.1f, 0.97f, 0.8f), vec3(_e665)));
phi_6480_ = _e1558;
if (_e678 > 0f) {
phi_6486_ = ((_e753 * 11f) + vec2<f32>(40f, 40f));
phi_6481_ = _e1558;
phi_6458_ = 0i;
loop {
let _e1563 = phi_6486_;
let _e1565 = phi_6481_;
let _e1567 = phi_6458_;
local_8 = _e1565;
if (_e1567 < 2i) {
let _e1569 = floor(_e1563);
param_242 = (_e1569 + vec2<f32>(9f, 9f));
let _e1571 = hash22_f((&param_242));
hh = _e1571;
param_243 = (_e1569 + vec2<f32>(31f, 31f));
let _e1573 = hash21_f((&param_243));
let _e1574 = (_e1573 * 6.2831855f);
param_244 = (_e1569 + vec2<f32>(5f, 5f));
let _e1579 = hash21_f((&param_244));
let _e1584 = hh[1u];
let _e1587 = (((0.34f * sqrt(max(_e678, 0.0001f))) * step(_e1579, (0.5f * _e678))) * (0.6f + (0.4f * _e1584)));
param_245 = _e1574;
let _e1588 = rot_f((&param_245));
let _e1597 = ((_e1588 * (((_e1563 - _e1569) - vec2<f32>(0.5f, 0.5f)) - ((_e1571 - vec2<f32>(0.5f, 0.5f)) * 0.34f))) / vec2(max(_e1587, 0.001f)));
f_2 = _e1597;
param_246 = _e1574;
let _e1598 = rot_f((&param_246));
let _e1601 = (_e1597 + ((_e1598 * _e758) * 0.3f));
fs = _e1601;
let _e1603 = f_2[0u];
let _e1611 = fs[0u];
phi_6492_ = _e1565;
if (_e1587 > 0f) {
param_247 = -0.1f;
param_248 = 0.35f;
param_249 = (length((_e1601 * vec2<f32>(1f, (1.6f + (0.6f * _e1611))))) - 1f);
let _e1619 = etOff_f((&param_247), (&param_248), (&param_249));
let _e1625 = given.uKind[3i];
let _e1628 = given.uKind[1i];
let _e1630 = hh[0u];
let _e1636 = f_2[1u];
let _e1639 = f_2[1u];
param_250 = (_e1639 * 9f);
let _e1641 = etBell_f((&param_250));
let _e1644 = f_2[0u];
let _e1646 = f_2[0u];
param_251 = -0.06f;
param_252 = 0.06f;
param_253 = (length((_e1597 * vec2<f32>(1f, (1.6f + (0.6f * _e1603))))) - 1f);
let _e1652 = etOff_f((&param_251), (&param_252), (&param_253));
phi_6492_ = mix((_e1565 * (1f - (0.4f * _e1619))), (((vec3<f32>(0.15f, 0.15f, 0.15f) + (mix(_e1625, _e1628, vec3(_e1630)) * 0.85f)) * (((0.75f + (0.3f * _e1636)) - (0.18f * _e1641)) + ((0.25f * _e1644) * _e1646))) * min(_e1500, 1.1f)), vec3(_e1652));
}
let _e1656 = phi_6492_;
param_254 = 0.9f;
let _e1657 = rot_f((&param_254));
local_6 = (((_e1657 * _e1563) * 1.23f) + vec2<f32>(17f, 17f));
local_7 = _e1656;
continue;
} else {
break;
}
continuing {
let _e1813 = local_6;
phi_6486_ = _e1813;
let _e1816 = local_7;
phi_6481_ = _e1816;
phi_6458_ = (_e1567 + 1i);
}
}
let _e1821 = local_8;
phi_6480_ = _e1821;
}
let _e1663 = phi_6480_;
let _e1664 = etShift;
phi_6459_ = _e869;
if (_e1664 > 0f) {
param_255 = _e848;
let _e1666 = etPlace_f((&param_255));
param_256 = _e1666;
let _e1667 = etHand_f((&param_256));
param_257 = (_e1666 - _e1667);
let _e1669 = etHand_f((&param_257));
phi_6459_ = (_e1666 - _e1669);
}
let _e1672 = phi_6459_;
param_258 = _e1672;
param_259 = _e684;
param_260 = _e655;
let _e1673 = etScreen_f((&param_258), (&param_259), (&param_260));
e = _e1673;
far = vec2<f32>(0f, 0f);
phi_6477_ = -2i;
loop {
let _e1675 = phi_6477_;
if (_e1675 <= 2i) {
param_261 = ((_e848 + (3f * f32(_e1675))) + 80f);
let _e1681 = etPlace_f((&param_261));
param_262 = _e1681;
param_263 = _e684;
param_264 = _e655;
let _e1682 = etScreen_f((&param_262), (&param_263), (&param_264));
let _e1684 = far;
far = (_e1684 + (_e1682 * 0.2f));
continue;
} else {
break;
}
continuing {
phi_6477_ = (_e1675 + 1i);
}
}
let _e1687 = (*p_5);
let _e1688 = (_e1687 - _e1673);
let _e1689 = dot(_e1688, vec2<f32>(0.848f, -0.53f));
phi_6482_ = _e1663;
if (_e1689 > 0f) {
param_265 = (dot(_e1688, vec2<f32>(0.53f, 0.848f)) / (0.006f + (0.05f * _e1689)));
let _e1695 = etBell_f((&param_265));
phi_6482_ = (_e1663 * (1f - (((0.1f * _e1695) * exp((_e1689 * -5f))) * smoothstep(0f, 0.03f, _e1689))));
}
let _e1706 = phi_6482_;
let _e1707 = (*p_5);
let _e1710 = far[0u];
let _e1712 = e[0u];
param_266 = (_e1707 - _e1673);
param_267 = (_e1710 - _e1712);
let _e1714 = etSmoke_f((&param_266), (&param_267));
let _e1718 = (1f - _e883);
let _e1719 = (*p_5);
fl = ((_e1719 - _e1673) - vec2<f32>((0.02f + (0.05f * _e1718)), (-0.012f - ((0.06f * _e1718) * _e1718))));
let _e1729 = fl[1u];
fl[1u] = (_e1729 * 1.7f);
let _e1731 = fl;
param_268 = (_e1731 * 300f);
let _e1734 = noise_f((&param_268));
param_269 = 0.0055f;
param_270 = 0.0075f;
param_271 = (length(_e1731) + (0.003f * _e1734));
let _e1737 = etOff_f((&param_269), (&param_270), (&param_271));
let _e1743 = mix(mix(_e1706, vec3<f32>(0.43f, 0.475f, 0.54f), vec3(clamp(_e1714, 0f, 1f))), vec3<f32>(0.36f, 0.34f, 0.33f), vec3(((_e1737 * smoothstep(0f, 0.2f, _e883)) * smoothstep(0f, 0.15f, _e1718))));
let _e1745 = given.uKeys;
phi_6484_ = _e1743;
if (_e1745 > 0.01f) {
phi_6485_ = _e1743;
phi_6483_ = 0i;
loop {
let _e1748 = phi_6485_;
let _e1750 = phi_6483_;
local_10 = _e1748;
if (_e1750 < 5i) {
let _e1752 = f32(_e1750);
let _e1756 = fract(((_e819 * 0.9f) + (_e1752 * 0.2f)));
let _e1758 = ((_e1752 * 2.4f) + 0.7f);
let _e1768 = (*p_5);
param_272 = 0.0012f;
param_273 = 0.0032f;
param_274 = length((_e1768 - (_e1673 + (vec2<f32>(cos(_e1758), ((sin(_e1758) * 0.7f) + 0.5f)) * (0.01f + (0.07f * _e1756))))));
let _e1771 = etOff_f((&param_272), (&param_273), (&param_274));
local_9 = mix(_e1748, vec3<f32>(1f, 0.5f, 0.12f), vec3(clamp((((_e1771 * _e1745) * (1f - _e1756)) * 1.4f), 0f, 1f)));
continue;
} else {
break;
}
continuing {
let _e1827 = local_9;
phi_6485_ = _e1827;
phi_6483_ = (_e1750 + 1i);
}
}
let _e1831 = local_10;
phi_6484_ = _e1831;
}
let _e1781 = phi_6484_;
return _e1781;
}
fn render_f(p_6: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_275: f32;
var param_276: vec2<f32>;
var param_277: vec2<f32>;
var phi_6625_: f32;
var phi_6626_: vec3<f32>;
let _e497 = given.uRes[1u];
etPx = (1f / _e497);
let _e501 = given.uOwn[1i];
param_275 = -(_e501);
let _e503 = etP_f((&param_275));
etR = (0.24f + (0.2f * _e503));
let _e506 = etR;
let _e509 = etR;
etLen = ((1f - (2f * _e506)) + (1.5707964f * _e509));
etTall = (0.6f * exp2((_e501 * select(1.9f, 1.2f, (_e501 > 0f)))));
if (_e501 == 0f) {
phi_6625_ = 1.1662f;
} else {
let _e518 = etTall;
let _e519 = etTall;
phi_6625_ = sqrt((1f + (_e518 * _e519)));
}
let _e524 = phi_6625_;
etPitch = _e524;
let _e526 = given.uVar;
if (_e526 < 0.5f) {
let _e528 = (*p_6);
param_276 = _e528;
let _e529 = etMaze_f((&param_276));
phi_6626_ = _e529;
} else {
let _e530 = (*p_6);
param_277 = _e530;
let _e531 = etHall_f((&param_277));
phi_6626_ = _e531;
}
let _e533 = phi_6626_;
return _e533;
}
fn worldStand_f(p_7: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_278: f32;
var phi_6627_: f32;
let _e495 = given.uStand[0u];
param_278 = _e495;
let _e496 = rot_f((&param_278));
let _e497 = (*p_7);
(*p_7) = (_e496 * _e497);
let _e501 = given.uBend[0u];
if (_e501 > 1.5f) {
let _e503 = (6.2831855f / _e501);
let _e504 = (*p_7);
let _e505 = length(_e504);
if (_e505 > 0.00001f) {
let _e508 = (*p_7)[1u];
let _e510 = (*p_7)[0u];
phi_6627_ = atan2(_e508, _e510);
} else {
phi_6627_ = 0f;
}
let _e513 = phi_6627_;
let _e520 = abs(((_e513 - (floor((_e513 / _e503)) * _e503)) - (3.1415927f / _e501)));
(*p_7) = (vec2<f32>(cos(_e520), sin(_e520)) * _e505);
}
let _e527 = given.uBend[1u];
let _e529 = (*p_7);
let _e530 = (*p_7);
let _e535 = (*p_7);
(*p_7) = (_e535 * max(0.2f, (1f + ((0.55f * _e527) * dot(_e529, _e530)))));
let _e539 = given.uBend[2u];
let _e542 = (*p_7)[1u];
let _e545 = given.uTime;
let _e549 = (*p_7)[1u];
let _e557 = (*p_7)[0u];
let _e562 = (*p_7)[0u];
let _e571 = (*p_7);
(*p_7) = (_e571 + (vec2<f32>((sin(((_e542 * 9f) + (_e545 * 0.53f))) + (0.6f * sin(((_e549 * 21f) - (_e545 * 0.71f))))), (sin(((_e557 * 8f) - (_e545 * 0.47f))) + (0.6f * sin(((_e562 * 19f) + (_e545 * 0.67f)))))) * (0.02f * _e539)));
let _e573 = (*p_7);
let _e576 = given.uStand[3u];
let _e580 = given.uStand;
return ((_e573 / vec2(_e576)) + _e580.yz);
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
var phi_6355_: vec2<f32>;
var phi_6356_: vec3<f32>;
etCell = 0.094f;
etR = 0.24f;
etShift = 0f;
etPan = vec2<f32>(0f, 0f);
etF = vec2<f32>(1f, 0f);
etDim = vec3<f32>(1f, 1f, 1f);
let _e500 = gl_FragCoord_1[0u];
let _e503 = given.uRes[1u];
let _e505 = gl_FragCoord_1[1u];
let _e507 = gl_FragCoord_1;
let _e512 = vec4<f32>(_e500, (_e503 - _e505), _e507.z, _e507.w).xy;
let _e514 = given.uRes;
let _e518 = ((_e512 - (_e514 * 0.5f)) / vec2(_e503));
let _e520 = given.uSize;
let _e523 = (_e518 / vec2((0.5f + _e520)));
let _e525 = given.uWorld;
let _e526 = (_e525 > 0.5f);
phi_6355_ = _e523;
if _e526 {
param_279 = _e523;
let _e527 = worldStand_f((&param_279));
phi_6355_ = _e527;
}
let _e529 = phi_6355_;
param_280 = _e529;
let _e530 = render_f((&param_280));
let _e531 = max(_e530, vec3<f32>(0f, 0f, 0f));
phi_6356_ = _e531;
if _e526 {
param_281 = _e531;
param_282 = _e518;
let _e532 = worldColour_f((&param_281), (&param_282));
phi_6356_ = _e532;
}
let _e534 = phi_6356_;
param_283 = _e534;
let _e536 = given.uHue;
param_284 = _e536;
let _e537 = hueShift_f((&param_283), (&param_284));
param_285 = _e537;
let _e538 = grade_f((&param_285));
let _e540 = given.uTime;
param_286 = (_e512 + vec2((fract(_e540) * 91.7f)));
let _e545 = hash21_f((&param_286));
let _e550 = clamp((_e538 + vec3(((_e545 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e550.x, _e550.y, _e550.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
