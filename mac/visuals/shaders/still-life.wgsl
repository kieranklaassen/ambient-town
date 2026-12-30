const table_0: array<f32, 5> = array<f32, 5>(0.12f, 0.09f, -0.1f, 0.12f, -0.1f);
const table_1: array<f32, 5> = array<f32, 5>(0.98f, 0.74f, 0.52f, 0.56f, 0.34f);
const table_2: array<vec2<f32>, 5> = array<vec2<f32>, 5>(vec2<f32>(0.35f, 1.7f), vec2<f32>(1.75f, -0.35f), vec2<f32>(-1.55f, -0.55f), vec2<f32>(-1.9f, 0.75f), vec2<f32>(0.35f, -1.15f));
const table_3: array<i32, 5> = array<i32, 5>(2i, 0i, 4i, 1i, 3i);
const table_4: array<i32, 5> = array<i32, 5>(0i, 1i, 3i, 2i, 4i);
const table_5: array<vec3<f32>, 4> = array<vec3<f32>, 4>(vec3<f32>(0.02f, 0.15f, 0.34f), vec3<f32>(1.75f, -0.55f, 0.36f), vec3<f32>(-1.05f, -0.5f, 0.3f), vec3<f32>(1.35f, 1.7f, 0.46f));
const table_6: array<vec3<f32>, 5> = array<vec3<f32>, 5>(vec3<f32>(0.62f, 1.1f, 0.62f), vec3<f32>(0.8f, 0.8f, 0.8f), vec3<f32>(1.1f, 0.55f, 0.75f), vec3<f32>(0.44f, 1.55f, 0.44f), vec3<f32>(0.85f, 0.85f, 0.85f));
const table_7: array<vec4<f32>, 5> = array<vec4<f32>, 5>(vec4<f32>(0.46f, 0.62f, 0.14f, 0.15f), vec4<f32>(0.4f, 0.1f, 0.46f, 0.2f), vec4<f32>(0.5f, 0.2f, 0.32f, 0.5f), vec4<f32>(0.3f, 0.85f, 0.12f, 0.13f), vec4<f32>(0.3f, 0.05f, 0.45f, 0.1f));
const table_8: array<f32, 5> = array<f32, 5>(1.6f, 1.15f, 0.72f, 2f, 1.15f);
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
var<private> fBox: vec3<f32>;
var<private> gBox: array<vec3<f32>, 5>;
var<private> fPot: vec4<f32>;
var<private> gPot: array<vec4<f32>, 5>;
var<private> fNeck: f32;
var<private> gNeck: array<f32, 5>;
var<private> gCut: f32;
var<private> fRot: mat2x2<f32>;
var<private> gFlat: f32;
var<private> gTurned: f32;
@group(0) @binding(0)
var<storage> given: U;
var<private> gShaped: bool;
var<private> gEnd: array<vec2<f32>, 5>;
var<private> gAcross: array<f32, 5>;
var<private> gB: array<vec4<f32>, 9>;
var<private> gS: array<vec4<f32>, 9>;
var<private> gA: array<vec3<f32>, 9>;
var<private> gN: i32;
var<private> gL: vec3<f32>;
var<private> gD: vec4<f32>;
var<private> gSky1_: vec3<f32>;
var<private> gUp: vec3<f32>;
var<private> gOut: vec3<f32>;
var<private> gGlow: vec3<f32>;
var<private> gWhat: i32;
var<private> gFar: f32;
var<private> gFace: vec3<f32>;
var<private> gSeen: vec4<f32>;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e394 = (*p);
(*p) = fract((_e394 * vec2<f32>(105.354f, 406.228f)));
let _e397 = (*p);
let _e398 = (*p);
let _e401 = (*p);
(*p) = (_e401 + vec2(dot(_e397, (_e398 + vec2<f32>(47.04f, 47.04f)))));
let _e405 = (*p)[0u];
let _e407 = (*p)[1u];
return fract((_e405 * _e407));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e394 = (*c);
let _e402 = (*c)[2u];
let _e406 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e394.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e406)) * _e402);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e396 = (*c_1);
let _e401 = (*c_1);
let _e407 = (*c_1)[2u];
let _e409 = (*c_1)[1u];
let _e412 = mix(vec4<f32>(_e396.z, _e396.y, -1f, 0.6666667f), vec4<f32>(_e401.y, _e401.z, 0f, -0.33333334f), vec4(step(_e407, _e409)));
q = _e412;
let _e415 = (*c_1)[0u];
let _e420 = (*c_1)[0u];
let _e425 = q[0u];
let _e426 = (*c_1)[0u];
r = mix(vec4<f32>(_e412.x, _e412.y, _e412.w, _e415), vec4<f32>(_e420, _e412.y, _e412.z, _e412.x), vec4(step(_e425, _e426)));
let _e431 = r[0u];
let _e433 = r[3u];
let _e435 = r[1u];
let _e437 = (_e431 - min(_e433, _e435));
let _e439 = r[2u];
let _e440 = r[3u];
let _e441 = r[1u];
let _e448 = r[0u];
let _e451 = r[0u];
return vec3<f32>(abs((_e439 + ((_e440 - _e441) / ((6f * _e437) + 0.000001f)))), (_e437 / (_e448 + 0.000001f)), _e451);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_5186_: bool;
let _e398 = given.uCalm;
let _e399 = (_e398 <= 0f);
phi_5186_ = _e399;
if _e399 {
let _e401 = given.uPull;
phi_5186_ = (_e401 <= 0f);
}
let _e404 = phi_5186_;
if _e404 {
let _e405 = (*c_2);
return _e405;
}
let _e406 = (*c_2);
param = _e406;
let _e407 = gradeToHsv_f((&param));
h = _e407;
let _e409 = given.uArcMid;
let _e411 = given.uArcWide;
let _e413 = h[0u];
let _e421 = h[1u];
let _e424 = h[2u];
param_1 = vec3<f32>(fract((_e409 + (_e411 * sin((6.2831855f * (_e413 - 0.32f)))))), (_e421 * 0.9f), _e424);
let _e426 = gradeToRgb_f((&param_1));
let _e427 = (*c_2);
let _e429 = given.uPull;
(*c_2) = mix(_e427, _e426, vec3(_e429));
let _e432 = (*c_2);
let _e434 = (*c_2);
(*c_2) = mix(_e434, vec3(dot(_e432, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e398));
let _e438 = min(_e398, 0.5f);
let _e439 = (*c_2);
return ((_e439 * (1f - (0.2f * _e438))) + vec3((0.024f * _e438)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e395 = (*turn);
let _e396 = (_e395 * 6.2831855f);
let _e397 = cos(_e396);
let _e398 = (*c_3);
let _e400 = (*c_3);
let _e405 = (*c_3);
return (((_e398 * _e397) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e400) * sin(_e396))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e405)) * (1f - _e397)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e394 = (*c_4);
return dot(_e394, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_5739_: f32;
var phi_5740_: vec3<f32>;
var phi_5741_: f32;
let _e398 = (*c_5);
let _e402 = given.uTouch[0u];
(*c_5) = (min(_e398, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e402)));
let _e406 = (*c_5);
let _e409 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e406, vec3((1f + (select(1.1f, 0.7f, (_e409 < 0f)) * _e409)))), vec3<f32>(0f, 0f, 0f));
let _e417 = (*c_5);
param_2 = _e417;
let _e418 = worldLight_f((&param_2));
let _e421 = given.uTouch[3u];
phi_5739_ = _e418;
if (_e421 > 0f) {
let _e423 = (*c_5);
(*c_5) = max((_e423 + vec3((_e421 * (1f - (2f * min(_e418, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e431 = (*c_5);
param_3 = _e431;
let _e432 = worldLight_f((&param_3));
phi_5739_ = _e432;
}
let _e434 = phi_5739_;
let _e436 = given.uToned;
if (_e436 > 0f) {
let _e438 = clamp(_e434, 0f, 1f);
if (_e438 < 0.5f) {
let _e442 = given.uTones[0i];
let _e445 = given.uTones[1i];
phi_5740_ = mix(_e442, _e445, vec3(smoothstep(0f, 0.5f, _e438)));
} else {
let _e451 = given.uTones[1i];
let _e454 = given.uTones[2i];
phi_5740_ = mix(_e451, _e454, vec3(smoothstep(0.5f, 1f, _e438)));
}
let _e459 = phi_5740_;
let _e460 = (*c_5);
(*c_5) = mix(_e460, _e459, vec3(_e436));
}
let _e463 = (*c_5);
param_4 = _e463;
let _e464 = worldLight_f((&param_4));
let _e466 = (*c_5);
let _e469 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e464), _e466, vec3((1f + (select(1.2f, 1f, (_e469 < 0f)) * _e469)))), vec3<f32>(0f, 0f, 0f));
let _e479 = given.uMist[3u];
if (_e479 > 0f) {
let _e482 = (*p_1)[1u];
let _e484 = clamp((0.5f + _e482), 0f, 1f);
let _e486 = given.uMistFrom;
if (_e486 < 0f) {
phi_5741_ = mix(1f, (1f - _e484), -(_e486));
} else {
phi_5741_ = mix(1f, _e484, _e486);
}
let _e493 = phi_5741_;
let _e494 = (*c_5);
let _e496 = given.uMist;
(*c_5) = mix(_e494, _e496.xyz, vec3(clamp((_e479 * mix(1f, (1.4f * _e493), abs(_e486))), 0f, 1f)));
}
let _e505 = (*c_5);
let _e507 = given.uEdge;
let _e508 = (*p_1);
return (_e505 * (1f - (_e507 * smoothstep(0.3f, 1.05f, length((_e508 * vec2<f32>(0.8f, 1.1f)))))));
}
fn rich_f(c_6: ptr<function, vec3<f32>>, k: ptr<function, f32>) -> vec3<f32> {
let _e395 = (*c_6);
let _e398 = (*c_6);
let _e399 = (*k);
return max(mix(vec3(dot(_e395, vec3<f32>(0.3f, 0.59f, 0.11f))), _e398, vec3(_e399)), vec3<f32>(0f, 0f, 0f));
}
fn screenOf_f(light: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e394 = (*light);
(*light) = max(_e394, vec3<f32>(0f, 0f, 0f));
let _e396 = (*light);
let _e397 = (*light);
let _e401 = (*light);
(*light) = ((_e396 * (vec3<f32>(1f, 1f, 1f) + (_e397 * 0.18f))) / (vec3<f32>(1f, 1f, 1f) + _e401));
let _e404 = (*light);
return pow(_e404, vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn noise_f(p_2: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_5: vec2<f32>;
var param_6: vec2<f32>;
var param_7: vec2<f32>;
var param_8: vec2<f32>;
let _e399 = (*p_2);
let _e400 = floor(_e399);
let _e401 = (*p_2);
let _e402 = fract(_e401);
f = ((_e402 * _e402) * (vec2<f32>(3f, 3f) - (_e402 * 2f)));
param_5 = _e400;
let _e407 = hash21_f((&param_5));
param_6 = (_e400 + vec2<f32>(1f, 0f));
let _e409 = hash21_f((&param_6));
let _e411 = f[0u];
param_7 = (_e400 + vec2<f32>(0f, 1f));
let _e414 = hash21_f((&param_7));
param_8 = (_e400 + vec2<f32>(1f, 1f));
let _e416 = hash21_f((&param_8));
let _e417 = f[0u];
let _e420 = f[1u];
return mix(mix(_e407, _e409, _e411), mix(_e414, _e416, _e417), _e420);
}
fn inDisc_f(q_1: ptr<function, vec2<f32>>) -> f32 {
var v: vec2<f32>;
var phi_2002_: bool;
let _e395 = (*q_1);
let _e396 = gD;
v = (_e395 - _e396.xy);
let _e401 = given.uOwn[7i];
let _e402 = (_e401 < 0f);
phi_2002_ = _e402;
if _e402 {
let _e404 = v[1u];
phi_2002_ = (_e404 < 0f);
}
let _e407 = phi_2002_;
if _e407 {
let _e410 = v[1u];
v[1u] = (_e410 * (1f + _e401));
}
let _e412 = v;
return length(_e412);
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_302_: bool;
var phi_309_: bool;
var phi_316_: bool;
let _e395 = (*uv)[0u];
let _e396 = (_e395 < 0f);
phi_302_ = _e396;
if !(_e396) {
let _e398 = (*uv)[0u];
phi_302_ = (_e398 > 1f);
}
let _e401 = phi_302_;
phi_309_ = _e401;
if !(_e401) {
let _e404 = (*uv)[1u];
phi_309_ = (_e404 < 0f);
}
let _e407 = phi_309_;
phi_316_ = _e407;
if !(_e407) {
let _e410 = (*uv)[1u];
phi_316_ = (_e410 > 1f);
}
let _e413 = phi_316_;
if _e413 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e414 = (*uv);
let _e415 = textureSample(uMapT, uMapS, _e414);
return _e415;
}
fn airAt_f(rd: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e396 = given.uOwn[4i];
let _e399 = max(-(_e396), 0f);
let _e401 = (*rd)[1u];
let _e404 = gSky1_;
let _e408 = (mix(vec3<f32>(1.9f, 1.82f, 1.7f), _e404, vec3(smoothstep(0f, 1f, clamp((_e401 * 1.6f), 0f, 1f)))) * max(_e396, 0f));
if (_e399 == 0f) {
return _e408;
}
let _e412 = given.uKind[0i];
let _e416 = given.uKind[1i];
let _e420 = given.uKind[2i];
let _e423 = given.uKind[4i];
let _e424 = mix(_e420, _e423, vec3<f32>(0.4f, 0.4f, 0.4f));
let _e426 = (*rd)[1u];
let _e427 = max(_e426, 0f);
let _e435 = (*rd)[1u];
let _e436 = max(_e435, 0f);
let _e447 = given.uLevel;
return (_e408 + (((((((_e424 * _e424) * exp((_e427 * -5f))) * 1.25f) + (((vec3<f32>(0.05f, 0.05f, 0.05f) + ((_e416 * _e416) * 0.55f)) * exp((_e436 * -2.2f))) * 0.6f)) + ((_e412 * _e412) * 0.12f)) * _e399) * (0.75f + (0.5f * _e447))));
}
fn behindAt_f(ro: ptr<function, vec3<f32>>, rd_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var param_9: vec3<f32>;
var q_2: vec3<f32>;
var param_10: vec2<f32>;
var param_11: vec3<f32>;
var param_12: f32;
var param_13: vec2<f32>;
var phi_5401_: f32;
var phi_5402_: f32;
var phi_5406_: vec3<f32>;
var phi_2221_: bool;
var phi_5407_: vec3<f32>;
let _e401 = (*rd_1);
param_9 = _e401;
let _e402 = airAt_f((&param_9));
let _e405 = given.uOwn[4i];
let _e408 = (*rd_1)[1u];
if (_e408 < -0.01f) {
let _e411 = (*ro)[1u];
let _e413 = (*rd_1)[1u];
phi_5401_ = (-(_e411) / _e413);
} else {
phi_5401_ = 10000f;
}
let _e416 = phi_5401_;
let _e418 = (*rd_1)[2u];
if (_e418 > 0.01f) {
let _e421 = gD[2u];
let _e423 = (*ro)[2u];
let _e425 = (*rd_1)[2u];
phi_5402_ = ((_e421 - _e423) / _e425);
} else {
phi_5402_ = 10000f;
}
let _e428 = phi_5402_;
let _e429 = (*ro);
let _e430 = (*rd_1);
let _e432 = (_e429 + (_e430 * _e428));
q_2 = _e432;
phi_5406_ = _e402;
if ((_e416 < 30f) && (_e416 > 0f)) {
let _e436 = (*ro);
let _e437 = (*rd_1);
let _e441 = ((_e436 + (_e437 * _e416)).xz - vec2<f32>(0.3f, 0.8f));
let _e442 = dot(_e441, _e441);
let _e453 = gL[1u];
phi_5406_ = mix(_e402, (((mix(vec3<f32>(0.21f, 0.18f, 0.19f), vec3<f32>(0.62f, 0.6f, 0.57f), vec3(max(_e405, 0f))) * mix(exp((_e442 * -0.15384616f)), 1f, (abs(_e405) * 0.9f))) * clamp(_e453, 0f, 1f)) * 2.6f), vec3(exp((_e416 * -0.08f))));
}
let _e463 = phi_5406_;
let _e466 = ((_e428 < _e416) && (_e428 > 0f));
phi_2221_ = _e466;
if _e466 {
let _e468 = q_2[1u];
phi_2221_ = (_e468 > 0f);
}
let _e471 = phi_2221_;
phi_5407_ = _e463;
if _e471 {
let _e473 = given.uLoop;
let _e475 = q_2[1u];
let _e477 = gD[1u];
let _e479 = gD[3u];
param_10 = vec2<f32>(_e473, (0.94f - (0.88f * clamp((_e475 / (_e477 + _e479)), 0f, 1f))));
let _e486 = piece_f((&param_10));
param_11 = _e486.xyz;
param_12 = 1.8f;
let _e488 = rich_f((&param_11), (&param_12));
let _e490 = given.uLevel;
let _e494 = gD[3u];
let _e496 = gD[3u];
param_13 = _e432.xy;
let _e498 = inDisc_f((&param_13));
phi_5407_ = (_e463 + ((_e488 * (0.5f + (1.3f * _e490))) * (1f - smoothstep((_e494 * 0.8f), _e496, _e498))));
}
let _e504 = phi_5407_;
return _e504;
}
fn shade_f(ro_1: ptr<function, vec3<f32>>, rd_2: ptr<function, vec3<f32>>, s: ptr<function, vec4<f32>>, k_1: ptr<function, f32>) -> f32 {
var phi_5400_: f32;
let _e397 = (*ro_1);
let _e398 = (*s);
let _e400 = (_e397 - _e398.xyz);
let _e401 = (*rd_2);
let _e402 = dot(_e400, _e401);
let _e407 = (*s)[3u];
let _e408 = (*s)[3u];
let _e410 = (((_e402 * _e402) - dot(_e400, _e400)) + (_e407 * _e408));
let _e411 = (*s)[3u];
let _e412 = (*s)[3u];
let _e417 = (*s)[3u];
let _e422 = (-(_e402) - sqrt(max(_e410, 0f)));
if (_e422 < 0f) {
phi_5400_ = 1f;
} else {
let _e424 = (*k_1);
phi_5400_ = smoothstep(0f, 1f, (((2.5f * _e424) * (sqrt(max(0f, ((_e411 * _e412) - _e410))) - _e417)) / _e422));
}
let _e430 = phi_5400_;
return _e430;
}
fn smin_f(a: ptr<function, f32>, b: ptr<function, f32>, k_2: ptr<function, f32>) -> f32 {
let _e396 = (*b);
let _e397 = (*a);
let _e400 = (*k_2);
let _e403 = clamp((0.5f + ((0.5f * (_e396 - _e397)) / _e400)), 0f, 1f);
let _e404 = (*b);
let _e405 = (*a);
let _e407 = (*k_2);
return (mix(_e404, _e405, _e403) - ((_e407 * _e403) * (1f - _e403)));
}
fn formAt_f(q_3: ptr<function, vec3<f32>>) -> f32 {
var e: vec3<f32>;
var o: vec4<f32>;
var e_1: vec2<f32>;
var param_14: f32;
var param_15: f32;
var param_16: f32;
var phi_5357_: f32;
var phi_5356_: f32;
let _e400 = gFlat;
let _e402 = (*q_3)[1u];
(*q_3)[1u] = (_e402 / _e400);
let _e404 = gCut;
if (_e404 > 0f) {
let _e406 = fRot;
let _e407 = (*q_3);
let _e409 = (_e407.xz * _e406);
(*q_3)[0u] = _e409.x;
(*q_3)[2u] = _e409.y;
let _e414 = gCut;
let _e415 = mix(1f, 0.045f, _e414);
let _e416 = (*q_3);
let _e418 = fBox;
let _e421 = (abs(_e416) - (_e418 - vec3(_e415)));
e = _e421;
let _e425 = e[0u];
let _e427 = e[1u];
let _e429 = e[2u];
phi_5356_ = ((length(max(_e421, vec3<f32>(0f, 0f, 0f))) + min(max(_e425, max(_e427, _e429)), 0f)) - _e415);
} else {
let _e435 = fPot;
o = _e435;
let _e436 = (*q_3);
let _e438 = length(_e436.xz);
let _e440 = o[0u];
let _e442 = (*q_3)[1u];
let _e445 = o[1u];
let _e447 = vec2<f32>((_e438 - _e440), (abs(_e442) - _e445));
e_1 = _e447;
let _e451 = e_1[0u];
let _e453 = e_1[1u];
let _e458 = o[2u];
let _e459 = ((length(max(_e447, vec2<f32>(0f, 0f))) + min(max(_e451, _e453), 0f)) - _e458);
let _e460 = gTurned;
phi_5357_ = _e459;
if (_e460 > 0f) {
let _e463 = o[3u];
let _e465 = (*q_3)[1u];
let _e466 = fNeck;
let _e470 = fNeck;
let _e474 = (vec2<f32>((_e438 - _e463), (abs((_e465 - (0.5f * _e466))) - (0.5f * _e470))) + vec2<f32>(0.04f, 0.04f));
e_1 = _e474;
let _e477 = e_1[0u];
let _e478 = e_1[1u];
let _e483 = gTurned;
param_14 = _e459;
param_15 = ((length(max(_e474, vec2<f32>(0f, 0f))) + min(max(_e477, _e478), 0f)) - 0.04f);
param_16 = ((0.3f * _e483) + 0.01f);
let _e486 = smin_f((&param_14), (&param_15), (&param_16));
phi_5357_ = _e486;
}
let _e488 = phi_5357_;
phi_5356_ = _e488;
}
let _e490 = phi_5356_;
let _e491 = gFlat;
return (_e490 * _e491);
}
fn rot_f(a_1: ptr<function, f32>) -> mat2x2<f32> {
let _e394 = (*a_1);
let _e395 = cos(_e394);
let _e396 = (*a_1);
let _e397 = sin(_e396);
return mat2x2<f32>(vec2<f32>(_e395, -(_e397)), vec2<f32>(_e397, _e395));
}
fn take_f(k_3: ptr<function, i32>) {
var param_17: f32;
let _e395 = (*k_3);
let _e402 = (_e395 - (i32(floor((f32(_e395) / f32(5i)))) * 5i));
let _e404 = gBox[_e402];
fBox = _e404;
let _e406 = gPot[_e402];
fPot = _e406;
let _e408 = gNeck[_e402];
fNeck = _e408;
let _e409 = gCut;
if (_e409 > 0f) {
let _e411 = gCut;
param_17 = (_e411 * (0.5f + (1.3f * f32(_e402))));
let _e416 = rot_f((&param_17));
fRot = _e416;
}
return;
}
fn formShade_f(ro_2: ptr<function, vec3<f32>>, rd_3: ptr<function, vec3<f32>>, of_: ptr<function, i32>, k_4: ptr<function, f32>) -> f32 {
var s_1: vec4<f32>;
var param_18: i32;
var param_19: vec3<f32>;
var phi_911_: bool;
var phi_5368_: f32;
var phi_5367_: f32;
var phi_5366_: i32;
var phi_5369_: f32;
var local: f32;
var local_1: f32;
let _e400 = (*of_);
let _e402 = gB[_e400];
s_1 = _e402;
let _e403 = (*ro_2);
let _e405 = (_e403 - _e402.xyz);
let _e406 = (*rd_3);
let _e408 = -(dot(_e405, _e406));
let _e410 = (_e408 * _e408);
let _e412 = (_e408 < 0f);
phi_911_ = _e412;
if _e412 {
let _e414 = s_1[3u];
phi_911_ = (_e410 > _e414);
}
let _e417 = phi_911_;
if _e417 {
return 1f;
}
let _e419 = s_1[3u];
let _e420 = sqrt(_e419);
let _e423 = (*k_4);
let _e426 = (_e420 + (max((_e408 + _e420), 0f) / (2.5f * _e423)));
if ((dot(_e405, _e405) - _e410) > (_e426 * _e426)) {
return 1f;
}
let _e429 = (*of_);
let _e431 = gS[_e429];
s_1 = _e431;
let _e432 = (*ro_2);
let _e435 = s_1[3u];
let _e438 = s_1[3u];
let _e439 = (_e408 / _e438);
let _e440 = s_1[3u];
let _e441 = (_e420 / _e440);
let _e442 = (*of_);
param_18 = _e442;
take_f((&param_18));
phi_5368_ = 1f;
phi_5367_ = max((_e439 - (_e441 * 1.1f)), 0.02f);
phi_5366_ = 0i;
loop {
let _e448 = phi_5368_;
let _e450 = phi_5367_;
let _e452 = phi_5366_;
phi_5369_ = _e448;
if (_e452 < 8i) {
let _e454 = (*rd_3);
param_19 = (((_e432 - _e431.xyz) / vec3(_e435)) + (_e454 * _e450));
let _e457 = formAt_f((&param_19));
let _e458 = (*k_4);
let _e462 = min(_e448, (((2.5f * _e458) * _e457) / _e450));
let _e464 = (_e450 + clamp(_e457, 0.08f, 0.5f));
local = _e462;
local_1 = _e464;
if ((_e462 < 0.01f) || (_e464 > (_e439 + _e441))) {
phi_5369_ = _e462;
break;
}
continue;
} else {
break;
}
continuing {
let _e475 = local;
phi_5368_ = _e475;
let _e478 = local_1;
phi_5367_ = _e478;
phi_5366_ = (_e452 + 1i);
}
}
let _e470 = phi_5369_;
return smoothstep(0f, 1f, _e470);
}
fn shadeAt_f(ro_3: ptr<function, vec3<f32>>, rd_4: ptr<function, vec3<f32>>, k_5: ptr<function, i32>) -> f32 {
var param_20: vec3<f32>;
var param_21: vec3<f32>;
var param_22: i32;
var param_23: f32;
var param_24: vec3<f32>;
var param_25: vec3<f32>;
var param_26: vec4<f32>;
var param_27: f32;
let _e404 = gShaped;
if _e404 {
let _e407 = given.uOwn[4i];
let _e411 = (*ro_3);
param_20 = _e411;
let _e412 = (*rd_4);
param_21 = _e412;
let _e413 = (*k_5);
param_22 = _e413;
param_23 = (2.4f + (2.4f * max(_e407, 0f)));
let _e414 = formShade_f((&param_20), (&param_21), (&param_22), (&param_23));
return _e414;
}
let _e415 = (*k_5);
let _e416 = (*ro_3);
param_24 = _e416;
let _e417 = (*rd_4);
param_25 = _e417;
let _e419 = gS[_e415];
param_26 = _e419;
param_27 = 2.4f;
let _e420 = shade_f((&param_24), (&param_25), (&param_26), (&param_27));
return _e420;
}
fn past_f(ro_4: ptr<function, vec3<f32>>, s_2: ptr<function, vec4<f32>>) -> bool {
var phi_1985_: bool;
var phi_1986_: bool;
let _e395 = (*s_2);
let _e397 = (*ro_4);
let _e398 = (_e395.xyz - _e397);
let _e399 = dot(_e398, _e398);
let _e400 = gL;
let _e401 = dot(_e398, _e400);
let _e403 = (*s_2)[3u];
let _e404 = gShaped;
let _e406 = (_e403 * select(1f, 1.7f, _e404));
let _e410 = (_e406 + (max((_e401 + _e406), 0f) * 0.17f));
let _e411 = (*s_2)[3u];
let _e413 = (*s_2)[3u];
let _e415 = (_e399 > ((14f * _e411) * _e413));
phi_1986_ = _e415;
if _e415 {
let _e416 = (_e401 < 0f);
phi_1985_ = _e416;
if !(_e416) {
phi_1985_ = ((_e399 - (_e401 * _e401)) > (_e410 * _e410));
}
let _e423 = phi_1985_;
phi_1986_ = _e423;
}
let _e425 = phi_1986_;
return _e425;
}
fn discLight_f(h_1: ptr<function, f32>) -> vec3<f32> {
var param_28: vec2<f32>;
var param_29: vec2<f32>;
var param_30: vec2<f32>;
var param_31: vec3<f32>;
var param_32: f32;
let _e399 = (*h_1);
let _e401 = (0.88f * clamp(_e399, 0f, 1f));
let _e404 = given.uLoop;
param_28 = vec2<f32>(_e404, (0.94f - _e401));
let _e406 = piece_f((&param_28));
param_29 = vec2<f32>(_e404, (0.85f - _e401));
let _e411 = piece_f((&param_29));
param_30 = vec2<f32>(_e404, (1.03f - _e401));
let _e417 = piece_f((&param_30));
param_31 = (((_e406.xyz * 0.4f) + (_e411.xyz * 0.3f)) + (_e417.xyz * 0.3f));
param_32 = 1.8f;
let _e421 = rich_f((&param_31), (&param_32));
let _e423 = given.uLevel;
return (_e421 * (0.5f + (1.3f * _e423)));
}
fn ballAt_f(ro_5: ptr<function, vec3<f32>>, rd_5: ptr<function, vec3<f32>>, s_3: ptr<function, vec4<f32>>) -> f32 {
var phi_5373_: f32;
let _e396 = (*ro_5);
let _e397 = (*s_3);
let _e399 = (_e396 - _e397.xyz);
let _e400 = (*rd_5);
let _e401 = dot(_e399, _e400);
let _e406 = (*s_3)[3u];
let _e407 = (*s_3)[3u];
let _e409 = (((_e401 * _e401) - dot(_e399, _e399)) + (_e406 * _e407));
if (_e409 < 0f) {
phi_5373_ = -1f;
} else {
phi_5373_ = (-(_e401) - sqrt(_e409));
}
let _e415 = phi_5373_;
return _e415;
}
fn formHit_f(ro_6: ptr<function, vec3<f32>>, rd_6: ptr<function, vec3<f32>>, k_6: ptr<function, i32>) -> f32 {
var s_4: vec4<f32>;
var param_33: i32;
var param_34: vec3<f32>;
var phi_5364_: f32;
var phi_5363_: i32;
var local_2: f32;
let _e399 = (*k_6);
let _e401 = gB[_e399];
s_4 = _e401;
let _e402 = (*ro_6);
let _e404 = (_e402 - _e401.xyz);
let _e405 = (*rd_6);
let _e406 = dot(_e404, _e405);
let _e411 = s_4[3u];
let _e412 = (((_e406 * _e406) - dot(_e404, _e404)) + _e411);
if (_e412 < 0f) {
return -1f;
}
let _e414 = (*k_6);
let _e416 = gS[_e414];
s_4 = _e416;
let _e417 = (*ro_6);
let _e420 = s_4[3u];
let _e423 = s_4[3u];
let _e425 = s_4[3u];
let _e426 = s_4[3u];
let _e429 = (*k_6);
param_33 = _e429;
take_f((&param_33));
let _e430 = sqrt((_e412 / (_e425 * _e426)));
let _e431 = -((_e406 / _e423));
phi_5364_ = max((_e431 - _e430), 0f);
phi_5363_ = 0i;
loop {
let _e436 = phi_5364_;
let _e438 = phi_5363_;
if (_e438 < 15i) {
let _e440 = (*rd_6);
param_34 = (((_e417 - _e416.xyz) / vec3(_e420)) + (_e440 * _e436));
let _e443 = formAt_f((&param_34));
if (_e443 < 0.004f) {
let _e445 = s_4[3u];
return (_e436 * _e445);
}
let _e447 = (_e436 + _e443);
local_2 = _e447;
if (_e447 > (_e431 + _e430)) {
return -1f;
}
if ((_e438 == 14i) && (_e443 < 0.03f)) {
let _e452 = s_4[3u];
return (_e447 * _e452);
}
continue;
} else {
break;
}
continuing {
let _e457 = local_2;
phi_5364_ = _e457;
phi_5363_ = (_e438 + 1i);
}
}
return -1f;
}
fn scene_f(ro_7: ptr<function, vec3<f32>>, rd_7: ptr<function, vec3<f32>>) -> vec3<f32> {
var param_35: vec3<f32>;
var param_36: vec3<f32>;
var param_37: i32;
var param_38: vec3<f32>;
var param_39: vec3<f32>;
var param_40: vec4<f32>;
var qd: vec3<f32>;
var param_41: vec2<f32>;
var param_42: f32;
var param_43: f32;
var param_44: f32;
var param_45: vec3<f32>;
var pos: vec3<f32>;
var n: vec3<f32>;
var q_4: vec3<f32>;
var param_46: i32;
var e_2: vec3<f32>;
var f_1: vec2<f32>;
var param_47: vec3<f32>;
var g: vec2<f32>;
var param_48: vec3<f32>;
var param_49: vec3<f32>;
var w: vec2<f32>;
var param_50: vec2<f32>;
var sl: vec2<f32>;
var param_51: vec2<f32>;
var param_52: vec2<f32>;
var param_53: vec3<f32>;
var param_54: vec4<f32>;
var param_55: vec3<f32>;
var param_56: vec3<f32>;
var param_57: i32;
var param_58: vec3<f32>;
var param_59: f32;
var param_60: vec3<f32>;
var param_61: f32;
var v_1: vec3<f32>;
var param_62: vec3<f32>;
var param_63: vec3<f32>;
var param_64: f32;
var param_65: vec3<f32>;
var param_66: vec3<f32>;
var param_67: vec3<f32>;
var param_68: vec2<f32>;
var param_69: vec3<f32>;
var param_70: vec4<f32>;
var param_71: vec3<f32>;
var param_72: vec3<f32>;
var param_73: i32;
var param_74: f32;
var param_75: vec3<f32>;
var param_76: f32;
var param_77: f32;
var param_78: vec3<f32>;
var param_79: f32;
var param_80: vec3<f32>;
var phi_5417_: i32;
var phi_5409_: f32;
var phi_5408_: i32;
var phi_5643_: f32;
var phi_5648_: i32;
var phi_5647_: f32;
var local_3: f32;
var phi_2398_: bool;
var phi_2408_: bool;
var phi_5414_: i32;
var phi_5410_: f32;
var phi_5418_: f32;
var phi_5413_: i32;
var phi_5419_: f32;
var phi_5610_: vec3<f32>;
var phi_5475_: vec3<f32>;
var phi_5425_: vec3<f32>;
var phi_5477_: vec3<f32>;
var phi_5476_: vec3<f32>;
var phi_5474_: vec3<f32>;
var phi_5428_: f32;
var phi_5468_: f32;
var phi_5461_: vec3<f32>;
var phi_5457_: vec3<f32>;
var phi_5454_: f32;
var phi_5446_: i32;
var phi_2887_: bool;
var phi_2888_: bool;
var phi_5619_: f32;
var phi_5670_: vec3<f32>;
var phi_5624_: f32;
var phi_5671_: f32;
var phi_5668_: vec3<f32>;
var phi_5667_: vec3<f32>;
var phi_5666_: f32;
var phi_5448_: f32;
var local_4: f32;
var local_5: vec3<f32>;
var local_6: vec3<f32>;
var phi_5465_: vec3<f32>;
var local_7: f32;
var phi_5489_: vec3<f32>;
var phi_5479_: vec3<f32>;
var phi_5478_: f32;
var phi_5482_: vec3<f32>;
var phi_5485_: vec3<f32>;
var phi_5490_: vec3<f32>;
var phi_5513_: vec3<f32>;
var phi_3380_: bool;
var phi_5495_: vec3<f32>;
var phi_5514_: vec3<f32>;
var phi_5534_: vec3<f32>;
var phi_5519_: f32;
var phi_5531_: f32;
var phi_5517_: i32;
var phi_3615_: bool;
var phi_5684_: f32;
var local_8: f32;
var phi_5561_: vec3<f32>;
var phi_3679_: bool;
var phi_5565_: vec3<f32>;
var phi_3720_: bool;
var phi_5569_: vec3<f32>;
var phi_3744_: bool;
var phi_5593_: vec3<f32>;
var phi_3771_: bool;
var local_9: f32;
var phi_5594_: vec3<f32>;
var phi_5605_: f32;
var phi_5611_: vec3<f32>;
var phi_5609_: vec3<f32>;
var local_10: i32;
var local_11: f32;
var local_12: i32;
var local_13: f32;
var local_14: f32;
var local_15: f32;
let _e453 = given.uVar;
let _e454 = (_e453 > 0.5f);
phi_5417_ = -1i;
phi_5409_ = 100000f;
phi_5408_ = 0i;
loop {
let _e456 = phi_5417_;
let _e458 = phi_5409_;
let _e460 = phi_5408_;
local_3 = _e458;
local_12 = _e456;
local_13 = _e458;
let _e461 = gN;
if (_e460 < _e461) {
let _e463 = gShaped;
if _e463 {
let _e464 = (*ro_7);
param_35 = _e464;
let _e465 = (*rd_7);
param_36 = _e465;
param_37 = _e460;
let _e466 = formHit_f((&param_35), (&param_36), (&param_37));
phi_5643_ = _e466;
} else {
let _e467 = (*ro_7);
param_38 = _e467;
let _e468 = (*rd_7);
param_39 = _e468;
let _e470 = gS[_e460];
param_40 = _e470;
let _e471 = ballAt_f((&param_38), (&param_39), (&param_40));
phi_5643_ = _e471;
}
let _e473 = phi_5643_;
phi_5648_ = _e456;
phi_5647_ = _e458;
if ((_e473 > 0f) && (_e473 < _e458)) {
phi_5648_ = _e460;
phi_5647_ = _e473;
}
let _e478 = phi_5648_;
let _e480 = phi_5647_;
local_10 = _e478;
local_11 = _e480;
continue;
} else {
break;
}
continuing {
let _e1433 = local_10;
phi_5417_ = _e1433;
let _e1436 = local_11;
phi_5409_ = _e1436;
phi_5408_ = (_e460 + 1i);
}
}
let _e483 = gD[2u];
let _e485 = (*ro_7)[2u];
let _e488 = (*rd_7)[2u];
let _e489 = ((_e483 - _e485) / _e488);
let _e490 = (*ro_7);
let _e491 = (*rd_7);
let _e493 = (_e490 + (_e491 * _e489));
qd = _e493;
let _e495 = gD[1u];
let _e497 = gD[3u];
let _e498 = (_e495 + _e497);
let _e501 = local_3;
let _e503 = ((_e489 > 0f) && (_e489 < _e501));
phi_2398_ = _e503;
if _e503 {
let _e505 = qd[1u];
phi_2398_ = (_e505 > 0f);
}
let _e508 = phi_2398_;
phi_2408_ = _e508;
if _e508 {
param_41 = _e493.xy;
let _e510 = inDisc_f((&param_41));
let _e511 = gD[3u];
phi_2408_ = (_e510 < _e511);
}
let _e514 = phi_2408_;
let _e1446 = local_12;
phi_5414_ = _e1446;
let _e1449 = local_13;
phi_5410_ = _e1449;
if _e514 {
phi_5414_ = 100i;
phi_5410_ = _e489;
}
let _e516 = phi_5414_;
let _e518 = phi_5410_;
let _e520 = (*ro_7)[1u];
let _e523 = (*rd_7)[1u];
let _e524 = (-(_e520) / _e523);
let _e525 = (*rd_7)[1u];
phi_5418_ = _e518;
phi_5413_ = _e516;
if ((_e525 < 0f) && (_e524 < _e518)) {
phi_5418_ = _e524;
phi_5413_ = 101i;
}
let _e530 = phi_5418_;
let _e532 = phi_5413_;
gWhat = _e532;
gFar = _e530;
let _e533 = (*rd_7);
gFace = -(_e533);
if _e454 {
phi_5419_ = 0.6f;
} else {
let _e536 = given.uTone;
phi_5419_ = (0.35f - (0.35f * _e536));
}
let _e540 = phi_5419_;
let _e544 = given.uLevel;
let _e550 = given.uKind[0i];
let _e553 = given.uKind[1i];
param_42 = 0.2f;
let _e558 = discLight_f((&param_42));
param_43 = 0.5f;
let _e559 = discLight_f((&param_43));
param_44 = 0.8f;
let _e561 = discLight_f((&param_44));
let _e566 = given.uOwn[4i];
let _e567 = (_e566 != 0f);
phi_5610_ = vec3<f32>(0f, 0f, 0f);
if (_e567 && (_e532 < 0i)) {
let _e570 = (*rd_7);
param_45 = _e570;
let _e571 = airAt_f((&param_45));
phi_5610_ = _e571;
}
let _e573 = phi_5610_;
phi_5609_ = _e573;
if (_e532 >= 0i) {
let _e575 = (*ro_7);
let _e576 = (*rd_7);
let _e578 = (_e575 + (_e576 * _e530));
pos = _e578;
let _e579 = (_e532 < 100i);
if _e579 {
let _e581 = gS[_e532];
let _e586 = gS[_e532][3u];
n = ((_e578 - _e581.xyz) / vec3(_e586));
let _e590 = gA[_e532];
let _e591 = gShaped;
if _e591 {
let _e592 = n;
q_4 = _e592;
let _e593 = gFlat;
let _e595 = q_4[1u];
q_4[1u] = (_e595 / _e593);
param_46 = _e532;
take_f((&param_46));
let _e597 = gCut;
if (_e597 > 0f) {
let _e599 = fRot;
let _e600 = q_4;
let _e602 = (_e600.xz * _e599);
q_4[0u] = _e602.x;
q_4[2u] = _e602.y;
let _e607 = gCut;
let _e609 = q_4;
let _e611 = fBox;
let _e614 = (abs(_e609) - (_e611 - vec3(mix(1f, 0.045f, _e607))));
e_2 = _e614;
let _e617 = e_2[0u];
let _e619 = e_2[1u];
let _e621 = e_2[2u];
let _e629 = ((max(_e614, vec3<f32>(0f, 0f, 0f)) + (step(vec3(max(_e617, max(_e619, _e621))), _e614) * 0.0001f)) * sign(_e609));
n = _e629;
let _e630 = fRot;
let _e632 = (_e630 * _e629.xz);
n[0u] = _e632.x;
n[2u] = _e632.y;
} else {
let _e637 = q_4;
let _e639 = length(_e637.xz);
let _e640 = q_4[1u];
let _e641 = gFlat;
let _e642 = (_e640 * _e641);
f_1 = vec2<f32>(_e639, _e642);
let _e644 = vec3<f32>(_e639, _e642, 0f);
param_47 = _e644;
let _e645 = formAt_f((&param_47));
param_48 = (_e644 + vec3<f32>(0.004f, 0f, 0f));
let _e647 = formAt_f((&param_48));
param_49 = (_e644 + vec3<f32>(0f, 0.004f, 0f));
let _e649 = formAt_f((&param_49));
g = (vec2<f32>(_e647, _e649) - vec2(_e645));
let _e653 = q_4;
let _e656 = g[0u];
let _e659 = f_1[0u];
let _e662 = ((_e653.xz * _e656) / vec2(max(_e659, 0.001f)));
let _e664 = g[1u];
n = vec3<f32>(_e662.x, _e662.y, _e664).xzy;
}
let _e669 = gCut;
let _e671 = gFlat;
let _e674 = n[1u];
n[1u] = (_e674 / select(1f, _e671, (_e669 > 0f)));
let _e676 = n;
n = normalize((_e676 + vec3<f32>(0f, 0.0000001f, 0f)));
}
phi_5475_ = _e590;
if (_e566 > 0f) {
phi_5475_ = mix(_e590, (((_e590 * _e590) * 1.1f) + vec3<f32>(0.02f, 0.02f, 0.02f)), vec3(_e566));
}
let _e686 = phi_5475_;
phi_5474_ = _e686;
} else {
if (_e532 == 100i) {
n = vec3<f32>(0f, 0f, -1f);
phi_5476_ = vec3<f32>(0.07f, 0.065f, 0.08f);
} else {
n = vec3<f32>(0f, 1f, 0f);
let _e689 = select(vec3<f32>(0.21f, 0.18f, 0.19f), vec3<f32>(0.17f, 0.17f, 0.3f), vec3(_e454));
phi_5425_ = _e689;
if (_e566 > 0f) {
phi_5425_ = mix(_e689, vec3<f32>(0.64f, 0.62f, 0.59f), vec3(_e566));
}
let _e694 = phi_5425_;
let _e697 = given.uOwn[3i];
phi_5477_ = _e694;
if (_e697 < 0f) {
let _e700 = max((_e530 - 3f), 0f);
let _e703 = exp((_e700 * -0.22f));
let _e704 = _e578.xz;
let _e705 = _e578.zx;
let _e710 = (_e704 + (sin(((_e705 * 1.1f) + vec2<f32>(0f, 2f))) * 0.25f));
w = _e710;
let _e712 = w[1u];
let _e714 = w[0u];
param_50 = (_e710 * 1.1f);
let _e719 = noise_f((&param_50));
param_51 = ((_e710 * 0.8f) + vec2<f32>(20f, 20f));
let _e728 = noise_f((&param_51));
sl = (((((vec2<f32>(0.35f, 1f) * cos(((13f * (_e712 + (0.35f * _e714))) + (3f * _e719)))) * 0.2f) * _e703) * smoothstep(0.1f, 0.7f, _e728)) + (vec2<f32>(0.1f, 0.13f) * cos(((_e704 * vec2<f32>(1.3f, 1.6f)) + (sin(((_e705 * vec2<f32>(0.8f, 0.6f)) + vec2<f32>(1f, 4f))) * 1.7f)))));
let _e741 = sl[0u];
let _e745 = sl[1u];
n = normalize((vec3<f32>((-(_e741) * _e697), 1f, (-(_e745) * _e697)) * vec3<f32>(-1f, 1f, -1f)));
param_52 = (_e704 * 60f);
let _e753 = noise_f((&param_52));
phi_5477_ = (_e694 * (1f + (((_e697 * 0.25f) * (0.5f - _e753)) * _e703)));
}
let _e760 = phi_5477_;
phi_5476_ = _e760;
}
let _e762 = phi_5476_;
phi_5474_ = _e762;
}
let _e764 = phi_5474_;
let _e765 = n;
let _e767 = (_e578 + (_e765 * 0.002f));
let _e768 = gL;
let _e769 = dot(_e765, _e768);
let _e770 = _e578.xz;
let _e771 = (_e770 - vec2<f32>(0.3f, 0.8f));
let _e776 = exp((-(dot(_e771, _e771)) / select(6.5f, 5f, _e454)));
phi_5428_ = _e776;
if _e567 {
phi_5428_ = mix(_e776, 1f, (abs(_e566) * 0.9f));
}
let _e781 = phi_5428_;
let _e786 = ((mix(vec3<f32>(1f, 0.8f, 0.6f), vec3<f32>(0.86f, 0.9f, 1f), vec3(_e540)) * (1.2f + (0.9f * _e544))) * mix(vec3<f32>(0.3f, 0.12f, 0.9f), vec3<f32>(1f, 1f, 1f), vec3(clamp((_e781 * 1.35f), 0f, 1f))));
let _e787 = n;
gFace = _e787;
let _e790 = given.uOwn[6i];
let _e794 = gN;
phi_5468_ = 1f;
phi_5461_ = vec3<f32>(1f, 1f, 1f);
phi_5457_ = vec3<f32>(0f, 0f, 0f);
phi_5454_ = 1f;
phi_5446_ = select(_e794, 0i, ((_e790 < 1f) || (_e532 >= 100i)));
loop {
let _e797 = phi_5468_;
let _e799 = phi_5461_;
let _e801 = phi_5457_;
let _e803 = phi_5454_;
let _e805 = phi_5446_;
local_4 = _e803;
local_5 = _e801;
local_6 = _e799;
local_7 = _e797;
local_14 = _e797;
local_9 = _e803;
let _e806 = gN;
if (_e805 < _e806) {
let _e808 = gN;
let _e809 = (_e808 > 5i);
phi_2888_ = _e809;
if _e809 {
let _e810 = (_e805 == _e532);
phi_2887_ = _e810;
if !(_e810) {
param_53 = _e767;
let _e813 = gS[_e805];
param_54 = _e813;
let _e814 = past_f((&param_53), (&param_54));
phi_2887_ = _e814;
}
let _e816 = phi_2887_;
phi_2888_ = _e816;
}
let _e818 = phi_2888_;
if _e818 {
phi_5671_ = _e797;
phi_5668_ = _e799;
phi_5667_ = _e801;
phi_5666_ = _e803;
continue;
}
let _e820 = select(1f, 0f, (_e805 == _e532));
let _e822 = gS[_e805];
let _e824 = (_e822.xyz - _e578);
let _e825 = length(_e824);
let _e826 = gShaped;
if (_e826 && (_e769 < -0.3f)) {
phi_5619_ = 1f;
} else {
param_55 = _e767;
let _e829 = gL;
param_56 = _e829;
param_57 = _e805;
let _e830 = shadeAt_f((&param_55), (&param_56), (&param_57));
phi_5619_ = _e830;
}
let _e832 = phi_5619_;
let _e833 = (_e790 > 0f);
phi_5670_ = _e799;
if _e833 {
let _e835 = gA[_e805];
phi_5670_ = (_e799 * mix(vec3<f32>(1f, 1f, 1f), mix(((_e835 * 0.9f) + vec3<f32>(0.1f, 0.1f, 0.1f)), vec3<f32>(1f, 1f, 1f), vec3(_e832)), vec3((_e790 * _e820))));
}
let _e845 = phi_5670_;
if _e833 {
phi_5624_ = mix(_e832, 1f, (0.75f * _e790));
} else {
phi_5624_ = _e832;
}
let _e849 = phi_5624_;
let _e852 = n;
let _e858 = gS[_e805][3u];
let _e860 = gS[_e805][3u];
let _e863 = (((clamp((dot(_e852, _e824) / _e825), 0f, 1f) * _e858) * _e860) / (_e825 * _e825));
let _e871 = gL;
let _e877 = gA[_e805];
phi_5671_ = (_e797 * (1f - ((_e820 * _e863) * 0.85f)));
phi_5668_ = _e845;
phi_5667_ = (_e801 + (((_e877 * _e820) * clamp((0.45f + (0.55f * dot((-(_e824) / vec3(_e825)), _e871))), 0f, 1f)) * _e863));
phi_5666_ = (_e803 * mix(1f, _e849, _e820));
continue;
} else {
break;
}
continuing {
let _e883 = phi_5671_;
let _e885 = phi_5668_;
let _e887 = phi_5667_;
let _e889 = phi_5666_;
phi_5468_ = _e883;
phi_5461_ = _e885;
phi_5457_ = _e887;
phi_5454_ = _e889;
phi_5446_ = (_e805 + 1i);
}
}
if _e579 {
phi_5448_ = (pow(smoothstep(-0.3f, 0.95f, _e769), 1.7f) * 1.1f);
} else {
phi_5448_ = (clamp(_e769, 0f, 1f) * select(1.6f, 1f, _e454));
}
let _e898 = phi_5448_;
let _e899 = (_e786 * _e781);
let _e902 = local_4;
let _e905 = local_5;
let _e909 = (((_e899 * _e898) * _e902) + ((_e899 * _e905) * select(2.2f, 0.9f, _e579)));
let _e910 = (_e790 > 0f);
phi_5465_ = _e909;
if _e910 {
let _e912 = local_6;
phi_5465_ = (_e909 * _e912);
}
let _e915 = phi_5465_;
phi_5489_ = _e764;
phi_5479_ = _e915;
let _e1484 = local_14;
phi_5478_ = _e1484;
if _e579 {
let _e916 = n;
let _e922 = n[1u];
let _e927 = gL;
let _e937 = n[1u];
let _e941 = pos[1u];
let _e948 = local_7;
let _e950 = (0.5f * _e769);
let _e960 = table_0[(_e532 - (i32(floor((f32(_e532) / f32(5i)))) * 5i))];
param_58 = _e764;
param_59 = (_e960 * (0.3f - _e950));
let _e963 = hueShift_f((&param_58), (&param_59));
param_60 = _e963;
param_61 = (1f + (0.35f * (0.5f - _e950)));
let _e966 = rich_f((&param_60), (&param_61));
phi_5489_ = _e966;
phi_5479_ = (_e915 + ((((_e899 * vec3<f32>(0.2f, 0.175f, 0.19f)) * clamp((0.5f - (0.5f * _e922)), 0f, 1f)) * clamp((0.5f + (0.5f * dot(normalize((_e916.xz + vec2<f32>(0.0001f, 0.0001f))), normalize(_e927.xz)))), 0f, 1f)) * 0.55f));
phi_5478_ = (_e948 * (0.55f + (0.45f * clamp(((0.5f + (0.5f * _e937)) + (_e941 * 0.6f)), 0f, 1f))));
}
let _e968 = phi_5489_;
let _e970 = phi_5479_;
let _e972 = phi_5478_;
let _e975 = n[1u];
let _e981 = gD[0u];
let _e982 = gD[3u];
let _e984 = gD[2u];
let _e986 = (vec3<f32>(_e981, (_e982 * 0.55f), _e984) - _e578);
v_1 = _e986;
let _e987 = dot(_e986, _e986);
let _e988 = sqrt(_e987);
let _e990 = v_1[2u];
let _e993 = n;
let _e1001 = gD[3u];
let _e1003 = gD[3u];
let _e1005 = gD[3u];
let _e1006 = gD[3u];
let _e1015 = select(0f, 1f, (_e532 != 100i));
let _e1017 = ((_e970 + ((((mix(_e550, _e553, vec3<f32>(0.6f, 0.6f, 0.6f)) * vec3<f32>(0.5f, 0.6f, 1f)) * select(0.035f, 0.012f, _e454)) * _e972) * (0.6f + (0.4f * _e975)))) + (((((((((((_e558 + _e559) + _e561) * vec3<f32>(0.33333334f, 0.33333334f, 0.33333334f)) * clamp((0.12f + ((0.88f * dot(_e993, _e986)) / _e988)), 0f, 1f)) * clamp((_e990 / _e988), 0f, 1f)) * _e1001) * _e1003) / vec3((_e987 + (_e1005 * _e1006)))) * _e972) * select(1.3f, 0.5f, _e454)) * _e1015));
let _e1018 = (_e566 > 0f);
phi_5482_ = _e1017;
if _e1018 {
let _e1021 = gUp;
let _e1023 = n[1u];
phi_5482_ = ((_e1017 * mix(1f, 1.25f, _e566)) + (((mix(vec3<f32>(0.52f, 0.5f, 0.47f), (_e1021 * 0.75f), vec3((0.5f + (0.5f * _e1023)))) * _e566) * _e972) * select(0.62f, 0.95f, (_e532 == 101i))));
}
let _e1035 = phi_5482_;
let _e1036 = (_e566 < 0f);
phi_5485_ = _e1035;
if _e1036 {
let _e1039 = n;
param_62 = normalize((_e1039 + vec3<f32>(0f, 0.25f, 0.001f)));
let _e1042 = airAt_f((&param_62));
let _e1044 = gOut;
let _e1047 = n[2u];
phi_5485_ = (_e1035 + (((_e1042 * 0.55f) + ((_e1044 * 0.25f) * clamp((0.6f + (0.4f * _e1047)), 0f, 1f))) * (-(_e566) * _e972)));
}
let _e1056 = phi_5485_;
let _e1058 = gS[4i];
let _e1060 = (_e1058.xyz - _e578);
let _e1061 = dot(_e1060, _e1060);
let _e1062 = gGlow;
let _e1063 = n;
let _e1073 = gS[4i][3u];
let _e1075 = gS[4i][3u];
let _e1083 = (_e1056 + (((((_e1062 * clamp((0.08f + ((0.92f * dot(_e1063, _e1060)) * inverseSqrt(_e1061))), 0f, 1f)) * _e1073) * _e1075) / vec3((_e1061 + 0.02f))) * select(0f, 1f, (_e532 != 4i))));
let _e1084 = (_e532 == 101i);
phi_5490_ = _e1083;
if _e1084 {
let _e1085 = gS[4i];
let _e1090 = given.uCue;
let _e1093 = (length((_e770 - _e1085.xz)) - ((1f - _e1090) * 5.5f));
let _e1096 = given.uKind[4i];
param_63 = _e1096;
param_64 = 2.1f;
let _e1097 = rich_f((&param_63), (&param_64));
phi_5490_ = (_e1083 + ((((_e1097 * _e1090) * _e1090) * exp(((-(_e1093) * _e1093) * 9f))) * 2f));
}
let _e1108 = phi_5490_;
let _e1109 = (_e968 * _e1108);
let _e1110 = (_e532 == 4i);
phi_5513_ = _e1109;
if _e1110 {
let _e1111 = n;
let _e1112 = (*rd_7);
let _e1116 = pow(clamp(dot(_e1111, -(_e1112)), 0f, 1f), 2.2f);
let _e1117 = gGlow;
let _e1122 = given.uHits;
phi_5513_ = (_e1109 + ((_e1117 * (0.1f + (0.5f * _e1116))) + ((((vec3<f32>(1f, 0.75f, 0.5f) * _e1122) * _e1116) * _e1116) * 2.5f)));
}
let _e1130 = phi_5513_;
phi_3380_ = _e579;
if _e579 {
phi_3380_ = _e910;
}
let _e1132 = phi_3380_;
phi_5534_ = _e1130;
if _e1132 {
let _e1133 = (*rd_7);
let _e1134 = n;
let _e1135 = refract(_e1133, _e1134, 0.7f);
let _e1138 = gS[_e532][3u];
let _e1147 = (_e1134 - (_e1135 * (2f * dot(_e1134, _e1135))));
let _e1150 = normalize((vec3<f32>(0.0001f, 0.0001f, 0.0001f) - _e1147));
let _e1151 = refract(_e1135, _e1150, 1.42f);
phi_5495_ = _e1151;
if (dot(_e1151, _e1151) < 0.01f) {
phi_5495_ = reflect(_e1135, _e1150);
}
let _e1156 = phi_5495_;
let _e1158 = gA[_e532];
let _e1161 = gA[_e532][0u];
let _e1164 = gA[_e532][1u];
let _e1167 = gA[_e532][2u];
let _e1172 = (_e1158 / vec3(max(max(_e1161, max(_e1164, _e1167)), 0.05f)));
param_65 = (_e578 + (_e1135 * ((2f * _e1138) * max(dot(-(_e1135), _e1134), 0.02f))));
param_66 = _e1156;
let _e1175 = behindAt_f((&param_65), (&param_66));
let _e1176 = n;
let _e1177 = (*rd_7);
let _e1180 = clamp(dot(_e1176, -(_e1177)), 0f, 1f);
let _e1181 = (1f - _e1180);
let _e1182 = (*rd_7);
let _e1184 = gL;
let _e1186 = clamp(dot(reflect(_e1182, _e1176), _e1184), 0f, 1f);
let _e1187 = (_e1172 * _e1172);
let _e1207 = (*rd_7);
param_67 = reflect(_e1207, _e1176);
let _e1209 = airAt_f((&param_67));
let _e1225 = (((((_e1175 * mix(vec3<f32>(1f, 1f, 1f), (_e1187 * 1.15f), vec3((0.45f + (0.5f * _e1181))))) * (0.85f + (0.2f * _e1181))) + (((((_e1187 * _e786) * _e781) * 0.6f) * clamp(-(_e769), 0f, 1f)) * clamp((1.25f - _e1180), 0f, 1f))) + (((((_e1209 * _e1181) * _e1181) * _e1181) * 0.6f) + (((_e1172 * 0.03f) * _e786) * _e1181))) + (_e786 * ((pow(_e1186, 90f) * 2.2f) + (pow(_e1186, 12f) * 0.12f))));
phi_5514_ = _e1225;
if _e1110 {
let _e1226 = gGlow;
phi_5514_ = (_e1225 + (_e1226 * 0.5f));
}
let _e1230 = phi_5514_;
phi_5534_ = mix(_e1130, _e1230, vec3(_e790));
}
let _e1234 = phi_5534_;
let _e1235 = (_e532 == 100i);
phi_5561_ = _e1234;
if _e1235 {
let _e1237 = pos[1u];
let _e1238 = (_e1237 / _e498);
let _e1239 = gD[3u];
param_68 = _e578.xy;
let _e1241 = inDisc_f((&param_68));
let _e1243 = gD[3u];
let _e1247 = given.uOwn[7i];
phi_5519_ = _e1238;
if (_e1247 > 0f) {
let _e1249 = pos[1u];
let _e1250 = gD[1u];
let _e1253 = gD[3u];
phi_5519_ = mix(_e1238, (0.5f + ((0.5f * (_e1249 - _e1250)) / _e1253)), _e1247);
}
let _e1258 = phi_5519_;
phi_5531_ = 1f;
phi_5517_ = 0i;
loop {
let _e1260 = phi_5531_;
let _e1262 = phi_5517_;
local_8 = _e1260;
let _e1263 = gN;
if (_e1262 < _e1263) {
let _e1265 = gN;
let _e1266 = (_e1265 < 6i);
phi_3615_ = _e1266;
if !(_e1266) {
param_69 = _e767;
let _e1269 = gS[_e1262];
param_70 = _e1269;
let _e1270 = past_f((&param_69), (&param_70));
phi_3615_ = !(_e1270);
}
let _e1273 = phi_3615_;
phi_5684_ = _e1260;
if _e1273 {
param_71 = _e767;
let _e1274 = gL;
param_72 = _e1274;
param_73 = _e1262;
let _e1275 = shadeAt_f((&param_71), (&param_72), (&param_73));
phi_5684_ = (_e1260 * _e1275);
}
let _e1278 = phi_5684_;
local_15 = _e1278;
continue;
} else {
break;
}
continuing {
let _e1496 = local_15;
phi_5531_ = _e1496;
phi_5517_ = (_e1262 + 1i);
}
}
param_74 = _e1258;
let _e1280 = discLight_f((&param_74));
let _e1290 = local_8;
phi_5561_ = (_e1234 + (((_e1280 * (0.3f + (0.7f * smoothstep(0f, 0.6f, ((_e1239 - _e1241) / _e1243))))) * select(0.75f, 0.5f, _e454)) + ((((_e968 * _e786) * 0.5f) * _e1290) * clamp((_e769 + 0.2f), 0f, 1f))));
}
let _e1298 = phi_5561_;
let _e1300 = max((_e530 - 5f), 0f);
if (_e566 == 0f) {
phi_5611_ = (_e1298 * exp((-(_e1300) * select(0.05f, 0.2f, _e1084))));
} else {
phi_3679_ = _e1235;
if _e1235 {
phi_3679_ = _e1036;
}
let _e1308 = phi_3679_;
phi_5565_ = _e1298;
if _e1308 {
let _e1313 = gOut;
let _e1317 = given.uKind[2i];
param_75 = (_e1317 * _e1317);
param_76 = 1.2f;
let _e1319 = rich_f((&param_75), (&param_76));
let _e1323 = pos[1u];
phi_5565_ = (_e1298 + ((mix((_e1313 * 1.4f), _e1319, vec3<f32>(0.4f, 0.4f, 0.4f)) * (-(_e566) * (0.5f - (0.35f * _e544)))) * (0.6f + ((0.4f * _e1323) / _e498))));
}
let _e1330 = phi_5565_;
phi_3720_ = _e1235;
if _e1235 {
phi_3720_ = _e1018;
}
let _e1332 = phi_3720_;
phi_5569_ = _e1330;
if _e1332 {
phi_5569_ = (_e1330 + ((_e553 + vec3<f32>(0.15f, 0.15f, 0.15f)) * (_e566 * (0.3f - (0.2f * _e544)))));
}
let _e1340 = phi_5569_;
phi_3744_ = _e1235;
if _e1235 {
phi_3744_ = _e1018;
}
let _e1342 = phi_3744_;
phi_5593_ = _e1340;
if _e1342 {
param_77 = 0.5f;
let _e1343 = discLight_f((&param_77));
param_78 = (_e1343 + vec3<f32>(0.02f, 0.02f, 0.02f));
param_79 = 1f;
let _e1345 = rich_f((&param_78), (&param_79));
phi_5593_ = mix(_e1340, ((_e1345 * 0.5f) + (_e1340 * 0.45f)), vec3((_e566 * 0.5f)));
}
let _e1353 = phi_5593_;
phi_3771_ = _e1084;
if _e1084 {
phi_3771_ = _e1036;
}
let _e1355 = phi_3771_;
phi_5594_ = _e1353;
if _e1355 {
let _e1358 = (*rd_7)[0u];
let _e1359 = (*rd_7)[1u];
let _e1361 = (*rd_7)[2u];
param_80 = vec3<f32>(_e1358, -(_e1359), _e1361);
let _e1363 = airAt_f((&param_80));
let _e1366 = (*rd_7)[1u];
let _e1373 = local_9;
phi_5594_ = (_e1353 + ((((_e1363 * -(_e566)) * 0.35f) * pow((1f - clamp(-(_e1366), 0f, 1f)), 6f)) * _e1373));
}
let _e1377 = phi_5594_;
let _e1378 = gOut;
if _e1084 {
phi_5605_ = exp((_e1300 * -0.17f));
} else {
let _e1382 = max((_e530 - 4f), 0f);
phi_5605_ = exp(((_e1382 * -0.07f) * _e1015));
}
let _e1388 = phi_5605_;
phi_5611_ = mix(_e1378, _e1377, vec3(_e1388));
}
let _e1392 = phi_5611_;
phi_5609_ = _e1392;
}
let _e1394 = phi_5609_;
let _e1395 = (*ro_7);
let _e1396 = (*rd_7);
let _e1399 = (_e1395 + (_e1396 * min(_e530, 60f)));
gSeen = vec4<f32>(_e1399.x, _e1399.y, _e1399.z, _e530);
let _e1405 = gS[4i];
let _e1407 = (*ro_7);
let _e1408 = (_e1405.xyz - _e1407);
let _e1409 = (*rd_7);
let _e1410 = dot(_e1408, _e1409);
let _e1414 = gGlow;
let _e1419 = gS[4i][3u];
let _e1420 = gS[4i][3u];
let _e1426 = gS[4i][3u];
return (_e1394 + (((_e1414 * 0.08f) * exp((-((dot(_e1408, _e1408) - (_e1410 * _e1410))) / ((_e1419 * _e1420) * 2.6f)))) * step(_e1410, (_e530 + _e1426))));
}
fn grain_f(p_3: ptr<function, vec2<f32>>) -> f32 {
var q_5: vec3<f32>;
let _e395 = (*p_3);
let _e398 = fract((_e395.xyx * 0.1031f));
q_5 = (_e398 + vec3(dot(_e398, (_e398.yzx + vec3<f32>(33.33f, 33.33f, 33.33f)))));
let _e405 = q_5[0u];
let _e407 = q_5[1u];
let _e410 = q_5[2u];
return fract(((_e405 + _e407) * _e410));
}
fn others_f(lv: ptr<function, array<f32, 5>>) {
var still: array<f32, 5>;
var lean: vec2<f32>;
var m: vec3<f32>;
var phi_5374_: i32;
var phi_5391_: f32;
var phi_5393_: f32;
var phi_5395_: f32;
var phi_5385_: f32;
var phi_5375_: i32;
var phi_5386_: f32;
var phi_5376_: i32;
var local_16: f32;
var phi_5388_: f32;
var phi_5380_: f32;
var phi_5377_: i32;
var phi_5398_: f32;
var phi_5381_: f32;
var phi_5378_: i32;
var phi_5379_: i32;
var local_17: f32;
var local_18: f32;
var local_19: f32;
let _e406 = given.uOwn[1i];
let _e407 = max(_e406, 0f);
let _e409 = max(-(_e406), 0f);
let _e412 = given.uOwn[2i];
let _e413 = max(_e412, 0f);
let _e415 = max(-(_e412), 0f);
let _e418 = given.uOwn[3i];
let _e420 = max(-(_e418), 0f);
phi_5374_ = 0i;
loop {
let _e422 = phi_5374_;
if (_e422 < 5i) {
let _e426 = gS[_e422][3u];
phi_5391_ = _e426;
if (_e422 < 4i) {
let _e429 = table_1[_e422];
let _e431 = (*lv)[_e422];
let _e438 = given.uOwn[0i];
phi_5391_ = mix(_e426, (_e429 * (0.6f + (0.45f * sqrt(_e431)))), min((max(max(abs(_e438), abs(_e412)), max(_e407, _e420)) * 1.2f), 1f));
}
let _e448 = phi_5391_;
if (_e422 == 0i) {
let _e451 = (*lv)[0i];
phi_5393_ = (1f + (0.5f * sqrt(_e451)));
} else {
phi_5393_ = ((_e448 * 0.5f) + 0.06f);
}
let _e458 = phi_5393_;
let _e459 = mix(_e448, _e458, _e409);
let _e462 = mix(_e459, ((_e459 * 0.62f) + 0.08f), _e407);
let _e463 = (_e422 == 4i);
if _e463 {
phi_5395_ = _e462;
} else {
phi_5395_ = ((_e462 * 0.5f) + 0.2f);
}
let _e467 = phi_5395_;
let _e468 = mix(_e462, _e467, _e415);
let _e470 = gS[_e422];
let _e473 = table_2[_e422];
let _e475 = mix(_e470.xz, _e473, vec2(_e409));
gS[_e422][0u] = _e475.x;
gS[_e422][2u] = _e475.y;
gS[_e422][3u] = _e468;
still[_e422] = select(_e468, 0.28f, _e463);
continue;
} else {
break;
}
continuing {
phi_5374_ = (_e422 + 1i);
}
}
if (_e413 > 0f) {
phi_5385_ = 0f;
phi_5375_ = 0i;
loop {
let _e487 = phi_5385_;
let _e489 = phi_5375_;
local_16 = _e487;
if (_e489 < 5i) {
let _e492 = table_3[_e489];
let _e494 = still[_e492];
let _e497 = table_3[_e489];
let _e499 = gAcross[_e497];
let _e501 = gCut;
local_17 = (_e487 + ((((2f * _e494) * _e499) * mix(1f, 0.82f, _e501)) + 0.05f));
continue;
} else {
break;
}
continuing {
let _e740 = local_17;
phi_5385_ = _e740;
phi_5375_ = (_e489 + 1i);
}
}
phi_5386_ = 0f;
phi_5376_ = 0i;
loop {
let _e508 = phi_5386_;
let _e510 = phi_5376_;
if (_e510 < 5i) {
let _e513 = table_3[_e510];
let _e515 = still[_e513];
let _e517 = gAcross[_e513];
let _e519 = gCut;
let _e521 = ((_e515 * _e517) * mix(1f, 0.82f, _e519));
let _e523 = gS[_e513];
let _e526 = local_16;
if (_e513 == 4i) {
phi_5388_ = -0.25f;
} else {
phi_5388_ = (0.1f * sin((f32(_e513) * 2.4f)));
}
let _e537 = phi_5388_;
let _e541 = mix(_e523.xz, vec2<f32>((((0.3f - (0.5f * _e526)) + _e508) + _e521), (0.15f + _e537)), vec2(_e413));
gS[_e513][0u] = _e541.x;
gS[_e513][2u] = _e541.y;
local_18 = (_e508 + ((2f * _e521) + 0.05f));
continue;
} else {
break;
}
continuing {
let _e744 = local_18;
phi_5386_ = _e744;
phi_5376_ = (_e510 + 1i);
}
}
}
phi_5380_ = 0f;
phi_5377_ = 0i;
loop {
let _e553 = phi_5380_;
let _e555 = phi_5377_;
if (_e555 < 5i) {
let _e558 = table_4[_e555];
let _e561 = gS[_e558][3u];
let _e564 = gEnd[_e558][0u];
gS[_e558][1u] = (_e561 * _e564);
phi_5398_ = _e553;
if (_e415 > 0f) {
let _e569 = f32(_e555);
lean = vec2<f32>((0.1f + (0.09f * sin(((_e569 * 2.3f) + 0.6f)))), (0.2f + (0.05f * sin((_e569 * 3.7f)))));
let _e581 = gS[_e558];
let _e584 = lean[0u];
let _e585 = gS[_e558][1u];
let _e588 = lean[1u];
let _e591 = mix(_e581.xyz, vec3<f32>(_e584, (_e553 + _e585), _e588), vec3(_e415));
gS[_e558][0u] = _e591.x;
gS[_e558][1u] = _e591.y;
gS[_e558][2u] = _e591.z;
let _e600 = still[_e558];
let _e601 = gEnd[_e558][0u];
let _e604 = gEnd[_e558][1u];
phi_5398_ = (_e553 + ((_e600 * (_e601 + _e604)) * 0.985f));
}
let _e610 = phi_5398_;
let _e613 = gS[_e558][3u];
let _e615 = gEnd[_e558][0u];
let _e618 = gEnd[_e558][1u];
local_19 = _e610;
if (_e558 == 4i) {
phi_5381_ = 0.1f;
} else {
phi_5381_ = (0.2f + (0.08f * sin((f32(_e558) * 2.1f))));
}
let _e628 = phi_5381_;
let _e630 = gS[_e558][1u];
gS[_e558][1u] = (_e630 - ((((_e420 * (1f - _e415)) * _e613) * (_e615 + _e618)) * _e628));
continue;
} else {
break;
}
continuing {
let _e750 = local_19;
phi_5380_ = _e750;
phi_5377_ = (_e555 + 1i);
}
}
if (_e407 > 0f) {
gN = 9i;
phi_5378_ = 5i;
loop {
let _e635 = phi_5378_;
if (_e635 < 9i) {
let _e639 = table_5[(_e635 - 5i)];
m = _e639;
let _e640 = (_e635 * 3i);
let _e647 = (_e640 - (i32(floor((f32(_e640) / f32(5i)))) * 5i));
let _e649 = m[2u];
let _e654 = (*lv)[select(_e647, 1i, (_e647 == 4i))];
let _e658 = max(((_e649 * _e407) * (0.7f + (0.35f * _e654))), 0.002f);
let _e660 = m[0u];
let _e670 = gEnd[(_e635 - (i32(floor((f32(_e635) / f32(5i)))) * 5i))][0u];
let _e676 = m[1u];
gS[_e635] = vec4<f32>(_e660, ((_e658 * _e670) * (1f - (0.35f * _e420))), _e676, _e658);
let _e680 = gA[_e647];
gA[_e635] = (_e680 * (0.6f + (0.5f * fract((f32(_e635) * 0.61f)))));
continue;
} else {
break;
}
continuing {
phi_5378_ = (_e635 + 1i);
}
}
}
let _e689 = gShaped;
if _e689 {
phi_5379_ = 0i;
loop {
let _e691 = phi_5379_;
let _e692 = gN;
if (_e691 < _e692) {
let _e700 = (_e691 - (i32(floor((f32(_e691) / f32(5i)))) * 5i));
let _e703 = gEnd[_e700][0u];
let _e706 = gEnd[_e700][1u];
let _e709 = gS[_e691][3u];
let _e711 = gS[_e691];
let _e717 = (_e711.xyz + vec3<f32>(0f, ((0.5f * (_e706 - _e703)) * _e709), 0f));
let _e718 = (_e703 + _e706);
let _e722 = gAcross[_e700];
let _e723 = gAcross[_e700];
gB[_e691] = vec4<f32>(_e717.x, _e717.y, _e717.z, (((((0.25f * _e718) * _e718) + (_e722 * _e723)) * _e709) * _e709));
continue;
} else {
break;
}
continuing {
phi_5379_ = (_e691 + 1i);
}
}
}
return;
}
fn place_f() {
var lv_1: array<f32, 5>;
var at: array<vec2<f32>, 5>;
var big: array<f32, 5>;
var param_81: vec3<f32>;
var param_82: f32;
var param_83: array<f32, 5>;
var param_84: f32;
var param_85: vec3<f32>;
var param_86: f32;
var param_87: vec3<f32>;
var param_88: vec3<f32>;
var param_89: vec3<f32>;
var param_90: f32;
var phi_5370_: i32;
var phi_5372_: f32;
var phi_1123_: bool;
var phi_1131_: bool;
let _e407 = given.uDrone;
let _e409 = given.uPad;
let _e411 = given.uTexture;
let _e413 = given.uPhrase;
let _e415 = given.uHits;
let _e416 = array<f32, 5>(_e407, _e409, _e411, _e413, _e415);
lv_1 = _e416;
at = array<vec2<f32>, 5>(vec2<f32>(-0.8f, 0.95f), vec2<f32>(1f, 0.1f), vec2<f32>(-1.75f, -0.6f), vec2<f32>(2.25f, 1.35f), vec2<f32>(-0.15f, -1f));
big = array<f32, 5>(0.98f, 0.74f, 0.52f, 0.56f, 0.34f);
phi_5370_ = 0i;
loop {
let _e418 = phi_5370_;
if (_e418 < 5i) {
let _e421 = big[_e418];
let _e423 = lv_1[_e418];
phi_5372_ = (_e421 * (0.2f + (0.8f * sqrt(_e423))));
if (_e418 == 4i) {
phi_5372_ = (0.2f + (0.14f * _e415));
}
let _e432 = phi_5372_;
let _e435 = at[_e418][0u];
let _e438 = at[_e418][1u];
gS[_e418] = vec4<f32>(_e435, _e432, _e438, _e432);
let _e443 = given.uKind[_e418];
param_81 = _e443;
param_82 = 1.8f;
let _e444 = rich_f((&param_81), (&param_82));
gA[_e418] = (_e444 * 0.8f);
continue;
} else {
break;
}
continuing {
phi_5370_ = (_e418 + 1i);
}
}
gN = 5i;
let _e450 = given.uOwn[1i];
let _e451 = (_e450 != 0f);
phi_1123_ = _e451;
if !(_e451) {
let _e455 = given.uOwn[2i];
phi_1123_ = (_e455 != 0f);
}
let _e458 = phi_1123_;
phi_1131_ = _e458;
if !(_e458) {
let _e462 = given.uOwn[3i];
phi_1131_ = (_e462 < 0f);
}
let _e465 = phi_1131_;
let _e466 = gShaped;
if (_e465 || _e466) {
param_83 = _e416;
others_f((&param_83));
}
let _e469 = given.uVar;
gL = normalize(mix(vec3<f32>(-0.95f, 0.21f, -0.12f), vec3<f32>(-0.88f, 0.36f, -0.3f), vec3(_e469)));
let _e475 = given.uOwn[4i];
if (_e475 > 0f) {
let _e477 = gL;
gL = normalize(mix(_e477, vec3<f32>(-0.72f, 0.62f, -0.42f), vec3(_e475)));
}
if (_e475 < 0f) {
let _e482 = gL;
gL = normalize(mix(_e482, vec3<f32>(-0.34f, 0.3f, 0.86f), vec3(-(_e475))));
}
let _e488 = given.uLoop;
param_84 = (0.4f * sin((6.2831855f * _e488)));
let _e492 = rot_f((&param_84));
let _e493 = gL;
let _e495 = (_e493.xz * _e492);
gL[0u] = _e495.x;
gL[2u] = _e495.y;
let _e501 = given.uLevel;
gD = vec4<f32>(0.55f, 0f, 3.6f, (1.7f + (0.5f * _e501)));
let _e506 = gD[3u];
gD[1u] = (_e506 * 0.22f);
if (_e475 != 0f) {
let _e512 = given.uKind[1i];
param_85 = (_e512 * _e512);
param_86 = 0.7f;
let _e514 = rich_f((&param_85), (&param_86));
gSky1_ = (vec3<f32>(0.75f, 0.75f, 0.75f) + (_e514 * 0.6f));
param_87 = vec3<f32>(0f, 1f, 0f);
let _e517 = airAt_f((&param_87));
gUp = _e517;
param_88 = vec3<f32>(0f, 0f, 1f);
let _e518 = airAt_f((&param_88));
gOut = _e518;
}
let _e521 = given.uOwn[7i];
if (_e521 > 0f) {
let _e523 = gD;
gD = mix(_e523, vec4<f32>(1.25f, 2.05f, 5f, (0.62f + (0.12f * _e501))), vec4(_e521));
}
if (_e521 < 0f) {
let _e530 = gD;
gD = mix(_e530, vec4<f32>(0.35f, 1.7f, 3.4f, (1.2f + (0.12f * _e501))), vec4(-(_e521)));
}
let _e539 = given.uKind[4i];
param_89 = _e539;
param_90 = 2.1f;
let _e540 = rich_f((&param_89), (&param_90));
gGlow = ((_e540 * _e415) * 5f);
return;
}
fn formed_f() {
var phi_608_: bool;
var phi_5358_: i32;
var phi_5359_: vec2<f32>;
var phi_5361_: f32;
let _e398 = given.uOwn[0i];
gCut = max(-(_e398), 0f);
gTurned = max(_e398, 0f);
let _e404 = given.uOwn[2i];
gFlat = (1f - (0.36f * max(-(_e404), 0f)));
let _e409 = (_e398 != 0f);
phi_608_ = _e409;
if !(_e409) {
phi_608_ = (_e404 < 0f);
}
let _e413 = phi_608_;
gShaped = _e413;
phi_5358_ = 0i;
loop {
let _e415 = phi_5358_;
if (_e415 < 5i) {
let _e418 = table_6[_e415];
let _e419 = gCut;
gBox[_e415] = mix(vec3<f32>(1f, 1f, 1f), _e418, vec3(_e419));
let _e424 = table_7[_e415];
let _e425 = gTurned;
gPot[_e415] = mix(vec4<f32>(0f, 0f, 1f, 0.1f), _e424, vec4(_e425));
let _e430 = table_8[_e415];
let _e431 = gTurned;
gNeck[_e415] = mix(0.5f, _e430, _e431);
let _e434 = gCut;
if (_e434 > 0f) {
let _e436 = gBox[_e415];
phi_5359_ = _e436.yy;
} else {
let _e440 = gPot[_e415][1u];
let _e443 = gPot[_e415][2u];
let _e445 = gPot[_e415][1u];
let _e446 = gPot[_e415][2u];
let _e448 = gNeck[_e415];
phi_5359_ = vec2<f32>((_e440 + _e443), max((_e445 + _e446), _e448));
}
let _e452 = phi_5359_;
gEnd[_e415] = _e452;
let _e454 = gFlat;
let _e455 = gEnd[_e415];
gEnd[_e415] = (_e455 * _e454);
let _e457 = gCut;
if (_e457 > 0f) {
let _e459 = gBox[_e415];
let _e462 = gCut;
phi_5361_ = mix(1f, length(_e459.xz), _e462);
} else {
let _e466 = gPot[_e415][0u];
let _e469 = gPot[_e415][2u];
phi_5361_ = (_e466 + _e469);
}
let _e472 = phi_5361_;
gAcross[_e415] = _e472;
continue;
} else {
break;
}
continuing {
phi_5358_ = (_e415 + 1i);
}
}
return;
}
fn render_f(p_4: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_91: vec2<f32>;
var param_92: vec2<f32>;
var ta: vec3<f32>;
var rd_8: vec3<f32>;
var param_93: vec3<f32>;
var param_94: vec3<f32>;
var sl_1: vec2<f32>;
var param_95: vec2<f32>;
var param_96: vec2<f32>;
var param_97: vec2<f32>;
var param_98: vec2<f32>;
var r_1: vec3<f32>;
var param_99: vec3<f32>;
var param_100: vec3<f32>;
var c_7: vec3<f32>;
var param_101: vec3<f32>;
var param_102: vec2<f32>;
var param_103: vec3<f32>;
var param_104: f32;
var param_105: vec3<f32>;
var param_106: f32;
var param_107: vec2<f32>;
var param_108: vec2<f32>;
var param_109: vec2<f32>;
var param_110: vec2<f32>;
var param_111: vec2<f32>;
var param_112: vec3<f32>;
var param_113: f32;
var param_114: vec3<f32>;
var param_115: f32;
var param_116: vec3<f32>;
var param_117: f32;
var phi_3893_: bool;
var phi_3900_: bool;
var phi_3907_: bool;
var phi_5699_: f32;
var phi_5702_: f32;
var phi_5701_: f32;
var phi_5704_: f32;
var phi_5703_: f32;
var phi_5709_: f32;
var phi_5708_: f32;
var phi_5707_: f32;
var phi_5719_: f32;
var phi_5718_: f32;
var phi_5717_: f32;
var phi_5713_: vec3<f32>;
var phi_5714_: f32;
var phi_5722_: f32;
var phi_5720_: f32;
var phi_5737_: f32;
var phi_5724_: f32;
var phi_5731_: f32;
var phi_5726_: f32;
var phi_5732_: f32;
gFlat = 1f;
gShaped = false;
gTurned = 0f;
gCut = 0f;
let _e428 = given.uOwn[0i];
let _e429 = (_e428 != 0f);
phi_3893_ = _e429;
if !(_e429) {
let _e433 = given.uOwn[1i];
phi_3893_ = (_e433 != 0f);
}
let _e436 = phi_3893_;
phi_3900_ = _e436;
if !(_e436) {
let _e440 = given.uOwn[2i];
phi_3900_ = (_e440 != 0f);
}
let _e443 = phi_3900_;
phi_3907_ = _e443;
if !(_e443) {
let _e447 = given.uOwn[3i];
phi_3907_ = (_e447 < 0f);
}
let _e450 = phi_3907_;
if _e450 {
formed_f();
}
place_f();
let _e452 = given.uVar;
let _e453 = (_e452 > 0.5f);
let _e455 = gl_FragCoord_1[0u];
let _e458 = given.uRes[1u];
let _e460 = gl_FragCoord_1[1u];
let _e462 = gl_FragCoord_1;
let _e466 = vec4<f32>(_e455, (_e458 - _e460), _e462.z, _e462.w);
let _e467 = _e466.xy;
let _e470 = given.uOwn[6i];
if (_e470 > -0.999f) {
let _e475 = given.uTime;
param_91 = (_e467 + vec2((fract((_e475 * 3.7f)) * 61f)));
let _e481 = grain_f((&param_91));
param_92 = ((_e466.yx + vec2<f32>(31f, 31f)) + vec2((fract((_e475 * 2.9f)) * 47f)));
let _e489 = grain_f((&param_92));
let _e495 = (*p_4);
(*p_4) = (_e495 + (((vec2<f32>(_e481, _e489) - vec2<f32>(0.5f, 0.5f)) * (1f + min(_e470, 0f))) / vec2(_e458)));
}
let _e498 = given.uTime;
let _e508 = (((0.2f * sin((_e498 * 0.06f))) + (0.08f * sin(((_e498 * 0.023f) + 1f)))) + select(-0.12f, -0.28f, _e453));
let _e509 = select(5.6f, 5.4f, _e453);
if _e453 {
phi_5699_ = 2.9f;
} else {
phi_5699_ = (1.15f + (0.15f * sin((_e498 * 0.04f))));
}
let _e515 = phi_5699_;
ta = vec3<f32>(0.3f, select(0.62f, 0.3f, _e453), 0.2f);
let _e518 = select(1.75f, 1.35f, _e453);
let _e521 = given.uOwn[5i];
let _e522 = max(_e521, 0f);
let _e524 = max(-(_e521), 0f);
let _e527 = given.uOwn[2i];
let _e529 = max(-(_e527), 0f);
phi_5702_ = _e515;
phi_5701_ = _e509;
if (_e529 > 0f) {
let _e534 = ta[1u];
ta[1u] = (_e534 + (_e529 * select(0.72f, 0.85f, _e453)));
phi_5702_ = (_e515 + (_e529 * select(0.1f, -0.8f, _e453)));
phi_5701_ = (_e509 + (1.1f * _e529));
}
let _e542 = phi_5702_;
let _e544 = phi_5701_;
phi_5704_ = _e542;
phi_5703_ = _e544;
if (_e522 > 0f) {
let _e549 = ta;
ta = mix(_e549, vec3<f32>(0.2f, 0f, 0.25f), vec3(_e522));
phi_5704_ = mix(_e542, select(6.6f, 5.6f, _e453), _e522);
phi_5703_ = mix(_e544, 1.3f, _e522);
}
let _e553 = phi_5704_;
let _e555 = phi_5703_;
phi_5709_ = _e518;
phi_5708_ = _e553;
phi_5707_ = _e555;
if (_e524 > 0f) {
let _e560 = ta[1u];
ta[1u] = mix(_e560, (1.15f + (0.35f * _e529)), _e524);
phi_5709_ = mix(_e518, 1.3f, _e524);
phi_5708_ = mix(_e553, 0.26f, _e524);
phi_5707_ = mix(_e555, 4.5f, _e524);
}
let _e566 = phi_5709_;
let _e568 = phi_5708_;
let _e570 = phi_5707_;
let _e571 = ta;
let _e575 = ta[1u];
let _e581 = (_e571 + vec3<f32>((sin(_e508) * _e570), (_e568 - _e575), (-(cos(_e508)) * _e570)));
let _e583 = normalize((_e571 - _e581));
let _e585 = normalize(cross(vec3<f32>(0f, 1f, 0f), _e583));
let _e589 = (*p_4)[0u];
let _e593 = (*p_4)[1u];
let _e596 = normalize((((_e583 * _e566) + (_e585 * _e589)) + (cross(_e583, _e585) * _e593)));
rd_8 = _e596;
param_93 = _e581;
param_94 = _e596;
let _e597 = scene_f((&param_93), (&param_94));
let _e598 = (*p_4)[1u];
let _e599 = (_e470 < 0f);
phi_5717_ = _e598;
if _e599 {
let _e600 = gFace;
let _e604 = gWhat;
let _e606 = gWhat;
if ((_e604 >= 0i) && (_e606 < 100i)) {
let _e610 = gFace[1u];
let _e614 = gWhat;
let _e617 = gS[_e614][3u];
let _e619 = gFar;
let _e623 = gFace[0u];
let _e625 = gWhat;
let _e628 = gS[_e625][3u];
let _e630 = gFar;
phi_5718_ = (_e598 + (((((0.1f + (0.25f * _e610)) * clamp(dot(_e600, -(_e596)), 0f, 1f)) * _e617) / max(_e619, 1f)) - (((0.12f * _e623) * _e628) / max(_e630, 1f))));
} else {
let _e635 = gWhat;
phi_5719_ = _e598;
if (_e635 == 100i) {
let _e637 = (*p_4)[1u];
let _e639 = (*p_4)[0u];
phi_5719_ = ((0.8f * _e637) + (0.6f * _e639));
}
let _e643 = phi_5719_;
phi_5718_ = _e643;
}
let _e645 = phi_5718_;
phi_5717_ = _e645;
}
let _e647 = phi_5717_;
let _e650 = given.uOwn[3i];
let _e652 = gWhat;
phi_5713_ = _e597;
if ((_e650 > 0f) && (_e652 == 101i)) {
let _e655 = gSeen;
let _e658 = gSeen[3u];
let _e659 = _e655.xz;
let _e660 = (_e659 * vec2<f32>(1f, 2.6f));
let _e661 = (_e660 * 1.6f);
param_95 = (_e661 + vec2((_e498 * 0.12f)));
let _e665 = noise_f((&param_95));
param_96 = ((_e661 + vec2<f32>(30f, 30f)) - vec2((_e498 * 0.1f)));
let _e670 = noise_f((&param_96));
let _e674 = (_e660 * 5f);
param_97 = (_e674 - vec2((_e498 * 0.3f)));
let _e678 = noise_f((&param_97));
param_98 = ((_e674 + vec2<f32>(50f, 50f)) + vec2((_e498 * 0.26f)));
let _e683 = noise_f((&param_98));
let _e689 = given.uLow;
sl_1 = ((((vec2<f32>(_e665, _e670) - vec2<f32>(0.5f, 0.5f)) * 0.5f) + ((vec2<f32>(_e678, _e683) - vec2<f32>(0.5f, 0.5f)) * 0.25f)) * ((0.1f * (0.6f + (0.8f * _e689))) / (1f + ((0.1f * _e658) * _e658))));
let _e699 = gS[4i];
let _e704 = given.uCue;
let _e707 = (length((_e659 - _e699.xz)) - ((1f - _e704) * 5.5f));
let _e718 = sl_1[1u];
sl_1[1u] = (_e718 + (((0.05f * _e704) * sin((_e707 * 14f))) * exp(((-(_e707) * _e707) * 3f))));
let _e721 = sl_1[0u];
let _e722 = sl_1[1u];
r_1 = reflect(_e596, normalize(vec3<f32>(_e721, 1f, _e722)));
let _e727 = r_1[1u];
r_1[1u] = max(_e727, 0.002f);
let _e730 = rd_8[1u];
let _e739 = given.uOwn[4i];
let _e744 = r_1;
param_99 = (_e655.xyz + vec3<f32>(0f, 0.004f, 0f));
param_100 = normalize(_e744);
let _e746 = scene_f((&param_99), (&param_100));
phi_5713_ = mix(_e597, mix((_e597 * mix(0.45f, 0.8f, max(_e739, 0f))), _e746, vec3((0.16f + (0.84f * pow((1f - clamp(-(_e730), 0f, 1f)), 3f))))), vec3(_e650));
}
let _e752 = phi_5713_;
if _e453 {
let _e755 = given.uOwn[4i];
phi_5714_ = mix(1.9f, 1f, abs(_e755));
} else {
phi_5714_ = 1f;
}
let _e759 = phi_5714_;
param_101 = (_e752 * _e759);
let _e761 = screenOf_f((&param_101));
c_7 = _e761;
let _e762 = dot(_e761, vec3<f32>(0.3f, 0.59f, 0.11f));
let _e765 = given.uOwn[4i];
let _e766 = max(_e765, 0f);
phi_5722_ = 0f;
phi_5720_ = 0f;
if _e599 {
let _e768 = (*p_4);
param_102 = (_e768 * 40f);
let _e770 = noise_f((&param_102));
let _e776 = (abs((fract(((_e647 * 62f) + (0.06f * _e770))) - 0.5f)) * 2f);
let _e777 = (161.2f / _e458);
let _e778 = -(_e470);
if !(_e453) {
let _e781 = (pow(_e762, 1.15f) * 1.15f);
let _e788 = ((pow(clamp((1.04f - _e762), 0f, 1f), 1.25f) * 1.15f) - (80.6f / _e458));
let _e789 = c_7;
let _e791 = c_7[0u];
let _e793 = c_7[1u];
let _e795 = c_7[2u];
let _e800 = (_e789 / vec3(max(max(_e791, max(_e793, _e795)), 0.001f)));
param_103 = _e800;
param_104 = 1.15f;
let _e801 = rich_f((&param_103), (&param_104));
param_105 = _e800;
param_106 = 1.25f;
let _e808 = rich_f((&param_105), (&param_106));
let _e816 = c_7;
c_7 = mix(_e816, mix(((_e801 * smoothstep(_e781, ((_e781 - _e777) - _e777), _e776)) * (0.6f + (0.4f * _e762))), mix(vec3<f32>(0.95f, 0.925f, 0.87f), ((_e808 * _e800) * 0.3f), vec3(smoothstep((_e788 + _e777), (_e788 - _e777), _e776))), vec3(_e766)), vec3(_e778));
}
phi_5722_ = _e776;
phi_5720_ = _e778;
}
let _e822 = phi_5722_;
let _e824 = phi_5720_;
if !(_e453) {
param_107 = (floor((_e467 / vec2(max(1f, (_e458 * 0.0018518518f))))) + vec2((floor((_e498 * 12f)) * 17f)));
let _e836 = grain_f((&param_107));
let _e837 = (_e836 - 0.5f);
phi_5737_ = _e837;
if (_e765 != 0f) {
phi_5737_ = (_e837 * (1f - (0.5f * abs(_e765))));
}
let _e844 = phi_5737_;
let _e845 = c_7;
let _e855 = (_e845 + ((((_e845 * _e844) * 0.16f) * (1f - _e762)) + vec3(((_e844 * 0.02f) * smoothstep(0f, 0.15f, _e762)))));
c_7 = _e855;
return _e855;
}
let _e859 = max(1f, floor(((_e458 * 0.003125f) + 0.5f)));
let _e861 = (_e467 / vec2(_e859));
let _e862 = floor(_e861);
param_108 = _e862;
let _e865 = grain_f((&param_108));
param_109 = (_e862 + vec2<f32>(7.7f, 7.7f));
let _e868 = grain_f((&param_109));
let _e872 = fract((_e865 + ((_e498 * 0.03f) * (0.5f + _e868))));
let _e873 = (_e824 > 0f);
phi_5724_ = _e872;
if _e873 {
phi_5724_ = mix(_e872, _e822, _e824);
}
let _e876 = phi_5724_;
let _e879 = min((pow(_e762, 1.6f) * 1.6f), 0.9f);
phi_5731_ = smoothstep((_e876 - 0.03f), (_e876 + 0.03f), _e879);
if _e873 {
let _e884 = mix(0.03f, (161.2f / _e458), _e824);
phi_5731_ = smoothstep((_e876 - _e884), (_e876 + _e884), _e879);
}
let _e889 = phi_5731_;
if (_e859 < 1.5f) {
phi_5726_ = 1f;
} else {
param_110 = (_e862 + vec2<f32>(3.1f, 3.1f));
let _e892 = grain_f((&param_110));
param_111 = (_e862 + vec2<f32>(9.3f, 9.3f));
let _e894 = grain_f((&param_111));
phi_5726_ = smoothstep(0.7f, 0.35f, length(((fract(_e861) - vec2<f32>(0.5f, 0.5f)) + ((vec2<f32>(_e892, _e894) - vec2<f32>(0.5f, 0.5f)) * 0.7f))));
}
let _e902 = phi_5726_;
let _e903 = c_7;
let _e905 = c_7[0u];
let _e907 = c_7[1u];
let _e909 = c_7[2u];
let _e914 = (_e903 / vec3(max(max(_e905, max(_e907, _e909)), 0.001f)));
phi_5732_ = _e902;
if _e873 {
phi_5732_ = mix(_e902, 1f, _e824);
}
let _e917 = phi_5732_;
if (_e766 > 0f) {
let _e922 = min((smoothstep(0.1f, 0.95f, (1.02f - _e762)) * 1.25f), 0.97f);
let _e924 = mix(0.03f, (161.2f / _e458), _e824);
param_112 = _e914;
param_113 = 1.25f;
let _e925 = rich_f((&param_112), (&param_113));
param_114 = _e914;
param_115 = 1.3f;
let _e936 = rich_f((&param_114), (&param_115));
return mix((((_e936 * _e889) * _e917) * (0.72f + (0.28f * _e762))), mix(vec3<f32>(0.95f, 0.925f, 0.87f), ((_e925 * _e914) * 0.34f), vec3((smoothstep((_e876 - _e924), (_e876 + _e924), _e922) * mix(_e917, 1f, (_e922 * _e922))))), vec3(_e766));
}
param_116 = _e914;
param_117 = 1.3f;
let _e944 = rich_f((&param_116), (&param_117));
return (((_e944 * _e889) * _e917) * (0.72f + (0.28f * _e762)));
}
fn worldStand_f(p_5: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_118: f32;
var phi_5738_: f32;
let _e397 = given.uStand[0u];
param_118 = _e397;
let _e398 = rot_f((&param_118));
let _e399 = (*p_5);
(*p_5) = (_e398 * _e399);
let _e403 = given.uBend[0u];
if (_e403 > 1.5f) {
let _e405 = (6.2831855f / _e403);
let _e406 = (*p_5);
let _e407 = length(_e406);
if (_e407 > 0.00001f) {
let _e410 = (*p_5)[1u];
let _e412 = (*p_5)[0u];
phi_5738_ = atan2(_e410, _e412);
} else {
phi_5738_ = 0f;
}
let _e415 = phi_5738_;
let _e422 = abs(((_e415 - (floor((_e415 / _e405)) * _e405)) - (3.1415927f / _e403)));
(*p_5) = (vec2<f32>(cos(_e422), sin(_e422)) * _e407);
}
let _e429 = given.uBend[1u];
let _e431 = (*p_5);
let _e432 = (*p_5);
let _e437 = (*p_5);
(*p_5) = (_e437 * max(0.2f, (1f + ((0.55f * _e429) * dot(_e431, _e432)))));
let _e441 = given.uBend[2u];
let _e444 = (*p_5)[1u];
let _e447 = given.uTime;
let _e451 = (*p_5)[1u];
let _e459 = (*p_5)[0u];
let _e464 = (*p_5)[0u];
let _e473 = (*p_5);
(*p_5) = (_e473 + (vec2<f32>((sin(((_e444 * 9f) + (_e447 * 0.53f))) + (0.6f * sin(((_e451 * 21f) - (_e447 * 0.71f))))), (sin(((_e459 * 8f) - (_e447 * 0.47f))) + (0.6f * sin(((_e464 * 19f) + (_e447 * 0.67f)))))) * (0.02f * _e441)));
let _e475 = (*p_5);
let _e478 = given.uStand[3u];
let _e482 = given.uStand;
return ((_e475 / vec2(_e478)) + _e482.yz);
}
fn main_1() {
var param_119: vec2<f32>;
var param_120: vec2<f32>;
var param_121: vec3<f32>;
var param_122: vec2<f32>;
var param_123: vec3<f32>;
var param_124: f32;
var param_125: vec3<f32>;
var param_126: vec2<f32>;
var phi_5354_: vec2<f32>;
var phi_5355_: vec3<f32>;
let _e402 = gl_FragCoord_1[0u];
let _e405 = given.uRes[1u];
let _e407 = gl_FragCoord_1[1u];
let _e409 = gl_FragCoord_1;
let _e414 = vec4<f32>(_e402, (_e405 - _e407), _e409.z, _e409.w).xy;
let _e416 = given.uRes;
let _e420 = ((_e414 - (_e416 * 0.5f)) / vec2(_e405));
let _e422 = given.uSize;
let _e425 = (_e420 / vec2((0.5f + _e422)));
let _e427 = given.uWorld;
let _e428 = (_e427 > 0.5f);
phi_5354_ = _e425;
if _e428 {
param_119 = _e425;
let _e429 = worldStand_f((&param_119));
phi_5354_ = _e429;
}
let _e431 = phi_5354_;
param_120 = _e431;
let _e432 = render_f((&param_120));
let _e433 = max(_e432, vec3<f32>(0f, 0f, 0f));
phi_5355_ = _e433;
if _e428 {
param_121 = _e433;
param_122 = _e420;
let _e434 = worldColour_f((&param_121), (&param_122));
phi_5355_ = _e434;
}
let _e436 = phi_5355_;
param_123 = _e436;
let _e438 = given.uHue;
param_124 = _e438;
let _e439 = hueShift_f((&param_123), (&param_124));
param_125 = _e439;
let _e440 = grade_f((&param_125));
let _e442 = given.uTime;
param_126 = (_e414 + vec2((fract(_e442) * 91.7f)));
let _e447 = hash21_f((&param_126));
let _e452 = clamp((_e440 + vec3(((_e447 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e452.x, _e452.y, _e452.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
