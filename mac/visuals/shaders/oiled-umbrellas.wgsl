const table_0: array<vec4<f32>, 9> = array<vec4<f32>, 9>(vec4<f32>(-1.6f, 2.5f, 1.12f, 0f), vec4<f32>(-0.2f, 3f, 0.5f, 1.1f), vec4<f32>(1.5f, 3.1f, 0.56f, 0.2f), vec4<f32>(0.2f, 4.2f, 0.74f, -0.5f), vec4<f32>(2.9f, 4.6f, 0.82f, 0.4f), vec4<f32>(-1.5f, 5.1f, 0.6f, 0.1f), vec4<f32>(1.25f, 5.6f, 0.6f, 0.3f), vec4<f32>(-2f, 7.4f, 0.68f, 0.35f), vec4<f32>(0.4f, 7.9f, 0.78f, 0.3f));
const table_1: array<vec4<f32>, 9> = array<vec4<f32>, 9>(vec4<f32>(0.11f, 0.41f, -0.91f, 0.75f), vec4<f32>(-0.27f, 0.72f, -0.64f, 2f), vec4<f32>(-0.35f, 0.44f, -0.83f, 1.9f), vec4<f32>(0.43f, 0.56f, 0.71f, 0f), vec4<f32>(-0.3f, 0.48f, -0.82f, 1f), vec4<f32>(0.63f, 0.48f, -0.61f, 3f), vec4<f32>(-0.09f, 0.44f, -0.89f, 0.3f), vec4<f32>(-0.5f, 0.48f, -0.72f, 2f), vec4<f32>(-0.18f, 0.43f, -0.88f, 1f));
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
var<private> ouG: f32;
var<private> ouTex: f32;
var<private> ouAx: array<vec3<f32>, 9>;
var<private> ouC: array<vec4<f32>, 9>;
var<private> ouH: f32;
var<private> ouL: vec3<f32>;
var<private> ouPad: f32;
var<private> ouI: i32;
var<private> ouR: f32;
var<private> ouFr: f32;
var<private> ouF: f32;
var<private> ouE: vec3<f32>;
var<private> ouBar: f32;
var<private> ouSun: vec3<f32>;
var<private> ouSky: vec3<f32>;
var<private> ouNt: f32;
var<private> ouKey: f32;
var<private> ouPx: f32;
var<private> ouCov: f32;
var<private> ouX: vec3<f32>;
var<private> ouSn: f32;
var<private> ouDry: f32;
var<private> ouGd: f32;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e475 = (*p);
(*p) = fract((_e475 * vec2<f32>(105.354f, 406.228f)));
let _e478 = (*p);
let _e479 = (*p);
let _e482 = (*p);
(*p) = (_e482 + vec2(dot(_e478, (_e479 + vec2<f32>(47.04f, 47.04f)))));
let _e486 = (*p)[0u];
let _e488 = (*p)[1u];
return fract((_e486 * _e488));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e475 = (*c);
let _e483 = (*c)[2u];
let _e487 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e475.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e487)) * _e483);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e477 = (*c_1);
let _e482 = (*c_1);
let _e488 = (*c_1)[2u];
let _e490 = (*c_1)[1u];
let _e493 = mix(vec4<f32>(_e477.z, _e477.y, -1f, 0.6666667f), vec4<f32>(_e482.y, _e482.z, 0f, -0.33333334f), vec4(step(_e488, _e490)));
q = _e493;
let _e496 = (*c_1)[0u];
let _e501 = (*c_1)[0u];
let _e506 = q[0u];
let _e507 = (*c_1)[0u];
r = mix(vec4<f32>(_e493.x, _e493.y, _e493.w, _e496), vec4<f32>(_e501, _e493.y, _e493.z, _e493.x), vec4(step(_e506, _e507)));
let _e512 = r[0u];
let _e514 = r[3u];
let _e516 = r[1u];
let _e518 = (_e512 - min(_e514, _e516));
let _e520 = r[2u];
let _e521 = r[3u];
let _e522 = r[1u];
let _e529 = r[0u];
let _e532 = r[0u];
return vec3<f32>(abs((_e520 + ((_e521 - _e522) / ((6f * _e518) + 0.000001f)))), (_e518 / (_e529 + 0.000001f)), _e532);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_6429_: bool;
let _e479 = given.uCalm;
let _e480 = (_e479 <= 0f);
phi_6429_ = _e480;
if _e480 {
let _e482 = given.uPull;
phi_6429_ = (_e482 <= 0f);
}
let _e485 = phi_6429_;
if _e485 {
let _e486 = (*c_2);
return _e486;
}
let _e487 = (*c_2);
param = _e487;
let _e488 = gradeToHsv_f((&param));
h = _e488;
let _e490 = given.uArcMid;
let _e492 = given.uArcWide;
let _e494 = h[0u];
let _e502 = h[1u];
let _e505 = h[2u];
param_1 = vec3<f32>(fract((_e490 + (_e492 * sin((6.2831855f * (_e494 - 0.32f)))))), (_e502 * 0.9f), _e505);
let _e507 = gradeToRgb_f((&param_1));
let _e508 = (*c_2);
let _e510 = given.uPull;
(*c_2) = mix(_e508, _e507, vec3(_e510));
let _e513 = (*c_2);
let _e515 = (*c_2);
(*c_2) = mix(_e515, vec3(dot(_e513, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e479));
let _e519 = min(_e479, 0.5f);
let _e520 = (*c_2);
return ((_e520 * (1f - (0.2f * _e519))) + vec3((0.024f * _e519)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e476 = (*turn);
let _e477 = (_e476 * 6.2831855f);
let _e478 = cos(_e477);
let _e479 = (*c_3);
let _e481 = (*c_3);
let _e486 = (*c_3);
return (((_e479 * _e478) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e481) * sin(_e477))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e486)) * (1f - _e478)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e475 = (*c_4);
return dot(_e475, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_6895_: f32;
var phi_6896_: vec3<f32>;
var phi_6897_: f32;
let _e479 = (*c_5);
let _e483 = given.uTouch[0u];
(*c_5) = (min(_e479, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e483)));
let _e487 = (*c_5);
let _e490 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e487, vec3((1f + (select(1.1f, 0.7f, (_e490 < 0f)) * _e490)))), vec3<f32>(0f, 0f, 0f));
let _e498 = (*c_5);
param_2 = _e498;
let _e499 = worldLight_f((&param_2));
let _e502 = given.uTouch[3u];
phi_6895_ = _e499;
if (_e502 > 0f) {
let _e504 = (*c_5);
(*c_5) = max((_e504 + vec3((_e502 * (1f - (2f * min(_e499, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e512 = (*c_5);
param_3 = _e512;
let _e513 = worldLight_f((&param_3));
phi_6895_ = _e513;
}
let _e515 = phi_6895_;
let _e517 = given.uToned;
if (_e517 > 0f) {
let _e519 = clamp(_e515, 0f, 1f);
if (_e519 < 0.5f) {
let _e523 = given.uTones[0i];
let _e526 = given.uTones[1i];
phi_6896_ = mix(_e523, _e526, vec3(smoothstep(0f, 0.5f, _e519)));
} else {
let _e532 = given.uTones[1i];
let _e535 = given.uTones[2i];
phi_6896_ = mix(_e532, _e535, vec3(smoothstep(0.5f, 1f, _e519)));
}
let _e540 = phi_6896_;
let _e541 = (*c_5);
(*c_5) = mix(_e541, _e540, vec3(_e517));
}
let _e544 = (*c_5);
param_4 = _e544;
let _e545 = worldLight_f((&param_4));
let _e547 = (*c_5);
let _e550 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e545), _e547, vec3((1f + (select(1.2f, 1f, (_e550 < 0f)) * _e550)))), vec3<f32>(0f, 0f, 0f));
let _e560 = given.uMist[3u];
if (_e560 > 0f) {
let _e563 = (*p_1)[1u];
let _e565 = clamp((0.5f + _e563), 0f, 1f);
let _e567 = given.uMistFrom;
if (_e567 < 0f) {
phi_6897_ = mix(1f, (1f - _e565), -(_e567));
} else {
phi_6897_ = mix(1f, _e565, _e567);
}
let _e574 = phi_6897_;
let _e575 = (*c_5);
let _e577 = given.uMist;
(*c_5) = mix(_e575, _e577.xyz, vec3(clamp((_e560 * mix(1f, (1.4f * _e574), abs(_e567))), 0f, 1f)));
}
let _e586 = (*c_5);
let _e588 = given.uEdge;
let _e589 = (*p_1);
return (_e586 * (1f - (_e588 * smoothstep(0.3f, 1.05f, length((_e589 * vec2<f32>(0.8f, 1.1f)))))));
}
fn ouStep_f(a: ptr<function, f32>, b: ptr<function, f32>, x: ptr<function, f32>) -> f32 {
let _e477 = (*x);
let _e478 = (*a);
let _e480 = (*b);
let _e481 = (*a);
(*x) = clamp(((_e477 - _e478) / (_e480 - _e481)), 0f, 1f);
let _e485 = (*x);
let _e486 = (*x);
let _e488 = (*x);
return ((_e485 * _e486) * (3f - (2f * _e488)));
}
fn ouBell_f(x_1: ptr<function, f32>) -> f32 {
let _e475 = (*x_1);
let _e477 = (*x_1);
return exp((-(_e475) * _e477));
}
fn ouSq_f(x_2: ptr<function, f32>) -> f32 {
let _e475 = (*x_2);
let _e476 = (*x_2);
return (_e475 * _e476);
}
fn ouIn_f(d: ptr<function, f32>, w: ptr<function, f32>, px: ptr<function, f32>) -> f32 {
var param_5: f32;
var param_6: f32;
var param_7: f32;
let _e480 = (*w);
let _e481 = (*px);
let _e484 = (*w);
let _e485 = (*px);
param_5 = (_e480 - (_e481 * 0.5f));
param_6 = (_e484 + _e485);
let _e487 = (*d);
param_7 = _e487;
let _e488 = ouStep_f((&param_5), (&param_6), (&param_7));
return (1f - _e488);
}
fn ouMake_f(c_6: ptr<function, vec3<f32>>, id: ptr<function, f32>, s: ptr<function, f32>, w_1: ptr<function, f32>) -> vec3<f32> {
var param_8: f32;
var param_9: f32;
var param_10: f32;
let _e483 = given.uOwn[6i];
if (_e483 < 0f) {
let _e485 = (*c_6);
let _e487 = (*id);
(*c_6) = mix(_e485, vec3<f32>(0.96f, 0.93f, 0.85f), vec3((-(_e483) * step(0.5f, (_e487 - (floor((_e487 / 2f)) * 2f))))));
}
if (_e483 > 0f) {
let _e497 = (*s);
let _e500 = (*w_1);
param_8 = abs((_e497 - 0.56f));
param_9 = 0.19f;
param_10 = (_e500 + 0.004f);
let _e502 = ouIn_f((&param_8), (&param_9), (&param_10));
let _e503 = (*c_6);
let _e504 = (*c_6);
let _e505 = (*c_6);
let _e507 = (*c_6);
(*c_6) = mix(_e503, (((_e504 * _e505) * _e507) * vec3<f32>(0.3f, 0.18f, 0.16f)), vec3(((0.9f * _e483) * _e502)));
}
let _e514 = (*c_6);
return _e514;
}
fn ouTint_f(k: ptr<function, f32>, m: ptr<function, vec4<f32>>) -> vec3<f32> {
var w_2: vec3<f32>;
let _e477 = (*k);
let _e478 = (*k);
let _e480 = (*k);
w_2 = clamp(vec3<f32>(_e477, (_e478 - 1f), (_e480 - 2f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
let _e484 = (*m);
let _e487 = (*m)[0u];
let _e489 = (*m)[1u];
let _e491 = (*m)[2u];
let _e496 = (_e484.xyz / vec3(max(max(_e487, max(_e489, _e491)), 0.03f)));
let _e498 = w_2[0u];
let _e502 = w_2[1u];
let _e506 = w_2[2u];
let _e508 = mix(mix(mix(vec3<f32>(0.95f, 0.87f, 0.66f), vec3<f32>(0.96f, 0.64f, 0.2f), vec3(_e498)), vec3<f32>(0.94f, 0.4f, 0.33f), vec3(_e502)), vec3<f32>(0.64f, 0.79f, 0.56f), vec3(_e506));
let _e514 = given.uOwn[4i];
let _e521 = mix(mix(_e508, (((_e508 * _e508) * _e508) * vec3<f32>(0.95f, 0.7f, 0.8f)), vec3(clamp(_e514, 0f, 1f))), vec3<f32>(0.93f, 0.89f, 0.8f), vec3(clamp(-(_e514), 0f, 1f)));
let _e529 = (*m)[3u];
let _e531 = ouG;
return mix(_e521, ((((_e496 * _e496) * 0.65f) + vec3<f32>(0.22f, 0.22f, 0.22f)) * (vec3<f32>(0.4f, 0.4f, 0.4f) + (_e521 * 0.7f))), vec3((0.8f * clamp(((_e529 * 1.3f) * _e531), 0f, 1f))));
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_301_: bool;
var phi_308_: bool;
var phi_315_: bool;
let _e476 = (*uv)[0u];
let _e477 = (_e476 < 0f);
phi_301_ = _e477;
if !(_e477) {
let _e479 = (*uv)[0u];
phi_301_ = (_e479 > 1f);
}
let _e482 = phi_301_;
phi_308_ = _e482;
if !(_e482) {
let _e485 = (*uv)[1u];
phi_308_ = (_e485 < 0f);
}
let _e488 = phi_308_;
phi_315_ = _e488;
if !(_e488) {
let _e491 = (*uv)[1u];
phi_315_ = (_e491 > 1f);
}
let _e494 = phi_315_;
if _e494 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e495 = (*uv);
let _e496 = textureSample(uMapT, uMapS, _e495);
return _e496;
}
fn ouDye_f(i: ptr<function, i32>) -> vec3<f32> {
var u: vec2<f32>;
var param_11: vec2<f32>;
var param_12: f32;
var param_13: vec4<f32>;
let _e481 = (*i);
let _e483 = table_0[_e481];
u = _e483.xy;
let _e485 = (*i);
let _e487 = u[0u];
let _e490 = u[1u];
let _e495 = u[1u];
param_11 = vec2<f32>((0.5f + ((0.46f * _e487) / (1.2f + (0.46f * _e490)))), (1.06f - (0.092f * _e495)));
let _e499 = piece_f((&param_11));
let _e502 = table_1[_e485][3u];
param_12 = _e502;
param_13 = _e499;
let _e503 = ouTint_f((&param_12), (&param_13));
return _e503;
}
fn ouSheet_f(n: ptr<function, vec3<f32>>) -> vec2<f32> {
var param_14: f32;
var param_15: f32;
var param_16: f32;
let _e479 = (*n)[0u];
let _e483 = (*n)[1u];
let _e486 = (*n)[2u];
let _e489 = ouTex;
let _e493 = (*n)[0u];
let _e494 = (*n)[1u];
param_14 = 0.48f;
param_15 = 0.66f;
param_16 = (_e493 + (0.16f * (_e494 - 0.5f)));
let _e498 = ouStep_f((&param_14), (&param_15), (&param_16));
let _e499 = ouTex;
return vec2<f32>(mix(1f, ((0.86f + (0.18f * _e479)) + ((0.1f * _e483) * _e486)), (0.7f + (0.6f * _e489))), mix(0.5f, _e498, (0.35f + (0.65f * _e499))));
}
fn ouPaper_f(rd: ptr<function, vec3<f32>>, nz: ptr<function, vec3<f32>>, sh: ptr<function, vec3<f32>>) -> vec3<f32> {
var N: vec3<f32>;
var sheet: vec2<f32>;
var param_17: vec3<f32>;
var param_18: i32;
var param_19: vec3<f32>;
var param_20: f32;
var param_21: f32;
var param_22: f32;
var param_23: f32;
var param_24: f32;
var param_25: f32;
var param_26: f32;
var param_27: f32;
var param_28: f32;
var param_29: f32;
var param_30: f32;
var param_31: f32;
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
var phi_6644_: f32;
var phi_6645_: f32;
var phi_6647_: vec3<f32>;
var phi_6649_: f32;
let _e511 = ouI;
ouI = min(_e511, 8i);
let _e513 = ouI;
let _e516 = ouC[_e513][3u];
let _e517 = (_e516 + 0.0001f);
let _e518 = ouR;
let _e519 = (_e518 / _e517);
let _e520 = ouFr;
let _e521 = (_e520 / _e517);
let _e522 = ouF;
let _e523 = ouI;
let _e525 = ouI;
let _e527 = ouAx[_e525];
let _e528 = ouE;
let _e529 = ouH;
let _e532 = ouE;
let _e535 = (_e522 - 0.5f);
let _e538 = normalize(((_e527 + (_e528 * _e529)) + ((cross(_e527, _e532) * 0.16f) * _e535)));
N = _e538;
let _e539 = ouL;
let _e540 = dot(_e538, _e539);
let _e541 = (*rd);
let _e544 = select(-1f, 1f, (dot(_e538, _e541) < 0f));
let _e545 = abs(_e540);
let _e546 = (*nz);
param_17 = _e546;
let _e547 = ouSheet_f((&param_17));
sheet = _e547;
let _e553 = sheet[1u];
let _e557 = ouI;
param_18 = _e557;
let _e558 = ouDye_f((&param_18));
let _e559 = ouBar;
let _e562 = given.uOwn[6i];
let _e563 = (_e562 < 0f);
if _e563 {
phi_6644_ = (1.6f * _e562);
} else {
phi_6644_ = (0.8f * _e562);
}
let _e567 = phi_6644_;
param_19 = _e558;
param_20 = floor((_e559 * (2f * floor(((16f * exp2(_e567)) + 0.5f)))));
param_21 = _e519;
param_22 = _e521;
let _e575 = ouMake_f((&param_19), (&param_20), (&param_21), (&param_22));
let _e577 = sheet[0u];
param_23 = _e519;
param_24 = 0.89f;
param_25 = _e521;
let _e579 = ouIn_f((&param_23), (&param_24), (&param_25));
param_26 = abs((_e519 - 0.84f));
param_27 = 0.01f;
param_28 = _e521;
let _e583 = ouIn_f((&param_26), (&param_27), (&param_28));
param_29 = _e519;
param_30 = 0.17f;
param_31 = _e521;
let _e585 = ouIn_f((&param_29), (&param_30), (&param_31));
let _e590 = ((_e575 * _e577) * mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(0.74f, 0.4f, 0.28f), vec3((0.8f * max(max((1f - _e579), _e583), _e585)))));
let _e595 = ((0.0065f * (0.6f + (0.4f * _e519))) * sqrt(_e517));
let _e596 = abs(_e535);
let _e599 = ouR;
if _e563 {
phi_6645_ = (1.6f * _e562);
} else {
phi_6645_ = (0.8f * _e562);
}
let _e604 = phi_6645_;
param_32 = ((((0.5f - _e596) * 6.2831855f) * _e599) / (2f * floor(((16f * exp2(_e604)) + 0.5f))));
param_33 = _e595;
let _e611 = ouFr;
param_34 = _e611;
let _e612 = ouIn_f((&param_32), (&param_33), (&param_34));
let _e613 = ouFr;
let _e617 = (_e612 * min(1f, (_e595 / (_e613 * 0.6f))));
let _e618 = ouBar;
let _e625 = given.uBands[i32(clamp((fract(_e618) * 16f), 0f, 15f))];
let _e626 = ouG;
let _e631 = ((((_e625 * _e626) * 4f) * _e522) * (1f - _e522));
let _e632 = ouSun;
let _e637 = (*rd);
let _e638 = ouL;
param_35 = clamp(dot(_e637, _e638), 0f, 1f);
let _e641 = ouSq_f((&param_35));
let _e647 = ouPad;
param_36 = _e519;
param_37 = 0.52f;
param_38 = 0.02f;
let _e656 = ouIn_f((&param_36), (&param_37), (&param_38));
let _e659 = ((((((_e632 * _e590) * sqrt(_e590)) * ((0.12f + _e545) + (0.5f * _e641))) * (((0.9f + (0.7f * ((0.4f + (0.4f * sin((f32(_e523) * 2.4f)))) + (0.5f * (_e553 - 0.5f))))) + (0.45f * _e647)) + (0.9f * _e631))) * (1f - (0.75f * _e617))) * (1f - (0.28f * _e656)));
let _e660 = ouSun;
let _e670 = ouI;
let _e673 = given.uOwn[2i];
phi_6647_ = _e659;
if (_e670 == select(2i, 3i, (_e673 < -0.7f))) {
let _e677 = ouSun;
let _e680 = ouG;
let _e683 = given.uHits;
param_39 = (((_e519 - 1f) + (0.6f * _e683)) * 4f);
let _e689 = ouBell_f((&param_39));
phi_6647_ = (_e659 + (((((_e677 * _e590) * 0.8f) * _e680) * _e683) * _e689));
}
let _e693 = phi_6647_;
let _e694 = (_e540 * _e544);
param_40 = -0.3f;
param_41 = 0.22f;
param_42 = _e694;
let _e695 = ouStep_f((&param_40), (&param_41), (&param_42));
let _e698 = (*sh);
let _e700 = ouSky;
let _e703 = N[1u];
let _e714 = ouNt;
let _e728 = ouPad;
param_43 = abs(((_e519 - 0.58f) + (0.06f * _e596)));
param_44 = 0.005f;
param_45 = _e521;
let _e737 = ouIn_f((&param_43), (&param_44), (&param_45));
let _e738 = ouSky;
let _e739 = ouSun;
let _e743 = ouKey;
if (_e544 < 0f) {
phi_6649_ = 0.6f;
} else {
let _e747 = ouKey;
phi_6649_ = (0.12f + (0.6f * _e747));
}
let _e751 = phi_6649_;
let _e755 = ouSky;
let _e757 = ouSun;
param_46 = _e519;
param_47 = 0.045f;
param_48 = _e521;
let _e762 = ouIn_f((&param_46), (&param_47), (&param_48));
return mix(mix((((mix(_e693, (((((_e660 * _e590) * 0.5f) * _e545) * (1f - (0.3f * _e617))) * (1f + (0.8f * _e631))), vec3(_e695)) * _e698) + (((_e700 * _e590) * (0.34f + ((0.2f * _e703) * _e544))) * (1f - (0.35f * _e617)))) + ((((((_e590 * _e590) * vec3<f32>(1.5f, 0.8f, 0.3f)) * _e714) * (0.25f + (1.1f * exp(((-(_e519) * _e519) * 2.6f))))) * (1f - (0.6f * _e617))) * ((1f + (0.5f * _e631)) + (0.4f * _e728)))), mix((vec3<f32>(0.5f, 0.1f, 0.05f) * (_e738 + (_e739 * 0.2f))), vec3<f32>(1.5f, 0.8f, 0.3f), vec3(_e743)), vec3((_e737 * _e751))), (vec3<f32>(0.07f, 0.04f, 0.025f) * ((_e755 * 2f) + (_e757 * clamp(_e694, 0f, 1f)))), vec3(_e762));
}
fn hash11_f(n_1: ptr<function, f32>) -> f32 {
let _e475 = (*n_1);
return fract((sin((_e475 * 127.1f)) * 43758.547f));
}
fn hash22_f(p_2: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_49: vec2<f32>;
var param_50: vec2<f32>;
let _e477 = (*p_2);
param_49 = _e477;
let _e478 = hash21_f((&param_49));
let _e479 = (*p_2);
param_50 = ((_e479 + vec2(_e478)) + vec2<f32>(17.3f, 17.3f));
let _e483 = hash21_f((&param_50));
return vec2<f32>(_e478, _e483);
}
fn ouShade_f(q_1: ptr<function, vec3<f32>>, from_: ptr<function, i32>, to: ptr<function, i32>) -> vec3<f32> {
var param_51: f32;
var param_52: f32;
var param_53: f32;
var param_54: f32;
var param_55: f32;
var param_56: f32;
var param_57: f32;
var param_58: f32;
var param_59: i32;
var param_60: f32;
var param_61: f32;
var param_62: f32;
var param_63: f32;
var param_64: f32;
var param_65: f32;
var phi_6637_: vec3<f32>;
var phi_6610_: i32;
var phi_6608_: i32;
var phi_6609_: i32;
var phi_6628_: vec3<f32>;
var phi_6623_: f32;
var phi_6620_: vec3<f32>;
var phi_6617_: f32;
var phi_6614_: f32;
var phi_1141_: bool;
var phi_6627_: vec3<f32>;
var phi_6622_: f32;
var phi_6619_: vec3<f32>;
var phi_6616_: f32;
var phi_6613_: f32;
var local: i32;
var phi_6625_: f32;
var local_1: i32;
var local_2: i32;
var local_3: vec3<f32>;
var local_4: vec3<f32>;
var local_5: i32;
var local_6: vec3<f32>;
var local_7: f32;
var local_8: vec3<f32>;
var local_9: f32;
var local_10: f32;
let _e493 = given.uCue;
let _e496 = (*q_1)[2u];
param_51 = (((_e496 - 3.6f) - (7f * (1f - _e493))) * 0.9090909f);
let _e502 = ouBell_f((&param_51));
let _e506 = (*from_);
let _e507 = (*to);
(*to) = min(_e507, 9i);
phi_6637_ = vec3((1f + ((1.1f * _e493) * _e502)));
phi_6610_ = _e506;
phi_6608_ = 0i;
loop {
let _e510 = phi_6637_;
let _e512 = phi_6610_;
let _e514 = phi_6608_;
local_3 = _e510;
if (_e514 < 4i) {
phi_6609_ = _e512;
phi_6628_ = vec3<f32>(0f, 1f, 0f);
phi_6623_ = 0f;
phi_6620_ = vec3<f32>(0f, 1f, 0f);
phi_6617_ = 0f;
phi_6614_ = 0f;
loop {
let _e517 = phi_6609_;
let _e519 = phi_6628_;
let _e521 = phi_6623_;
let _e523 = phi_6620_;
let _e525 = phi_6617_;
let _e527 = phi_6614_;
local = _e517;
local_1 = _e517;
local_2 = _e517;
let _e528 = (*to);
phi_6627_ = _e519;
phi_6622_ = _e521;
phi_6619_ = _e523;
phi_6616_ = _e525;
phi_6613_ = _e527;
if (_e517 < _e528) {
let _e532 = ouC[_e517][3u];
let _e534 = ouAx[_e517];
let _e536 = ouC[_e517];
let _e539 = ouH;
let _e543 = (*q_1);
let _e544 = ((_e536.xyz + (((_e534 * _e532) * _e539) * 0.35f)) - _e543);
let _e545 = ouL;
let _e546 = dot(_e534, _e545);
let _e551 = (dot(_e544, _e534) / select(_e546, 0.06f, (abs(_e546) < 0.06f)));
let _e552 = ouL;
let _e554 = ((_e552 * _e551) - _e544);
let _e556 = (0.015f + (0.035f * _e551));
let _e557 = dot(_e554, _e554);
let _e560 = ((_e551 > 0.03f) && (_e532 > 0f));
local_6 = _e554;
local_7 = _e556;
local_8 = _e534;
local_9 = _e532;
local_10 = _e557;
phi_1141_ = _e560;
if _e560 {
param_52 = (_e532 + _e556);
let _e562 = ouSq_f((&param_52));
phi_1141_ = (_e557 < _e562);
}
let _e565 = phi_1141_;
if _e565 {
phi_6627_ = _e554;
phi_6622_ = _e556;
phi_6619_ = _e534;
phi_6616_ = _e532;
phi_6613_ = _e557;
break;
}
continue;
} else {
break;
}
continuing {
phi_6609_ = (_e517 + 1i);
let _e650 = local_6;
phi_6628_ = _e650;
let _e653 = local_7;
phi_6623_ = _e653;
let _e656 = local_8;
phi_6620_ = _e656;
let _e659 = local_9;
phi_6617_ = _e659;
let _e662 = local_10;
phi_6614_ = _e662;
}
}
let _e568 = phi_6627_;
let _e570 = phi_6622_;
let _e572 = phi_6619_;
let _e574 = phi_6616_;
let _e576 = phi_6613_;
let _e577 = (*to);
let _e579 = local;
if (_e579 >= _e577) {
break;
}
let _e581 = sqrt(_e576);
let _e582 = (_e581 / _e574);
let _e584 = normalize(cross(_e572, vec3<f32>(0.96f, 0f, 0.28f)));
let _e589 = given.uOwn[6i];
if (_e589 < 0f) {
phi_6625_ = (1.6f * _e589);
} else {
phi_6625_ = (0.8f * _e589);
}
let _e594 = phi_6625_;
param_53 = (0.8f - (0.5f * _e570));
param_54 = 1f;
param_55 = cos(((2f * floor(((16f * exp2(_e594)) + 0.5f))) * atan2(dot(_e568, cross(_e572, _e584)), (dot(_e568, _e584) + 0.00001f))));
let _e607 = ouStep_f((&param_53), (&param_54), (&param_55));
param_56 = 0.1f;
param_57 = 0.45f;
param_58 = _e582;
let _e608 = ouStep_f((&param_56), (&param_57), (&param_58));
let _e615 = local_1;
param_59 = _e615;
let _e616 = ouDye_f((&param_59));
let _e618 = ouPad;
param_60 = 0.02f;
param_61 = 0.2f;
param_62 = _e582;
let _e625 = ouStep_f((&param_60), (&param_61), (&param_62));
param_63 = (_e574 + _e570);
param_64 = (_e574 - _e570);
param_65 = _e581;
let _e630 = ouStep_f((&param_63), (&param_64), (&param_65));
let _e635 = local_2;
local_4 = (_e510 * mix(vec3<f32>(1f, 1f, 1f), ((((_e616 * _e616) * (0.8f + (0.25f * _e618))) * (1f - (0.6f * ((_e607 * _e608) * (1f - clamp((_e570 * 4f), 0f, 1f)))))) * mix(0.4f, 1f, _e625)), vec3(_e630)));
local_5 = (_e635 + 1i);
continue;
} else {
break;
}
continuing {
let _e642 = local_4;
phi_6637_ = _e642;
let _e645 = local_5;
phi_6610_ = _e645;
phi_6608_ = (_e514 + 1i);
}
}
let _e639 = local_3;
return _e639;
}
fn noise_f(p_3: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_66: vec2<f32>;
var param_67: vec2<f32>;
var param_68: vec2<f32>;
var param_69: vec2<f32>;
let _e480 = (*p_3);
let _e481 = floor(_e480);
let _e482 = (*p_3);
let _e483 = fract(_e482);
f = ((_e483 * _e483) * (vec2<f32>(3f, 3f) - (_e483 * 2f)));
param_66 = _e481;
let _e488 = hash21_f((&param_66));
param_67 = (_e481 + vec2<f32>(1f, 0f));
let _e490 = hash21_f((&param_67));
let _e492 = f[0u];
param_68 = (_e481 + vec2<f32>(0f, 1f));
let _e495 = hash21_f((&param_68));
param_69 = (_e481 + vec2<f32>(1f, 1f));
let _e497 = hash21_f((&param_69));
let _e498 = f[0u];
let _e501 = f[1u];
return mix(mix(_e488, _e490, _e492), mix(_e495, _e497, _e498), _e501);
}
fn rot_f(a_1: ptr<function, f32>) -> mat2x2<f32> {
let _e475 = (*a_1);
let _e476 = cos(_e475);
let _e477 = (*a_1);
let _e478 = sin(_e477);
return mat2x2<f32>(vec2<f32>(_e476, -(_e478)), vec2<f32>(_e478, _e476));
}
fn ouLawn_f(p_4: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_70: f32;
var param_71: f32;
var param_72: f32;
var ro: vec3<f32>;
var rd_1: vec3<f32>;
var param_73: f32;
var param_74: f32;
var X: vec3<f32>;
var param_75: f32;
var param_76: f32;
var param_77: f32;
var q_2: vec3<f32>;
var s2_: vec2<f32>;
var o2_: vec2<f32>;
var param_78: f32;
var param_79: vec2<f32>;
var param_80: vec2<f32>;
var param_81: f32;
var param_82: vec2<f32>;
var param_83: vec2<f32>;
var param_84: vec3<f32>;
var param_85: i32;
var param_86: i32;
var param_87: f32;
var param_88: f32;
var param_89: f32;
var param_90: f32;
var rr: vec3<f32>;
var st: vec2<f32>;
var param_91: f32;
var param_92: f32;
var param_93: f32;
var param_94: i32;
var param_95: vec3<f32>;
var param_96: f32;
var param_97: f32;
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
var h_1: vec2<f32>;
var param_108: vec2<f32>;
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
var param_126: vec2<f32>;
var param_127: vec2<f32>;
var param_128: f32;
var param_129: f32;
var param_130: f32;
var param_131: f32;
var param_132: f32;
var param_133: f32;
var param_134: vec2<f32>;
var param_135: vec2<f32>;
var param_136: vec2<f32>;
var param_137: f32;
var param_138: f32;
var param_139: f32;
var param_140: f32;
var param_141: f32;
var param_142: f32;
var d_1: vec2<f32>;
var at: vec2<f32>;
var param_143: f32;
var param_144: vec2<f32>;
var param_145: f32;
var param_146: f32;
var param_147: f32;
var param_148: f32;
var param_149: f32;
var param_150: f32;
var param_151: f32;
var param_152: f32;
var param_153: f32;
var param_154: vec2<f32>;
var param_155: f32;
var param_156: vec4<f32>;
var param_157: vec3<f32>;
var param_158: vec3<f32>;
var param_159: vec3<f32>;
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
var phi_6652_: i32;
var phi_6650_: i32;
var phi_6651_: i32;
var phi_6659_: vec3<f32>;
var phi_6656_: f32;
var phi_1843_: bool;
var phi_6658_: vec3<f32>;
var phi_6655_: f32;
var local_11: i32;
var local_12: i32;
var phi_1961_: bool;
var phi_6664_: f32;
var phi_6662_: f32;
var local_13: i32;
var local_14: i32;
var phi_6667_: f32;
var local_15: i32;
var phi_6669_: f32;
var local_16: i32;
var local_17: i32;
var phi_6688_: f32;
var phi_6690_: vec2<f32>;
var phi_6691_: vec2<f32>;
var phi_6692_: vec2<f32>;
var phi_6693_: vec2<f32>;
var phi_6694_: vec2<f32>;
var phi_6695_: vec2<f32>;
var phi_6696_: vec2<f32>;
var phi_6697_: vec2<f32>;
var phi_6699_: i32;
var phi_6700_: i32;
var phi_2409_: bool;
var phi_6714_: vec3<f32>;
var phi_6712_: i32;
var phi_6773_: f32;
var phi_6780_: vec3<f32>;
var local_18: vec3<f32>;
var phi_6717_: vec3<f32>;
var phi_6719_: vec3<f32>;
var phi_6718_: i32;
var local_19: vec3<f32>;
var phi_2949_: bool;
var phi_6724_: vec3<f32>;
var phi_6723_: vec3<f32>;
var phi_6726_: vec3<f32>;
var phi_6721_: i32;
var local_20: vec3<f32>;
var phi_6752_: vec3<f32>;
var phi_6764_: f32;
var phi_6760_: f32;
var phi_6741_: f32;
var phi_6727_: i32;
var phi_3366_: bool;
var phi_3383_: bool;
var phi_6734_: f32;
var phi_6786_: f32;
var phi_6763_: f32;
var phi_6759_: f32;
var phi_6740_: f32;
var phi_6747_: f32;
var phi_6765_: vec3<f32>;
var phi_6767_: f32;
var phi_6768_: f32;
var local_21: i32;
var local_22: vec3<f32>;
var local_23: f32;
var local_24: vec3<f32>;
var local_25: vec3<f32>;
var local_26: f32;
var local_27: f32;
let _e588 = given.uOwn[3i];
let _e589 = max(_e588, 0f);
let _e592 = given.uRes[0u];
let _e595 = given.uRes[1u];
param_70 = 0.5f;
param_71 = 1.3f;
param_72 = (_e592 / _e595);
let _e597 = ouStep_f((&param_70), (&param_71), (&param_72));
let _e601 = given.uSpace;
let _e603 = ((1.25f * mix(0.8f, 1f, _e597)) * mix(1.04f, 0.94f, _e601));
let _e611 = given.uOwn[7i];
let _e612 = max(_e611, 0f);
let _e614 = (((0.3f + (0.72f * _e589)) + (0.17f * min(_e588, 0f))) - (0.2f * _e612));
let _e616 = given.uTravel;
let _e635 = (vec3<f32>((0.1f + (0.22f * sin((_e616 * 0.023f)))), 0f, ((7.1f - (1.5f * _e589)) + (0.2f * sin((_e616 * 0.017f))))) + (vec3<f32>(0f, sin(_e614), -(cos(_e614))) * (7.4f - (0.6f * _e589))));
ro = _e635;
param_73 = 0.045f;
let _e636 = rot_f((&param_73));
let _e637 = (*p_4);
let _e638 = (_e636 * _e637);
rd_1 = vec3<f32>(_e638.x, _e638.y, _e603);
param_74 = -(_e614);
let _e643 = rot_f((&param_74));
let _e644 = rd_1;
let _e646 = (_e643 * _e644.yz);
rd_1[1u] = _e646.x;
rd_1[2u] = _e646.y;
let _e651 = rd_1;
let _e652 = normalize(_e651);
rd_1 = _e652;
ouPx = (1f / (_e595 * _e603));
ouI = 9i;
ouCov = 0f;
ouX = _e635;
ouE = _e652;
ouBar = 0f;
ouF = 0f;
ouR = 0f;
let _e655 = ouPx;
ouFr = _e655;
phi_6652_ = 0i;
phi_6650_ = 0i;
loop {
let _e657 = phi_6652_;
let _e659 = phi_6650_;
if (_e659 < 9i) {
phi_6651_ = _e657;
phi_6659_ = _e635;
phi_6656_ = 0f;
loop {
let _e662 = phi_6651_;
let _e664 = phi_6659_;
let _e666 = phi_6656_;
local_11 = _e662;
local_12 = _e662;
local_13 = _e662;
local_14 = _e662;
local_15 = _e662;
local_16 = _e662;
local_17 = _e662;
phi_6658_ = _e664;
phi_6655_ = _e666;
if (_e662 < 9i) {
let _e670 = ouC[_e662][3u];
let _e672 = ouC[_e662];
let _e674 = (_e672.xyz - _e635);
let _e675 = rd_1;
let _e676 = dot(_e674, _e675);
let _e677 = (_e670 > 0f);
local_22 = _e674;
local_23 = _e670;
phi_1843_ = _e677;
if _e677 {
phi_1843_ = ((dot(_e674, _e674) - (_e676 * _e676)) < ((_e670 * _e670) * 1.7f));
}
let _e685 = phi_1843_;
if _e685 {
phi_6658_ = _e674;
phi_6655_ = _e670;
break;
}
continue;
} else {
break;
}
continuing {
phi_6651_ = (_e662 + 1i);
let _e1869 = local_22;
phi_6659_ = _e1869;
let _e1872 = local_23;
phi_6656_ = _e1872;
}
}
let _e688 = phi_6658_;
let _e690 = phi_6655_;
let _e692 = local_11;
if (_e692 >= 9i) {
break;
}
let _e695 = local_12;
let _e697 = ouAx[_e695];
let _e699 = normalize(cross(_e697, vec3<f32>(0.96f, 0f, 0.28f)));
let _e700 = ouH;
let _e701 = (_e690 * _e700);
let _e704 = (-(_e688) - (_e697 * _e701));
let _e705 = ouH;
let _e706 = ouH;
let _e709 = (1f + (1f / (_e705 * _e706)));
let _e711 = -(dot(_e704, _e697));
let _e712 = rd_1;
let _e714 = -(dot(_e712, _e697));
let _e717 = (1f - ((_e709 * _e714) * _e714));
let _e719 = (_e709 * _e711);
let _e721 = (dot(_e704, _e712) - (_e719 * _e714));
let _e727 = ((_e721 * _e721) - (_e717 * (dot(_e704, _e704) - (_e719 * _e711))));
let _e730 = select(_e717, 0.001f, (abs(_e717) < 0.001f));
let _e734 = (sqrt(max(_e727, 0f)) / abs(_e730));
let _e737 = ((-(_e721) / _e730) - _e734);
let _e739 = (_e711 + (_e714 * _e737));
let _e742 = ((_e737 < 0.1f) || (_e739 < 0f));
phi_1961_ = _e742;
if !(_e742) {
phi_1961_ = (_e739 > (_e701 * 1.01f));
}
let _e747 = phi_1961_;
phi_6664_ = _e737;
phi_6662_ = _e739;
if _e747 {
let _e749 = (_e737 + (2f * _e734));
phi_6664_ = _e749;
phi_6662_ = (_e711 + (_e714 * _e749));
}
let _e753 = phi_6664_;
let _e755 = phi_6662_;
let _e756 = ouH;
let _e758 = max((_e755 / _e756), 0.0001f);
let _e759 = rd_1;
let _e761 = (_e635 + (_e759 * _e753));
X = _e761;
let _e763 = local_13;
let _e765 = ouC[_e763];
let _e772 = (((_e761 - _e765.xyz) - (_e697 * (_e701 - _e755))) / vec3(_e758));
let _e773 = ouPx;
let _e775 = ouH;
let _e782 = ((_e753 * _e773) / max(abs(dot(normalize((_e697 + (_e772 * _e775))), _e759)), 0.12f));
let _e790 = local_14;
if (_e790 == 6i) {
let _e796 = given.uPhrase;
phi_6667_ = ((0.12f * sin((_e616 * 0.06f))) * _e796);
} else {
phi_6667_ = 0f;
}
let _e799 = phi_6667_;
let _e802 = local_15;
let _e805 = (((atan2(dot(_e772, cross(_e697, _e699)), (dot(_e772, _e699) + 0.000001f)) * 0.15915494f) + _e799) + (f32(_e802) * 0.013f));
let _e808 = given.uOwn[6i];
if (_e808 < 0f) {
phi_6669_ = (1.6f * _e808);
} else {
phi_6669_ = (0.8f * _e808);
}
let _e813 = phi_6669_;
let _e820 = fract((_e805 * (2f * floor(((16f * exp2(_e813)) + 0.5f)))));
let _e830 = clamp((0.5f + (((_e690 * (1f - ((0.056f * _e820) * (1f - _e820)))) - _e758) / (_e782 * 1.4f))), 0f, 1f);
let _e832 = X[1u];
param_75 = -0.01f;
param_76 = 0.03f;
param_77 = (_e832 + (9f * _e612));
let _e835 = ouStep_f((&param_75), (&param_76), (&param_77));
let _e836 = (_e830 * _e835);
let _e842 = ouCov;
if ((((_e727 >= 0f) && (_e755 > 0f)) && (_e753 > 0.1f)) && (_e836 > _e842)) {
let _e846 = local_16;
ouI = _e846;
ouX = _e761;
ouE = _e772;
ouR = _e758;
ouF = _e820;
ouBar = _e805;
ouFr = _e782;
ouCov = _e836;
}
let _e847 = ouCov;
if ((_e847 > 0.5f) && (_e830 > 0.95f)) {
break;
}
let _e852 = local_17;
local_21 = (_e852 + 1i);
continue;
} else {
break;
}
continuing {
let _e1864 = local_21;
phi_6652_ = _e1864;
phi_6650_ = (_e659 + 1i);
}
}
let _e855 = ouI;
let _e856 = (_e855 < 9i);
let _e858 = ro[1u];
let _e862 = rd_1[1u];
let _e864 = (-((_e858 + (1.6f * _e612))) / min(_e862, -0.004f));
if _e856 {
let _e865 = ouX;
phi_6688_ = length((_e865 - _e635));
} else {
phi_6688_ = _e864;
}
let _e869 = phi_6688_;
let _e870 = rd_1;
let _e872 = (_e635 + (_e870 * _e864));
q_2 = _e872;
let _e873 = ouX;
let _e877 = q_2[2u];
let _e879 = !(_e856);
let _e880 = ((_e877 > 24f) && _e879);
let _e882 = rd_1[2u];
let _e885 = (_e870.xy / vec2(max(_e882, 0.1f)));
s2_ = _e885;
let _e887 = ouL[0u];
let _e889 = ouL[2u];
let _e892 = (_e885 - vec2<f32>((_e887 / _e889), 0.08f));
o2_ = _e892;
let _e894 = o2_[0u];
param_78 = (_e894 * 1.4f);
let _e896 = ouSq_f((&param_78));
let _e901 = ouSun;
let _e904 = ouSky;
let _e906 = ((mix(vec3<f32>(0.3f, 0.38f, 0.36f), vec3<f32>(1.3f, 0.95f, 0.5f), vec3(exp(-(_e896)))) * dot(_e901, vec3<f32>(0.2f, 0.2f, 0.2f))) + (_e904 * 0.15f));
if _e880 {
phi_6691_ = ((_e885 * vec2<f32>(6f, 9f)) + vec2<f32>(3f, 3f));
} else {
if _e856 {
let _e909 = ouX;
let _e912 = ouI;
phi_6690_ = ((_e909.xy * 3f) + vec2(f32(_e912)));
} else {
let _e916 = q_2;
phi_6690_ = (_e916.xz * vec2<f32>(2.4f, 1.5f));
}
let _e920 = phi_6690_;
phi_6691_ = _e920;
}
let _e922 = phi_6691_;
param_79 = _e922;
let _e923 = noise_f((&param_79));
if _e880 {
phi_6693_ = (_e885 * vec2<f32>(34f, 28f));
} else {
if _e856 {
let _e925 = ouBar;
let _e927 = ouR;
phi_6692_ = vec2<f32>((_e925 * 46f), (_e927 * 8f));
} else {
let _e930 = q_2;
phi_6692_ = (_e930.xz * vec2<f32>(52f, 9f));
}
let _e934 = phi_6692_;
phi_6693_ = _e934;
}
let _e936 = phi_6693_;
param_80 = _e936;
let _e937 = noise_f((&param_80));
if _e880 {
let _e939 = s2_[0u];
let _e945 = s2_[1u];
phi_6695_ = vec2<f32>((((_e939 * 23f) + (0.5f * _e923)) + 139f), (1f + _e945));
} else {
if _e856 {
param_81 = 1.1f;
let _e948 = rot_f((&param_81));
let _e949 = ouX;
phi_6694_ = ((_e948 * _e949.xy) * vec2<f32>(34f, 11f));
} else {
let _e953 = q_2;
phi_6694_ = ((_e953.xz * vec2<f32>(24f, 5f)) + vec2<f32>(9f, 9f));
}
let _e958 = phi_6694_;
phi_6695_ = _e958;
}
let _e960 = phi_6695_;
param_82 = _e960;
let _e961 = noise_f((&param_82));
if _e880 {
let _e963 = s2_[0u];
phi_6697_ = vec2<f32>(((_e963 * 61f) + 24f), 5f);
} else {
if _e856 {
let _e968 = ouX[0u];
let _e971 = ouX[1u];
let _e973 = ouI;
phi_6696_ = vec2<f32>((_e968 * 46f), ((_e971 * 5f) + f32(_e973)));
} else {
let _e977 = q_2;
phi_6696_ = ((_e977.xz * 0.45f) + vec2<f32>(2f, 2f));
}
let _e982 = phi_6696_;
phi_6697_ = _e982;
}
let _e984 = phi_6697_;
param_83 = _e984;
let _e985 = noise_f((&param_83));
if _e856 {
let _e986 = ouI;
phi_6699_ = (_e986 + 1i);
} else {
phi_6699_ = 0i;
}
let _e989 = phi_6699_;
if _e856 {
let _e990 = ouI;
phi_6700_ = (_e990 + 6i);
} else {
phi_6700_ = 9i;
}
let _e993 = phi_6700_;
param_84 = select(_e872, _e873, vec3(_e856));
param_85 = _e989;
param_86 = _e993;
let _e994 = ouShade_f((&param_84), (&param_85), (&param_86));
let _e995 = ouCov;
let _e997 = (_e879 || (_e995 < 1f));
phi_2409_ = _e997;
if !(_e997) {
let _e1000 = ouX[1u];
phi_2409_ = (_e1000 < 0.1f);
}
let _e1003 = phi_2409_;
phi_6765_ = vec3<f32>(0f, 0f, 0f);
if _e1003 {
let _e1012 = mix(0.5f, ((0.6f * _e937) + (0.4f * _e961)), (0.3f + (0.7f * exp((_e864 * -0.16f)))));
let _e1014 = (_e923 - 0.5f);
param_87 = 0.35f;
param_88 = 0.8f;
param_89 = _e985;
let _e1019 = ouStep_f((&param_87), (&param_88), (&param_89));
let _e1029 = ouSn;
let _e1038 = ouDry;
let _e1041 = ouSun;
let _e1044 = ouL[1u];
let _e1047 = rd_1;
let _e1048 = ouL[0u];
let _e1049 = ouL[2u];
param_90 = clamp(dot(_e1047, normalize(vec3<f32>(_e1048, -0.2f, _e1049))), 0f, 1f);
let _e1054 = ouSq_f((&param_90));
let _e1061 = ouSn;
let _e1064 = ouSky;
let _e1067 = (mix(mix(mix(mix(vec3<f32>(0.09f, 0.17f, 0.05f), vec3<f32>(0.34f, 0.4f, 0.12f), vec3(((_e1012 * 0.9f) + (0.5f * _e1014)))), vec3<f32>(0.46f, 0.47f, 0.3f), vec3((0.5f * _e1019))), (vec3<f32>(0.78f, 0.8f, 0.82f) * ((0.9f + (0.12f * _e923)) + (0.06f * (_e1012 - 0.5f)))), vec3(_e1029)), mix(vec3<f32>(0.42f, 0.2f, 0.09f), vec3<f32>(0.62f, 0.37f, 0.17f), vec3((0.5f * (_e1012 + _e923)))), vec3(_e1038)) * (((((_e1041 * _e994) * (0.3f + _e1044)) * (0.5f + (0.6f * _e1054))) * mix((0.75f + ((0.7f * _e1012) * _e1012)), 1f, _e1061)) + (_e1064 * 0.6f)));
phi_6717_ = _e1067;
if (_e611 < 0f) {
let _e1070 = rd_1[0u];
let _e1079 = rd_1[1u];
let _e1081 = rd_1[2u];
let _e1083 = normalize(vec3<f32>(((_e1070 + ((0.05f * (_e937 - 0.5f)) * exp((_e864 * -0.1f)))) + (0.03f * _e1014)), -(_e1079), _e1081));
rr = _e1083;
let _e1084 = ouSky;
let _e1086 = (_e906 * 0.35f);
let _e1090 = rr[1u];
let _e1098 = rr[2u];
st = (_e1083.xy / vec2(max(_e1098, 0.1f)));
let _e1103 = st[1u];
param_91 = 0.3f;
param_92 = 0.12f;
param_93 = (_e1103 + (0.06f * _e985));
let _e1106 = ouStep_f((&param_91), (&param_92), (&param_93));
phi_6714_ = mix(mix(((_e1084 * 0.55f) + _e1086), (_e906 * 0.8f), vec3(exp((_e1090 * -5f)))), _e1086, vec3((0.75f * _e1106)));
phi_6712_ = 8i;
loop {
let _e1111 = phi_6714_;
let _e1113 = phi_6712_;
local_18 = _e1111;
if (_e1113 >= 0i) {
let _e1117 = ouC[_e1113][3u];
let _e1119 = ouAx[_e1113];
if (_e1117 <= 0f) {
phi_6780_ = _e1111;
continue;
}
let _e1121 = dot(_e1119, _e1083);
let _e1123 = ouC[_e1113];
let _e1125 = q_2;
let _e1131 = (dot((_e1123.xyz - _e1125), _e1119) / select(_e1121, 0.05f, (abs(_e1121) < 0.05f)));
let _e1134 = ouC[_e1113];
let _e1136 = ((_e1125 + (_e1083 * _e1131)) - _e1134.xyz);
let _e1138 = (length(_e1136) / _e1117);
if ((_e1131 < 0f) || (_e1138 > 1.08f)) {
phi_6780_ = _e1111;
continue;
}
let _e1143 = normalize(cross(_e1119, vec3<f32>(0.96f, 0f, 0.28f)));
param_94 = _e1113;
let _e1144 = ouDye_f((&param_94));
let _e1156 = given.uOwn[6i];
if (_e1156 < 0f) {
phi_6773_ = (1.6f * _e1156);
} else {
phi_6773_ = (0.8f * _e1156);
}
let _e1161 = phi_6773_;
let _e1167 = (((atan2(dot(_e1136, cross(_e1119, _e1143)), (dot(_e1136, _e1143) + 0.00001f)) * 0.15915494f) + (f32(_e1113) * 0.013f)) * (2f * floor(((16f * exp2(_e1161)) + 0.5f))));
let _e1168 = ouPx;
let _e1170 = ((0.5f * _e1168) * _e1131);
param_95 = _e1144;
param_96 = floor(_e1167);
param_97 = _e1138;
param_98 = 0.02f;
let _e1173 = ouMake_f((&param_95), (&param_96), (&param_97), (&param_98));
let _e1175 = ouSun;
let _e1176 = ouPad;
let _e1180 = ouSky;
let _e1183 = ouNt;
param_99 = 0.8f;
param_100 = 1f;
param_101 = cos((6.2831855f * _e1167));
let _e1194 = ouStep_f((&param_99), (&param_100), (&param_101));
param_102 = (_e1170 + 1.02f);
param_103 = (0.98f - _e1170);
param_104 = _e1138;
let _e1200 = ouStep_f((&param_102), (&param_103), (&param_104));
phi_6780_ = mix(_e1111, (((_e1173 * _e1173) * (((_e1175 * (0.3f + (0.35f * _e1176))) + (_e1180 * 0.6f)) + ((vec3<f32>(1.5f, 0.8f, 0.3f) * _e1183) * exp(((-(_e1138) * _e1138) * 2f))))) * (1f - (0.4f * _e1194))), vec3(_e1200));
continue;
} else {
break;
}
continuing {
let _e1204 = phi_6780_;
phi_6714_ = _e1204;
phi_6712_ = (_e1113 - 1i);
}
}
let _e1206 = rd_1[1u];
let _e1218 = ouSun;
let _e1226 = local_18;
let _e1228 = ouSun;
param_105 = 0.8f;
param_106 = 1f;
param_107 = ((_e937 * _e961) + (0.25f * _e923));
let _e1234 = ouStep_f((&param_105), (&param_106), (&param_107));
phi_6717_ = mix(_e1067, (mix((mix(vec3<f32>(0.02f, 0.1f, 0.085f), vec3<f32>(0.05f, 0.16f, 0.15f), vec3(((0.6f * _e985) + (0.4f * _e923)))) * (0.45f + (0.6f * dot((_e1218 * _e994), vec3<f32>(0.2f, 0.2f, 0.2f))))), _e1226, vec3((0.25f + (0.7f * pow((1f - clamp(-(_e1206), 0f, 1f)), 3f))))) + (((_e1228 * _e994) * 0.1f) * _e1234)), vec3(-(_e611)));
}
let _e1241 = phi_6717_;
let _e1242 = q_2;
let _e1244 = (_e1242.xz * vec2<f32>(16f, 9f));
let _e1245 = floor(_e1244);
param_108 = _e1245;
let _e1246 = hash22_f((&param_108));
h_1 = _e1246;
let _e1248 = ouPx;
let _e1249 = ((16f * _e864) * _e1248);
param_109 = (0.07f + _e1249);
param_110 = 0.02f;
param_111 = length((((_e1244 - _e1245) - vec2<f32>(0.5f, 0.5f)) - ((_e1246 - vec2<f32>(0.5f, 0.5f)) * 0.6f)));
let _e1257 = ouStep_f((&param_109), (&param_110), (&param_111));
let _e1259 = h_1[1u];
let _e1263 = given.uTime;
let _e1265 = h_1[0u];
let _e1269 = h_1[1u];
let _e1279 = ouSun;
let _e1283 = given.uHigh;
let _e1285 = ouG;
let _e1294 = ouDry;
phi_6719_ = (_e1241 + ((((((_e1279 * (1f + min(_e611, 0f))) * _e994) * (0.4f + ((0.8f * _e1283) * _e1285))) * ((_e1257 * step(0.62f, _e1259)) * max((0.4f + (0.6f * sin(((_e1263 * (0.3f + (0.4f * _e1265))) + (_e1269 * 40f))))), 0f))) * min(1f, (0.05f / max(_e1249, 0.001f)))) * (1f - _e1294)));
phi_6718_ = 0i;
loop {
let _e1299 = phi_6719_;
let _e1301 = phi_6718_;
local_19 = _e1299;
if (_e1301 < 7i) {
let _e1303 = q_2;
let _e1306 = ouC[_e1301];
let _e1311 = ouC[_e1301][3u];
let _e1314 = ((_e1303.xz - _e1306.xz) / vec2((_e1311 + 0.001f)));
param_112 = max((1f - (0.6f * dot(_e1314, _e1314))), 0f);
let _e1322 = ouSq_f((&param_112));
local_24 = (_e1299 * (1f - ((0.5f * (1f - abs(_e611))) * _e1322)));
continue;
} else {
break;
}
continuing {
let _e1908 = local_24;
phi_6719_ = _e1908;
phi_6718_ = (_e1301 + 1i);
}
}
param_113 = (max((_e864 - 5f), 0f) * 0.055f);
let _e1330 = ouSq_f((&param_113));
let _e1337 = local_19;
phi_2949_ = _e856;
if _e856 {
let _e1339 = q_2[2u];
phi_2949_ = (_e1339 > 24f);
}
let _e1342 = phi_2949_;
phi_6724_ = mix(_e1337, _e906, vec3((0.6f * (1f - exp(-(_e1330))))));
if _e1342 {
phi_6724_ = (_e906 * 0.4f);
}
let _e1345 = phi_6724_;
phi_6723_ = _e1345;
if _e880 {
let _e1347 = s2_[1u];
let _e1348 = max(_e1347, 0f);
let _e1349 = dot(_e892, _e892);
let _e1352 = exp((_e1349 * -5f));
let _e1353 = (_e923 * _e937);
let _e1356 = ouSun;
let _e1359 = ouSky[2u];
param_114 = 0.52f;
param_115 = 0.64f;
param_116 = ((0.5f * (_e961 + _e985)) + (0.05f * _e1352));
let _e1376 = ouStep_f((&param_114), (&param_115), (&param_116));
param_117 = 0f;
param_118 = 0.06f;
param_119 = (((0.04f + (0.13f * _e923)) + (0.07f * _e937)) - _e1348);
let _e1382 = ouStep_f((&param_117), (&param_118), (&param_119));
phi_6723_ = mix(mix(mix((mix(vec3<f32>(0.01f, 0.026f, 0.02f), vec3<f32>(0.05f, 0.085f, 0.025f), vec3(_e1353)) * (dot(_e1356, vec3<f32>(0.3f, 0.3f, 0.3f)) + (0.2f * _e1359))), _e906, vec3((((0.16f * _e1352) * (0.4f + _e1353)) + 0.02f))), (_e906 * 1.1f), vec3(((_e1376 * _e1382) * (0.15f + (0.6f * _e1352))))), (_e906 * 0.9f), vec3((0.35f * exp((_e1348 * -40f)))));
}
let _e1397 = phi_6723_;
let _e1398 = (_e611 > 0f);
phi_6752_ = _e1397;
if _e1398 {
let _e1399 = ouL[0u];
let _e1400 = ouL[2u];
let _e1403 = (_e885 - vec2<f32>((_e1399 / _e1400), 0.18f));
let _e1405 = ouSky;
let _e1408 = ouSky;
param_120 = -0.05f;
param_121 = 0.6f;
let _e1411 = s2_[1u];
param_122 = _e1411;
let _e1412 = ouStep_f((&param_120), (&param_121), (&param_122));
let _e1415 = ouSun;
let _e1416 = dot(_e1403, _e1403);
param_123 = 0.075f;
param_124 = 0.06f;
param_125 = length(_e1403);
let _e1422 = ouStep_f((&param_123), (&param_124), (&param_125));
let _e1426 = (mix(((_e906 * 0.95f) + (_e1405 * 0.3f)), (_e1408 * 1.5f), vec3(_e1412)) + (_e1415 * ((0.22f * exp((_e1416 * -7f))) + (0.35f * _e1422))));
param_126 = ((_e885 * vec2<f32>(3f, 11f)) + vec2<f32>((_e1263 * 0.004f), 2f));
let _e1431 = noise_f((&param_126));
param_127 = (_e885 * vec2<f32>(8f, 27f));
let _e1434 = noise_f((&param_127));
let _e1438 = ouSun;
param_128 = 0.5f;
param_129 = 0.75f;
param_130 = ((_e1431 * 0.6f) + (_e1434 * 0.4f));
let _e1441 = ouStep_f((&param_128), (&param_129), (&param_130));
param_131 = -0.02f;
param_132 = 0.15f;
let _e1442 = s2_[1u];
param_133 = _e1442;
let _e1443 = ouStep_f((&param_131), (&param_132), (&param_133));
phi_6726_ = mix(_e1426, ((_e1426 * 0.8f) + (_e1438 * 0.14f)), vec3((_e1441 * _e1443)));
phi_6721_ = 0i;
loop {
let _e1448 = phi_6726_;
let _e1450 = phi_6721_;
local_20 = _e1448;
if (_e1450 < 4i) {
let _e1452 = f32(_e1450);
let _e1456 = s2_[0u];
param_134 = vec2<f32>(((_e1456 * (1.6f + (0.7f * _e1452))) + (_e1452 * 9f)), _e1452);
let _e1463 = noise_f((&param_134));
let _e1466 = ((0.05f - (0.09f * _e1452)) + ((_e1463 - 0.5f) * 0.11f));
let _e1467 = (0.2f * _e1452);
let _e1473 = vec2(_e1452);
param_135 = (((_e885 * vec2<f32>(5f, 16f)) * (1.4f - (0.25f * _e1452))) + _e1473);
let _e1475 = noise_f((&param_135));
param_136 = ((_e885 * vec2<f32>(60f, 160f)) + _e1473);
let _e1479 = noise_f((&param_136));
let _e1486 = ouDry;
let _e1489 = ouSn;
let _e1490 = ouDry;
let _e1494 = ouSun;
let _e1496 = ouSky;
let _e1501 = ouSky;
let _e1506 = s2_[1u];
param_137 = 0.004f;
param_138 = -0.004f;
param_139 = (_e1506 - _e1466);
let _e1508 = ouStep_f((&param_137), (&param_138), (&param_139));
let _e1512 = ouSky;
let _e1515 = s2_[1u];
param_140 = 0.09f;
param_141 = 0f;
param_142 = (_e1466 - _e1515);
let _e1517 = ouStep_f((&param_140), (&param_141), (&param_142));
let _e1519 = s2_[1u];
local_25 = mix(mix(_e1448, mix(((_e906 * 0.8f) + (_e1501 * 0.15f)), (mix((mix(vec3<f32>(0.1f, 0.17f, 0.07f), vec3<f32>(0.3f, 0.32f, 0.1f), vec3((0.25f + ((0.5f * _e1475) * (0.5f + _e1479))))) * 1.2f), mix(vec3<f32>(0.75f, 0.8f, 0.85f), vec3<f32>(0.5f, 0.28f, 0.13f), vec3(_e1486)), vec3(max(_e1489, _e1490))) * ((_e1494 * 0.3f) + (_e1496 * 0.4f))), vec3((0.25f + _e1467))), vec3(_e1508)), ((_e906 * 0.85f) + (_e1512 * 0.1f)), vec3(((((0.35f * _e1517) * step(_e1519, _e1466)) * (0.75f - _e1467)) * 0.8f)));
continue;
} else {
break;
}
continuing {
let _e1916 = local_25;
phi_6726_ = _e1916;
phi_6721_ = (_e1450 + 1i);
}
}
let _e1530 = local_20;
phi_6752_ = mix(_e1397, _e1530, vec3(_e611));
}
let _e1533 = phi_6752_;
let _e1534 = (*p_4);
d_1 = _e1534;
let _e1535 = (*p_4);
at = _e1535;
phi_6764_ = 0f;
phi_6760_ = 0f;
phi_6741_ = 0f;
phi_6727_ = 0i;
loop {
let _e1537 = phi_6764_;
let _e1539 = phi_6760_;
let _e1541 = phi_6741_;
let _e1543 = phi_6727_;
phi_6763_ = _e1537;
phi_6759_ = _e1539;
phi_6740_ = _e1541;
if (_e1543 < 6i) {
let _e1546 = f32((_e1543 / 2i));
let _e1550 = ((8.9f + (4f * _e589)) + (3.2f * _e1546));
let _e1552 = ro[2u];
let _e1554 = rd_1[2u];
let _e1556 = ((_e1550 - _e1552) / max(_e1554, 0.05f));
let _e1557 = rd_1;
q_2 = (_e635 + (_e1557 * _e1556));
let _e1561 = q_2[0u];
at[0u] = ((_e1561 * 0.98039216f) + (_e1546 * 0.37f));
let _e1566 = at[0u];
at[1u] = floor(_e1566);
local_26 = _e1546;
local_27 = _e1550;
if _e1398 {
let _e1569 = at[1u];
param_143 = ((_e1569 * 3.7f) + (_e1546 * 11f));
let _e1573 = hash11_f((&param_143));
let _e1577 = at[1u];
let _e1584 = q_2[1u];
q_2[1u] = (_e1584 - (_e611 * ((-0.9f + (3.6f * _e1573)) + (0.2f * sin(((_e1263 * 0.13f) + _e1577))))));
}
let _e1587 = q_2[1u];
let _e1588 = (_e1587 < 0f);
phi_3366_ = _e1588;
if !(_e1588) {
let _e1590 = q_2[1u];
phi_3366_ = (_e1590 > 1.4f);
}
let _e1593 = phi_3366_;
if _e1593 {
phi_6786_ = 0f;
continue;
}
let _e1594 = (_e611 <= 0f);
phi_3383_ = _e1594;
if _e1594 {
let _e1595 = at[1u];
phi_3383_ = (((_e1595 - (floor((_e1595 / 2f)) * 2f)) > 0.5f) == ((_e1543 - (i32(floor((f32(_e1543) / f32(2i)))) * 2i)) == 0i));
}
let _e1611 = phi_3383_;
if _e1611 {
let _e1612 = at[0u];
let _e1613 = at[1u];
let _e1617 = at[1u];
at[1u] = (_e1617 + select(1f, -1f, ((_e1612 - _e1613) < 0.5f)));
}
let _e1619 = at[1u];
param_144 = vec2<f32>(_e1619, (_e1546 + 3f));
let _e1622 = hash22_f((&param_144));
h_1 = _e1622;
let _e1623 = h_1[0u];
let _e1626 = h_1[0u];
let _e1633 = given.uOwn[2i];
let _e1634 = h_1[1u];
param_145 = -1f;
param_146 = -0.5f;
param_147 = (_e1633 - (0.2f * _e1634));
let _e1637 = ouStep_f((&param_145), (&param_146), (&param_147));
let _e1639 = ((((0.4f + (0.26f * _e1623)) * step(0.1f, fract((_e1626 * 7.7f)))) * _e1637) + 0.001f);
phi_6734_ = _e1639;
if _e1398 {
phi_6734_ = (_e1639 * (1f - (0.38f * _e611)));
}
let _e1644 = phi_6734_;
let _e1645 = h_1[1u];
let _e1648 = at[0u];
let _e1649 = at[1u];
let _e1652 = h_1[1u];
let _e1657 = q_2[1u];
let _e1658 = (_e1644 * (0.6f + (0.35f * _e1645)));
let _e1665 = (vec2<f32>(((((_e1648 - _e1649) - 0.5f) - (0.2f * (_e1652 - 0.5f))) * 1.02f), ((_e1657 - (_e1658 * 0.8f)) - (0.25f * _e612))) / vec2<f32>(_e1644, _e1658));
d_1 = _e1665;
let _e1667 = ouPx;
param_148 = length(_e1665);
param_149 = 1f;
param_150 = (((_e1556 * _e1667) * 1.5f) / _e1644);
let _e1671 = ouIn_f((&param_148), (&param_149), (&param_150));
param_151 = 0f;
param_152 = 0.1f;
let _e1672 = q_2[1u];
param_153 = _e1672;
let _e1673 = ouStep_f((&param_151), (&param_152), (&param_153));
let _e1677 = h_1[1u];
let _e1683 = (((_e1671 * _e1673) * step(0.02f, _e1644)) * (1f - (_e612 * step(0.45f, fract((_e1677 * 5.3f))))));
if (_e1683 > 0.3f) {
phi_6763_ = _e1683;
phi_6759_ = _e1546;
phi_6740_ = _e1550;
break;
}
phi_6786_ = _e1683;
continue;
} else {
break;
}
continuing {
let _e1686 = phi_6786_;
phi_6764_ = _e1686;
let _e1923 = local_26;
phi_6760_ = _e1923;
let _e1926 = local_27;
phi_6741_ = _e1926;
phi_6727_ = (_e1543 + 1i);
}
}
let _e1689 = phi_6763_;
let _e1691 = phi_6759_;
let _e1693 = phi_6740_;
let _e1694 = h_1[1u];
let _e1697 = at[1u];
param_154 = vec2<f32>((0.5f + ((0.46f * _e1697) / (1.2f + (0.46f * _e1693)))), 0.1f);
let _e1704 = piece_f((&param_154));
param_155 = (_e1694 * 3f);
param_156 = _e1704;
let _e1705 = ouTint_f((&param_155), (&param_156));
let _e1707 = ouSun;
let _e1709 = d_1[1u];
let _e1713 = ouNt;
let _e1719 = given.uOwn[6i];
if (_e1719 < 0f) {
phi_6747_ = (1.6f * _e1719);
} else {
phi_6747_ = (0.8f * _e1719);
}
let _e1724 = phi_6747_;
let _e1728 = floor(((16f * exp2(_e1724)) + 0.5f));
let _e1730 = d_1[1u];
let _e1733 = d_1[0u];
let _e1741 = ouSky;
phi_6765_ = mix(_e1533, mix(((((_e1705 * _e1705) * ((_e1707 * (0.9f + (0.5f * _e1709))) + (vec3<f32>(1.5f, 0.8f, 0.3f) * _e1713))) * (0.85f + (0.15f * cos((_e1728 * atan2((_e1730 - 0.15f), (_e1733 + 0.00001f))))))) + ((_e1741 * 0.3f) * _e1705)), _e906, vec3((0.06f + (0.07f * _e1691)))), vec3(_e1689));
}
let _e1752 = phi_6765_;
let _e1754 = rd_1;
param_157 = _e1754;
param_158 = vec3<f32>(_e923, _e937, _e961);
param_159 = _e994;
let _e1755 = ouPaper_f((&param_157), (&param_158), (&param_159));
param_160 = (max((_e869 - 4f), 0f) * 0.06f);
let _e1759 = ouSq_f((&param_160));
if _e856 {
let _e1766 = ouCov;
let _e1768 = ouX[1u];
let _e1773 = ouDry;
param_161 = 0f;
param_162 = 0.02f;
param_163 = ((_e1768 + (9f * _e612)) - ((((0.08f * _e985) * _e985) * (1f - _e1773)) * (1f - abs(_e611))));
let _e1780 = ouStep_f((&param_161), (&param_162), (&param_163));
phi_6767_ = (_e1766 * _e1780);
} else {
phi_6767_ = 0f;
}
let _e1783 = phi_6767_;
let _e1787 = ouAx[3i];
let _e1791 = ouC[3i][3u];
let _e1793 = ouH;
let _e1795 = ((-(_e1787) * _e1791) * (_e1793 + 1.15f));
let _e1797 = ouC[3i];
let _e1800 = ouC[3i][3u];
let _e1802 = ouH;
let _e1805 = ((_e1797.xyz - _e635) + (((_e1787 * _e1800) * _e1802) * 0.95f));
let _e1806 = rd_1;
let _e1807 = dot(_e1795, _e1806);
let _e1817 = clamp((((_e1807 * dot(_e1806, _e1805)) - dot(_e1795, _e1805)) / max((dot(_e1795, _e1795) - (_e1807 * _e1807)), 0.0001f)), 0f, 1f);
let _e1819 = (_e1805 + (_e1795 * _e1817));
let _e1820 = dot(_e1819, _e1806);
let _e1821 = ouC[3i][3u];
let _e1825 = ((0.024f * _e1821) * select(1f, 2f, (_e1817 < 0.12f)));
let _e1828 = length((_e1819 - (_e1806 * _e1820)));
let _e1833 = ouSky;
let _e1834 = ouSun;
let _e1838 = ouPx;
param_164 = _e1828;
param_165 = _e1825;
param_166 = (_e1820 * _e1838);
let _e1840 = ouIn_f((&param_164), (&param_165), (&param_166));
let _e1841 = ro[1u];
let _e1842 = rd_1[1u];
param_167 = 0.02f;
param_168 = 0.06f;
param_169 = (_e1841 + (_e1842 * _e1820));
let _e1845 = ouStep_f((&param_167), (&param_168), (&param_169));
let _e1847 = ouC[3i];
let _e1853 = ouI;
if (_e1853 < 3i) {
let _e1855 = ouCov;
phi_6768_ = (1f - _e1855);
} else {
phi_6768_ = 1f;
}
let _e1858 = phi_6768_;
return mix(mix(_e1752, mix(_e1755, _e906, vec3((0.5f * (1f - exp(-(_e1759)))))), vec3(_e1783)), (mix(vec3<f32>(0.42f, 0.28f, 0.13f), vec3<f32>(0.12f, 0.07f, 0.03f), vec3(clamp((_e1828 / _e1825), 0f, 1f))) * (_e1833 + (_e1834 * 0.25f))), vec3((((_e1840 * _e1845) * step(0f, dot((_e1847.xyz - _e635), _e1787))) * _e1858)));
}
fn ouSet_f() {
var lv: vec4<f32>;
var u_1: vec4<f32>;
var n_2: vec3<f32>;
var param_170: f32;
var param_171: f32;
var param_172: f32;
var param_173: f32;
var param_174: f32;
var phi_6601_: i32;
var phi_6602_: f32;
let _e485 = given.uDrone;
let _e487 = given.uPhrase;
let _e489 = given.uPad;
let _e491 = given.uTexture;
lv = vec4<f32>(_e485, _e487, _e489, _e491);
let _e494 = given.uCue;
let _e499 = given.uHits;
let _e502 = ((4f * _e499) * (1f - _e499));
let _e505 = given.uOwn[2i];
phi_6601_ = 0i;
loop {
let _e507 = phi_6601_;
if (_e507 < 9i) {
let _e510 = table_0[_e507];
u_1 = _e510;
let _e512 = table_1[_e507];
n_2 = _e512.xyz;
let _e514 = f32(_e507);
let _e518 = select(0f, 1f, (_e507 == select(2i, 3i, (_e505 < -0.7f))));
let _e520 = u_1[3u];
let _e522 = u_1[3u];
param_170 = (_e520 - 1f);
param_171 = (_e522 - 0.5f);
param_172 = _e505;
let _e524 = ouStep_f((&param_170), (&param_171), (&param_172));
let _e526 = u_1[2u];
let _e536 = lv[(_e507 - (i32(floor((f32(_e507) / f32(4i)))) * 4i))];
let _e537 = ouG;
let _e545 = (_e507 == 3i);
if _e545 {
phi_6602_ = (0.5f * min(_e505, 0f));
} else {
phi_6602_ = 0f;
}
let _e549 = phi_6602_;
let _e551 = ((_e526 * _e524) * (((1f + (0.16f * clamp((_e536 * _e537), 0f, 1f))) + (0.2f * max(_e505, 0f))) - _e549));
if _e545 {
param_173 = (-2.1f * min(_e505, 0f));
let _e554 = rot_f((&param_173));
let _e555 = n_2;
let _e557 = (_e554 * _e555.xz);
n_2[0u] = _e557.x;
n_2[2u] = _e557.y;
}
let _e563 = given.uTime;
let _e567 = sin(((_e563 * 0.36f) + (_e514 * 2.3f)));
let _e568 = (0.03f * _e567);
let _e570 = n_2[0u];
n_2[0u] = (_e570 + _e568);
let _e583 = n_2[1u];
n_2[1u] = (_e583 + ((((0.02f + (0.03f * _e518)) * _e567) + ((((4f * _e494) * (1f - _e494)) * 0.2f) * (1f + _e567))) + ((0.45f * _e518) * _e502)));
let _e585 = n_2;
let _e586 = normalize(_e585);
n_2 = _e586;
ouAx[_e507] = _e586;
let _e589 = u_1[0u];
let _e590 = n_2[1u];
let _e591 = n_2[1u];
let _e600 = u_1[1u];
ouC[_e507] = vec4<f32>(_e589, ((_e551 * sqrt((1f - (_e590 * _e591)))) + ((0.16f * _e518) * _e502)), _e600, select(0f, _e551, (_e551 > 0.03f)));
let _e607 = given.uOwn[7i];
if (_e607 < 0f) {
let _e610 = n_2[1u];
let _e611 = n_2[1u];
let _e620 = ouC[_e507][1u];
ouC[_e507][1u] = (_e620 + ((_e607 * _e551) * ((0.34f * sqrt((1f - (_e610 * _e611)))) - _e568)));
}
if (_e607 > 0f) {
let _e623 = u_1[0u];
param_174 = (_e514 + 2f);
let _e628 = hash11_f((&param_174));
let _e648 = ouC[_e507];
let _e650 = (_e648.xyz + ((vec3<f32>(((0.6f * select(1f, -1f, (_e623 < 0f))) * _e628), (-0.4f + (1.7f * fract(((_e514 * 0.618f) + 0.15f)))), (_e514 * 0.3f)) + (vec3<f32>(sin(((_e563 * 0.11f) + _e514)), sin(((_e563 * 0.17f) + (_e514 * 2f))), 0f) * 0.22f)) * _e607));
ouC[_e507][0u] = _e650.x;
ouC[_e507][1u] = _e650.y;
ouC[_e507][2u] = _e650.z;
if (_e507 == 0i) {
let _e662 = ouC[_e507];
let _e664 = (_e662.xyz + (vec3<f32>(-0.2f, 0.5f, 0.6f) * _e607));
ouC[_e507][0u] = _e664.x;
ouC[_e507][1u] = _e664.y;
ouC[_e507][2u] = _e664.z;
}
}
continue;
} else {
break;
}
continuing {
phi_6601_ = (_e507 + 1i);
}
}
return;
}
fn screenOf_f(light: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e475 = (*light);
(*light) = max(_e475, vec3<f32>(0f, 0f, 0f));
let _e477 = (*light);
let _e478 = (*light);
let _e482 = (*light);
(*light) = ((_e477 * (vec3<f32>(1f, 1f, 1f) + (_e478 * 0.18f))) / (vec3<f32>(1f, 1f, 1f) + _e482));
let _e485 = (*light);
return pow(_e485, vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn ouWheel_f(i_1: ptr<function, i32>, wh: ptr<function, vec4<f32>>, q_3: ptr<function, vec2<f32>>, R: ptr<function, f32>, o: ptr<function, vec2<f32>>, px_1: ptr<function, f32>, ang: ptr<function, f32>, sq: ptr<function, vec2<f32>>, c_7: ptr<function, vec3<f32>>, light_1: ptr<function, vec3<f32>>) {
var param_175: f32;
var param_176: vec2<f32>;
var param_177: vec2<f32>;
var param_178: f32;
var param_179: f32;
var param_180: f32;
var param_181: f32;
var param_182: f32;
var param_183: f32;
var at_1: vec2<f32>;
var param_184: vec2<f32>;
var sh_1: vec2<f32>;
var param_185: vec2<f32>;
var param_186: vec2<f32>;
var param_187: f32;
var param_188: vec2<f32>;
var param_189: vec3<f32>;
var param_190: f32;
var param_191: vec4<f32>;
var param_192: vec3<f32>;
var param_193: f32;
var param_194: f32;
var param_195: f32;
var param_196: f32;
var param_197: f32;
var param_198: f32;
var param_199: f32;
var e: vec3<f32>;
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
var param_213: f32;
var param_214: f32;
var q2_: vec2<f32>;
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
var param_228: f32;
var param_229: f32;
var param_230: f32;
var param_231: f32;
var phi_6791_: f32;
var phi_6792_: f32;
var phi_6793_: f32;
var phi_6819_: f32;
var phi_6794_: f32;
var phi_6795_: f32;
var phi_6796_: f32;
var phi_6797_: f32;
var phi_6805_: vec3<f32>;
var phi_6808_: f32;
var phi_6809_: f32;
var phi_6827_: f32;
var phi_6833_: f32;
var phi_6831_: f32;
var phi_6828_: i32;
var phi_6829_: f32;
var local_28: f32;
var local_29: f32;
var local_30: f32;
var phi_6834_: f32;
var phi_6836_: f32;
var local_31: f32;
var local_32: f32;
var phi_6841_: i32;
var local_33: f32;
var phi_6845_: vec3<f32>;
var phi_6846_: vec3<f32>;
var local_34: f32;
var local_35: f32;
let _e545 = (*q_3);
let _e546 = length(_e545);
let _e547 = (*R);
let _e548 = (_e546 / _e547);
let _e549 = (*px_1);
let _e550 = (*R);
let _e551 = (_e549 / _e550);
let _e552 = (*i_1);
let _e553 = f32(_e552);
if (_e548 > 1.01f) {
return;
}
let _e556 = (*q_3)[1u];
let _e558 = (*q_3)[0u];
let _e562 = (*ang);
let _e566 = given.uOwn[6i];
let _e567 = (_e566 < 0f);
if _e567 {
phi_6791_ = (1.6f * _e566);
} else {
phi_6791_ = (0.8f * _e566);
}
let _e571 = phi_6791_;
let _e577 = (((atan2(_e556, (_e558 + 0.000001f)) * 0.15915494f) + _e562) * (2f * floor(((16f * exp2(_e571)) + 0.5f))));
let _e578 = fract(_e577);
let _e579 = floor(_e577);
let _e582 = ((4f * _e578) * (1f - _e578));
let _e585 = given.uOwn[7i];
let _e586 = (_e585 > 0f);
phi_6819_ = 0f;
if _e586 {
if _e567 {
phi_6792_ = (1.6f * _e566);
} else {
phi_6792_ = (0.8f * _e566);
}
let _e590 = phi_6792_;
let _e594 = floor(((16f * exp2(_e590)) + 0.5f));
let _e597 = (_e579 + (_e594 * 4f));
if _e567 {
phi_6793_ = (1.6f * _e566);
} else {
phi_6793_ = (0.8f * _e566);
}
let _e601 = phi_6793_;
let _e606 = (2f * floor(((16f * exp2(_e601)) + 0.5f)));
param_175 = ((_e597 - (floor((_e597 / _e606)) * _e606)) + (_e553 * 37f));
let _e613 = hash11_f((&param_175));
let _e614 = (*q_3);
let _e615 = (*R);
param_176 = (((_e614 / vec2(_e615)) * vec2<f32>(9f, 9f)) + vec2((_e553 * 5f)));
let _e622 = noise_f((&param_176));
let _e623 = (*q_3);
let _e624 = (*R);
param_177 = ((_e623 / vec2(_e624)) * 31f);
let _e628 = noise_f((&param_177));
param_178 = -0.02f;
param_179 = 0.02f;
param_180 = (((((_e585 * 0.8f) - (0.75f * _e613)) - (0.3f * (_e622 + (0.4f * _e628)))) - (0.4f * (1f - _e548))) + 0.05f);
let _e640 = ouStep_f((&param_178), (&param_179), (&param_180));
param_181 = 0.12f;
param_182 = 0.2f;
param_183 = _e548;
let _e641 = ouStep_f((&param_181), (&param_182), (&param_183));
phi_6819_ = (_e640 * _e641);
}
let _e644 = phi_6819_;
let _e645 = (*R);
if _e567 {
phi_6794_ = (0.02f - (0.06f * _e566));
} else {
phi_6794_ = 0.02f;
}
let _e649 = phi_6794_;
let _e654 = (*px_1);
let _e658 = clamp((0.5f + (((_e645 * (1f - (_e649 * _e582))) - _e546) / (_e654 * 1.4f))), 0f, 1f);
if _e567 {
phi_6795_ = (1.6f * _e566);
} else {
phi_6795_ = (0.8f * _e566);
}
let _e663 = phi_6795_;
let _e670 = (*ang);
let _e672 = ((((_e579 + 0.5f) / (2f * floor(((16f * exp2(_e663)) + 0.5f)))) - _e670) * 6.2831855f);
let _e673 = (*wh);
let _e677 = (*R);
at_1 = (_e673.xy + (vec2<f32>(cos(_e672), sin(_e672)) * ((0.25f + (0.75f * _e548)) * _e677)));
let _e685 = at_1[0u];
let _e689 = at_1[1u];
param_184 = vec2<f32>((0.5f + (_e685 * 0.5555556f)), (0.5f - _e689));
let _e692 = piece_f((&param_184));
let _e704 = given.uBands[i32(clamp((_e579 - (floor((_e579 / 16f)) * 16f)), 0f, 15f))];
let _e705 = ouG;
let _e707 = ((_e704 * _e705) * _e582);
let _e708 = (*light_1);
let _e709 = dot(_e708, vec3<f32>(0.33f, 0.33f, 0.33f));
let _e710 = (*q_3);
let _e714 = ((_e710 * 2.2f) + vec2((_e553 * 3.1f)));
param_185 = (_e714 * 3f);
let _e716 = noise_f((&param_185));
param_186 = (_e714 * vec2<f32>(9f, 31f));
let _e718 = noise_f((&param_186));
param_187 = 1.1f;
let _e719 = rot_f((&param_187));
param_188 = ((_e719 * _e714) * vec2<f32>(11f, 37f));
let _e722 = noise_f((&param_188));
param_189 = vec3<f32>(_e716, _e718, _e722);
let _e724 = ouSheet_f((&param_189));
sh_1 = _e724;
let _e726 = (*wh)[3u];
param_190 = _e726;
param_191 = (_e692 * (0.55f + (0.45f * _e548)));
let _e727 = ouTint_f((&param_190), (&param_191));
if _e567 {
phi_6796_ = (1.6f * _e566);
} else {
phi_6796_ = (0.8f * _e566);
}
let _e731 = phi_6796_;
let _e735 = floor(((16f * exp2(_e731)) + 0.5f));
let _e738 = (_e579 + (_e735 * 4f));
if _e567 {
phi_6797_ = (1.6f * _e566);
} else {
phi_6797_ = (0.8f * _e566);
}
let _e742 = phi_6797_;
let _e747 = (2f * floor(((16f * exp2(_e742)) + 0.5f)));
param_192 = _e727;
param_193 = (_e738 - (floor((_e738 / _e747)) * _e747));
param_194 = _e548;
param_195 = _e551;
let _e752 = ouMake_f((&param_192), (&param_193), (&param_194), (&param_195));
let _e754 = sh_1[0u];
let _e755 = (_e752 * _e754);
let _e756 = (*light_1);
param_196 = (0.93f - _e551);
param_197 = (0.93f + _e551);
param_198 = _e548;
let _e761 = ouStep_f((&param_196), (&param_197), (&param_198));
let _e765 = (_e755 * mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(0.8f, 0.4f, 0.26f), vec3((0.75f * _e761))));
let _e766 = (*light_1);
let _e770 = sh_1[1u];
let _e774 = ouPad;
let _e785 = ((((_e766 * pow(_e765, vec3<f32>(1.5f, 1.5f, 1.5f))) * (0.9f + (0.4f * _e770))) * ((1f + (0.5f * _e774)) + (0.9f * _e707))) * ((0.86f + (0.2f * _e582)) + (0.1f * (_e578 - 0.5f))));
let _e786 = (*i_1);
let _e789 = given.uOwn[2i];
phi_6805_ = _e785;
if (_e786 == select(1i, 0i, (_e789 < -0.7f))) {
let _e794 = given.uHits;
let _e796 = ouG;
param_199 = (((_e548 - 1f) + (0.55f * _e794)) * 6.6666665f);
let _e802 = ouBell_f((&param_199));
phi_6805_ = (_e785 * (1f + (((2.2f * _e794) * _e796) * _e802)));
}
let _e807 = phi_6805_;
let _e815 = ouNt;
let _e824 = ouPad;
let _e830 = ouSky;
let _e835 = (*q_3);
let _e838 = (_e835 / vec2(max(_e546, 0.0001f)));
e = vec3<f32>(_e838.x, _e838.y, 0f);
if (_e578 < 0.5f) {
phi_6808_ = _e578;
} else {
phi_6808_ = (_e578 - 1f);
}
let _e845 = phi_6808_;
if _e567 {
phi_6809_ = (1.6f * _e566);
} else {
phi_6809_ = (0.8f * _e566);
}
let _e851 = phi_6809_;
let _e857 = (((_e845 * 6.2831855f) * _e546) / (2f * floor(((16f * exp2(_e851)) + 0.5f))));
let _e858 = (*R);
let _e861 = (_e858 * (0.007f + (0.005f * _e548)));
let _e863 = e[1u];
let _e866 = e[0u];
let _e868 = (*sq);
let _e869 = (*q_3);
let _e873 = select(-1f, 1f, (dot(vec2<f32>(-(_e863), _e866), (_e868 - _e869)) > 0f));
param_200 = 0.1f;
param_201 = 1f;
param_202 = ((_e873 * _e857) / _e861);
let _e879 = ouStep_f((&param_200), (&param_201), (&param_202));
let _e883 = ouNt;
let _e889 = abs(_e857);
param_203 = _e889;
param_204 = _e861;
let _e897 = (*px_1);
param_205 = _e897;
let _e898 = ouIn_f((&param_203), (&param_204), (&param_205));
let _e907 = abs((_e548 - 0.972f));
param_206 = _e907;
param_207 = 0.002f;
param_208 = _e551;
let _e908 = ouIn_f((&param_206), (&param_207), (&param_208));
phi_6827_ = _e658;
if _e586 {
param_209 = _e889;
param_210 = (_e861 * 0.8f);
let _e914 = (*px_1);
param_211 = _e914;
let _e915 = ouIn_f((&param_209), (&param_210), (&param_211));
param_212 = _e907;
param_213 = 0.003f;
param_214 = _e551;
let _e916 = ouIn_f((&param_212), (&param_213), (&param_214));
phi_6827_ = (_e658 * max((1f - _e644), max(_e915, _e916)));
}
let _e921 = phi_6827_;
let _e922 = (*c_7);
let _e923 = vec3(_e921);
(*c_7) = mix(_e922, mix(mix((((_e807 / vec3((1f + (0.2f * dot(_e807, vec3<f32>(0.33f, 0.33f, 0.33f)))))) + ((((((_e765 * _e765) * vec3<f32>(1.5f, 0.8f, 0.3f)) * _e815) * (0.2f + (1.3f * exp(((-(_e548) * _e548) * 3f))))) * ((1f + (0.4f * _e824)) + (0.5f * _e707))) + ((_e830 * _e765) * 0.16f))) * (1f - (0.3f * exp((-(_e889) / (_e861 * 1.6f)))))), ((vec3<f32>(0.4f, 0.23f, 0.1f) * ((0.16f + (0.16f * _e709)) + ((0.75f * _e709) * _e879))) + ((vec3<f32>(0.6f, 0.184f, 0.030000001f) * _e883) * exp((_e548 * -2f)))), vec3((_e898 * (1f - (0.25f * _e548))))), (vec3<f32>(0.25f, 0.06f, 0.03f) * (0.3f + _e709)), vec3((0.7f * _e908))), _e923);
let _e925 = (*light_1);
(*light_1) = mix(_e925, ((_e756 * _e755) * 0.5f), _e923);
let _e927 = (*R);
let _e928 = (0.075f * _e927);
let _e929 = (*R);
let _e930 = (0.58f * _e929);
let _e931 = (*q_3);
q2_ = _e931;
phi_6833_ = _e546;
phi_6831_ = 0f;
phi_6828_ = 0i;
loop {
let _e933 = phi_6833_;
let _e935 = phi_6831_;
let _e937 = phi_6828_;
local_28 = _e935;
local_29 = _e935;
local_30 = _e933;
local_31 = _e935;
local_32 = _e935;
local_33 = _e935;
if (_e937 < 2i) {
let _e939 = (*q_3);
let _e940 = (*o);
let _e943 = (_e939 - (_e940 * (1f - _e935)));
q2_ = _e943;
let _e944 = length(_e943);
local_34 = _e944;
local_35 = clamp(((_e944 - _e928) / (_e930 - _e928)), 0f, 1f);
continue;
} else {
break;
}
continuing {
let _e1147 = local_34;
phi_6833_ = _e1147;
let _e1150 = local_35;
phi_6831_ = _e1150;
phi_6828_ = (_e937 + 1i);
}
}
let _e951 = q2_[1u];
let _e953 = q2_[0u];
let _e957 = (*ang);
if _e567 {
phi_6829_ = (1.6f * _e566);
} else {
phi_6829_ = (0.8f * _e566);
}
let _e962 = phi_6829_;
let _e968 = (((atan2(_e951, (_e953 + 0.000001f)) * 0.15915494f) + _e957) * (2f * floor(((16f * exp2(_e962)) + 0.5f))));
let _e969 = fract(_e968);
let _e971 = local_28;
if (_e971 < 1f) {
let _e974 = local_29;
let _e975 = step(0.001f, _e974);
let _e977 = local_30;
if _e567 {
phi_6834_ = (1.6f * _e566);
} else {
phi_6834_ = (0.8f * _e566);
}
let _e982 = phi_6834_;
let _e988 = ((6.2831855f * _e977) / (2f * floor(((16f * exp2(_e982)) + 0.5f))));
if (_e969 < 0.5f) {
phi_6836_ = _e969;
} else {
phi_6836_ = (_e969 - 1f);
}
let _e992 = phi_6836_;
let _e993 = (_e992 * _e988);
let _e994 = (*R);
let _e997 = local_31;
let _e1000 = ((_e994 * 0.0085f) * (1.15f - (0.3f * _e997)));
param_215 = 0f;
param_216 = 1f;
param_217 = ((_e873 * _e993) / _e1000);
let _e1006 = ouStep_f((&param_215), (&param_216), (&param_217));
param_218 = (floor((_e968 + 0.5f)) + 5f);
let _e1012 = hash11_f((&param_218));
let _e1016 = ouNt;
let _e1019 = local_32;
let _e1020 = (1f - _e1019);
let _e1025 = (*c_7);
param_219 = abs(_e993);
param_220 = _e1000;
let _e1031 = (*px_1);
param_221 = _e1031;
let _e1032 = ouIn_f((&param_219), (&param_220), (&param_221));
(*c_7) = mix((_e1025 * (1f - ((0.35f * _e1020) * _e975))), (vec3<f32>(0.4f, 0.23f, 0.1f) * (vec3((((0.12f + (0.12f * _e709)) + ((0.42f * _e709) * _e1006)) * (0.8f + (0.4f * _e1012)))) + ((vec3<f32>(1.5f, 0.8f, 0.3f) * _e1016) * _e1020))), vec3((_e1032 * _e975)));
phi_6841_ = 0i;
loop {
let _e1037 = phi_6841_;
if (_e1037 < 4i) {
let _e1039 = f32(_e1037);
let _e1044 = (_e1039 - (floor((_e1039 / 2f)) * 2f));
let _e1052 = (_e930 - _e928);
let _e1054 = ((0.09f * _e1052) / _e988);
let _e1056 = local_33;
let _e1068 = ((abs((((_e1056 - 0.3f) - (0.17f * _e1039)) - (0.09f * (abs(((fract((0.5f * (_e968 + _e1044))) * 2f) - 1f)) - 0.5f)))) * _e1052) / sqrt((1f + (_e1054 * _e1054))));
let _e1069 = ouKey;
let _e1071 = (0.0021f + (0.0012f * _e1069));
if (_e1037 == 0i) {
phi_6846_ = vec3<f32>(0.9f, 0.1f, 0.05f);
} else {
if (_e1037 == 1i) {
phi_6845_ = vec3<f32>(0.95f, 0.85f, 0.6f);
} else {
phi_6845_ = select(vec3<f32>(0.8f, 0.1f, 0.35f), vec3<f32>(0.04f, 0.45f, 0.3f), vec3((_e1037 == 2i)));
}
let _e1078 = phi_6845_;
phi_6846_ = _e1078;
}
let _e1080 = phi_6846_;
let _e1083 = given.uKind[_e1037];
let _e1085 = (*c_7);
param_222 = (_e1068 / (_e1071 * 2.6f));
let _e1088 = ouBell_f((&param_222));
let _e1094 = ouKey;
let _e1097 = ouNt;
param_223 = _e1068;
param_224 = _e1071;
let _e1101 = (*px_1);
param_225 = _e1101;
let _e1102 = ouIn_f((&param_223), (&param_224), (&param_225));
(*c_7) = mix((_e1085 * (1f - (0.25f * _e1088))), (mix(_e1080, _e1083, vec3<f32>(0.15f, 0.15f, 0.15f)) * (((0.3f + (0.35f * _e709)) + (1.6f * _e1094)) + (0.5f * _e1097))), vec3(_e1102));
continue;
} else {
break;
}
continuing {
phi_6841_ = (_e1037 + 1i);
}
}
}
let _e1106 = (*q_3);
let _e1107 = (*o);
let _e1109 = length((_e1106 - _e1107));
let _e1110 = (*R);
param_226 = (_e1109 + ((0.003f * _e1110) * cos((6.2831855f * _e968))));
param_227 = _e928;
let _e1116 = (*px_1);
param_228 = _e1116;
let _e1117 = ouIn_f((&param_226), (&param_227), (&param_228));
let _e1120 = ouNt;
let _e1124 = (*c_7);
param_229 = (_e927 * 0.04125f);
param_230 = (_e927 * 0.045f);
param_231 = _e1109;
let _e1127 = ouStep_f((&param_229), (&param_230), (&param_231));
(*c_7) = mix(_e1124, ((vec3<f32>(0.2f, 0.1f, 0.04f) * ((0.25f + (0.4f * _e709)) + (0.4f * _e1120))) * (0.7f + (0.6f * _e1127))), vec3(_e1117));
return;
}
fn ouLeaves_f(p_5: ptr<function, vec2<f32>>, soft: ptr<function, f32>) -> f32 {
var param_232: f32;
var h_2: vec2<f32>;
var param_233: vec2<f32>;
var d_2: vec2<f32>;
var param_234: f32;
var param_235: f32;
var param_236: f32;
var param_237: f32;
var param_238: f32;
var param_239: vec2<f32>;
var param_240: f32;
var param_241: f32;
var param_242: f32;
var phi_6790_: f32;
var phi_6789_: i32;
var local_36: f32;
var local_37: f32;
let _e490 = given.uTime;
let _e499 = (*p_5);
let _e507 = (*p_5);
(*p_5) = (_e507 + ((vec2<f32>(sin((_e490 * 0.31f)), sin(((_e490 * 0.23f) + 1f))) * 0.02f) + (sin((vec2((_e490 * 0.17f)) + (_e499.yx * 5f))) * 0.012f)));
phi_6790_ = 1f;
phi_6789_ = 0i;
loop {
let _e510 = phi_6790_;
let _e512 = phi_6789_;
local_36 = _e510;
if (_e512 < 2i) {
let _e514 = f32(_e512);
param_232 = (0.5f + (1.3f * _e514));
let _e517 = rot_f((&param_232));
let _e518 = (*p_5);
let _e525 = (((_e517 * _e518) * (4.6f + (1.1f * _e514))) + vec2((7f * _e514)));
let _e526 = floor(_e525);
param_233 = (_e526 + vec2<f32>(3f, 3f));
let _e528 = hash22_f((&param_233));
h_2 = _e528;
let _e530 = h_2[0u];
let _e533 = h_2[1u];
let _e537 = h_2[0u];
param_234 = ((_e530 * 2f) + (0.2f * sin(((_e490 * (0.5f + (0.3f * _e533))) + (_e537 * 20f)))));
let _e543 = rot_f((&param_234));
d_2 = (_e543 * (((_e525 - _e526) - vec2<f32>(0.5f, 0.5f)) - ((_e528 - vec2<f32>(0.5f, 0.5f)) * 0.1f)));
let _e550 = (*soft);
let _e553 = d_2[1u];
let _e556 = d_2[0u];
param_235 = (_e556 * 2.3255813f);
let _e558 = ouSq_f((&param_235));
let _e562 = (*soft);
param_236 = _e562;
param_237 = -(_e550);
param_238 = (abs(_e553) - (0.16f * (1f - _e558)));
let _e563 = ouStep_f((&param_236), (&param_237), (&param_238));
let _e565 = (*p_5);
param_239 = ((_e565 * 1.9f) + vec2<f32>((2f + (3f * _e514)), 0f));
let _e571 = noise_f((&param_239));
param_240 = 0.3f;
param_241 = 0.45f;
param_242 = _e571;
let _e572 = ouStep_f((&param_240), (&param_241), (&param_242));
local_37 = (_e510 * (1f - ((0.75f * _e563) * _e572)));
continue;
} else {
break;
}
continuing {
let _e581 = local_37;
phi_6790_ = _e581;
phi_6789_ = (_e512 + 1i);
}
}
let _e578 = local_36;
return _e578;
}
fn ouWheels_f(p_6: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_243: f32;
var param_244: f32;
var param_245: f32;
var param_246: vec2<f32>;
var param_247: f32;
var param_248: vec2<f32>;
var param_249: f32;
var param_250: f32;
var param_251: f32;
var h_3: vec2<f32>;
var param_252: vec2<f32>;
var param_253: f32;
var param_254: f32;
var param_255: f32;
var param_256: vec2<f32>;
var param_257: f32;
var param_258: f32;
var param_259: f32;
var param_260: f32;
var param_261: f32;
var param_262: f32;
var param_263: f32;
var param_264: f32;
var pl: vec2<f32>;
var g2_: vec2<f32>;
var ic: vec2<f32>;
var hh: vec2<f32>;
var param_265: vec2<f32>;
var q_4: vec2<f32>;
var param_266: f32;
var param_267: f32;
var param_268: f32;
var ctr: vec2<f32>;
var param_269: i32;
var param_270: vec4<f32>;
var param_271: vec2<f32>;
var param_272: f32;
var param_273: vec2<f32>;
var param_274: f32;
var param_275: f32;
var param_276: vec2<f32>;
var param_277: vec3<f32>;
var param_278: vec3<f32>;
var wh_1: vec4<f32>;
var param_279: f32;
var param_280: f32;
var param_281: f32;
var dn: vec2<f32>;
var param_282: f32;
var param_283: f32;
var param_284: i32;
var param_285: vec4<f32>;
var param_286: vec2<f32>;
var param_287: f32;
var param_288: vec2<f32>;
var param_289: f32;
var param_290: f32;
var param_291: vec2<f32>;
var param_292: vec3<f32>;
var param_293: vec3<f32>;
var param_294: f32;
var param_295: f32;
var param_296: f32;
var param_297: f32;
var param_298: f32;
var param_299: f32;
var param_300: f32;
var phi_6876_: vec3<f32>;
var phi_6869_: vec3<f32>;
var phi_6853_: i32;
var phi_5456_: bool;
var phi_6891_: vec3<f32>;
var phi_6884_: vec3<f32>;
var phi_6888_: vec3<f32>;
var phi_6875_: vec3<f32>;
var phi_6868_: vec3<f32>;
var phi_6874_: vec3<f32>;
var phi_6867_: vec3<f32>;
var phi_6854_: i32;
var phi_6855_: vec4<f32>;
var phi_6857_: f32;
var phi_6859_: vec2<f32>;
var phi_6861_: f32;
var phi_6892_: vec3<f32>;
var phi_6889_: vec3<f32>;
var local_38: vec3<f32>;
var local_39: vec3<f32>;
var local_40: vec3<f32>;
var local_41: vec3<f32>;
var local_42: vec3<f32>;
let _e544 = given.uRes[0u];
let _e547 = given.uRes[1u];
param_243 = 0.4f;
param_244 = 1.2f;
param_245 = (_e544 / _e547);
let _e549 = ouStep_f((&param_243), (&param_244), (&param_245));
let _e552 = given.uOwn[3i];
let _e556 = given.uSpace;
let _e560 = ((exp2(-(_e552)) * mix(0.96f, 1.05f, _e556)) * mix(1.25f, 1f, _e549));
let _e561 = (*p_6);
(*p_6) = (((_e561 - (vec2<f32>(-0.14f, 0.02f) * _e549)) * _e560) + vec2<f32>(-0.14f, 0.02f));
let _e566 = (_e560 / _e547);
let _e568 = given.uLoop;
let _e569 = (6.2831855f * _e568);
let _e571 = given.uCue;
let _e572 = (4f * _e571);
let _e574 = (_e572 * (1f - _e571));
let _e576 = given.uDrone;
let _e577 = ouG;
let _e588 = (vec2<f32>(-0.17f, (0.17f - (0.07f * clamp((_e576 * _e577), 0f, 1f)))) + (vec2<f32>(sin(_e569), (0.6f * cos(_e569))) * 0.07f));
let _e589 = (*p_6);
let _e591 = length((_e589 - _e588));
let _e592 = (*p_6);
let _e595 = given.uTime;
let _e600 = ((_e592 * vec2<f32>(2.2f, 3.4f)) + vec2<f32>((0.3f * sin((_e595 * 0.01f))), 2f));
param_246 = _e600;
let _e601 = noise_f((&param_246));
param_247 = 0.5f;
let _e602 = rot_f((&param_247));
param_248 = ((_e602 * _e600) * 2.7f);
let _e605 = noise_f((&param_248));
param_249 = 0.35f;
param_250 = 0.85f;
param_251 = ((0.65f * _e601) + (0.35f * _e605));
let _e609 = ouStep_f((&param_249), (&param_250), (&param_251));
let _e611 = (*p_6)[1u];
let _e632 = ouGd;
let _e638 = ouSn;
let _e644 = ouDry;
let _e647 = (*p_6);
let _e648 = (_e647 * 34f);
let _e649 = floor(_e648);
param_252 = _e649;
let _e650 = hash22_f((&param_252));
h_3 = _e650;
let _e654 = h_3[1u];
let _e657 = h_3[0u];
param_253 = 0.1f;
param_254 = 0.02f;
param_255 = length((((_e648 - _e649) - vec2<f32>(0.2f, 0.2f)) - (_e650 * 0.6f)));
let _e665 = ouStep_f((&param_253), (&param_254), (&param_255));
let _e669 = ouNt;
let _e671 = mix(mix(mix(mix(mix((mix(vec3<f32>(0.06f, 0.25f, 0.75f), vec3<f32>(0.25f, 0.55f, 1f), vec3(clamp((0.5f - (0.6f * _e611)), 0f, 1f))) + (vec3<f32>(0.4f, 0.4f, 0.35f) * exp((_e591 * -4f)))), vec3<f32>(1.25f, 1.2f, 1.1f), vec3((0.45f * _e609))), ((vec3<f32>(1.1f, 0.6f, 0.35f) + (vec3<f32>(0.5f, 0.3f, 0.1f) * exp((_e591 * -3f)))) - vec3((0.25f * _e609))), vec3(_e632)), (vec3<f32>(0.95f, 1f, 1.08f) - vec3((0.12f * _e609))), vec3(_e638)), (vec3<f32>(1.15f, 0.72f, 0.32f) + vec3((0.2f * _e609))), vec3(_e644)), ((vec3<f32>(0.012f, 0.03f, 0.09f) + (vec3<f32>(0.02f, 0.03f, 0.06f) * _e609)) + vec3((((0.9f * _e654) * step(0.72f, _e657)) * _e665))), vec3(_e669));
let _e672 = ouSun;
let _e678 = given.uMic;
let _e689 = given.uTone;
let _e691 = (*p_6);
param_256 = _e691;
param_257 = mix(0.1f, 0.03f, _e689);
let _e692 = ouLeaves_f((&param_256), (&param_257));
let _e696 = (*p_6);
param_258 = (((dot(_e696, vec2<f32>(0.83f, 0.55f)) - 0.9f) + (1.3f * _e571)) * 3.5714285f);
let _e702 = ouBell_f((&param_258));
let _e705 = (((_e672 * ((0.22f + (0.5f * exp((_e591 * -1.7f)))) + ((1.7f + (0.5f * _e678)) * exp(((-(_e591) * _e591) * mix(30f, 18f, _e678)))))) * mix(0.25f, 1f, _e692)) * (1f + ((0.9f * _e571) * _e702)));
param_259 = 0.3f;
param_260 = 0.6f;
param_261 = ((0.75f * _e601) + (0.3f * _e605));
let _e712 = ouStep_f((&param_259), (&param_260), (&param_261));
let _e715 = ouSn;
let _e717 = mix(_e705, mix((_e705 * vec3<f32>(0.9f, 1f, 1.15f)), ((_e705 * vec3<f32>(0.22f, 0.3f, 0.42f)) + vec3<f32>(0.05f, 0.08f, 0.13f)), vec3(_e712)), vec3(_e715));
let _e720 = given.uOwn[7i];
phi_6875_ = _e717;
phi_6868_ = _e671;
if (_e720 < 0f) {
param_262 = 0.05f;
param_263 = 0.5f;
param_264 = -(_e720);
let _e723 = ouStep_f((&param_262), (&param_263), (&param_264));
let _e724 = (*p_6)[1u];
let _e726 = (0.77f + (0.64f * _e724));
let _e728 = (*p_6)[0u];
let _e729 = (*p_6)[1u];
let _e735 = (vec2<f32>(_e728, (0.64f - (0.77f * _e729))) / vec2(max(_e726, 0.2f)));
pl = _e735;
phi_6876_ = _e717;
phi_6869_ = _e671;
phi_6853_ = 0i;
loop {
let _e737 = phi_6876_;
let _e739 = phi_6869_;
let _e741 = phi_6853_;
local_41 = _e737;
local_42 = _e739;
if (_e741 < 2i) {
let _e743 = f32(_e741);
let _e744 = (_e741 == 0i);
let _e745 = select(1f, 1.75f, _e744);
let _e748 = given.uOwn[2i];
let _e750 = (0.5f - (0.12f * _e748));
let _e755 = pl[1u];
let _e758 = floor(((_e755 * _e745) / _e750));
let _e765 = (0.4f * _e743);
let _e767 = (0.45f * _e743);
g2_ = (((_e735 * _e745) / vec2(_e750)) + vec2<f32>((((0.5f * (_e758 - (floor((_e758 / 2f)) * 2f))) + 0.37f) + _e765), _e767));
let _e771 = g2_[0u];
let _e773 = g2_[1u];
ic = floor(vec2<f32>(_e771, _e773));
let _e777 = pl[0u];
let _e781 = ic[1u];
g2_[0u] = (((((_e777 * _e745) / _e750) + (0.5f * (_e781 - (floor((_e781 / 2f)) * 2f)))) + 0.37f) + _e765);
let _e790 = g2_[0u];
ic[0u] = floor(_e790);
let _e793 = ic;
param_265 = ((_e793 + vec2((7f * _e743))) + vec2<f32>(40f, 40f));
let _e798 = hash22_f((&param_265));
hh = _e798;
let _e799 = g2_;
let _e800 = ic;
q_4 = (((_e799 - _e800) - vec2<f32>(0.5f, 0.5f)) * _e750);
let _e805 = q_4[1u];
let _e806 = g2_[0u];
let _e807 = ic[0u];
let _e817 = hh[0u];
let _e821 = ((_e750 * (0.37f + (0.06f * _e817))) * _e723);
param_266 = (abs((_e805 + (0.012f * cos((6.2831855f * (_e806 - _e807)))))) / (_e745 * _e726));
param_267 = 0.0016f;
param_268 = _e566;
let _e825 = ouIn_f((&param_266), (&param_267), (&param_268));
let _e830 = mix(_e739, (vec3<f32>(0.03f, 0.025f, 0.02f) + (_e671 * 0.1f)), vec3((((_e723 * 0.8f) * _e825) * select(1f, 0.5f, _e744))));
let _e833 = hh[0u];
let _e839 = hh[1u];
let _e854 = q_4;
let _e855 = (_e854 + ((vec2<f32>(sin(((_e595 * 0.23f) + (_e833 * 20f))), cos(((_e595 * 0.19f) + (_e839 * 20f)))) * (0.03f * _e750)) + (sin(((_e798 * 20f) + vec2((5f * _e571)))) * ((0.05f * _e750) * _e574))));
q_4 = _e855;
let _e856 = ic;
let _e858 = ic[1u];
ctr = ((((_e856 + vec2<f32>(0.5f, 0.5f)) - vec2<f32>((((0.5f * (_e858 - (floor((_e858 / 2f)) * 2f))) + 0.37f) + _e765), _e767)) * _e750) / vec2(_e745));
let _e872 = ctr[1u];
let _e877 = ctr[0u];
let _e878 = ctr[1u];
ctr = (vec2<f32>(_e877, (0.64f - (0.77f * _e878))) / vec2(max((0.77f + (0.64f * _e872)), 0.2f)));
let _e887 = given.uOwn[5i];
let _e891 = ((_e798 - vec2<f32>(0.5f, 0.5f)) * (0.22f + (0.25f * max(_e887, 0f))));
phi_6891_ = _e737;
phi_6884_ = _e830;
if (_e821 > 0.02f) {
let _e894 = (_e741 == 1i);
phi_5456_ = _e894;
if _e894 {
let _e895 = hh[0u];
phi_5456_ = (_e895 > 0.7f);
}
let _e898 = phi_5456_;
let _e900 = ctr;
let _e901 = hh[1u];
let _e904 = hh[0u];
let _e910 = q_4;
let _e924 = hh[0u];
let _e926 = hh[1u];
let _e932 = (*p_6);
param_269 = select(3i, 1i, _e898);
param_270 = vec4<f32>(_e900.x, _e900.y, _e821, (floor((_e901 * 4f)) + (0.3f * _e904)));
param_271 = (_e910 / vec2(max((1f - ((dot(_e855, _e891) / _e821) * 0.5f)), 0.4f)));
param_272 = _e821;
param_273 = (((_e891 + vec2<f32>(0f, -0.16f)) * _e821) * 0.45f);
param_274 = (((_e566 * _e745) / (_e726 * _e726)) * 0.8f);
param_275 = (_e924 + (0.03f * sin(((_e595 * 0.1f) + (_e926 * 9f)))));
param_276 = ((_e588 - _e932) + _e910);
param_277 = _e830;
param_278 = _e737;
ouWheel_f((&param_269), (&param_270), (&param_271), (&param_272), (&param_273), (&param_274), (&param_275), (&param_276), (&param_277), (&param_278));
let _e935 = param_277;
let _e936 = param_278;
phi_6891_ = _e936;
phi_6884_ = _e935;
}
let _e938 = phi_6891_;
let _e940 = phi_6884_;
local_39 = _e938;
phi_6888_ = _e940;
if _e744 {
phi_6888_ = mix(_e940, _e671, vec3<f32>(0.28f, 0.28f, 0.28f));
}
let _e943 = phi_6888_;
local_40 = _e943;
continue;
} else {
break;
}
continuing {
let _e1137 = local_39;
phi_6876_ = _e1137;
let _e1140 = local_40;
phi_6869_ = _e1140;
phi_6853_ = (_e741 + 1i);
}
}
let _e1148 = local_41;
phi_6875_ = _e1148;
let _e1151 = local_42;
phi_6868_ = _e1151;
}
let _e946 = phi_6875_;
let _e948 = phi_6868_;
phi_6874_ = _e946;
phi_6867_ = _e948;
phi_6854_ = 2i;
loop {
let _e950 = phi_6874_;
let _e952 = phi_6867_;
let _e954 = phi_6854_;
local_38 = _e952;
if (_e954 >= 0i) {
if (_e720 <= -0.5f) {
break;
}
let _e957 = (_e954 == 0i);
if _e957 {
phi_6855_ = vec4<f32>(-0.5f, -0.15f, 0.63f, 0.95f);
} else {
phi_6855_ = select(vec4<f32>(0.37f, 0.42f, 0.41f, 0.3f), vec4<f32>(0.6f, -0.32f, 0.5f, 2f), vec4((_e954 == 1i)));
}
let _e962 = phi_6855_;
wh_1 = _e962;
let _e963 = f32(_e954);
if _e957 {
phi_6857_ = 1f;
} else {
let _e966 = given.uOwn[2i];
param_279 = -0.95f;
param_280 = -0.3f;
param_281 = (_e966 - (0.12f * _e963));
let _e969 = ouStep_f((&param_279), (&param_280), (&param_281));
phi_6857_ = _e969;
}
let _e971 = phi_6857_;
let _e973 = wh_1[2u];
let _e982 = given.uOwn[2i];
let _e988 = given.uLow;
let _e989 = ouG;
let _e994 = ((((_e973 * _e971) * (1f + (2f * min(_e720, 0f)))) * (1f + (select(0.34f, 0.12f, _e957) * max(_e982, 0f)))) * (1f + (0.03f * clamp((_e988 * _e989), 0f, 1f))));
if (_e994 < 0.02f) {
phi_6892_ = _e950;
phi_6889_ = _e952;
continue;
}
let _e997 = (_e963 * 2f);
let _e1014 = wh_1;
let _e1016 = (_e1014.xy + ((vec2<f32>(sin(((_e595 * 0.21f) + _e997)), sin(((_e595 * 0.17f) + _e963))) * 0.006f) + (vec2<f32>(sin((_e997 + (5f * _e571))), cos((_e963 + _e572))) * (0.02f * _e574))));
wh_1[0u] = _e1016.x;
wh_1[1u] = _e1016.y;
if _e957 {
phi_6859_ = vec2<f32>(-0.5f, -0.8f);
} else {
phi_6859_ = select(vec2<f32>(0.75f, 0.6f), vec2<f32>(0.35f, -0.9f), vec2((_e954 == 1i)));
}
let _e1025 = phi_6859_;
let _e1026 = normalize(_e1025);
dn = _e1026;
let _e1028 = dn[1u];
let _e1031 = dn[0u];
let _e1032 = vec2<f32>(-(_e1028), _e1031);
let _e1033 = (*p_6);
let _e1034 = wh_1;
let _e1035 = _e1034.xy;
let _e1036 = (_e1033 - _e1035);
let _e1037 = (_e588 - _e1035);
let _e1039 = (0.4f - (0.5f * _e963));
param_282 = _e1039;
let _e1040 = rot_f((&param_282));
let _e1042 = dot(_e1036, (_e1040 * _e1026));
let _e1045 = given.uOwn[5i];
let _e1047 = (1f + (0.85f * _e1045));
let _e1050 = (((_e1026 * _e994) * 0.13f) * _e1047);
param_283 = _e1039;
let _e1051 = rot_f((&param_283));
if (_e954 == 2i) {
let _e1071 = given.uTravel;
let _e1076 = given.uPhrase;
phi_6861_ = ((0.12f * sin((_e1071 * 0.05f))) * _e1076);
} else {
phi_6861_ = 0f;
}
let _e1079 = phi_6861_;
param_284 = _e954;
let _e1081 = wh_1;
param_285 = _e1081;
param_286 = ((_e1036 + ((((_e1051 * _e1026) * _e1042) * 0.15f) * _e1047)) / vec2(max((1f - ((0.28f * _e1047) * _e1042)), 0.4f)));
param_287 = _e994;
param_288 = _e1050;
param_289 = _e566;
param_290 = (((0.011f * _e963) + (0.012f * sin(((_e595 * 0.05f) + _e997)))) + _e1079);
param_291 = _e1037;
param_292 = _e952;
param_293 = _e950;
ouWheel_f((&param_284), (&param_285), (&param_286), (&param_287), (&param_288), (&param_289), (&param_290), (&param_291), (&param_292), (&param_293));
let _e1082 = param_292;
let _e1083 = param_293;
let _e1084 = (_e1036 - _e1050);
let _e1085 = dot(_e1084, _e1026);
let _e1086 = dot(_e1084, _e1032);
let _e1091 = ((_e994 * 0.028f) + ((0.035f * _e971) * max(_e1085, 0f)));
param_294 = 0f;
param_295 = 1f;
param_296 = ((_e1086 / _e1091) * sign(dot(_e1037, _e1032)));
let _e1096 = ouStep_f((&param_294), (&param_295), (&param_296));
let _e1099 = ouSun;
param_297 = ((fract((((_e1085 / _e994) * 1.6f) + 0.2f)) - 0.5f) * 33.333336f);
let _e1111 = ouBell_f((&param_297));
let _e1115 = ouNt;
param_298 = abs(_e1086);
param_299 = _e1091;
param_300 = _e566;
let _e1123 = ouIn_f((&param_298), (&param_299), (&param_300));
phi_6892_ = _e1083;
phi_6889_ = mix(_e1082, (((vec3<f32>(0.4f, 0.24f, 0.1f) * (0.12f + ((0.1f + (0.4f * _e1096)) * min(dot(_e1099, vec3<f32>(0.2f, 0.2f, 0.2f)), 1f)))) * (1f - (0.4f * _e1111))) + ((vec3<f32>(0.21f, 0.112f, 0.042f) * _e1115) * exp((_e1085 * -3f)))), vec3((_e1123 * step(0f, _e1085))));
continue;
} else {
break;
}
continuing {
let _e1129 = phi_6892_;
let _e1131 = phi_6889_;
phi_6874_ = _e1129;
phi_6867_ = _e1131;
phi_6854_ = (_e954 - 1i);
}
}
let _e1134 = local_38;
return _e1134;
}
fn render_f(p_7: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_301: f32;
var param_302: f32;
var param_303: f32;
var param_304: f32;
var param_305: f32;
var param_306: f32;
var param_307: f32;
var param_308: f32;
var param_309: f32;
var param_310: vec2<f32>;
var param_311: vec3<f32>;
var param_312: vec2<f32>;
var param_313: vec3<f32>;
let _e489 = given.uEnergy;
ouG = (0.35f + (1.45f * _e489));
let _e494 = given.uOwn[0i];
param_301 = 0f;
param_302 = 1f;
param_303 = -(_e494);
let _e496 = ouStep_f((&param_301), (&param_302), (&param_303));
ouNt = _e496;
ouGd = clamp(_e494, 0f, 1f);
let _e500 = given.uOwn[1i];
param_304 = 0f;
param_305 = 0.9f;
param_306 = -(_e500);
let _e502 = ouStep_f((&param_304), (&param_305), (&param_306));
ouSn = _e502;
param_307 = 0f;
param_308 = 0.9f;
param_309 = _e500;
let _e503 = ouStep_f((&param_307), (&param_308), (&param_309));
ouDry = _e503;
let _e505 = given.uTexture;
let _e506 = ouG;
ouTex = clamp((_e505 * _e506), 0f, 1f);
let _e510 = given.uPad;
let _e511 = ouG;
ouPad = clamp((_e510 * _e511), 0f, 1f);
let _e515 = given.uKeys;
let _e516 = ouG;
ouKey = clamp((_e515 * _e516), 0f, 1f);
let _e521 = given.uOwn[5i];
ouH = (0.3f * exp2((1.3f * _e521)));
let _e526 = given.uDrone;
let _e527 = ouG;
let _e531 = ouGd;
let _e533 = (mix(0.62f, 0.42f, clamp((_e526 * _e527), 0f, 1f)) - (0.1f * _e531));
let _e535 = given.uLoop;
let _e539 = (0.3f + (0.16f * sin((6.2831855f * _e535))));
let _e541 = cos(_e533);
ouL = vec3<f32>((sin(_e539) * _e541), sin(_e533), (cos(_e539) * _e541));
let _e547 = ouGd;
let _e550 = ouNt;
let _e554 = given.uLevel;
let _e558 = ouDry;
ouSun = ((mix(mix(vec3<f32>(2.9f, 2.2f, 1.3f), vec3<f32>(2.8f, 1.2f, 0.4f), vec3(_e547)), vec3<f32>(0.16f, 0.22f, 0.34f), vec3(_e550)) * (0.85f + (0.25f * _e554))) * mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(1.08f, 0.84f, 0.55f), vec3(_e558)));
let _e562 = ouGd;
let _e565 = ouNt;
ouSky = mix(mix(vec3<f32>(0.4f, 0.52f, 0.64f), vec3<f32>(0.42f, 0.34f, 0.5f), vec3(_e562)), vec3<f32>(0.045f, 0.08f, 0.17f), vec3(_e565));
let _e569 = given.uVar;
if (_e569 > 0.5f) {
let _e571 = (*p_7);
param_310 = _e571;
let _e572 = ouWheels_f((&param_310));
param_311 = _e572;
let _e573 = screenOf_f((&param_311));
return _e573;
}
ouSet_f();
let _e574 = (*p_7);
param_312 = _e574;
let _e575 = ouLawn_f((&param_312));
param_313 = _e575;
let _e576 = screenOf_f((&param_313));
return _e576;
}
fn worldStand_f(p_8: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_314: f32;
var phi_6894_: f32;
let _e478 = given.uStand[0u];
param_314 = _e478;
let _e479 = rot_f((&param_314));
let _e480 = (*p_8);
(*p_8) = (_e479 * _e480);
let _e484 = given.uBend[0u];
if (_e484 > 1.5f) {
let _e486 = (6.2831855f / _e484);
let _e487 = (*p_8);
let _e488 = length(_e487);
if (_e488 > 0.00001f) {
let _e491 = (*p_8)[1u];
let _e493 = (*p_8)[0u];
phi_6894_ = atan2(_e491, _e493);
} else {
phi_6894_ = 0f;
}
let _e496 = phi_6894_;
let _e503 = abs(((_e496 - (floor((_e496 / _e486)) * _e486)) - (3.1415927f / _e484)));
(*p_8) = (vec2<f32>(cos(_e503), sin(_e503)) * _e488);
}
let _e510 = given.uBend[1u];
let _e512 = (*p_8);
let _e513 = (*p_8);
let _e518 = (*p_8);
(*p_8) = (_e518 * max(0.2f, (1f + ((0.55f * _e510) * dot(_e512, _e513)))));
let _e522 = given.uBend[2u];
let _e525 = (*p_8)[1u];
let _e528 = given.uTime;
let _e532 = (*p_8)[1u];
let _e540 = (*p_8)[0u];
let _e545 = (*p_8)[0u];
let _e554 = (*p_8);
(*p_8) = (_e554 + (vec2<f32>((sin(((_e525 * 9f) + (_e528 * 0.53f))) + (0.6f * sin(((_e532 * 21f) - (_e528 * 0.71f))))), (sin(((_e540 * 8f) - (_e528 * 0.47f))) + (0.6f * sin(((_e545 * 19f) + (_e528 * 0.67f)))))) * (0.02f * _e522)));
let _e556 = (*p_8);
let _e559 = given.uStand[3u];
let _e563 = given.uStand;
return ((_e556 / vec2(_e559)) + _e563.yz);
}
fn main_1() {
var param_315: vec2<f32>;
var param_316: vec2<f32>;
var param_317: vec3<f32>;
var param_318: vec2<f32>;
var param_319: vec3<f32>;
var param_320: f32;
var param_321: vec3<f32>;
var param_322: vec2<f32>;
var phi_6599_: vec2<f32>;
var phi_6600_: vec3<f32>;
let _e483 = gl_FragCoord_1[0u];
let _e486 = given.uRes[1u];
let _e488 = gl_FragCoord_1[1u];
let _e490 = gl_FragCoord_1;
let _e495 = vec4<f32>(_e483, (_e486 - _e488), _e490.z, _e490.w).xy;
let _e497 = given.uRes;
let _e501 = ((_e495 - (_e497 * 0.5f)) / vec2(_e486));
let _e503 = given.uSize;
let _e506 = (_e501 / vec2((0.5f + _e503)));
let _e508 = given.uWorld;
let _e509 = (_e508 > 0.5f);
phi_6599_ = _e506;
if _e509 {
param_315 = _e506;
let _e510 = worldStand_f((&param_315));
phi_6599_ = _e510;
}
let _e512 = phi_6599_;
param_316 = _e512;
let _e513 = render_f((&param_316));
let _e514 = max(_e513, vec3<f32>(0f, 0f, 0f));
phi_6600_ = _e514;
if _e509 {
param_317 = _e514;
param_318 = _e501;
let _e515 = worldColour_f((&param_317), (&param_318));
phi_6600_ = _e515;
}
let _e517 = phi_6600_;
param_319 = _e517;
let _e519 = given.uHue;
param_320 = _e519;
let _e520 = hueShift_f((&param_319), (&param_320));
param_321 = _e520;
let _e521 = grade_f((&param_321));
let _e523 = given.uTime;
param_322 = (_e495 + vec2((fract(_e523) * 91.7f)));
let _e528 = hash21_f((&param_322));
let _e533 = clamp((_e521 + vec3(((_e528 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e533.x, _e533.y, _e533.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
