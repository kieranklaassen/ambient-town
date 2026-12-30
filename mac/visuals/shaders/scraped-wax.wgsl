const table_0: array<f32, 5> = array<f32, 5>(-0.31f, 0.27f, -0.13f, 0.1f, -0.02f);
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
var<private> scTab: vec4<f32>;
var<private> scStain: vec4<f32>;
var<private> scAmt: array<f32, 5>;
var<private> scWax: array<vec3<f32>, 5>;
var<private> scHw: f32;
var<private> scFar: f32;
var<private> scGap: f32;
var<private> scPx: f32;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e396 = (*p);
(*p) = fract((_e396 * vec2<f32>(105.354f, 406.228f)));
let _e399 = (*p);
let _e400 = (*p);
let _e403 = (*p);
(*p) = (_e403 + vec2(dot(_e399, (_e400 + vec2<f32>(47.04f, 47.04f)))));
let _e407 = (*p)[0u];
let _e409 = (*p)[1u];
return fract((_e407 * _e409));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e396 = (*c);
let _e404 = (*c)[2u];
let _e408 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e396.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e408)) * _e404);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e398 = (*c_1);
let _e403 = (*c_1);
let _e409 = (*c_1)[2u];
let _e411 = (*c_1)[1u];
let _e414 = mix(vec4<f32>(_e398.z, _e398.y, -1f, 0.6666667f), vec4<f32>(_e403.y, _e403.z, 0f, -0.33333334f), vec4(step(_e409, _e411)));
q = _e414;
let _e417 = (*c_1)[0u];
let _e422 = (*c_1)[0u];
let _e427 = q[0u];
let _e428 = (*c_1)[0u];
r = mix(vec4<f32>(_e414.x, _e414.y, _e414.w, _e417), vec4<f32>(_e422, _e414.y, _e414.z, _e414.x), vec4(step(_e427, _e428)));
let _e433 = r[0u];
let _e435 = r[3u];
let _e437 = r[1u];
let _e439 = (_e433 - min(_e435, _e437));
let _e441 = r[2u];
let _e442 = r[3u];
let _e443 = r[1u];
let _e450 = r[0u];
let _e453 = r[0u];
return vec3<f32>(abs((_e441 + ((_e442 - _e443) / ((6f * _e439) + 0.000001f)))), (_e439 / (_e450 + 0.000001f)), _e453);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_5146_: bool;
let _e400 = given.uCalm;
let _e401 = (_e400 <= 0f);
phi_5146_ = _e401;
if _e401 {
let _e403 = given.uPull;
phi_5146_ = (_e403 <= 0f);
}
let _e406 = phi_5146_;
if _e406 {
let _e407 = (*c_2);
return _e407;
}
let _e408 = (*c_2);
param = _e408;
let _e409 = gradeToHsv_f((&param));
h = _e409;
let _e411 = given.uArcMid;
let _e413 = given.uArcWide;
let _e415 = h[0u];
let _e423 = h[1u];
let _e426 = h[2u];
param_1 = vec3<f32>(fract((_e411 + (_e413 * sin((6.2831855f * (_e415 - 0.32f)))))), (_e423 * 0.9f), _e426);
let _e428 = gradeToRgb_f((&param_1));
let _e429 = (*c_2);
let _e431 = given.uPull;
(*c_2) = mix(_e429, _e428, vec3(_e431));
let _e434 = (*c_2);
let _e436 = (*c_2);
(*c_2) = mix(_e436, vec3(dot(_e434, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e400));
let _e440 = min(_e400, 0.5f);
let _e441 = (*c_2);
return ((_e441 * (1f - (0.2f * _e440))) + vec3((0.024f * _e440)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e397 = (*turn);
let _e398 = (_e397 * 6.2831855f);
let _e399 = cos(_e398);
let _e400 = (*c_3);
let _e402 = (*c_3);
let _e407 = (*c_3);
return (((_e400 * _e399) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e402) * sin(_e398))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e407)) * (1f - _e399)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e396 = (*c_4);
return dot(_e396, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_5489_: f32;
var phi_5490_: vec3<f32>;
var phi_5491_: f32;
let _e400 = (*c_5);
let _e404 = given.uTouch[0u];
(*c_5) = (min(_e400, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e404)));
let _e408 = (*c_5);
let _e411 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e408, vec3((1f + (select(1.1f, 0.7f, (_e411 < 0f)) * _e411)))), vec3<f32>(0f, 0f, 0f));
let _e419 = (*c_5);
param_2 = _e419;
let _e420 = worldLight_f((&param_2));
let _e423 = given.uTouch[3u];
phi_5489_ = _e420;
if (_e423 > 0f) {
let _e425 = (*c_5);
(*c_5) = max((_e425 + vec3((_e423 * (1f - (2f * min(_e420, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e433 = (*c_5);
param_3 = _e433;
let _e434 = worldLight_f((&param_3));
phi_5489_ = _e434;
}
let _e436 = phi_5489_;
let _e438 = given.uToned;
if (_e438 > 0f) {
let _e440 = clamp(_e436, 0f, 1f);
if (_e440 < 0.5f) {
let _e444 = given.uTones[0i];
let _e447 = given.uTones[1i];
phi_5490_ = mix(_e444, _e447, vec3(smoothstep(0f, 0.5f, _e440)));
} else {
let _e453 = given.uTones[1i];
let _e456 = given.uTones[2i];
phi_5490_ = mix(_e453, _e456, vec3(smoothstep(0.5f, 1f, _e440)));
}
let _e461 = phi_5490_;
let _e462 = (*c_5);
(*c_5) = mix(_e462, _e461, vec3(_e438));
}
let _e465 = (*c_5);
param_4 = _e465;
let _e466 = worldLight_f((&param_4));
let _e468 = (*c_5);
let _e471 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e466), _e468, vec3((1f + (select(1.2f, 1f, (_e471 < 0f)) * _e471)))), vec3<f32>(0f, 0f, 0f));
let _e481 = given.uMist[3u];
if (_e481 > 0f) {
let _e484 = (*p_1)[1u];
let _e486 = clamp((0.5f + _e484), 0f, 1f);
let _e488 = given.uMistFrom;
if (_e488 < 0f) {
phi_5491_ = mix(1f, (1f - _e486), -(_e488));
} else {
phi_5491_ = mix(1f, _e486, _e488);
}
let _e495 = phi_5491_;
let _e496 = (*c_5);
let _e498 = given.uMist;
(*c_5) = mix(_e496, _e498.xyz, vec3(clamp((_e481 * mix(1f, (1.4f * _e495), abs(_e488))), 0f, 1f)));
}
let _e507 = (*c_5);
let _e509 = given.uEdge;
let _e510 = (*p_1);
return (_e507 * (1f - (_e509 * smoothstep(0.3f, 1.05f, length((_e510 * vec2<f32>(0.8f, 1.1f)))))));
}
fn scS_f(a: ptr<function, f32>, b: ptr<function, f32>, x: ptr<function, f32>) -> f32 {
let _e398 = (*x);
let _e399 = (*a);
let _e401 = (*b);
let _e402 = (*a);
(*x) = clamp(((_e398 - _e399) / (_e401 - _e402)), 0f, 1f);
let _e406 = (*x);
let _e407 = (*x);
let _e409 = (*x);
return ((_e406 * _e407) * (3f - (2f * _e409)));
}
fn noise_f(p_2: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_5: vec2<f32>;
var param_6: vec2<f32>;
var param_7: vec2<f32>;
var param_8: vec2<f32>;
let _e401 = (*p_2);
let _e402 = floor(_e401);
let _e403 = (*p_2);
let _e404 = fract(_e403);
f = ((_e404 * _e404) * (vec2<f32>(3f, 3f) - (_e404 * 2f)));
param_5 = _e402;
let _e409 = hash21_f((&param_5));
param_6 = (_e402 + vec2<f32>(1f, 0f));
let _e411 = hash21_f((&param_6));
let _e413 = f[0u];
param_7 = (_e402 + vec2<f32>(0f, 1f));
let _e416 = hash21_f((&param_7));
param_8 = (_e402 + vec2<f32>(1f, 1f));
let _e418 = hash21_f((&param_8));
let _e419 = f[0u];
let _e422 = f[1u];
return mix(mix(_e409, _e411, _e413), mix(_e416, _e418, _e419), _e422);
}
fn scAway_f(c_6: ptr<function, vec3<f32>>, p_3: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_9: vec2<f32>;
var param_10: vec2<f32>;
var b_1: vec2<f32>;
var param_11: f32;
var param_12: f32;
var param_13: f32;
var param_14: vec2<f32>;
var param_15: f32;
var param_16: f32;
var param_17: f32;
let _e409 = given.uOwn[7i];
if (_e409 > 0f) {
let _e412 = (*p_3)[1u];
let _e415 = clamp(((_e412 - 0.28f) * 2.5f), 0f, 1f);
let _e418 = given.uOwn[2i];
let _e422 = given.uVar;
let _e423 = max(_e418, 0f);
let _e431 = given.uKind[3i];
let _e434 = given.uKind[1i];
let _e436 = (*p_3);
param_9 = (_e436 * vec2<f32>(1.5f, 7f));
let _e438 = noise_f((&param_9));
let _e445 = given.uOwn[3i];
let _e448 = mix(mix(vec3<f32>(0.8f, 0.7f, 0.6f), vec3<f32>(0.62f, 0.68f, 0.7f), vec3(_e415)), mix(mix(_e431, _e434, vec3<f32>(0.35f, 0.35f, 0.35f)), _e431, vec3((0.5f + (0.5f * _e438)))), vec3(max(_e445, 0f)));
let _e450 = (*p_3)[0u];
let _e453 = given.uTime;
let _e456 = (*p_3)[1u];
param_10 = vec2<f32>(((_e450 * 1.3f) + (_e453 * 0.004f)), (_e456 * 24f));
let _e459 = noise_f((&param_10));
let _e481 = given.uPad;
let _e483 = given.uCue;
let _e489 = (*c_6);
let _e490 = scFar;
return mix(_e489, (mix(mix((_e448 * (0.94f + (0.12f * _e459))), (_e448 * (0.16f + (0.22f * exp((_e415 * -3f))))), vec3(max(max(-(_e418), 0f), (_e422 * (1f - _e423))))), (vec3<f32>(0.9f, 0.855f, 0.755f) * (0.97f - (0.1f * _e415))), vec3((0.75f * _e423))) * (1f + ((0.25f * exp((_e415 * -5f))) * (_e481 + (0.5f * _e483))))), vec3(_e490));
}
let _e493 = scTab;
let _e497 = -(_e409);
let _e498 = (vec2<f32>(0.055f, 0.05f) * _e497);
b_1 = ((abs(_e493.xy) - vec2<f32>(0.5f, 0.5f)) + _e498);
let _e501 = b_1[0u];
let _e503 = b_1[1u];
let _e504 = max(_e501, _e503);
let _e506 = scTab[0u];
let _e509 = scTab[1u];
let _e512 = (((_e506 * -0.6f) + _e509) * step(-0.02f, _e504));
param_11 = -0.02f;
param_12 = -0.004f;
param_13 = _e504;
let _e513 = scS_f((&param_11), (&param_12), (&param_13));
let _e515 = sign(_e512);
let _e523 = (*c_6);
(*c_6) = (_e523 * (1f + (((((0.5f * _e513) * _e515) * _e497) * select(-1f, 0.7f, (_e512 > 0f))) * _e515)));
let _e527 = given.uOwn[2i];
let _e534 = given.uKind[1i];
let _e537 = given.uKind[0i];
let _e545 = scTab;
b_1 = ((abs((_e545.xy + vec2<f32>(-0.02f, 0.022f))) - vec2<f32>(0.5f, 0.5f)) + _e498);
let _e551 = (*p_3);
param_14 = (_e551 * vec2<f32>(90f, 14f));
let _e553 = noise_f((&param_14));
let _e556 = b_1[0u];
let _e557 = b_1[1u];
param_15 = 0.03f;
param_16 = -0.015f;
param_17 = max(_e556, _e557);
let _e559 = scS_f((&param_15), (&param_16), (&param_17));
let _e564 = (*c_6);
let _e565 = scGap;
return mix(_e564, (mix(mix(vec3<f32>(0.05f, 0.045f, 0.045f), vec3<f32>(0.86f, 0.83f, 0.78f), vec3(clamp((1.6f * _e527), 0f, 1f))), (mix(_e534, _e537, vec3<f32>(0.5f, 0.5f, 0.5f)) * 0.22f), vec3((0.6f * max(-(_e527), 0f)))) * ((0.92f + (0.12f * _e553)) * (1f - (0.6f * _e559)))), vec3(_e565));
}
fn scSq_f(x_1: ptr<function, f32>) -> f32 {
let _e396 = (*x_1);
let _e397 = (*x_1);
return (_e396 * _e397);
}
fn hash11_f(n: ptr<function, f32>) -> f32 {
let _e396 = (*n);
return fract((sin((_e396 * 127.1f)) * 43758.547f));
}
fn band_f(x_2: ptr<function, f32>) -> f32 {
let _e396 = (*x_2);
let _e398 = (clamp(_e396, 0f, 1f) * 15f);
let _e400 = i32(floor(_e398));
let _e403 = given.uBands[_e400];
let _e408 = given.uBands[min((_e400 + 1i), 15i)];
return mix(_e403, _e408, fract(_e398));
}
fn scRidge_f(p_4: ptr<function, vec2<f32>>, n_1: ptr<function, f32>) -> f32 {
var param_18: vec2<f32>;
let _e399 = (*p_4)[0u];
let _e401 = (*n_1);
let _e405 = (*p_4)[1u];
let _e407 = (*n_1);
let _e409 = (*n_1);
param_18 = vec2<f32>((((_e399 * 1.9f) * _e401) + 3f), (((_e405 * 1.5f) * _e407) + _e409));
let _e412 = noise_f((&param_18));
return (1f - abs(((2f * _e412) - 1f)));
}
fn scLine_f(x_3: ptr<function, f32>) -> f32 {
var param_19: vec2<f32>;
var param_20: f32;
var param_21: vec2<f32>;
var param_22: f32;
var param_23: vec2<f32>;
var param_24: f32;
var phi_5446_: f32;
var phi_5447_: f32;
var phi_5448_: f32;
let _e402 = (*x_3);
let _e406 = given.uLoop;
let _e411 = ((-0.13f + (0.09f * _e402)) + (0.015f * (1f - cos((6.2831855f * _e406)))));
let _e414 = given.uOwn[0i];
phi_5446_ = _e411;
if (_e414 > 0f) {
let _e416 = (*x_3);
phi_5446_ = (_e411 - ((0.09f * _e416) * _e414));
}
let _e421 = phi_5446_;
let _e424 = given.uOwn[4i];
phi_5447_ = _e421;
if (_e424 != 0f) {
phi_5447_ = (_e421 + (_e424 * select(0.24f, 0.4f, (_e424 > 0f))));
}
let _e431 = phi_5447_;
let _e434 = given.uOwn[6i];
phi_5448_ = _e431;
if (_e434 > 0f) {
let _e436 = (*x_3);
param_19 = vec2<f32>(_e436, 0.3f);
param_20 = 0.9f;
let _e438 = scRidge_f((&param_19), (&param_20));
let _e441 = (*x_3);
param_21 = vec2<f32>(_e441, 2f);
param_22 = 2.4f;
let _e443 = scRidge_f((&param_21), (&param_22));
let _e447 = (*x_3);
param_23 = vec2<f32>(_e447, 5f);
param_24 = 6f;
let _e449 = scRidge_f((&param_23), (&param_24));
phi_5448_ = (_e431 + (_e434 * (((0.3f * (_e438 - 0.45f)) + (0.12f * (_e443 - 0.5f))) + (0.03f * (_e449 - 0.5f)))));
}
let _e456 = phi_5448_;
return _e456;
}
fn scAbove_f(q_1: ptr<function, vec2<f32>>) -> f32 {
var param_25: f32;
var phi_5449_: f32;
let _e398 = (*q_1)[1u];
let _e400 = (*q_1)[0u];
param_25 = _e400;
let _e401 = scLine_f((&param_25));
let _e402 = (_e398 - _e401);
let _e405 = given.uOwn[6i];
phi_5449_ = _e402;
if (_e405 < 0f) {
let _e408 = max(-(_e405), 0.04f);
let _e409 = (0.21f / _e408);
let _e411 = (*q_1)[0u];
phi_5449_ = ((fract((((_e402 + ((0.012599999f / _e408) * sin(((_e411 * 3f) + (2f * floor(((_e402 / _e409) + 0.28f))))))) / _e409) + 0.28f)) - 0.28f) * _e409);
}
let _e427 = phi_5449_;
return _e427;
}
fn scDense_f(q_2: ptr<function, vec2<f32>>) -> f32 {
var param_26: vec2<f32>;
var param_27: vec2<f32>;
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
var phi_5450_: f32;
var phi_5451_: f32;
var phi_5452_: f32;
var phi_5453_: f32;
let _e413 = (*q_2);
param_26 = _e413;
let _e414 = scAbove_f((&param_26));
let _e416 = (*q_2)[0u];
let _e419 = (*q_2)[1u];
let _e423 = given.uTime;
param_27 = vec2<f32>((((_e416 * 2.6f) - (0.5f * _e419)) + (_e423 * 0.008f)), (3f + (_e414 * 1.5f)));
let _e429 = noise_f((&param_27));
param_28 = ((_e414 - 0.11f) * 12f);
let _e432 = scSq_f((&param_28));
let _e436 = scAmt[3i];
param_29 = ((_e414 - 0.25f) * 8f);
let _e440 = scSq_f((&param_29));
let _e444 = scAmt[1i];
param_30 = ((_e414 + 0.04f) * 18f);
let _e449 = scSq_f((&param_30));
let _e453 = scAmt[2i];
param_31 = ((_e414 + 0.2f) * 9f);
let _e457 = scSq_f((&param_31));
let _e461 = scAmt[0i];
let _e467 = given.uSpace;
let _e478 = (*q_2)[1u];
param_32 = (0.5f + (0.9f * _e478));
let _e481 = band_f((&param_32));
let _e486 = given.uLow;
let _e487 = (0.1f * _e486);
param_33 = 0.2f;
param_34 = 0.9f;
param_35 = _e429;
let _e491 = scS_f((&param_33), (&param_34), (&param_35));
let _e499 = (*q_2)[1u];
param_36 = (0.5f + (0.9f * _e499));
let _e502 = band_f((&param_36));
param_37 = 0.1f;
param_38 = 0.9f;
param_39 = _e429;
let _e509 = scS_f((&param_37), (&param_38), (&param_39));
let _e513 = select(((exp((min(_e414, 0f) * 4f)) * (((0.42f + (0.5f * _e429)) + (0.22f * (_e502 - 0.2f))) + _e487)) + ((0.5f * ((exp(-(_e449)) * _e453) + (exp(-(_e457)) * _e461))) * _e509)), ((exp((-(max(_e414, 0f)) * mix((6f - _e467), (2.6f - (1.2f * _e467)), ((_e429 * _e429) * 1.3f)))) * (((0.62f + (0.55f * _e429)) + (0.22f * (_e481 - 0.2f))) + _e487)) + ((0.5f * ((exp(-(_e432)) * _e436) + (exp(-(_e440)) * _e444))) * _e491)), (_e414 > 0f));
let _e516 = given.uOwn[5i];
phi_5450_ = _e513;
if (_e516 > 0f) {
let _e520 = abs(_e414);
let _e526 = scStain[3u];
phi_5450_ = mix(_e513, max(_e513, (((0.35f + (0.6f * _e429)) * exp((_e520 * -1.1f))) + (0.35f * _e526))), _e516);
}
let _e532 = phi_5450_;
phi_5451_ = _e532;
if (_e516 < 0f) {
let _e535 = scStain[3u];
phi_5451_ = (_e532 + (_e516 * (0.26f - (0.2f * _e535))));
}
let _e541 = phi_5451_;
let _e544 = given.uOwn[6i];
phi_5452_ = _e541;
if (_e544 < 0f) {
let _e547 = abs(_e414);
phi_5452_ = (_e541 * (1f - ((0.35f * _e544) * exp((_e547 * -12f)))));
}
let _e555 = phi_5452_;
let _e558 = given.uOwn[0i];
phi_5453_ = _e555;
if (_e558 > 0f) {
let _e561 = (*q_2)[0u];
param_40 = 2.75f;
param_41 = 3.1f;
param_42 = ((abs(_e561) * _e558) * 2.173913f);
let _e565 = scS_f((&param_40), (&param_41), (&param_42));
phi_5453_ = (_e555 - ((2f * _e558) * _e565));
}
let _e569 = phi_5453_;
return _e569;
}
fn hash22_f(p_5: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_43: vec2<f32>;
var param_44: vec2<f32>;
let _e398 = (*p_5);
param_43 = _e398;
let _e399 = hash21_f((&param_43));
let _e400 = (*p_5);
param_44 = ((_e400 + vec2(_e399)) + vec2<f32>(17.3f, 17.3f));
let _e404 = hash21_f((&param_44));
return vec2<f32>(_e399, _e404);
}
fn scUnder_f(q_3: ptr<function, vec2<f32>>, t: ptr<function, f32>) -> vec3<f32> {
var param_45: vec2<f32>;
var param_46: vec2<f32>;
var param_47: vec2<f32>;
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
var param_79: f32;
var param_80: f32;
var param_81: f32;
var param_82: f32;
var param_83: f32;
var param_84: f32;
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
var param_103: f32;
var param_104: f32;
var param_105: f32;
var param_106: f32;
var param_107: f32;
var phi_5444_: vec3<f32>;
var phi_5445_: vec3<f32>;
let _e461 = (*q_3)[0u];
let _e464 = given.uTime;
let _e468 = (*q_3)[1u];
param_45 = vec2<f32>(((_e461 * 1.2f) + (_e464 * 0.006f)), (_e468 * 26f));
let _e471 = noise_f((&param_45));
let _e472 = (*q_3)[0u];
let _e476 = (*t);
param_46 = vec2<f32>(((_e472 * 1.7f) - (_e464 * 0.009f)), ((_e476 * 3f) + 7f));
let _e480 = noise_f((&param_46));
let _e481 = (*q_3)[0u];
let _e483 = (*t);
let _e487 = (*t);
param_47 = vec2<f32>((((_e481 * 2.1f) + (_e483 * 2f)) + 5f), ((_e487 * 4f) - (_e464 * 0.007f)));
let _e492 = noise_f((&param_47));
let _e493 = (*t);
let _e499 = (*t);
param_48 = 0f;
param_49 = 0.15f;
param_50 = abs(_e499);
let _e501 = scS_f((&param_48), (&param_49), (&param_50));
let _e503 = ((_e493 + (0.05f * (_e471 - 0.5f))) + ((0.22f * (_e480 - 0.5f)) * _e501));
param_51 = 0f;
param_52 = 0.12f;
param_53 = _e503;
let _e504 = scS_f((&param_51), (&param_52), (&param_53));
param_54 = 0.1f;
param_55 = 0.22f;
param_56 = _e503;
let _e507 = scS_f((&param_54), (&param_55), (&param_56));
param_57 = 0.18f;
param_58 = 0.36f;
param_59 = _e503;
let _e510 = scS_f((&param_57), (&param_58), (&param_59));
param_60 = 0.34f;
param_61 = 0.6f;
param_62 = _e503;
let _e513 = scS_f((&param_60), (&param_61), (&param_62));
param_63 = 0f;
param_64 = -0.06f;
param_65 = _e503;
let _e516 = scS_f((&param_63), (&param_64), (&param_65));
param_66 = -0.06f;
param_67 = -0.15f;
param_68 = _e503;
let _e519 = scS_f((&param_66), (&param_67), (&param_68));
param_69 = -0.14f;
param_70 = -0.26f;
param_71 = _e503;
let _e522 = scS_f((&param_69), (&param_70), (&param_71));
let _e524 = mix(mix(mix(mix(mix(mix(mix(vec3<f32>(0.98f, 0.86f, 0.62f), vec3<f32>(0.88f, 0.52f, 0.33f), vec3(_e504)), vec3<f32>(0.62f, 0.4f, 0.46f), vec3(_e507)), vec3<f32>(0.33f, 0.45f, 0.58f), vec3(_e510)), vec3<f32>(0.16f, 0.28f, 0.44f), vec3(_e513)), vec3<f32>(0.8f, 0.42f, 0.18f), vec3(_e516)), vec3<f32>(0.5f, 0.17f, 0.13f), vec3(_e519)), vec3<f32>(0.1f, 0.26f, 0.31f), vec3(_e522));
let _e527 = given.uOwn[3i];
phi_5444_ = _e524;
if (_e527 > 0f) {
let _e531 = given.uKind[4i];
let _e535 = given.uKind[3i];
param_72 = 0f;
param_73 = 0.13f;
param_74 = _e503;
let _e536 = scS_f((&param_72), (&param_73), (&param_74));
let _e541 = given.uKind[1i];
param_75 = 0.12f;
param_76 = 0.3f;
param_77 = _e503;
let _e542 = scS_f((&param_75), (&param_76), (&param_77));
let _e547 = given.uKind[2i];
param_78 = 0f;
param_79 = -0.08f;
param_80 = _e503;
let _e548 = scS_f((&param_78), (&param_79), (&param_80));
let _e553 = given.uKind[0i];
param_81 = -0.08f;
param_82 = -0.24f;
param_83 = _e503;
let _e554 = scS_f((&param_81), (&param_82), (&param_83));
let _e559 = given.uOwn[2i];
phi_5444_ = mix(_e524, (mix(mix(mix(mix(mix(_e531, vec3<f32>(1f, 1f, 1f), vec3<f32>(0.25f, 0.25f, 0.25f)), _e535, vec3(_e536)), _e541, vec3(_e542)), _e547, vec3(_e548)), _e553, vec3(_e554)) * mix(1.1f, 0.75f, max(_e559, 0f))), vec3(_e527));
}
let _e566 = phi_5444_;
let _e569 = given.uOwn[2i];
phi_5445_ = _e566;
if (_e569 > 0f) {
phi_5445_ = mix(_e566, ((_e566 * _e566) * 0.8f), vec3(_e569));
}
let _e576 = phi_5445_;
let _e578 = scWax[3i];
let _e582 = scAmt[3i];
param_84 = 0.35f;
param_85 = 0.65f;
param_86 = _e480;
let _e585 = scS_f((&param_84), (&param_85), (&param_86));
param_87 = 0.17f;
param_88 = 0.02f;
param_89 = abs((_e503 - 0.12f));
let _e589 = scS_f((&param_87), (&param_88), (&param_89));
let _e594 = scWax[1i];
let _e598 = scAmt[1i];
param_90 = 0.58f;
param_91 = 0.4f;
param_92 = _e492;
let _e601 = scS_f((&param_90), (&param_91), (&param_92));
param_93 = 0.22f;
param_94 = 0.04f;
param_95 = abs((_e503 - 0.27f));
let _e605 = scS_f((&param_93), (&param_94), (&param_95));
let _e610 = scWax[2i];
let _e614 = scAmt[2i];
param_96 = 0.3f;
param_97 = 0.6f;
param_98 = _e492;
let _e617 = scS_f((&param_96), (&param_97), (&param_98));
param_99 = 0.12f;
param_100 = 0.02f;
param_101 = abs((_e503 + 0.05f));
let _e621 = scS_f((&param_99), (&param_100), (&param_101));
let _e626 = scWax[0i];
let _e630 = scAmt[0i];
param_102 = 0.7f;
param_103 = 0.4f;
param_104 = _e480;
let _e633 = scS_f((&param_102), (&param_103), (&param_104));
param_105 = 0.2f;
param_106 = 0.04f;
param_107 = abs((_e503 + 0.22f));
let _e637 = scS_f((&param_105), (&param_106), (&param_107));
let _e640 = mix(mix(mix(mix(_e576, ((_e578 * 1.25f) + vec3<f32>(0.06f, 0.06f, 0.06f)), vec3(((clamp((_e582 * 1.5f), 0f, 1f) * _e585) * _e589))), ((_e594 * 1.15f) + vec3<f32>(0.04f, 0.04f, 0.04f)), vec3(((clamp((_e598 * 1.5f), 0f, 1f) * _e601) * _e605))), ((_e610 * 1.15f) + vec3<f32>(0.04f, 0.04f, 0.04f)), vec3(((clamp((_e614 * 1.5f), 0f, 1f) * _e617) * _e621))), ((_e626 * 1.5f) + vec3<f32>(0.06f, 0.06f, 0.06f)), vec3(((clamp((_e630 * 1.5f), 0f, 1f) * _e633) * _e637)));
let _e641 = scStain;
let _e645 = scStain;
let _e653 = scStain[3u];
return (mix(_e640, ((_e640 * 0.4f) + ((mix(vec3(dot(_e641.xyz, vec3<f32>(0.3f, 0.55f, 0.15f))), _e645.xyz, vec3<f32>(0.5f, 0.5f, 0.5f)) * vec3<f32>(1.06f, 0.98f, 0.88f)) * 0.7f)), vec3((0.4f * _e653))) * (0.8f + (0.4f * _e471)));
}
fn scPull_f(p_6: ptr<function, vec2<f32>>) -> vec2<f32> {
var v: vec2<f32>;
let _e399 = given.uOwn[0i];
if (_e399 > 0f) {
let _e402 = (0.46f / max(_e399, 0.0001f));
let _e403 = (*p_6);
let _e405 = given.uVar;
let _e410 = (_e403 + vec2<f32>(0f, (_e402 - (mix(0.08f, 0.46f, _e405) * _e399))));
v = _e410;
let _e412 = v[0u];
let _e414 = v[1u];
let _e415 = v[1u];
(*p_6) = vec2<f32>((_e402 * atan2(_e412, (_e414 + select(0f, 0.00001f, (abs(_e415) < 0.00001f))))), ((length(_e410) - _e402) + (mix(0f, 0.08f, _e405) * _e399)));
}
if (_e399 < 0f) {
let _e429 = (-1.5707964f * _e399);
let _e430 = cos(_e429);
let _e431 = sin(_e429);
let _e436 = (*p_6);
let _e438 = -(_e399);
(*p_6) = ((mat2x2<f32>(vec2<f32>(_e430, -(_e431)), vec2<f32>(_e431, _e430)) * _e436) * vec2<f32>(mix(1f, 1.2f, _e438), mix(1f, 0.58f, _e438)));
}
let _e443 = (*p_6);
return _e443;
}
fn scPlace_f(p_7: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_108: vec2<f32>;
var at: vec2<f32>;
var phi_5319_: f32;
let _e400 = given.uOwn[7i];
if (_e400 > 0f) {
let _e404 = (*p_7)[1u];
let _e410 = (*p_7)[0u];
let _e413 = (*p_7)[1u];
(*p_7) = (((vec2<f32>((_e410 * mix(1f, 0.62f, _e400)), (_e413 + 0.5f)) / vec2(max((1f - ((_e400 * 1.28f) * (_e404 + 0.5f))), 0.035f))) * vec2<f32>(1f, mix(1f, 0.36f, _e400))) - vec2<f32>(0f, 0.5f));
let _e422 = (*p_7)[1u];
let _e423 = (0.5f * _e400);
if (_e422 > _e423) {
let _e425 = (*p_7)[1u];
let _e426 = (*p_7)[1u];
phi_5319_ = mix(_e425, (_e423 + ((_e426 - _e423) * 0.3f)), _e400);
} else {
let _e431 = (*p_7)[1u];
phi_5319_ = _e431;
}
let _e433 = phi_5319_;
(*p_7)[1u] = _e433;
}
if (_e400 < 0f) {
let _e435 = (*p_7);
let _e436 = (_e435 * vec2<f32>(2.249719f, 2f));
let _e437 = floor(_e436);
param_108 = (_e437 + vec2<f32>(11f, 11f));
let _e439 = hash22_f((&param_108));
let _e441 = ((_e436 - _e437) - vec2<f32>(0.5f, 0.5f));
at = _e441;
let _e442 = (*p_7);
let _e444 = at[0u];
let _e447 = at[1u];
(*p_7) = mix(_e442, vec2<f32>((_e444 * 1.15f), (_e447 * 0.94f)), vec2(-(_e400)));
scTab = vec4<f32>(_e441.x, _e441.y, _e439.x, _e439.y);
}
let _e458 = (*p_7);
return _e458;
}
fn scB_f(p_8: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_109: vec2<f32>;
var param_110: vec2<f32>;
var c_7: vec3<f32>;
var seen: vec2<f32>;
var param_111: vec2<f32>;
var param_112: f32;
var param_113: f32;
var param_114: f32;
var b_2: vec2<f32>;
var param_115: f32;
var param_116: f32;
var param_117: f32;
var param_118: vec2<f32>;
var param_119: vec2<f32>;
var param_120: vec2<f32>;
var param_121: f32;
var param_122: f32;
var param_123: f32;
var param_124: f32;
var param_125: vec2<f32>;
var r_1: vec2<f32>;
var param_126: vec2<f32>;
var h2_: vec2<f32>;
var param_127: vec2<f32>;
var m: vec2<f32>;
var param_128: vec2<f32>;
var param_129: f32;
var param_130: f32;
var param_131: f32;
var param_132: f32;
var param_133: f32;
var param_134: f32;
var param_135: f32;
var param_136: f32;
var param_137: f32;
var param_138: f32;
var param_139: f32;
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
var param_151: f32;
var param_152: f32;
var param_153: f32;
var param_154: f32;
var param_155: f32;
var o2_: vec2<f32>;
var r_2: vec2<f32>;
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
var param_171: vec3<f32>;
var param_172: vec2<f32>;
var phi_5454_: f32;
var phi_5455_: i32;
var phi_5460_: f32;
var phi_5463_: f32;
var phi_5462_: f32;
var phi_5464_: f32;
var phi_5465_: f32;
var phi_5466_: f32;
var phi_5467_: f32;
var phi_4236_: bool;
var phi_5456_: f32;
var phi_4277_: bool;
var phi_4343_: bool;
var phi_5459_: vec3<f32>;
let _e468 = (*p_8);
param_109 = ((_e468 * vec2<f32>(1.3f, 30f)) + vec2<f32>(4f, 4f));
let _e471 = noise_f((&param_109));
let _e472 = (*p_8);
param_110 = (_e472 * vec2<f32>(3f, 110f));
let _e474 = noise_f((&param_110));
let _e475 = (*p_8);
let _e476 = scHw;
let _e479 = (_e475 - vec2<f32>((-0.3f * _e476), 0.28f));
let _e480 = dot(_e479, _e479);
let _e483 = exp((_e480 * -2.2f));
let _e492 = given.uTone;
c_7 = ((vec3<f32>(0.03f, 0.027f, 0.033f) * (0.7f + (0.6f * _e471))) + (((((vec3<f32>(0.17f, 0.175f, 0.19f) * _e483) * _e471) * _e471) * _e474) * (1f + _e492)));
let _e496 = (*p_8);
seen = _e496;
let _e499 = given.uOwn[2i];
let _e500 = max(_e499, 0f);
let _e502 = max(-(_e499), 0f);
let _e505 = given.uOwn[5i];
let _e506 = max(_e505, 0f);
let _e508 = max(-(_e505), 0f);
let _e511 = given.uOwn[1i];
if (_e511 < 0f) {
phi_5454_ = (-1.5f * _e511);
} else {
phi_5454_ = (-1f * _e511);
}
let _e516 = phi_5454_;
let _e517 = exp2(_e516);
let _e520 = given.uOwn[3i];
let _e522 = max(-(_e520), 0f);
scGap = 0f;
scFar = 0f;
let _e525 = given.uOwn[7i];
let _e526 = (_e525 != 0f);
if _e526 {
let _e527 = (*p_8);
param_111 = _e527;
let _e528 = scPlace_f((&param_111));
(*p_8) = _e528;
if (_e525 > 0f) {
let _e532 = seen[1u];
param_112 = 0.3f;
param_113 = 0.06f;
param_114 = (1f - ((1.28f * _e525) * (_e532 + 0.5f)));
let _e536 = scS_f((&param_112), (&param_113), (&param_114));
scFar = (_e525 * _e536);
} else {
let _e538 = scTab;
b_2 = ((abs(_e538.xy) - vec2<f32>(0.5f, 0.5f)) + (vec2<f32>(0.055f, 0.05f) * -(_e525)));
let _e546 = b_2[0u];
let _e548 = b_2[1u];
param_115 = -0.006f;
param_116 = 0.006f;
param_117 = max(_e546, _e548);
let _e550 = scS_f((&param_115), (&param_116), (&param_117));
scGap = _e550;
let _e553 = scTab[2u];
let _e557 = (*p_8)[0u];
(*p_8)[0u] = (_e557 + ((_e525 * -7f) * (_e553 - 0.5f)));
let _e561 = scTab[3u];
let _e565 = (*p_8)[1u];
(*p_8)[1u] = (_e565 + ((_e525 * 0.3f) * (_e561 - 0.5f)));
}
}
let _e569 = given.uOwn[0i];
let _e570 = (_e569 != 0f);
if _e570 {
let _e571 = (*p_8);
param_118 = _e571;
let _e572 = scPull_f((&param_118));
(*p_8) = _e572;
}
if (_e500 > 0f) {
let _e574 = c_7;
c_7 = mix(_e574, (vec3<f32>(0.936f, 0.8892f, 0.8003f) * (((0.84f + (0.1f * _e471)) + (0.05f * _e474)) + (0.1f * _e483))), vec3(_e500));
}
if (_e502 > 0f) {
let _e585 = c_7;
let _e588 = given.uKind[0i];
c_7 = mix(_e585, ((((_e588 * _e588) * 0.75f) + vec3<f32>(0.02f, 0.02f, 0.02f)) * ((0.75f + (0.4f * _e471)) + (0.3f * _e483))), vec3(_e502));
}
let _e599 = (*p_8);
param_119 = _e599;
let _e600 = scAbove_f((&param_119));
let _e602 = (*p_8)[1u];
let _e605 = (*p_8)[0u];
let _e607 = ((_e602 + 0.13f) - (0.09f * _e605));
let _e608 = scPx;
let _e610 = step(_e600, 0f);
let _e611 = (*p_8);
param_120 = _e611;
param_121 = _e600;
let _e612 = scUnder_f((&param_120), (&param_121));
param_122 = 0.45f;
param_123 = 0.9f;
param_124 = ((_e471 * 0.7f) + (_e474 * 0.4f));
let _e616 = scS_f((&param_122), (&param_123), (&param_124));
let _e620 = abs(_e600);
let _e625 = c_7;
c_7 = (_e625 + ((_e612 * (0.02f + (0.07f * _e616))) * exp((_e620 * -3f))));
phi_5455_ = 0i;
loop {
let _e628 = phi_5455_;
if (_e628 < 4i) {
let _e630 = f32(_e628);
let _e633 = ((0.26f - (0.03f * _e630)) * _e517);
let _e634 = (_e610 > 0.5f);
if _e634 {
let _e635 = (*p_8)[0u];
phi_5460_ = ((_e635 * 0.45f) - (_e607 * 2f));
} else {
let _e639 = (*p_8)[0u];
phi_5460_ = (_e639 - (0.8f * _e607));
}
let _e643 = phi_5460_;
let _e647 = (((_e643 / _e633) + (_e630 * 0.5f)) + 10f);
let _e648 = floor(_e647);
param_125 = vec2<f32>(_e648, (_e630 + (40f * _e610)));
let _e652 = hash21_f((&param_125));
let _e654 = ((_e647 - _e648) - 0.5f);
if _e634 {
if (_e628 == 2i) {
phi_5463_ = 0.28f;
} else {
phi_5463_ = select(0f, -0.5f, (_e628 == 3i));
}
let _e662 = phi_5463_;
phi_5464_ = ((0.06f + ((_e652 - 0.5f) * 0.16f)) + _e662);
} else {
if (_e628 == 2i) {
phi_5462_ = 0.42f;
} else {
phi_5462_ = select(0f, -0.5f, (_e628 == 3i));
}
let _e671 = phi_5462_;
phi_5464_ = ((0.8f + ((_e652 - 0.5f) * 0.24f)) - _e671);
}
let _e674 = phi_5464_;
phi_5465_ = _e674;
if (_e506 > 0f) {
let _e676 = (_e630 + _e648);
phi_5465_ = (_e674 + (_e506 * (((_e676 - (floor((_e676 / 2f)) * 2f)) * 1.5f) - 0.5f)));
}
let _e686 = phi_5465_;
phi_5467_ = _e686;
if (_e508 > 0f) {
if _e634 {
phi_5466_ = 0.05f;
} else {
phi_5466_ = (0.95f + (0.1f * (_e652 - 0.5f)));
}
let _e692 = phi_5466_;
phi_5467_ = mix(_e686, _e692, _e508);
}
let _e695 = phi_5467_;
let _e698 = ((0.0072f + (0.0009f * _e630)) * _e517);
let _e704 = ((mix(0.18f, 0.32f, _e652) * mix(_e517, 1f, 0.4f)) * (1f + (0.8f * _e508)));
let _e705 = cos(_e695);
let _e706 = sin(_e695);
let _e707 = (*p_8)[0u];
let _e709 = (*p_8)[1u];
let _e712 = (*p_8)[1u];
let _e714 = (*p_8)[0u];
r_1 = vec2<f32>(((_e705 * _e707) + (_e706 * _e709)), ((_e705 * _e712) - (_e706 * _e714)));
let _e724 = r_1[1u];
r_1[1u] = (_e724 + ((((0.1f * _e654) * _e654) * (_e652 - 0.3f)) * _e633));
let _e726 = r_1[1u];
let _e728 = floor((_e726 / _e698));
param_126 = vec2<f32>(_e728, ((_e648 * 7f) + _e630));
let _e732 = hash21_f((&param_126));
let _e734 = r_1[0u];
let _e736 = (_e732 * 5f);
let _e737 = ((_e734 / _e704) + _e736);
let _e738 = floor(_e737);
let _e740 = ((_e737 - _e738) - 0.5f);
param_127 = vec2<f32>((_e738 + (_e648 * 13f)), (_e728 + (_e630 * 29f)));
let _e746 = hash22_f((&param_127));
h2_ = _e746;
let _e750 = (_e728 + 0.5f);
m = vec2<f32>((((_e738 + 0.5f) - _e736) * _e704), (_e750 * _e698));
let _e754 = m[0u];
let _e757 = m[1u];
let _e760 = m[0u];
let _e762 = m[1u];
param_128 = vec2<f32>(((_e705 * _e754) - (_e706 * _e757)), ((_e706 * _e760) + (_e705 * _e762)));
let _e766 = scDense_f((&param_128));
param_129 = 0.35f;
param_130 = 0.5f;
param_131 = (abs(_e654) + (0.2f * (_e732 - 0.5f)));
let _e773 = scS_f((&param_129), (&param_130), (&param_131));
let _e776 = h2_[0u];
let _e778 = h2_[0u];
param_132 = (_e776 * 0.3f);
param_133 = ((_e778 * 0.3f) + 0.55f);
param_134 = ((_e766 - (0.16f * _e630)) - _e773);
let _e781 = scS_f((&param_132), (&param_133), (&param_134));
if (_e781 <= 0f) {
continue;
}
let _e784 = h2_[1u];
let _e787 = (0.5f * (0.6f + (0.4f * _e784)));
let _e792 = max((1f - ((_e740 * _e740) / (_e787 * _e787))), 0f);
let _e793 = r_1[1u];
let _e794 = h2_[1u];
let _e798 = h2_[0u];
let _e804 = (_e793 - (((_e750 + ((_e794 - 0.5f) * 0.35f)) + (((_e798 - 0.5f) * 0.35f) * _e740)) * _e698));
let _e817 = ((((_e698 * (0.04f + ((0.25f + (0.1f * _e492)) * _e781))) * sqrt(_e792)) * (1f + (0.35f * _e522))) * (1f + (0.6f * _e508)));
let _e819 = (abs(_e804) - _e817);
param_135 = (_e608 * 0.8f);
param_136 = (_e608 * -0.8f);
param_137 = _e819;
let _e821 = scS_f((&param_135), (&param_136), (&param_137));
param_138 = 0f;
param_139 = 0.2f;
param_140 = _e792;
let _e822 = scS_f((&param_138), (&param_139), (&param_140));
let _e826 = ((_e821 * _e822) * clamp((_e781 * 2f), 0f, 1f));
let _e827 = (1f - _e826);
let _e829 = scPx;
param_141 = (2.5f * _e829);
param_142 = 0f;
param_143 = _e819;
let _e831 = scS_f((&param_141), (&param_142), (&param_143));
let _e836 = c_7;
c_7 = (_e836 * (1f - ((((0.5f * _e827) * _e831) * _e781) * _e792)));
if (_e522 > 0f) {
let _e839 = c_7;
let _e840 = scPx;
let _e842 = scPx;
param_144 = (5f * _e840);
param_145 = 0f;
param_146 = abs((_e819 - (2f * _e842)));
let _e846 = scS_f((&param_144), (&param_145), (&param_146));
let _e848 = step(0f, _e804);
let _e850 = scPx;
param_147 = (7f * _e850);
param_148 = 0f;
param_149 = _e819;
let _e852 = scS_f((&param_147), (&param_148), (&param_149));
param_150 = 0.0035f;
param_151 = 0f;
param_152 = abs((_e819 - 0.0012f));
let _e868 = scS_f((&param_150), (&param_151), (&param_152));
c_7 = (mix(_e839, (_e839 * (1f + (_e522 * (((1.4f * _e846) * _e848) - ((0.7f * _e852) * step(_e804, 0f)))))), vec3(((_e827 * _e781) * _e792))) + (((((((vec3<f32>(0.3f, 0.27f, 0.23f) * _e522) * _e827) * _e868) * _e848) * _e781) * _e792) * (0.3f + _e483)));
}
let _e876 = c_7;
let _e879 = scPx;
let _e886 = h2_[0u];
c_7 = mix(_e876, (_e612 * (1.04f - ((0.32f + (0.5f * _e522)) * clamp((_e804 / max(_e817, _e879)), -0.6f, 1f)))), vec3((_e826 * (0.8f + (0.2f * _e886)))));
let _e896 = given.uHigh;
let _e901 = scPx;
let _e903 = scPx;
param_153 = (2f * _e901);
param_154 = 0f;
param_155 = abs((_e819 - (1.2f * _e903)));
let _e907 = scS_f((&param_153), (&param_154), (&param_155));
let _e916 = c_7[1u];
let _e921 = c_7;
c_7 = (_e921 + (((((((((vec3<f32>(0.22f, 0.21f, 0.2f) * (1f - (0.9f * _e500))) * (1f + (3.5f * _e896))) * _e827) * _e907) * step(0f, _e804)) * _e781) * _e792) * (0.15f + _e483)) * (1f - clamp((_e916 * 2.2f), 0f, 1f))));
continue;
} else {
break;
}
continuing {
phi_5455_ = (_e628 + 1i);
}
}
phi_4236_ = _e570;
if !(_e570) {
phi_4236_ = _e526;
}
let _e926 = phi_4236_;
phi_5456_ = _e607;
if _e926 {
let _e928 = seen[1u];
let _e931 = seen[0u];
phi_5456_ = ((_e928 + 0.13f) - (0.09f * _e931));
}
let _e935 = phi_5456_;
let _e937 = seen[0u];
let _e938 = scHw;
let _e940 = given.uTime;
let _e953 = vec2<f32>((_e937 - (_e938 * ((0.3f * sin((_e940 * 0.13f))) - 0.12f))), ((_e935 - 0.23f) - (0.05f * sin(((_e940 * 0.19f) + 1f)))));
o2_ = _e953;
let _e955 = given.uHits;
let _e956 = (_e955 > 0.003f);
phi_4277_ = _e956;
if _e956 {
phi_4277_ = (dot(_e953, _e953) < 0.09f);
}
let _e960 = phi_4277_;
if _e960 {
let _e962 = o2_[0u];
let _e965 = o2_[1u];
let _e968 = o2_[1u];
let _e970 = o2_[0u];
r_2 = vec2<f32>(((0.62f * _e962) + (0.785f * _e965)), ((0.62f * _e968) - (0.785f * _e970)));
let _e975 = r_2[0u];
let _e977 = r_2[0u];
let _e979 = r_2[0u];
let _e983 = r_2[1u];
r_2[1u] = (_e983 + (((0.22f * _e975) * _e977) + (0.06f * _e979)));
let _e985 = r_2[1u];
let _e987 = floor((_e985 * 47.61905f));
param_156 = (_e987 + 31f);
let _e989 = hash11_f((&param_156));
let _e990 = r_2[0u];
let _e991 = (_e989 - 0.5f);
let _e996 = ((_e990 - (0.13f * _e991)) / (0.12f + (0.09f * _e989)));
let _e998 = (abs(_e987) < 4.5f);
phi_4343_ = _e998;
if _e998 {
phi_4343_ = (abs(_e996) < 1f);
}
let _e1002 = phi_4343_;
if _e1002 {
let _e1003 = r_2[1u];
let _e1008 = (_e1003 - (((_e987 + 0.5f) + (0.35f * _e991)) * 0.021f));
let _e1018 = (((0.0044f * sqrt((1f - (_e996 * _e996)))) * (1.1f - (0.4f * _e996))) * (0.7f + (0.5f * _e989)));
param_157 = ((((_e996 - (7f * (1f - _e955))) + (0.6f * _e987)) + 2.2f) * 0.8f);
let _e1026 = scSq_f((&param_157));
let _e1028 = exp(-(_e1026));
let _e1031 = (abs(_e1008) - _e1018);
param_158 = 0.006f;
param_159 = 0f;
param_160 = _e1031;
let _e1032 = scS_f((&param_158), (&param_159), (&param_160));
let _e1035 = c_7;
let _e1036 = (_e1035 * (1f - ((0.6f * _e955) * _e1032)));
c_7 = _e1036;
let _e1040 = given.uKind[4i];
let _e1046 = scPx;
let _e1054 = scPx;
let _e1056 = scPx;
param_161 = _e1056;
param_162 = -(_e1054);
param_163 = _e1031;
let _e1057 = scS_f((&param_161), (&param_162), (&param_163));
param_164 = 0f;
param_165 = 0.4f;
param_166 = _e955;
let _e1058 = scS_f((&param_164), (&param_165), (&param_166));
c_7 = mix(_e1036, mix(((_e612 * 0.5f) + ((_e1040 * _e1040) * 0.5f)), vec3<f32>(1f, 0.94f, 0.84f), vec3(((0.7f + (0.3f * _e1028)) - (0.4f * clamp((_e1008 / max(_e1018, _e1046)), 0f, 1f))))), vec3(((_e1057 * _e1058) * (0.8f + (0.2f * _e1028)))));
}
}
let _e1065 = (*p_8)[0u];
let _e1066 = scHw;
let _e1069 = scHw;
let _e1072 = given.uCue;
let _e1075 = ((_e1065 + (1.1f * _e1066)) - ((2.4f * _e1069) * (1f - _e1072)));
let _e1076 = c_7;
let _e1077 = sqrt(_e1072);
let _e1079 = (-(_e1075) * _e1075);
let _e1084 = (-(_e600) * _e600);
let _e1089 = given.uMic;
c_7 = (_e1076 + (_e1076 * (((_e1077 * exp((_e1079 * 9f))) * exp((_e1084 * 130f))) + ((0.45f * _e1089) * exp((_e1084 * 60f))))));
let _e1102 = scPx;
param_167 = (2.5f * _e1102);
param_168 = 0f;
param_169 = _e620;
let _e1104 = scS_f((&param_167), (&param_168), (&param_169));
let _e1106 = c_7;
c_7 = (_e1106 + ((vec3<f32>(1f, 0.93f, 0.8f) * ((0.55f * _e1077) * exp((_e1079 * 7f)))) * _e1104));
let _e1109 = given.uKeys;
let _e1111 = (*p_8)[0u];
let _e1113 = (*p_8)[1u];
param_170 = (((_e1111 * 0.8f) - _e1113) * 4f);
let _e1116 = scSq_f((&param_170));
let _e1121 = c_7;
c_7 = (_e1121 * (1f + ((0.4f * _e1109) * exp(-(_e1116)))));
if _e526 {
let _e1123 = c_7;
param_171 = _e1123;
param_172 = _e496;
let _e1124 = scAway_f((&param_171), (&param_172));
phi_5459_ = _e1124;
} else {
let _e1125 = c_7;
phi_5459_ = _e1125;
}
let _e1127 = phi_5459_;
return _e1127;
}
fn scGround_f(y: ptr<function, f32>) -> vec3<f32> {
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
var param_184: f32;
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
var param_201: f32;
var param_202: f32;
var param_203: f32;
var param_204: f32;
var param_205: f32;
var param_206: f32;
var param_207: f32;
var param_208: f32;
var phi_5320_: vec3<f32>;
param_173 = -0.5f;
param_174 = -0.36f;
let _e432 = (*y);
param_175 = _e432;
let _e433 = scS_f((&param_173), (&param_174), (&param_175));
param_176 = -0.38f;
param_177 = -0.2f;
let _e436 = (*y);
param_178 = _e436;
let _e437 = scS_f((&param_176), (&param_177), (&param_178));
param_179 = -0.24f;
param_180 = -0.15f;
let _e440 = (*y);
param_181 = _e440;
let _e441 = scS_f((&param_179), (&param_180), (&param_181));
param_182 = -0.145f;
param_183 = -0.085f;
let _e444 = (*y);
param_184 = _e444;
let _e445 = scS_f((&param_182), (&param_183), (&param_184));
param_185 = -0.07f;
param_186 = 0.06f;
let _e448 = (*y);
param_187 = _e448;
let _e449 = scS_f((&param_185), (&param_186), (&param_187));
param_188 = 0.02f;
param_189 = 0.2f;
let _e452 = (*y);
param_190 = _e452;
let _e453 = scS_f((&param_188), (&param_189), (&param_190));
param_191 = 0.2f;
param_192 = 0.5f;
let _e456 = (*y);
param_193 = _e456;
let _e457 = scS_f((&param_191), (&param_192), (&param_193));
let _e459 = mix(mix(mix(mix(mix(mix(mix(vec3<f32>(0.13f, 0.07f, 0.065f), vec3<f32>(0.42f, 0.17f, 0.1f), vec3(_e433)), vec3<f32>(0.8f, 0.5f, 0.22f), vec3(_e437)), vec3<f32>(0.86f, 0.68f, 0.45f), vec3(_e441)), vec3<f32>(0.075f, 0.12f, 0.15f), vec3(_e445)), vec3<f32>(0.2f, 0.34f, 0.38f), vec3(_e449)), vec3<f32>(0.78f, 0.66f, 0.56f), vec3(_e453)), vec3<f32>(0.6f, 0.67f, 0.69f), vec3(_e457));
let _e462 = given.uOwn[3i];
phi_5320_ = _e459;
if (_e462 > 0f) {
let _e466 = given.uKind[0i];
param_194 = -0.5f;
param_195 = -0.3f;
let _e468 = (*y);
param_196 = _e468;
let _e469 = scS_f((&param_194), (&param_195), (&param_196));
let _e474 = given.uKind[2i];
param_197 = -0.26f;
param_198 = -0.12f;
let _e475 = (*y);
param_199 = _e475;
let _e476 = scS_f((&param_197), (&param_198), (&param_199));
let _e481 = given.uKind[4i];
param_200 = -0.1f;
param_201 = -0.05f;
let _e483 = (*y);
param_202 = _e483;
let _e484 = scS_f((&param_200), (&param_201), (&param_202));
let _e489 = given.uKind[1i];
param_203 = -0.03f;
param_204 = 0.1f;
let _e490 = (*y);
param_205 = _e490;
let _e491 = scS_f((&param_203), (&param_204), (&param_205));
let _e496 = given.uKind[3i];
param_206 = 0.12f;
param_207 = 0.42f;
let _e498 = (*y);
param_208 = _e498;
let _e499 = scS_f((&param_206), (&param_207), (&param_208));
phi_5320_ = mix(_e459, mix(mix(mix(mix(mix((_e466 * 0.32f), _e466, vec3(_e469)), _e474, vec3(_e476)), (_e481 * 0.8f), vec3(_e484)), _e489, vec3(_e491)), mix(_e496, vec3<f32>(1f, 1f, 1f), vec3<f32>(0.25f, 0.25f, 0.25f)), vec3(_e499)), vec3(_e462));
}
let _e505 = phi_5320_;
return _e505;
}
fn rot_f(a_1: ptr<function, f32>) -> mat2x2<f32> {
let _e396 = (*a_1);
let _e397 = cos(_e396);
let _e398 = (*a_1);
let _e399 = sin(_e398);
return mat2x2<f32>(vec2<f32>(_e397, -(_e399)), vec2<f32>(_e399, _e397));
}
fn scCoat_f(q_4: ptr<function, vec2<f32>>) -> f32 {
var param_209: vec2<f32>;
var param_210: vec2<f32>;
var param_211: f32;
var param_212: vec2<f32>;
var phi_5419_: f32;
var phi_5418_: vec2<f32>;
var phi_5417_: f32;
var phi_5416_: i32;
var local: f32;
var local_1: f32;
var local_2: vec2<f32>;
var local_3: f32;
let _e401 = (*q_4)[1u];
let _e404 = (*q_4)[0u];
(*q_4)[0u] = (_e404 + (0.12f * _e401));
let _e406 = (*q_4);
param_209 = (_e406 * vec2<f32>(3f, 4f));
let _e408 = noise_f((&param_209));
let _e409 = (*q_4);
phi_5419_ = 1f;
phi_5418_ = ((_e409 * vec2<f32>(9f, 5f)) + vec2((_e408 * 1.5f)));
phi_5417_ = 0f;
phi_5416_ = 0i;
loop {
let _e415 = phi_5419_;
let _e417 = phi_5418_;
let _e419 = phi_5417_;
let _e421 = phi_5416_;
local = _e419;
if (_e421 < 3i) {
param_210 = _e417;
let _e423 = noise_f((&param_210));
let _e427 = (1f - abs(((2f * _e423) - 1f)));
param_211 = 0.5f;
let _e431 = rot_f((&param_211));
local_1 = (_e415 * 0.45f);
local_2 = (((_e431 * _e417) * 2.1f) + vec2<f32>(3.7f, 3.7f));
local_3 = (_e419 + ((_e415 * _e427) * _e427));
continue;
} else {
break;
}
continuing {
let _e449 = local_1;
phi_5419_ = _e449;
let _e452 = local_2;
phi_5418_ = _e452;
let _e455 = local_3;
phi_5417_ = _e455;
phi_5416_ = (_e421 + 1i);
}
}
let _e439 = local;
let _e442 = (*q_4);
param_212 = (_e442 * 150f);
let _e444 = noise_f((&param_212));
return (((2f * _e408) + (2.6f * _e439)) + (0.3f * _e444));
}
fn scScrape_f(q_5: ptr<function, vec2<f32>>, s: ptr<function, vec2<f32>>, paint: ptr<function, bool>) -> vec4<f32> {
var param_213: vec2<f32>;
var param_214: vec2<f32>;
var param_215: vec2<f32>;
var param_216: vec2<f32>;
var param_217: vec2<f32>;
var param_218: f32;
var param_219: f32;
var param_220: f32;
var param_221: vec2<f32>;
var param_222: f32;
var param_223: f32;
var param_224: f32;
var param_225: vec2<f32>;
var param_226: vec2<f32>;
var param_227: vec2<f32>;
var param_228: vec2<f32>;
var param_229: f32;
var param_230: f32;
var param_231: f32;
var param_232: f32;
var param_233: f32;
var param_234: vec2<f32>;
var param_235: f32;
var param_236: f32;
var param_237: f32;
var param_238: vec2<f32>;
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
var param_257: f32;
var param_258: f32;
var param_259: f32;
var phi_5362_: f32;
var phi_5340_: f32;
var phi_5327_: f32;
var phi_5326_: f32;
var phi_5325_: f32;
var phi_5328_: vec3<f32>;
var phi_5329_: vec3<f32>;
var phi_5345_: vec3<f32>;
var phi_5346_: f32;
var phi_5344_: vec3<f32>;
var phi_5343_: i32;
var phi_5350_: f32;
var phi_5348_: f32;
var phi_5351_: f32;
var phi_5352_: f32;
var phi_5366_: f32;
var phi_5369_: f32;
var phi_5368_: f32;
var phi_5370_: f32;
var phi_5382_: vec3<f32>;
var phi_5404_: vec3<f32>;
var phi_5405_: f32;
var phi_5403_: vec3<f32>;
var local_4: vec3<f32>;
var local_5: vec3<f32>;
var local_6: vec3<f32>;
var local_7: f32;
let _e447 = (*q_5)[0u];
let _e450 = (*q_5)[1u];
param_213 = vec2<f32>((_e447 * 0.5f), (_e450 * 3f));
let _e453 = noise_f((&param_213));
let _e454 = (_e453 - 0.5f);
let _e456 = (*q_5)[1u];
(*q_5)[1u] = (_e456 + (0.01f * _e454));
let _e460 = given.uOwn[2i];
let _e461 = max(_e460, 0f);
let _e463 = max(-(_e460), 0f);
let _e466 = given.uOwn[5i];
let _e467 = max(_e466, 0f);
let _e469 = max(-(_e466), 0f);
let _e472 = given.uOwn[1i];
if (_e472 != 0f) {
let _e476 = (*q_5);
(*q_5) = (_e476 * exp2((1.25f * _e472)));
}
let _e478 = (*q_5)[0u];
let _e481 = (*q_5)[1u];
param_214 = vec2<f32>(((_e478 * 0.9f) + 3f), (_e481 * 21f));
let _e484 = noise_f((&param_214));
let _e485 = (*q_5)[0u];
let _e487 = (*q_5)[1u];
param_215 = vec2<f32>((_e485 * 2f), (_e487 * 78f));
let _e490 = noise_f((&param_215));
let _e491 = (*q_5)[0u];
let _e493 = (*q_5)[1u];
param_216 = vec2<f32>((_e491 * 6f), (_e493 * 270f));
let _e496 = noise_f((&param_216));
let _e497 = (*q_5)[0u];
let _e499 = (*q_5)[1u];
param_217 = vec2<f32>((_e497 * 0.22f), ((_e499 * 47f) + 9f));
let _e503 = noise_f((&param_217));
param_218 = 0.66f;
param_219 = 0.92f;
param_220 = _e503;
let _e504 = scS_f((&param_218), (&param_219), (&param_220));
let _e507 = (_e504 * (0.4f + (0.6f * _e484)));
let _e508 = (*q_5)[0u];
let _e511 = (*q_5)[1u];
param_221 = vec2<f32>(((_e508 * 1.7f) + 40f), (_e511 * 6f));
let _e514 = noise_f((&param_221));
param_222 = 0.5f;
param_223 = 0.85f;
param_224 = _e514;
let _e515 = scS_f((&param_222), (&param_223), (&param_224));
let _e516 = (*q_5)[0u];
let _e517 = (*q_5)[1u];
let _e521 = (*q_5)[1u];
param_225 = vec2<f32>(((_e516 - (0.1f * _e517)) * 95f), (_e521 * 9f));
let _e524 = noise_f((&param_225));
let _e526 = (_e515 * (_e524 - 0.5f));
let _e527 = (*q_5)[0u];
let _e531 = (*q_5)[1u];
param_226 = vec2<f32>(((_e527 * 11f) + (3f * _e484)), (_e531 * 44f));
let _e534 = noise_f((&param_226));
let _e536 = (*q_5)[0u];
let _e538 = (*q_5)[1u];
param_227 = vec2<f32>((_e536 * 27f), (_e538 * 110f));
let _e541 = noise_f((&param_227));
let _e546 = (((_e534 * 0.65f) + (0.35f * _e541)) + (0.25f * (_e496 - 0.5f)));
let _e547 = (_e467 > 0f);
phi_5362_ = _e546;
if _e547 {
let _e549 = (*q_5);
param_228 = ((_e549 * vec2<f32>(6f, 15f)) + vec2<f32>(70f, 70f));
let _e552 = noise_f((&param_228));
phi_5362_ = (_e546 + ((_e467 * 0.5f) * (_e552 - 0.5f)));
}
let _e557 = phi_5362_;
let _e558 = (_e469 > 0f);
phi_5340_ = _e507;
phi_5327_ = _e526;
phi_5326_ = _e496;
phi_5325_ = _e490;
if _e558 {
let _e559 = (1f - _e469);
phi_5340_ = (_e507 * _e559);
phi_5327_ = (_e526 * _e559);
phi_5326_ = mix(_e496, 0.5f, (0.75f * _e469));
phi_5325_ = mix(_e490, 0.5f, (0.8f * _e469));
}
let _e567 = phi_5340_;
let _e569 = phi_5327_;
let _e571 = phi_5326_;
let _e573 = phi_5325_;
let _e577 = (0.25f * _e484);
let _e582 = (*s)[1u];
let _e591 = (*paint);
phi_5345_ = vec3<f32>(0f, 0f, 0f);
if _e591 {
param_229 = (((_e582 + (0.11f * (_e484 - 0.5f))) + (0.07f * (_e573 - 0.5f))) + (0.05f * _e454));
let _e592 = scGround_f((&param_229));
let _e595 = (_e592 * (0.86f + (0.28f * _e571)));
phi_5328_ = _e595;
if (_e461 > 0f) {
param_230 = 0.62f;
param_231 = 0.9f;
param_232 = _e484;
let _e600 = scS_f((&param_230), (&param_231), (&param_232));
phi_5328_ = mix(_e595, (vec3<f32>(0.9f, 0.855f, 0.755f) * (0.94f + (0.12f * _e571))), vec3((_e461 * (0.86f - (0.3f * _e600)))));
}
let _e607 = phi_5328_;
phi_5329_ = _e607;
if (_e463 > 0f) {
phi_5329_ = (_e607 * mix(1f, (0.2f + _e577), _e463));
}
let _e613 = phi_5329_;
let _e615 = scStain;
let _e620 = scStain[3u];
phi_5345_ = mix(_e613, ((_e613 * 0.5f) + (_e615.xyz * 0.6f)), vec3((0.55f * _e620)));
}
let _e625 = phi_5345_;
let _e631 = given.uHigh;
let _e639 = (*s)[1u];
param_233 = (_e639 + 0.5f);
let _e641 = band_f((&param_233));
phi_5346_ = (((((0.5f * _e484) + (0.45f * _e573)) + ((0.16f * _e571) * (0.7f + _e631))) + (0.5f * _e569)) + (1.1f * _e567));
phi_5344_ = _e625;
phi_5343_ = 0i;
loop {
let _e643 = phi_5346_;
let _e645 = phi_5344_;
let _e647 = phi_5343_;
local_4 = _e645;
local_5 = _e645;
local_6 = _e645;
local_7 = _e643;
if (_e647 < 6i) {
let _e649 = f32(_e647);
let _e650 = (*q_5)[0u];
let _e654 = (*q_5)[1u];
param_234 = vec2<f32>(((_e650 * 0.8f) + (_e649 * 5f)), ((_e654 * 5f) + (_e649 * 9f)));
let _e659 = noise_f((&param_234));
let _e660 = (_e647 < 5i);
if _e660 {
let _e661 = (*s)[1u];
let _e663 = table_0[_e647];
let _e667 = ((_e661 - _e663) / select(0.11f, 0.05f, (_e647 == 4i)));
let _e672 = scAmt[_e647];
phi_5350_ = ((0.55f + ((0.055f * _e667) * _e667)) - (0.17f * _e672));
} else {
let _e677 = (*s)[1u];
param_235 = 0.1f;
param_236 = 0.5f;
let _e682 = (*s)[1u];
param_237 = _e682;
let _e683 = scS_f((&param_235), (&param_236), (&param_237));
phi_5350_ = (((0.64f - (0.09f * _e641)) + (0.02f * cos((_e677 * 9f)))) - (0.04f * _e683));
}
let _e687 = phi_5350_;
phi_5351_ = _e687;
if (_e460 != 0f) {
if (_e647 == 5i) {
phi_5348_ = ((0.16f * _e463) - (0.07f * _e461));
} else {
phi_5348_ = (0.05f * _e461);
}
let _e695 = phi_5348_;
phi_5351_ = (_e687 + _e695);
}
let _e698 = phi_5351_;
phi_5352_ = _e698;
if _e547 {
phi_5352_ = (_e698 - (0.05f * _e467));
}
let _e702 = phi_5352_;
if (_e702 > 0.88f) {
phi_5405_ = _e643;
phi_5403_ = _e645;
continue;
}
let _e704 = (*q_5)[0u];
let _e708 = (*q_5)[1u];
param_238 = vec2<f32>(((_e704 * 1.1f) + (_e649 * 17.3f)), ((_e708 * select(13f, 26f, (_e647 == 5i))) + (_e649 * 31.7f)));
let _e715 = noise_f((&param_238));
let _e719 = (((0.56f * _e715) + (0.44f * ((((0.42f * _e573) + (0.33f * _e571)) + _e577) + (0.16f * _e569)))) - _e702);
param_239 = 0.5f;
param_240 = 0.75f;
param_241 = _e659;
let _e720 = scS_f((&param_239), (&param_240), (&param_241));
param_242 = 0.02f;
param_243 = 0.25f;
param_244 = (_e557 - 0.42f);
let _e723 = scS_f((&param_242), (&param_243), (&param_244));
let _e724 = ((_e720 * 0.28f) * _e723);
phi_5366_ = _e724;
if _e547 {
param_245 = 0.2f;
param_246 = 0.5f;
param_247 = _e659;
let _e725 = scS_f((&param_245), (&param_246), (&param_247));
param_248 = 0f;
param_249 = 0.16f;
param_250 = (_e557 - 0.4f);
let _e728 = scS_f((&param_248), (&param_249), (&param_250));
phi_5366_ = mix(_e724, ((_e725 * 0.4f) * _e728), _e467);
}
let _e732 = phi_5366_;
phi_5369_ = _e719;
phi_5368_ = _e732;
if _e558 {
phi_5369_ = (_e719 + (0.02f * _e469));
phi_5368_ = (_e732 * (1f - _e469));
}
let _e738 = phi_5369_;
let _e740 = phi_5368_;
let _e741 = (_e738 - _e740);
param_251 = 0.55f;
param_252 = 0.25f;
param_253 = _e659;
let _e742 = scS_f((&param_251), (&param_252), (&param_253));
let _e743 = mix(0.008f, 0.1f, _e742);
phi_5370_ = _e743;
if _e558 {
phi_5370_ = mix(_e743, 0.16f, _e469);
}
let _e746 = phi_5370_;
param_254 = -(_e746);
param_255 = _e746;
param_256 = _e741;
let _e748 = scS_f((&param_254), (&param_255), (&param_256));
param_257 = 0f;
param_258 = 0.22f;
param_259 = _e741;
let _e749 = scS_f((&param_257), (&param_258), (&param_259));
let _e754 = (*paint);
phi_5404_ = _e645;
if (_e754 && (_e748 > 0f)) {
if _e660 {
let _e758 = scWax[_e647];
phi_5382_ = _e758;
} else {
phi_5382_ = vec3<f32>(0.9f, 0.855f, 0.755f);
}
let _e760 = phi_5382_;
let _e763 = (_e760 * (0.82f + (0.34f * _e573)));
phi_5404_ = mix(_e645, mix(mix(mix(_e645, ((_e645 * _e763) * 1.5f), vec3<f32>(0.6f, 0.6f, 0.6f)), _e763, vec3<f32>(0.35f, 0.35f, 0.35f)), _e763, vec3(_e749)), vec3(_e748));
}
let _e773 = phi_5404_;
phi_5405_ = (_e643 + (_e748 * (0.5f + (1.1f * _e749))));
phi_5403_ = _e773;
continue;
} else {
break;
}
continuing {
let _e775 = phi_5405_;
let _e777 = phi_5403_;
phi_5346_ = _e775;
phi_5344_ = _e777;
phi_5343_ = (_e647 + 1i);
}
}
let _e780 = local_4;
let _e783 = local_5;
let _e786 = local_6;
let _e789 = local_7;
return vec4<f32>(_e780.x, _e783.y, _e786.z, _e789);
}
fn scPanel_f(p_9: ptr<function, vec2<f32>>, drift: ptr<function, f32>, paint_1: ptr<function, bool>, d: ptr<function, f32>) -> vec4<f32> {
var seen_1: vec2<f32>;
var param_260: vec2<f32>;
var param_261: vec2<f32>;
var param_262: f32;
var param_263: vec2<f32>;
var param_264: f32;
var param_265: vec2<f32>;
var param_266: vec2<f32>;
var param_267: vec2<f32>;
var s_1: vec2<f32>;
var q_6: vec2<f32>;
var param_268: vec2<f32>;
var param_269: vec2<f32>;
var param_270: vec2<f32>;
var param_271: vec2<f32>;
var param_272: bool;
var param_273: vec2<f32>;
var param_274: vec2<f32>;
var param_275: vec2<f32>;
var param_276: vec2<f32>;
var param_277: f32;
var param_278: vec2<f32>;
var param_279: vec2<f32>;
var param_280: bool;
var param_281: f32;
var param_282: f32;
var param_283: f32;
var param_284: f32;
var param_285: f32;
var param_286: f32;
var param_287: f32;
var param_288: f32;
var param_289: f32;
var phi_5420_: f32;
var phi_5421_: f32;
var phi_5422_: f32;
var phi_5423_: vec3<f32>;
var phi_5424_: vec3<f32>;
var phi_5425_: vec3<f32>;
var phi_5426_: vec3<f32>;
var phi_5427_: vec3<f32>;
let _e432 = (*p_9);
seen_1 = _e432;
let _e435 = given.uOwn[0i];
if (_e435 != 0f) {
let _e437 = (*p_9);
param_260 = _e437;
let _e438 = scPull_f((&param_260));
(*p_9) = _e438;
}
let _e441 = given.uOwn[6i];
if (_e441 > 0f) {
let _e443 = (*p_9);
param_261 = _e443;
param_262 = 1f;
let _e444 = scRidge_f((&param_261), (&param_262));
let _e447 = (*p_9);
param_263 = (_e447 + vec2<f32>(4f, 4f));
param_264 = 2.6f;
let _e449 = scRidge_f((&param_263), (&param_264));
let _e456 = given.uOwn[7i];
let _e462 = (*p_9)[1u];
(*p_9)[1u] = (_e462 - ((_e441 * ((0.3f * (_e444 - 0.55f)) + (0.13f * (_e449 - 0.5f)))) * (1f - (0.5f * max(_e456, 0f)))));
}
let _e466 = given.uOwn[7i];
if (_e466 < 0f) {
let _e471 = scTab[2u];
let _e473 = (*drift);
(*drift) = (_e473 + ((_e466 * -9f) * _e471));
let _e477 = scTab[3u];
let _e481 = (*p_9)[1u];
(*p_9)[1u] = (_e481 + ((_e466 * -0.62f) * (_e477 - 0.5f)));
}
let _e483 = scHw;
let _e486 = (*p_9)[1u];
let _e489 = scHw;
let _e492 = given.uLoop;
let _e494 = cos((6.2831855f * _e492));
let _e500 = (*p_9)[0u];
let _e502 = (*p_9)[1u];
let _e504 = (*drift);
param_265 = vec2<f32>((_e502 * 70f), (_e504 * 9f));
let _e507 = noise_f((&param_265));
(*d) = ((_e500 - ((((_e483 * 0.42f) + (0.1f * _e486)) + ((0.06f * _e489) * (1f - _e494))) - 0.03f)) - (0.004f * _e507));
let _e512 = given.uOwn[4i];
if (_e512 != 0f) {
if (_e512 > 0f) {
phi_5420_ = (1.3f + (2f * max(_e435, 0f)));
} else {
phi_5420_ = 0.62f;
}
let _e519 = phi_5420_;
let _e521 = (*d);
(*d) = (_e521 - (_e512 * _e519));
}
if (_e441 < 0f) {
let _e524 = (*d);
let _e525 = scHw;
let _e536 = seen_1[1u];
let _e538 = seen_1[0u];
let _e542 = (*drift);
param_266 = vec2<f32>((atan2(_e536, (_e538 + 0.00001f)) * 22f), (_e542 * 9f));
let _e545 = noise_f((&param_266));
param_267 = (_e432 * 5f);
let _e549 = noise_f((&param_267));
(*d) = mix(_e524, (((((length((_e432 - vec2<f32>((-0.06f * _e525), 0.02f))) - 0.34f) - (0.25f * _e512)) - (0.012f * _e494)) - (0.006f * _e545)) + (0.012f * _e549)), -(_e441));
}
if (_e466 > 0f) {
let _e555 = (*d);
(*d) = mix(_e555, -1f, (clamp((2f * _e466), 0f, 1f) * step(0f, _e512)));
}
let _e561 = (*p_9)[0u];
let _e562 = (*p_9)[1u];
let _e563 = (*p_9)[0u];
let _e566 = (*p_9)[0u];
let _e571 = vec2<f32>(_e561, ((_e562 + (0.03f * _e563)) + (0.01f * sin((_e566 * 2.3f)))));
s_1 = _e571;
let _e572 = (*p_9)[0u];
let _e573 = (*drift);
let _e576 = s_1[1u];
let _e577 = vec2<f32>((_e572 + _e573), _e576);
q_6 = _e577;
let _e578 = (*p_9)[1u];
let _e580 = (*drift);
param_268 = vec2<f32>((_e578 * 9f), (_e580 * 1.5f));
let _e583 = noise_f((&param_268));
let _e584 = (*p_9)[1u];
let _e586 = (*drift);
param_269 = vec2<f32>((_e584 * 37f), (_e586 * 5f));
let _e589 = noise_f((&param_269));
let _e594 = (*d);
if (_e594 < 0f) {
param_270 = _e577;
param_271 = _e571;
let _e596 = (*paint_1);
param_272 = _e596;
let _e597 = scScrape_f((&param_270), (&param_271), (&param_272));
return _e597;
}
let _e598 = (*d);
let _e599 = (_e598 / ((0.012f + (0.03f * _e583)) + (0.012f * _e589)));
let _e600 = (_e599 < 1f);
if _e600 {
phi_5421_ = sqrt(max(((4f * (_e599 + 0.06f)) * (1f - _e599)), 0f));
} else {
phi_5421_ = 0f;
}
let _e608 = phi_5421_;
param_273 = _e577;
let _e609 = scCoat_f((&param_273));
if _e600 {
let _e619 = (*p_9)[1u];
param_274 = vec2<f32>(((_e599 * 3f) + (4f * _e589)), (_e619 * 130f));
let _e622 = noise_f((&param_274));
phi_5422_ = (1.5f * _e622);
} else {
phi_5422_ = 0f;
}
let _e625 = phi_5422_;
let _e627 = (*paint_1);
phi_5427_ = vec3<f32>(0.9f, 0.855f, 0.755f);
if _e627 {
param_275 = ((_e577 * vec2<f32>(2f, 3f)) + vec2<f32>(9f, 9f));
let _e630 = noise_f((&param_275));
param_276 = ((_e577 * vec2<f32>(6f, 5f)) + vec2<f32>(1f, 1f));
let _e633 = noise_f((&param_276));
let _e634 = s_1[1u];
param_277 = (_e634 + (0.16f * (_e630 - 0.5f)));
let _e638 = scGround_f((&param_277));
let _e643 = mix(vec3<f32>(0.1f, 0.12f, 0.14f), _e638, vec3((0.05f + ((0.5f * _e630) * _e633))));
let _e646 = given.uOwn[2i];
phi_5423_ = _e643;
if (_e646 > 0f) {
phi_5423_ = mix(_e643, (vec3<f32>(0.9f, 0.855f, 0.755f) * (0.8f + (0.2f * _e633))), vec3((0.92f * _e646)));
}
let _e655 = phi_5423_;
phi_5424_ = _e655;
if (_e646 < 0f) {
phi_5424_ = (_e655 * (1f + (0.5f * _e646)));
}
let _e661 = phi_5424_;
let _e664 = given.uOwn[3i];
phi_5425_ = _e661;
if (_e664 > 0f) {
let _e669 = given.uKind[1i];
phi_5425_ = mix(_e661, (((_e661 * 0.5f) + (_e669 * 0.16f)) + (_e669 * ((0.35f * _e646) * step(0f, _e646)))), vec3(_e664));
}
let _e680 = phi_5425_;
phi_5426_ = _e680;
if (_e599 < 1.25f) {
let _e683 = q_6[0u];
let _e685 = s_1[1u];
param_278 = vec2<f32>((_e683 * 0.2f), (_e685 + ((0.02f * _e599) * _e589)));
param_279 = _e571;
param_280 = true;
let _e690 = scScrape_f((&param_278), (&param_279), (&param_280));
param_281 = 1.2f;
param_282 = 0.85f;
param_283 = _e599;
let _e693 = scS_f((&param_281), (&param_282), (&param_283));
phi_5426_ = mix(_e680, mix(_e690.xyz, vec3<f32>(0.9f, 0.855f, 0.755f), vec3<f32>(0.18f, 0.18f, 0.18f)), vec3(_e693));
}
let _e697 = phi_5426_;
param_284 = 2.4f;
param_285 = 0.95f;
param_286 = _e599;
let _e698 = scS_f((&param_284), (&param_285), (&param_286));
param_287 = 0.9f;
param_288 = 1f;
param_289 = _e599;
let _e700 = scS_f((&param_287), (&param_288), (&param_289));
phi_5427_ = (_e697 * (1f - ((0.6f * _e698) * _e700)));
}
let _e705 = phi_5427_;
return vec4<f32>(_e705.x, _e705.y, _e705.z, (((2f + (0.8f * _e609)) + (_e608 * (5f + (2f * _e589)))) + _e625));
}
fn scA_f(p_10: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_290: vec2<f32>;
var param_291: vec2<f32>;
var param_292: f32;
var param_293: f32;
var param_294: f32;
var b_3: vec2<f32>;
var param_295: f32;
var param_296: f32;
var param_297: f32;
var a_2: vec4<f32>;
var param_298: vec2<f32>;
var param_299: f32;
var param_300: bool;
var param_301: f32;
var param_302: vec2<f32>;
var param_303: f32;
var param_304: bool;
var param_305: f32;
var n_2: vec2<f32>;
var param_306: vec2<f32>;
var param_307: f32;
var param_308: f32;
var param_309: f32;
var param_310: f32;
var param_311: f32;
var param_312: f32;
var param_313: f32;
var param_314: f32;
var param_315: vec3<f32>;
var param_316: vec2<f32>;
var phi_2300_: bool;
var phi_5434_: vec2<f32>;
var phi_5433_: vec2<f32>;
var phi_5431_: vec2<f32>;
var phi_5436_: f32;
var phi_5437_: f32;
var phi_5438_: f32;
var phi_5439_: f32;
var phi_5440_: f32;
var phi_5442_: vec3<f32>;
var phi_5441_: f32;
var phi_5443_: vec3<f32>;
let _e427 = given.uTravel;
let _e431 = (3f + (24f * sin((_e427 * 0.00046f))));
let _e432 = (*p_10);
let _e433 = (*p_10);
let _e434 = (_e433 + vec2<f32>(-0.0011627553f, 0.0023255106f));
scGap = 0f;
scFar = 0f;
let _e437 = given.uOwn[7i];
let _e438 = (_e437 != 0f);
phi_5433_ = _e434;
phi_5431_ = _e432;
if _e438 {
param_290 = _e434;
let _e439 = scPlace_f((&param_290));
param_291 = _e432;
let _e440 = scPlace_f((&param_291));
if (_e437 > 0f) {
let _e444 = (*p_10)[1u];
param_292 = 0.42f;
param_293 = 0.06f;
param_294 = (1f - ((1.28f * _e437) * (_e444 + 0.5f)));
let _e448 = scS_f((&param_292), (&param_293), (&param_294));
scFar = (_e437 * _e448);
} else {
let _e450 = scTab;
b_3 = ((abs(_e450.xy) - vec2<f32>(0.5f, 0.5f)) + (vec2<f32>(0.055f, 0.05f) * -(_e437)));
let _e458 = b_3[0u];
let _e460 = b_3[1u];
param_295 = -0.006f;
param_296 = 0.006f;
param_297 = max(_e458, _e460);
let _e462 = scS_f((&param_295), (&param_296), (&param_297));
scGap = _e462;
}
let _e463 = (_e437 < 0f);
phi_2300_ = _e463;
if _e463 {
let _e464 = (_e439 - _e440);
phi_2300_ = (dot(_e464, _e464) > 0.001f);
}
let _e468 = phi_2300_;
phi_5434_ = _e439;
if _e468 {
phi_5434_ = _e440;
}
let _e470 = phi_5434_;
phi_5433_ = _e470;
phi_5431_ = _e440;
}
let _e472 = phi_5433_;
let _e474 = phi_5431_;
param_298 = _e474;
param_299 = _e431;
param_300 = true;
let _e475 = scPanel_f((&param_298), (&param_299), (&param_300), (&param_301));
let _e476 = param_301;
a_2 = _e475;
param_302 = _e472;
param_303 = _e431;
param_304 = false;
let _e477 = scPanel_f((&param_302), (&param_303), (&param_304), (&param_305));
let _e478 = param_305;
let _e480 = (_e476 > 0f);
phi_5436_ = _e477.w;
if (_e480 != (_e478 > 0f)) {
let _e484 = a_2[3u];
phi_5436_ = _e484;
}
let _e486 = phi_5436_;
let _e488 = a_2[3u];
let _e491 = given.uTone;
let _e495 = given.uLow;
let _e498 = (((_e486 - _e488) * mix(0.75f, 1.3f, _e491)) * (1f + (0.4f * _e495)));
let _e501 = given.uOwn[1i];
phi_5437_ = _e498;
if (_e501 > 0f) {
phi_5437_ = (_e498 * exp2((-0.9f * _e501)));
}
let _e507 = phi_5437_;
let _e510 = given.uOwn[3i];
phi_5438_ = _e507;
if (_e510 < 0f) {
phi_5438_ = (_e507 * (1f - (2.4f * _e510)));
}
let _e516 = phi_5438_;
let _e519 = given.uOwn[5i];
phi_5439_ = _e516;
if (_e519 < 0f) {
phi_5439_ = (_e516 * (1f + (0.55f * _e519)));
}
let _e525 = phi_5439_;
phi_5440_ = _e525;
if (_e437 > 0f) {
let _e528 = (*p_10)[1u];
phi_5440_ = (_e525 * mix(1f, clamp((1.4f - (1.28f * (_e528 + 0.5f))), 0f, 1f), _e437));
}
let _e536 = phi_5440_;
let _e537 = _e475.xyz;
let _e538 = (*p_10);
let _e539 = scHw;
let _e541 = given.uTime;
n_2 = (_e538 - vec2<f32>((_e539 * ((0.36f * sin((_e541 * 0.13f))) - 0.25f)), (0.16f * sin(((_e541 * 0.19f) + 1f)))));
let _e554 = (*p_10)[0u];
let _e557 = n_2[1u];
n_2[1u] = (_e557 + (0.03f * _e554));
let _e560 = n_2[0u];
let _e561 = (_e560 + 0.2f);
let _e562 = (_e561 * 2.3809524f);
let _e563 = n_2[0u];
let _e565 = n_2[1u];
param_306 = vec2<f32>((_e563 * 24f), (_e565 * 260f));
let _e568 = noise_f((&param_306));
let _e580 = (((0.019f * sqrt(max(((_e562 * (1f - _e562)) * 4f), 0f))) * (1.15f - (_e561 * 1.9047619f))) * (0.5f + (0.9f * _e568)));
let _e582 = given.uHits;
phi_5442_ = _e537;
phi_5441_ = _e536;
if ((_e582 > 0.003f) && (_e580 > 0f)) {
let _e586 = scPx;
let _e588 = n_2[1u];
let _e591 = scPx;
param_307 = _e591;
param_308 = -(_e586);
param_309 = (abs(_e588) - _e580);
let _e592 = scS_f((&param_307), (&param_308), (&param_309));
param_310 = 0f;
param_311 = 0.4f;
param_312 = _e582;
let _e593 = scS_f((&param_310), (&param_311), (&param_312));
let _e594 = (_e592 * _e593);
let _e595 = n_2[1u];
let _e597 = clamp((_e595 / _e580), -1f, 1f);
let _e600 = given.uKind[4i];
let _e606 = (_e568 - 0.5f);
phi_5442_ = mix(_e537, mix(mix(_e600, (_e600 * _e600), vec3<f32>(0.5f, 0.5f, 0.5f)), vec3<f32>(1f, 0.93f, 0.82f), vec3(clamp(((0.75f - ((0.8f * _e597) * _e597)) + (0.5f * _e606)), 0f, 1f))), vec3((_e594 * (0.6f + (0.4f * _e582)))));
phi_5441_ = mix(_e536, ((-1f * _e597) + (1.2f * _e606)), _e594);
}
let _e622 = phi_5442_;
let _e624 = phi_5441_;
let _e625 = clamp(_e624, -2.2f, 2.2f);
let _e626 = n_2;
let _e627 = (_e626 * vec2<f32>(5f, 13f));
let _e634 = given.uKind[4i];
let _e636 = (*p_10);
let _e637 = scHw;
let _e642 = ((_e636 - vec2<f32>((_e637 * -0.505618f), 0.32f)) * vec2<f32>(0.62f, 0.9f));
let _e646 = given.uSpace;
let _e649 = exp((-(dot(_e642, _e642)) * mix(1.7f, 0.9f, _e646)));
let _e651 = exp((-0.75f * _e625));
param_313 = ((_e625 + 0.8f) * 2.2f);
let _e663 = scSq_f((&param_313));
let _e667 = (*p_10)[1u];
let _e670 = given.uCue;
let _e673 = ((_e667 - 0.46f) + (1.1f * (1f - _e670)));
param_314 = (_e476 * select(9f, 22f, _e480));
let _e676 = scSq_f((&param_314));
let _e687 = ((exp(-(_e676)) * sqrt(_e670)) * (0.25f + (1.5f * exp(((-(_e673) * _e673) * 40f)))));
let _e691 = given.uKeys;
let _e699 = ((_e622 * (mix(vec3<f32>(0.46f, 0.37f, 0.36f), vec3<f32>(1f, 1f, 1f), vec3(clamp(_e651, 0f, 1f))) * (1f + (0.1f * clamp((_e651 - 1f), 0f, 1f))))) + ((vec3<f32>(1f, 0.95f, 0.86f) * exp(-(_e663))) * ((select(0.04f, 0.17f, _e480) + ((0.24f + (0.2f * _e691)) * _e649)) + (0.45f * _e687))));
let _e710 = given.uLevel;
let _e716 = given.uMic;
let _e725 = ((_e699 + ((vec3<f32>(0.85f, 0.93f, 1f) * ((0.05f * _e649) + (0.16f * _e687))) + (((_e634 * (_e582 * exp(-(dot(_e627, _e627))))) * 0.22f) * (vec3<f32>(0.3f, 0.3f, 0.3f) + _e699)))) * (vec3((0.64f + ((0.4f + (0.06f * _e710)) * _e649))) + ((vec3<f32>(0.22f, 0.12f, 0.03f) * _e716) * exp(((-(_e476) * _e476) * 7f)))));
if _e438 {
param_315 = _e725;
let _e726 = (*p_10);
param_316 = _e726;
let _e727 = scAway_f((&param_315), (&param_316));
phi_5443_ = _e727;
} else {
phi_5443_ = _e725;
}
let _e729 = phi_5443_;
return _e729;
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_327_: bool;
var phi_334_: bool;
var phi_341_: bool;
let _e397 = (*uv)[0u];
let _e398 = (_e397 < 0f);
phi_327_ = _e398;
if !(_e398) {
let _e400 = (*uv)[0u];
phi_327_ = (_e400 > 1f);
}
let _e403 = phi_327_;
phi_334_ = _e403;
if !(_e403) {
let _e406 = (*uv)[1u];
phi_334_ = (_e406 < 0f);
}
let _e409 = phi_334_;
phi_341_ = _e409;
if !(_e409) {
let _e412 = (*uv)[1u];
phi_341_ = (_e412 > 1f);
}
let _e415 = phi_341_;
if _e415 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e416 = (*uv);
let _e417 = textureSample(uMapT, uMapS, _e416);
return _e417;
}
fn render_f(p_11: ptr<function, vec2<f32>>) -> vec3<f32> {
var lv: array<f32, 5>;
var pig: array<vec3<f32>, 5>;
var param_317: vec2<f32>;
var param_318: vec2<f32>;
var pc: vec4<f32>;
var param_319: vec2<f32>;
var param_320: vec2<f32>;
var param_321: vec2<f32>;
var phi_5485_: i32;
var phi_5486_: i32;
var phi_5487_: vec3<f32>;
let _e406 = given.uRes[1u];
scPx = (1f / _e406);
let _e410 = given.uRes[0u];
scHw = min(((0.5f * _e410) / _e406), 1f);
let _e415 = given.uDrone;
let _e417 = given.uPad;
let _e419 = given.uTexture;
let _e421 = given.uPhrase;
lv = array<f32, 5>(_e415, _e417, _e419, _e421, 0f);
pig = array<vec3<f32>, 5>(vec3<f32>(0.05f, 0.22f, 0.27f), vec3<f32>(0.55f, 0.36f, 0.42f), vec3<f32>(0.9f, 0.58f, 0.2f), vec3<f32>(0.42f, 0.55f, 0.44f), vec3<f32>(0.72f, 0.2f, 0.13f));
phi_5485_ = 0i;
loop {
let _e424 = phi_5485_;
if (_e424 < 5i) {
let _e427 = lv[_e424];
let _e429 = given.uEnergy;
scAmt[_e424] = (_e427 * (0.6f + (0.6f * _e429)));
let _e435 = pig[_e424];
let _e438 = given.uKind[_e424];
let _e440 = given.uVar;
scWax[_e424] = mix(_e435, _e438, vec3((0.28f - (0.14f * _e440))));
continue;
} else {
break;
}
continuing {
phi_5485_ = (_e424 + 1i);
}
}
let _e448 = (*p_11)[0u];
let _e451 = (*p_11)[1u];
let _e453 = (*p_11)[0u];
param_317 = vec2<f32>((_e448 * 1.5f), ((_e451 * 40f) + (1.2f * _e453)));
let _e457 = noise_f((&param_317));
let _e459 = (*p_11)[0u];
let _e461 = (*p_11)[1u];
let _e463 = (*p_11)[0u];
param_318 = vec2<f32>((_e459 * 3f), ((_e461 * 150f) + (4.5f * _e463)));
let _e467 = noise_f((&param_318));
let _e469 = ((0.12f * _e457) + (0.06f * _e467));
let _e470 = (*p_11)[0u];
let _e471 = scHw;
let _e477 = (*p_11)[1u];
param_319 = vec2<f32>(((((_e470 / (2f * _e471)) + 0.5f) + _e469) - 0.09f), ((0.5f - _e477) + (0.1f * (_e469 - 0.09f))));
let _e483 = piece_f((&param_319));
pc = _e483;
let _e486 = pc[3u];
let _e489 = (_e483.xyz / vec3(max(_e486, 0.02f)));
let _e490 = pc[3u];
scStain = vec4<f32>(_e489.x, _e489.y, _e489.z, clamp((_e490 * 1.2f), 0f, 1f));
let _e499 = given.uOwn[3i];
if (_e499 > 0f) {
phi_5486_ = 0i;
loop {
let _e502 = phi_5486_;
if (_e502 < 5i) {
let _e505 = scWax[_e502];
let _e508 = given.uKind[_e502];
scWax[_e502] = mix(_e505, _e508, vec3(_e499));
continue;
} else {
break;
}
continuing {
phi_5486_ = (_e502 + 1i);
}
}
}
let _e513 = given.uVar;
if (_e513 < 0.5f) {
let _e515 = (*p_11);
param_320 = _e515;
let _e516 = scA_f((&param_320));
phi_5487_ = _e516;
} else {
let _e517 = (*p_11);
param_321 = _e517;
let _e518 = scB_f((&param_321));
phi_5487_ = _e518;
}
let _e520 = phi_5487_;
return _e520;
}
fn worldStand_f(p_12: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_322: f32;
var phi_5488_: f32;
let _e399 = given.uStand[0u];
param_322 = _e399;
let _e400 = rot_f((&param_322));
let _e401 = (*p_12);
(*p_12) = (_e400 * _e401);
let _e405 = given.uBend[0u];
if (_e405 > 1.5f) {
let _e407 = (6.2831855f / _e405);
let _e408 = (*p_12);
let _e409 = length(_e408);
if (_e409 > 0.00001f) {
let _e412 = (*p_12)[1u];
let _e414 = (*p_12)[0u];
phi_5488_ = atan2(_e412, _e414);
} else {
phi_5488_ = 0f;
}
let _e417 = phi_5488_;
let _e424 = abs(((_e417 - (floor((_e417 / _e407)) * _e407)) - (3.1415927f / _e405)));
(*p_12) = (vec2<f32>(cos(_e424), sin(_e424)) * _e409);
}
let _e431 = given.uBend[1u];
let _e433 = (*p_12);
let _e434 = (*p_12);
let _e439 = (*p_12);
(*p_12) = (_e439 * max(0.2f, (1f + ((0.55f * _e431) * dot(_e433, _e434)))));
let _e443 = given.uBend[2u];
let _e446 = (*p_12)[1u];
let _e449 = given.uTime;
let _e453 = (*p_12)[1u];
let _e461 = (*p_12)[0u];
let _e466 = (*p_12)[0u];
let _e475 = (*p_12);
(*p_12) = (_e475 + (vec2<f32>((sin(((_e446 * 9f) + (_e449 * 0.53f))) + (0.6f * sin(((_e453 * 21f) - (_e449 * 0.71f))))), (sin(((_e461 * 8f) - (_e449 * 0.47f))) + (0.6f * sin(((_e466 * 19f) + (_e449 * 0.67f)))))) * (0.02f * _e443)));
let _e477 = (*p_12);
let _e480 = given.uStand[3u];
let _e484 = given.uStand;
return ((_e477 / vec2(_e480)) + _e484.yz);
}
fn main_1() {
var param_323: vec2<f32>;
var param_324: vec2<f32>;
var param_325: vec3<f32>;
var param_326: vec2<f32>;
var param_327: vec3<f32>;
var param_328: f32;
var param_329: vec3<f32>;
var param_330: vec2<f32>;
var phi_5317_: vec2<f32>;
var phi_5318_: vec3<f32>;
let _e404 = gl_FragCoord_1[0u];
let _e407 = given.uRes[1u];
let _e409 = gl_FragCoord_1[1u];
let _e411 = gl_FragCoord_1;
let _e416 = vec4<f32>(_e404, (_e407 - _e409), _e411.z, _e411.w).xy;
let _e418 = given.uRes;
let _e422 = ((_e416 - (_e418 * 0.5f)) / vec2(_e407));
let _e424 = given.uSize;
let _e427 = (_e422 / vec2((0.5f + _e424)));
let _e429 = given.uWorld;
let _e430 = (_e429 > 0.5f);
phi_5317_ = _e427;
if _e430 {
param_323 = _e427;
let _e431 = worldStand_f((&param_323));
phi_5317_ = _e431;
}
let _e433 = phi_5317_;
param_324 = _e433;
let _e434 = render_f((&param_324));
let _e435 = max(_e434, vec3<f32>(0f, 0f, 0f));
phi_5318_ = _e435;
if _e430 {
param_325 = _e435;
param_326 = _e422;
let _e436 = worldColour_f((&param_325), (&param_326));
phi_5318_ = _e436;
}
let _e438 = phi_5318_;
param_327 = _e438;
let _e440 = given.uHue;
param_328 = _e440;
let _e441 = hueShift_f((&param_327), (&param_328));
param_329 = _e441;
let _e442 = grade_f((&param_329));
let _e444 = given.uTime;
param_330 = (_e416 + vec2((fract(_e444) * 91.7f)));
let _e449 = hash21_f((&param_330));
let _e454 = clamp((_e442 + vec3(((_e449 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e454.x, _e454.y, _e454.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
