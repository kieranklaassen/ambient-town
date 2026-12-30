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
var<private> cePx: f32;
@group(0) @binding(0)
var<storage> given: U;
@group(0) @binding(1)
var uMapT: texture_2d<f32>;
@group(0) @binding(2)
var uMapS: sampler;
var<private> ceAll: f32;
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
var phi_5212_: bool;
let _e400 = given.uCalm;
let _e401 = (_e400 <= 0f);
phi_5212_ = _e401;
if _e401 {
let _e403 = given.uPull;
phi_5212_ = (_e403 <= 0f);
}
let _e406 = phi_5212_;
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
var phi_5562_: f32;
var phi_5563_: vec3<f32>;
var phi_5564_: f32;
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
phi_5562_ = _e420;
if (_e423 > 0f) {
let _e425 = (*c_5);
(*c_5) = max((_e425 + vec3((_e423 * (1f - (2f * min(_e420, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e433 = (*c_5);
param_3 = _e433;
let _e434 = worldLight_f((&param_3));
phi_5562_ = _e434;
}
let _e436 = phi_5562_;
let _e438 = given.uToned;
if (_e438 > 0f) {
let _e440 = clamp(_e436, 0f, 1f);
if (_e440 < 0.5f) {
let _e444 = given.uTones[0i];
let _e447 = given.uTones[1i];
phi_5563_ = mix(_e444, _e447, vec3(smoothstep(0f, 0.5f, _e440)));
} else {
let _e453 = given.uTones[1i];
let _e456 = given.uTones[2i];
phi_5563_ = mix(_e453, _e456, vec3(smoothstep(0.5f, 1f, _e440)));
}
let _e461 = phi_5563_;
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
phi_5564_ = mix(1f, (1f - _e486), -(_e488));
} else {
phi_5564_ = mix(1f, _e486, _e488);
}
let _e495 = phi_5564_;
let _e496 = (*c_5);
let _e498 = given.uMist;
(*c_5) = mix(_e496, _e498.xyz, vec3(clamp((_e481 * mix(1f, (1.4f * _e495), abs(_e488))), 0f, 1f)));
}
let _e507 = (*c_5);
let _e509 = given.uEdge;
let _e510 = (*p_1);
return (_e507 * (1f - (_e509 * smoothstep(0.3f, 1.05f, length((_e510 * vec2<f32>(0.8f, 1.1f)))))));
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
fn screenOf_f(light: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e396 = (*light);
(*light) = max(_e396, vec3<f32>(0f, 0f, 0f));
let _e398 = (*light);
let _e399 = (*light);
let _e403 = (*light);
(*light) = ((_e398 * (vec3<f32>(1f, 1f, 1f) + (_e399 * 0.18f))) / (vec3<f32>(1f, 1f, 1f) + _e403));
let _e406 = (*light);
return pow(_e406, vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn hash22_f(p_3: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_9: vec2<f32>;
var param_10: vec2<f32>;
let _e398 = (*p_3);
param_9 = _e398;
let _e399 = hash21_f((&param_9));
let _e400 = (*p_3);
param_10 = ((_e400 + vec2(_e399)) + vec2<f32>(17.3f, 17.3f));
let _e404 = hash21_f((&param_10));
return vec2<f32>(_e399, _e404);
}
fn ceSparks_f(p_4: ptr<function, vec2<f32>>, size: ptr<function, f32>) -> f32 {
var h_1: vec2<f32>;
var param_11: vec2<f32>;
var param_12: vec2<f32>;
let _e400 = (*p_4);
let _e401 = (*size);
let _e402 = (_e400 * _e401);
let _e403 = floor(_e402);
param_11 = _e403;
let _e404 = hash22_f((&param_11));
h_1 = _e404;
let _e406 = given.uTime;
let _e409 = h_1[0u];
let _e411 = ((_e406 * 0.45f) + (_e409 * 7f));
let _e412 = fract(_e411);
param_12 = (_e403 + vec2((floor((_e411 - (floor((_e411 / 50f)) * 50f))) * 3.1f)));
let _e421 = hash21_f((&param_12));
let _e424 = ((_e421 * 6.2831855f) + (2.2f * _e412));
let _e433 = (*size);
let _e436 = given.uRes[1u];
let _e445 = h_1[1u];
return (((1f - smoothstep(0f, (0.075f + (_e433 / _e436)), length(((_e402 - _e403) - (vec2<f32>(0.5f, 0.5f) + (vec2<f32>(cos(_e424), sin(_e424)) * 0.28f)))))) * sin((3.1415927f * _e412))) * step(0.45f, _e445));
}
fn rot_f(a: ptr<function, f32>) -> mat2x2<f32> {
let _e396 = (*a);
let _e397 = cos(_e396);
let _e398 = (*a);
let _e399 = sin(_e398);
return mat2x2<f32>(vec2<f32>(_e397, -(_e399)), vec2<f32>(_e399, _e397));
}
fn ceSeethe_f(p_5: ptr<function, vec2<f32>>, size_1: ptr<function, f32>) -> f32 {
var param_13: f32;
var param_14: vec2<f32>;
var param_15: f32;
var param_16: vec2<f32>;
param_13 = 0.6f;
let _e401 = rot_f((&param_13));
let _e402 = (*p_5);
let _e404 = (*size_1);
let _e405 = ((_e401 * _e402) * _e404);
let _e407 = given.uTime;
let _e408 = (_e407 * 0.31f);
let _e409 = fract(_e408);
let _e417 = (_e408 + 0.5f);
param_14 = (_e405 + vec2((floor((_e408 - (floor((_e408 / 16f)) * 16f))) * 17.3f)));
let _e426 = noise_f((&param_14));
param_15 = 1.3f;
let _e431 = rot_f((&param_15));
param_16 = ((((_e431 * _e405) * 1.4f) + vec2((floor((_e417 - (floor((_e417 / 16f)) * 16f))) * 23.7f))) + vec2<f32>(5f, 5f));
let _e438 = noise_f((&param_16));
return ((((_e426 - 0.5f) * sin((3.1415927f * _e409))) + ((_e438 - 0.5f) * sin((3.1415927f * fract((_e409 + 0.5f)))))) * 2f);
}
fn ceSlit_f(p_6: ptr<function, vec2<f32>>) -> f32 {
var param_17: vec2<f32>;
let _e398 = (*p_6)[0u];
let _e399 = (_e398 - 0.02f);
let _e401 = given.uTime;
let _e413 = (*p_6)[1u];
let _e420 = ((_e413 + ((0.1f * _e399) * _e399)) - (0.03f * sin((_e399 * 2f))));
param_17 = vec2<f32>((_e399 * 46f), (1f + step(0f, _e420)));
let _e425 = noise_f((&param_17));
return smoothstep(-0.035f, 0.05f, ((((0.17f * (1f + (0.04f * sin((_e401 * 0.13f))))) * max((1f - ((_e399 * _e399) * 1.6129032f)), 0f)) - abs(_e420)) - (0.03f * _e425)));
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_351_: bool;
var phi_358_: bool;
var phi_365_: bool;
let _e397 = (*uv)[0u];
let _e398 = (_e397 < 0f);
phi_351_ = _e398;
if !(_e398) {
let _e400 = (*uv)[0u];
phi_351_ = (_e400 > 1f);
}
let _e403 = phi_351_;
phi_358_ = _e403;
if !(_e403) {
let _e406 = (*uv)[1u];
phi_358_ = (_e406 < 0f);
}
let _e409 = phi_358_;
phi_365_ = _e409;
if !(_e409) {
let _e412 = (*uv)[1u];
phi_365_ = (_e412 > 1f);
}
let _e415 = phi_365_;
if _e415 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e416 = (*uv);
let _e417 = textureSample(uMapT, uMapS, _e416);
return _e417;
}
fn cePiece_f(p_7: ptr<function, vec2<f32>>) -> vec4<f32> {
var uv_1: vec2<f32>;
var param_18: vec2<f32>;
var param_19: vec2<f32>;
var param_20: vec2<f32>;
let _e401 = (*p_7)[0u];
let _e405 = (*p_7)[1u];
let _e408 = vec2<f32>((0.5f + (_e401 * 0.5555556f)), (0.5f - (_e405 * 0.92f)));
uv_1 = _e408;
param_18 = _e408;
let _e409 = piece_f((&param_18));
param_19 = (_e408 + vec2<f32>(0.035f, 0f));
let _e411 = piece_f((&param_19));
param_20 = (_e408 - vec2<f32>(0.035f, 0f));
let _e414 = piece_f((&param_20));
let _e418 = uv_1[0u];
return ((((_e409 + _e411) + _e414) * 0.333f) * (1f - smoothstep(0.36f, 0.5f, abs((_e418 - 0.5f)))));
}
fn band_f(x: ptr<function, f32>) -> f32 {
let _e396 = (*x);
let _e398 = (clamp(_e396, 0f, 1f) * 15f);
let _e400 = i32(floor(_e398));
let _e403 = given.uBands[_e400];
let _e408 = given.uBands[min((_e400 + 1i), 15i)];
return mix(_e403, _e408, fract(_e398));
}
fn ceKeep_f(k: ptr<function, f32>) -> f32 {
let _e396 = (*k);
return (1f - smoothstep(0.5f, 1.6f, _e396));
}
fn ceCloth_f(z: ptr<function, vec2<f32>>, m: ptr<function, f32>, inv: ptr<function, f32>) -> vec4<f32> {
var f_1: vec2<f32>;
var param_21: f32;
var param_22: f32;
param_21 = 0.35f;
let _e401 = rot_f((&param_21));
let _e402 = (*z);
let _e404 = (*z)[1u];
let _e407 = given.uTime;
let _e412 = (*z)[0u];
let _e422 = (*m);
f_1 = (((_e401 * (_e402 + (vec2<f32>(sin(((_e404 * 4f) + (0.11f * _e407))), sin(((_e412 * 3f) - (0.13f * _e407)))) * 0.04f))) * 4.2f) * _e422);
let _e424 = (*m);
let _e426 = cePx;
let _e430 = given.uRes[1u];
param_22 = (((84f * _e424) * _e426) / _e430);
let _e432 = ceKeep_f((&param_22));
let _e433 = (*inv);
let _e436 = given.uTravel;
let _e441 = f_1[1u];
f_1[1u] = (_e441 + ((0.045f * _e436) + (0.006f * _e407)));
let _e443 = f_1[1u];
let _e447 = f_1[0u];
let _e453 = f_1[0u];
let _e455 = f_1[1u];
let _e460 = f_1[0u];
let _e462 = f_1[1u];
let _e469 = f_1[0u];
let _e472 = f_1[1u];
let _e476 = f_1[0u];
let _e479 = f_1[1u];
return (vec4<f32>((cos((9f * _e443)) * (0.75f + (0.25f * cos((9f * _e447))))), (cos((7f * (_e453 + _e455))) * (0.72f + (0.28f * cos(((7f * _e460) - (7f * _e462)))))), (cos((8f * _e469)) * cos((8f * _e472))), (cos((13f * _e476)) * (0.7f + (0.3f * cos((6f * _e479)))))) * (_e432 * _e433));
}
fn ceRound_f(n: ptr<function, f32>, th: ptr<function, f32>, rest: ptr<function, f32>) -> f32 {
let _e398 = (*n);
let _e399 = floor(_e398);
let _e400 = (*th);
let _e402 = (*rest);
let _e406 = (*th);
let _e408 = (*rest);
let _e411 = (*n);
return mix(cos(((_e399 * _e400) + _e402)), cos((((_e399 + 1f) * _e406) + _e408)), smoothstep(0.3f, 0.7f, (_e411 - _e399)));
}
fn ceForms_f(th_1: ptr<function, f32>, go: ptr<function, f32>, turn_1: ptr<function, f32>, px: ptr<function, f32>, inv_1: ptr<function, f32>, m_1: ptr<function, f32>) -> vec4<f32> {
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
let _e422 = (*m_1);
let _e424 = (*px);
param_23 = ((15f * _e422) * _e424);
let _e426 = ceKeep_f((&param_23));
let _e427 = (*inv_1);
let _e428 = (_e426 * _e427);
let _e429 = (*m_1);
let _e431 = (*px);
param_24 = ((26f * _e429) * _e431);
let _e433 = ceKeep_f((&param_24));
let _e434 = (*inv_1);
let _e436 = (*m_1);
let _e438 = (*px);
param_25 = ((28f * _e436) * _e438);
let _e440 = ceKeep_f((&param_25));
let _e441 = (*inv_1);
let _e442 = (_e440 * _e441);
let _e443 = (*m_1);
let _e445 = (*go);
let _e449 = (*m_1);
let _e451 = (*m_1);
let _e453 = (*go);
let _e455 = (*turn_1);
param_26 = (12f * _e449);
let _e457 = (*th_1);
param_27 = _e457;
param_28 = (((9f * _e451) * _e453) + _e455);
let _e458 = ceRound_f((&param_26), (&param_27), (&param_28));
let _e460 = (*m_1);
let _e462 = (*m_1);
let _e464 = (*go);
param_29 = (24f * _e460);
let _e466 = (*th_1);
param_30 = _e466;
param_31 = ((-4f * _e462) * _e464);
let _e467 = ceRound_f((&param_29), (&param_30), (&param_31));
let _e469 = (*m_1);
let _e471 = (*m_1);
let _e473 = (*go);
param_32 = (20f * _e469);
let _e475 = (*th_1);
param_33 = _e475;
param_34 = ((20f * _e471) * _e473);
let _e476 = ceRound_f((&param_32), (&param_33), (&param_34));
let _e477 = (*m_1);
let _e479 = (*m_1);
let _e481 = (*go);
param_35 = (20f * _e477);
let _e483 = (*th_1);
param_36 = _e483;
param_37 = ((-20f * _e479) * _e481);
let _e484 = ceRound_f((&param_35), (&param_36), (&param_37));
let _e487 = (*m_1);
param_38 = (30f * _e487);
let _e489 = (*th_1);
param_39 = _e489;
param_40 = 0f;
let _e490 = ceRound_f((&param_38), (&param_39), (&param_40));
let _e495 = (*m_1);
let _e497 = (*m_1);
let _e499 = (*go);
let _e501 = (*turn_1);
param_41 = (12f * _e495);
let _e503 = (*th_1);
param_42 = _e503;
param_43 = (((-18f * _e497) * _e499) - _e501);
let _e504 = ceRound_f((&param_41), (&param_42), (&param_43));
let _e509 = (*m_1);
let _e511 = (*go);
return vec4<f32>(((cos(((15f * _e443) * _e445)) * _e428) * (0.75f + ((0.25f * _e490) * _e442))), ((_e458 * _e428) * (0.72f + ((0.28f * _e504) * _e428))), ((_e476 * _e484) * _e442), ((_e467 * (_e433 * _e434)) * (0.7f + ((0.3f * cos(((13f * _e509) * _e511))) * _e428))));
}
fn ceSecond_f(z_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var b: vec2<f32>;
let _e397 = (*z_1);
let _e400 = given.uOwn[1i];
b = (_e397 + (vec2<f32>(0.75f, -0.1f) / vec2(min(_e400, -0.001f))));
let _e406 = b[0u];
let _e409 = b[0u];
b[0u] = (_e409 + select(0f, 0.00001f, (_e406 == 0f)));
let _e411 = b;
let _e413 = max(length(_e411), 0.001f);
let _e415 = b[1u];
let _e416 = b[0u];
let _e422 = cePx;
let _e425 = given.uRes[1u];
return vec3<f32>(atan2(_e415, _e416), log(((_e413 * -(_e400)) * 1.3333334f)), (_e422 / (_e425 * _e413)));
}
fn hash11_f(n_1: ptr<function, f32>) -> f32 {
let _e396 = (*n_1);
return fract((sin((_e396 * 127.1f)) * 43758.547f));
}
fn ceGaze_f(t: ptr<function, f32>, soft: ptr<function, f32>) -> vec2<f32> {
var param_44: f32;
var param_45: f32;
var param_46: f32;
var param_47: f32;
let _e401 = (*t);
let _e402 = floor(_e401);
let _e406 = (_e402 - (floor((_e402 / 97f)) * 97f));
let _e407 = (*soft);
let _e408 = (*t);
param_44 = (_e406 + 3f);
let _e412 = hash11_f((&param_44));
param_45 = (_e406 + 41f);
let _e414 = hash11_f((&param_45));
let _e416 = (_e406 + 1f);
let _e420 = (_e416 - (floor((_e416 / 97f)) * 97f));
param_46 = (_e420 + 3f);
let _e422 = hash11_f((&param_46));
param_47 = (_e420 + 41f);
let _e424 = hash11_f((&param_47));
return (mix(vec2<f32>(_e412, _e414), vec2<f32>(_e422, _e424), vec2(smoothstep(0f, _e407, fract(_e408)))) - vec2<f32>(0.5f, 0.5f));
}
fn cePressed_f(p_8: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_48: f32;
var param_49: f32;
var fp: vec2<f32>;
var z_2: vec2<f32>;
var param_50: vec2<f32>;
var param_51: vec2<f32>;
var param_52: f32;
var param_53: vec2<f32>;
var far: vec3<f32>;
var param_54: vec2<f32>;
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
var param_65: vec2<f32>;
var param_66: f32;
var param_67: f32;
var form: vec4<f32>;
var param_68: f32;
var z2_: vec2<f32>;
var far_1: vec3<f32>;
var param_69: vec2<f32>;
var param_70: f32;
var param_71: f32;
var param_72: f32;
var param_73: f32;
var param_74: f32;
var param_75: f32;
var param_76: vec2<f32>;
var param_77: f32;
var param_78: f32;
var param_79: vec2<f32>;
var pc: vec4<f32>;
var param_80: vec2<f32>;
var param_81: vec2<f32>;
var param_82: vec2<f32>;
var param_83: f32;
var param_84: vec2<f32>;
var param_85: f32;
var param_86: vec3<f32>;
var phi_5501_: f32;
var phi_5500_: f32;
var phi_5499_: f32;
var phi_3517_: bool;
var phi_5506_: vec4<f32>;
var phi_5504_: vec4<f32>;
var phi_5510_: vec4<f32>;
var phi_5511_: vec4<f32>;
var phi_5532_: vec3<f32>;
var phi_5520_: f32;
var phi_5519_: f32;
var phi_5529_: vec4<f32>;
var phi_5534_: vec3<f32>;
var phi_5533_: vec3<f32>;
var phi_5537_: vec3<f32>;
let _e443 = given.uTime;
let _e445 = given.uEnergy;
param_48 = (_e443 * 0.11111111f);
param_49 = 0.8f;
let _e449 = ceGaze_f((&param_48), (&param_49));
let _e452 = given.uOwn[3i];
let _e453 = max(_e452, 0f);
let _e454 = (*p_8);
let _e464 = ((_e454 - mix(vec2<f32>(0.55f, -0.2f), vec2<f32>(0f, 0f), vec2(_e453))) - (vec2<f32>(sin((_e443 * 0.07f)), cos((_e443 * 0.05f))) * 0.02f));
fp = _e464;
let _e472 = (length((_e464 * vec2<f32>((0.85f + (0.15f * _e453)), 1f))) * (1f - (0.12f * _e453)));
let _e473 = (*p_8);
let _e474 = (1f - _e453);
z_2 = (((_e473 - (vec2<f32>(-0.14f, 0.05f) * _e474)) - (_e449 * 0.03f)) - (((_e464 * 0.22f) * exp(((-(_e472) * _e472) * 6f))) * _e474));
let _e487 = (*p_8);
param_50 = ((_e487 * 2.1f) + vec2<f32>((0.03f * _e443), 3f));
let _e492 = noise_f((&param_50));
let _e493 = (*p_8);
param_51 = ((_e493 * 1.3f) + vec2<f32>(7f, (-0.021f * _e443)));
let _e498 = noise_f((&param_51));
param_52 = 0.7f;
let _e499 = rot_f((&param_52));
let _e500 = (*p_8);
param_53 = (((_e499 * _e500) * 4.6f) - vec2((0.04f * _e443)));
let _e506 = noise_f((&param_53));
let _e510 = z_2;
z_2 = (_e510 + (((vec2<f32>(_e492, _e498) - vec2<f32>(0.5f, 0.5f)) * 0.05f) * smoothstep(0.02f, 0.3f, length(_e510))));
let _e516 = z_2[0u];
let _e519 = z_2[0u];
z_2[0u] = (_e519 + select(0f, 0.00001f, (_e516 == 0f)));
let _e521 = z_2;
let _e523 = max(length(_e521), 0.001f);
let _e525 = z_2[1u];
let _e526 = z_2[0u];
let _e527 = atan2(_e525, _e526);
let _e528 = log(_e523);
let _e529 = cePx;
let _e532 = given.uRes[1u];
let _e534 = (_e529 / (_e532 * _e523));
let _e537 = given.uOwn[1i];
let _e538 = (_e537 < 0f);
phi_5501_ = _e527;
phi_5500_ = _e534;
phi_5499_ = _e528;
if _e538 {
let _e539 = z_2;
param_54 = _e539;
let _e540 = ceSecond_f((&param_54));
far = _e540;
let _e542 = far[0u];
let _e545 = far[1u];
let _e548 = far[2u];
phi_5501_ = (_e527 - _e542);
phi_5500_ = (_e534 + _e548);
phi_5499_ = (_e528 - _e545);
}
let _e551 = phi_5501_;
let _e553 = phi_5500_;
let _e555 = phi_5499_;
let _e557 = given.uTravel;
let _e558 = (0.045f * _e557);
let _e560 = (0.006f * _e443);
let _e561 = ((_e555 + _e558) + _e560);
let _e563 = given.uLoop;
let _e564 = (6.2831855f * _e563);
let _e570 = sin((((1.5f * _e555) + (0.13f * _e443)) + (2.5f * _e498)));
let _e574 = (_e570 / sqrt(((_e570 * _e570) + 0.12f)));
let _e575 = (15f * _e553);
param_55 = _e575;
let _e576 = ceKeep_f((&param_55));
let _e577 = (_e576 * _e574);
param_56 = _e575;
let _e578 = ceKeep_f((&param_56));
let _e579 = (_e578 * _e574);
param_57 = (26f * _e553);
let _e581 = ceKeep_f((&param_57));
param_58 = (28f * _e553);
let _e584 = ceKeep_f((&param_58));
let _e585 = (_e584 * _e574);
let _e589 = (12f * _e551);
let _e632 = given.uOwn[0i];
let _e633 = (_e632 != 0f);
phi_3517_ = _e633;
if !(_e633) {
phi_3517_ = (_e537 > 0f);
}
let _e637 = phi_3517_;
phi_5504_ = vec4<f32>(((cos((15f * _e561)) * _e577) * (0.75f + ((0.25f * cos((30f * _e551))) * _e585))), ((cos(((_e589 + (9f * _e561)) + _e564)) * _e579) * (0.72f + ((0.28f * cos(((_e589 - (18f * _e561)) - _e564))) * _e579))), ((cos((20f * (_e551 + _e561))) * cos(((20f * _e551) - (20f * _e561)))) * _e585), ((cos(((24f * _e551) - (4f * _e561))) * (_e581 * _e574)) * (0.7f + ((0.3f * cos((13f * _e561))) * _e577))));
if _e637 {
let _e641 = exp2((_e632 * select(1.585f, 1f, (_e632 > 0f))));
let _e642 = max(_e537, 0f);
param_59 = _e551;
param_60 = _e561;
param_61 = _e564;
param_62 = _e553;
param_63 = _e574;
param_64 = _e641;
let _e643 = ceForms_f((&param_59), (&param_60), (&param_61), (&param_62), (&param_63), (&param_64));
phi_5506_ = _e643;
if (_e642 > 0f) {
let _e645 = z_2;
param_65 = _e645;
param_66 = _e641;
param_67 = _e574;
let _e646 = ceCloth_f((&param_65), (&param_66), (&param_67));
phi_5506_ = mix(_e643, _e646, vec4(_e642));
}
let _e650 = phi_5506_;
phi_5504_ = _e650;
}
let _e652 = phi_5504_;
let _e656 = given.uTone;
let _e658 = (2.2f + (1.6f * _e656));
let _e660 = vec4(_e658);
let _e664 = vec4((0.6f * pow(0.5f, _e658)));
let _e666 = max((pow(max((vec4<f32>(0.5f, 0.5f, 0.5f, 0.5f) + (_e652 * 0.5f)), vec4<f32>(0.0001f, 0.0001f, 0.0001f, 0.0001f)), _e660) - _e664), vec4<f32>(0f, 0f, 0f, 0f));
form = _e666;
let _e669 = given.uOwn[4i];
if (_e669 > 0f) {
let _e671 = form;
form = mix(_e671, (smoothstep(vec4<f32>(0.24f, 0.24f, 0.24f, 0.24f), vec4<f32>(0.3f, 0.3f, 0.3f, 0.3f), _e671) * 0.85f), vec4(_e669));
}
if (_e669 < 0f) {
let _e677 = form;
let _e682 = ((_e677 - vec4<f32>(0.3f, 0.3f, 0.3f, 0.3f)) / vec4((0.035f + (3.5f * _e553))));
form = mix(_e677, (exp((-(_e682) * _e682)) * 1.1f), vec4(-(_e669)));
}
let _e693 = smoothstep(vec4<f32>(0.35f, 0.35f, 0.35f, 0.4f), vec4<f32>(0.6f, 0.6f, 0.6f, 0.65f), vec4<f32>(_e498, (1f - _e498), (1f - _e492), _e492));
let _e696 = given.uOwn[6i];
phi_5510_ = _e693;
if (_e696 > 0f) {
phi_5510_ = mix(_e693, vec4<f32>(0f, 0.45f, 0f, 1.3f), vec4(_e696));
}
let _e701 = phi_5510_;
phi_5511_ = _e701;
if (_e696 < 0f) {
phi_5511_ = mix(_e701, vec4<f32>(1.5f, 0f, 0f, 0f), vec4(-(_e696)));
}
let _e707 = phi_5511_;
let _e709 = given.uDrone;
let _e712 = given.uPad;
let _e715 = given.uTexture;
let _e718 = given.uPhrase;
let _e721 = (vec4<f32>((0.25f + _e709), (0.22f + _e712), (0.12f + _e715), (0.08f + _e718)) * _e707);
let _e722 = form;
form = (_e722 * _e721);
let _e725 = given.uLevel;
let _e729 = clamp((0.34f + ((0.8f * _e725) * (0.55f + (0.6f * _e445)))), 0f, 1f);
let _e734 = (0.4f * (_e506 - 0.5f));
let _e736 = smoothstep(-0.8f, 0.9f, (((_e555 + 0.5f) + (2.7f * _e729)) + _e734));
param_68 = clamp(((_e555 + 3.2f) * 0.3125f), 0f, 1f);
let _e754 = band_f((&param_68));
let _e756 = (((((0.7f + (0.65f * _e445)) * _e736) * ((0.35f + (0.6f * _e729)) + ((0.5f * _e709) * (1f - _e729)))) * smoothstep(0.1f, 0.7f, (_e506 + (0.3f * _e492)))) * (0.4f + _e754));
let _e757 = ceAll;
let _e766 = form[0u];
let _e769 = given.uKind[0i];
let _e770 = (_e769 * _e769);
let _e771 = vec3((0.3f + (0.6f * _e757)));
let _e775 = form[1u];
let _e778 = given.uKind[1i];
let _e779 = (_e778 * _e778);
let _e784 = form[2u];
let _e787 = given.uKind[2i];
let _e793 = form[3u];
let _e796 = given.uKind[3i];
let _e802 = (((vec3<f32>(0.028f, 0.009f, 0.034f) * (0.5f + (1.2f * _e498))) + (vec3<f32>(0.024f, 0.006f, 0.012f) * _e492)) + (((((mix(vec3<f32>(0.85f, 0.5f, 0.16f), _e770, _e771) * _e766) + (mix(vec3<f32>(0.62f, 0.26f, 0.5f), _e779, _e771) * _e775)) + (mix(vec3<f32>(0.3f, 0.75f, 0.55f), (_e787 * _e787), _e771) * _e784)) + (mix(vec3<f32>(0.9f, 0.75f, 0.5f), (_e796 * _e796), _e771) * _e793)) * _e756));
let _e803 = ceAll;
phi_5532_ = _e802;
if (_e803 > 0f) {
let _e807 = ceAll;
phi_5532_ = (_e802 * mix(vec3<f32>(1f, 1f, 1f), (vec3<f32>(0.5f, 0.5f, 0.5f) + (_e769 * 1.1f)), vec3(_e807)));
}
let _e812 = phi_5532_;
let _e815 = given.uOwn[2i];
phi_5533_ = _e812;
if (_e815 != 0f) {
let _e819 = clamp(((_e756 * 1.3f) + 0.45f), 0f, 1f);
if (_e815 > 0f) {
let _e828 = form[0u];
let _e831 = form[1u];
let _e835 = form[2u];
let _e839 = form[3u];
phi_5534_ = mix(_e812, ((vec3<f32>(0.86f, 0.82f, 0.75f) * ((0.86f + (0.2f * _e498)) + (0.1f * _e492))) * exp(((((((vec3<f32>(1.04f, 1.04f, 1.04f) - _e769) * _e828) + ((vec3<f32>(1.04f, 1.04f, 1.04f) - _e778) * _e831)) + ((vec3<f32>(1.04f, 1.04f, 1.04f) - _e787) * _e835)) + ((vec3<f32>(1.04f, 1.04f, 1.04f) - _e796) * _e839)) * (_e819 * -3.6f)))), vec3(_e815));
} else {
let _e848 = z_2;
z2_ = (_e848 + vec2<f32>(-0.007f, 0.0065f));
let _e851 = z2_[0u];
let _e854 = z2_[0u];
z2_[0u] = (_e854 + select(0f, 0.00001f, (_e851 == 0f)));
let _e856 = z2_;
let _e859 = log(max(length(_e856), 0.001f));
let _e861 = z2_[1u];
let _e862 = z2_[0u];
let _e863 = atan2(_e861, _e862);
let _e867 = exp2((_e632 * select(1.585f, 1f, (_e632 > 0f))));
phi_5520_ = _e863;
phi_5519_ = _e859;
if _e538 {
let _e868 = z2_;
param_69 = _e868;
let _e869 = ceSecond_f((&param_69));
far_1 = _e869;
let _e871 = far_1[0u];
let _e874 = far_1[1u];
phi_5520_ = (_e863 - _e871);
phi_5519_ = (_e859 - _e874);
}
let _e877 = phi_5520_;
let _e879 = phi_5519_;
param_70 = _e877;
param_71 = ((_e879 + _e558) + _e560);
param_72 = _e564;
param_73 = _e553;
param_74 = _e574;
param_75 = _e867;
let _e882 = ceForms_f((&param_70), (&param_71), (&param_72), (&param_73), (&param_74), (&param_75));
phi_5529_ = _e882;
if (_e537 > 0f) {
let _e884 = z2_;
param_76 = _e884;
param_77 = _e867;
param_78 = _e574;
let _e885 = ceCloth_f((&param_76), (&param_77), (&param_78));
phi_5529_ = mix(_e882, _e885, vec4(_e537));
}
let _e889 = phi_5529_;
let _e896 = form;
let _e897 = dot(_e896, vec4<f32>(1f, 1f, 1f, 1f));
let _e901 = dot((_e666 - max((pow(max((vec4<f32>(0.5f, 0.5f, 0.5f, 0.5f) + (_e889 * 0.5f)), vec4<f32>(0.0001f, 0.0001f, 0.0001f, 0.0001f)), _e660) - _e664), vec4<f32>(0f, 0f, 0f, 0f))), (_e721 / (vec4<f32>(0.4f, 0.4f, 0.4f, 0.4f) + _e721)));
let _e902 = (*p_8);
param_79 = (_e902 * 60f);
let _e904 = noise_f((&param_79));
phi_5534_ = mix(_e812, (((((mix(_e770, _e779, vec3(clamp(((_e897 * 0.9f) + _e734), 0f, 1f))) * ((0.6f + (0.4f * _e492)) + (0.25f * _e904))) * (0.06f + (1.15f * max((0.4f + ((1.25f * _e901) / (0.2f + abs(_e901)))), 0f)))) * (0.55f + ((0.9f * _e736) * _e729))) * (0.55f + (0.6f * smoothstep(0f, 0.6f, _e897)))) + (_e812 * 0.12f)), vec3(-(_e815)));
}
let _e938 = phi_5534_;
phi_5533_ = _e938;
}
let _e940 = phi_5533_;
let _e941 = (*p_8);
let _e942 = (_e492 - 0.5f);
param_80 = (_e941 + vec2((0.14f * _e942)));
let _e946 = cePiece_f((&param_80));
pc = _e946;
let _e951 = pc[3u];
let _e956 = (_e940 * mix(vec3<f32>(1f, 1f, 1f), (vec3<f32>(0.6f, 0.6f, 0.6f) + (_e946.xyz * 0.9f)), vec3((0.7f * clamp(_e951, 0f, 1f)))));
let _e962 = given.uOwn[5i];
let _e969 = given.uOwn[7i];
let _e972 = -(_e452);
let _e978 = max(_e453, (1f - clamp((2f * (((((abs(_e537) + abs(_e815)) + abs(_e962)) + abs(_e696)) + abs(_e969)) + max(_e972, 0f))), 0f, 1f)));
let _e983 = ((_e472 - 0.225f) - (0.02f * _e942));
let _e985 = fp[1u];
let _e988 = fp[0u];
phi_5537_ = _e956;
if (_e452 < 0f) {
let _e994 = (*p_8);
param_81 = _e994;
let _e995 = ceSlit_f((&param_81));
phi_5537_ = mix(_e956, (((_e956 * _e995) + (vec3<f32>(0.012f, 0.006f, 0.01f) * _e492)) + (_e956 * 0.06f)), vec3(_e972));
}
let _e1004 = phi_5537_;
let _e1006 = ((0.12f + (0.88f * smoothstep(-0.25f, 0.3f, ((0.8f * _e985) - _e988)))) * _e978);
let _e1020 = given.uLow;
let _e1024 = given.uMic;
let _e1028 = given.uCue;
let _e1036 = given.uSpace;
let _e1051 = (*p_8);
param_82 = _e1051;
param_83 = 190f;
let _e1052 = ceSeethe_f((&param_82), (&param_83));
let _e1058 = (*p_8);
let _e1063 = given.uHits;
let _e1074 = given.uKind[4i];
let _e1084 = (*p_8);
let _e1085 = (*p_8);
param_84 = (_e1084 + (sin((_e1085.yx * 11f)) * 0.02f));
param_85 = 11f;
let _e1091 = ceSparks_f((&param_84), (&param_85));
let _e1094 = given.uKeys;
param_86 = ((((((mix(_e1004, (vec3<f32>(0.011f, 0.004f, 0.014f) + (_e1004 * 0.02f)), vec3(((1f - smoothstep(0.11f, 0.26f, _e472)) * _e978))) + (((vec3<f32>(0.5f, 0.42f, 0.62f) * exp(((-(_e983) * _e983) * 420f))) * _e1006) * ((((0.1f + (0.45f * _e453)) + (0.12f * _e1020)) + (0.25f * _e1024)) + (0.9f * _e1028)))) + ((((vec3<f32>(0.3f, 0.14f, 0.4f) * exp((-(max(_e983, 0f)) * (12f - (6f * _e1036))))) * smoothstep(-0.03f, 0.03f, _e983)) * _e1006) * ((0.08f + (0.1f * _e1020)) + (0.5f * _e1028)))) * (1f + (_e1052 * (0.12f + (0.1f * _e715))))) + ((((vec3<f32>(0.5f, 0.48f, 0.4f) * smoothstep(0.4f, 1f, _e1063)) * (vec3<f32>(0.5f, 0.5f, 0.5f) + _e1074)) + (vec3<f32>(0.08f, 0.02f, 0.2f) * smoothstep(0f, 0.3f, _e1063))) * (1f - smoothstep(0.03f, 0.19f, length((((_e1058 - vec2<f32>(-0.42f, 0.16f)) - (_e449 * 0.14f)) - (vec2<f32>(0.05f, -0.04f) * (1f - _e1063)))))))) + (((vec3<f32>(0.5f, 0.5f, 0.5f) + (_e796 * 0.5f)) * _e1091) * _e1094)) * 1.6f);
let _e1098 = screenOf_f((&param_86));
return _e1098;
}
fn ceRim_f(u: ptr<function, f32>) -> f32 {
let _e396 = (*u);
let _e398 = (*u);
let _e400 = (*u);
let _e402 = (*u);
let _e404 = (*u);
return ((((0.75f * exp(((-(_e402) * _e404) * 2.6f))) - (0.85f * exp((((1f - _e396) * (_e396 - 1f)) * 7f)))) + (0.42f * exp((((1.75f - _e398) * (_e398 - 1.75f)) * 9f)))) - (0.16f * exp((((2.45f - _e400) * (_e400 - 2.45f)) * 9f))));
}
fn ceCells_f(p_9: ptr<function, vec2<f32>>) -> f32 {
var h_2: vec2<f32>;
var param_87: vec2<f32>;
var param_88: f32;
var param_89: f32;
var phi_5410_: f32;
var phi_5409_: i32;
var local: f32;
var local_1: f32;
phi_5410_ = 0f;
phi_5409_ = 0i;
loop {
let _e401 = phi_5410_;
let _e403 = phi_5409_;
local = _e401;
if (_e403 < 2i) {
let _e405 = f32(_e403);
let _e408 = (*p_9);
let _e411 = given.uTime;
let _e420 = (((_e408 * (3f + (3.2f * _e405))) + vec2<f32>(((0.11f * _e411) * (0.4f + _e405)), (0.07f * _e411))) + vec2((31f * _e405)));
param_87 = floor(_e420);
let _e422 = hash22_f((&param_87));
h_2 = _e422;
let _e427 = ((fract(_e420) - vec2<f32>(0.5f, 0.5f)) - ((_e422 - vec2<f32>(0.5f, 0.5f)) * 0.3f));
let _e429 = h_2[1u];
let _e431 = (0.06f + (0.07f * _e429));
param_88 = (length((_e427 * (vec2<f32>(1f, 1f) + (_e422.yx * 0.3f)))) / _e431);
let _e438 = ceRim_f((&param_88));
let _e441 = h_2[0u];
param_89 = (length(_e427) / (0.35f * _e431));
let _e447 = ceRim_f((&param_89));
let _e449 = h_2[0u];
local_1 = (_e401 + (((1.5f * _e438) * step(0.2f, _e441)) + ((0.5f * _e447) * step(0.2f, _e449))));
continue;
} else {
break;
}
continuing {
let _e459 = local_1;
phi_5410_ = _e459;
phi_5409_ = (_e403 + 1i);
}
}
let _e456 = local;
return _e456;
}
fn ceFloater_f(q_1: ptr<function, vec2<f32>>, seed: ptr<function, f32>, len: ptr<function, f32>, w: ptr<function, f32>) -> f32 {
var param_90: f32;
var param_91: f32;
var param_92: f32;
var param_93: f32;
var param_94: f32;
var param_95: f32;
var phi_5414_: f32;
var phi_5413_: i32;
var local_2: f32;
var local_3: f32;
let _e405 = (*q_1);
let _e406 = (*q_1);
let _e408 = (*len);
let _e410 = (*len);
if (dot(_e405, _e406) > ((_e408 + 0.12f) * (_e410 + 0.12f))) {
return 0f;
}
let _e414 = (*seed);
param_90 = _e414;
let _e415 = hash11_f((&param_90));
let _e417 = (9f + (5f * _e415));
let _e418 = (*seed);
param_91 = (_e418 + 2f);
let _e420 = hash11_f((&param_91));
let _e421 = (_e420 - 0.5f);
let _e422 = (1.6f * _e421);
let _e424 = (*q_1)[1u];
let _e426 = (*seed);
let _e427 = ((_e424 * _e417) + _e426);
let _e429 = (*q_1)[0u];
let _e433 = (2.3f * _e427);
let _e437 = (*q_1)[1u];
let _e439 = (*q_1)[1u];
let _e449 = (*q_1)[1u];
let _e451 = (((0.028f * _e417) * (cos(_e427) + (0.8f * cos(_e433)))) + ((_e421 * 3.2f) * _e449));
let _e456 = (*q_1)[1u];
let _e458 = (*len);
let _e463 = (*w);
let _e464 = (*q_1)[1u];
let _e466 = (*seed);
let _e471 = (*q_1)[1u];
param_92 = (length(vec2<f32>(((((_e429 - (0.028f * sin(_e427))) - (0.0098f * sin(_e433))) - ((_e422 * _e437) * _e439)) / sqrt((1f + (_e451 * _e451)))), max((abs(_e456) - _e458), 0f))) / (_e463 * ((1f + (0.22f * sin(((_e464 * 78f) + _e466)))) + (0.25f * sin((_e471 * 21f))))));
let _e478 = ceRim_f((&param_92));
phi_5414_ = _e478;
phi_5413_ = 0i;
loop {
let _e480 = phi_5414_;
let _e482 = phi_5413_;
local_2 = _e480;
if (_e482 < 3i) {
let _e484 = f32(_e482);
let _e485 = (*seed);
param_93 = (_e485 + (_e484 * 3.1f));
let _e488 = hash11_f((&param_93));
let _e491 = (*len);
let _e492 = (((_e488 - 0.5f) * 1.7f) * _e491);
let _e494 = (*seed);
let _e501 = (*seed);
param_94 = (_e501 + _e484);
let _e503 = hash11_f((&param_94));
let _e510 = (*q_1);
let _e513 = (*w);
param_95 = (length((_e510 - vec2<f32>((((0.028f * sin(((_e492 * _e417) + _e494))) + ((_e422 * _e492) * _e492)) + ((0.02f + (0.02f * _e503)) * (_e484 - 0.8f))), _e492))) / (_e513 * (1.2f + (0.5f * _e484))));
let _e518 = ceRim_f((&param_95));
local_3 = (_e480 + (0.75f * _e518));
continue;
} else {
break;
}
continuing {
let _e526 = local_3;
phi_5414_ = _e526;
phi_5413_ = (_e482 + 1i);
}
}
let _e523 = local_2;
return _e523;
}
fn ceTree_f(q_2: ptr<function, vec2<f32>>, seed_1: ptr<function, f32>, px_1: ptr<function, f32>, w_1: ptr<function, f32>) -> f32 {
var param_96: f32;
var param_97: f32;
var param_98: f32;
var phi_5387_: f32;
var phi_5386_: f32;
var phi_5385_: f32;
var phi_5384_: i32;
var phi_5394_: f32;
var phi_5393_: f32;
var phi_5390_: f32;
var phi_5389_: f32;
var local_4: f32;
var local_5: f32;
var local_6: f32;
var local_7: f32;
let _e402 = (*seed_1);
phi_5387_ = 1f;
phi_5386_ = _e402;
phi_5385_ = 0f;
phi_5384_ = 0i;
loop {
let _e404 = phi_5387_;
let _e406 = phi_5386_;
let _e408 = phi_5385_;
let _e410 = phi_5384_;
local_4 = _e408;
if (_e410 < 9i) {
param_96 = _e406;
let _e412 = hash11_f((&param_96));
param_97 = (_e406 + 4.7f);
let _e414 = hash11_f((&param_97));
let _e416 = (0.23f + (0.17f * _e412));
let _e420 = (*q_2)[1u];
let _e421 = clamp(_e420, 0f, _e416);
let _e422 = (_e421 / _e416);
let _e424 = (*q_2)[0u];
let _e429 = (*q_2)[1u];
let _e433 = (*px_1);
let _e434 = (_e433 * _e404);
let _e435 = (*w_1);
let _e438 = (_e435 * (1f - (0.16f * _e422)));
let _e440 = max(_e438, (0.7f * _e434));
let _e453 = (*q_2)[1u];
(*q_2)[1u] = (_e453 - _e416);
let _e456 = (*seed_1);
let _e458 = (f32(_e410) + floor(_e456));
local_7 = max(_e408, ((1f - smoothstep(((0.45f * _e440) - (0.8f * _e434)), (_e440 + (1.1f * _e434)), length(vec2<f32>((_e424 - ((((_e414 - 0.5f) * 0.5f) * _e421) * (1f - _e422))), (_e429 - _e421))))) * (0.25f + ((0.75f * _e438) / _e440))));
if ((_e458 - (floor((_e458 / 2f)) * 2f)) > 0.5f) {
let _e464 = (*q_2)[0u];
(*q_2)[0u] = -(_e464);
}
let _e468 = (*q_2)[0u];
let _e469 = (*q_2)[1u];
phi_5394_ = _e406;
phi_5393_ = 0.97f;
phi_5390_ = 0.9f;
phi_5389_ = (-0.1f - (0.22f * _e412));
if (_e468 > ((0.2f * _e469) + 0.002f)) {
phi_5394_ = (_e406 + 5.3f);
phi_5393_ = 0.9f;
phi_5390_ = (0.62f + (0.14f * _e412));
phi_5389_ = (0.6f + (0.35f * _e414));
}
let _e479 = phi_5394_;
let _e481 = phi_5393_;
let _e483 = phi_5390_;
let _e485 = phi_5389_;
param_98 = -(_e485);
let _e487 = rot_f((&param_98));
let _e488 = (*q_2);
(*q_2) = ((_e487 * _e488) / vec2(_e483));
let _e493 = (*w_1);
(*w_1) = (_e493 * _e481);
let _e496 = ((_e479 * 1.37f) + 1.9f);
local_5 = (_e404 / _e483);
local_6 = (_e496 - (floor((_e496 / 91f)) * 91f));
continue;
} else {
break;
}
continuing {
let _e506 = local_5;
phi_5387_ = _e506;
let _e509 = local_6;
phi_5386_ = _e509;
let _e512 = local_7;
phi_5385_ = _e512;
phi_5384_ = (_e410 + 1i);
}
}
let _e503 = local_4;
return _e503;
}
fn ceVessels_f(p_10: ptr<function, vec2<f32>>) -> f32 {
var f_2: vec2<f32>;
var q_3: vec2<f32>;
var param_99: f32;
var param_100: vec2<f32>;
var param_101: f32;
var param_102: f32;
var param_103: f32;
var param_104: f32;
var param_105: vec2<f32>;
var param_106: f32;
var param_107: f32;
var param_108: f32;
var param_109: vec2<f32>;
var param_110: f32;
var param_111: f32;
var param_112: f32;
let _e412 = (*p_10);
let _e413 = (_e412 - vec2<f32>(-0.2f, -0.09f));
f_2 = _e413;
let _e415 = f_2[1u];
let _e418 = f_2[0u];
let _e424 = f_2[0u];
let _e426 = f_2[1u];
f_2 = (_e413 + (vec2<f32>(sin(((_e415 * 17f) + (2f * sin((_e418 * 9f))))), cos(((_e424 * 15f) + (_e426 * 6f)))) * 0.011f));
let _e433 = f_2[0u];
let _e436 = f_2[0u];
f_2[0u] = (_e436 + select(0f, 0.00001f, (_e433 == 0f)));
let _e438 = f_2;
let _e440 = max(length(_e438), 0.02f);
let _e441 = f_2[1u];
let _e442 = f_2[0u];
let _e443 = atan2(_e441, _e442);
let _e444 = cePx;
let _e447 = given.uRes[1u];
let _e449 = (_e444 / (_e447 * _e440));
let _e450 = step(0f, _e443);
let _e454 = vec2<f32>(log((_e440 * 1.3888888f)), abs(_e443));
q_3 = _e454;
param_99 = (0.1f - (0.35f * _e450));
let _e457 = rot_f((&param_99));
param_100 = (_e457 * _e454);
param_101 = (12.3f + (35f * _e450));
param_102 = _e449;
param_103 = 0.0145f;
let _e461 = ceTree_f((&param_100), (&param_101), (&param_102), (&param_103));
param_104 = (0.5f - (0.3f * _e450));
let _e464 = rot_f((&param_104));
param_105 = (_e464 * (_e454 - vec2<f32>(0f, 0.01f)));
param_106 = (70.6f - (13f * _e450));
param_107 = _e449;
param_108 = 0.01f;
let _e469 = ceTree_f((&param_105), (&param_106), (&param_107), (&param_108));
let _e472 = q_3[0u];
param_109 = vec2<f32>(-(_e443), _e472);
param_110 = 33f;
param_111 = _e449;
param_112 = 0.011f;
let _e474 = ceTree_f((&param_109), (&param_110), (&param_111), (&param_112));
return (max(max(_e461, (0.85f * _e469)), _e474) * smoothstep(0.04f, 0.2f, _e440));
}
fn ceVesselsOwn_f(p_11: ptr<function, vec2<f32>>) -> f32 {
var param_113: vec2<f32>;
var param_114: f32;
var param_115: vec2<f32>;
var f_3: vec2<f32>;
var param_116: vec2<f32>;
var param_117: f32;
var param_118: f32;
var param_119: f32;
var param_120: vec2<f32>;
var param_121: f32;
var param_122: f32;
var param_123: f32;
var param_124: vec2<f32>;
var param_125: f32;
var param_126: f32;
var param_127: f32;
var f_4: vec2<f32>;
var param_128: vec2<f32>;
var param_129: f32;
var param_130: f32;
var param_131: f32;
var param_132: vec2<f32>;
var param_133: f32;
var param_134: f32;
var param_135: f32;
var phi_5402_: f32;
var phi_5401_: f32;
var phi_5408_: f32;
var phi_5405_: f32;
var phi_5404_: f32;
let _e423 = given.uOwn[1i];
let _e426 = given.uOwn[0i];
let _e430 = exp2(((-1.1f * _e426) * step(_e426, 0f)));
let _e431 = cePx;
let _e434 = given.uRes[1u];
let _e435 = (_e431 / _e434);
let _e436 = abs(_e423);
phi_5401_ = 0f;
if (_e436 < 1f) {
let _e438 = (*p_11);
let _e440 = max(-(_e426), 0f);
param_113 = ((_e438 / vec2((1f + (0.8f * _e440)))) + (vec2<f32>(0.4f, 0.06f) * _e440));
let _e447 = ceVessels_f((&param_113));
phi_5402_ = _e447;
if (_e426 > 0f) {
param_114 = 2.3f;
let _e449 = rot_f((&param_114));
let _e450 = (*p_11);
param_115 = (((_e449 * _e450) * 1.25f) + vec2<f32>(0.1f, 0.05f));
let _e454 = ceVessels_f((&param_115));
phi_5402_ = max(_e447, (_e426 * _e454));
}
let _e458 = phi_5402_;
phi_5401_ = _e458;
}
let _e460 = phi_5401_;
phi_5405_ = 0f;
if (_e423 > 0f) {
let _e462 = (*p_11);
let _e464 = (*p_11)[1u];
let _e468 = (*p_11)[0u];
let _e474 = (_e462 + (vec2<f32>(sin((_e464 * 13f)), sin(((_e468 * 11f) + 1f))) * 0.012f));
f_3 = _e474;
let _e476 = exp2((0.7f * _e426));
param_116 = ((((_e474 - vec2<f32>(0.3f, -0.62f)) * 1.45f) * _e476) * vec2<f32>(-1f, 1f));
param_117 = 12.3f;
param_118 = ((_e435 * 1.45f) * _e476);
param_119 = (0.026f * _e430);
let _e484 = ceTree_f((&param_116), (&param_117), (&param_118), (&param_119));
let _e485 = f_3;
param_120 = (((_e485 - vec2<f32>(-0.52f, -0.6f)) * 2.1f) * _e476);
param_121 = 47.3f;
param_122 = ((_e435 * 2.1f) * _e476);
param_123 = (0.022f * _e430);
let _e492 = ceTree_f((&param_120), (&param_121), (&param_122), (&param_123));
let _e494 = max(_e484, (0.8f * _e492));
phi_5408_ = _e494;
if (_e426 > 0f) {
let _e497 = f_3[0u];
f_3[0u] = (_e497 + 0.5f);
let _e499 = f_3[0u];
let _e503 = f_3[0u];
f_3[0u] = (_e503 - (0.55f * floor((_e499 * 1.8181818f))));
let _e505 = f_3[0u];
f_3[0u] = (_e505 - 0.27f);
let _e508 = f_3;
param_124 = ((_e508 - vec2<f32>(0f, -0.55f)) * 3.4f);
param_125 = 31.6f;
param_126 = (_e435 * 3.4f);
param_127 = 0.024f;
let _e512 = ceTree_f((&param_124), (&param_125), (&param_126), (&param_127));
phi_5408_ = max(_e494, ((_e426 * 0.55f) * _e512));
}
let _e516 = phi_5408_;
phi_5405_ = _e516;
}
let _e518 = phi_5405_;
phi_5404_ = _e518;
if (_e423 < 0f) {
let _e520 = (*p_11);
let _e522 = (*p_11)[1u];
let _e526 = (*p_11)[0u];
f_4 = (_e520 + (vec2<f32>(sin((_e522 * 19f)), sin(((_e526 * 17f) + 1f))) * 0.008f));
let _e534 = f_4[0u];
let _e537 = f_4[0u];
f_4[0u] = (_e537 + select(0f, 0.00001f, (_e534 == 0f)));
let _e539 = f_4;
let _e541 = max(length(_e539), 0.02f);
let _e544 = floor((8.5f + (5f * _e426)));
let _e545 = (6.2831855f / _e544);
let _e547 = f_4[1u];
let _e548 = f_4[0u];
let _e549 = atan2(_e547, _e548);
let _e554 = (3.1415927f / _e544);
let _e557 = log((_e541 * 7.692308f));
let _e558 = abs(((_e549 - (floor((_e549 / _e545)) * _e545)) - _e554));
let _e561 = (_e435 / _e541);
param_128 = vec2<f32>((_e558 + 0.01f), _e557);
param_129 = 12.3f;
param_130 = _e561;
param_131 = (0.028f * _e430);
let _e563 = ceTree_f((&param_128), (&param_129), (&param_130), (&param_131));
param_132 = vec2<f32>((_e554 - _e558), (_e557 - 0.25f));
param_133 = 60.6f;
param_134 = _e561;
param_135 = (0.019f * _e430);
let _e568 = ceTree_f((&param_132), (&param_133), (&param_134), (&param_135));
phi_5404_ = (max(_e563, (0.8f * _e568)) * smoothstep(0.11f, 0.15f, _e541));
}
let _e574 = phi_5404_;
return mix(_e460, _e574, _e436);
}
fn ceDapple_f(p_12: ptr<function, vec2<f32>>) -> f32 {
var param_136: f32;
var h_3: vec2<f32>;
var param_137: vec2<f32>;
var phi_5412_: f32;
var phi_5411_: i32;
var local_8: f32;
var local_9: f32;
phi_5412_ = 0f;
phi_5411_ = 0i;
loop {
let _e400 = phi_5412_;
let _e402 = phi_5411_;
local_8 = _e400;
if (_e402 < 3i) {
let _e404 = f32(_e402);
let _e406 = (2.2f + (1.3f * _e404));
param_136 = (0.5f * _e404);
let _e408 = rot_f((&param_136));
let _e409 = (*p_12);
let _e416 = given.uTime;
let _e426 = ((((_e408 * _e409) * _e406) + vec2((9f * _e404))) + (vec2<f32>(sin(((_e416 * 0.21f) + _e404)), cos(((_e416 * 0.17f) + (2f * _e404)))) * 0.18f));
param_137 = (floor(_e426) + vec2<f32>(5f, 5f));
let _e429 = hash22_f((&param_137));
h_3 = _e429;
let _e435 = length(((fract(_e426) - vec2<f32>(0.5f, 0.5f)) - ((_e429 - vec2<f32>(0.5f, 0.5f)) * 0.3f)));
let _e437 = h_3[0u];
let _e439 = (0.16f + (0.17f * _e437));
let _e441 = h_3[1u];
let _e443 = h_3[0u];
let _e447 = (0.02f * _e406);
local_9 = (_e400 + (((step(0.3f, _e441) * (0.5f + (0.5f * _e443))) * (1f - smoothstep((_e439 - _e447), (_e439 + _e447), _e435))) * (0.75f + ((0.25f * _e435) / _e439))));
continue;
} else {
break;
}
continuing {
let _e463 = local_9;
phi_5412_ = _e463;
phi_5411_ = (_e402 + 1i);
}
}
let _e460 = local_8;
return _e460;
}
fn ceSun_f(p_13: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_138: f32;
var param_139: f32;
var param_140: f32;
var param_141: f32;
var param_142: vec2<f32>;
var param_143: f32;
var param_144: vec2<f32>;
var param_145: f32;
var param_146: vec2<f32>;
var param_147: vec2<f32>;
var param_148: vec2<f32>;
var param_149: vec2<f32>;
var pc_1: vec4<f32>;
var param_150: vec2<f32>;
var param_151: vec2<f32>;
var param_152: vec2<f32>;
var param_153: f32;
var param_154: f32;
var param_155: f32;
var param_156: vec2<f32>;
var param_157: f32;
var param_158: f32;
var param_159: f32;
var param_160: vec2<f32>;
var param_161: vec2<f32>;
var param_162: f32;
var c_6: vec3<f32>;
var param_163: vec2<f32>;
var param_164: f32;
var param_165: vec3<f32>;
var phi_5445_: f32;
var phi_5415_: f32;
var phi_5416_: f32;
var phi_5417_: f32;
var phi_5418_: f32;
var phi_2173_: bool;
var phi_5419_: f32;
var phi_5429_: f32;
var phi_5431_: f32;
var phi_5432_: f32;
var phi_5465_: f32;
var phi_5434_: f32;
var phi_5433_: i32;
var phi_5473_: vec2<f32>;
var phi_5475_: f32;
var phi_5476_: f32;
var local_10: f32;
var phi_5470_: f32;
var phi_5449_: f32;
var phi_5448_: f32;
var phi_5460_: vec3<f32>;
var phi_5461_: vec3<f32>;
var local_11: f32;
var local_12: f32;
var local_13: f32;
var local_14: f32;
let _e427 = given.uTime;
let _e428 = (_e427 * 0.125f);
param_138 = _e428;
param_139 = 0.32f;
let _e429 = ceGaze_f((&param_138), (&param_139));
param_140 = _e428;
param_141 = 0.85f;
let _e430 = ceGaze_f((&param_140), (&param_141));
let _e431 = (*p_13);
let _e439 = ((_e431 - vec2<f32>(0.21f, 0.02f)) - (vec2<f32>(sin((_e427 * 0.05f)), cos((_e427 * 0.037f))) * 0.03f));
let _e441 = length((_e439 * vec2<f32>(0.72f, 1f)));
let _e442 = (*p_13);
param_142 = ((_e442 * 1.7f) + vec2<f32>((0.02f * _e427), (4f - (0.013f * _e427))));
let _e449 = noise_f((&param_142));
param_143 = 0.6f;
let _e450 = rot_f((&param_143));
let _e451 = (*p_13);
param_144 = (((_e450 * _e451) * vec2<f32>(4.6f, 7.5f)) - vec2<f32>((0.015f * _e427), 2f));
let _e457 = noise_f((&param_144));
let _e459 = (*p_13)[1u];
let _e462 = (*p_13)[0u];
let _e465 = (*p_13)[0u];
let _e469 = (_e449 - 0.5f);
let _e471 = (((_e459 - 0.27f) + ((0.34f * (_e462 - 0.12f)) * (_e465 - 0.12f))) - (0.05f * _e469));
let _e473 = (_e471 - 0.02f);
let _e489 = (_e457 - 0.5f);
let _e491 = (((((0.8f + (0.8f * smoothstep(-0.26f, 0.24f, _e471))) + (0.2f * (exp(((-676f * _e473) * _e473)) * (0.4f + (0.6f * _e449))))) + (0.85f * smoothstep(0f, 1f, _e441))) + (0.55f * _e469)) + (0.28f * _e489));
let _e493 = given.uEnergy;
let _e495 = (0.55f + (0.6f * _e493));
param_145 = clamp((_e441 * 1.1f), 0f, 1f);
let _e498 = band_f((&param_145));
let _e499 = (_e498 * _e495);
let _e501 = (-(_e441) * _e441);
let _e503 = given.uSpace;
let _e510 = given.uLevel;
let _e522 = given.uMic;
let _e527 = ((((0.3f + ((0.95f * exp((_e501 * (5.5f - (2.4f * _e503))))) * (1f + ((0.7f * _e510) * _e495)))) + ((0.22f * _e510) * _e495)) + (0.22f * _e499)) + ((0.25f * _e522) * exp((_e501 * 9f))));
let _e530 = given.uOwn[3i];
phi_5445_ = _e527;
phi_5415_ = _e491;
if (_e530 > 0f) {
let _e532 = length(_e439);
let _e534 = (1f - smoothstep(0.165f, 0.185f, _e532));
let _e536 = max((_e532 - 0.17f), 0f);
let _e539 = exp((_e536 * -5f));
phi_5445_ = mix(_e527, ((((0.14f + (2.6f * _e534)) + ((0.4f + ((0.4f * _e510) * _e495)) * _e539)) + ((0.2f * _e510) * _e495)) + (0.25f * _e499)), _e530);
phi_5415_ = mix(_e491, ((((0.3f * _e491) * (1f - (0.7f * _e534))) + 0.08f) + (1f - _e539)), _e530);
}
let _e562 = phi_5445_;
let _e564 = phi_5415_;
phi_5416_ = _e564;
if (_e530 < 0f) {
let _e566 = (*p_13);
param_146 = _e566;
let _e567 = ceSlit_f((&param_146));
phi_5416_ = (_e564 + (-(_e530) * ((2.1f * (1f - _e567)) - (0.5f * _e567))));
}
let _e576 = phi_5416_;
let _e579 = given.uOwn[6i];
phi_5417_ = _e576;
if (_e579 > 0f) {
let _e584 = (_e439 / vec2(max(length(_e439), 0.0001f)));
param_147 = ((_e584 * 6f) + vec2<f32>((0.06f * _e427), 3f));
let _e589 = noise_f((&param_147));
param_148 = ((_e584 * 15f) + vec2<f32>(5f, (-0.09f * _e427)));
let _e595 = noise_f((&param_148));
phi_5417_ = (_e576 + (((_e579 * 2.6f) * (smoothstep(0.3f, 0.72f, ((0.65f * _e589) + (0.35f * _e595))) - 0.45f)) * smoothstep(0.1f, 0.42f, _e441)));
}
let _e606 = phi_5417_;
phi_5418_ = _e606;
if (_e579 < 0f) {
let _e609 = (*p_13);
param_149 = (_e609 - (_e430 * 0.03f));
let _e612 = ceDapple_f((&param_149));
phi_5418_ = (_e606 + (-(_e579) * (0.75f - (1.15f * _e612))));
}
let _e618 = phi_5418_;
let _e620 = given.uDrone;
let _e625 = given.uTone;
let _e630 = (*p_13);
param_150 = ((_e630 + (vec2<f32>(0.16f, -0.1f) * _e469)) + vec2((0.1f * _e489)));
let _e636 = cePiece_f((&param_150));
pc_1 = _e636;
let _e638 = pc_1[3u];
let _e641 = ((_e618 - ((((0.34f * _e620) * _e495) - 0.12f) + (0.22f * (_e625 - 0.5f)))) - ((0.3f * _e638) * _e495));
let _e642 = (*p_13);
let _e644 = (_e642 - (_e429 * 0.05f));
let _e652 = (_e644 - vec2<f32>((0.5f * sin((_e427 * 0.043f))), (0.28f * cos((_e427 * 0.061f)))));
let _e654 = given.uPad;
let _e658 = dot(_e652, _e652);
let _e666 = given.uCue;
let _e668 = (((0.16f + ((0.95f * _e654) * _e495)) * (0.35f + (0.65f * exp((_e658 * -3.5f))))) + (0.1f * _e666));
let _e671 = given.uOwn[4i];
let _e673 = max(-(_e671), 0f);
phi_5429_ = 0f;
if (_e673 < 1f) {
let _e677 = given.uOwn[0i];
let _e678 = (_e677 == 0f);
phi_2173_ = _e678;
if _e678 {
let _e681 = given.uOwn[1i];
phi_2173_ = (_e681 == 0f);
}
let _e684 = phi_2173_;
if _e684 {
param_151 = _e644;
let _e685 = ceVessels_f((&param_151));
phi_5419_ = _e685;
} else {
param_152 = _e644;
let _e686 = ceVesselsOwn_f((&param_152));
phi_5419_ = _e686;
}
let _e688 = phi_5419_;
phi_5429_ = (_e688 * (1f - _e673));
}
let _e692 = phi_5429_;
let _e693 = ceAll;
phi_5431_ = _e668;
if (_e693 > 0f) {
let _e699 = ceAll;
phi_5431_ = mix(_e668, max(_e668, (0.45f + ((0.35f * _e654) * _e495))), _e699);
}
let _e702 = phi_5431_;
let _e705 = given.uOwn[1i];
phi_5432_ = _e641;
if (_e705 < 0f) {
phi_5432_ = (_e641 - ((3.2f * _e705) * (1f - smoothstep(0.105f, 0.125f, length((_e644 + (sin((_e644.yx * 40f)) * 0.004f)))))));
}
let _e719 = phi_5432_;
let _e720 = (_e692 * _e702);
let _e722 = (_e719 + (_e720 * 1.5f));
phi_5465_ = 0f;
phi_5434_ = 0f;
phi_5433_ = 0i;
loop {
let _e724 = phi_5465_;
let _e726 = phi_5434_;
let _e728 = phi_5433_;
local_10 = _e726;
local_14 = _e726;
local_11 = _e724;
if (_e728 < 3i) {
let _e730 = f32(_e728);
let _e735 = ((_e427 * (0.019f + (0.004f * _e730))) + (_e730 * 0.37f));
let _e736 = fract(_e735);
let _e737 = floor(_e735);
let _e743 = ((_e737 - (floor((_e737 / 40f)) * 40f)) + (_e730 * 11f));
param_153 = (_e743 + 1f);
let _e745 = hash11_f((&param_153));
let _e751 = (_e728 == 1i);
phi_5473_ = vec2<f32>((0.9f * (_e745 - 0.5f)), (0.5f - (1.05f * _e736)));
if _e751 {
param_154 = _e743;
let _e754 = hash11_f((&param_154));
phi_5473_ = vec2<f32>((0.95f - (1.9f * _e736)), ((0.22f * (_e754 - 0.5f)) + (0.12f * sin((_e736 * 6f)))));
}
let _e763 = phi_5473_;
let _e769 = (_e763 + ((_e430 * (0.16f + (0.07f * _e730))) + (_e429 * 0.1f)));
if _e751 {
let _e780 = given.uPhrase;
phi_5476_ = (0.15f + (1.2f * _e780));
} else {
if (_e728 == 0i) {
let _e785 = given.uPhrase;
phi_5475_ = (0.8f + (0.3f * _e785));
} else {
let _e789 = given.uPhrase;
phi_5475_ = (0.35f + (0.5f * _e789));
}
let _e793 = phi_5475_;
phi_5476_ = _e793;
}
let _e795 = phi_5476_;
let _e796 = (((((1f - _e673) * (1f - abs(_e705))) * smoothstep(0f, 0.1f, _e736)) * (1f - smoothstep(0.9f, 1f, _e736))) * _e795);
let _e797 = (*p_13);
let _e798 = (_e797 - _e769);
let _e799 = dot(_e798, _e798);
let _e806 = given.uPhrase;
param_155 = ((0.5f + (_e743 * 2.1f)) + (0.4f * sin(((_e427 * 0.07f) + _e743))));
let _e817 = rot_f((&param_155));
let _e818 = (*p_13);
param_156 = (_e817 * (_e818 - _e769));
param_157 = _e743;
param_158 = (0.1f + (0.05f * _e730));
param_159 = (0.0042f + (((0.0028f * _e730) * _e730) * 0.6f));
let _e827 = ceFloater_f((&param_156), (&param_157), (&param_158), (&param_159));
local_12 = (_e724 + (_e796 * exp((_e799 * -42f))));
local_13 = (_e726 + ((_e796 * (0.9f + (0.5f * _e806))) * _e827));
continue;
} else {
break;
}
continuing {
let _e1121 = local_12;
phi_5465_ = _e1121;
let _e1124 = local_13;
phi_5434_ = _e1124;
phi_5433_ = (_e728 + 1i);
}
}
let _e1132 = local_14;
phi_5470_ = _e1132;
if (_e671 > 0f) {
let _e833 = given.uPhrase;
let _e837 = (*p_13);
param_160 = (_e837 + (_e430 * 0.1f));
let _e840 = ceCells_f((&param_160));
let _e843 = local_10;
phi_5470_ = (_e843 + ((_e671 * (0.75f + (0.35f * _e833))) * _e840));
}
let _e846 = phi_5470_;
phi_5449_ = _e562;
phi_5448_ = _e722;
if (_e666 > 0.001f) {
let _e848 = (*p_13)[0u];
let _e849 = (*p_13)[1u];
let _e853 = ((_e848 + (0.35f * _e849)) - mix(1.5f, -0.75f, _e666));
let _e854 = (*p_13)[1u];
let _e859 = (*p_13)[1u];
let _e866 = (*p_13)[1u];
let _e872 = ((1f - smoothstep(-0.2f, 0.16f, ((_e853 - ((0.15f * cos(((_e854 * 15f) + 1.2f))) * (0.6f + (0.4f * sin((_e859 * 4f)))))) - (0.1f * _e866)))) * smoothstep(-1.6f, -0.8f, _e853));
phi_5449_ = (_e562 * (1f - ((0.35f * _e872) * _e666)));
phi_5448_ = (_e722 + ((1.3f * _e872) * clamp((_e666 * 2f), 0f, 1f)));
}
let _e883 = phi_5449_;
let _e885 = phi_5448_;
let _e886 = (*p_13);
param_161 = _e886;
param_162 = 190f;
let _e887 = ceSeethe_f((&param_161), (&param_162));
let _e888 = (_e885 - 0.4f);
let _e893 = (0.5f * (_e888 + sqrt(((_e888 * _e888) + 0.06f))));
let _e894 = (0.4f + _e893);
let _e899 = ((_e883 * 1.45f) / (1f + ((0.1f * _e883) * _e883)));
let _e900 = (-0.4f - _e893);
let _e903 = given.uKind[0i];
c_6 = (exp((mix(vec3<f32>(0.3f, 1.95f, 2.85f), (vec3<f32>(0.3f, 1.95f, 2.85f) * (vec3<f32>(1.25f, 1.25f, 1.25f) - (_e903 * 0.5f))), vec3<f32>(0.35f, 0.35f, 0.35f)) * _e900)) * _e899);
let _e911 = ceAll;
if (_e911 > 0f) {
let _e915 = given.uKind[1i];
let _e916 = (vec3<f32>(1f, 1f, 1f) - _e903);
let _e925 = (exp((((vec3<f32>(0.2f, 0.2f, 0.2f) + (_e916 * 2.9f)) * _e900) * (0.75f + (0.25f * length(_e916))))) * _e899);
let _e927 = clamp((_e720 * 1.6f), 0f, 1f);
let _e934 = mix(_e925, (_e925 * (vec3<f32>(0.15f, 0.15f, 0.15f) + ((_e915 * 0.85f) * _e915))), vec3((0.7f * _e927)));
let _e937 = given.uOwn[2i];
phi_5460_ = _e934;
if (_e937 > 0f) {
phi_5460_ = mix(_e934, ((((mix(vec3<f32>(1.25f, 1.2f, 1.12f), (vec3<f32>(1.25f, 1.25f, 1.25f) * (vec3<f32>(0.5f, 0.5f, 0.5f) + (_e903 * 0.6f))), vec3<f32>(0.35f, 0.35f, 0.35f)) * ((1.5f - (0.35f * _e894)) + (0.15f * _e883))) * exp((((vec3<f32>(1f, 1f, 1f) - (_e903 * 0.9f)) * -(max((_e893 + -0.099999994f), 0f))) * 0.75f))) * mix(vec3<f32>(1f, 1f, 1f), (vec3<f32>(0.05f, 0.05f, 0.05f) + ((_e915 * _e915) * 0.6f)), vec3(_e927))) * 1.15f), vec3(_e937));
}
let _e967 = phi_5460_;
phi_5461_ = _e967;
if (_e937 < 0f) {
let _e978 = (*p_13);
phi_5461_ = mix(_e967, ((((_e903 * _e903) * (0.03f + ((0.5f * exp(((-1.15f * _e894) + 0.3f))) * _e883))) + vec3<f32>(0.004f, 0.005f, 0.008f)) + ((((((_e915 * _e915) + vec3<f32>(0.06f, 0.06f, 0.06f)) * _e692) * (0.5f + (1.5f * _e702))) * ((0.25f + (0.5f * (0.55f + (0.45f * sin((((6f * length((_e978 - (_e439 * 0.5f)))) - (_e427 * 0.5f)) + (3f * _e449))))))) + (0.6f * _e499))) * 1.5f)), vec3(-(_e937)));
}
let _e1007 = phi_5461_;
let _e1008 = c_6;
let _e1009 = ceAll;
c_6 = mix(_e1008, _e1007, vec3(_e1009));
}
let _e1014 = pc_1[3u];
let _e1019 = pc_1[3u];
let _e1026 = c_6;
let _e1029 = given.uTexture;
let _e1037 = given.uKind[3i];
let _e1041 = local_11;
let _e1044 = given.uPhrase;
let _e1051 = ((((_e1026 * mix(vec3<f32>(1f, 1f, 1f), (vec3<f32>(0.7f, 0.7f, 0.7f) + ((_e636.xyz * 0.5f) / vec3(max(_e1014, 0.02f)))), vec3(((0.5f * clamp((_e1019 * 1.4f), 0f, 1f)) * _e495)))) * (1f + (_e887 * (0.045f + (0.16f * _e1029))))) + ((((vec3<f32>(0.1f, 0.1f, 0.1f) + (_e1037 * 0.09f)) * _e1041) * _e1044) * _e495)) * max((1f + (0.42f * _e846)), 0.2f));
c_6 = _e1051;
let _e1052 = (*p_13);
let _e1057 = given.uHits;
let _e1063 = (1f - smoothstep(0.04f, 0.19f, length((((_e1052 - vec2<f32>(-0.3f, -0.1f)) - (_e430 * 0.14f)) - (vec2<f32>(0.05f, -0.04f) * (1f - _e1057))))));
let _e1069 = c_6[1u];
let _e1072 = c_6[0u];
let _e1074 = c_6[0u];
let _e1086 = given.uKind[4i];
c_6 = (mix(_e1051, (vec3<f32>((0.15f * _e1069), (0.2f * _e1072), (0.24f * _e1074)) + vec3<f32>(0f, 0.012f, 0.016f)), vec3(((0.9f * _e1063) * (smoothstep(0f, 0.3f, _e1057) * (1f - smoothstep(0.4f, 0.9f, _e1057)))))) + ((vec3<f32>(0.35f, 0.35f, 0.35f) + (_e1086 * 0.4f)) * (_e1063 * smoothstep(0.4f, 1f, _e1057))));
let _e1093 = (*p_13);
let _e1094 = (*p_13);
param_163 = (_e1093 + (sin((_e1094.yx * 11f)) * 0.02f));
param_164 = 11f;
let _e1100 = ceSparks_f((&param_163), (&param_164));
let _e1104 = given.uKeys;
let _e1106 = c_6;
let _e1107 = (_e1106 + ((((vec3<f32>(0.5f, 0.5f, 0.5f) + (_e1037 * 0.5f)) * _e1100) * 1.2f) * _e1104));
c_6 = _e1107;
param_165 = _e1107;
let _e1108 = screenOf_f((&param_165));
return _e1108;
}
fn ceInner_f(p_14: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_166: vec2<f32>;
var param_167: vec2<f32>;
var phi_5538_: vec3<f32>;
let _e399 = given.uVar;
if (_e399 < 0.5f) {
let _e401 = (*p_14);
param_166 = _e401;
let _e402 = ceSun_f((&param_166));
phi_5538_ = _e402;
} else {
let _e403 = (*p_14);
param_167 = _e403;
let _e404 = cePressed_f((&param_167));
phi_5538_ = _e404;
}
let _e406 = phi_5538_;
return _e406;
}
fn render_f(p_15: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_168: vec2<f32>;
var q_4: vec2<f32>;
var g: vec2<f32>;
var at: vec2<f32>;
var param_169: vec2<f32>;
var param_170: vec2<f32>;
var param_171: vec2<f32>;
var param_172: vec2<f32>;
var param_173: vec2<f32>;
var phi_5558_: vec2<f32>;
var phi_5549_: f32;
var phi_5539_: f32;
var phi_5544_: f32;
var phi_5541_: f32;
var phi_5551_: vec3<f32>;
var phi_5552_: vec3<f32>;
var phi_5560_: vec3<f32>;
let _e407 = given.uOwn[0i];
let _e411 = given.uOwn[1i];
let _e416 = given.uOwn[2i];
let _e421 = given.uOwn[3i];
let _e426 = given.uOwn[4i];
let _e431 = given.uOwn[5i];
let _e436 = given.uOwn[6i];
let _e441 = given.uOwn[7i];
ceAll = clamp((2f * (((((((abs(_e407) + abs(_e411)) + abs(_e416)) + abs(_e421)) + abs(_e426)) + abs(_e431)) + abs(_e436)) + abs(_e441))), 0f, 1f);
let _e446 = ceAll;
if (_e446 == 0f) {
let _e448 = (*p_15);
param_168 = _e448;
let _e449 = ceInner_f((&param_168));
return _e449;
}
let _e451 = max(-(_e431), 0f);
let _e452 = max(_e441, 0f);
let _e454 = max(-(_e441), 0f);
let _e455 = max(_e416, 0f);
let _e456 = (*p_15);
q_4 = _e456;
let _e457 = (_e451 > 0f);
phi_5558_ = vec2<f32>(0f, 0f);
if _e457 {
let _e458 = (*p_15);
g = ((_e458 * 50f) * vec2<f32>(1f, 1.1547005f));
let _e462 = g[1u];
let _e463 = floor(_e462);
let _e470 = g[0u];
g[0u] = (_e470 + (0.5f * (_e463 - (floor((_e463 / 2f)) * 2f))));
let _e472 = g;
let _e475 = ((fract(_e472) - vec2<f32>(0.5f, 0.5f)) * vec2<f32>(1f, 0.8660254f));
let _e476 = (*p_15);
q_4 = (_e476 - ((_e475 * _e451) * vec2<f32>(0.02f, 0.02f)));
phi_5558_ = _e475;
}
let _e481 = phi_5558_;
let _e482 = q_4;
at = _e482;
let _e483 = (_e452 > 0f);
phi_5549_ = 1f;
if _e483 {
let _e485 = q_4[1u];
let _e489 = (1f - ((_e452 * (_e485 + 0.5f)) * 1.25f));
let _e490 = max(_e489, 0.06f);
let _e492 = q_4[0u];
let _e493 = q_4[1u];
q_4 = (((vec2<f32>(_e492, (_e493 + 0.5f)) / vec2(_e490)) * (1f - (0.45f * _e452))) - vec2<f32>(0f, (0.5f + (0.1f * _e452))));
cePx = (1f / (_e490 * _e490));
phi_5549_ = _e489;
}
let _e508 = phi_5549_;
phi_5544_ = 1f;
phi_5541_ = 1f;
if (_e454 > 0f) {
let _e510 = q_4;
let _e512 = (length(_e510) * 2.3809524f);
let _e518 = sqrt(max((1f - (_e512 * _e512)), 0f));
if (_e512 > 0.001f) {
phi_5539_ = (asin(min(_e512, 1f)) / _e512);
} else {
phi_5539_ = 1f;
}
let _e524 = phi_5539_;
let _e527 = q_4;
let _e528 = (_e527 * vec2<f32>(2.3809524f, 2.3809524f));
q_4 = mix(_e527, ((_e510 * _e524) * 1.15f), vec2((_e454 * step(_e512, 1f))));
cePx = (1f + (_e454 * min(((1f / max(_e518, 0.15f)) - 1f), 5f)));
phi_5544_ = mix(1f, (1f - smoothstep(0.985f, 1f, _e512)), _e454);
phi_5541_ = mix(1f, (0.16f + (1.05f * clamp(((dot(vec3<f32>(_e528.x, _e528.y, _e518), vec3<f32>(-0.5f, 0.55f, 0.67f)) * 0.8f) + 0.2f), 0f, 1f))), _e454);
}
let _e551 = phi_5544_;
let _e553 = phi_5541_;
if (_e431 > 0f) {
let _e555 = q_4;
let _e558 = given.uTime;
param_169 = ((_e555 * 2.3f) + vec2<f32>((0.03f * _e558), 1f));
let _e562 = noise_f((&param_169));
let _e563 = q_4;
param_170 = ((_e563 * 2.3f) + vec2<f32>(7f, (4f - (0.027f * _e558))));
let _e569 = noise_f((&param_170));
let _e571 = (vec2<f32>(_e562, _e569) - vec2<f32>(0.5f, 0.5f));
let _e572 = q_4;
let _e574 = (_e571 * 3f);
param_171 = (((_e572 * 5.1f) + _e574) + vec2<f32>(2f, 2f));
let _e577 = noise_f((&param_171));
let _e578 = q_4;
param_172 = (((_e578 * 5.1f) - _e574) + vec2<f32>(19f, 19f));
let _e582 = noise_f((&param_172));
let _e589 = q_4;
q_4 = (_e589 + ((_e571 + ((vec2<f32>(_e577, _e582) - vec2<f32>(0.5f, 0.5f)) * 0.45f)) * (0.42f * _e431)));
}
let _e591 = q_4;
param_173 = _e591;
let _e592 = ceInner_f((&param_173));
let _e593 = (_e592 * _e553);
phi_5551_ = _e593;
if (_e551 < 1f) {
let _e597 = max((length(_e482) - 0.42f), 0f);
let _e600 = given.uKind[0i];
let _e609 = given.uLevel;
let _e614 = at[1u];
phi_5551_ = mix(mix(mix((((_e600 * _e600) * 0.05f) + (((_e600 * 0.22f) * exp((_e597 * -9f))) * (0.5f + _e609))), (vec3<f32>(0.93f, 0.91f, 0.87f) * (0.8f + (0.2f * smoothstep(0f, 0.2f, (_e597 + (0.2f * _e614)))))), vec3(_e455)), _e593, vec3((1f - _e454))), _e593, vec3(_e551));
}
let _e629 = phi_5551_;
phi_5552_ = _e629;
if _e483 {
let _e636 = given.uKind[1i];
let _e639 = given.uLevel;
let _e648 = given.uKind[0i];
phi_5552_ = mix(_e629, mix(mix((sqrt(_e636) * (0.35f + (0.35f * _e639))), vec3<f32>(0.95f, 0.93f, 0.9f), vec3((0.7f * _e455))), (_e648 * mix(0.35f, 1f, _e455)), vec3(smoothstep(0f, 0.3f, max(-(_e508), 0f)))), vec3(((1f - smoothstep(0.06f, 0.42f, _e508)) * _e452)));
}
let _e658 = phi_5552_;
phi_5560_ = _e658;
if _e457 {
let _e659 = dot(_e658, vec3<f32>(0.3f, 0.55f, 0.15f));
let _e662 = given.uRes[1u];
let _e663 = (50f / _e662);
let _e674 = mix((0.06f + (0.4f * sqrt(clamp((_e659 * 1.25f), 0f, 1f)))), (0.05f + (0.42f * sqrt(clamp((1.1f - _e659), 0f, 1f)))), _e455);
phi_5560_ = mix(_e658, mix(mix((_e658 * 0.1f), vec3<f32>(0.95f, 0.93f, 0.88f), vec3(_e455)), (_e658 * mix(1.25f, 0.9f, _e455)), vec3((1f - smoothstep((_e674 - _e663), (_e674 + _e663), length(_e481))))), vec3(_e451));
}
let _e690 = phi_5560_;
return _e690;
}
fn worldStand_f(p_16: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_174: f32;
var phi_5561_: f32;
let _e399 = given.uStand[0u];
param_174 = _e399;
let _e400 = rot_f((&param_174));
let _e401 = (*p_16);
(*p_16) = (_e400 * _e401);
let _e405 = given.uBend[0u];
if (_e405 > 1.5f) {
let _e407 = (6.2831855f / _e405);
let _e408 = (*p_16);
let _e409 = length(_e408);
if (_e409 > 0.00001f) {
let _e412 = (*p_16)[1u];
let _e414 = (*p_16)[0u];
phi_5561_ = atan2(_e412, _e414);
} else {
phi_5561_ = 0f;
}
let _e417 = phi_5561_;
let _e424 = abs(((_e417 - (floor((_e417 / _e407)) * _e407)) - (3.1415927f / _e405)));
(*p_16) = (vec2<f32>(cos(_e424), sin(_e424)) * _e409);
}
let _e431 = given.uBend[1u];
let _e433 = (*p_16);
let _e434 = (*p_16);
let _e439 = (*p_16);
(*p_16) = (_e439 * max(0.2f, (1f + ((0.55f * _e431) * dot(_e433, _e434)))));
let _e443 = given.uBend[2u];
let _e446 = (*p_16)[1u];
let _e449 = given.uTime;
let _e453 = (*p_16)[1u];
let _e461 = (*p_16)[0u];
let _e466 = (*p_16)[0u];
let _e475 = (*p_16);
(*p_16) = (_e475 + (vec2<f32>((sin(((_e446 * 9f) + (_e449 * 0.53f))) + (0.6f * sin(((_e453 * 21f) - (_e449 * 0.71f))))), (sin(((_e461 * 8f) - (_e449 * 0.47f))) + (0.6f * sin(((_e466 * 19f) + (_e449 * 0.67f)))))) * (0.02f * _e443)));
let _e477 = (*p_16);
let _e480 = given.uStand[3u];
let _e484 = given.uStand;
return ((_e477 / vec2(_e480)) + _e484.yz);
}
fn main_1() {
var param_175: vec2<f32>;
var param_176: vec2<f32>;
var param_177: vec3<f32>;
var param_178: vec2<f32>;
var param_179: vec3<f32>;
var param_180: f32;
var param_181: vec3<f32>;
var param_182: vec2<f32>;
var phi_5382_: vec2<f32>;
var phi_5383_: vec3<f32>;
cePx = 1f;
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
phi_5382_ = _e427;
if _e430 {
param_175 = _e427;
let _e431 = worldStand_f((&param_175));
phi_5382_ = _e431;
}
let _e433 = phi_5382_;
param_176 = _e433;
let _e434 = render_f((&param_176));
let _e435 = max(_e434, vec3<f32>(0f, 0f, 0f));
phi_5383_ = _e435;
if _e430 {
param_177 = _e435;
param_178 = _e422;
let _e436 = worldColour_f((&param_177), (&param_178));
phi_5383_ = _e436;
}
let _e438 = phi_5383_;
param_179 = _e438;
let _e440 = given.uHue;
param_180 = _e440;
let _e441 = hueShift_f((&param_179), (&param_180));
param_181 = _e441;
let _e442 = grade_f((&param_181));
let _e444 = given.uTime;
param_182 = (_e416 + vec2((fract(_e444) * 91.7f)));
let _e449 = hash21_f((&param_182));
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
