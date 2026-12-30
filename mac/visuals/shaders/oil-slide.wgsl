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
var<private> osWorldly: bool;
@group(0) @binding(1)
var uMapT: texture_2d<f32>;
@group(0) @binding(2)
var uMapS: sampler;
var<private> oOwn: f32;
var<private> oOne: f32;
@group(0) @binding(0)
var<storage> given: U;
var<private> oPale: f32;
var<private> oInk: f32;
var<private> oMany: f32;
var<private> oGreat: f32;
var<private> oWhirl: f32;
var<private> oLong: f32;
var<private> osTap: vec2<f32>;
var<private> oFizz: f32;
var<private> oMatt: f32;
var<private> oRims: f32;
var<private> oFill: f32;
var<private> oFar: f32;
var<private> oRise: f32;
var<private> oShard: f32;
var<private> oRing: f32;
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
var phi_4895_: bool;
let _e398 = given.uCalm;
let _e399 = (_e398 <= 0f);
phi_4895_ = _e399;
if _e399 {
let _e401 = given.uPull;
phi_4895_ = (_e401 <= 0f);
}
let _e404 = phi_4895_;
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
var phi_5301_: f32;
var phi_5302_: vec3<f32>;
var phi_5303_: f32;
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
phi_5301_ = _e418;
if (_e421 > 0f) {
let _e423 = (*c_5);
(*c_5) = max((_e423 + vec3((_e421 * (1f - (2f * min(_e418, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e431 = (*c_5);
param_3 = _e431;
let _e432 = worldLight_f((&param_3));
phi_5301_ = _e432;
}
let _e434 = phi_5301_;
let _e436 = given.uToned;
if (_e436 > 0f) {
let _e438 = clamp(_e434, 0f, 1f);
if (_e438 < 0.5f) {
let _e442 = given.uTones[0i];
let _e445 = given.uTones[1i];
phi_5302_ = mix(_e442, _e445, vec3(smoothstep(0f, 0.5f, _e438)));
} else {
let _e451 = given.uTones[1i];
let _e454 = given.uTones[2i];
phi_5302_ = mix(_e451, _e454, vec3(smoothstep(0.5f, 1f, _e438)));
}
let _e459 = phi_5302_;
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
phi_5303_ = mix(1f, (1f - _e484), -(_e486));
} else {
phi_5303_ = mix(1f, _e484, _e486);
}
let _e493 = phi_5303_;
let _e494 = (*c_5);
let _e496 = given.uMist;
(*c_5) = mix(_e494, _e496.xyz, vec3(clamp((_e479 * mix(1f, (1.4f * _e493), abs(_e486))), 0f, 1f)));
}
let _e505 = (*c_5);
let _e507 = given.uEdge;
let _e508 = (*p_1);
return (_e505 * (1f - (_e507 * smoothstep(0.3f, 1.05f, length((_e508 * vec2<f32>(0.8f, 1.1f)))))));
}
fn osStuff_f(col: ptr<function, vec3<f32>>, take: ptr<function, vec3<f32>>, n: ptr<function, vec2<f32>>, d: ptr<function, f32>, deep: ptr<function, f32>, w: ptr<function, f32>, bub: ptr<function, f32>, lamp: ptr<function, vec3<f32>>) -> vec3<f32> {
var phi_5080_: vec2<f32>;
let _e401 = (*take);
let _e404 = exp((-(_e401) * 0.95f));
let _e405 = oMatt;
if (_e405 > 0f) {
let _e407 = (*n);
let _e408 = length(_e407);
let _e409 = (*deep);
let _e411 = (*w);
let _e415 = (*d);
if (_e408 > 0.0001f) {
let _e419 = (*n);
phi_5080_ = (((_e419 / vec2(_e408)) * (exp((-(_e409) / (_e411 * 9f))) * step(_e415, 0f))) * 0.95f);
} else {
phi_5080_ = vec2<f32>(0f, 0f);
}
let _e425 = phi_5080_;
let _e429 = normalize(vec3<f32>(_e425.x, _e425.y, 0.75f));
let _e435 = (*d);
let _e436 = (*w);
let _e441 = (*w);
let _e446 = (*d);
let _e455 = (*d);
let _e459 = (*col);
let _e460 = (*lamp);
let _e464 = oPale;
let _e467 = (*bub);
let _e471 = oMatt;
(*col) = mix(_e459, ((((((_e404 * (0.16f + (0.8f * clamp(dot(_e429, vec3<f32>(-0.5280169f, 0.62402f, 0.57601845f)), 0f, 1f)))) * (1f - ((0.6f * exp((-(max((_e435 + (0.6f * _e436)), 0f)) / (_e441 * 2f)))) * step(0f, _e446)))) + ((vec3<f32>(0.16f, 0.16f, 0.16f) * pow(clamp(dot(_e429, vec3<f32>(-0.31590557f, 0.40616432f, 0.857458f)), 0f, 1f), 50f)) * step(_e455, 0f))) * (vec3<f32>(0.35f, 0.35f, 0.35f) + (_e460 * 0.5f))) * mix(1f, 0.75f, _e464)) * (1f - (0.4f * _e467))), vec3(_e471));
}
let _e474 = oRims;
if (_e474 > 0f) {
let _e476 = (*d);
let _e478 = (*d);
let _e480 = (*w);
let _e481 = (*w);
let _e485 = exp(((-(_e476) * _e478) / ((_e480 * _e481) * 1.2f)));
let _e486 = (*d);
let _e489 = (*w);
let _e493 = (*d);
let _e495 = (exp((-(abs(_e486)) / (_e489 * 8f))) * step(_e493, 0f));
let _e499 = (*bub);
let _e504 = (*lamp);
let _e511 = (*lamp);
let _e514 = (*d);
let _e523 = (*bub);
let _e530 = (*col);
let _e531 = oPale;
let _e534 = oRims;
(*col) = mix(_e530, mix((((_e404 * ((((_e485 * 1.5f) + (0.3f * _e495)) + (_e499 * 0.9f)) + 0.035f)) * (vec3<f32>(0.5f, 0.5f, 0.5f) + (_e504 * 0.5f))) + vec3((_e485 * 0.12f))), ((_e511 * (vec3<f32>(0.5f, 0.5f, 0.5f) + (mix(vec3<f32>(1f, 1f, 1f), _e404, vec3(((0.25f + (0.5f * _e495)) + (0.25f * step(_e514, 0f))))) * 0.5f))) * (1f - (0.85f * clamp((_e485 + (_e523 * 0.8f)), 0f, 1f)))), vec3(_e531)), vec3(_e534));
}
let _e537 = (*col);
return _e537;
}
fn osGlow_f(q_1: ptr<function, vec2<f32>>) -> f32 {
let _e394 = (*q_1);
let _e395 = osTap;
let _e396 = (_e394 - _e395);
let _e398 = given.uHits;
let _e400 = given.uEnergy;
let _e404 = dot(_e396, _e396);
return ((_e398 * (0.6f + (0.9f * _e400))) * exp((_e404 * -34f)));
}
fn osRing_f(q_2: ptr<function, vec2<f32>>) -> f32 {
let _e394 = (*q_2);
let _e395 = osTap;
let _e400 = given.uHits;
let _e403 = ((length((_e394 - _e395)) - 0.06f) - (0.6f * (1f - _e400)));
let _e405 = given.uEnergy;
return ((_e400 * (0.6f + (0.9f * _e405))) * exp(((-(_e403) * _e403) * 1100f)));
}
fn osStep_f(a: ptr<function, f32>, b: ptr<function, f32>, x: ptr<function, f32>) -> f32 {
let _e396 = (*x);
let _e397 = (*a);
let _e399 = (*b);
let _e400 = (*a);
(*x) = clamp(((_e396 - _e397) / (_e399 - _e400)), 0f, 1f);
let _e404 = (*x);
let _e405 = (*x);
let _e407 = (*x);
return ((_e404 * _e405) * (3f - (2f * _e407)));
}
fn osLens_f(v: ptr<function, vec2<f32>>, r_1: ptr<function, f32>, b_1: ptr<function, f32>) -> vec3<f32> {
var param_5: f32;
var param_6: f32;
var param_7: f32;
let _e399 = (*v);
let _e401 = (*r_1);
let _e402 = (length(_e399) - _e401);
let _e403 = (*b_1);
let _e405 = (*b_1);
param_5 = _e405;
param_6 = -(_e403);
param_7 = _e402;
let _e406 = osStep_f((&param_5), (&param_6), (&param_7));
let _e407 = (*r_1);
let _e409 = (*b_1);
let _e411 = ((0.06f * _e407) + (0.8f * _e409));
let _e417 = (*v);
let _e418 = (*r_1);
let _e421 = (*r_1);
let _e423 = (*b_1);
let _e426 = ((_e417 + (vec2<f32>(-0.32f, 0.32f) * _e418)) / vec2(((0.36f * _e421) + _e423)));
return vec3<f32>(_e406, exp(((-(_e402) * _e402) / (_e411 * _e411))), (exp(-(dot(_e426, _e426))) * _e406));
}
fn hash11_f(n_1: ptr<function, f32>) -> f32 {
let _e394 = (*n_1);
return fract((sin((_e394 * 127.1f)) * 43758.547f));
}
fn osTake_f(house: ptr<function, vec3<f32>>, kind: ptr<function, vec3<f32>>, own: ptr<function, f32>) -> vec3<f32> {
let _e396 = (*kind);
let _e398 = (*kind)[0u];
let _e400 = (*kind)[1u];
let _e402 = (*kind)[2u];
let _e407 = (_e396 / vec3(max(max(_e398, max(_e400, _e402)), 0.05f)));
let _e408 = oOwn;
let _e409 = oOne;
let _e410 = max(_e408, _e409);
if (_e410 > 0f) {
let _e412 = (*house);
let _e415 = (*own);
return (-(log(clamp(mix(mix(_e412, ((_e407 * _e407) * _e407), vec3(_e415)), (_e407 * sqrt(max(_e407, vec3<f32>(0f, 0f, 0f)))), vec3(_e410)), vec3<f32>(0.012f, 0.012f, 0.012f), vec3<f32>(0.97f, 0.97f, 0.97f)))) * (1f + (0.25f * _e410)));
}
let _e429 = (*house);
let _e432 = (*own);
return -(log(clamp(mix(_e429, ((_e407 * _e407) * _e407), vec3(_e432)), vec3<f32>(0.012f, 0.012f, 0.012f), vec3<f32>(0.97f, 0.97f, 0.97f))));
}
fn osDyeOf_f(k: ptr<function, i32>) -> vec3<f32> {
var param_8: vec3<f32>;
var param_9: vec3<f32>;
var param_10: f32;
var param_11: vec3<f32>;
var param_12: vec3<f32>;
var param_13: f32;
var param_14: vec3<f32>;
var param_15: vec3<f32>;
var param_16: f32;
var param_17: vec3<f32>;
var param_18: vec3<f32>;
var param_19: f32;
var param_20: vec3<f32>;
var param_21: vec3<f32>;
var param_22: f32;
let _e409 = (*k);
if (_e409 == 0i) {
param_8 = vec3<f32>(0.01f, 0.56f, 0.68f);
let _e413 = given.uKind[0i];
param_9 = _e413;
param_10 = 0.35f;
let _e414 = osTake_f((&param_8), (&param_9), (&param_10));
return _e414;
}
let _e415 = (*k);
if (_e415 == 1i) {
param_11 = vec3<f32>(0.86f, 0.03f, 0.42f);
let _e419 = given.uKind[1i];
param_12 = _e419;
param_13 = 0.3f;
let _e420 = osTake_f((&param_11), (&param_12), (&param_13));
return _e420;
}
let _e421 = (*k);
if (_e421 == 2i) {
param_14 = vec3<f32>(1f, 0.5f, 0.02f);
let _e425 = given.uKind[2i];
param_15 = _e425;
param_16 = 0.3f;
let _e426 = osTake_f((&param_14), (&param_15), (&param_16));
return _e426;
}
let _e427 = (*k);
if (_e427 == 3i) {
param_17 = vec3<f32>(0.85f, 0.86f, 0.06f);
let _e431 = given.uKind[3i];
param_18 = _e431;
param_19 = 0.35f;
let _e432 = osTake_f((&param_17), (&param_18), (&param_19));
return _e432;
}
param_20 = vec3<f32>(1f, 0.1f, 0.03f);
let _e435 = given.uKind[4i];
param_21 = _e435;
param_22 = 0.4f;
let _e436 = osTake_f((&param_20), (&param_21), (&param_22));
return _e436;
}
fn osDye_f(k_1: ptr<function, i32>) -> vec3<f32> {
var param_23: i32;
var param_24: i32;
var param_25: i32;
var phi_5068_: vec3<f32>;
let _e397 = oOne;
if (_e397 > 0f) {
let _e399 = (*k_1);
param_23 = _e399;
let _e400 = osDyeOf_f((&param_23));
param_24 = 0i;
let _e401 = osDyeOf_f((&param_24));
let _e402 = (*k_1);
let _e407 = oOne;
phi_5068_ = mix(_e400, (_e401 * (0.35f + (0.42f * f32(_e402)))), vec3(_e407));
} else {
let _e410 = (*k_1);
param_25 = _e410;
let _e411 = osDyeOf_f((&param_25));
phi_5068_ = _e411;
}
let _e413 = phi_5068_;
return _e413;
}
fn osTapped_f(p_2: ptr<function, vec2<f32>>, b_2: ptr<function, f32>, take_1: ptr<function, vec3<f32>>, bu: ptr<function, vec3<f32>>) {
var param_26: f32;
var param_27: f32;
var param_28: f32;
var param_29: f32;
var param_30: f32;
var param_31: f32;
var o: vec3<f32>;
var param_32: i32;
var param_33: f32;
var param_34: f32;
var param_35: vec2<f32>;
var param_36: f32;
var param_37: f32;
var st: vec3<f32>;
var param_38: vec2<f32>;
var param_39: f32;
var param_40: f32;
var phi_5079_: i32;
let _e415 = given.uHits;
if (_e415 < 0.01f) {
return;
}
let _e417 = (1f - _e415);
param_26 = 1f;
param_27 = 0.8f;
param_28 = _e415;
let _e418 = osStep_f((&param_26), (&param_27), (&param_28));
param_29 = 0f;
param_30 = 0.25f;
param_31 = _e415;
let _e419 = osStep_f((&param_29), (&param_30), (&param_31));
o = vec3<f32>(0f, 0f, 0f);
param_32 = 4i;
let _e421 = osDye_f((&param_32));
let _e422 = (_e421 * 0.8f);
let _e423 = (*p_2);
let _e424 = osTap;
let _e425 = (_e423 - _e424);
phi_5079_ = 0i;
loop {
let _e427 = phi_5079_;
if (_e427 < 9i) {
let _e429 = f32(_e427);
param_33 = (_e429 + 3f);
let _e431 = hash11_f((&param_33));
let _e433 = (_e429 + (0.7f * _e431));
let _e435 = (_e433 * 0.69813174f);
let _e444 = o;
param_34 = (_e431 * 9f);
let _e447 = hash11_f((&param_34));
param_35 = (_e425 - (vec2<f32>(cos(_e435), sin(_e435)) * (0.05f + ((0.05f + (0.2f * _e431)) * _e417))));
param_36 = ((0.012f + (0.022f * _e447)) * (0.3f + (0.7f * _e415)));
let _e453 = (*b_2);
param_37 = _e453;
let _e454 = osLens_f((&param_35), (&param_36), (&param_37));
o = max(_e444, _e454);
continue;
} else {
break;
}
continuing {
phi_5079_ = (_e427 + 1i);
}
}
let _e457 = o;
o = (_e457 * (_e418 * _e419));
let _e461 = (*b_2);
param_38 = _e425;
param_39 = (0.12f + (0.07f * _e417));
param_40 = (_e461 + (0.03f * _e417));
let _e464 = osLens_f((&param_38), (&param_39), (&param_40));
let _e466 = ((_e464 * _e415) * _e415);
st = _e466;
let _e467 = (*take_1);
let _e469 = o[0u];
(*take_1) = mix(_e467, _e422, vec3(_e469));
let _e472 = (*take_1);
let _e473 = (*take_1);
let _e477 = st[0u];
(*take_1) = mix(_e472, ((_e473 * 0.4f) + _e422), vec3(_e477));
let _e480 = (*bu);
let _e481 = o;
(*bu) = max(max(_e480, _e481), (_e466 * vec3<f32>(1f, 0.7f, 0.12f)));
return;
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_376_: bool;
var phi_383_: bool;
var phi_390_: bool;
let _e395 = (*uv)[0u];
let _e396 = (_e395 < 0f);
phi_376_ = _e396;
if !(_e396) {
let _e398 = (*uv)[0u];
phi_376_ = (_e398 > 1f);
}
let _e401 = phi_376_;
phi_383_ = _e401;
if !(_e401) {
let _e404 = (*uv)[1u];
phi_383_ = (_e404 < 0f);
}
let _e407 = phi_383_;
phi_390_ = _e407;
if !(_e407) {
let _e410 = (*uv)[1u];
phi_390_ = (_e410 > 1f);
}
let _e413 = phi_390_;
if _e413 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e414 = (*uv);
let _e415 = textureSample(uMapT, uMapS, _e414);
return _e415;
}
fn hash22_f(p_3: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_41: vec2<f32>;
var param_42: vec2<f32>;
let _e396 = (*p_3);
param_41 = _e396;
let _e397 = hash21_f((&param_41));
let _e398 = (*p_3);
param_42 = ((_e398 + vec2(_e397)) + vec2<f32>(17.3f, 17.3f));
let _e402 = hash21_f((&param_42));
return vec2<f32>(_e397, _e402);
}
fn rot_f(a_1: ptr<function, f32>) -> mat2x2<f32> {
let _e394 = (*a_1);
let _e395 = cos(_e394);
let _e396 = (*a_1);
let _e397 = sin(_e396);
return mat2x2<f32>(vec2<f32>(_e395, -(_e397)), vec2<f32>(_e397, _e395));
}
fn osBubbles_f(p_4: ptr<function, vec2<f32>>, n_2: ptr<function, f32>, seed: ptr<function, f32>, b_3: ptr<function, f32>) -> vec4<f32> {
var param_43: f32;
var param_44: vec2<f32>;
var param_45: vec2<f32>;
var at: vec2<f32>;
var param_46: f32;
var param_47: vec2<f32>;
var param_48: f32;
var param_49: f32;
var param_50: f32;
var param_51: f32;
var param_52: f32;
var param_53: f32;
var param_54: vec2<f32>;
var param_55: f32;
var param_56: f32;
var param_57: f32;
var param_58: f32;
var param_59: f32;
var phi_5076_: f32;
var phi_5075_: f32;
var phi_5078_: vec4<f32>;
let _e415 = (*seed);
param_43 = (0.5f + _e415);
let _e417 = rot_f((&param_43));
let _e418 = (*p_4);
let _e420 = (*n_2);
let _e422 = (*seed);
let _e425 = (((_e417 * _e418) * _e420) + vec2((_e422 * 17f)));
let _e426 = floor(_e425);
let _e429 = (*seed);
param_44 = (_e426 + vec2((_e429 * 31f)));
let _e433 = hash21_f((&param_44));
let _e434 = (*seed);
param_45 = (_e426 + vec2((_e434 * 11f)));
let _e438 = hash22_f((&param_45));
let _e441 = (*seed);
let _e445 = (*seed);
param_46 = (0.5f + _e445);
let _e447 = rot_f((&param_46));
let _e449 = (*n_2);
let _e451 = ((((_e426 + vec2<f32>(0.5f, 0.5f)) - vec2((_e441 * 17f))) * _e447) / vec2(_e449));
at = _e451;
let _e453 = at[0u];
let _e457 = at[1u];
param_47 = vec2<f32>((0.5f + (_e453 * 0.62f)), (0.5f - _e457));
let _e460 = piece_f((&param_47));
let _e463 = (*seed);
let _e467 = given.uTime;
let _e472 = (*seed);
param_48 = -0.1f;
param_49 = 0.5f;
param_50 = (sin(((dot(_e451, vec2<f32>(7f, 4f)) + (_e463 * 5f)) + (_e467 * 0.03f))) * sin((dot(_e451, vec2<f32>(-5f, 9f)) + (_e472 * 3f))));
let _e477 = osStep_f((&param_48), (&param_49), (&param_50));
let _e484 = given.uBands[i32((fract((_e433 * 7f)) * 15.99f))];
let _e485 = osWorldly;
phi_5076_ = _e477;
phi_5075_ = _e433;
if _e485 {
let _e486 = oFizz;
let _e489 = oFizz;
phi_5076_ = mix(_e477, 1f, _e486);
phi_5075_ = mix(_e433, sqrt(_e433), _e489);
}
let _e492 = phi_5076_;
let _e494 = phi_5075_;
param_51 = 0.35f;
param_52 = 0.75f;
param_53 = ((_e494 + (0.25f * _e484)) + (0.6f * _e460.w));
let _e505 = osStep_f((&param_51), (&param_52), (&param_53));
let _e512 = min(((((0.02f + ((((0.26f * _e494) * _e494) * _e494) * _e494)) * _e492) * _e505) * ((0.75f + (0.5f * _e484)) + (0.5f * _e460.w))), 0.4f);
let _e526 = (*n_2);
let _e527 = (_e512 / _e526);
if (_e527 < 0.0012f) {
phi_5078_ = vec4<f32>(0f, 0f, 0f, 0f);
} else {
let _e529 = (*n_2);
let _e532 = (*n_2);
param_54 = ((((_e425 - _e426) - vec2<f32>(0.5f, 0.5f)) / vec2(_e529)) - ((((_e438 - vec2<f32>(0.5f, 0.5f)) * (0.9f - (2f * _e512))) + (sin((vec2(((_e467 * (0.2f + (0.3f * _e494))) + (_e494 * 40f))) + vec2<f32>(0f, 1.7f))) * 0.04f)) / vec2(_e532)));
param_55 = _e527;
let _e536 = (*b_3);
param_56 = _e536;
let _e537 = osLens_f((&param_54), (&param_55), (&param_56));
param_57 = 0.0012f;
param_58 = 0.003f;
param_59 = _e527;
let _e538 = osStep_f((&param_57), (&param_58), (&param_59));
let _e539 = (_e537 * _e538);
phi_5078_ = vec4<f32>(_e539.x, _e539.y, _e539.z, fract((_e494 * 23f)));
}
let _e547 = phi_5078_;
return _e547;
}
fn osMore_f(q_3: ptr<function, vec2<f32>>, b_4: ptr<function, f32>, take_2: ptr<function, vec3<f32>>, bu_1: ptr<function, vec3<f32>>) {
var more: vec3<f32>;
var param_60: vec2<f32>;
var param_61: f32;
var param_62: f32;
var param_63: f32;
var param_64: vec2<f32>;
var param_65: f32;
var param_66: f32;
var param_67: f32;
let _e406 = (*q_3);
param_60 = (_e406 + vec2<f32>(0.11f, 0.11f));
param_61 = 11f;
param_62 = 4f;
let _e408 = (*b_4);
param_63 = _e408;
let _e409 = osBubbles_f((&param_60), (&param_61), (&param_62), (&param_63));
let _e411 = (*q_3);
param_64 = (_e411 - vec2<f32>(0.17f, 0.17f));
param_65 = 27f;
param_66 = 6f;
let _e413 = (*b_4);
param_67 = _e413;
let _e414 = osBubbles_f((&param_64), (&param_65), (&param_66), (&param_67));
let _e417 = oFizz;
let _e418 = (max(_e409.xyz, _e414.xyz) * _e417);
more = _e418;
let _e419 = (*take_2);
let _e420 = (*take_2);
let _e423 = more[0u];
(*take_2) = mix(_e419, (_e420 * 0.3f), vec3(_e423));
let _e426 = (*bu_1);
(*bu_1) = max(_e426, _e418);
return;
}
fn osWater_f(take_3: ptr<function, vec3<f32>>) -> vec3<f32> {
var param_68: i32;
var param_69: i32;
let _e396 = oOwn;
if (_e396 > 0f) {
let _e398 = (*take_3);
param_68 = 4i;
let _e399 = osDyeOf_f((&param_68));
let _e402 = (*take_3);
let _e405 = oOwn;
(*take_3) = mix(_e398, (((_e399 * 0.8f) + vec3<f32>(0.5f, 0.5f, 0.5f)) * dot(_e402, vec3<f32>(0.3f, 0.3f, 0.3f))), vec3(_e405));
}
let _e408 = oOne;
if (_e408 > 0f) {
let _e410 = (*take_3);
param_69 = 0i;
let _e411 = osDyeOf_f((&param_69));
let _e414 = (*take_3);
let _e417 = oOne;
(*take_3) = mix(_e410, (((_e411 * 0.8f) + vec3<f32>(0.4f, 0.4f, 0.4f)) * dot(_e414, vec3<f32>(0.28f, 0.28f, 0.28f))), vec3(_e417));
}
let _e420 = (*take_3);
let _e421 = oPale;
let _e425 = oPale;
let _e428 = oInk;
return (((_e420 * (1f - (0.95f * _e421))) + (vec3<f32>(0.045f, 0.06f, 0.085f) * _e425)) * (1f + (1.6f * _e428)));
}
fn smin_f(a_2: ptr<function, f32>, b_5: ptr<function, f32>, k_2: ptr<function, f32>) -> f32 {
let _e396 = (*b_5);
let _e397 = (*a_2);
let _e400 = (*k_2);
let _e403 = clamp((0.5f + ((0.5f * (_e396 - _e397)) / _e400)), 0f, 1f);
let _e404 = (*b_5);
let _e405 = (*a_2);
let _e407 = (*k_2);
return (mix(_e404, _e405, _e403) - ((_e407 * _e403) * (1f - _e403)));
}
fn noise_f(p_5: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_70: vec2<f32>;
var param_71: vec2<f32>;
var param_72: vec2<f32>;
var param_73: vec2<f32>;
let _e399 = (*p_5);
let _e400 = floor(_e399);
let _e401 = (*p_5);
let _e402 = fract(_e401);
f = ((_e402 * _e402) * (vec2<f32>(3f, 3f) - (_e402 * 2f)));
param_70 = _e400;
let _e407 = hash21_f((&param_70));
param_71 = (_e400 + vec2<f32>(1f, 0f));
let _e409 = hash21_f((&param_71));
let _e411 = f[0u];
param_72 = (_e400 + vec2<f32>(0f, 1f));
let _e414 = hash21_f((&param_72));
param_73 = (_e400 + vec2<f32>(1f, 1f));
let _e416 = hash21_f((&param_73));
let _e417 = f[0u];
let _e420 = f[1u];
return mix(mix(_e407, _e409, _e411), mix(_e414, _e416, _e417), _e420);
}
fn osSway_f(x_1: ptr<function, vec4<f32>>) -> vec4<f32> {
let _e394 = (*x_1);
(*x_1) = abs(((fract(_e394) * 2f) - vec4<f32>(1f, 1f, 1f, 1f)));
let _e399 = (*x_1);
let _e400 = (*x_1);
let _e402 = (*x_1);
return (((_e399 * _e400) * (vec4<f32>(6f, 6f, 6f, 6f) - (_e402 * 4f))) - vec4<f32>(1f, 1f, 1f, 1f));
}
fn osHash_f(x_2: ptr<function, vec4<f32>>, y: ptr<function, vec4<f32>>) -> vec4<f32> {
let _e395 = (*x_2);
(*x_2) = fract((_e395 * 105.354f));
let _e398 = (*y);
(*y) = fract((_e398 * 406.228f));
let _e401 = (*x_2);
let _e402 = (*x_2);
let _e405 = (*y);
let _e406 = (*y);
let _e409 = ((_e401 * (_e402 + vec4<f32>(47.04f, 47.04f, 47.04f, 47.04f))) + (_e405 * (_e406 + vec4<f32>(47.04f, 47.04f, 47.04f, 47.04f))));
let _e410 = (*x_2);
let _e412 = (*y);
return fract(((_e410 + _e409) * (_e412 + _e409)));
}
fn osRock_f() -> vec2<f32> {
let _e394 = given.uCue;
let _e395 = clamp(_e394, 0f, 1f);
let _e400 = given.uLow;
let _e404 = given.uTime;
return ((vec2<f32>((0.03f * sin((_e404 * 0.41f))), (0.02f * sin(((_e404 * 0.33f) + 1f)))) * (0.2f + (0.8f * _e400))) + (vec2<f32>(0.045f, -0.02f) * ((4f * _e395) * (1f - _e395))));
}
fn osShiver_f(p_6: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_74: f32;
var param_75: f32;
var param_76: f32;
let _e398 = given.uHits;
if (_e398 < 0.01f) {
return vec2<f32>(0f, 0f);
}
let _e400 = (*p_6);
let _e401 = osTap;
let _e402 = (_e400 - _e401);
let _e404 = (length(_e402) + 0.001f);
let _e405 = (1f - _e398);
let _e407 = (_e404 - (0.62f * _e405));
param_74 = 0f;
param_75 = 0.08f;
param_76 = _e404;
let _e421 = osStep_f((&param_74), (&param_75), (&param_76));
return (((((((_e402 / vec2(_e404)) * _e398) * _e405) * 0.07f) * sin((_e407 * 50f))) * exp(((-(_e407) * _e407) * 160f))) * _e421);
}
fn osShow_f(c_6: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e394 = (*c_6);
return pow((vec3<f32>(1f, 1f, 1f) - exp(-(max(_e394, vec3<f32>(0f, 0f, 0f))))), vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn osWall_f(p_7: ptr<function, vec2<f32>>, out: ptr<function, f32>, spill: ptr<function, vec3<f32>>) -> vec3<f32> {
var param_77: vec2<f32>;
var param_78: vec2<f32>;
let _e398 = (*p_7);
param_77 = (_e398 * 90f);
let _e400 = noise_f((&param_77));
let _e402 = (*p_7);
param_78 = (_e402 * 13f);
let _e404 = noise_f((&param_78));
let _e406 = (0.85f + ((0.3f * _e400) * _e404));
let _e407 = oPale;
if (_e407 > 0f) {
let _e409 = (*p_7);
let _e410 = (_e409 - vec2<f32>(-0.2f, 0.25f));
let _e411 = dot(_e410, _e410);
let _e421 = (*out);
let _e428 = (*spill);
let _e430 = (*out);
let _e437 = oPale;
return mix(((((_e428 * 0.035f) * exp((_e430 * -7f))) + vec3<f32>(0.0045f, 0.0038f, 0.005f)) * _e406), (((vec3<f32>(1f, 0.97f, 0.9f) * (0.85f + (0.75f * exp((_e411 * -1.2f))))) * (0.94f + (0.06f * _e406))) * (1f - (0.35f * exp((_e421 * -16f))))), vec3(_e437));
}
let _e440 = (*spill);
let _e442 = (*out);
return ((((_e440 * 0.035f) * exp((_e442 * -7f))) + vec3<f32>(0.0045f, 0.0038f, 0.005f)) * _e406);
}
fn osFoam_f(p_8: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_79: vec2<f32>;
var param_80: f32;
var param_81: vec3<f32>;
var param_82: vec3<f32>;
var param_83: f32;
var param_84: f32;
var param_85: f32;
var param_86: vec2<f32>;
var v_1: vec2<f32>;
var param_87: f32;
var z: vec2<f32>;
var g: vec2<f32>;
var base: vec2<f32>;
var param_88: vec4<f32>;
var param_89: vec4<f32>;
var h2_: vec4<f32>;
var param_90: vec4<f32>;
var param_91: vec4<f32>;
var X: array<vec4<f32>, 4>;
var param_92: vec4<f32>;
var Y: array<vec4<f32>, 4>;
var param_93: vec4<f32>;
var size: vec4<f32>;
var param_94: vec4<f32>;
var H: array<vec4<f32>, 4>;
var M: array<vec4<f32>, 4>;
var param_95: f32;
var param_96: f32;
var param_97: f32;
var param_98: f32;
var param_99: f32;
var param_100: f32;
var param_101: vec2<f32>;
var param_102: vec2<f32>;
var param_103: f32;
var param_104: f32;
var param_105: f32;
var param_106: i32;
var param_107: i32;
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
var param_123: vec3<f32>;
var param_124: f32;
var param_125: f32;
var param_126: f32;
var param_127: f32;
var param_128: f32;
var param_129: f32;
var param_130: i32;
var bu_2: vec3<f32>;
var param_131: vec2<f32>;
var param_132: f32;
var param_133: f32;
var param_134: f32;
var param_135: vec2<f32>;
var param_136: f32;
var param_137: vec3<f32>;
var param_138: vec3<f32>;
var param_139: vec2<f32>;
var param_140: f32;
var param_141: vec3<f32>;
var param_142: vec3<f32>;
var param_143: vec2<f32>;
var param_144: vec2<f32>;
var param_145: vec3<f32>;
var param_146: vec3<f32>;
var param_147: vec2<f32>;
var param_148: f32;
var param_149: f32;
var param_150: f32;
var param_151: f32;
var param_152: vec3<f32>;
var param_153: vec2<f32>;
var param_154: vec2<f32>;
var param_155: f32;
var param_156: f32;
var param_157: f32;
var param_158: vec3<f32>;
var phi_5228_: vec3<f32>;
var phi_3235_: bool;
var phi_5229_: vec2<f32>;
var phi_5231_: f32;
var phi_5286_: f32;
var phi_5254_: vec2<f32>;
var phi_5250_: f32;
var phi_5244_: f32;
var phi_5232_: i32;
var phi_5289_: f32;
var phi_5287_: i32;
var phi_5295_: vec2<f32>;
var phi_5293_: f32;
var phi_5291_: f32;
var phi_5298_: f32;
var phi_5296_: vec2<f32>;
var phi_5294_: f32;
var phi_5292_: f32;
var phi_5237_: f32;
var phi_5236_: vec2<f32>;
var phi_5235_: f32;
var phi_5234_: f32;
var phi_5233_: i32;
var local: f32;
var local_1: f32;
var local_2: f32;
var local_3: f32;
var local_4: f32;
var local_5: f32;
var local_6: f32;
var local_7: f32;
var local_8: vec2<f32>;
var local_9: f32;
var phi_5238_: f32;
var local_10: f32;
var phi_5245_: f32;
var local_11: f32;
var local_12: f32;
var local_13: f32;
var local_14: vec2<f32>;
var phi_5271_: vec3<f32>;
var local_15: f32;
var phi_5264_: f32;
var local_16: f32;
var local_17: f32;
var phi_5267_: f32;
var phi_5265_: vec3<f32>;
var phi_5276_: vec3<f32>;
var phi_5277_: vec3<f32>;
var phi_5279_: f32;
var phi_5284_: vec3<f32>;
var local_18: f32;
var local_19: vec2<f32>;
var local_20: f32;
var local_21: f32;
var local_22: f32;
var local_23: vec2<f32>;
var local_24: f32;
var local_25: f32;
var local_26: f32;
var local_27: vec2<f32>;
var local_28: f32;
var local_29: f32;
let _e485 = oFill;
let _e487 = (1f + (1.3f * _e485));
let _e488 = (0.71f * _e487);
let _e489 = oFar;
if (_e489 > 0f) {
let _e491 = (*p_8);
let _e492 = oFar;
let _e496 = oFar;
(*p_8) = ((_e491 * (1f + (0.85f * _e492))) + (vec2<f32>(-0.12f, 0.2f) * _e496));
}
let _e499 = (*p_8);
let _e501 = length((_e499 - vec2<f32>(-0.12f, 0.2f)));
if (_e501 > (_e488 - 0.05f)) {
let _e507 = given.uLevel;
let _e510 = (*p_8);
param_79 = _e510;
param_80 = max((_e501 - _e488), 0f);
param_81 = (vec3<f32>(0.5f, 0.42f, 0.5f) * (0.4f + _e507));
let _e511 = osWall_f((&param_79), (&param_80), (&param_81));
phi_5228_ = _e511;
} else {
phi_5228_ = vec3<f32>(0f, 0f, 0f);
}
let _e513 = phi_5228_;
if (_e501 > (_e488 + 0.04f)) {
param_82 = _e513;
let _e516 = osShow_f((&param_82));
return _e516;
}
param_83 = 0.35f;
param_84 = 0.74f;
param_85 = (_e501 / _e487);
let _e518 = osStep_f((&param_83), (&param_84), (&param_85));
let _e521 = given.uRes[1u];
let _e524 = given.uTone;
let _e530 = given.uSpace;
let _e533 = (((1f / _e521) + mix(0.0015f, 0.0004f, _e524)) + (((0.008f * _e518) * _e518) * (0.5f + _e530)));
let _e534 = (*p_8);
let _e535 = (*p_8);
param_86 = _e535;
let _e536 = osShiver_f((&param_86));
let _e538 = osRock_f();
let _e540 = ((_e534 + _e536) - (_e538 * 0.6f));
let _e541 = osWorldly;
phi_3235_ = _e541;
if _e541 {
let _e542 = oWhirl;
let _e543 = oLong;
phi_3235_ = ((_e542 + _e543) > 0f);
}
let _e547 = phi_3235_;
phi_5229_ = _e540;
if _e547 {
v_1 = (_e540 - vec2<f32>(0.02f, 0.02f));
let _e549 = oWhirl;
if (_e549 > 0f) {
let _e551 = oWhirl;
let _e552 = v_1;
let _e553 = dot(_e552, _e552);
let _e559 = given.uTime;
param_87 = (_e551 * ((3.2f * exp((_e553 * -5.5f))) + (0.02f * _e559)));
let _e563 = rot_f((&param_87));
let _e564 = v_1;
v_1 = (_e563 * _e564);
}
let _e566 = oLong;
if (_e566 > 0f) {
let _e568 = v_1;
let _e569 = oLong;
let _e573 = oLong;
let _e575 = v_1[1u];
v_1 = ((_e568 * mix(vec2<f32>(1f, 1f), vec2<f32>(1.5f, 0.45f), vec2(_e569))) + (vec2<f32>((0.05f * sin((_e575 * 7f))), 0f) * _e573));
}
let _e582 = v_1;
phi_5229_ = _e582;
}
let _e584 = phi_5229_;
let _e588 = given.uTime;
let _e594 = ((_e584 + (sin(((_e584.yx * 6f) + (vec2<f32>(0.08f, -0.06f) * _e588))) * 0.02f)) - vec2<f32>(0.3f, -0.92f));
z = _e594;
let _e596 = max(length(_e594), 0.05f);
let _e597 = osWorldly;
phi_5231_ = 8.5f;
if _e597 {
let _e598 = oMany;
let _e600 = oGreat;
phi_5231_ = (8.5f * exp2(((0.85f * _e598) - (0.95f * _e600))));
}
let _e606 = phi_5231_;
let _e607 = (_e596 / _e606);
let _e610 = z[0u];
let _e612 = z[1u];
g = (vec2<f32>(log(_e596), atan2(_e610, _e612)) * _e606);
let _e617 = given.uTravel;
let _e620 = ((_e617 * 0.03f) + (_e588 * 0.02f));
let _e626 = g[0u];
g[0u] = (_e626 + (_e620 - (floor((_e620 / 289f)) * 289f)));
let _e628 = oRise;
if (_e628 > 0f) {
let _e631 = oRise;
let _e632 = ((_e588 * 0.06f) * _e631);
let _e639 = g;
g = (_e639 + vec2<f32>(-((_e632 - (floor((_e632 / 289f)) * 289f))), 0f));
}
let _e641 = g;
base = floor((_e641 - vec2<f32>(0.5f, 0.5f)));
let _e645 = base[0u];
let _e647 = (vec4(_e645) + vec4<f32>(-1f, 0f, 1f, 2f));
let _e651 = (_e647 - (floor((_e647 / vec4<f32>(289f, 289f, 289f, 289f))) * vec4<f32>(289f, 289f, 289f, 289f)));
phi_5286_ = 9f;
phi_5254_ = vec2<f32>(0f, 0f);
phi_5250_ = 0f;
phi_5244_ = 0f;
phi_5232_ = 0i;
loop {
let _e653 = phi_5286_;
let _e655 = phi_5254_;
let _e657 = phi_5250_;
let _e659 = phi_5244_;
let _e661 = phi_5232_;
local = _e653;
local_1 = _e653;
local_2 = _e653;
local_3 = _e653;
local_10 = _e659;
local_11 = _e659;
local_12 = _e659;
local_13 = _e657;
local_14 = _e655;
local_15 = _e659;
local_16 = _e659;
local_17 = _e659;
if (_e661 < 4i) {
let _e664 = base[1u];
let _e667 = ((_e664 - 1f) + f32(_e661));
let _e669 = vec4((_e667 + 40f));
param_88 = _e651;
param_89 = _e669;
let _e670 = osHash_f((&param_88), (&param_89));
param_90 = ((_e651 + _e670) + vec4<f32>(17.3f, 17.3f, 17.3f, 17.3f));
param_91 = ((_e669 + _e670) + vec4<f32>(17.3f, 17.3f, 17.3f, 17.3f));
let _e675 = osHash_f((&param_90), (&param_91));
h2_ = _e675;
let _e677 = h2_[0u];
let _e682 = given.uBands[i32((_e677 * 15.99f))];
let _e684 = h2_[1u];
let _e689 = given.uBands[i32((_e684 * 15.99f))];
let _e691 = h2_[2u];
let _e696 = given.uBands[i32((_e691 * 15.99f))];
let _e698 = h2_[3u];
let _e703 = given.uBands[i32((_e698 * 15.99f))];
let _e705 = g[0u];
param_92 = (((vec4<f32>(0.03f, 0.03f, 0.03f, 0.03f) + (_e670 * 0.03f)) * _e588) + (_e675 * 6f));
let _e717 = osSway_f((&param_92));
X[_e661] = ((((_e647 - vec4(_e705)) + vec4<f32>(0.5f, 0.5f, 0.5f, 0.5f)) + ((_e670 - vec4<f32>(0.5f, 0.5f, 0.5f, 0.5f)) * 0.85f)) + (_e717 * 0.06f));
let _e722 = g[1u];
param_93 = (((vec4<f32>(0.03f, 0.03f, 0.03f, 0.03f) + (_e675 * 0.03f)) * _e588) + (_e670 * 6f));
let _e734 = osSway_f((&param_93));
Y[_e661] = ((vec4(((_e667 - _e722) + 0.5f)) + ((_e675 - vec4<f32>(0.5f, 0.5f, 0.5f, 0.5f)) * 0.85f)) + (_e734 * 0.06f));
param_94 = (vec4((_e588 * 0.11f)) + (_e675 * 5f));
let _e747 = osSway_f((&param_94));
let _e749 = ((((_e670 * 0.55f) * _e670) * _e670) + ((vec4<f32>(0.02f, 0.02f, 0.02f, 0.02f) + (vec4<f32>(_e682, _e689, _e696, _e703) * 0.07f)) * _e747));
size = _e749;
H[_e661] = _e675;
let _e751 = X[_e661];
let _e752 = X[_e661];
let _e754 = Y[_e661];
let _e755 = Y[_e661];
M[_e661] = (((_e751 * _e752) + (_e754 * _e755)) - _e749);
phi_5289_ = _e653;
phi_5287_ = 0i;
phi_5295_ = _e655;
phi_5293_ = _e657;
phi_5291_ = _e659;
loop {
let _e761 = phi_5289_;
let _e763 = phi_5287_;
let _e765 = phi_5295_;
let _e767 = phi_5293_;
let _e769 = phi_5291_;
local_18 = _e761;
local_19 = _e765;
local_20 = _e767;
local_21 = _e769;
if (_e763 < 4i) {
let _e773 = M[_e661][_e763];
phi_5298_ = _e761;
phi_5296_ = _e765;
phi_5294_ = _e767;
phi_5292_ = _e769;
if (_e773 < _e761) {
let _e775 = M[_e661][_e763];
let _e778 = X[_e661][_e763];
let _e781 = Y[_e661][_e763];
let _e784 = size[_e763];
let _e786 = h2_[_e763];
phi_5298_ = _e775;
phi_5296_ = vec2<f32>(_e778, _e781);
phi_5294_ = _e784;
phi_5292_ = _e786;
}
let _e788 = phi_5298_;
let _e790 = phi_5296_;
let _e792 = phi_5294_;
let _e794 = phi_5292_;
local_22 = _e788;
local_23 = _e790;
local_24 = _e792;
local_25 = _e794;
continue;
} else {
break;
}
continuing {
let _e1271 = local_22;
phi_5289_ = _e1271;
phi_5287_ = (_e763 + 1i);
let _e1275 = local_23;
phi_5295_ = _e1275;
let _e1278 = local_24;
phi_5293_ = _e1278;
let _e1281 = local_25;
phi_5291_ = _e1281;
}
}
continue;
} else {
break;
}
continuing {
let _e1258 = local_18;
phi_5286_ = _e1258;
let _e1261 = local_19;
phi_5254_ = _e1261;
let _e1264 = local_20;
phi_5250_ = _e1264;
let _e1267 = local_21;
phi_5244_ = _e1267;
phi_5232_ = (_e661 + 1i);
}
}
let _e797 = oShard;
let _e799 = (4.5f + (9f * _e797));
phi_5237_ = -1f;
phi_5236_ = vec2<f32>(0f, 0f);
phi_5235_ = 0f;
phi_5234_ = 0f;
phi_5233_ = 0i;
loop {
let _e801 = phi_5237_;
let _e803 = phi_5236_;
let _e805 = phi_5235_;
let _e807 = phi_5234_;
let _e809 = phi_5233_;
local_4 = _e805;
local_5 = _e807;
local_6 = _e807;
local_7 = _e807;
local_8 = _e803;
local_9 = _e801;
if (_e809 < 4i) {
let _e812 = M[_e809];
let _e814 = local;
let _e816 = local_1;
let _e818 = local_2;
let _e820 = local_3;
let _e824 = exp(((vec4<f32>(_e814, _e816, _e818, _e820) - _e812) * _e799));
let _e826 = ((_e824 * _e824) * _e824);
let _e828 = H[_e809];
let _e836 = X[_e809];
let _e839 = Y[_e809];
local_26 = (_e801 + dot(_e824, vec4<f32>(1f, 1f, 1f, 1f)));
local_27 = (_e803 - vec2<f32>(dot(_e826, _e836), dot(_e826, _e839)));
local_28 = (_e805 + dot(_e826, _e828));
local_29 = (_e807 + dot(_e826, vec4<f32>(1f, 1f, 1f, 1f)));
continue;
} else {
break;
}
continuing {
let _e1288 = local_26;
phi_5237_ = _e1288;
let _e1291 = local_27;
phi_5236_ = _e1291;
let _e1294 = local_28;
phi_5235_ = _e1294;
let _e1297 = local_29;
phi_5234_ = _e1297;
phi_5233_ = (_e809 + 1i);
}
}
let _e845 = local_4;
let _e847 = local_5;
let _e848 = (_e845 / _e847);
let _e850 = local_6;
let _e852 = local_7;
let _e855 = local_8;
let _e856 = (_e855 / vec2<f32>(_e850, _e852));
let _e858 = local_9;
let _e863 = (-(log(max(_e858, 0.000001f))) / (2f * _e799));
param_95 = 1.35f;
param_96 = 0.45f;
param_97 = _e596;
let _e864 = osStep_f((&param_95), (&param_96), (&param_97));
let _e868 = given.uLevel;
let _e871 = ((0.015f + (0.11f * _e864)) * (1.15f - (0.5f * _e868)));
let _e872 = osWorldly;
phi_5238_ = _e871;
if _e872 {
let _e876 = oShard;
let _e877 = oRims;
phi_5238_ = mix(_e871, (0.05f + (0.02f * (1f - _e868))), max(_e876, (0.7f * _e877)));
}
let _e882 = phi_5238_;
let _e884 = ((_e882 - _e863) * _e607);
let _e885 = -(_e533);
param_98 = _e533;
param_99 = _e885;
param_100 = _e884;
let _e886 = osStep_f((&param_98), (&param_99), (&param_100));
let _e887 = -(_e884);
let _e888 = max(_e887, 0f);
let _e889 = (_e888 / _e607);
let _e899 = (((_e540 + (((_e856 * _e607) * 0.9f) * _e886)) * 2.1f) + vec2<f32>((_e588 * 0.008f), (4f - (_e588 * 0.011f))));
param_101 = ((_e899 * 0.9f) + vec2<f32>(3f, 3f));
let _e902 = noise_f((&param_101));
param_102 = (_e899 + vec2((1.7f * _e902)));
let _e906 = noise_f((&param_102));
let _e907 = (_e906 - 0.5f);
let _e909 = given.uPad;
let _e911 = given.uPhrase;
let _e914 = given.uDrone;
let _e917 = given.uTexture;
param_103 = -0.08f;
param_104 = 0.08f;
param_105 = ((_e907 + (0.1f * (((_e909 + _e911) - _e914) - _e917))) + ((0.5f * _e886) * (_e848 - 0.5f)));
let _e925 = osStep_f((&param_103), (&param_104), (&param_105));
param_106 = 0i;
let _e926 = osDye_f((&param_106));
let _e927 = oOwn;
let _e928 = oOne;
param_107 = 1i;
let _e934 = osDye_f((&param_107));
let _e935 = vec3(_e925);
let _e936 = mix((_e926 + (vec3<f32>(0.5f, 0.55f, 0f) * (1f - (0.92f * max(_e927, _e928))))), _e934, _e935);
let _e938 = abs(_e907);
param_108 = 0.35f;
param_109 = 0.8f;
param_110 = (_e848 + (1.2f * _e938));
let _e941 = osStep_f((&param_108), (&param_109), (&param_110));
let _e942 = (mix(vec3<f32>(0.9f, 0.5f, 0f), vec3<f32>(0.8f, 0.2f, 0f), _e935) * _e941);
let _e944 = local_10;
let _e947 = fract(((_e944 * 5f) + 0.2f));
let _e948 = (_e947 < 0.5f);
if _e948 {
phi_5245_ = _e917;
} else {
phi_5245_ = _e911;
}
let _e950 = phi_5245_;
param_111 = 0.35f;
param_112 = 0.9f;
let _e952 = local_11;
param_113 = _e952;
let _e953 = osStep_f((&param_111), (&param_112), (&param_113));
let _e959 = given.uKeys;
param_114 = 0.3f;
param_115 = 0.42f;
let _e963 = local_12;
param_116 = _e963;
let _e964 = osStep_f((&param_114), (&param_115), (&param_116));
param_117 = 0.02f;
param_118 = 0.12f;
let _e967 = local_13;
param_119 = _e967;
let _e968 = osStep_f((&param_117), (&param_118), (&param_119));
let _e969 = (((((0.1f + (0.28f * _e953)) + (0.2f * _e950)) + (0.08f * _e959)) * _e964) * _e968);
let _e971 = local_14;
param_120 = (_e969 - length((_e971 + vec2<f32>(-0.1f, 0f))));
param_121 = ((_e863 - _e882) - 0.06f);
param_122 = 0.09f;
let _e977 = smin_f((&param_120), (&param_121), (&param_122));
let _e979 = (-(_e977) * _e607);
let _e980 = osWorldly;
phi_5271_ = _e942;
if _e980 {
let _e981 = oOwn;
let _e982 = oOne;
phi_5271_ = (_e942 * (1f - (0.75f * max(_e981, _e982))));
}
let _e988 = phi_5271_;
let _e1001 = ((((0.3f + ((1.8f * _e848) * _e848)) + (1.6f * _e938)) * (0.75f + (1.3f * length(_e856)))) * (1f + (0.5f * dot(_e856, vec2<f32>(-0.7f, 0.4f)))));
let _e1002 = oRing;
phi_5264_ = _e1001;
if (_e1002 > 0f) {
let _e1010 = local_15;
let _e1015 = (0.5f + (0.5f * cos(((((_e889 * 62f) / (1f + _e889)) + (4f * _e906)) + (_e1010 * 9f)))));
let _e1019 = oRing;
phi_5264_ = (_e1001 * mix(1f, (0.2f + ((1.7f * _e1015) * _e1015)), _e1019));
}
let _e1023 = phi_5264_;
let _e1024 = osWorldly;
phi_5267_ = _e1023;
if _e1024 {
let _e1025 = oOwn;
let _e1026 = oOne;
let _e1029 = local_16;
let _e1032 = local_17;
phi_5267_ = (_e1023 + (max(_e1025, _e1026) * (0.55f + ((0.9f * _e1029) * _e1032))));
}
let _e1038 = phi_5267_;
let _e1048 = ((((_e936 * (2.4f + (1.5f * _e864))) + vec3<f32>(0.5f, 0.5f, 0.5f)) + vec3((1.4f * _e864))) * (0.55f + (0.9f * _e906)));
let _e1049 = osWorldly;
phi_5265_ = _e1048;
if _e1049 {
param_123 = _e1048;
let _e1050 = osWater_f((&param_123));
phi_5265_ = _e1050;
}
let _e1052 = phi_5265_;
let _e1065 = mix(_e1052, ((_e936 * (_e1038 + (1.2f * exp((_e889 * -26f))))) + (_e988 * (1f - exp((_e889 * -45f))))), vec3(_e886));
param_124 = 0.05f;
param_125 = 0.09f;
param_126 = _e969;
let _e1066 = osStep_f((&param_124), (&param_125), (&param_126));
let _e1067 = (_e886 * _e1066);
param_127 = _e533;
param_128 = _e885;
param_129 = _e979;
let _e1068 = osStep_f((&param_127), (&param_128), (&param_129));
let _e1069 = (_e1068 * _e1067);
phi_5276_ = _e1065;
if (_e1069 > 0f) {
param_130 = select(3i, 2i, _e948);
let _e1073 = osDye_f((&param_130));
phi_5276_ = mix(_e1065, ((_e936 * 0.12f) + (_e1073 * (0.3f + (1.2f * _e947)))), vec3(_e1069));
}
let _e1081 = phi_5276_;
let _e1083 = (0.0012f + (0.75f * _e533));
let _e1084 = dot(_e856, vec2<f32>(0.6f, -0.8f));
let _e1086 = (_e1083 * _e1083);
let _e1105 = ((vec3(_e884) + (vec3<f32>(-0.0012f, 0f, 0.0012f) + vec3((2.4f * _e1083)))) / vec3(_e1083));
let _e1106 = (_e979 / _e1083);
let _e1126 = (_e889 - 0.1f);
param_131 = _e540;
param_132 = 17f;
param_133 = 3f;
param_134 = _e533;
let _e1135 = osBubbles_f((&param_131), (&param_132), (&param_133), (&param_134));
bu_2 = _e1135.xyz;
let _e1139 = bu_2[0u];
let _e1141 = mix(_e1081, (_e1081 * 0.3f), vec3(_e1139));
let _e1142 = oFizz;
phi_5277_ = _e1141;
if (_e1142 > 0f) {
param_135 = _e540;
param_136 = _e533;
param_137 = _e1141;
let _e1144 = bu_2;
param_138 = _e1144;
osMore_f((&param_135), (&param_136), (&param_137), (&param_138));
let _e1145 = param_137;
let _e1146 = param_138;
bu_2 = _e1146;
phi_5277_ = _e1145;
}
let _e1148 = phi_5277_;
param_139 = _e540;
param_140 = _e533;
param_141 = _e1148;
let _e1149 = bu_2;
param_142 = _e1149;
osTapped_f((&param_139), (&param_140), (&param_141), (&param_142));
let _e1150 = param_141;
let _e1151 = param_142;
bu_2 = _e1151;
let _e1153 = bu_2[1u];
let _e1159 = exp((-(_e1150) * 1.3f));
let _e1160 = (*p_8);
let _e1161 = (_e1160 - vec2<f32>(-0.2f, 0.2f));
let _e1162 = dot(_e1161, _e1161);
let _e1167 = exp(((_e1162 * -3.4f) / (_e487 * _e487)));
let _e1168 = oPale;
phi_5279_ = _e1167;
if (_e1168 > 0f) {
let _e1172 = oPale;
phi_5279_ = mix(_e1167, (0.28f + (0.12f * _e1167)), _e1172);
}
let _e1175 = phi_5279_;
let _e1180 = given.uEnergy;
let _e1186 = given.uCue;
let _e1190 = given.uMic;
let _e1193 = ((vec3<f32>(1f, 0.93f, 0.8f) * (0.2f + (1.8f * _e1175))) * (((0.85f + ((0.2f + (0.35f * _e1180)) * _e868)) + (0.3f * _e1186)) + (0.2f * _e1190)));
let _e1204 = bu_2[2u];
param_143 = _e540;
let _e1207 = osRing_f((&param_143));
param_144 = _e540;
let _e1210 = osGlow_f((&param_144));
let _e1214 = (((((_e1159 * (((1f - (0.75f * exp(((_e887 * _e884) / _e1086)))) * (1f - ((0.6f * _e1067) * exp(((-(_e979) * _e979) / _e1086))))) * (1f - (0.75f * _e1153)))) * (1f + (0.8f * ((exp(((_e1126 * -20f) * (_e1126 * 20f))) * clamp((_e1084 * 1.6f), 0f, 1f)) * _e886)))) + ((_e1159 * 1.1f) * ((exp((-(_e1105) * _e1105)) * (0.35f + clamp((0.3f + (1.6f * _e1084)), 0f, 1f))) + vec3((((0.9f * _e1067) * exp(((-2.4f - _e1106) * (_e1106 + 2.4f)))) * clamp((0.5f + _e1084), 0f, 1f)))))) + (((_e1159 * 0.7f) + vec3<f32>(0.12f, 0.12f, 0.12f)) * _e1204)) * (_e1193 * ((1f + (1.2f * _e1207)) + (0.9f * _e1210))));
let _e1215 = oMatt;
let _e1216 = oRims;
phi_5284_ = _e1214;
if ((_e1215 + _e1216) > 0f) {
param_145 = _e1214;
param_146 = _e1150;
param_147 = _e856;
param_148 = _e884;
param_149 = _e888;
param_150 = 0.0035f;
let _e1219 = bu_2[1u];
param_151 = _e1219;
param_152 = _e1193;
let _e1220 = osStuff_f((&param_145), (&param_146), (&param_147), (&param_148), (&param_149), (&param_150), (&param_151), (&param_152));
param_153 = _e540;
let _e1221 = osRing_f((&param_153));
param_154 = _e540;
let _e1223 = osGlow_f((&param_154));
let _e1226 = oMatt;
let _e1227 = oRims;
phi_5284_ = (_e1220 * (1f + (((1.2f * _e1221) + (0.9f * _e1223)) * max(_e1226, _e1227))));
}
let _e1233 = phi_5284_;
let _e1234 = (_e501 - _e488);
param_155 = 0.012f;
param_156 = -0.025f;
param_157 = _e1234;
let _e1235 = osStep_f((&param_155), (&param_156), (&param_157));
let _e1237 = (_e1234 + 0.004f);
param_158 = ((((_e1233 * _e1235) + (((_e1193 * 0.12f) * exp(((_e1237 * -124.99999f) * (_e1237 * 124.99999f)))) * (_e1159 + vec3<f32>(0.1f, 0.1f, 0.1f)))) * 1.8f) + (_e513 * (1f - _e1235)));
let _e1251 = osShow_f((&param_158));
return _e1251;
}
fn osMin_f(a_3: ptr<function, vec3<f32>>, b_6: ptr<function, vec3<f32>>, k_3: ptr<function, f32>) -> vec3<f32> {
let _e397 = (*b_6)[2u];
let _e399 = (*a_3)[2u];
let _e402 = (*k_3);
let _e405 = clamp((0.5f + ((0.5f * (_e397 - _e399)) / _e402)), 0f, 1f);
let _e406 = (*b_6);
let _e407 = (*a_3);
let _e410 = (*k_3);
return (mix(_e406, _e407, vec3(_e405)) - vec3<f32>(0f, 0f, ((_e410 * _e405) * (1f - _e405))));
}
fn osMax_f(a_4: ptr<function, vec3<f32>>, b_7: ptr<function, vec3<f32>>, k_4: ptr<function, f32>) -> vec3<f32> {
var param_159: vec3<f32>;
var param_160: vec3<f32>;
var param_161: f32;
let _e399 = (*a_4);
let _e401 = (*b_7);
param_159 = -(_e399);
param_160 = -(_e401);
let _e403 = (*k_4);
param_161 = _e403;
let _e404 = osMin_f((&param_159), (&param_160), (&param_161));
return -(_e404);
}
fn osPane_f(v_2: ptr<function, vec2<f32>>, r_2: ptr<function, f32>, h_1: ptr<function, f32>) -> vec3<f32> {
var phi_5071_: f32;
var phi_5070_: vec2<f32>;
var phi_5069_: i32;
var phi_5074_: f32;
var phi_5073_: vec2<f32>;
var local_30: vec2<f32>;
var local_31: vec2<f32>;
var local_32: f32;
var local_33: f32;
var local_34: vec2<f32>;
let _e396 = (*h_1);
phi_5071_ = -9f;
phi_5070_ = vec2<f32>(0f, 0f);
phi_5069_ = 0i;
loop {
let _e399 = phi_5071_;
let _e401 = phi_5070_;
let _e403 = phi_5069_;
local_30 = _e401;
local_31 = _e401;
local_32 = _e399;
if (_e403 < 5i) {
let _e405 = f32(_e403);
let _e408 = (*h_1);
let _e414 = (((_e396 * 6.28f) + (_e405 * 1.2566f)) + (0.5f * sin(((_e408 * 40f) + (_e405 * 2.1f)))));
let _e417 = vec2<f32>(cos(_e414), sin(_e414));
let _e418 = (*v_2);
let _e420 = (*r_2);
let _e421 = (*h_1);
let _e429 = (dot(_e418, _e417) - (_e420 * (0.78f + (0.3f * sin(((_e421 * 70f) + (_e405 * 4f)))))));
phi_5074_ = _e399;
phi_5073_ = _e401;
if (_e429 > _e399) {
phi_5074_ = _e429;
phi_5073_ = _e417;
}
let _e432 = phi_5074_;
let _e434 = phi_5073_;
local_33 = _e432;
local_34 = _e434;
continue;
} else {
break;
}
continuing {
let _e447 = local_33;
phi_5071_ = _e447;
let _e450 = local_34;
phi_5070_ = _e450;
phi_5069_ = (_e403 + 1i);
}
}
let _e437 = local_30;
let _e440 = local_31;
let _e443 = local_32;
return vec3<f32>(_e437.x, _e440.y, _e443);
}
fn osBall_f(p_9: ptr<function, vec2<f32>>, c_7: ptr<function, vec2<f32>>, r_3: ptr<function, f32>) -> vec3<f32> {
let _e396 = (*p_9);
let _e397 = (*c_7);
let _e398 = (_e396 - _e397);
let _e401 = sqrt((dot(_e398, _e398) + 0.0012f));
let _e403 = (_e398 / vec2(_e401));
let _e404 = (*r_3);
return vec3<f32>(_e403.x, _e403.y, (_e401 - _e404));
}
fn osPlace_f(q_4: ptr<function, vec2<f32>>, mid: ptr<function, vec2<f32>>, zoom: ptr<function, f32>) -> vec2<f32> {
var v_3: vec2<f32>;
var param_162: f32;
let _e398 = (*q_4);
let _e399 = (*mid);
v_3 = (_e398 - _e399);
let _e401 = oMany;
let _e403 = oGreat;
(*zoom) = exp2(((_e401 * 1.05f) - (0.85f * _e403)));
let _e407 = oWhirl;
if (_e407 > 0f) {
let _e409 = oWhirl;
let _e410 = v_3;
let _e411 = dot(_e410, _e410);
let _e417 = given.uTime;
param_162 = (_e409 * ((3.4f * exp((_e411 * -5f))) + (0.02f * _e417)));
let _e421 = rot_f((&param_162));
let _e422 = v_3;
v_3 = (_e421 * _e422);
}
let _e424 = oLong;
if (_e424 > 0f) {
let _e426 = oLong;
let _e428 = v_3[1u];
let _e430 = v_3[1u];
let _e433 = given.uTime;
let _e441 = v_3[1u];
let _e444 = v_3[0u];
let _e451 = v_3[0u];
v_3[0u] = (_e451 + (_e426 * ((0.11f * sin(((_e428 * 4.3f) + (1.3f * sin(((_e430 * 2.1f) + (0.05f * _e433))))))) + (0.03f * sin(((_e441 * 11f) + (5f * _e444)))))));
let _e453 = oLong;
let _e456 = v_3;
v_3 = (_e456 * mix(vec2<f32>(1f, 1f), vec2<f32>(1.55f, 0.42f), vec2(_e453)));
}
let _e458 = v_3;
let _e459 = (*zoom);
let _e461 = (*mid);
return ((_e458 * _e459) + _e461);
}
fn osOils_f(p_10: ptr<function, vec2<f32>>) -> vec3<f32> {
var mid_1: vec2<f32>;
var param_163: i32;
var param_164: vec2<f32>;
var param_165: f32;
var param_166: vec3<f32>;
var param_167: vec3<f32>;
var param_168: f32;
var param_169: f32;
var param_170: f32;
var param_171: vec2<f32>;
var tile: vec2<f32>;
var param_172: vec2<f32>;
var param_173: vec2<f32>;
var param_174: f32;
var w_1: vec2<f32>;
var level: array<f32, 4>;
var dye: array<vec3<f32>, 4>;
var param_175: i32;
var h_2: vec2<f32>;
var c_8: vec2<f32>;
var sway: vec2<f32>;
var param_176: vec2<f32>;
var param_177: vec2<f32>;
var param_178: f32;
var param_179: vec3<f32>;
var param_180: vec3<f32>;
var param_181: f32;
var param_182: vec2<f32>;
var param_183: vec2<f32>;
var param_184: f32;
var param_185: vec2<f32>;
var param_186: f32;
var param_187: f32;
var param_188: vec3<f32>;
var param_189: vec3<f32>;
var param_190: f32;
var f_1: array<vec3<f32>, 4>;
var param_191: vec3<f32>;
var param_192: vec3<f32>;
var param_193: f32;
var s: vec2<f32>;
var param_194: vec2<f32>;
var param_195: vec2<f32>;
var param_196: f32;
var param_197: f32;
var param_198: f32;
var param_199: f32;
var param_200: f32;
var param_201: f32;
var param_202: vec3<f32>;
var param_203: vec3<f32>;
var param_204: vec3<f32>;
var param_205: f32;
var param_206: vec3<f32>;
var param_207: vec3<f32>;
var param_208: f32;
var d_1: vec3<f32>;
var param_209: vec3<f32>;
var param_210: vec3<f32>;
var param_211: f32;
var di: vec3<f32>;
var param_212: vec3<f32>;
var param_213: vec3<f32>;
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
var param_228: f32;
var param_229: f32;
var param_230: f32;
var param_231: f32;
var param_232: f32;
var param_233: f32;
var param_234: f32;
var param_235: f32;
var dr: vec4<f32>;
var param_236: vec2<f32>;
var param_237: f32;
var param_238: f32;
var param_239: f32;
var bu_3: vec3<f32>;
var param_240: vec2<f32>;
var param_241: f32;
var param_242: f32;
var param_243: f32;
var param_244: vec2<f32>;
var param_245: f32;
var param_246: vec3<f32>;
var param_247: vec3<f32>;
var param_248: vec2<f32>;
var param_249: f32;
var param_250: vec3<f32>;
var param_251: vec3<f32>;
var param_252: vec2<f32>;
var param_253: vec2<f32>;
var param_254: vec3<f32>;
var param_255: vec3<f32>;
var param_256: vec2<f32>;
var param_257: f32;
var param_258: f32;
var param_259: f32;
var param_260: f32;
var param_261: vec3<f32>;
var param_262: vec2<f32>;
var param_263: vec2<f32>;
var param_264: f32;
var param_265: f32;
var param_266: f32;
var param_267: f32;
var param_268: f32;
var param_269: f32;
var param_270: vec3<f32>;
var phi_5081_: vec3<f32>;
var phi_5169_: f32;
var phi_5168_: f32;
var phi_5144_: f32;
var phi_5091_: f32;
var phi_5082_: vec2<f32>;
var phi_5084_: i32;
var phi_5085_: i32;
var phi_5155_: f32;
var phi_5156_: f32;
var phi_5161_: vec3<f32>;
var phi_5157_: i32;
var phi_5174_: f32;
var phi_5172_: vec2<f32>;
var phi_5179_: vec3<f32>;
var phi_5222_: vec3<f32>;
var local_35: vec3<f32>;
var phi_5103_: vec3<f32>;
var phi_5102_: vec3<f32>;
var phi_5093_: i32;
var phi_5086_: i32;
var phi_5151_: vec3<f32>;
var phi_5194_: i32;
var local_36: i32;
var local_37: i32;
var local_38: i32;
var local_39: i32;
var phi_5094_: vec3<f32>;
var phi_5095_: vec3<f32>;
var local_40: i32;
var phi_5109_: f32;
var phi_5110_: vec3<f32>;
var phi_5108_: f32;
var local_41: i32;
var local_42: vec3<f32>;
var phi_5125_: f32;
var phi_5116_: vec2<f32>;
var phi_5129_: vec3<f32>;
var phi_5132_: f32;
var phi_5149_: vec3<f32>;
var local_43: vec3<f32>;
var local_44: vec3<f32>;
var local_45: i32;
mid_1 = vec2<f32>(0.06f, -0.02f);
let _e516 = oFill;
let _e518 = (1f + (1.1f * _e516));
let _e519 = (0.66f * _e518);
let _e520 = oFar;
if (_e520 > 0f) {
let _e522 = (*p_10);
let _e523 = oFar;
let _e527 = oFar;
(*p_10) = ((_e522 * (1f + (0.75f * _e523))) + (vec2<f32>(0.06f, -0.02f) * _e527));
}
let _e530 = (*p_10);
let _e532 = length((_e530 - vec2<f32>(0.06f, -0.02f)));
if (_e532 > (_e519 - 0.05f)) {
param_163 = 1i;
let _e537 = osDye_f((&param_163));
let _e542 = given.uLevel;
let _e545 = (*p_10);
param_164 = _e545;
param_165 = max((_e532 - _e519), 0f);
param_166 = (exp((-(_e537) * 0.4f)) * (0.4f + _e542));
let _e546 = osWall_f((&param_164), (&param_165), (&param_166));
phi_5081_ = _e546;
} else {
phi_5081_ = vec3<f32>(0f, 0f, 0f);
}
let _e548 = phi_5081_;
if (_e532 > (_e519 + 0.04f)) {
param_167 = _e548;
let _e551 = osShow_f((&param_167));
return _e551;
}
let _e552 = (_e532 / _e518);
param_168 = 0.33f;
param_169 = 0.7f;
param_170 = _e552;
let _e553 = osStep_f((&param_168), (&param_169), (&param_170));
let _e556 = given.uRes[1u];
let _e559 = given.uTone;
let _e565 = given.uSpace;
let _e568 = (((1f / _e556) + mix(0.0014f, 0f, _e559)) + (((0.012f * _e553) * _e553) * (0.5f + _e565)));
let _e569 = (*p_10);
let _e570 = (*p_10);
param_171 = _e570;
let _e571 = osShiver_f((&param_171));
let _e573 = osRock_f();
let _e574 = ((_e569 + _e571) - _e573);
tile = vec2<f32>(0f, 0f);
let _e575 = osWorldly;
phi_5168_ = 1.9f;
phi_5144_ = 1f;
phi_5091_ = _e568;
phi_5082_ = _e574;
if _e575 {
param_172 = _e574;
param_173 = vec2<f32>(0.06f, -0.02f);
let _e576 = osPlace_f((&param_172), (&param_173), (&param_174));
let _e577 = param_174;
let _e578 = oLong;
let _e582 = oMany;
let _e583 = oLong;
phi_5169_ = 1.9f;
if ((_e582 + _e583) > 0f) {
let _e586 = oMany;
let _e587 = oMany;
let _e589 = oLong;
tile = (vec2<f32>(1.45f, 1.18f) * (1f + (1f / ((((_e586 * _e587) + _e589) * 60f) + 0.1f))));
let _e597 = tile[1u];
phi_5169_ = (2f * _e597);
}
let _e600 = phi_5169_;
phi_5168_ = _e600;
phi_5144_ = _e577;
phi_5091_ = (_e568 * (_e577 * mix(1f, 0.75f, _e578)));
phi_5082_ = _e576;
}
let _e602 = phi_5168_;
let _e604 = phi_5144_;
let _e606 = phi_5091_;
let _e608 = phi_5082_;
let _e609 = _e608.yx;
let _e612 = given.uTime;
let _e629 = ((_e608 + (sin(((_e609 * vec2<f32>(6f, 7f)) + vec2<f32>((_e612 * 0.09f), (2f - (_e612 * 0.07f))))) * 0.045f)) + (sin(((_e609 * vec2<f32>(17f, 14f)) + vec2<f32>((3f - (_e612 * 0.11f)), (_e612 * 0.13f)))) * 0.016f));
w_1 = _e629;
let _e631 = given.uDrone;
let _e633 = given.uPad;
let _e635 = given.uTexture;
let _e637 = given.uPhrase;
level = array<f32, 4>(_e631, _e633, _e635, _e637);
phi_5084_ = 0i;
loop {
let _e640 = phi_5084_;
if (_e640 < 4i) {
param_175 = _e640;
let _e642 = osDye_f((&param_175));
dye[_e640] = _e642;
continue;
} else {
break;
}
continuing {
phi_5084_ = (_e640 + 1i);
}
}
let _e645 = (*p_10);
let _e649 = ((_e645 - vec2<f32>(0.06f, -0.02f)) / vec2(max(_e532, 0.001f)));
let _e650 = (_e532 - _e519);
phi_5085_ = 0i;
loop {
let _e656 = phi_5085_;
if (_e656 < 4i) {
if (_e656 == 0i) {
phi_5156_ = 0.21f;
} else {
if (_e656 == 1i) {
phi_5155_ = 0.175f;
} else {
phi_5155_ = select(0.1f, 0.14f, (_e656 == 2i));
}
let _e663 = phi_5155_;
phi_5156_ = _e663;
}
let _e665 = phi_5156_;
phi_5161_ = vec3<f32>(0f, 1f, 9f);
phi_5157_ = 0i;
loop {
let _e667 = phi_5161_;
let _e669 = phi_5157_;
local_35 = _e667;
if (_e669 < 4i) {
let _e673 = f32(((_e656 * 4i) + _e669));
let _e680 = vec2<f32>(fract(((_e673 * 0.7549f) + 0.13f)), fract(((_e673 * 0.5698f) + 0.31f)));
h_2 = _e680;
let _e690 = sin((((vec2<f32>(0.03f, 0.03f) + (_e680.yx * 0.05f)) * _e612) + (vec2<f32>(2.4f, 1.7f) * _e673)));
sway = _e690;
c_8 = ((((_e680 - vec2<f32>(0.5f, 0.5f)) * vec2<f32>(1.3f, 1f)) + vec2<f32>(0.06f, -0.02f)) + (_e690 * 0.1f));
let _e694 = fract((_e673 * 0.618f));
let _e699 = level[_e656];
let _e704 = sway[0u];
let _e707 = sway[1u];
let _e710 = (((_e665 * (0.55f + (0.75f * _e694))) * (0.84f + (0.42f * _e699))) * (1f + ((0.06f * _e704) * _e707)));
let _e711 = osWorldly;
if !(_e711) {
param_176 = _e629;
let _e713 = c_8;
param_177 = _e713;
param_178 = _e710;
let _e714 = osBall_f((&param_176), (&param_177), (&param_178));
param_179 = _e667;
param_180 = _e714;
param_181 = 0.12f;
let _e715 = osMin_f((&param_179), (&param_180), (&param_181));
phi_5222_ = _e715;
} else {
let _e716 = oRise;
if (_e716 > 0f) {
let _e719 = mid_1[1u];
let _e721 = c_8[1u];
let _e722 = mid_1[1u];
let _e727 = oRise;
let _e730 = h_2[0u];
c_8[1u] = (_e719 + ((fract(((((_e721 - _e722) / _e602) + 0.5f) + (((_e612 * 0.011f) * _e727) * (0.6f + _e730)))) - 0.5f) * _e602));
}
let _e738 = oShard;
let _e741 = (_e710 * (1f + (0.4f * _e738)));
let _e742 = oRise;
phi_5174_ = _e741;
if (_e742 > 0f) {
let _e744 = oRise;
let _e747 = h_2[1u];
phi_5174_ = (_e741 * (1f - ((0.3f * _e744) * _e747)));
}
let _e752 = phi_5174_;
let _e753 = c_8;
let _e754 = (_e629 - _e753);
let _e756 = tile[0u];
phi_5172_ = _e754;
if (_e756 > 0f) {
let _e758 = tile;
phi_5172_ = (_e754 - (_e758 * floor(((_e754 / _e758) + vec2<f32>(0.5f, 0.5f)))));
}
let _e765 = phi_5172_;
param_182 = _e765;
param_183 = vec2<f32>(0f, 0f);
param_184 = _e752;
let _e766 = osBall_f((&param_182), (&param_183), (&param_184));
let _e767 = oShard;
phi_5179_ = _e766;
if (_e767 > 0f) {
param_185 = _e765;
param_186 = _e752;
param_187 = _e694;
let _e769 = osPane_f((&param_185), (&param_186), (&param_187));
let _e770 = oShard;
phi_5179_ = mix(_e766, _e769, vec3(_e770));
}
let _e774 = phi_5179_;
let _e775 = oShard;
param_188 = _e667;
param_189 = _e774;
param_190 = mix(0.12f, 0.012f, _e775);
let _e777 = osMin_f((&param_188), (&param_189), (&param_190));
phi_5222_ = _e777;
}
let _e779 = phi_5222_;
local_43 = _e779;
continue;
} else {
break;
}
continuing {
let _e1267 = local_43;
phi_5161_ = _e1267;
phi_5157_ = (_e669 + 1i);
}
}
let _e782 = local_35;
param_191 = _e782;
param_192 = vec3<f32>(_e649.x, _e649.y, (_e650 + 0.02f));
param_193 = 0.03f;
let _e783 = osMax_f((&param_191), (&param_192), (&param_193));
f_1[_e656] = _e783;
continue;
} else {
break;
}
continuing {
phi_5085_ = (_e656 + 1i);
}
}
let _e789 = ((_e629 * 4f) + vec2<f32>(0f, (_e612 * 0.011f)));
s = _e789;
param_194 = ((_e789 * 1.4f) + vec2<f32>(4f, 4f));
let _e792 = noise_f((&param_194));
let _e794 = s[0u];
let _e797 = s[1u];
param_195 = (_e789 + (vec2<f32>(_e792, (0.5f + (0.4f * sin(((_e794 * 1.3f) - (_e797 * 0.9f)))))) * 2.4f));
let _e806 = noise_f((&param_195));
param_196 = 0.1f;
param_197 = 0.9f;
param_198 = _e806;
let _e807 = osStep_f((&param_196), (&param_197), (&param_198));
let _e812 = (1f - clamp((abs((_e807 - 0.45f)) * 7f), 0f, 1f));
let _e813 = (_e812 * _e812);
let _e815 = w_1[0u];
let _e818 = w_1[1u];
param_199 = -0.45f;
param_200 = 0.6f;
param_201 = sin(((((2.4f * _e815) + (1.2f * _e818)) + 2.2f) + (0.4f * sin((_e612 * 0.021f)))));
let _e827 = osStep_f((&param_199), (&param_200), (&param_201));
let _e835 = ((mix(vec3<f32>(3.4f, 4.6f, 1.5f), vec3<f32>(1.35f, 4.8f, 3.6f), vec3(_e827)) * (0.95f + (1.5f * _e807))) * (1f - (0.5f * _e813)));
let _e836 = osWorldly;
phi_5103_ = _e835;
if _e836 {
param_202 = _e835;
let _e837 = osWater_f((&param_202));
phi_5103_ = _e837;
}
let _e839 = phi_5103_;
let _e841 = f_1[0i];
param_203 = _e841;
let _e843 = f_1[1i];
param_204 = _e843;
param_205 = 0.04f;
let _e844 = osMin_f((&param_203), (&param_204), (&param_205));
let _e846 = f_1[2i];
param_206 = _e846;
let _e848 = f_1[3i];
param_207 = _e848;
param_208 = 0.04f;
let _e849 = osMin_f((&param_206), (&param_207), (&param_208));
d_1 = vec3<f32>(0f, 1f, 9f);
phi_5102_ = _e839;
phi_5093_ = 0i;
phi_5086_ = 0i;
loop {
let _e851 = phi_5102_;
let _e853 = phi_5093_;
let _e855 = phi_5086_;
local_36 = _e853;
local_37 = _e853;
local_38 = _e853;
local_39 = _e853;
local_40 = _e853;
local_41 = _e853;
local_42 = _e851;
if (_e855 < 4i) {
let _e857 = (_e855 < 2i);
if _e857 {
let _e860 = f_1[(1i - _e855)];
phi_5151_ = _e860;
} else {
let _e863 = f_1[(5i - _e855)];
phi_5151_ = _e863;
}
let _e865 = phi_5151_;
param_209 = _e865;
param_210 = select(_e844, _e849, vec3(_e857));
param_211 = 0.04f;
let _e868 = osMin_f((&param_209), (&param_210), (&param_211));
let _e870 = f_1[_e855];
let _e874 = f_1[_e855];
param_212 = _e874;
param_213 = (((_e870 - _e868) * 0.5f) + vec3<f32>(0f, 0f, 0.006f));
param_214 = 0.04f;
let _e875 = osMax_f((&param_212), (&param_213), (&param_214));
di = _e875;
let _e880 = di[2u];
di[2u] = (_e880 / clamp(length(_e875.xy), 0.4f, 1f));
let _e883 = dye[_e855];
param_215 = _e606;
param_216 = -(_e606);
let _e886 = di[2u];
param_217 = _e886;
let _e887 = osStep_f((&param_215), (&param_216), (&param_217));
let _e890 = di[2u];
let _e892 = d_1[2u];
local_44 = mix(_e851, (_e883 * 0.6f), vec3(_e887));
phi_5194_ = _e853;
if (_e890 < _e892) {
let _e894 = di;
d_1 = _e894;
phi_5194_ = _e855;
}
let _e896 = phi_5194_;
local_45 = _e896;
continue;
} else {
break;
}
continuing {
let _e1277 = local_44;
phi_5102_ = _e1277;
let _e1280 = local_45;
phi_5093_ = _e1280;
phi_5086_ = (_e855 + 1i);
}
}
param_218 = _e606;
param_219 = -(_e606);
let _e900 = d_1[2u];
param_220 = _e900;
let _e901 = osStep_f((&param_218), (&param_219), (&param_220));
let _e902 = d_1[2u];
let _e904 = max(-(_e902), 0f);
let _e905 = d_1;
let _e907 = dot(_e905.xy, vec2<f32>(-0.6f, 0.8f));
let _e918 = local_36;
let _e920 = level[_e918];
let _e930 = ((0.45f + (((1f - exp((_e904 * -60f))) * ((0.1f + (1.4f * _e807)) + (0.25f * _e813))) * (0.8f + (0.4f * _e920)))) * (1f + ((0.5f * _e907) * exp((_e904 * -9f)))));
let _e932 = local_37;
if (_e932 == 0i) {
phi_5095_ = vec3<f32>(0.9f, 0.9f, 0f);
} else {
let _e935 = local_38;
if (_e935 == 1i) {
phi_5094_ = vec3<f32>(1.1f, 0.1f, 0f);
} else {
let _e938 = local_39;
phi_5094_ = select(vec3<f32>(1.3f, 0.1f, 0.1f), vec3<f32>(0f, 1.5f, 0.5f), vec3((_e938 == 2i)));
}
let _e943 = phi_5094_;
phi_5095_ = _e943;
}
let _e945 = phi_5095_;
param_221 = 0.35f;
param_222 = 1f;
param_223 = _e807;
let _e946 = osStep_f((&param_221), (&param_222), (&param_223));
let _e951 = osWorldly;
phi_5110_ = _e945;
phi_5108_ = _e930;
if _e951 {
let _e952 = oOwn;
let _e953 = oOne;
let _e958 = oRing;
phi_5109_ = _e930;
if (_e958 > 0f) {
let _e967 = local_40;
let _e972 = (0.5f + (0.5f * cos(((((_e904 * 190f) / (1f + (_e904 * 5f))) + (5f * _e807)) + f32(_e967)))));
let _e976 = oRing;
phi_5109_ = (_e930 * mix(1f, (0.25f + ((1.5f * _e972) * _e972)), _e976));
}
let _e980 = phi_5109_;
phi_5110_ = (_e945 * (1f - (0.75f * max(_e952, _e953))));
phi_5108_ = _e980;
}
let _e982 = phi_5110_;
let _e984 = phi_5108_;
let _e986 = local_41;
let _e988 = dye[_e986];
let _e994 = local_42;
let _e996 = (0.75f * _e606);
let _e997 = (0.0012f + _e996);
let _e998 = d_1[2u];
let _e1001 = d_1[2u];
let _e1003 = d_1[2u];
let _e1015 = (((vec3(_e998) + vec3<f32>(-0.0018f, 0f, 0.0018f)) + vec3((2.4f * _e997))) / vec3((_e997 * 0.9f)));
let _e1016 = d_1[2u];
let _e1019 = ((_e1016 + 0.017f) + (0.014f * _e807));
let _e1039 = (*p_10);
let _e1040 = osRock_f();
let _e1043 = (*p_10);
let _e1050 = ((_e1039 + (_e1040 * 1.6f)) + (sin(((_e1043.yx * 5f) + (vec2<f32>(0.05f, 0.06f) * _e612))) * 0.05f));
let _e1059 = given.uKeys;
let _e1061 = ((length(((_e1050 - vec2<f32>(-0.26f, -0.2f)) - (sin((vec2<f32>(0.037f, 0.029f) * _e612)) * 0.08f))) - 0.3f) - (0.06f * _e1059));
let _e1071 = given.uMic;
let _e1073 = ((length(((_e1050 - vec2<f32>(0.42f, 0.16f)) - (sin(((vec2<f32>(0.031f, 0.041f) * _e612) + vec2<f32>(2f, 2f))) * 0.08f))) - 0.27f) - (0.06f * _e1071));
let _e1075 = dye[2i];
param_224 = 0.014f;
param_225 = -0.014f;
param_226 = _e1061;
let _e1077 = osStep_f((&param_224), (&param_225), (&param_226));
param_227 = 0f;
param_228 = -0.2f;
param_229 = _e1061;
let _e1079 = osStep_f((&param_227), (&param_228), (&param_229));
let _e1085 = dye[0i];
param_230 = 0.014f;
param_231 = -0.014f;
param_232 = _e1073;
let _e1087 = osStep_f((&param_230), (&param_231), (&param_232));
param_233 = 0f;
param_234 = -0.2f;
param_235 = _e1073;
let _e1089 = osStep_f((&param_233), (&param_234), (&param_235));
let _e1093 = ((mix(_e994, ((_e988 * _e984) + (_e982 * (_e946 * (1f - exp((_e904 * -26f)))))), vec3(_e901)) + (((_e1075 * 0.5f) * _e1077) * (0.5f + (0.5f * _e1079)))) + (((_e1085 * 0.34f) * _e1087) * (0.5f + (0.5f * _e1089))));
let _e1108 = osWorldly;
phi_5125_ = _e606;
phi_5116_ = _e608;
if _e1108 {
phi_5125_ = _e568;
phi_5116_ = _e574;
}
let _e1110 = phi_5125_;
let _e1112 = phi_5116_;
param_236 = (_e1112 + vec2<f32>(0.3f, 0.3f));
param_237 = 6f;
param_238 = 1f;
param_239 = _e1110;
let _e1114 = osBubbles_f((&param_236), (&param_237), (&param_238), (&param_239));
dr = _e1114;
let _e1117 = dr[3u];
let _e1121 = dye[i32((_e1117 * 3.99f))];
let _e1125 = dr[0u];
let _e1127 = mix(_e1093, ((_e1093 * 0.3f) + (_e1121 * 0.7f)), vec3(_e1125));
param_240 = _e1112;
param_241 = 17f;
param_242 = 2f;
param_243 = _e1110;
let _e1128 = osBubbles_f((&param_240), (&param_241), (&param_242), (&param_243));
let _e1129 = _e1128.xyz;
bu_3 = _e1129;
let _e1132 = bu_3[0u];
let _e1134 = mix(_e1127, (_e1127 * 0.25f), vec3(_e1132));
bu_3 = max(_e1129, _e1114.xyz);
let _e1137 = oFizz;
phi_5129_ = _e1134;
if (_e1137 > 0f) {
param_244 = _e1112;
param_245 = _e1110;
param_246 = _e1134;
let _e1139 = bu_3;
param_247 = _e1139;
osMore_f((&param_244), (&param_245), (&param_246), (&param_247));
let _e1140 = param_246;
let _e1141 = param_247;
bu_3 = _e1141;
phi_5129_ = _e1140;
}
let _e1143 = phi_5129_;
param_248 = _e1112;
param_249 = _e1110;
param_250 = _e1143;
let _e1144 = bu_3;
param_251 = _e1144;
osTapped_f((&param_248), (&param_249), (&param_250), (&param_251));
let _e1145 = param_250;
let _e1146 = param_251;
bu_3 = _e1146;
let _e1148 = bu_3[1u];
let _e1154 = exp((-(_e1145) * 1.5f));
let _e1155 = (*p_10);
let _e1156 = (_e1155 - vec2<f32>(-0.1f, 0.1f));
let _e1157 = dot(_e1156, _e1156);
let _e1162 = exp(((_e1157 * -3.2f) / (_e518 * _e518)));
let _e1163 = oPale;
phi_5132_ = _e1162;
if (_e1163 > 0f) {
let _e1167 = oPale;
phi_5132_ = mix(_e1162, (0.3f + (0.12f * _e1162)), _e1167);
}
let _e1170 = phi_5132_;
let _e1175 = given.uEnergy;
let _e1179 = given.uLevel;
let _e1183 = given.uCue;
let _e1186 = ((vec3<f32>(1f, 0.93f, 0.8f) * (0.28f + (1.5f * _e1170))) * ((0.85f + ((0.2f + (0.35f * _e1175)) * _e1179)) + (0.3f * _e1183)));
let _e1194 = bu_3[2u];
param_252 = _e1112;
let _e1200 = osRing_f((&param_252));
param_253 = _e1112;
let _e1203 = osGlow_f((&param_253));
let _e1207 = ((((_e1154 * (((1f - (0.8f * exp(((-(_e1001) * _e1003) / (_e997 * _e997))))) * ((1f + (0.35f * exp(((-(_e1061) * _e1061) * 4000f)))) * (1f + (0.35f * exp(((-(_e1073) * _e1073) * 4000f)))))) * (1f - (0.75f * _e1148)))) * (1f + ((exp(((_e1019 * -166.66667f) * (_e1019 * 166.66667f))) * clamp((0.1f - _e907), 0f, 1f)) * 0.8f))) + (((_e1154 * 0.7f) + vec3<f32>(0.12f, 0.12f, 0.12f)) * ((((exp((-(_e1015) * _e1015)) * (0.45f + (1.1f * clamp((0.3f - _e907), 0f, 1f)))) * (0.0045f / (_e996 + 0.0022f))) * 0.9f) + vec3((_e1194 * 1.1f))))) * (_e1186 * ((1f + (1.2f * _e1200)) + (0.9f * _e1203))));
let _e1208 = oMatt;
let _e1209 = oRims;
phi_5149_ = _e1207;
if ((_e1208 + _e1209) > 0f) {
let _e1212 = d_1[2u];
param_254 = _e1207;
param_255 = _e1145;
let _e1215 = d_1;
param_256 = _e1215.xy;
param_257 = (_e1212 / _e604);
param_258 = (_e904 / _e604);
param_259 = 0.0035f;
let _e1217 = bu_3[1u];
param_260 = _e1217;
param_261 = _e1186;
let _e1218 = osStuff_f((&param_254), (&param_255), (&param_256), (&param_257), (&param_258), (&param_259), (&param_260), (&param_261));
param_262 = _e1112;
let _e1219 = osRing_f((&param_262));
param_263 = _e1112;
let _e1221 = osGlow_f((&param_263));
let _e1224 = oMatt;
let _e1225 = oRims;
phi_5149_ = (_e1218 * (1f + (((1.2f * _e1219) + (0.9f * _e1221)) * max(_e1224, _e1225))));
}
let _e1231 = phi_5149_;
param_264 = 0.016f;
param_265 = -0.03f;
param_266 = _e650;
let _e1232 = osStep_f((&param_264), (&param_265), (&param_266));
param_267 = 0.3f;
param_268 = 0.66f;
param_269 = _e552;
let _e1233 = osStep_f((&param_267), (&param_268), (&param_269));
let _e1234 = oPale;
let _e1240 = (_e650 + 0.004f);
param_270 = ((((_e1231 * (_e1232 * mix(1f, 0.5f, (_e1233 * (1f - _e1234))))) + (((_e1186 * 0.1f) * exp(((_e1240 * -100f) * (_e1240 * 100f)))) * (_e1154 + vec3<f32>(0.1f, 0.1f, 0.1f)))) * 1.9f) + (_e548 * (1f - _e1232)));
let _e1254 = osShow_f((&param_270));
return _e1254;
}
fn render_f(p_11: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_271: vec2<f32>;
var param_272: vec2<f32>;
var phi_5299_: vec3<f32>;
let _e398 = given.uOwn[0i];
oFill = max(_e398, 0f);
oFar = max(-(_e398), 0f);
let _e404 = given.uOwn[1i];
oPale = max(_e404, 0f);
oInk = max(-(_e404), 0f);
let _e410 = given.uOwn[2i];
oMany = max(_e410, 0f);
oGreat = max(-(_e410), 0f);
let _e416 = given.uOwn[3i];
oLong = max(_e416, 0f);
oShard = max(-(_e416), 0f);
let _e422 = given.uOwn[4i];
oRims = max(_e422, 0f);
oMatt = max(-(_e422), 0f);
let _e428 = given.uOwn[5i];
oOwn = max(_e428, 0f);
oOne = max(-(_e428), 0f);
let _e434 = given.uOwn[6i];
oRise = max(_e434, 0f);
oWhirl = max(-(_e434), 0f);
let _e440 = given.uOwn[7i];
oFizz = max(_e440, 0f);
oRing = max(-(_e440), 0f);
let _e444 = oFill;
let _e445 = oFar;
let _e447 = oPale;
let _e449 = oInk;
let _e451 = oMany;
let _e453 = oGreat;
let _e455 = oLong;
let _e457 = oShard;
let _e459 = oRims;
let _e461 = oMatt;
let _e463 = oOwn;
let _e465 = oOne;
let _e467 = oRise;
let _e469 = oWhirl;
let _e471 = oFizz;
let _e473 = oRing;
osWorldly = ((((((((((((((((_e444 + _e445) + _e447) + _e449) + _e451) + _e453) + _e455) + _e457) + _e459) + _e461) + _e463) + _e465) + _e467) + _e469) + _e471) + _e473) > 0f);
let _e477 = given.uTime;
osTap = vec2<f32>((0.26f * sin(((_e477 * 0.071f) + 1f))), (0.16f * sin((_e477 * 0.053f))));
let _e487 = given.uVar;
if (_e487 < 0.5f) {
let _e489 = (*p_11);
param_271 = _e489;
let _e490 = osOils_f((&param_271));
phi_5299_ = _e490;
} else {
let _e491 = (*p_11);
param_272 = _e491;
let _e492 = osFoam_f((&param_272));
phi_5299_ = _e492;
}
let _e494 = phi_5299_;
return _e494;
}
fn worldStand_f(p_12: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_273: f32;
var phi_5300_: f32;
let _e397 = given.uStand[0u];
param_273 = _e397;
let _e398 = rot_f((&param_273));
let _e399 = (*p_12);
(*p_12) = (_e398 * _e399);
let _e403 = given.uBend[0u];
if (_e403 > 1.5f) {
let _e405 = (6.2831855f / _e403);
let _e406 = (*p_12);
let _e407 = length(_e406);
if (_e407 > 0.00001f) {
let _e410 = (*p_12)[1u];
let _e412 = (*p_12)[0u];
phi_5300_ = atan2(_e410, _e412);
} else {
phi_5300_ = 0f;
}
let _e415 = phi_5300_;
let _e422 = abs(((_e415 - (floor((_e415 / _e405)) * _e405)) - (3.1415927f / _e403)));
(*p_12) = (vec2<f32>(cos(_e422), sin(_e422)) * _e407);
}
let _e429 = given.uBend[1u];
let _e431 = (*p_12);
let _e432 = (*p_12);
let _e437 = (*p_12);
(*p_12) = (_e437 * max(0.2f, (1f + ((0.55f * _e429) * dot(_e431, _e432)))));
let _e441 = given.uBend[2u];
let _e444 = (*p_12)[1u];
let _e447 = given.uTime;
let _e451 = (*p_12)[1u];
let _e459 = (*p_12)[0u];
let _e464 = (*p_12)[0u];
let _e473 = (*p_12);
(*p_12) = (_e473 + (vec2<f32>((sin(((_e444 * 9f) + (_e447 * 0.53f))) + (0.6f * sin(((_e451 * 21f) - (_e447 * 0.71f))))), (sin(((_e459 * 8f) - (_e447 * 0.47f))) + (0.6f * sin(((_e464 * 19f) + (_e447 * 0.67f)))))) * (0.02f * _e441)));
let _e475 = (*p_12);
let _e478 = given.uStand[3u];
let _e482 = given.uStand;
return ((_e475 / vec2(_e478)) + _e482.yz);
}
fn main_1() {
var param_274: vec2<f32>;
var param_275: vec2<f32>;
var param_276: vec3<f32>;
var param_277: vec2<f32>;
var param_278: vec3<f32>;
var param_279: f32;
var param_280: vec3<f32>;
var param_281: vec2<f32>;
var phi_5066_: vec2<f32>;
var phi_5067_: vec3<f32>;
osWorldly = false;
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
phi_5066_ = _e425;
if _e428 {
param_274 = _e425;
let _e429 = worldStand_f((&param_274));
phi_5066_ = _e429;
}
let _e431 = phi_5066_;
param_275 = _e431;
let _e432 = render_f((&param_275));
let _e433 = max(_e432, vec3<f32>(0f, 0f, 0f));
phi_5067_ = _e433;
if _e428 {
param_276 = _e433;
param_277 = _e420;
let _e434 = worldColour_f((&param_276), (&param_277));
phi_5067_ = _e434;
}
let _e436 = phi_5067_;
param_278 = _e436;
let _e438 = given.uHue;
param_279 = _e438;
let _e439 = hueShift_f((&param_278), (&param_279));
param_280 = _e439;
let _e440 = grade_f((&param_280));
let _e442 = given.uTime;
param_281 = (_e414 + vec2((fract(_e442) * 91.7f)));
let _e447 = hash21_f((&param_281));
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
