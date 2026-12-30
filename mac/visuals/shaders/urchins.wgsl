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
var<private> UC_ROW: f32;
var<private> UC_Q: f32;
var<private> UC_5_: f32;
var<private> ucQ: f32;
@group(0) @binding(0)
var<storage> given: U;
var<private> ucSp: f32;
var<private> ucOld: f32;
var<private> ucNight: f32;
var<private> ucDye: f32;
var<private> ucDark: f32;
var<private> ucMany: f32;
var<private> ucOne: f32;
var<private> ucDeep: f32;
var<private> ucLie: f32;
var<private> ucTop: f32;
var<private> ucMore: bool;
var<private> UC_LAMP: vec3<f32>;
var<private> ucWarm: vec3<f32>;
var<private> ucWide: f32;
var<private> ucSs: array<vec4<f32>, 5>;
var<private> UC_AX: array<vec3<f32>, 5>;
var<private> UC_B: array<vec3<f32>, 5>;
var<private> UC_C: array<vec3<f32>, 5>;
@group(0) @binding(1)
var uMapT: texture_2d<f32>;
@group(0) @binding(2)
var uMapS: sampler;
var<private> ucGain: f32;
var<private> ucLv: f32;
var<private> ucRing: f32;
var<private> ucFifth: f32;
var<private> ucLd: vec3<f32>;
var<private> ucC: vec3<f32>;
var<private> ucD: f32;
var<private> ucL: vec3<f32>;
var<private> ucSun: vec3<f32>;
var<private> ucSky: vec3<f32>;
var<private> ucRd: vec3<f32>;
var<private> ucPo: f32;
var<private> ucBo: f32;
var<private> ucK2_: vec2<f32>;
var<private> ucHole: f32;
var<private> ucRo: vec3<f32>;
var<private> ucAt: array<vec2<f32>, 3>;
var<private> ucBy: array<vec4<f32>, 3>;
var<private> ucTg: f32;
var<private> ucM: vec3<f32>;
var<private> ucK: i32;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e485 = (*p);
(*p) = fract((_e485 * vec2<f32>(105.354f, 406.228f)));
let _e488 = (*p);
let _e489 = (*p);
let _e492 = (*p);
(*p) = (_e492 + vec2(dot(_e488, (_e489 + vec2<f32>(47.04f, 47.04f)))));
let _e496 = (*p)[0u];
let _e498 = (*p)[1u];
return fract((_e496 * _e498));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e485 = (*c);
let _e493 = (*c)[2u];
let _e497 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e485.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e497)) * _e493);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e487 = (*c_1);
let _e492 = (*c_1);
let _e498 = (*c_1)[2u];
let _e500 = (*c_1)[1u];
let _e503 = mix(vec4<f32>(_e487.z, _e487.y, -1f, 0.6666667f), vec4<f32>(_e492.y, _e492.z, 0f, -0.33333334f), vec4(step(_e498, _e500)));
q = _e503;
let _e506 = (*c_1)[0u];
let _e511 = (*c_1)[0u];
let _e516 = q[0u];
let _e517 = (*c_1)[0u];
r = mix(vec4<f32>(_e503.x, _e503.y, _e503.w, _e506), vec4<f32>(_e511, _e503.y, _e503.z, _e503.x), vec4(step(_e516, _e517)));
let _e522 = r[0u];
let _e524 = r[3u];
let _e526 = r[1u];
let _e528 = (_e522 - min(_e524, _e526));
let _e530 = r[2u];
let _e531 = r[3u];
let _e532 = r[1u];
let _e539 = r[0u];
let _e542 = r[0u];
return vec3<f32>(abs((_e530 + ((_e531 - _e532) / ((6f * _e528) + 0.000001f)))), (_e528 / (_e539 + 0.000001f)), _e542);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_6618_: bool;
let _e489 = given.uCalm;
let _e490 = (_e489 <= 0f);
phi_6618_ = _e490;
if _e490 {
let _e492 = given.uPull;
phi_6618_ = (_e492 <= 0f);
}
let _e495 = phi_6618_;
if _e495 {
let _e496 = (*c_2);
return _e496;
}
let _e497 = (*c_2);
param = _e497;
let _e498 = gradeToHsv_f((&param));
h = _e498;
let _e500 = given.uArcMid;
let _e502 = given.uArcWide;
let _e504 = h[0u];
let _e512 = h[1u];
let _e515 = h[2u];
param_1 = vec3<f32>(fract((_e500 + (_e502 * sin((6.2831855f * (_e504 - 0.32f)))))), (_e512 * 0.9f), _e515);
let _e517 = gradeToRgb_f((&param_1));
let _e518 = (*c_2);
let _e520 = given.uPull;
(*c_2) = mix(_e518, _e517, vec3(_e520));
let _e523 = (*c_2);
let _e525 = (*c_2);
(*c_2) = mix(_e525, vec3(dot(_e523, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e489));
let _e529 = min(_e489, 0.5f);
let _e530 = (*c_2);
return ((_e530 * (1f - (0.2f * _e529))) + vec3((0.024f * _e529)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e486 = (*turn);
let _e487 = (_e486 * 6.2831855f);
let _e488 = cos(_e487);
let _e489 = (*c_3);
let _e491 = (*c_3);
let _e496 = (*c_3);
return (((_e489 * _e488) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e491) * sin(_e487))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e496)) * (1f - _e488)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e485 = (*c_4);
return dot(_e485, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_7378_: f32;
var phi_7379_: vec3<f32>;
var phi_7380_: f32;
let _e489 = (*c_5);
let _e493 = given.uTouch[0u];
(*c_5) = (min(_e489, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e493)));
let _e497 = (*c_5);
let _e500 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e497, vec3((1f + (select(1.1f, 0.7f, (_e500 < 0f)) * _e500)))), vec3<f32>(0f, 0f, 0f));
let _e508 = (*c_5);
param_2 = _e508;
let _e509 = worldLight_f((&param_2));
let _e512 = given.uTouch[3u];
phi_7378_ = _e509;
if (_e512 > 0f) {
let _e514 = (*c_5);
(*c_5) = max((_e514 + vec3((_e512 * (1f - (2f * min(_e509, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e522 = (*c_5);
param_3 = _e522;
let _e523 = worldLight_f((&param_3));
phi_7378_ = _e523;
}
let _e525 = phi_7378_;
let _e527 = given.uToned;
if (_e527 > 0f) {
let _e529 = clamp(_e525, 0f, 1f);
if (_e529 < 0.5f) {
let _e533 = given.uTones[0i];
let _e536 = given.uTones[1i];
phi_7379_ = mix(_e533, _e536, vec3(smoothstep(0f, 0.5f, _e529)));
} else {
let _e542 = given.uTones[1i];
let _e545 = given.uTones[2i];
phi_7379_ = mix(_e542, _e545, vec3(smoothstep(0.5f, 1f, _e529)));
}
let _e550 = phi_7379_;
let _e551 = (*c_5);
(*c_5) = mix(_e551, _e550, vec3(_e527));
}
let _e554 = (*c_5);
param_4 = _e554;
let _e555 = worldLight_f((&param_4));
let _e557 = (*c_5);
let _e560 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e555), _e557, vec3((1f + (select(1.2f, 1f, (_e560 < 0f)) * _e560)))), vec3<f32>(0f, 0f, 0f));
let _e570 = given.uMist[3u];
if (_e570 > 0f) {
let _e573 = (*p_1)[1u];
let _e575 = clamp((0.5f + _e573), 0f, 1f);
let _e577 = given.uMistFrom;
if (_e577 < 0f) {
phi_7380_ = mix(1f, (1f - _e575), -(_e577));
} else {
phi_7380_ = mix(1f, _e575, _e577);
}
let _e584 = phi_7380_;
let _e585 = (*c_5);
let _e587 = given.uMist;
(*c_5) = mix(_e585, _e587.xyz, vec3(clamp((_e570 * mix(1f, (1.4f * _e584), abs(_e577))), 0f, 1f)));
}
let _e596 = (*c_5);
let _e598 = given.uEdge;
let _e599 = (*p_1);
return (_e596 * (1f - (_e598 * smoothstep(0.3f, 1.05f, length((_e599 * vec2<f32>(0.8f, 1.1f)))))));
}
fn ucS_f(a: ptr<function, f32>, b: ptr<function, f32>, x: ptr<function, f32>) -> f32 {
let _e487 = (*x);
let _e488 = (*a);
let _e490 = (*b);
let _e491 = (*a);
(*x) = clamp(((_e487 - _e488) / (_e490 - _e491)), 0f, 1f);
let _e495 = (*x);
let _e496 = (*x);
let _e498 = (*x);
return ((_e495 * _e496) * (3f - (2f * _e498)));
}
fn noise_f(p_2: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_5: vec2<f32>;
var param_6: vec2<f32>;
var param_7: vec2<f32>;
var param_8: vec2<f32>;
let _e490 = (*p_2);
let _e491 = floor(_e490);
let _e492 = (*p_2);
let _e493 = fract(_e492);
f = ((_e493 * _e493) * (vec2<f32>(3f, 3f) - (_e493 * 2f)));
param_5 = _e491;
let _e498 = hash21_f((&param_5));
param_6 = (_e491 + vec2<f32>(1f, 0f));
let _e500 = hash21_f((&param_6));
let _e502 = f[0u];
param_7 = (_e491 + vec2<f32>(0f, 1f));
let _e505 = hash21_f((&param_7));
param_8 = (_e491 + vec2<f32>(1f, 1f));
let _e507 = hash21_f((&param_8));
let _e508 = f[0u];
let _e511 = f[1u];
return mix(mix(_e498, _e500, _e502), mix(_e505, _e507, _e508), _e511);
}
fn ucSand_f(w: ptr<function, vec2<f32>>, gw: ptr<function, vec2<f32>>, sharp: ptr<function, f32>, lit: ptr<function, f32>, amb: ptr<function, f32>, tint: ptr<function, vec3<f32>>) -> vec3<f32> {
var param_9: vec2<f32>;
var param_10: vec2<f32>;
var param_11: vec2<f32>;
var param_12: vec2<f32>;
var param_13: vec2<f32>;
var param_14: vec2<f32>;
var param_15: vec2<f32>;
var param_16: f32;
var param_17: f32;
var param_18: f32;
var param_19: f32;
var param_20: f32;
var param_21: f32;
var hv: vec3<f32>;
var phi_6797_: f32;
var phi_6798_: vec3<f32>;
var phi_6799_: vec3<f32>;
var phi_6802_: vec3<f32>;
let _e504 = ucL;
let _e506 = normalize(_e504.xz);
let _e508 = (*w)[0u];
let _e511 = (*w)[1u];
let _e519 = (0.5f + (0.5f * sin(((_e508 * 0.9f) + (1.7f * sin(((_e511 * 0.7f) + 0.5f)))))));
let _e520 = (*w)[0u];
let _e522 = (*w)[1u];
let _e525 = (*w)[1u];
let _e527 = (*w)[0u];
let _e534 = ((vec2<f32>(((_e520 * 0.5f) + (_e522 * 0.28f)), ((_e525 * 1.1f) - (_e527 * 0.3f))) * 1.5f) + vec2((0.9f * _e519)));
param_9 = _e534;
let _e535 = noise_f((&param_9));
param_10 = (_e534 + (_e506 * vec2<f32>(0.11f, 0.2f)));
let _e538 = noise_f((&param_10));
let _e539 = (_e535 - _e538);
let _e540 = ucDeep;
let _e543 = given.uOwn[4i];
let _e544 = max(_e543, 0f);
let _e546 = max(-(_e543), 0f);
phi_6797_ = _e539;
if (_e540 > 0f) {
let _e548 = (*w)[0u];
let _e550 = (*w)[1u];
let _e553 = (*w);
param_11 = (_e553 * 0.8f);
let _e555 = noise_f((&param_11));
let _e558 = (*w);
param_12 = ((_e558 * 2.2f) + vec2<f32>(7f, 7f));
let _e561 = noise_f((&param_12));
let _e563 = ((((_e548 * 5.2f) + (_e550 * 1.6f)) + (2.6f * _e555)) + (1.2f * _e561));
let _e573 = (*sharp);
phi_6797_ = (_e539 + (((_e540 * (0.34f + (0.3f * _e519))) * (cos(_e563) - (0.4f * cos((2f * _e563))))) * clamp((_e573 * 1.5f), 0f, 1f)));
}
let _e579 = phi_6797_;
let _e582 = (_e579 * (1f - (0.8f * _e544)));
let _e585 = (*sharp);
(*sharp) = (_e585 * (1f - (0.75f * _e544)));
let _e587 = (*gw);
param_13 = _e587;
let _e588 = noise_f((&param_13));
let _e589 = (*gw);
param_14 = (_e589 + (_e506 * 0.7f));
let _e592 = noise_f((&param_14));
let _e595 = (*sharp);
let _e596 = (((_e588 * 1.3f) - 0.65f) * _e595);
let _e598 = ucL[1u];
let _e601 = (_e588 - _e592);
let _e603 = (*sharp);
let _e614 = (*gw);
let _e615 = (_e614 * 0.62f);
let _e616 = floor(_e615);
param_15 = (_e616 + vec2<f32>(5f, 5f));
let _e618 = hash21_f((&param_15));
param_16 = (0.1f + (0.25f * fract((_e618 * 91f))));
param_17 = 0.05f;
param_18 = length((((_e615 - _e616) - vec2<f32>(0.3f, 0.3f)) - (vec2<f32>(_e618, fract((_e618 * 53f))) * 0.4f)));
let _e631 = ucS_f((&param_16), (&param_17), (&param_18));
let _e632 = (*sharp);
let _e633 = (_e631 * _e632);
let _e643 = mix((mix(vec3<f32>(0.7f, 0.6f, 0.47f), vec3<f32>(0.84f, 0.76f, 0.64f), vec3(clamp((((_e519 * 0.8f) + 0.1f) + (0.35f * _e596)), 0f, 1f))) * (1f - ((_e633 * 0.5f) * step(0.82f, _e618)))), vec3<f32>(0.96f, 0.93f, 0.89f), vec3(((_e633 * 0.6f) * step(_e618, 0.12f))));
phi_6798_ = _e643;
if (_e544 > 0f) {
phi_6798_ = mix(_e643, vec3<f32>(0.93f, 0.92f, 0.9f), vec3(_e544));
}
let _e648 = phi_6798_;
let _e649 = (_e546 > 0f);
phi_6799_ = _e648;
if _e649 {
let _e652 = given.uKind[0i];
phi_6799_ = mix(_e648, ((((_e652 * _e652) * 0.42f) + vec3<f32>(0.012f, 0.012f, 0.012f)) * ((0.75f + (0.5f * _e519)) + (0.5f * _e596))), vec3(_e546));
}
let _e664 = phi_6799_;
let _e667 = given.uTime;
let _e671 = given.uTravel;
param_19 = 0.6f;
param_20 = 1f;
param_21 = sin((((_e618 * 1900f) + (_e667 * 0.45f)) + (_e671 * 0.3f)));
let _e675 = ucS_f((&param_19), (&param_20), (&param_21));
let _e680 = (*tint);
let _e682 = ucSun;
let _e684 = (*lit);
let _e686 = ucSky;
let _e687 = (*amb);
let _e693 = ucWarm;
let _e695 = ((_e664 * _e680) * ((((_e682 * clamp(((_e598 + (_e582 * 0.75f)) + ((_e601 * 0.4f) * _e603)), 0f, 1f)) * _e684) + ((_e686 * _e687) * (0.9f + (0.3f * _e596)))) + _e693));
phi_6802_ = _e695;
if _e649 {
let _e696 = ucL;
let _e697 = ucRd;
hv = normalize(((_e696 - _e697) + vec3<f32>(0f, 0.001f, 0f)));
let _e701 = ucSun;
let _e702 = (*lit);
let _e705 = hv[1u];
let _e714 = ucSky;
let _e715 = (*amb);
let _e719 = ucRd[1u];
let _e729 = ucWarm;
phi_6802_ = (_e695 + ((((((_e701 * _e702) * pow(clamp(((_e705 + (_e582 * 0.06f)) + (_e601 * 0.05f)), 0f, 1f), 26f)) * 0.3f) + ((((_e714 * _e715) * 0.35f) * pow((1f - clamp(-(_e719), 0f, 1f)), 3f)) * (0.8f + (0.5f * _e519)))) + (_e729 * 0.1f)) * _e546));
}
let _e735 = phi_6802_;
let _e739 = given.uHigh;
let _e741 = given.uKeys;
let _e746 = ucGain;
let _e750 = (*lit);
return (_e735 + (((vec3<f32>(1f, 0.93f, 0.8f) * (_e633 * ((_e675 * step(0.35f, _e618)) * step(_e618, 0.5f)))) * (0.1f + ((2f * clamp((_e739 + (0.6f * _e741)), 0f, 1f)) * _e746))) * (0.15f + (0.85f * _e750))));
}
fn ucNet_f(w_1: ptr<function, vec2<f32>>) -> f32 {
var param_22: vec2<f32>;
var param_23: vec2<f32>;
var param_24: vec2<f32>;
let _e489 = given.uTime;
let _e490 = (_e489 * 0.11f);
let _e491 = (*w_1);
param_22 = ((_e491 * 1.2f) + vec2<f32>(_e490, (_e489 * 0.077f)));
let _e496 = noise_f((&param_22));
let _e497 = (*w_1);
param_23 = ((_e497 * 1.45f) + vec2<f32>((9f - _e490), (_e489 * 0.088f)));
let _e503 = noise_f((&param_23));
let _e507 = (1f - abs(((_e496 + _e503) - 1f)));
let _e508 = (*w_1);
param_24 = (((_e508 * 2.3f) + vec2((_e507 * 0.6f))) - vec2(_e490));
let _e515 = noise_f((&param_24));
let _e519 = (1f - abs(((2f * _e515) - 1f)));
let _e522 = (_e507 * ((_e507 * _e507) * _e507));
return ((0.4f + ((1.9f * _e522) * _e522)) + ((((0.9f * _e522) * _e519) * _e519) * _e519));
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_719_: bool;
var phi_726_: bool;
var phi_733_: bool;
let _e486 = (*uv)[0u];
let _e487 = (_e486 < 0f);
phi_719_ = _e487;
if !(_e487) {
let _e489 = (*uv)[0u];
phi_719_ = (_e489 > 1f);
}
let _e492 = phi_719_;
phi_726_ = _e492;
if !(_e492) {
let _e495 = (*uv)[1u];
phi_726_ = (_e495 < 0f);
}
let _e498 = phi_726_;
phi_733_ = _e498;
if !(_e498) {
let _e501 = (*uv)[1u];
phi_733_ = (_e501 > 1f);
}
let _e504 = phi_733_;
if _e504 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e505 = (*uv);
let _e506 = textureSample(uMapT, uMapS, _e505);
return _e506;
}
fn ucShade_f(q_1: ptr<function, vec3<f32>>, s: ptr<function, vec4<f32>>, k: ptr<function, f32>) -> f32 {
var param_25: f32;
var param_26: f32;
var param_27: f32;
var phi_6796_: f32;
let _e490 = (*q_1);
let _e491 = (*s);
let _e494 = ucQ;
let _e499 = (*s)[3u];
let _e501 = (((_e490 - _e491.xyz) * vec3<f32>(1f, (1f / _e494), 1f)) / vec3(_e499));
let _e502 = ucLd;
let _e503 = dot(_e501, _e502);
let _e509 = (sqrt(max((dot(_e501, _e501) - (_e503 * _e503)), 0f)) - 1f);
let _e510 = ucLd;
ucC = (_e501 - (_e510 * _e503));
ucD = select(_e509, 9f, (_e503 > -0.02f));
let _e515 = -(_e503);
if (_e515 < 0.02f) {
phi_6796_ = 1f;
} else {
let _e517 = (*k);
param_25 = -0.5f;
param_26 = 0.5f;
param_27 = (_e509 / ((_e517 * max(_e515, 0.02f)) + 0.02f));
let _e522 = ucS_f((&param_25), (&param_26), (&param_27));
phi_6796_ = _e522;
}
let _e524 = phi_6796_;
return _e524;
}
fn ucPore_f(m: ptr<function, vec2<f32>>, rw: ptr<function, f32>) -> f32 {
let _e487 = (*m)[0u];
let _e488 = abs(_e487);
let _e490 = (*m)[1u];
let _e491 = UC_ROW;
let _e496 = (((_e490 / _e491) * 4f) + select(0f, 0.25f, (_e488 > 0.425f)));
(*rw) = floor(_e496);
let _e501 = (*rw);
let _e504 = UC_ROW;
return length(vec2<f32>((abs((_e488 - 0.425f)) - 0.0265f), ((((_e496 - _e501) - 0.5f) * _e504) * 0.25f)));
}
fn ucSeam_f(m_1: ptr<function, vec2<f32>>, w_2: ptr<function, f32>) -> f32 {
var param_28: f32;
var param_29: f32;
var param_30: f32;
var param_31: f32;
var param_32: f32;
var param_33: f32;
let _e493 = (*m_1)[1u];
let _e494 = UC_ROW;
let _e495 = (_e493 / _e494);
let _e497 = (*m_1)[0u];
let _e504 = UC_ROW;
let _e506 = (*m_1)[0u];
let _e515 = (*w_2);
param_28 = (0.017f + _e515);
param_29 = 0f;
param_30 = (abs((fract((_e495 + select(0.5f, 0f, (_e497 > 0f)))) - 0.5f)) * _e504);
let _e517 = ucS_f((&param_28), (&param_29), (&param_30));
let _e518 = (*m_1)[0u];
let _e522 = (*w_2);
param_31 = (0.017f + _e522);
param_32 = 0f;
param_33 = abs((_e506 + (0.02f * ((abs((fract(_e495) - 0.5f)) * 4f) - 1f))));
let _e524 = ucS_f((&param_31), (&param_32), (&param_33));
return max((_e517 * step(abs(_e518), 0.39f)), _e524);
}
fn ucBell_f(x_1: ptr<function, f32>) -> f32 {
let _e485 = (*x_1);
let _e486 = (*x_1);
(*x_1) = max((1f - ((_e485 * _e486) * 0.3f)), 0f);
let _e491 = (*x_1);
let _e492 = (*x_1);
let _e494 = (*x_1);
return ((_e491 * _e492) * _e494);
}
fn ucAmt_f(n: ptr<function, f32>) -> f32 {
var param_34: f32;
var param_35: f32;
var param_36: f32;
var param_37: f32;
let _e489 = ucLv;
let _e490 = ucLv;
let _e492 = (*n);
param_34 = -2f;
param_35 = 1.5f;
param_36 = ((_e490 * 10f) - _e492);
let _e494 = ucS_f((&param_34), (&param_35), (&param_36));
let _e496 = ucRing;
let _e497 = (*n);
let _e499 = given.uHits;
param_37 = ((_e497 - (11.5f * (1f - _e499))) * 0.6666667f);
let _e504 = ucBell_f((&param_37));
return ((_e489 * _e494) + ((_e496 * _e504) * 1.6f));
}
fn ucKnob_f(m_2: ptr<function, vec2<f32>>, R: ptr<function, f32>, n_1: ptr<function, f32>) -> vec2<f32> {
var param_38: f32;
var phi_6794_: f32;
let _e489 = (*m_2)[0u];
let _e490 = abs(_e489);
let _e491 = (*m_2)[0u];
let _e493 = select(0f, 0.5f, (_e491 > 0f));
let _e494 = (_e490 < 0.41f);
if _e494 {
let _e495 = UC_ROW;
phi_6794_ = _e495;
} else {
let _e496 = UC_ROW;
phi_6794_ = (_e496 * 0.74f);
}
let _e499 = phi_6794_;
let _e501 = (*m_2)[1u];
let _e503 = ((_e501 / _e499) + _e493);
let _e504 = floor(_e503);
(*n_1) = (-(((_e504 + 0.5f) - _e493)) * select(0.74f, 1f, _e494));
let _e511 = (*n_1);
param_38 = _e511;
let _e512 = ucAmt_f((&param_38));
(*R) = (select(0.066f, 0.102f, _e494) * (1f + (0.26f * min(_e512, 1.4f))));
let _e519 = (*m_2)[0u];
let _e527 = (*R);
return (vec2<f32>(((_e490 - select(0.548f, 0.222f, _e494)) * select(-1f, 1f, (_e519 > 0f))), (((_e503 - _e504) - 0.5f) * _e499)) / vec2(_e527));
}
fn ucMap_f(d: ptr<function, vec3<f32>>) -> vec2<f32> {
let _e486 = (*d)[2u];
let _e488 = (*d)[0u];
let _e491 = UC_5_;
let _e493 = ((atan2(_e486, (_e488 + 0.000001f)) / _e491) + 0.5f);
ucFifth = floor(_e493);
let _e495 = ucFifth;
let _e498 = UC_5_;
let _e501 = (*d)[1u];
let _e504 = (*d)[1u];
return vec2<f32>((((_e493 - _e495) - 0.5f) * _e498), (0.5f * log(((1.0001f - _e501) / (_e504 + 1.0001f)))));
}
fn ucSkin_f(d_1: ptr<function, vec3<f32>>, l: ptr<function, vec3<f32>>, px: ptr<function, f32>, cB: ptr<function, vec3<f32>>, cK: ptr<function, vec3<f32>>, kind: ptr<function, vec3<f32>>, dust: ptr<function, f32>, nb: ptr<function, vec3<f32>>, shut: ptr<function, f32>, open: ptr<function, f32>) -> vec3<f32> {
var m_3: vec2<f32>;
var param_39: vec3<f32>;
var param_40: f32;
var param_41: f32;
var param_42: f32;
var param_43: vec2<f32>;
var param_44: f32;
var param_45: f32;
var param_46: f32;
var param_47: f32;
var param_48: f32;
var param_49: f32;
var param_50: f32;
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
var g: vec2<f32>;
var ld: vec2<f32>;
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
var param_79: vec2<f32>;
var param_80: f32;
var param_81: f32;
var param_82: f32;
var param_83: f32;
var a_1: vec2<f32>;
var param_84: vec2<f32>;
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
var param_101: f32;
var param_102: f32;
var param_103: vec2<f32>;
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
var param_130: f32;
var param_131: f32;
var param_132: f32;
var phi_6808_: vec3<f32>;
var phi_6803_: i32;
var phi_6804_: f32;
var local: vec3<f32>;
var phi_2318_: bool;
var phi_6813_: vec3<f32>;
var phi_6814_: f32;
var local_1: vec3<f32>;
let _e592 = (*d_1);
param_39 = _e592;
let _e593 = ucMap_f((&param_39));
m_3 = _e593;
let _e594 = ucDye;
if (_e594 > 0f) {
let _e596 = (*cB);
let _e597 = (*kind);
let _e598 = (*kind);
let _e602 = ucDye;
(*cB) = mix(_e596, (_e597 * (vec3<f32>(0.35f, 0.35f, 0.35f) + (_e598 * 0.6f))), vec3(_e602));
let _e605 = (*cK);
let _e606 = (*kind);
let _e609 = ucDye;
(*cK) = mix(_e605, (vec3<f32>(0.3f, 0.3f, 0.3f) + (_e606 * 0.72f)), vec3(_e609));
}
let _e612 = ucDark;
if (_e612 > 0f) {
let _e614 = (*cB);
let _e615 = (*cB);
let _e617 = (*kind);
let _e620 = ucDark;
(*cB) = mix(_e614, ((_e615 * 0.07f) + (_e617 * 0.015f)), vec3(_e620));
let _e623 = (*cK);
let _e624 = (*cB);
let _e625 = (*kind);
let _e628 = ucDark;
(*cK) = mix(_e623, (_e624 + (_e625 * 0.05f)), vec3(_e628));
}
let _e632 = (*d_1)[1u];
let _e633 = (*d_1)[1u];
let _e638 = max(sqrt(max((1f - (_e632 * _e633)), 0f)), 0.02f);
let _e639 = (*px);
let _e640 = (_e639 / _e638);
let _e642 = m_3[0u];
let _e643 = abs(_e642);
let _e644 = m_3[0u];
let _e646 = select(-1f, 1f, (_e644 > 0f));
let _e648 = (*d_1)[2u];
let _e651 = (*d_1)[0u];
let _e654 = normalize(vec3<f32>(-(_e648), 0f, (_e651 + 0.00001f)));
let _e655 = (*d_1);
let _e656 = cross(_e655, _e654);
let _e657 = (*l);
let _e659 = (*l);
let _e661 = vec2<f32>(dot(_e657, _e654), dot(_e659, _e656));
let _e662 = (*l);
let _e663 = (*d_1);
param_40 = -2.15f;
param_41 = -1.7f;
let _e667 = m_3[1u];
param_42 = _e667;
let _e668 = ucS_f((&param_40), (&param_41), (&param_42));
param_43 = _e593;
let _e669 = ucKnob_f((&param_43), (&param_44), (&param_45));
let _e670 = param_44;
let _e671 = param_45;
let _e672 = length(_e669);
param_46 = 0.9f;
param_47 = 0.25f;
param_48 = (_e640 / _e670);
let _e674 = ucS_f((&param_46), (&param_47), (&param_48));
param_49 = _e671;
let _e675 = ucAmt_f((&param_49));
let _e676 = ucGain;
let _e684 = given.uBands[i32(clamp(((_e671 * 1.2f) + 2f), 0f, 15f))];
let _e686 = (_e675 + ((0.4f * _e676) * _e684));
param_50 = 0.36f;
param_51 = 0.55f;
param_52 = _e672;
let _e687 = ucS_f((&param_50), (&param_51), (&param_52));
param_53 = 1f;
param_54 = 0.7f;
param_55 = _e672;
let _e689 = ucS_f((&param_53), (&param_54), (&param_55));
param_56 = 0.36f;
param_57 = 0.28f;
param_58 = _e672;
let _e692 = ucS_f((&param_56), (&param_57), (&param_58));
param_59 = 0.9f;
param_60 = 1.05f;
param_61 = _e672;
let _e695 = ucS_f((&param_59), (&param_60), (&param_61));
param_62 = 1.32f;
param_63 = 1.1f;
param_64 = _e672;
let _e697 = ucS_f((&param_62), (&param_63), (&param_64));
let _e705 = ucOld;
g = ((((_e669 / vec2(max(_e672, 0.001f))) * ((((-1.15f * _e687) * _e689) - ((2.6f * _e672) * _e692)) + ((0.45f * _e695) * _e697))) * _e674) * _e705);
let _e707 = length(_e661);
let _e710 = (_e661 / vec2(max(_e707, 0.001f)));
ld = _e710;
let _e711 = dot(_e669, _e710);
let _e712 = -(_e711);
let _e714 = ld[1u];
let _e717 = ld[0u];
let _e722 = min(((0.75f * _e707) / max(dot(_e662, _e663), 0.12f)), 1.3f);
let _e724 = ucOld;
param_65 = 0.95f;
param_66 = 0.55f;
param_67 = (abs(dot(_e669, vec2<f32>(-(_e714), _e717))) + (0.25f * max((-0.8f - _e711), 0f)));
let _e732 = ucS_f((&param_65), (&param_66), (&param_67));
param_68 = 0.35f;
param_69 = 0.75f;
param_70 = _e712;
let _e734 = ucS_f((&param_68), (&param_69), (&param_70));
param_71 = (_e722 + 1.1f);
param_72 = (_e722 + 0.5f);
param_73 = _e712;
let _e738 = ucS_f((&param_71), (&param_72), (&param_73));
(*shut) = (1f - ((((((0.75f * _e724) * _e674) * _e732) * _e734) * _e738) * _e668));
let _e742 = (*cB);
let _e743 = (*cK);
let _e745 = (*cB);
param_74 = 0.36f;
param_75 = 0.46f;
param_76 = _e643;
let _e746 = ucS_f((&param_74), (&param_75), (&param_76));
let _e748 = m_3[0u];
param_77 = (_e748 * 14.285714f);
let _e750 = ucBell_f((&param_77));
let _e753 = m_3[0u];
let _e755 = ucFifth;
let _e758 = m_3[1u];
let _e769 = (*cB);
let _e771 = m_3[1u];
let _e773 = m_3[1u];
let _e776 = mix(mix(mix(_e742, _e743, vec3<f32>(0.62f, 0.62f, 0.62f)), _e745, vec3(clamp((((_e746 * 0.75f) + (0.5f * _e750)) + (0.14f * sin((((_e753 * 17f) + (_e755 * 5f)) + (2f * sin((_e758 * 6f))))))), 0f, 1f))), (_e769 * 0.8f), vec3(((0.09f * _e771) * _e773)));
let _e777 = (*kind);
let _e781 = m_3[1u];
let _e783 = UC_ROW;
param_78 = (-(_e781) / _e783);
let _e785 = ucAmt_f((&param_78));
let _e790 = ucOld;
param_79 = _e593;
param_80 = _e640;
let _e792 = ucSeam_f((&param_79), (&param_80));
param_81 = 0.06f;
param_82 = 0.02f;
param_83 = _e640;
let _e794 = ucS_f((&param_81), (&param_82), (&param_83));
phi_6808_ = (mix(_e776, (_e776 * ((_e777 * 1.5f) + vec3<f32>(0.1f, 0.1f, 0.1f))), vec3((0.6f * clamp(_e785, 0f, 1f)))) * (1f - ((((0.3f * _e790) * _e792) * _e794) * _e668)));
phi_6803_ = 0i;
loop {
let _e800 = phi_6808_;
let _e802 = phi_6803_;
local = _e800;
if (_e802 < 2i) {
let _e804 = (_e802 == 0i);
let _e805 = select(27f, 15f, _e804);
let _e806 = (_e640 * _e805);
if (_e806 > 0.4f) {
break;
}
let _e809 = m_3[1u];
a_1 = (vec2<f32>((_e643 + 0.013f), _e809) * _e805);
let _e813 = a_1[0u];
let _e814 = floor(_e813);
let _e821 = a_1[1u];
a_1[1u] = (_e821 + (0.5f * (_e814 - (floor((_e814 / 2f)) * 2f))));
let _e823 = a_1;
let _e824 = floor(_e823);
let _e827 = ucFifth;
param_84 = ((_e824 + vec2((_e827 * 7f))) + vec2((_e646 * 3f)));
let _e834 = hash21_f((&param_84));
let _e837 = (select(0.24f, 0.2f, _e804) + (0.16f * _e834));
let _e843 = (((_e823 - _e824) - vec2<f32>(0.5f, 0.5f)) + ((vec2<f32>(_e834, fract((_e834 * 17f))) - vec2<f32>(0.5f, 0.5f)) * 0.2f));
let _e844 = length(_e843);
param_85 = 1.12f;
param_86 = 1.4f;
param_87 = _e672;
let _e845 = ucS_f((&param_85), (&param_86), (&param_87));
param_88 = 0.4f;
param_89 = 0.1f;
param_90 = _e806;
let _e846 = ucS_f((&param_88), (&param_89), (&param_90));
if _e804 {
phi_6804_ = step(0.25f, _e834);
} else {
phi_6804_ = 0.8f;
}
let _e850 = phi_6804_;
param_91 = 0.02f;
param_92 = 0f;
param_93 = (abs((_e643 - 0.425f)) - 0.03f);
let _e855 = ucS_f((&param_91), (&param_92), (&param_93));
let _e857 = (((_e845 * _e846) * _e850) * (1f - _e855));
param_94 = (_e837 + 0.1f);
param_95 = (_e837 - 0.08f);
param_96 = _e844;
let _e867 = ucS_f((&param_94), (&param_95), (&param_96));
param_97 = 0f;
param_98 = (_e837 * 0.7f);
param_99 = _e844;
let _e870 = ucS_f((&param_97), (&param_98), (&param_99));
let _e873 = g;
g = (_e873 + ((((((_e843 / vec2(max(_e844, 0.001f))) * vec2<f32>(_e646, 1f)) * select(-0.75f, -1.1f, _e804)) * _e867) * _e870) * _e857));
let _e875 = (*cK);
param_100 = _e837;
param_101 = (_e837 - 0.12f);
param_102 = _e844;
let _e878 = ucS_f((&param_100), (&param_101), (&param_102));
local_1 = mix(_e800, _e875, vec3(((0.55f * _e857) * _e878)));
continue;
} else {
break;
}
continuing {
let _e1045 = local_1;
phi_6808_ = _e1045;
phi_6803_ = (_e802 + 1i);
}
}
param_103 = _e593;
let _e885 = ucPore_f((&param_103), (&param_104));
param_105 = (0.014f + _e640);
param_106 = (0.014f - _e640);
param_107 = _e885;
let _e886 = ucS_f((&param_105), (&param_106), (&param_107));
param_108 = 0.045f;
param_109 = 0.012f;
param_110 = _e640;
let _e887 = ucS_f((&param_108), (&param_109), (&param_110));
let _e888 = (_e886 * _e887);
let _e893 = local;
let _e895 = (*cK);
let _e896 = (*kind);
let _e901 = mix(_e895, _e896, vec3((clamp((_e686 * 1.1f), 0f, 1f) * 0.85f)));
let _e904 = given.uOwn[0i];
let _e905 = (_e904 < 0f);
phi_2318_ = _e905;
if !(_e905) {
let _e909 = given.uOwn[7i];
phi_2318_ = (_e909 < 0f);
}
let _e912 = phi_2318_;
phi_6813_ = _e901;
if _e912 {
let _e915 = given.uKind[4i];
let _e917 = given.uHits;
let _e921 = given.uOwn[7i];
phi_6813_ = mix(_e901, _e915, vec3((_e917 * clamp((-(_e904) - min(_e921, 0f)), 0f, 1f))));
}
let _e929 = phi_6813_;
param_111 = 1.02f;
param_112 = 0.8f;
param_113 = _e672;
let _e930 = ucS_f((&param_111), (&param_112), (&param_113));
let _e932 = ucOld;
let _e935 = ((_e930 * _e668) * (0.25f + (0.75f * _e932)));
param_114 = 0.38f;
param_115 = 0.27f;
param_116 = _e672;
let _e936 = ucS_f((&param_114), (&param_115), (&param_116));
let _e938 = ucOld;
let _e954 = ucOld;
param_117 = 0.1f;
param_118 = 0f;
param_119 = abs((_e672 - 1.06f));
let _e957 = ucS_f((&param_117), (&param_118), (&param_119));
param_120 = 0.07f;
param_121 = 0f;
param_122 = abs((_e672 - 0.4f));
let _e963 = ucS_f((&param_120), (&param_121), (&param_122));
ucPo = (_e888 * _e668);
ucBo = _e935;
ucK2_ = _e669;
let _e972 = (*d_1)[1u];
if (_e972 > 0f) {
phi_6814_ = (_e638 + (((_e638 * _e638) * _e638) * 0.17f));
} else {
phi_6814_ = 2f;
}
let _e979 = phi_6814_;
let _e980 = (1f - _e668);
let _e981 = (*cB);
let _e982 = (*cK);
let _e986 = m_3[1u];
param_123 = (0.05f + _e640);
param_124 = 0.02f;
param_125 = abs(((_e643 - 0.4f) - (0.1f * (_e986 + 2.2f))));
let _e991 = ucS_f((&param_123), (&param_124), (&param_125));
let _e998 = g;
g = (_e998 * _e668);
let _e1001 = m_3[0u];
let _e1002 = m_3[1u];
param_126 = 0.035f;
param_127 = 0.02f;
param_128 = length((vec2<f32>(_e1001, ((_e1002 + 2.15f) * 0.8f)) * _e638));
let _e1008 = ucS_f((&param_126), (&param_127), (&param_128));
let _e1012 = ucHole;
param_129 = (((_e979 - _e1012) - 0.03f) * 33.333336f);
let _e1016 = ucBell_f((&param_129));
let _e1019 = g[1u];
g[1u] = (_e1019 - (0.7f * _e1016));
let _e1021 = ucHole;
let _e1022 = (*px);
let _e1024 = ucHole;
let _e1025 = (*px);
param_130 = (_e1021 + _e1022);
param_131 = (_e1024 - _e1025);
param_132 = _e979;
let _e1027 = ucS_f((&param_130), (&param_131), (&param_132));
(*open) = _e1027;
let _e1028 = (*dust);
let _e1031 = (*d_1);
let _e1033 = g[0u];
let _e1035 = g[1u];
(*nb) = normalize(((_e1031 - (((_e654 * _e1033) + (_e656 * _e1035)) * 0.95f)) + (_e654 * 0.0001f)));
return mix((mix((mix(mix((_e893 * (1f - ((0.8f * _e888) * _e668))), _e929, vec3(((_e935 * (0.5f + (0.4f * clamp(_e686, 0f, 1f)))) * (0.4f + (0.6f * _e674))))), ((_e929 * 1.12f) + vec3<f32>(0.04f, 0.04f, 0.04f)), vec3((((_e936 * _e668) * _e938) * _e674))) * (1f - (_e954 * ((((0.35f * _e957) * _e668) * _e674) + (((0.4f * _e963) * _e674) * _e668))))), (mix(_e981, _e982, vec3<f32>(0.4f, 0.4f, 0.4f)) * (1f - (0.3f * _e991))), vec3((_e980 * 0.85f))) * (1f - ((0.7f * _e980) * _e1008))), vec3<f32>(0.8f, 0.73f, 0.62f), vec3(_e1028));
}
fn ucFar_f(q_2: ptr<function, vec3<f32>>, L: ptr<function, f32>) -> f32 {
var param_133: vec3<f32>;
var param_134: vec2<f32>;
var param_135: f32;
var param_136: f32;
var param_137: f32;
var param_138: f32;
var param_139: f32;
var param_140: f32;
var param_141: f32;
var param_142: f32;
var param_143: f32;
var phi_6795_: f32;
let _e498 = (*q_2)[1u];
let _e499 = (*q_2)[1u];
let _e503 = sqrt(max((1f - (_e498 * _e499)), 0f));
let _e504 = (*q_2);
param_133 = _e504;
let _e505 = ucMap_f((&param_133));
param_134 = _e505;
let _e506 = ucKnob_f((&param_134), (&param_135), (&param_136));
let _e507 = param_135;
let _e508 = param_136;
let _e509 = length(_e506);
let _e510 = (*L);
param_137 = 1f;
param_138 = 0.3f;
param_139 = _e509;
let _e512 = ucS_f((&param_137), (&param_138), (&param_139));
let _e522 = ucOld;
let _e525 = ((_e510 - 1f) - (((_e507 * ((0.5f * _e512) + (0.28f * sqrt(max(0f, (1f - ((_e509 * _e509) * 9f))))))) * _e522) * _e503));
let _e526 = ucSp;
phi_6795_ = _e525;
if (_e526 > 0f) {
let _e528 = ucSp;
param_140 = 0.28f;
param_141 = 0.5f;
param_142 = _e503;
let _e530 = ucS_f((&param_140), (&param_141), (&param_142));
param_143 = _e508;
let _e535 = ucAmt_f((&param_143));
let _e539 = ((((_e528 * _e503) * _e530) * select(0.5f, 0.72f, (_e507 > 0.09f))) * (0.8f + (0.3f * min(_e535, 1.4f))));
let _e541 = (*L);
let _e544 = (*L);
let _e552 = (*L);
phi_6795_ = min(_e525, max(((_e507 * _e503) * (((_e509 * _e541) - 0.46f) + (0.23f * clamp(((_e544 - 1f) / max(_e539, 0.001f)), 0f, 1f)))), ((_e552 - 1f) - _e539)));
}
let _e558 = phi_6795_;
return _e558;
}
fn ucFrame_f(ax: ptr<function, vec3<f32>>, turn_1: ptr<function, f32>) -> mat3x3<f32> {
let _e486 = (*ax);
let _e488 = normalize(cross(_e486, vec3<f32>(0.31f, 0.02f, 1f)));
let _e489 = (*ax);
let _e490 = cross(_e488, _e489);
let _e491 = (*turn_1);
let _e492 = cos(_e491);
let _e493 = (*turn_1);
let _e494 = sin(_e493);
let _e497 = ((_e488 * _e492) + (_e490 * _e494));
let _e498 = (*ax);
let _e501 = ((_e490 * _e492) - (_e488 * _e494));
return mat3x3<f32>(_e497, _e498, _e501);
}
fn ucTilt_f(h_1: ptr<function, f32>) -> vec3<f32> {
let _e485 = (*h_1);
let _e489 = (*h_1);
return normalize(vec3<f32>((fract((_e485 * 113f)) - 0.5f), 0.75f, (fract((_e489 * 211f)) - 0.62f)));
}
fn ucHear_f(i: ptr<function, i32>) -> f32 {
var phi_6790_: f32;
var phi_6791_: f32;
var phi_6792_: f32;
var phi_6793_: f32;
let _e485 = (*i);
if (_e485 == 0i) {
let _e488 = given.uDrone;
phi_6793_ = _e488;
} else {
let _e489 = (*i);
if (_e489 == 1i) {
let _e492 = given.uPad;
phi_6792_ = _e492;
} else {
let _e493 = (*i);
if (_e493 == 2i) {
let _e496 = given.uTexture;
phi_6791_ = _e496;
} else {
let _e497 = (*i);
if (_e497 == 3i) {
let _e500 = given.uPhrase;
phi_6790_ = _e500;
} else {
phi_6790_ = 0f;
}
let _e502 = phi_6790_;
phi_6791_ = _e502;
}
let _e504 = phi_6791_;
phi_6792_ = _e504;
}
let _e506 = phi_6792_;
phi_6793_ = _e506;
}
let _e508 = phi_6793_;
let _e509 = ucGain;
return clamp((_e508 * _e509), 0f, 1f);
}
fn ucAway_f(c_6: ptr<function, vec2<f32>>, s_1: ptr<function, vec4<f32>>) -> f32 {
let _e486 = (*c_6);
let _e487 = (*s_1);
let _e492 = (*s_1)[3u];
return (length((_e486 - _e487.xz)) - _e492);
}
fn ucCrowd_f(id: ptr<function, vec2<f32>>, h_2: ptr<function, f32>) -> vec4<f32> {
var param_144: vec2<f32>;
var c_7: vec2<f32>;
var param_145: vec2<f32>;
var param_146: vec4<f32>;
var param_147: vec2<f32>;
var param_148: vec4<f32>;
var param_149: vec2<f32>;
var param_150: vec4<f32>;
var param_151: vec2<f32>;
var param_152: vec4<f32>;
var param_153: vec2<f32>;
var param_154: vec4<f32>;
let _e498 = (*id);
param_144 = (_e498 + vec2<f32>(71.3f, 71.3f));
let _e500 = hash21_f((&param_144));
(*h_2) = _e500;
let _e501 = (*id);
let _e503 = (*h_2);
let _e506 = (*h_2);
c_7 = (((_e501 + vec2<f32>(0.5f, 0.5f)) + ((vec2<f32>(fract((_e503 * 57.1f)), fract((_e506 * 91.7f))) - vec2<f32>(0.5f, 0.5f)) * 0.44f)) * 1.16f);
let _e515 = c_7[1u];
let _e518 = c_7[0u];
c_7[0u] = (_e518 + (0.55f * _e515));
let _e520 = ucMany;
let _e521 = (*h_2);
let _e527 = c_7;
param_145 = _e527;
let _e529 = ucSs[0i];
param_146 = _e529;
let _e530 = ucAway_f((&param_145), (&param_146));
let _e531 = c_7;
param_147 = _e531;
let _e533 = ucSs[1i];
param_148 = _e533;
let _e534 = ucAway_f((&param_147), (&param_148));
let _e536 = c_7;
param_149 = _e536;
let _e538 = ucSs[2i];
param_150 = _e538;
let _e539 = ucAway_f((&param_149), (&param_150));
let _e540 = c_7;
param_151 = _e540;
let _e542 = ucSs[3i];
param_152 = _e542;
let _e543 = ucAway_f((&param_151), (&param_152));
let _e546 = c_7;
param_153 = _e546;
let _e548 = ucSs[4i];
param_154 = _e548;
let _e549 = ucAway_f((&param_153), (&param_154));
let _e552 = min((_e520 * (0.3f + (0.24f * fract((_e521 * 37.7f))))), (min(min(min(_e530, _e534), min(_e539, _e543)), _e549) * 0.92f));
let _e553 = c_7[0u];
let _e554 = ucQ;
let _e556 = (*h_2);
let _e561 = ucDeep;
let _e565 = c_7[1u];
return vec4<f32>(_e553, ((_e552 * _e554) * ((0.45f + (0.35f * fract((_e556 * 13.3f)))) - (0.72f * _e561))), _e565, _e552);
}
fn ucCell_f(w_3: ptr<function, vec2<f32>>) -> vec2<f32> {
let _e486 = (*w_3)[0u];
let _e488 = (*w_3)[1u];
let _e491 = (*w_3)[1u];
return floor((vec2<f32>((_e486 - (0.55f * _e488)), _e491) * vec2<f32>(0.862069f, 0.862069f)));
}
fn ucPut_f(s_2: ptr<function, vec4<f32>>, at: ptr<function, vec2<f32>>) {
let _e487 = (*at)[0u];
let _e490 = ucAt[2i][0u];
if (_e487 < _e490) {
let _e492 = (*at);
ucAt[2i] = _e492;
let _e494 = (*s_2);
ucBy[2i] = _e494;
}
let _e496 = (*at)[0u];
let _e499 = ucAt[1i][0u];
if (_e496 < _e499) {
let _e502 = ucAt[1i];
ucAt[2i] = _e502;
let _e505 = ucBy[1i];
ucBy[2i] = _e505;
let _e507 = (*at);
ucAt[1i] = _e507;
let _e508 = (*s_2);
ucBy[1i] = _e508;
}
let _e509 = (*at)[0u];
let _e512 = ucAt[0i][0u];
if (_e509 < _e512) {
let _e515 = ucAt[0i];
ucAt[1i] = _e515;
let _e518 = ucBy[0i];
ucBy[1i] = _e518;
let _e520 = (*at);
ucAt[0i] = _e520;
let _e521 = (*s_2);
ucBy[0i] = _e521;
}
return;
}
fn ucLook_f(p_3: ptr<function, vec2<f32>>, at_1: ptr<function, vec3<f32>>, pit: ptr<function, f32>, far: ptr<function, f32>, narrow: ptr<function, f32>) -> f32 {
let _e491 = given.uRes[0u];
let _e494 = given.uRes[1u];
let _e497 = (*narrow);
let _e501 = given.uSpace;
let _e504 = ucWide;
let _e505 = (((2f * clamp(((_e491 / _e494) * 0.78125f), _e497, 1f)) * mix(1.05f, 0.95f, _e501)) * _e504);
let _e506 = (*pit);
let _e507 = cos(_e506);
let _e508 = (*pit);
let _e509 = sin(_e508);
let _e510 = (*at_1);
let _e513 = (*far);
ucRo = (_e510 + (vec3<f32>(0f, _e509, -(_e507)) * _e513));
let _e517 = (*p_3)[0u];
let _e519 = (*p_3)[1u];
let _e523 = (*p_3)[1u];
ucRd = normalize(vec3<f32>(_e517, ((_e519 * _e507) - (_e505 * _e509)), ((_e523 * _e509) + (_e505 * _e507))));
let _e529 = (*far);
return (_e529 / (_e505 * _e494));
}
fn ucOn_f(p_4: ptr<function, vec2<f32>>, at_2: ptr<function, vec2<f32>>, px_1: ptr<function, f32>, lit_1: ptr<function, f32>, amb_1: ptr<function, f32>) -> vec4<f32> {
var param_155: vec2<f32>;
var param_156: vec3<f32>;
var param_157: f32;
var param_158: f32;
var param_159: f32;
var ro: vec3<f32>;
var rd: vec3<f32>;
var S: vec4<f32>;
var param_160: vec4<f32>;
var param_161: vec2<f32>;
var param_162: vec2<f32>;
var s_3: vec4<f32>;
var param_163: vec2<f32>;
var param_164: f32;
var param_165: vec4<f32>;
var param_166: vec2<f32>;
var param_167: i32;
var param_168: f32;
var param_169: vec3<f32>;
var param_170: f32;
var param_171: vec3<f32>;
var param_172: f32;
var param_173: f32;
var param_174: f32;
var param_175: f32;
var param_176: f32;
var param_177: f32;
var param_178: f32;
var d_2: vec3<f32>;
var W: vec3<f32>;
var param_179: f32;
var param_180: f32;
var param_181: f32;
var param_182: vec3<f32>;
var param_183: vec3<f32>;
var param_184: f32;
var param_185: vec3<f32>;
var param_186: vec3<f32>;
var param_187: vec3<f32>;
var param_188: f32;
var param_189: vec3<f32>;
var param_190: f32;
var param_191: f32;
var param_192: f32;
var param_193: f32;
var param_194: f32;
var param_195: f32;
var param_196: f32;
var param_197: f32;
var n_2: vec3<f32>;
var param_198: f32;
var param_199: f32;
var param_200: f32;
var param_201: f32;
var param_202: f32;
var param_203: f32;
var param_204: f32;
var param_205: f32;
var param_206: f32;
var param_207: vec3<f32>;
var param_208: vec4<f32>;
var param_209: f32;
var param_210: f32;
var param_211: f32;
var param_212: f32;
var param_213: vec2<f32>;
var param_214: f32;
var param_215: f32;
var param_216: f32;
var param_217: f32;
var param_218: f32;
var param_219: f32;
var param_220: vec3<f32>;
var param_221: vec4<f32>;
var param_222: f32;
var param_223: i32;
var param_224: f32;
var param_225: f32;
var param_226: f32;
var param_227: f32;
var param_228: f32;
var param_229: f32;
var param_230: vec2<f32>;
var param_231: vec2<f32>;
var param_232: f32;
var param_233: vec3<f32>;
var param_234: vec4<f32>;
var param_235: f32;
var param_236: f32;
var param_237: f32;
var param_238: f32;
var phi_6816_: f32;
var phi_7115_: f32;
var phi_6818_: i32;
var phi_6817_: i32;
var phi_2939_: bool;
var phi_7241_: f32;
var phi_7126_: i32;
var phi_7238_: f32;
var phi_7123_: i32;
var local_2: i32;
var local_3: i32;
var local_4: i32;
var phi_7073_: vec2<f32>;
var phi_6819_: i32;
var local_5: f32;
var phi_3062_: bool;
var phi_6820_: i32;
var phi_6958_: i32;
var phi_6945_: vec3<f32>;
var phi_6932_: mat3x3<f32>;
var phi_6921_: vec3<f32>;
var phi_6910_: vec3<f32>;
var phi_6903_: f32;
var phi_6896_: f32;
var phi_6889_: f32;
var phi_6876_: i32;
var phi_6821_: i32;
var phi_6823_: i32;
var phi_6825_: i32;
var phi_6828_: vec3<f32>;
var phi_6832_: f32;
var phi_6833_: f32;
var phi_6841_: f32;
var phi_6840_: f32;
var phi_6835_: i32;
var phi_6849_: f32;
var phi_6851_: f32;
var phi_6847_: f32;
var phi_6848_: f32;
var phi_6846_: f32;
var phi_3396_: bool;
var phi_6854_: f32;
var phi_6852_: f32;
var phi_6956_: i32;
var phi_6943_: vec3<f32>;
var phi_6930_: mat3x3<f32>;
var phi_6919_: vec3<f32>;
var phi_6908_: vec3<f32>;
var phi_6901_: f32;
var phi_6894_: f32;
var phi_6887_: f32;
var phi_6874_: i32;
var phi_6970_: f32;
var phi_7011_: f32;
var phi_6993_: vec3<f32>;
var phi_6985_: f32;
var phi_6983_: f32;
var phi_6978_: vec3<f32>;
var phi_6981_: f32;
var phi_6989_: f32;
var phi_6986_: i32;
var phi_3711_: bool;
var phi_7106_: bool;
var phi_7183_: f32;
var local_6: f32;
var phi_6994_: f32;
var phi_6995_: vec3<f32>;
var phi_7003_: vec3<f32>;
var phi_7004_: vec3<f32>;
var phi_7044_: f32;
var phi_7020_: vec3<f32>;
var phi_7014_: vec3<f32>;
var phi_7013_: f32;
var phi_7012_: i32;
var phi_7198_: vec3<f32>;
var phi_7195_: f32;
var phi_7196_: vec3<f32>;
var phi_7193_: f32;
var local_7: f32;
var local_8: vec3<f32>;
var local_9: vec3<f32>;
var phi_7065_: vec2<f32>;
var phi_7015_: i32;
var local_10: f32;
var local_11: i32;
var local_12: i32;
var local_13: vec3<f32>;
var local_14: mat3x3<f32>;
var local_15: vec3<f32>;
var local_16: vec3<f32>;
var local_17: f32;
var local_18: f32;
var local_19: f32;
var local_20: i32;
var local_21: i32;
var local_22: f32;
var local_23: f32;
var local_24: f32;
var local_25: f32;
var local_26: f32;
let _e582 = given.uRes[0u];
let _e585 = given.uRes[1u];
let _e591 = ucLie;
let _e594 = ucLie;
let _e597 = ucTop;
let _e600 = ucLie;
let _e603 = (*p_4);
param_155 = _e603;
param_156 = vec3<f32>((0.1f - (0.5f * clamp((1.3f - (_e582 / _e585)), 0f, 1f))), (0.55f * _e591), 0f);
param_157 = ((0.72f - (0.56f * _e594)) + (0.82f * _e597));
param_158 = (8.6f - (2.2f * _e600));
param_159 = 0.56f;
let _e604 = ucLook_f((&param_155), (&param_156), (&param_157), (&param_158), (&param_159));
(*px_1) = _e604;
(*amb_1) = 1f;
(*lit_1) = 1f;
let _e605 = ucRo;
ro = _e605;
let _e606 = ucRd;
rd = _e606;
let _e608 = ro[1u];
let _e610 = rd[1u];
let _e613 = (_e608 / max(-(_e610), 0.001f));
let _e615 = given.uTone;
let _e616 = mix(0.16f, 0.06f, _e615);
(*at_2) = (_e605 + (_e606 * _e613)).xz;
ucTg = _e613;
let _e620 = ucMore;
if _e620 {
let _e621 = ucSp;
let _e624 = ucQ;
phi_6816_ = ((1.105f + (0.68f * _e621)) * max(1f, _e624));
} else {
phi_6816_ = 1.095f;
}
let _e628 = phi_6816_;
let _e630 = ucSs[0i];
S = _e630;
ucAt[2i] = vec2<f32>(90000f, 90000f);
ucAt[1i] = vec2<f32>(90000f, 90000f);
ucAt[0i] = vec2<f32>(90000f, 90000f);
phi_7115_ = _e628;
phi_6818_ = -1i;
phi_6817_ = 0i;
loop {
let _e635 = phi_7115_;
let _e637 = phi_6818_;
let _e639 = phi_6817_;
local_2 = _e637;
local_3 = _e637;
local_4 = _e637;
local_5 = _e635;
local_20 = _e637;
if (_e639 < 5i) {
let _e642 = ucSs[_e639];
let _e647 = ucSs[_e639][3u];
let _e649 = ((_e605 - _e642.xyz) / vec3(_e647));
let _e650 = dot(_e649, _e606);
let _e655 = sqrt(max((dot(_e649, _e649) - (_e650 * _e650)), 0f));
let _e656 = ucMore;
if _e656 {
let _e657 = (_e655 < _e635);
phi_2939_ = _e657;
if _e657 {
let _e658 = ucSs[_e639][3u];
phi_2939_ = (_e658 > 0.06f);
}
let _e661 = phi_2939_;
if _e661 {
let _e663 = ucSs[_e639][3u];
let _e667 = ucSs[_e639];
param_160 = _e667;
param_161 = vec2<f32>((-(_e650) * _e663), f32(_e639));
ucPut_f((&param_160), (&param_161));
}
phi_7238_ = _e635;
phi_7123_ = _e637;
} else {
phi_7241_ = _e635;
phi_7126_ = _e637;
if (_e655 < _e635) {
phi_7241_ = _e655;
phi_7126_ = _e639;
}
let _e670 = phi_7241_;
let _e672 = phi_7126_;
phi_7238_ = _e670;
phi_7123_ = _e672;
}
let _e674 = phi_7238_;
let _e676 = phi_7123_;
local_10 = _e674;
local_11 = _e676;
continue;
} else {
break;
}
continuing {
let _e1512 = local_10;
phi_7115_ = _e1512;
let _e1515 = local_11;
phi_6818_ = _e1515;
phi_6817_ = (_e639 + 1i);
}
}
let _e678 = ucMore;
let _e681 = local_2;
if (!(_e678) && (_e681 >= 0i)) {
let _e685 = local_3;
ucAt[0i] = vec2<f32>(0f, f32(_e685));
let _e689 = local_4;
let _e691 = ucSs[_e689];
ucBy[0i] = _e691;
}
let _e693 = ucMany;
phi_7073_ = vec2<f32>();
if (_e693 > 0f) {
let _e695 = ro[1u];
let _e697 = rd[1u];
param_162 = (_e605 + (_e606 * min(((_e695 - 0.2f) / max(-(_e697), 0.001f)), 60f))).xz;
let _e705 = ucCell_f((&param_162));
phi_7073_ = _e705;
}
let _e707 = phi_7073_;
phi_6819_ = 0i;
loop {
let _e709 = phi_6819_;
let _e710 = ucMany;
if (_e709 < select(0i, 9i, (_e710 > 0f))) {
param_163 = (_e707 + vec2<f32>((f32((_e709 - (i32(floor((f32(_e709) / f32(3i)))) * 3i))) - 1f), (f32((_e709 / 3i)) - 1f)));
let _e728 = ucCrowd_f((&param_163), (&param_164));
let _e729 = param_164;
s_3 = _e728;
let _e731 = (_e605 - _e728.xyz);
let _e732 = dot(_e731, _e606);
let _e734 = s_3[3u];
let _e736 = local_5;
let _e737 = (_e736 * _e734);
let _e738 = s_3[3u];
let _e739 = (_e738 > 0.06f);
phi_3062_ = _e739;
if _e739 {
phi_3062_ = ((dot(_e731, _e731) - (_e732 * _e732)) < (_e737 * _e737));
}
let _e746 = phi_3062_;
if _e746 {
param_165 = _e728;
param_166 = vec2<f32>(-(_e732), (10f + _e729));
ucPut_f((&param_165), (&param_166));
}
continue;
} else {
break;
}
continuing {
phi_6819_ = (_e709 + 1i);
}
}
phi_6820_ = 0i;
phi_6958_ = 0i;
phi_6945_ = vec3<f32>(1f, 1f, 1f);
phi_6932_ = mat3x3<f32>(vec3<f32>(1f, 0f, 0f), vec3<f32>(0f, 1f, 0f), vec3<f32>(0f, 0f, 1f));
phi_6921_ = vec3<f32>(1f, 1f, 1f);
phi_6910_ = vec3<f32>(1f, 1f, 1f);
phi_6903_ = 1f;
phi_6896_ = 0f;
phi_6889_ = 1f;
let _e1556 = local_20;
phi_6876_ = _e1556;
loop {
let _e752 = phi_6820_;
let _e754 = phi_6958_;
let _e756 = phi_6945_;
let _e758 = phi_6932_;
let _e760 = phi_6921_;
let _e762 = phi_6910_;
let _e764 = phi_6903_;
let _e766 = phi_6896_;
let _e768 = phi_6889_;
let _e770 = phi_6876_;
let _e771 = ucMore;
if _e771 {
let _e772 = ucSp;
phi_6821_ = select(2i, 3i, (_e772 > 0f));
} else {
phi_6821_ = 1i;
}
let _e776 = phi_6821_;
phi_6956_ = _e754;
phi_6943_ = _e756;
phi_6930_ = _e758;
phi_6919_ = _e760;
phi_6908_ = _e762;
phi_6901_ = _e764;
phi_6894_ = _e766;
phi_6887_ = _e768;
phi_6874_ = _e770;
if (_e752 < _e776) {
let _e780 = ucAt[0i][0u];
if (_e780 > 80000f) {
phi_6956_ = _e754;
phi_6943_ = _e756;
phi_6930_ = _e758;
phi_6919_ = _e760;
phi_6908_ = _e762;
phi_6901_ = _e764;
phi_6894_ = _e766;
phi_6887_ = _e768;
phi_6874_ = _e770;
break;
}
let _e783 = ucBy[0i];
S = _e783;
let _e786 = ucAt[0i][1u];
let _e787 = (_e786 - 10f);
let _e788 = ucMore;
if _e788 {
let _e790 = ucBy[1i];
ucBy[0i] = _e790;
let _e791 = ucAt[1i];
ucAt[0i] = _e791;
let _e793 = ucBy[2i];
ucBy[1i] = _e793;
let _e794 = ucAt[2i];
ucAt[1i] = _e794;
}
let _e795 = (_e787 < 0f);
if _e795 {
phi_6823_ = i32((_e786 + 0.5f));
} else {
phi_6823_ = 9i;
}
let _e799 = phi_6823_;
local_21 = _e799;
if _e795 {
phi_6825_ = _e799;
} else {
phi_6825_ = i32((fract((_e787 * 7.7f)) * 4.99f));
}
let _e805 = phi_6825_;
let _e806 = S;
param_167 = _e805;
let _e809 = ucHear_f((&param_167));
ucLv = _e809;
let _e811 = given.uHits;
let _e812 = (_e805 == 4i);
ucRing = (_e811 * select(0.35f, 1.3f, _e812));
ucHole = select(0.1f, 0.36f, _e812);
let _e816 = (_e799 < 5i);
local_12 = _e805;
if _e816 {
let _e818 = UC_AX[_e805];
phi_6828_ = _e818;
} else {
param_168 = _e787;
let _e819 = ucTilt_f((&param_168));
phi_6828_ = _e819;
}
let _e821 = phi_6828_;
let _e824 = given.uOwn[2i];
if _e816 {
let _e832 = ((_e805 + 1i) * 7i);
phi_6832_ = ((f32((_e832 - (i32(floor((f32(_e832) / f32(5i)))) * 5i))) * 1.7f) + 0.35f);
} else {
phi_6832_ = (_e787 * 40f);
}
let _e845 = phi_6832_;
param_169 = normalize((_e821 + vec3<f32>(0f, (2.5f * max(-(_e824), 0f)), 0f)));
param_170 = _e845;
let _e846 = ucFrame_f((&param_169), (&param_170));
let _e848 = S[3u];
let _e849 = S[3u];
let _e850 = ucQ;
let _e852 = S[3u];
let _e853 = vec3<f32>(_e848, (_e849 * _e850), _e852);
let _e855 = (((_e605 - _e806.xyz) * _e846) / _e853);
let _e857 = ((_e606 * _e846) / _e853);
let _e858 = dot(_e857, _e857);
let _e860 = (dot(_e855, _e857) / _e858);
let _e861 = ucLv;
let _e862 = ucRing;
let _e867 = ucSp;
let _e869 = ((1.081f + (0.024f * min(max(_e861, _e862), 1f))) + (0.68f * _e867));
let _e870 = (_e860 * _e860);
let _e871 = dot(_e855, _e855);
let _e875 = (_e870 - ((_e871 - (_e869 * _e869)) / _e858));
let _e876 = step(_e875, 0f);
let _e878 = -(_e860);
let _e879 = sqrt(max(_e875, 0f));
let _e880 = (_e878 - _e879);
let _e882 = (1f / sqrt(_e858));
let _e885 = (_e870 - ((_e871 - 0.998f) / _e858));
local_13 = _e853;
local_14 = _e846;
local_15 = _e857;
local_16 = _e855;
local_17 = _e876;
if (_e885 > 0f) {
phi_6833_ = (_e878 - sqrt(_e885));
} else {
phi_6833_ = 100000f;
}
let _e890 = phi_6833_;
let _e893 = min(min((_e878 + _e879), _e613), _e890);
let _e895 = ucSp;
phi_6841_ = 1f;
phi_6840_ = _e880;
phi_6835_ = 0i;
phi_6849_ = _e880;
loop {
let _e900 = phi_6841_;
let _e902 = phi_6840_;
let _e904 = phi_6835_;
let _e906 = phi_6849_;
let _e907 = ucSp;
phi_6848_ = _e906;
phi_6846_ = _e900;
if (_e904 < select(10i, 46i, (_e907 > 0f))) {
let _e912 = (_e855 + (_e857 * _e902));
let _e913 = length(_e912);
param_171 = (_e912 / vec3(_e913));
param_172 = _e913;
let _e916 = ucFar_f((&param_171), (&param_172));
phi_6851_ = _e906;
phi_6847_ = _e900;
if (_e916 < _e900) {
phi_6851_ = _e902;
phi_6847_ = _e916;
}
let _e919 = phi_6851_;
let _e921 = phi_6847_;
local_22 = _e921;
local_24 = _e919;
if ((_e916 < 0.004f) || (_e902 > _e893)) {
phi_6848_ = _e919;
phi_6846_ = _e921;
break;
}
let _e926 = ucSp;
local_23 = (_e902 + max(((_e916 * _e882) * select(0.87f, 0.65f, (_e926 > 0f))), ((_e893 - _e880) / select(9f, 70f, (_e895 > 0f)))));
continue;
} else {
break;
}
continuing {
let _e1567 = local_22;
phi_6841_ = _e1567;
let _e1570 = local_23;
phi_6840_ = _e1570;
phi_6835_ = (_e904 + 1i);
let _e1574 = local_24;
phi_6849_ = _e1574;
}
}
let _e934 = phi_6848_;
let _e936 = phi_6846_;
let _e938 = (_e934 + (_e936 * _e882));
let _e939 = (_e890 < _e613);
phi_3396_ = _e939;
if _e939 {
phi_3396_ = ((_e938 > _e890) || (_e936 > 0.004f));
}
let _e944 = phi_3396_;
phi_6854_ = _e938;
phi_6852_ = _e936;
if _e944 {
phi_6854_ = _e890;
phi_6852_ = 0f;
}
let _e946 = phi_6854_;
let _e948 = phi_6852_;
let _e949 = (*px_1);
let _e951 = S[3u];
local_18 = _e946;
local_19 = _e948;
if (((_e948 < (0.0045f + ((0.6f * _e949) / _e951))) && (_e946 < _e613)) && (_e876 < 0.5f)) {
phi_6956_ = _e805;
phi_6943_ = _e853;
phi_6930_ = _e846;
phi_6919_ = _e857;
phi_6908_ = _e855;
phi_6901_ = _e876;
phi_6894_ = _e946;
phi_6887_ = _e948;
phi_6874_ = _e799;
break;
}
continue;
} else {
break;
}
continuing {
phi_6820_ = (_e752 + 1i);
let _e1532 = local_12;
phi_6958_ = _e1532;
let _e1535 = local_13;
phi_6945_ = _e1535;
let _e1538 = local_14;
phi_6932_ = _e1538;
let _e1541 = local_15;
phi_6921_ = _e1541;
let _e1544 = local_16;
phi_6910_ = _e1544;
let _e1547 = local_17;
phi_6903_ = _e1547;
let _e1550 = local_18;
phi_6896_ = _e1550;
let _e1553 = local_19;
phi_6889_ = _e1553;
let _e1558 = local_21;
phi_6876_ = _e1558;
}
}
let _e961 = phi_6956_;
let _e963 = phi_6943_;
let _e965 = phi_6930_;
let _e967 = phi_6919_;
let _e969 = phi_6908_;
let _e971 = phi_6901_;
let _e973 = phi_6894_;
let _e975 = phi_6887_;
let _e977 = phi_6874_;
phi_7044_ = 1f;
phi_7020_ = vec3<f32>(0f, 0f, 0f);
if (_e977 >= 0i) {
let _e981 = S[3u];
let _e983 = (*px_1);
param_173 = 1.2f;
param_174 = 0f;
param_175 = (((_e975 - 0.0045f) * _e981) / _e983);
let _e985 = ucS_f((&param_173), (&param_174), (&param_175));
let _e986 = (*px_1);
param_176 = 0f;
param_177 = (2f * _e986);
param_178 = (_e613 - _e973);
let _e989 = ucS_f((&param_176), (&param_177), (&param_178));
let _e992 = ((_e985 * _e989) * (1f - _e971));
let _e994 = (_e969 + (_e967 * _e973));
let _e995 = length(_e994);
let _e998 = (_e994 / vec3(max(_e995, 0.001f)));
d_2 = _e998;
let _e1000 = (_e605 + (_e606 * _e973));
W = _e1000;
let _e1001 = ucL;
let _e1002 = (_e1001 * _e965);
let _e1004 = W[1u];
param_179 = 0.05f;
param_180 = 0.015f;
param_181 = _e1004;
let _e1005 = ucS_f((&param_179), (&param_180), (&param_181));
let _e1008 = normalize((_e965 * (_e998 / _e963)));
let _e1011 = given.uKind[_e961];
let _e1013 = ((_e1011 * 0.75f) + vec3<f32>(0.12f, 0.12f, 0.12f));
let _e1014 = (*px_1);
let _e1015 = S[3u];
let _e1018 = -(dot(_e1008, _e606));
param_182 = _e998;
param_183 = _e1002;
param_184 = ((_e1014 / _e1015) / sqrt(max(_e1018, 0.15f)));
let _e1024 = UC_B[_e961];
param_185 = _e1024;
let _e1026 = UC_C[_e961];
param_186 = _e1026;
param_187 = _e1013;
param_188 = (_e1005 * 0.9f);
let _e1027 = ucSkin_f((&param_182), (&param_183), (&param_184), (&param_185), (&param_186), (&param_187), (&param_188), (&param_189), (&param_190), (&param_191));
let _e1028 = param_189;
let _e1029 = param_190;
let _e1030 = param_191;
let _e1031 = ucSp;
if (_e1031 > 0f) {
param_192 = 1.06f;
param_193 = 1.12f;
param_194 = _e995;
let _e1033 = ucS_f((&param_192), (&param_193), (&param_194));
phi_6970_ = _e1033;
} else {
phi_6970_ = 0f;
}
let _e1035 = phi_6970_;
let _e1036 = ucL;
let _e1037 = dot(_e1008, _e1036);
let _e1038 = ucSp;
phi_7011_ = _e1030;
phi_6993_ = _e1027;
phi_6985_ = 1f;
phi_6983_ = _e1029;
phi_6978_ = _e1028;
if (_e1038 > 0f) {
let _e1041 = d_2[2u];
let _e1044 = d_2[0u];
let _e1047 = normalize(vec3<f32>(-(_e1041), 0f, (_e1044 + 0.00001f)));
let _e1050 = ucK2_[0u];
let _e1053 = ucK2_[1u];
let _e1060 = vec3(_e1035);
let _e1065 = UC_B[_e961];
let _e1066 = UC_C[_e961];
let _e1073 = ucDye;
let _e1075 = ucLv;
let _e1082 = ucDark;
param_195 = 0.85f;
param_196 = 1.35f;
param_197 = _e995;
let _e1089 = ucS_f((&param_195), (&param_196), (&param_197));
let _e1090 = ucSp;
phi_7011_ = (_e1030 * (1f - _e1035));
phi_6993_ = mix(_e1027, mix(mix(mix(_e1065, _e1066, vec3((0.5f + (0.5f * sin((_e995 * 27f)))))), _e1013, vec3(max((_e1073 * 0.8f), (0.5f * _e1075)))), ((_e1013 * 0.12f) + vec3<f32>(0.02f, 0.02f, 0.02f)), vec3(_e1082)), _e1060);
phi_6985_ = mix(1f, _e1089, _e1090);
phi_6983_ = mix(_e1029, 1f, _e1035);
phi_6978_ = normalize((mix(_e1028, (((_e1047 * _e1050) + (cross(_e998, _e1047) * _e1053)) + (_e998 * (0.05f + (0.2f * _e1035)))), _e1060) + (_e1047 * 0.0001f)));
}
let _e1093 = phi_7011_;
let _e1095 = phi_6993_;
let _e1097 = phi_6985_;
let _e1099 = phi_6983_;
let _e1101 = phi_6978_;
let _e1104 = normalize((_e965 * (_e1101 / _e963)));
n_2 = _e1104;
let _e1105 = ucL;
let _e1109 = ucSp;
if (_e1109 > 0f) {
param_198 = -0.1f;
param_199 = 0.25f;
param_200 = _e1037;
let _e1111 = ucS_f((&param_198), (&param_199), (&param_200));
param_201 = -0.5f;
param_202 = 0.1f;
param_203 = _e1037;
let _e1112 = ucS_f((&param_201), (&param_202), (&param_203));
phi_6981_ = mix(_e1111, _e1112, _e1035);
} else {
param_204 = -0.1f;
param_205 = 0.25f;
param_206 = _e1037;
let _e1114 = ucS_f((&param_204), (&param_205), (&param_206));
phi_6981_ = _e1114;
}
let _e1116 = phi_6981_;
phi_6989_ = (((clamp((dot(_e1104, _e1105) * 1.1f), 0f, 1f) * _e1116) * _e1099) * _e1097);
phi_6986_ = 0i;
loop {
let _e1121 = phi_6989_;
let _e1123 = phi_6986_;
local_6 = _e1121;
local_26 = _e1121;
let _e1124 = ucMore;
if (_e1123 < select(1i, 5i, _e1124)) {
let _e1127 = ucMore;
if _e1127 {
let _e1128 = (_e1123 != _e977);
phi_3711_ = _e1128;
if _e1128 {
let _e1131 = ucSs[_e1123][3u];
phi_3711_ = (_e1131 > 0.06f);
}
let _e1134 = phi_3711_;
phi_7106_ = _e1134;
} else {
phi_7106_ = ((_e961 == 1i) || (_e961 == 3i));
}
let _e1139 = phi_7106_;
phi_7183_ = _e1121;
if _e1139 {
param_207 = _e1000;
let _e1141 = ucSs[_e1123];
param_208 = _e1141;
param_209 = _e616;
let _e1142 = ucShade_f((&param_207), (&param_208), (&param_209));
phi_7183_ = (_e1121 * _e1142);
}
let _e1145 = phi_7183_;
local_25 = _e1145;
continue;
} else {
break;
}
continuing {
let _e1600 = local_25;
phi_6989_ = _e1600;
phi_6986_ = (_e1123 + 1i);
}
}
let _e1147 = S[3u];
param_210 = 0f;
param_211 = 0.6f;
param_212 = (_e1004 / _e1147);
let _e1149 = ucS_f((&param_210), (&param_211), (&param_212));
let _e1156 = ((mix(0.35f, 1f, _e1149) * (0.6f + (0.4f * _e1099))) * (0.4f + (0.6f * _e1097)));
let _e1159 = given.uOwn[7i];
let _e1608 = local_26;
phi_6994_ = _e1608;
if (_e1159 > 0f) {
let _e1162 = W[1u];
param_213 = (_e1000.xz + vec2((_e1162 * 0.4f)));
let _e1166 = ucNet_f((&param_213));
let _e1170 = local_6;
phi_6994_ = (_e1170 * mix(1f, _e1166, (_e1159 * 0.8f)));
}
let _e1173 = phi_6994_;
let _e1174 = ucSun;
let _e1177 = ucSky;
let _e1179 = n_2[1u];
let _e1185 = (_e1095 * (((_e1174 * _e1173) * 1.15f) + ((_e1177 * ((_e1179 * 0.5f) + 0.5f)) * _e1156)));
let _e1186 = ucDark;
phi_6995_ = _e1185;
if (_e1186 > 0f) {
let _e1191 = (1f - clamp(-(dot(_e1104, _e606)), 0f, 1f));
let _e1192 = ucL;
let _e1198 = ucDark;
let _e1199 = ucSun;
let _e1203 = ucSky;
let _e1210 = n_2[1u];
phi_6995_ = (_e1185 + (((((_e1199 * pow(clamp(dot(_e1104, normalize((_e1192 - _e606))), 0f, 1f), 34f)) * _e1173) * 1.3f) + (((_e1203 * (0.15f + (((1.3f * _e1191) * _e1191) * _e1191))) * _e1156) * clamp((_e1210 + 0.5f), 0f, 1f))) * _e1198));
}
let _e1218 = phi_6995_;
let _e1219 = ucNight;
phi_7003_ = _e1218;
if (_e1219 > 0f) {
let _e1221 = UC_LAMP;
let _e1223 = ucDye;
let _e1227 = ucLv;
let _e1230 = ucRing;
let _e1234 = ucBo;
let _e1237 = (1f - _e1035);
let _e1243 = ucDark;
let _e1246 = ucNight;
let _e1252 = ucPo;
phi_7003_ = (_e1218 + (((mix(_e1221, (_e1013 * 1.15f), vec3(max(0.35f, _e1223))) * ((0.5f + (0.9f * _e1227)) + (0.8f * _e1230))) * _e1246) * ((_e1095 * ((((((1f - (0.72f * _e1234)) * _e1237) * (0.45f + (0.55f * clamp(_e1018, 0f, 1f)))) * (1f - _e1243)) * 1.35f) + (_e1035 * 0.16f))) + vec3(((2.6f * _e1252) * _e1237)))));
}
let _e1260 = phi_7003_;
let _e1262 = ucHole;
let _e1265 = (_e998.xz / vec2(sin(_e1262)));
let _e1266 = UC_B[_e961];
let _e1267 = ucSun;
param_214 = 0.1f;
param_215 = 1.1f;
param_216 = -(dot(_e1265, normalize((_e1002.xz + vec2<f32>(0.0001f, 0.0001f)))));
let _e1274 = ucS_f((&param_214), (&param_215), (&param_216));
let _e1276 = length(_e1265);
param_217 = 0.75f;
param_218 = 1f;
param_219 = _e1276;
let _e1277 = ucS_f((&param_217), (&param_218), (&param_219));
let _e1283 = (_e1266 * ((vec3<f32>(0.05f, 0.05f, 0.05f) + (((_e1267 * 0.3f) * _e1274) * _e1277)) + vec3((0.06f * _e1276))));
let _e1284 = ucNight;
phi_7004_ = _e1283;
if (_e1284 > 0f) {
let _e1286 = ucNight;
let _e1288 = ucLv;
phi_7004_ = (_e1283 + ((vec3<f32>(1f, 0.75f, 0.45f) * _e1286) * (0.5f + _e1288)));
}
let _e1293 = phi_7004_;
phi_7044_ = (1f - _e992);
phi_7020_ = (mix(_e1260, _e1293, vec3(_e1093)) * _e992);
}
let _e1299 = phi_7044_;
let _e1301 = phi_7020_;
phi_7014_ = vec3<f32>(1f, 1f, 1f);
phi_7013_ = 9f;
phi_7012_ = 0i;
loop {
let _e1303 = phi_7014_;
let _e1305 = phi_7013_;
let _e1307 = phi_7012_;
local_7 = _e1305;
local_8 = _e1303;
local_9 = _e1303;
if (_e1307 < 5i) {
let _e1310 = ucSs[_e1307];
S = _e1310;
let _e1311 = (*at_2);
let _e1316 = S[3u];
let _e1317 = (length((_e1311 - _e1310.xz)) / _e1316);
let _e1320 = given.uOwn[2i];
let _e1324 = ucNight;
if (_e1317 > ((4f + (2f * max(_e1320, 0f))) + _e1324)) {
phi_7196_ = _e1303;
phi_7193_ = _e1305;
continue;
}
let _e1327 = (*lit_1);
let _e1329 = (*at_2)[0u];
let _e1331 = (*at_2)[1u];
param_220 = vec3<f32>(_e1329, 0f, _e1331);
let _e1333 = S;
param_221 = _e1333;
param_222 = _e616;
let _e1334 = ucShade_f((&param_220), (&param_221), (&param_222));
(*lit_1) = min(_e1327, _e1334);
let _e1336 = ucSp;
let _e1338 = ucD;
phi_7198_ = _e1303;
phi_7195_ = _e1305;
if ((_e1336 > 0f) && (_e1338 < _e1305)) {
let _e1341 = ucD;
let _e1342 = ucC;
phi_7198_ = _e1342;
phi_7195_ = _e1341;
}
let _e1344 = phi_7198_;
let _e1346 = phi_7195_;
let _e1348 = max((_e1317 - 0.82f), 0f);
let _e1354 = (*amb_1);
(*amb_1) = (_e1354 * (1f - (0.62f * exp((_e1348 * -4.5f)))));
let _e1356 = ucNight;
if (_e1356 > 0f) {
let _e1358 = ucNight;
let _e1359 = UC_LAMP;
let _e1362 = given.uKind[_e1307];
param_223 = _e1307;
let _e1365 = ucHear_f((&param_223));
let _e1370 = max((_e1317 - 0.8f), 0f);
let _e1376 = ucWarm;
ucWarm = (_e1376 + ((((mix(_e1359, _e1362, vec3<f32>(0.4f, 0.4f, 0.4f)) * _e1358) * (0.4f + (0.9f * _e1365))) * exp((_e1370 * -1.7f))) * 0.75f));
}
phi_7196_ = _e1344;
phi_7193_ = _e1346;
continue;
} else {
break;
}
continuing {
let _e1379 = phi_7196_;
let _e1381 = phi_7193_;
phi_7014_ = _e1379;
phi_7013_ = _e1381;
phi_7012_ = (_e1307 + 1i);
}
}
let _e1383 = ucSp;
if (_e1383 > 0f) {
let _e1385 = ucLd;
let _e1387 = normalize(cross(_e1385, vec3<f32>(0.3f, 1f, 0.1f)));
let _e1388 = ucSp;
let _e1391 = local_7;
let _e1393 = clamp((_e1391 / (0.62f * _e1388)), 0f, 1f);
let _e1394 = ucLd;
let _e1397 = local_8;
let _e1400 = local_9;
let _e1403 = atan2(dot(_e1397, cross(_e1394, _e1387)), (dot(_e1400, _e1387) + 0.000001f));
let _e1410 = (*lit_1);
param_224 = 1f;
param_225 = 0.75f;
param_226 = _e1393;
let _e1411 = ucS_f((&param_224), (&param_225), (&param_226));
param_227 = (0.2f + (0.6f * _e1393));
param_228 = (0.75f + (0.25f * _e1393));
param_229 = (abs((fract((_e1403 * 4.138028f)) - 0.5f)) * 2f);
let _e1417 = ucS_f((&param_227), (&param_228), (&param_229));
(*lit_1) = min(_e1410, (1f - ((0.8f * _e1411) * _e1417)));
}
let _e1421 = ucMany;
phi_7065_ = _e707;
if (_e1421 > 0f) {
let _e1423 = (*at_2);
let _e1424 = ucL;
param_230 = (_e1423 + (_e1424.xz * 0.5f));
let _e1428 = ucCell_f((&param_230));
phi_7065_ = _e1428;
}
let _e1430 = phi_7065_;
phi_7015_ = 0i;
loop {
let _e1432 = phi_7015_;
let _e1433 = ucMany;
if (_e1432 < select(0i, 9i, (_e1433 > 0f))) {
param_231 = (_e1430 + vec2<f32>((f32((_e1432 - (i32(floor((f32(_e1432) / f32(3i)))) * 3i))) - 1f), (f32((_e1432 / 3i)) - 1f)));
let _e1451 = ucCrowd_f((&param_231), (&param_232));
let _e1452 = param_232;
S = _e1451;
let _e1454 = S[3u];
if (_e1454 < 0.06f) {
continue;
}
let _e1456 = (*at_2);
let _e1457 = S;
let _e1461 = S[3u];
let _e1462 = (length((_e1456 - _e1457.xz)) / _e1461);
let _e1463 = (*lit_1);
let _e1465 = (*at_2)[0u];
let _e1467 = (*at_2)[1u];
param_233 = vec3<f32>(_e1465, 0f, _e1467);
param_234 = _e1457;
param_235 = _e616;
let _e1469 = ucShade_f((&param_233), (&param_234), (&param_235));
(*lit_1) = min(_e1463, _e1469);
let _e1472 = max((_e1462 - 0.82f), 0f);
let _e1478 = (*amb_1);
(*amb_1) = (_e1478 * (1f - (0.62f * exp((_e1472 * -4.5f)))));
let _e1480 = ucNight;
if (_e1480 > 0f) {
let _e1482 = ucNight;
let _e1483 = UC_LAMP;
let _e1490 = given.uKind[i32((fract((_e1452 * 7.7f)) * 4.99f))];
let _e1495 = max((_e1462 - 0.8f), 0f);
param_236 = 4f;
param_237 = 1.5f;
param_238 = _e1462;
let _e1500 = ucS_f((&param_236), (&param_237), (&param_238));
let _e1502 = ucWarm;
ucWarm = (_e1502 + ((((mix(_e1483, _e1490, vec3<f32>(0.4f, 0.4f, 0.4f)) * _e1482) * 0.22f) * exp((_e1495 * -2.2f))) * _e1500));
}
continue;
} else {
break;
}
continuing {
phi_7015_ = (_e1432 + 1i);
}
}
return vec4<f32>(_e1301.x, _e1301.y, _e1301.z, _e1299);
}
fn ucTo_f(c_8: ptr<function, vec3<f32>>, k_1: ptr<function, f32>) -> vec3<f32> {
let _e486 = (*c_8);
let _e487 = (*k_1);
return mix(vec3<f32>(1f, 1f, 1f), _e486, vec3(_e487));
}
fn ucGlow_f(d_3: ptr<function, vec3<f32>>, px_2: ptr<function, f32>, blur: ptr<function, f32>, bare: ptr<function, vec3<f32>>) -> vec3<f32> {
var m_4: vec2<f32>;
var param_239: vec3<f32>;
var param_240: i32;
var kind_1: vec3<f32>;
var param_241: vec2<f32>;
var param_242: f32;
var param_243: f32;
var param_244: f32;
var param_245: f32;
var param_246: f32;
var param_247: f32;
var param_248: f32;
var param_249: f32;
var param_250: vec2<f32>;
var param_251: f32;
var param_252: f32;
var param_253: f32;
var param_254: f32;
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
var param_267: vec2<f32>;
var param_268: f32;
var param_269: vec2<f32>;
var param_270: vec3<f32>;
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
var phi_7246_: i32;
var phi_7247_: i32;
var phi_7248_: f32;
var phi_7250_: f32;
let _e532 = (*d_3);
param_239 = _e532;
let _e533 = ucMap_f((&param_239));
m_4 = _e533;
let _e535 = (*d_3)[1u];
let _e536 = (*d_3)[1u];
let _e541 = max(sqrt(max((1f - (_e535 * _e536)), 0f)), 0.02f);
let _e542 = (*px_2);
let _e543 = (_e542 / _e541);
let _e545 = m_4[0u];
let _e546 = abs(_e545);
let _e547 = m_4[0u];
let _e550 = ucFifth;
let _e551 = (_e550 + 2f);
let _e556 = i32((_e551 - (floor((_e551 / 5f)) * 5f)));
if (_e556 == 0i) {
phi_7247_ = 1i;
} else {
if (_e556 == 1i) {
phi_7246_ = 4i;
} else {
phi_7246_ = select(_e556, 0i, (_e556 == 4i));
}
let _e562 = phi_7246_;
phi_7247_ = _e562;
}
let _e564 = phi_7247_;
if (_e564 == 4i) {
let _e567 = given.uHits;
let _e569 = ucGain;
phi_7248_ = clamp(((0.4f * _e567) * _e569), 0f, 1f);
} else {
param_240 = _e564;
let _e572 = ucHear_f((&param_240));
phi_7248_ = _e572;
}
let _e574 = phi_7248_;
let _e576 = m_4[1u];
let _e578 = UC_ROW;
let _e579 = (-(_e576) / _e578);
ucK = _e564;
let _e582 = given.uKind[_e564];
let _e584 = ((_e582 * _e582) + vec3<f32>(0.05f, 0.05f, 0.05f));
kind_1 = _e584;
let _e586 = kind_1[0u];
let _e588 = kind_1[1u];
let _e590 = kind_1[2u];
kind_1 = (_e584 / vec3(max(_e586, max(_e588, _e590))));
param_241 = _e533;
let _e595 = ucPore_f((&param_241), (&param_242));
let _e596 = param_242;
param_243 = -2.5f;
param_244 = 1.5f;
param_245 = ((_e574 * 10f) - _e579);
let _e599 = ucS_f((&param_243), (&param_244), (&param_245));
param_246 = 0.63f;
param_247 = 0.47f;
param_248 = _e546;
let _e601 = ucS_f((&param_246), (&param_247), (&param_248));
let _e602 = ((_e574 * _e599) * _e601);
let _e604 = given.uHits;
param_249 = ((_e579 - (10.5f * (1f - _e604))) * 0.8333333f);
let _e609 = ucBell_f((&param_249));
let _e610 = (_e604 * _e609);
let _e617 = given.uBands[i32(clamp((2f - (_e596 * 0.32f)), 0f, 15f))];
let _e618 = ucFifth;
param_250 = vec2<f32>(_e596, (((_e618 * 4f) + (select(0f, 0.5f, (_e547 > 0f)) * 2f)) + step(0.425f, _e546)));
let _e625 = hash21_f((&param_250));
let _e628 = (*blur);
let _e629 = ((0.008f + (0.008f * _e625)) + _e628);
let _e630 = (*blur);
let _e631 = (_e543 + _e630);
let _e632 = (_e629 + _e631);
param_251 = _e632;
param_252 = (_e629 - _e631);
param_253 = _e595;
let _e634 = ucS_f((&param_251), (&param_252), (&param_253));
let _e637 = (_e634 * min(1f, (0.02f / _e632)));
param_254 = ((_e546 - 0.425f) * 13.333333f);
let _e645 = ucBell_f((&param_254));
param_255 = _e533;
let _e648 = ucKnob_f((&param_255), (&param_256), (&param_257));
let _e649 = param_256;
let _e650 = length(_e648);
param_258 = -2.2f;
param_259 = -1.7f;
let _e651 = m_4[1u];
param_260 = _e651;
let _e652 = ucS_f((&param_258), (&param_259), (&param_260));
let _e653 = ucOld;
param_261 = 1.05f;
param_262 = 0.5f;
param_263 = _e650;
let _e654 = ucS_f((&param_261), (&param_262), (&param_263));
param_264 = 0.35f;
param_265 = 0.2f;
param_266 = _e650;
let _e657 = ucS_f((&param_264), (&param_265), (&param_266));
let _e662 = ucOld;
param_267 = _e533;
param_268 = _e543;
let _e664 = ucSeam_f((&param_267), (&param_268));
param_269 = (_e533 * vec2<f32>(44f, 60f));
let _e670 = noise_f((&param_269));
let _e674 = kind_1;
param_270 = (_e674 * 1.6f);
param_271 = (0.28f * _e602);
let _e681 = ucTo_f((&param_270), (&param_271));
(*bare) = ((_e681 * (((1f - (_e653 * (((0.6f * _e654) * _e652) - (0.1f * _e657)))) * (1f + (((0.55f * _e662) * _e664) * _e652))) * (0.82f + (0.36f * _e670)))) * ((1f + (0.5f * _e602)) + (0.8f * _e610)));
let _e691 = ucGain;
let _e695 = (((0.75f + (1.6f * _e602)) + ((1.2f * _e617) * _e691)) + (2.5f * _e610));
param_272 = 0.09f;
param_273 = 0.07f;
param_274 = _e541;
let _e696 = ucS_f((&param_272), (&param_273), (&param_274));
let _e697 = (*d_3)[1u];
let _e700 = ucSp;
phi_7250_ = _e637;
if (_e700 > 0f) {
let _e702 = ucSp;
let _e704 = (0.74f * _e649);
param_275 = (_e704 + _e631);
param_276 = (_e704 - _e631);
param_277 = (_e650 * _e649);
let _e708 = ucS_f((&param_275), (&param_276), (&param_277));
param_278 = 1.2f;
param_279 = 0.2f;
param_280 = (_e631 / _e649);
let _e714 = ucS_f((&param_278), (&param_279), (&param_280));
phi_7250_ = (_e637 + ((((0.33f * _e702) * _e708) * select(0.8f, 1f, (_e649 > 0.085f))) * _e714));
}
let _e718 = phi_7250_;
let _e724 = ((_e718 * (4f + (5f * fract((_e625 * 7f))))) * _e695);
let _e727 = (((exp(((-(_e595) * _e595) * 900f)) * 0.05f) + (_e645 * 0.06f)) * (0.5f + _e695));
return ((mix(vec3<f32>(1f, 0.86f, 0.66f), _e674, vec3((0.85f * clamp(_e602, 0f, 1f)))) * (_e652 * (_e724 + _e727))) + (vec3<f32>(3.2f, 3.1f, 3f) * (_e696 * step(0f, _e697))));
}
fn hash11_f(n_3: ptr<function, f32>) -> f32 {
let _e485 = (*n_3);
return fract((sin((_e485 * 127.1f)) * 43758.547f));
}
fn ucGone_f(q_3: ptr<function, vec3<f32>>) -> f32 {
var param_281: f32;
var param_282: f32;
var param_283: f32;
var param_284: f32;
var param_285: f32;
var phi_7245_: f32;
var phi_7244_: i32;
var local_27: f32;
var local_28: f32;
let _e490 = ucM;
let _e492 = normalize(cross(_e490, vec3<f32>(0f, 1f, 0f)));
let _e493 = ucM;
let _e495 = (*q_3);
let _e497 = (*q_3);
phi_7245_ = 0f;
phi_7244_ = 0i;
loop {
let _e504 = phi_7245_;
let _e506 = phi_7244_;
local_27 = _e504;
if (_e506 < 2i) {
let _e508 = (_e506 == 0i);
let _e509 = select(53f, 23f, _e508);
let _e510 = (((atan2(dot(_e495, cross(_e492, _e493)), (dot(_e497, _e492) + 0.000001f)) * 0.15915494f) + 0.5f) * _e509);
let _e511 = floor(_e510);
let _e512 = (11f * _e509);
param_281 = (_e511 + _e512);
let _e514 = hash11_f((&param_281));
let _e515 = (_e511 + 1f);
param_282 = ((_e515 - (floor((_e515 / _e509)) * _e509)) + _e512);
let _e521 = hash11_f((&param_282));
param_283 = 0.2f;
param_284 = (0.6f + (0.4f * _e514));
param_285 = (_e510 - _e511);
let _e525 = ucS_f((&param_283), (&param_284), (&param_285));
local_28 = (_e504 + (mix(_e514, _e521, _e525) * select(0.12f, 0.2f, _e508)));
continue;
} else {
break;
}
continuing {
let _e547 = local_28;
phi_7245_ = _e547;
phi_7244_ = (_e506 + 1i);
}
}
let _e531 = (*q_3);
let _e532 = ucM;
let _e536 = given.uOwn[1i];
let _e543 = local_27;
return ((dot(_e531, _e532) - (0.24f + (select(-0.2f, -0.58f, (_e536 < 0f)) * _e536))) + _e543);
}
fn ucIn_f(p_5: ptr<function, vec2<f32>>, at_3: ptr<function, vec2<f32>>, px_3: ptr<function, f32>, lit_2: ptr<function, f32>, amb_2: ptr<function, f32>, spots: ptr<function, vec3<f32>>, tg: ptr<function, f32>) -> vec4<f32> {
var param_286: vec2<f32>;
var param_287: vec3<f32>;
var param_288: f32;
var param_289: f32;
var param_290: f32;
var ro_1: vec3<f32>;
var rd_1: vec3<f32>;
var sc: vec3<f32>;
var F: mat3x3<f32>;
var param_291: vec3<f32>;
var param_292: f32;
var n_4: vec3<f32>;
var param_293: vec3<f32>;
var m_5: vec2<f32>;
var param_294: vec3<f32>;
var k_2: vec2<f32>;
var param_295: vec2<f32>;
var param_296: f32;
var param_297: f32;
var param_298: f32;
var param_299: f32;
var param_300: f32;
var param_301: f32;
var param_302: f32;
var param_303: f32;
var param_304: i32;
var param_305: vec3<f32>;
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
var param_322: vec2<f32>;
var param_323: f32;
var param_324: f32;
var param_325: f32;
var param_326: f32;
var param_327: f32;
var param_328: f32;
var d_4: vec3<f32>;
var param_329: vec3<f32>;
var param_330: f32;
var param_331: f32;
var param_332: f32;
var param_333: vec3<f32>;
var param_334: f32;
var param_335: f32;
var param_336: vec3<f32>;
var param_337: vec3<f32>;
var param_338: f32;
var param_339: f32;
var param_340: f32;
var param_341: vec3<f32>;
var param_342: f32;
var param_343: f32;
var param_344: f32;
var param_345: f32;
var param_346: f32;
var param_347: f32;
var param_348: f32;
var param_349: f32;
var param_350: f32;
var param_351: f32;
var param_352: f32;
var param_353: f32;
var param_354: vec2<f32>;
var param_355: f32;
var param_356: f32;
var param_357: f32;
var param_358: f32;
var param_359: f32;
var param_360: f32;
var param_361: vec3<f32>;
var param_362: f32;
var param_363: f32;
var param_364: f32;
var param_365: vec3<f32>;
var param_366: f32;
var param_367: f32;
var param_368: f32;
var param_369: vec3<f32>;
var param_370: f32;
var param_371: f32;
var param_372: vec3<f32>;
var param_373: f32;
var param_374: f32;
var param_375: f32;
var param_376: f32;
var param_377: f32;
var param_378: f32;
var param_379: f32;
var param_380: f32;
var param_381: f32;
var param_382: f32;
var param_383: f32;
var param_384: f32;
var param_385: f32;
var param_386: f32;
var param_387: f32;
var param_388: f32;
var param_389: f32;
var param_390: f32;
var phi_7251_: f32;
var phi_7252_: f32;
var phi_7253_: f32;
var phi_7254_: vec3<f32>;
var phi_7255_: vec3<f32>;
var phi_7256_: vec3<f32>;
var phi_7257_: vec3<f32>;
var phi_7258_: vec3<f32>;
var phi_7275_: vec3<f32>;
var phi_7262_: f32;
var phi_7272_: vec3<f32>;
var phi_7259_: f32;
var phi_7263_: vec3<f32>;
var phi_7267_: vec3<f32>;
var phi_7284_: vec3<f32>;
var phi_7276_: f32;
var phi_7277_: f32;
var phi_5518_: bool;
var phi_5519_: bool;
var phi_7278_: vec3<f32>;
var phi_7279_: f32;
var phi_7282_: f32;
let _e606 = given.uOwn[0i];
ucWide = (1f - (0.58f * max(_e606, 0f)));
let _e612 = given.uOwn[2i];
let _e616 = exp2((_e612 * select(1.2f, 0.75f, (_e612 > 0f))));
let _e617 = ucLie;
let _e622 = ((3.6f - (2.95f * _e617)) + (1.9f * max(_e612, 0f)));
let _e625 = given.uRes[0u];
let _e628 = given.uRes[1u];
let _e634 = (0.5f * _e616);
let _e635 = ucLie;
let _e639 = ucLie;
let _e642 = ucTop;
let _e645 = (*p_5);
param_286 = _e645;
param_287 = vec3<f32>((0.34f - (0.25f * clamp((1.3f - (_e625 / _e628)), 0f, 1f))), (_e634 - (0.05f * _e635)), 0f);
param_288 = ((0.42f - (0.86f * _e639)) + (0.8f * _e642));
param_289 = _e622;
param_290 = 0.5f;
let _e646 = ucLook_f((&param_286), (&param_287), (&param_288), (&param_289), (&param_290));
(*px_3) = _e646;
let _e647 = ucRo;
ro_1 = _e647;
let _e648 = ucRd;
rd_1 = _e648;
let _e650 = ucDeep;
let _e653 = vec3<f32>(0f, (_e634 - ((0.55f * _e616) * _e650)), 0f);
let _e655 = vec3<f32>(1f, (0.8f * _e616), 1f);
sc = _e655;
param_291 = vec3<f32>(-0.30427593f, 0.78242385f, 0.54334986f);
param_292 = 0f;
let _e656 = ucFrame_f((&param_291), (&param_292));
F = _e656;
let _e658 = F[0];
let _e660 = sc[0u];
let _e662 = (_e658 / vec3(_e660));
let _e664 = F[1];
let _e666 = sc[1u];
let _e668 = (_e664 / vec3(_e666));
let _e670 = F[2];
let _e672 = sc[2u];
let _e674 = (_e670 / vec3(_e672));
let _e684 = mat3x3<f32>(_e662, _e668, _e674);
let _e685 = ucMany;
ucM = normalize(((vec3<f32>(0.72f, 0.26f, -0.66f) + (vec3<f32>(-0.45f, 0.9f, 0.35f) * _e685)) * _e684));
let _e691 = ((_e647 - _e653) * _e684);
let _e692 = (_e648 * _e684);
let _e693 = ucL;
let _e694 = (_e693 * _e684);
let _e696 = rd_1[1u];
if (_e696 < -0.001f) {
let _e699 = ro_1[1u];
let _e701 = rd_1[1u];
phi_7251_ = (-(_e699) / _e701);
} else {
phi_7251_ = 100000f;
}
let _e704 = phi_7251_;
(*tg) = _e704;
let _e705 = dot(_e692, _e692);
let _e707 = (dot(_e691, _e692) / _e705);
let _e712 = ((_e707 * _e707) - ((dot(_e691, _e691) - 1f) / _e705));
(*amb_2) = 1f;
(*lit_2) = 1f;
(*spots) = vec3<f32>(0f, 0f, 0f);
let _e713 = (*tg);
(*at_3) = (_e647 + (_e648 * min(_e713, 60f))).xz;
let _e718 = (_e712 > 0f);
if _e718 {
phi_7252_ = (-(_e707) - sqrt(_e712));
} else {
phi_7252_ = 1000000f;
}
let _e723 = phi_7252_;
if _e718 {
phi_7253_ = (-(_e707) + sqrt(_e712));
} else {
phi_7253_ = 1000000f;
}
let _e728 = phi_7253_;
let _e729 = (*tg);
phi_7272_ = vec3<f32>(0f, 0f, 0f);
phi_7259_ = 1f;
if ((_e723 < _e729) && (_e723 > 0f)) {
let _e735 = normalize((_e691 + (_e692 * _e723)));
let _e738 = normalize((_e656 * (_e735 / _e655)));
n_4 = _e738;
param_293 = _e735;
let _e739 = ucGone_f((&param_293));
phi_7275_ = vec3<f32>(0f, 0f, 0f);
phi_7262_ = 1f;
if (_e739 < 0.07f) {
param_294 = _e735;
let _e741 = ucMap_f((&param_294));
m_5 = _e741;
param_295 = _e741;
let _e742 = ucKnob_f((&param_295), (&param_296), (&param_297));
k_2 = _e742;
let _e743 = length(_e742);
param_298 = 1f;
param_299 = 0.75f;
param_300 = _e743;
let _e744 = ucS_f((&param_298), (&param_299), (&param_300));
let _e745 = ucOld;
let _e746 = (_e744 * _e745);
let _e747 = ucFifth;
let _e748 = (_e747 + 2f);
let _e753 = i32((_e748 - (floor((_e748 / 5f)) * 5f)));
let _e755 = m_5[0u];
param_301 = 0.34f;
param_302 = 0.46f;
param_303 = abs(_e755);
let _e757 = ucS_f((&param_301), (&param_302), (&param_303));
let _e762 = mix(mix(vec3<f32>(0.67f, 0.5f, 0.56f), vec3<f32>(0.34f, 0.19f, 0.38f), vec3(_e757)), vec3<f32>(0.86f, 0.76f, 0.72f), vec3((0.8f * _e746)));
let _e763 = ucDye;
phi_7254_ = _e762;
if (_e763 > 0f) {
let _e767 = given.uKind[_e753];
let _e771 = ucDye;
phi_7254_ = mix(_e762, (_e767 * (0.4f + (0.5f * _e746))), vec3(_e771));
}
let _e775 = phi_7254_;
let _e776 = ucDark;
phi_7255_ = _e775;
if (_e776 > 0f) {
let _e781 = ucDark;
phi_7255_ = mix(_e775, (vec3<f32>(0.04f, 0.04f, 0.04f) + vec3((0.05f * _e746))), vec3(_e781));
}
let _e785 = phi_7255_;
let _e786 = ucTop;
phi_7256_ = _e785;
if (_e786 > 0f) {
let _e790 = given.uKind[_e753];
let _e793 = ucTop;
param_304 = _e753;
let _e794 = ucHear_f((&param_304));
param_305 = ((_e790 * 1.5f) + vec3<f32>(1.1f, 1.1f, 1.1f));
param_306 = (_e793 * _e794);
let _e796 = ucTo_f((&param_305), (&param_306));
let _e797 = ucTop;
let _e800 = given.uHits;
phi_7256_ = (_e785 * (_e796 * (1f + ((0.9f * _e797) * _e800))));
}
let _e806 = phi_7256_;
let _e807 = ucSp;
phi_7257_ = _e806;
if (_e807 > 0f) {
let _e809 = ucSp;
param_307 = 0.78f;
param_308 = 0.66f;
param_309 = _e743;
let _e811 = ucS_f((&param_307), (&param_308), (&param_309));
phi_7257_ = (_e806 * (1f - ((0.8f * _e809) * _e811)));
}
let _e816 = phi_7257_;
let _e819 = k_2[1u];
param_310 = 0.25f;
param_311 = 0.4f;
param_312 = _e743;
let _e821 = ucS_f((&param_310), (&param_311), (&param_312));
let _e824 = ucOld;
param_313 = 0.1f;
param_314 = 0f;
param_315 = abs((_e743 - 0.4f));
let _e827 = ucS_f((&param_313), (&param_314), (&param_315));
param_316 = 0.2f;
param_317 = 0f;
param_318 = abs((_e743 - 1.08f));
let _e831 = ucS_f((&param_316), (&param_317), (&param_318));
let _e838 = ucSky;
let _e840 = n_4[1u];
let _e844 = ucSun;
let _e845 = ucL;
let _e849 = k_2[1u];
let _e856 = ((_e816 * ((1f - (((0.4f * _e746) * _e819) * _e821)) * (1f - (_e824 * ((0.4f * _e827) + (0.3f * _e831)))))) * ((_e838 * (1.3f + (0.9f * _e840))) + ((_e844 * clamp(((dot(_e738, _e845) + 0.15f) - ((0.3f * _e746) * _e849)), 0f, 1f)) * 0.8f)));
let _e857 = ucNight;
let _e858 = ucSp;
phi_7258_ = _e856;
if ((_e857 * _e858) > 0f) {
let _e861 = ucNight;
let _e862 = ucSp;
param_319 = 0.78f;
param_320 = 0.66f;
param_321 = _e743;
let _e865 = ucS_f((&param_319), (&param_320), (&param_321));
phi_7258_ = (_e856 + ((vec3<f32>(1.3f, 0.85f, 0.5f) * (_e861 * _e862)) * _e865));
}
let _e869 = phi_7258_;
param_322 = (_e735.xy * 60f);
let _e872 = noise_f((&param_322));
let _e876 = ucSun;
param_323 = 0f;
param_324 = 0.006f;
param_325 = _e739;
let _e880 = ucS_f((&param_323), (&param_324), (&param_325));
param_326 = 0.062f;
param_327 = 0.067f;
param_328 = _e739;
let _e883 = ucS_f((&param_326), (&param_327), (&param_328));
phi_7275_ = (mix(_e869, ((vec3<f32>(0.9f, 0.78f, 0.66f) * (0.7f + (0.4f * _e872))) * (vec3<f32>(0.35f, 0.35f, 0.35f) + (_e876 * 0.3f))), vec3(_e880)) * (1f - _e883));
phi_7262_ = _e883;
}
let _e887 = phi_7275_;
let _e889 = phi_7262_;
phi_7272_ = _e887;
phi_7259_ = _e889;
}
let _e891 = phi_7272_;
let _e893 = phi_7259_;
let _e894 = (*tg);
phi_7284_ = _e891;
phi_7276_ = _e893;
if (((_e728 < _e894) && (_e728 > 0f)) && (_e893 > 0.01f)) {
let _e902 = normalize((_e691 + (_e692 * _e728)));
d_4 = _e902;
param_329 = _e902;
let _e903 = ucGone_f((&param_329));
param_330 = -0.004f;
param_331 = 0.004f;
param_332 = _e903;
let _e904 = ucS_f((&param_330), (&param_331), (&param_332));
let _e907 = normalize((_e656 * (_e902 / _e655)));
let _e910 = (*px_3);
param_333 = _e902;
param_334 = (((_e910 * _e728) / _e622) / sqrt(max(dot(_e907, _e648), 0.12f)));
param_335 = 0f;
let _e915 = ucGlow_f((&param_333), (&param_334), (&param_335), (&param_336));
let _e916 = param_336;
let _e917 = ucL;
let _e918 = dot(_e907, _e917);
let _e926 = given.uTexture;
let _e930 = given.uKind[2i];
param_337 = _e902;
let _e933 = ucMap_f((&param_337));
param_338 = 0.34f;
param_339 = 0.46f;
param_340 = abs(_e933.x);
let _e936 = ucS_f((&param_338), (&param_339), (&param_340));
let _e938 = mix(vec3<f32>(0.6f, 0.34f, 0.3f), (vec3<f32>(0.42f, 0.2f, 0.36f) + (_e930 * (0.25f * _e926))), vec3(_e936));
let _e939 = ucDye;
phi_7263_ = _e938;
if (_e939 > 0f) {
let _e941 = ucK;
let _e944 = given.uKind[_e941];
param_341 = _e902;
let _e945 = ucMap_f((&param_341));
param_342 = 0.34f;
param_343 = 0.46f;
param_344 = abs(_e945.x);
let _e948 = ucS_f((&param_342), (&param_343), (&param_344));
let _e951 = ucDye;
phi_7263_ = mix(_e938, (_e944 * mix(0.95f, 0.5f, _e948)), vec3(_e951));
}
let _e955 = phi_7263_;
let _e956 = ucDark;
let _e963 = ((_e955 * (1f - (0.88f * _e956))) * _e916);
let _e964 = ucSun;
let _e968 = ucSun;
let _e976 = ((((_e963 * _e964) * (0.05f + (1.1f * pow(clamp(((_e918 * 0.55f) + 0.45f), 0f, 1f), 3f)))) * 0.27f) + ((_e915 * _e968) * (0.12f + (0.35f * clamp((0.5f + (0.5f * _e918)), 0f, 1f)))));
let _e977 = ucNight;
phi_7267_ = _e976;
if (_e977 > 0f) {
let _e988 = given.uLevel;
let _e994 = ucNight;
phi_7267_ = mix(_e976, ((((_e963 * vec3<f32>(1.25f, 0.82f, 0.5f)) * (0.35f + (1.5f * exp((-2.2f * max(((_e647 + (_e648 * _e728)).y - 0.1f), 0f)))))) * (0.6f + (0.6f * _e988))) + (_e915 * vec3<f32>(0.05f, 0.065f, 0.1f))), vec3(_e994));
}
let _e998 = phi_7267_;
param_345 = -0.75f;
param_346 = 0f;
param_347 = _e903;
let _e999 = ucS_f((&param_345), (&param_346), (&param_347));
let _e1000 = ucNight;
let _e1003 = (_e999 * (1f - (0.8f * _e1000)));
param_348 = 0.45f;
param_349 = 0f;
param_350 = (_e647 + (_e648 * _e728)).y;
let _e1006 = ucS_f((&param_348), (&param_349), (&param_350));
param_351 = -0.02f;
param_352 = 0.08f;
param_353 = (_e647 + (_e648 * _e728)).y;
let _e1010 = ucS_f((&param_351), (&param_352), (&param_353));
let _e1016 = d_4[2u];
param_354 = ((_e902.xy * 70f) + vec2((_e1016 * 40f)));
let _e1020 = noise_f((&param_354));
let _e1024 = ucSun;
param_355 = -0.055f;
param_356 = -0.048f;
param_357 = _e903;
let _e1031 = ucS_f((&param_355), (&param_356), (&param_357));
phi_7284_ = (_e891 + ((mix((_e998 + ((_e963 * (((vec3<f32>(0.4f, 0.38f, 0.42f) * _e1003) * _e1003) + (vec3<f32>(0.175f, 0.126f, 0.098f) * _e1006))) * _e1010)), ((vec3<f32>(0.95f, 0.84f, 0.74f) * (0.55f + (0.35f * _e1020))) * (vec3<f32>(0.5f, 0.5f, 0.5f) + ((_e1024 * 0.4f) * clamp((0.4f + _e918), 0f, 1f)))), vec3(_e1031)) * _e893) * (1f - _e904)));
phi_7276_ = (_e893 * _e904);
}
let _e1040 = phi_7284_;
let _e1042 = phi_7276_;
let _e1043 = (*tg);
if ((_e1043 < 60f) && (_e1042 > 0.01f)) {
let _e1048 = (*at_3)[0u];
let _e1050 = (*at_3)[1u];
let _e1053 = ((vec3<f32>(_e1048, 0f, _e1050) - _e653) * _e684);
let _e1054 = dot(_e694, _e694);
let _e1056 = (dot(_e1053, _e694) / _e1054);
let _e1057 = (_e1056 * _e1056);
let _e1058 = dot(_e1053, _e1053);
let _e1061 = (_e1057 - ((_e1058 - 1f) / _e1054));
let _e1062 = length(_e1053);
let _e1064 = (_e1062 > 1f);
if ((_e1056 > 0f) && _e1064) {
phi_7277_ = 1f;
} else {
param_358 = -0.06f;
param_359 = 0f;
param_360 = (sqrt(max((_e1058 - (_e1057 * _e1054)), 0f)) - 1f);
let _e1072 = ucS_f((&param_358), (&param_359), (&param_360));
phi_7277_ = (step(1f, _e1062) * _e1072);
}
let _e1075 = phi_7277_;
(*lit_2) = _e1075;
let _e1076 = ucNight;
let _e1077 = (_e1076 > 0.5f);
let _e1078 = !(_e1077);
phi_5519_ = _e1077;
if _e1078 {
let _e1079 = (_e1061 > 0f);
phi_5518_ = _e1079;
if _e1079 {
phi_5518_ = ((-(_e1056) + sqrt(_e1061)) > 0f);
}
let _e1085 = phi_5518_;
phi_5519_ = _e1085;
}
let _e1087 = phi_5519_;
if _e1087 {
let _e1088 = -(_e1056);
let _e1090 = sqrt(max(_e1061, 0f));
phi_7278_ = (_e1053 + (_e694 * (_e1088 + _e1090)));
if _e1077 {
phi_7278_ = normalize((_e1053 + vec3<f32>(0f, 0.22f, 0f)));
}
let _e1097 = phi_7278_;
param_361 = _e1097;
let _e1098 = ucGone_f((&param_361));
param_362 = -0.05f;
param_363 = 0.05f;
param_364 = _e1098;
let _e1099 = ucS_f((&param_362), (&param_363), (&param_364));
if _e1064 {
param_365 = (_e1053 + (_e694 * (_e1088 - _e1090)));
let _e1103 = ucGone_f((&param_365));
param_366 = -0.05f;
param_367 = 0.05f;
param_368 = _e1103;
let _e1104 = ucS_f((&param_366), (&param_367), (&param_368));
phi_7279_ = _e1104;
} else {
phi_7279_ = 1f;
}
let _e1106 = phi_7279_;
if _e1078 {
let _e1107 = (*lit_2);
(*lit_2) = max(_e1107, (_e1099 * _e1106));
}
if (_e1099 < 1f) {
let _e1113 = given.uTone;
param_369 = normalize(_e1097);
param_370 = 0.004f;
param_371 = (mix(0.0065f, 0.0025f, _e1113) * length((_e1097 - _e1053)));
let _e1118 = ucGlow_f((&param_369), (&param_370), (&param_371), (&param_372));
if _e1077 {
param_373 = 0.98f;
param_374 = 1.06f;
param_375 = _e1062;
let _e1121 = ucS_f((&param_373), (&param_374), (&param_375));
phi_7282_ = ((_e1121 * exp((1.1f - (1.1f * _e1062)))) * 2.4f);
} else {
phi_7282_ = (_e1106 * 0.5f);
}
let _e1129 = phi_7282_;
(*spots) = ((_e1118 * (1f - _e1099)) * _e1129);
}
if _e1077 {
param_376 = 0.92f;
param_377 = 1.02f;
param_378 = _e1062;
let _e1131 = ucS_f((&param_376), (&param_377), (&param_378));
param_379 = -0.15f;
param_380 = 0.2f;
param_381 = _e1098;
let _e1133 = ucS_f((&param_379), (&param_380), (&param_381));
param_382 = 0.95f;
param_383 = 1.1f;
param_384 = _e1062;
let _e1134 = ucS_f((&param_382), (&param_383), (&param_384));
let _e1142 = (*spots);
(*spots) = (_e1142 + (((vec3<f32>(1.1f, 0.72f, 0.42f) * ((1f - _e1131) + (_e1133 * _e1134))) * exp((-2.6f * _e1062))) * 4.4f));
}
let _e1144 = ucNight;
if (_e1144 > 0f) {
let _e1146 = ucNight;
let _e1150 = (*spots);
(*spots) = (_e1150 * abs(((2f * _e1146) - 1f)));
}
}
param_385 = 0.7f;
param_386 = 1.5f;
param_387 = _e1062;
let _e1152 = ucS_f((&param_385), (&param_386), (&param_387));
let _e1154 = ucM;
param_388 = 0.2f;
param_389 = -0.1f;
param_390 = dot(_e1053, _e1154);
let _e1156 = ucS_f((&param_388), (&param_389), (&param_390));
let _e1159 = abs((_e1062 - 1f));
(*amb_2) = (mix(0.6f, 1f, _e1152) * (1f - ((0.5f * _e1156) * exp((_e1159 * -9f)))));
}
return vec4<f32>(_e1040.x, _e1040.y, _e1040.z, _e1042);
}
fn render_f(p_6: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_391: vec3<f32>;
var param_392: f32;
var param_393: vec3<f32>;
var param_394: f32;
var param_395: vec3<f32>;
var param_396: f32;
var param_397: vec3<f32>;
var param_398: f32;
var param_399: vec3<f32>;
var param_400: f32;
var param_401: vec3<f32>;
var param_402: f32;
var f_1: vec4<f32>;
var param_403: vec2<f32>;
var param_404: vec2<f32>;
var param_405: f32;
var param_406: f32;
var param_407: f32;
var param_408: vec3<f32>;
var param_409: f32;
var param_410: vec2<f32>;
var param_411: vec2<f32>;
var param_412: f32;
var param_413: f32;
var param_414: f32;
var param_415: vec3<f32>;
var param_416: f32;
var tw: vec2<f32>;
var m_6: vec4<f32>;
var param_417: vec2<f32>;
var param_418: f32;
var param_419: f32;
var param_420: f32;
var param_421: vec3<f32>;
var param_422: f32;
var param_423: vec2<f32>;
var param_424: f32;
var param_425: f32;
var param_426: f32;
var param_427: f32;
var param_428: f32;
var param_429: f32;
var param_430: vec2<f32>;
var param_431: vec2<f32>;
var param_432: f32;
var param_433: f32;
var param_434: f32;
var param_435: vec3<f32>;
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
var phi_7308_: vec3<f32>;
var phi_7355_: vec3<f32>;
var phi_7346_: f32;
var phi_7325_: f32;
var phi_7320_: f32;
var phi_7314_: f32;
var phi_7312_: vec2<f32>;
var phi_7309_: vec4<f32>;
var phi_7310_: f32;
var phi_7339_: f32;
var phi_7331_: vec2<f32>;
var phi_7334_: vec2<f32>;
var phi_7326_: f32;
var phi_7327_: f32;
var phi_7356_: vec3<f32>;
var phi_7359_: vec3<f32>;
var phi_7357_: f32;
var phi_7363_: f32;
var phi_7364_: vec3<f32>;
var phi_7376_: vec3<f32>;
let _e546 = given.uEnergy;
ucGain = (0.45f + (1.2f * _e546));
let _e550 = given.uCue;
let _e553 = ((4f * _e550) * (1f - _e550));
let _e555 = given.uLoop;
let _e560 = given.uTime;
let _e564 = ((0.07f * sin((6.2831855f * _e555))) + (0.13f * sin((_e560 * 0.031f))));
ucL = normalize(vec3<f32>(-0.88f, ((0.4f - (0.13f * _e553)) + (0.03f * sin((_e560 * 0.043f)))), (-0.12f + _e564)));
let _e578 = given.uLevel;
ucSun = (mix(vec3<f32>(1.95f, 1.5f, 1.02f), vec3<f32>(2f, 1.2f, 0.64f), vec3((_e550 * 0.8f))) * (0.95f + (0.15f * _e578)));
ucSky = vec3<f32>(0.22f, 0.26f, 0.38f);
let _e583 = given.uVar;
let _e584 = (_e583 > 0.5f);
if _e584 {
ucL = normalize(vec3<f32>((-0.5f + _e564), (0.62f - (0.09f * _e553)), 0.62f));
let _e590 = ucSun;
ucSun = (_e590 * 0.8f);
ucSky = vec3<f32>(0.19f, 0.17f, 0.19f);
}
let _e594 = given.uOwn[6i];
let _e596 = max(-(_e594), 0f);
if (_e596 > 0f) {
let _e598 = ucL;
if _e584 {
phi_7308_ = vec3<f32>(-0.12f, 1f, 0.16f);
} else {
phi_7308_ = vec3<f32>(-0.3f, 1f, (0.12f + _e564));
}
let _e602 = phi_7308_;
ucL = normalize(mix(_e598, _e602, vec3(_e596)));
param_391 = vec3<f32>(0.74f, 0.92f, 1.18f);
param_392 = _e596;
let _e606 = ucTo_f((&param_391), (&param_392));
let _e607 = ucSun;
ucSun = (_e607 * _e606);
param_393 = vec3<f32>(1.2f, 1.35f, 1.5f);
param_394 = _e596;
let _e609 = ucTo_f((&param_393), (&param_394));
let _e610 = ucSky;
ucSky = (_e610 * _e609);
}
let _e612 = ucNight;
if (_e612 > 0f) {
param_395 = vec3<f32>(0.035f, 0.06f, 0.14f);
let _e614 = ucNight;
param_396 = _e614;
let _e615 = ucTo_f((&param_395), (&param_396));
let _e616 = ucSun;
ucSun = (_e616 * _e615);
param_397 = vec3<f32>(0.1f, 0.14f, 0.22f);
let _e618 = ucNight;
param_398 = _e618;
let _e619 = ucTo_f((&param_397), (&param_398));
let _e620 = ucSky;
ucSky = (_e620 * _e619);
}
let _e624 = given.uOwn[7i];
let _e625 = (_e624 > 0f);
if _e625 {
param_399 = vec3<f32>(0.62f, 1f, 1.15f);
param_400 = _e624;
let _e626 = ucTo_f((&param_399), (&param_400));
let _e627 = ucSun;
ucSun = (_e627 * _e626);
param_401 = vec3<f32>(0.7f, 1.35f, 1.5f);
param_402 = _e624;
let _e629 = ucTo_f((&param_401), (&param_402));
let _e630 = ucSky;
ucSky = (_e630 * _e629);
}
let _e632 = ucL;
let _e633 = ucQ;
ucLd = normalize((_e632 * vec3<f32>(1f, (1f / _e633), 1f)));
if _e584 {
let _e638 = (*p_6);
param_403 = _e638;
let _e639 = ucIn_f((&param_403), (&param_404), (&param_405), (&param_406), (&param_407), (&param_408), (&param_409));
let _e640 = param_404;
let _e641 = param_405;
let _e642 = param_406;
let _e643 = param_407;
let _e644 = param_408;
let _e645 = param_409;
phi_7355_ = _e644;
phi_7346_ = _e643;
phi_7325_ = _e645;
phi_7320_ = _e641;
phi_7314_ = _e642;
phi_7312_ = _e640;
phi_7309_ = _e639;
} else {
let _e646 = (*p_6);
param_410 = _e646;
let _e647 = ucOn_f((&param_410), (&param_411), (&param_412), (&param_413), (&param_414));
let _e648 = param_411;
let _e649 = param_412;
let _e650 = param_413;
let _e651 = param_414;
phi_7355_ = vec3<f32>(0f, 0f, 0f);
phi_7346_ = _e651;
phi_7325_ = 0f;
phi_7320_ = _e649;
phi_7314_ = _e650;
phi_7312_ = _e648;
phi_7309_ = _e647;
}
let _e653 = phi_7355_;
let _e655 = phi_7346_;
let _e657 = phi_7325_;
let _e659 = phi_7320_;
let _e661 = phi_7314_;
let _e663 = phi_7312_;
let _e665 = phi_7309_;
f_1 = _e665;
let _e666 = _e665.xyz;
param_415 = vec3<f32>(0.9f, 1.05f, 1.2f);
param_416 = _e596;
let _e667 = ucTo_f((&param_415), (&param_416));
let _e668 = ucNight;
let _e674 = given.uOwn[4i];
if (_e674 > 0f) {
phi_7310_ = (1f + _e674);
} else {
phi_7310_ = (1f + (0.75f * _e674));
}
let _e680 = phi_7310_;
let _e683 = f_1[3u];
phi_7376_ = _e666;
if (_e683 > 0.01f) {
tw = (_e663 * select(0.125f, 0.19f, _e584));
let _e688 = tw[0u];
let _e691 = tw[1u];
param_417 = vec2<f32>((0.5f + _e688), (0.5f - _e691));
let _e694 = piece_f((&param_417));
m_6 = _e694;
let _e698 = m_6[0u];
let _e700 = m_6[1u];
let _e702 = m_6[2u];
let _e710 = m_6[3u];
let _e712 = ucGain;
let _e715 = tw[0u];
param_418 = 0.5f;
param_419 = 0.35f;
param_420 = abs(_e715);
let _e717 = ucS_f((&param_418), (&param_419), (&param_420));
param_421 = (vec3<f32>(0.6f, 0.6f, 0.6f) + ((_e694.xyz * 0.7f) / vec3(max(max(_e698, max(_e700, _e702)), 0.1f))));
param_422 = (clamp(((_e710 * 0.45f) * _e712), 0f, 1f) * _e717);
let _e719 = ucTo_f((&param_421), (&param_422));
phi_7339_ = _e661;
if _e625 {
param_423 = (_e663 * select(1f, 1.6f, _e584));
let _e722 = ucNet_f((&param_423));
phi_7339_ = (_e661 * mix(1f, _e722, (_e624 * 0.9f)));
}
let _e727 = phi_7339_;
if _e584 {
phi_7331_ = ((_e663 * 2.2f) + vec2<f32>(5f, 5f));
} else {
phi_7331_ = _e663;
}
let _e731 = phi_7331_;
if _e584 {
let _e732 = (*p_6);
let _e735 = given.uRes[1u];
phi_7334_ = ((_e732 * min(300f, (0.4f * _e735))) + vec2<f32>(200f, 200f));
} else {
phi_7334_ = (_e663 * min(90f, (0.42f / _e659)));
}
let _e744 = phi_7334_;
if _e584 {
param_424 = 5.5f;
param_425 = 3f;
param_426 = _e657;
let _e745 = ucS_f((&param_424), (&param_425), (&param_426));
phi_7326_ = _e745;
} else {
phi_7326_ = 1f;
}
let _e747 = phi_7326_;
let _e749 = ucLie;
if (!(_e584) && (_e749 > 0f)) {
param_427 = 26f;
param_428 = 8f;
let _e752 = ucTg;
param_429 = _e752;
let _e753 = ucS_f((&param_427), (&param_428), (&param_429));
phi_7327_ = _e753;
} else {
phi_7327_ = 1f;
}
let _e755 = phi_7327_;
param_430 = _e731;
param_431 = _e744;
param_432 = (_e747 * _e755);
param_433 = _e727;
param_434 = _e655;
param_435 = _e719;
let _e757 = ucSand_f((&param_430), (&param_431), (&param_432), (&param_433), (&param_434), (&param_435));
phi_7359_ = _e757;
if _e584 {
param_436 = 3f;
param_437 = 5f;
param_438 = _e657;
let _e758 = ucS_f((&param_436), (&param_437), (&param_438));
param_439 = 0.3f;
param_440 = 0.5f;
let _e762 = (*p_6)[1u];
param_441 = _e762;
let _e763 = ucS_f((&param_439), (&param_440), (&param_441));
let _e768 = max((_e657 - 3.6f), 0f);
let _e776 = ucNight;
if (_e776 > 0f) {
let _e778 = ucSun;
let _e780 = ucL[1u];
let _e782 = ucNight;
phi_7356_ = mix((_e778 * _e780), vec3<f32>(1f, 1f, 1f), vec3(_e782));
} else {
let _e785 = ucSun;
let _e787 = ucL[1u];
phi_7356_ = (_e785 * _e787);
}
let _e790 = phi_7356_;
phi_7359_ = (mix((_e757 * mix(1f, 0.7f, _e758)), (mix(vec3<f32>(0.36f, 0.26f, 0.25f), vec3<f32>(0.3f, 0.3f, 0.36f), vec3(_e763)) * ((_e667 * (1f - (0.86f * _e668))) * _e680)), vec3((1f - exp((_e768 * -0.22f))))) + ((vec3<f32>(0.8f, 0.7f, 0.56f) * _e653) * _e790));
}
let _e794 = phi_7359_;
let _e795 = ucLie;
phi_7364_ = _e794;
if (_e795 > 0f) {
let _e797 = ucSun;
let _e799 = ucSky;
let _e802 = ucSky;
let _e804 = ucSun;
param_442 = -0.02f;
param_443 = 0.7f;
let _e808 = ucRd[1u];
param_444 = _e808;
let _e809 = ucS_f((&param_442), (&param_443), (&param_444));
if (_e674 < 0f) {
phi_7357_ = (1f + (0.4f * _e674));
} else {
phi_7357_ = 1f;
}
let _e816 = phi_7357_;
if _e584 {
phi_7363_ = (_e657 * 2f);
} else {
let _e819 = ucTg;
phi_7363_ = _e819;
}
let _e821 = phi_7363_;
param_445 = 9f;
param_446 = 34f;
param_447 = _e821;
let _e822 = ucS_f((&param_445), (&param_446), (&param_447));
phi_7364_ = mix(_e794, (mix(((_e797 * vec3<f32>(0.3f, 0.27f, 0.25f)) + (_e799 * 0.7f)), ((_e802 * 1.5f) + (_e804 * 0.12f)), vec3(_e809)) * _e816), vec3(_e822));
}
let _e826 = phi_7364_;
let _e827 = f_1[3u];
phi_7376_ = (_e666 + (_e826 * _e827));
}
let _e831 = phi_7376_;
return pow((vec3<f32>(1f, 1f, 1f) - exp((max(_e831, vec3<f32>(0f, 0f, 0f)) * -1.2f))), vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn rot_f(a_2: ptr<function, f32>) -> mat2x2<f32> {
let _e485 = (*a_2);
let _e486 = cos(_e485);
let _e487 = (*a_2);
let _e488 = sin(_e487);
return mat2x2<f32>(vec2<f32>(_e486, -(_e488)), vec2<f32>(_e488, _e486));
}
fn worldStand_f(p_7: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_448: f32;
var phi_7377_: f32;
let _e488 = given.uStand[0u];
param_448 = _e488;
let _e489 = rot_f((&param_448));
let _e490 = (*p_7);
(*p_7) = (_e489 * _e490);
let _e494 = given.uBend[0u];
if (_e494 > 1.5f) {
let _e496 = (6.2831855f / _e494);
let _e497 = (*p_7);
let _e498 = length(_e497);
if (_e498 > 0.00001f) {
let _e501 = (*p_7)[1u];
let _e503 = (*p_7)[0u];
phi_7377_ = atan2(_e501, _e503);
} else {
phi_7377_ = 0f;
}
let _e506 = phi_7377_;
let _e513 = abs(((_e506 - (floor((_e506 / _e496)) * _e496)) - (3.1415927f / _e494)));
(*p_7) = (vec2<f32>(cos(_e513), sin(_e513)) * _e498);
}
let _e520 = given.uBend[1u];
let _e522 = (*p_7);
let _e523 = (*p_7);
let _e528 = (*p_7);
(*p_7) = (_e528 * max(0.2f, (1f + ((0.55f * _e520) * dot(_e522, _e523)))));
let _e532 = given.uBend[2u];
let _e535 = (*p_7)[1u];
let _e538 = given.uTime;
let _e542 = (*p_7)[1u];
let _e550 = (*p_7)[0u];
let _e555 = (*p_7)[0u];
let _e564 = (*p_7);
(*p_7) = (_e564 + (vec2<f32>((sin(((_e535 * 9f) + (_e538 * 0.53f))) + (0.6f * sin(((_e542 * 21f) - (_e538 * 0.71f))))), (sin(((_e550 * 8f) - (_e538 * 0.47f))) + (0.6f * sin(((_e555 * 19f) + (_e538 * 0.67f)))))) * (0.02f * _e532)));
let _e566 = (*p_7);
let _e569 = given.uStand[3u];
let _e573 = given.uStand;
return ((_e566 / vec2(_e569)) + _e573.yz);
}
fn main_1() {
var param_449: vec2<f32>;
var param_450: vec2<f32>;
var param_451: vec3<f32>;
var param_452: vec2<f32>;
var param_453: vec3<f32>;
var param_454: f32;
var param_455: vec3<f32>;
var param_456: vec2<f32>;
var phi_308_: bool;
var phi_315_: bool;
var phi_322_: bool;
var phi_6787_: vec4<f32>;
var phi_6788_: vec2<f32>;
var phi_6789_: vec3<f32>;
UC_ROW = 0.235f;
UC_Q = 0.67f;
UC_5_ = 1.2566371f;
let _e492 = UC_Q;
let _e495 = given.uOwn[2i];
let _e496 = (_e495 > 0f);
ucQ = (_e492 * exp2((_e495 * select(1.5f, 0.75f, _e496))));
let _e503 = given.uOwn[3i];
ucSp = max(_e503, 0f);
ucOld = (1f - max(-(_e503), 0f));
let _e510 = given.uOwn[6i];
ucNight = max(_e510, 0f);
let _e514 = given.uOwn[5i];
ucDye = max(_e514, 0f);
ucDark = max(-(_e514), 0f);
let _e520 = given.uOwn[1i];
ucMany = max(_e520, 0f);
ucOne = max(-(_e520), 0f);
let _e526 = given.uOwn[7i];
ucDeep = max(-(_e526), 0f);
let _e531 = given.uOwn[0i];
ucLie = max(_e531, 0f);
ucTop = max(-(_e531), 0f);
let _e535 = (_e531 != 0f);
phi_308_ = _e535;
if !(_e535) {
phi_308_ = (_e520 > 0f);
}
let _e539 = phi_308_;
phi_315_ = _e539;
if !(_e539) {
phi_315_ = _e496;
}
let _e542 = phi_315_;
phi_322_ = _e542;
if !(_e542) {
phi_322_ = (_e503 > 0f);
}
let _e546 = phi_322_;
ucMore = _e546;
UC_LAMP = vec3<f32>(1f, 0.72f, 0.44f);
ucWarm = vec3<f32>(0f, 0f, 0f);
ucWide = 1f;
if (_e520 < 0f) {
let _e548 = ucQ;
let _e550 = UC_Q;
let _e553 = ucQ;
let _e555 = UC_Q;
let _e558 = ucOne;
let _e561 = ucDeep;
let _e562 = ucOne;
let _e565 = ucQ;
phi_6787_ = (mix(vec4<f32>(-1f, ((0.6f * _e548) / _e550), 0.45f, 1.32f), vec4<f32>(0.1f, ((0.8f * _e553) / _e555), -0.35f, 1.85f), vec4(_e558)) - vec4<f32>(0f, (((_e561 * mix(1.32f, 1.85f, _e562)) * _e565) * 0.62f), 0f, 0f));
} else {
let _e570 = ucQ;
let _e572 = UC_Q;
let _e574 = ucMany;
let _e578 = ucOne;
let _e580 = ucDeep;
let _e581 = ucMany;
let _e583 = ucOne;
let _e588 = ucQ;
let _e592 = ucMany;
let _e594 = ucOne;
phi_6787_ = vec4<f32>(-1f, (mix((((0.6f * _e570) / _e572) * (mix(1.32f, 0.52f, _e574) * 0.75757575f)), -0.1f, _e578) - (((_e580 * (mix(1.32f, 0.52f, _e581) * (1f - (0.97f * _e583)))) * _e588) * 0.62f)), 0.45f, (mix(1.32f, 0.52f, _e592) * (1f - (0.97f * _e594))));
}
let _e600 = phi_6787_;
let _e601 = ucQ;
let _e603 = UC_Q;
let _e605 = ucMany;
let _e609 = ucOne;
let _e611 = ucDeep;
let _e612 = ucMany;
let _e614 = ucOne;
let _e619 = ucQ;
let _e623 = ucMany;
let _e625 = ucOne;
let _e630 = ucQ;
let _e632 = UC_Q;
let _e634 = ucMany;
let _e638 = ucOne;
let _e640 = ucDeep;
let _e641 = ucMany;
let _e643 = ucOne;
let _e648 = ucQ;
let _e652 = ucMany;
let _e654 = ucOne;
let _e659 = ucQ;
let _e661 = UC_Q;
let _e663 = ucMany;
let _e667 = ucOne;
let _e669 = ucDeep;
let _e670 = ucMany;
let _e672 = ucOne;
let _e677 = ucQ;
let _e681 = ucMany;
let _e683 = ucOne;
let _e688 = ucQ;
let _e690 = UC_Q;
let _e692 = ucMany;
let _e696 = ucOne;
let _e698 = ucDeep;
let _e699 = ucMany;
let _e701 = ucOne;
let _e706 = ucQ;
let _e710 = ucMany;
let _e712 = ucOne;
ucSs = array<vec4<f32>, 5>(_e600, vec4<f32>(1.75f, (mix((((0.38f * _e601) / _e603) * (mix(0.86f, 0.58f, _e605) * 1.1627907f)), -0.1f, _e609) - (((_e611 * (mix(0.86f, 0.58f, _e612) * (1f - (0.97f * _e614)))) * _e619) * 0.62f)), 1.45f, (mix(0.86f, 0.58f, _e623) * (1f - (0.97f * _e625)))), vec4<f32>(3.05f, (mix((((0.5f * _e630) / _e632) * (mix(1.12f, 0.64f, _e634) * 0.89285713f)), -0.1f, _e638) - (((_e640 * (mix(1.12f, 0.64f, _e641) * (1f - (0.97f * _e643)))) * _e648) * 0.62f)), -1.75f, (mix(1.12f, 0.64f, _e652) * (1f - (0.97f * _e654)))), vec4<f32>(0.95f, (mix((((0.26f * _e659) / _e661) * (mix(0.56f, 0.52f, _e663) * 1.7857143f)), -0.1f, _e667) - (((_e669 * (mix(0.56f, 0.52f, _e670) * (1f - (0.97f * _e672)))) * _e677) * 0.62f)), -0.95f, (mix(0.56f, 0.52f, _e681) * (1f - (0.97f * _e683)))), vec4<f32>(-2.1f, (mix((((0.27f * _e688) / _e690) * (mix(0.7f, 0.58f, _e692) * 1.4285715f)), -0.1f, _e696) - (((_e698 * (mix(0.7f, 0.58f, _e699) * (1f - (0.97f * _e701)))) * _e706) * 0.62f)), -1.8f, (mix(0.7f, 0.58f, _e710) * (1f - (0.97f * _e712)))));
UC_AX = array<vec3<f32>, 5>(vec3<f32>(0.12f, 0.95f, -0.3f), vec3<f32>(0.22f, 0.95f, -0.2f), vec3<f32>(-0.35f, 0.9f, 0.1f), vec3<f32>(-0.5f, 0.75f, -0.4f), vec3<f32>(0.3f, 0.9f, -0.3f));
UC_B = array<vec3<f32>, 5>(vec3<f32>(0.32f, 0.19f, 0.38f), vec3<f32>(0.3f, 0.38f, 0.21f), vec3<f32>(0.4f, 0.48f, 0.34f), vec3<f32>(0.6f, 0.34f, 0.36f), vec3<f32>(0.42f, 0.24f, 0.3f));
UC_C = array<vec3<f32>, 5>(vec3<f32>(0.87f, 0.76f, 0.76f), vec3<f32>(0.84f, 0.83f, 0.64f), vec3<f32>(0.88f, 0.83f, 0.69f), vec3<f32>(0.92f, 0.83f, 0.71f), vec3<f32>(0.88f, 0.75f, 0.68f));
let _e719 = gl_FragCoord_1[0u];
let _e722 = given.uRes[1u];
let _e724 = gl_FragCoord_1[1u];
let _e726 = gl_FragCoord_1;
let _e731 = vec4<f32>(_e719, (_e722 - _e724), _e726.z, _e726.w).xy;
let _e733 = given.uRes;
let _e737 = ((_e731 - (_e733 * 0.5f)) / vec2(_e722));
let _e739 = given.uSize;
let _e742 = (_e737 / vec2((0.5f + _e739)));
let _e744 = given.uWorld;
let _e745 = (_e744 > 0.5f);
phi_6788_ = _e742;
if _e745 {
param_449 = _e742;
let _e746 = worldStand_f((&param_449));
phi_6788_ = _e746;
}
let _e748 = phi_6788_;
param_450 = _e748;
let _e749 = render_f((&param_450));
let _e750 = max(_e749, vec3<f32>(0f, 0f, 0f));
phi_6789_ = _e750;
if _e745 {
param_451 = _e750;
param_452 = _e737;
let _e751 = worldColour_f((&param_451), (&param_452));
phi_6789_ = _e751;
}
let _e753 = phi_6789_;
param_453 = _e753;
let _e755 = given.uHue;
param_454 = _e755;
let _e756 = hueShift_f((&param_453), (&param_454));
param_455 = _e756;
let _e757 = grade_f((&param_455));
let _e759 = given.uTime;
param_456 = (_e731 + vec2((fract(_e759) * 91.7f)));
let _e764 = hash21_f((&param_456));
let _e769 = clamp((_e757 + vec3(((_e764 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e769.x, _e769.y, _e769.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
