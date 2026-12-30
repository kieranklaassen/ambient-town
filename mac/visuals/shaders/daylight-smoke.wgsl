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
var<private> dsC: vec3<f32>;
var<private> dsT: vec3<f32>;
var<private> dsHit: vec2<f32>;
var<private> dsG: f32;
@group(0) @binding(1)
var uMapT: texture_2d<f32>;
@group(0) @binding(2)
var uMapS: sampler;
@group(0) @binding(0)
var<storage> given: U;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e384 = (*p);
(*p) = fract((_e384 * vec2<f32>(105.354f, 406.228f)));
let _e387 = (*p);
let _e388 = (*p);
let _e391 = (*p);
(*p) = (_e391 + vec2(dot(_e387, (_e388 + vec2<f32>(47.04f, 47.04f)))));
let _e395 = (*p)[0u];
let _e397 = (*p)[1u];
return fract((_e395 * _e397));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e384 = (*c);
let _e392 = (*c)[2u];
let _e396 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e384.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e396)) * _e392);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e386 = (*c_1);
let _e391 = (*c_1);
let _e397 = (*c_1)[2u];
let _e399 = (*c_1)[1u];
let _e402 = mix(vec4<f32>(_e386.z, _e386.y, -1f, 0.6666667f), vec4<f32>(_e391.y, _e391.z, 0f, -0.33333334f), vec4(step(_e397, _e399)));
q = _e402;
let _e405 = (*c_1)[0u];
let _e410 = (*c_1)[0u];
let _e415 = q[0u];
let _e416 = (*c_1)[0u];
r = mix(vec4<f32>(_e402.x, _e402.y, _e402.w, _e405), vec4<f32>(_e410, _e402.y, _e402.z, _e402.x), vec4(step(_e415, _e416)));
let _e421 = r[0u];
let _e423 = r[3u];
let _e425 = r[1u];
let _e427 = (_e421 - min(_e423, _e425));
let _e429 = r[2u];
let _e430 = r[3u];
let _e431 = r[1u];
let _e438 = r[0u];
let _e441 = r[0u];
return vec3<f32>(abs((_e429 + ((_e430 - _e431) / ((6f * _e427) + 0.000001f)))), (_e427 / (_e438 + 0.000001f)), _e441);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_4870_: bool;
let _e388 = given.uCalm;
let _e389 = (_e388 <= 0f);
phi_4870_ = _e389;
if _e389 {
let _e391 = given.uPull;
phi_4870_ = (_e391 <= 0f);
}
let _e394 = phi_4870_;
if _e394 {
let _e395 = (*c_2);
return _e395;
}
let _e396 = (*c_2);
param = _e396;
let _e397 = gradeToHsv_f((&param));
h = _e397;
let _e399 = given.uArcMid;
let _e401 = given.uArcWide;
let _e403 = h[0u];
let _e411 = h[1u];
let _e414 = h[2u];
param_1 = vec3<f32>(fract((_e399 + (_e401 * sin((6.2831855f * (_e403 - 0.32f)))))), (_e411 * 0.9f), _e414);
let _e416 = gradeToRgb_f((&param_1));
let _e417 = (*c_2);
let _e419 = given.uPull;
(*c_2) = mix(_e417, _e416, vec3(_e419));
let _e422 = (*c_2);
let _e424 = (*c_2);
(*c_2) = mix(_e424, vec3(dot(_e422, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e388));
let _e428 = min(_e388, 0.5f);
let _e429 = (*c_2);
return ((_e429 * (1f - (0.2f * _e428))) + vec3((0.024f * _e428)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e385 = (*turn);
let _e386 = (_e385 * 6.2831855f);
let _e387 = cos(_e386);
let _e388 = (*c_3);
let _e390 = (*c_3);
let _e395 = (*c_3);
return (((_e388 * _e387) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e390) * sin(_e386))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e395)) * (1f - _e387)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e384 = (*c_4);
return dot(_e384, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_5425_: f32;
var phi_5426_: vec3<f32>;
var phi_5427_: f32;
let _e388 = (*c_5);
let _e392 = given.uTouch[0u];
(*c_5) = (min(_e388, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e392)));
let _e396 = (*c_5);
let _e399 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e396, vec3((1f + (select(1.1f, 0.7f, (_e399 < 0f)) * _e399)))), vec3<f32>(0f, 0f, 0f));
let _e407 = (*c_5);
param_2 = _e407;
let _e408 = worldLight_f((&param_2));
let _e411 = given.uTouch[3u];
phi_5425_ = _e408;
if (_e411 > 0f) {
let _e413 = (*c_5);
(*c_5) = max((_e413 + vec3((_e411 * (1f - (2f * min(_e408, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e421 = (*c_5);
param_3 = _e421;
let _e422 = worldLight_f((&param_3));
phi_5425_ = _e422;
}
let _e424 = phi_5425_;
let _e426 = given.uToned;
if (_e426 > 0f) {
let _e428 = clamp(_e424, 0f, 1f);
if (_e428 < 0.5f) {
let _e432 = given.uTones[0i];
let _e435 = given.uTones[1i];
phi_5426_ = mix(_e432, _e435, vec3(smoothstep(0f, 0.5f, _e428)));
} else {
let _e441 = given.uTones[1i];
let _e444 = given.uTones[2i];
phi_5426_ = mix(_e441, _e444, vec3(smoothstep(0.5f, 1f, _e428)));
}
let _e449 = phi_5426_;
let _e450 = (*c_5);
(*c_5) = mix(_e450, _e449, vec3(_e426));
}
let _e453 = (*c_5);
param_4 = _e453;
let _e454 = worldLight_f((&param_4));
let _e456 = (*c_5);
let _e459 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e454), _e456, vec3((1f + (select(1.2f, 1f, (_e459 < 0f)) * _e459)))), vec3<f32>(0f, 0f, 0f));
let _e469 = given.uMist[3u];
if (_e469 > 0f) {
let _e472 = (*p_1)[1u];
let _e474 = clamp((0.5f + _e472), 0f, 1f);
let _e476 = given.uMistFrom;
if (_e476 < 0f) {
phi_5427_ = mix(1f, (1f - _e474), -(_e476));
} else {
phi_5427_ = mix(1f, _e474, _e476);
}
let _e483 = phi_5427_;
let _e484 = (*c_5);
let _e486 = given.uMist;
(*c_5) = mix(_e484, _e486.xyz, vec3(clamp((_e469 * mix(1f, (1.4f * _e483), abs(_e476))), 0f, 1f)));
}
let _e495 = (*c_5);
let _e497 = given.uEdge;
let _e498 = (*p_1);
return (_e495 * (1f - (_e497 * smoothstep(0.3f, 1.05f, length((_e498 * vec2<f32>(0.8f, 1.1f)))))));
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_244_: bool;
var phi_251_: bool;
var phi_258_: bool;
let _e385 = (*uv)[0u];
let _e386 = (_e385 < 0f);
phi_244_ = _e386;
if !(_e386) {
let _e388 = (*uv)[0u];
phi_244_ = (_e388 > 1f);
}
let _e391 = phi_244_;
phi_251_ = _e391;
if !(_e391) {
let _e394 = (*uv)[1u];
phi_251_ = (_e394 < 0f);
}
let _e397 = phi_251_;
phi_258_ = _e397;
if !(_e397) {
let _e400 = (*uv)[1u];
phi_258_ = (_e400 > 1f);
}
let _e403 = phi_258_;
if _e403 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e404 = (*uv);
let _e405 = textureSample(uMapT, uMapS, _e404);
return _e405;
}
fn dsFour_f(i: ptr<function, vec2<f32>>) -> vec4<f32> {
let _e384 = (*i);
let _e385 = (*i);
let _e386 = (_e385 + vec2<f32>(1f, 1f));
let _e396 = (fract(((vec4<f32>(_e384.x, _e384.y, _e386.x, _e386.y) * 0.3183099f) + vec4<f32>(0.113f, 0.113f, 0.113f, 0.113f))).xzyw * 50f);
let _e397 = _e396.xyxy;
let _e398 = _e396.zzww;
return fract(((_e397 * _e398) * (_e397 + _e398)));
}
fn dsN_f(p_2: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var h_1: vec4<f32>;
var param_5: vec2<f32>;
let _e387 = (*p_2);
let _e388 = floor(_e387);
let _e389 = (*p_2);
f = (_e389 - _e388);
param_5 = _e388;
let _e391 = dsFour_f((&param_5));
h_1 = _e391;
let _e392 = f;
f = ((_e392 * _e392) * (vec2<f32>(3f, 3f) - (_e392 * 2f)));
let _e398 = h_1[0u];
let _e400 = h_1[1u];
let _e402 = f[0u];
let _e405 = h_1[2u];
let _e407 = h_1[3u];
let _e408 = f[0u];
let _e411 = f[1u];
return mix(mix(_e398, _e400, _e402), mix(_e405, _e407, _e408), _e411);
}
fn dsSky_f(sky: ptr<function, vec3<f32>>, p_3: ptr<function, vec2<f32>>, wide: ptr<function, f32>) -> vec3<f32> {
var param_6: vec2<f32>;
var param_7: vec2<f32>;
let _e389 = (*p_3)[1u];
let _e391 = clamp((_e389 + 0.5f), 0f, 1f);
let _e394 = given.uOwn[2i];
if (_e394 > 0f) {
let _e396 = (*p_3);
let _e397 = (_e396 * vec2<f32>(27.777779f, 27.777779f));
let _e398 = floor(_e397);
param_6 = _e398;
let _e399 = hash21_f((&param_6));
let _e410 = given.uKind[1i];
let _e418 = given.uKind[0i];
let _e432 = given.uTime;
let _e441 = (*sky);
(*sky) = mix(_e441, (((mix(vec3<f32>(0.055f, 0.06f, 0.085f), (_e410 * 0.16f), vec3<f32>(0.5f, 0.5f, 0.5f)) * (1.25f - (0.6f * _e391))) + ((_e418 * 0.05f) * exp((-6f * _e391)))) + ((vec3<f32>(0.95f, 0.92f, 0.82f) * (((step(0.86f, _e399) * (_e399 - 0.8f)) * 4f) * smoothstep(0.1f, 0.04f, length((((_e397 - _e398) - vec2<f32>(0.3f, 0.3f)) - (vec2<f32>(_e399, fract((_e399 * 57.3f))) * 0.4f)))))) * (0.8f + (0.2f * sin(((_e432 * 0.6f) + (_e399 * 90f))))))), vec3(_e394));
}
if (_e394 < 0f) {
let _e445 = (*p_3);
let _e446 = (*wide);
let _e449 = given.uPad;
let _e454 = length((_e445 - vec2<f32>((0.24f * _e446), (0.02f + (0.02f * _e449)))));
let _e457 = given.uKind[3i];
let _e461 = given.uKind[1i];
let _e464 = (*p_3)[0u];
let _e482 = (*sky);
let _e483 = (*p_3);
param_7 = (_e483 * vec2<f32>(60f, 260f));
let _e485 = dsN_f((&param_7));
(*sky) = mix(_e482, (mix(mix(mix(_e457, vec3<f32>(1f, 0.95f, 0.85f), vec3<f32>(0.35f, 0.35f, 0.35f)), mix(_e461, vec3<f32>(0.9f, 0.9f, 0.9f), vec3<f32>(0.12f, 0.12f, 0.12f)), vec3(smoothstep(0f, 0.95f, (_e391 + (0.04f * sin((_e464 * 3f))))))), mix(_e457, vec3<f32>(1f, 0.96f, 0.88f), vec3<f32>(0.72f, 0.72f, 0.72f)), vec3(((0.5f * exp((_e454 * -5f))) + (0.45f * smoothstep(0.172f, 0.166f, _e454))))) + vec3(((_e485 - 0.5f) * 0.02f))), vec3(-(_e394)));
}
let _e493 = (*sky);
return _e493;
}
fn dsLay_f(body: ptr<function, vec3<f32>>, ink: ptr<function, vec3<f32>>, f_1: ptr<function, f32>, al: ptr<function, f32>) {
let _e389 = given.uOwn[5i];
if (_e389 > 0f) {
let _e391 = (*al);
let _e392 = dsG;
let _e394 = dsG;
let _e396 = (*al);
(*al) = mix(_e391, smoothstep((_e392 - 0.1f), (_e394 + 0.1f), (_e396 * 1.1f)), _e389);
}
if (_e389 < 0f) {
let _e401 = (*body);
let _e402 = (*ink);
let _e403 = (*ink);
let _e406 = -(_e389);
let _e407 = (*al);
let _e414 = (*f_1);
(*body) = mix(_e401, ((_e402 * _e403) * 0.22f), vec3((((_e406 * (1f - smoothstep(0.12f, 0.3f, abs((_e407 - 0.45f))))) * 0.9f) * (1f - min((1.6f * _e414), 1f)))));
let _e421 = (*al);
let _e422 = (*al);
(*al) = mix(_e421, smoothstep(0.2f, 0.3f, _e422), _e406);
let _e427 = (*f_1);
(*f_1) = (_e427 * (1f + (0.75f * _e389)));
}
let _e431 = given.uOwn[2i];
let _e435 = (*f_1);
(*f_1) = (_e435 * (1f - (0.8f * max(_e431, 0f))));
let _e437 = dsT;
let _e438 = (*body);
let _e440 = (*al);
let _e442 = (*f_1);
let _e445 = dsC;
dsC = (_e445 + (((_e437 * _e438) * _e440) * (1f - _e442)));
let _e447 = (*al);
let _e449 = (*al);
let _e450 = (*f_1);
let _e452 = (*ink);
let _e457 = dsT;
dsT = (_e457 * (vec3((1f - _e447)) + (mix(vec3<f32>(1f, 1f, 1f), _e452, vec3<f32>(0.48f, 0.48f, 0.48f)) * (_e449 * _e450))));
return;
}
fn dsThread_f(p_4: ptr<function, vec2<f32>>, a: ptr<function, vec2<f32>>, b: ptr<function, vec2<f32>>, seed: ptr<function, f32>, on: ptr<function, f32>, w: ptr<function, f32>) {
var param_8: vec2<f32>;
var param_9: vec3<f32>;
var param_10: vec3<f32>;
var param_11: f32;
var param_12: f32;
var phi_5067_: i32;
var phi_2455_: bool;
let _e395 = (*p_4)[1u];
let _e397 = (*a)[1u];
let _e400 = (*b)[1u];
let _e401 = (*a)[1u];
let _e403 = ((_e395 - _e397) / (_e400 - _e401));
let _e405 = given.uTravel;
let _e407 = (*seed);
let _e408 = ((_e405 * 0.11f) + _e407);
let _e410 = (*p_4)[0u];
let _e412 = (*a)[0u];
let _e414 = (*b)[0u];
let _e429 = (*seed);
let _e442 = ((_e410 - mix(_e412, _e414, ((_e403 * _e403) * (1.6f - (0.6f * _e403))))) - (_e403 * (((0.02f * sin(((_e403 * 9f) - _e408))) + ((0.02f * _e403) * sin((((_e403 * 23f) - (1.7f * _e408)) + _e429)))) + ((0.012f * _e403) * sin(((_e403 * 51f) - (2.3f * _e408)))))));
phi_5067_ = 0i;
loop {
let _e444 = phi_5067_;
let _e449 = (((_e444 < 1i) && (_e403 > 0f)) && (_e403 < 1f));
phi_2455_ = _e449;
if _e449 {
phi_2455_ = (abs(_e442) < 0.07f);
}
let _e453 = phi_2455_;
if _e453 {
let _e454 = (*p_4)[1u];
let _e458 = (*p_4)[0u];
let _e460 = (*seed);
param_8 = vec2<f32>(((_e454 * 34f) - (3f * _e408)), ((_e458 * 40f) + _e460));
let _e463 = dsN_f((&param_8));
let _e464 = (*w);
let _e472 = (_e442 / ((_e464 * (0.7f + ((5f * _e403) * _e403))) * (0.35f + (1.3f * _e463))));
let _e480 = (*on);
param_9 = mix(vec3<f32>(0.64f, 0.66f, 0.7f), vec3<f32>(0.95f, 0.945f, 0.93f), vec3((1f - smoothstep(-1.4f, 1.4f, _e472))));
param_10 = vec3<f32>(1f, 1f, 1f);
param_11 = 0f;
param_12 = ((((exp((-(_e472) * _e472)) * _e480) * smoothstep(0f, 0.03f, _e403)) * (1f - smoothstep(0.45f, 1f, _e403))) * (0.65f + (0.35f * _e463)));
dsLay_f((&param_9), (&param_10), (&param_11), (&param_12));
continue;
} else {
break;
}
continuing {
phi_5067_ = (_e444 + 1i);
}
}
return;
}
fn dsBand_f(f_2: ptr<function, f32>) -> f32 {
let _e385 = given.uLow;
let _e387 = given.uMid;
let _e388 = (*f_2);
let _e393 = given.uHigh;
let _e394 = (*f_2);
return mix(mix(_e385, _e387, clamp((2f * _e388), 0f, 1f)), _e393, clamp(((2f * _e394) - 1f), 0f, 1f));
}
fn dsLit_f(ink_1: ptr<function, vec3<f32>>, lit: ptr<function, f32>) -> vec3<f32> {
let _e387 = given.uOwn[5i];
if (_e387 < 0f) {
let _e389 = (*lit);
let _e390 = (*lit);
(*lit) = mix(_e389, mix(-0.9f, 0.35f, smoothstep(-0.06f, 0.06f, _e390)), -(_e387));
}
let _e395 = (*ink_1);
let _e397 = (*ink_1);
let _e398 = (*lit);
let _e404 = given.uOwn[0i];
let _e408 = (*lit);
let _e413 = (*ink_1);
let _e415 = given.uEnergy;
let _e420 = (*lit);
return mix((mix((_e395 * vec3<f32>(0.68f, 0.64f, 0.73f)), _e397, vec3(smoothstep(-0.9f, 0f, _e398))) * (1f - ((0.45f * max(-(_e404), 0f)) * smoothstep(0.5f, -0.8f, _e408)))), mix(_e413, vec3<f32>(1f, 0.97f, 0.91f), vec3((0.38f + (0.3f * _e415)))), vec3(smoothstep(0f, 1f, _e420)));
}
fn dsBillow_f(q_1: ptr<function, vec2<f32>>) -> vec2<f32> {
var f_3: vec2<f32>;
var h_2: vec4<f32>;
var param_13: vec2<f32>;
let _e387 = (*q_1);
let _e388 = floor(_e387);
let _e389 = (*q_1);
let _e390 = (_e389 - _e388);
f_3 = _e390;
param_13 = _e388;
let _e394 = dsFour_f((&param_13));
h_2 = _e394;
let _e395 = f_3;
f_3 = ((_e395 * _e395) * (vec2<f32>(3f, 3f) - (_e395 * 2f)));
let _e401 = h_2[0u];
let _e403 = h_2[1u];
let _e405 = h_2[2u];
let _e407 = h_2[3u];
let _e410 = (((_e401 - _e403) - _e405) + _e407);
let _e412 = f_3[0u];
let _e414 = f_3[0u];
let _e417 = f_3[1u];
let _e419 = (2f * mix(mix(_e401, _e403, _e412), mix(_e405, _e407, _e414), _e417));
let _e420 = (_e419 - 1f);
let _e423 = sqrt(((_e420 * _e420) + 0.02f));
let _e427 = f_3[1u];
let _e431 = f_3[0u];
return vec2<f32>(_e423, (((1f - _e419) / _e423) * dot((((_e390 * 6f) * (vec2<f32>(1f, 1f) - _e390)) * vec2<f32>(((_e403 - _e401) + (_e410 * _e427)), ((_e405 - _e401) + (_e410 * _e431)))), vec2<f32>(-0.64f, 0.77f))));
}
fn dsWeep_f(ink_2: ptr<function, vec3<f32>>, ink2_: ptr<function, vec3<f32>>, v: ptr<function, vec2<f32>>, R: ptr<function, f32>, seed_1: ptr<function, f32>, age: ptr<function, f32>, on_1: ptr<function, f32>) {
var param_14: vec2<f32>;
var param_15: vec2<f32>;
var b_1: vec2<f32>;
var param_16: vec2<f32>;
var param_17: vec3<f32>;
var param_18: f32;
var param_19: vec3<f32>;
var param_20: vec3<f32>;
var param_21: f32;
var param_22: f32;
var param_23: f32;
var param_24: vec3<f32>;
var param_25: f32;
var param_26: vec3<f32>;
var param_27: vec3<f32>;
var param_28: f32;
var param_29: f32;
var phi_5061_: i32;
var phi_2018_: bool;
var phi_5062_: i32;
var phi_2153_: bool;
var phi_5063_: f32;
let _e408 = given.uTravel;
let _e410 = (*seed_1);
let _e411 = ((_e408 * 0.05f) + _e410);
let _e414 = given.uRes[1u];
let _e415 = (1f / _e414);
let _e417 = (*v)[1u];
let _e419 = max(-(_e417), 0f);
let _e420 = (*age);
let _e421 = smoothstep(0.06f, 0.5f, _e420);
let _e422 = (*v)[1u];
let _e427 = (*v)[0u];
let _e429 = (*seed_1);
let _e435 = (*v)[1u];
let _e437 = (*v)[0u];
let _e440 = (*seed_1);
let _e443 = (sin((((_e422 * 15f) - (_e411 * 1.3f)) + (2f * sin(((_e427 * 4f) + _e429))))) + sin((((_e435 * 26f) + (_e437 * 7f)) + _e440)));
let _e445 = (*v);
let _e447 = (*seed_1);
param_14 = ((_e445 * vec2<f32>(34f, 22f)) + vec2<f32>(_e447, _e411));
let _e450 = dsN_f((&param_14));
let _e451 = (_e450 - 0.5f);
let _e452 = (*v);
let _e454 = -(_e411);
let _e455 = (*seed_1);
param_15 = ((_e452 * 75f) + vec2<f32>(_e454, _e455));
let _e458 = dsN_f((&param_15));
let _e459 = (_e458 - 0.5f);
let _e460 = (*v);
let _e461 = (*R);
let _e464 = ((_e460 / vec2(_e461)) - vec2<f32>(0f, 0.06f));
let _e467 = given.uOwn[6i];
if (_e467 < 0f) {
let _e473 = (*v)[1u];
let _e475 = (*seed_1);
let _e477 = (*v)[0u];
let _e481 = given.uTime;
let _e486 = (*v)[0u];
(*v)[0u] = (_e486 + (((_e467 * 0.16f) * min((_e419 * 2f), 1f)) * sin(((((_e473 * 17f) + _e475) + (_e477 * 3f)) + (0.1f * _e481)))));
}
if (_e467 > 0f) {
let _e490 = (0.9f * _e419);
let _e495 = (*v)[0u];
(*v)[0u] = (_e495 - (_e467 * (_e419 * (0.4f + _e490))));
}
let _e500 = given.uDrone;
let _e512 = (*v)[0u];
(*v)[0u] = (_e512 - (((_e419 * ((0.12f + (0.3f * _e419)) + (0.3f * _e500))) * (0.4f + _e421)) + (((_e443 * 0.051999997f) * min(_e419, 0.4f)) * (0.5f + _e421))));
let _e519 = given.uTexture;
let _e523 = (*v);
(*v) = (_e523 + (vec2<f32>(_e451, (_e459 * 0.5f)) * ((0.014f + (0.02f * _e421)) + (0.012f * _e519))));
phi_5061_ = 0i;
loop {
let _e526 = phi_5061_;
let _e527 = (_e526 < 1i);
phi_2018_ = _e527;
if _e527 {
phi_2018_ = (dot(_e464, _e464) < 0.26f);
}
let _e531 = phi_2018_;
if _e531 {
let _e534 = (*seed_1);
param_16 = ((((mat2x2<f32>(vec2<f32>(0.8f, 0.6f), vec2<f32>(-0.6f, 0.8f)) * _e464) * 4.6f) + vec2<f32>((_e534 * 3.7f), _e454)) + (vec2<f32>(_e459, _e451) * 0.7f));
let _e541 = dsBillow_f((&param_16));
b_1 = _e541;
let _e546 = b_1[0u];
let _e557 = b_1[1u];
let _e562 = (*ink_2);
param_17 = _e562;
param_18 = (((1.6f * dot(_e464, vec2<f32>(-0.64f, 0.77f))) + (_e557 * 0.3f)) + (_e451 * 0.6f));
let _e563 = dsLit_f((&param_17), (&param_18));
let _e575 = (*on_1);
param_19 = _e563;
let _e577 = (*ink_2);
param_20 = _e577;
param_21 = (0.7f * _e421);
param_22 = (((smoothstep((-0.05f - (0.2f * _e421)), 0.14f, ((((0.23f - length((_e464 * vec2<f32>(0.75f, 1.15f)))) + ((_e546 - 0.4f) * 0.16f)) + (_e451 * 0.24f)) + (_e459 * 0.06f))) * (1f - smoothstep(0.12f, 0.26f, dot(_e464, _e464)))) * (0.95f - (0.35f * _e421))) * _e575);
dsLay_f((&param_19), (&param_20), (&param_21), (&param_22));
continue;
} else {
break;
}
continuing {
phi_5061_ = (_e526 + 1i);
}
}
let _e579 = (*age);
let _e583 = (1f - exp((_e579 * -8f)));
let _e584 = (*R);
let _e585 = (_e584 * 0.2f);
let _e586 = (*R);
let _e590 = given.uOwn[1i];
let _e591 = exp2(_e590);
let _e592 = ((_e586 * 0.112f) * _e591);
let _e593 = (*R);
let _e595 = (*v)[1u];
let _e598 = (max(((_e593 * 0.1f) - _e595), 0f) / _e585);
let _e600 = exp(-(_e598));
let _e601 = (1f - _e600);
phi_5062_ = 0i;
loop {
let _e603 = phi_5062_;
let _e606 = ((_e603 < 1i) && (_e598 > 0f));
phi_2153_ = _e606;
if _e606 {
phi_2153_ = (_e598 < (18f * _e583));
}
let _e610 = phi_2153_;
if _e610 {
let _e611 = (*v)[0u];
let _e613 = (_e611 / max(_e601, 0.03f));
let _e614 = (_e613 / _e592);
let _e615 = floor(_e614);
let _e617 = ((_e613 * _e600) / _e585);
let _e619 = (*seed_1);
let _e622 = fract(((_e615 * 0.618f) + (_e619 * 0.37f)));
let _e626 = fract(((_e622 * 17.3f) + (_e615 * 0.113f)));
let _e637 = ((((((_e614 - _e615) - 0.5f) - (0.5f * (_e622 - 0.5f))) * _e592) * _e601) / sqrt((1f + (_e617 * _e617))));
param_23 = fract((_e622 * 5f));
let _e645 = dsBand_f((&param_23));
let _e650 = ((_e583 * (((1.6f + ((9.5f * _e626) * _e626)) + (1.5f * _e622)) + ((4f * _e645) * _e622))) + 0.01f);
let _e652 = clamp((_e598 / _e650), 0f, 1f);
let _e654 = (0.7f * _e421);
let _e662 = (*R);
if (_e590 > 0f) {
phi_5063_ = (1f + (2.6f * _e590));
} else {
phi_5063_ = (1f + (0.5f * _e590));
}
let _e676 = phi_5063_;
let _e677 = (((((mix(0.0095f, 0.006f, _e652) * (0.6f + _e654)) + ((0.004f * smoothstep(0.8f, 1f, _e652)) * (1f - _e421))) * (0.55f + (2f * _e662))) * ((1f + (1.3f * _e451)) + _e459)) * _e676);
let _e678 = max(_e677, _e415);
let _e682 = given.uTone;
let _e700 = (*ink_2);
let _e701 = (*ink2_);
let _e706 = mix(_e700, _e701, vec3(step(0.58f, fract((_e622 * 7f)))));
let _e708 = clamp((_e637 / _e678), -1f, 1f);
param_24 = _e706;
param_25 = (((_e708 * -0.7f) + _e451) + _e459);
let _e713 = dsLit_f((&param_24), (&param_25));
let _e714 = (*on_1);
param_26 = _e713;
param_27 = _e706;
param_28 = _e654;
param_29 = (((((((1f - smoothstep(((0.2f + (0.4f * _e682)) - (0.5f * _e421)), 1.4f, (abs(_e637) / _e678))) * (1f - smoothstep((_e650 * 0.95f), _e650, _e598))) * mix(1f, (0.3f + (0.7f * _e652)), _e421)) * min(1f, (_e677 / _e415))) * _e714) * smoothstep(0f, 0.1f, _e598)) * (1f - smoothstep(8f, 10f, (abs(_e614) * _e591))));
dsLay_f((&param_26), (&param_27), (&param_28), (&param_29));
continue;
} else {
break;
}
continuing {
phi_5062_ = (_e603 + 1i);
}
}
return;
}
fn dsWhite_f(c_6: ptr<function, vec3<f32>>) -> vec3<f32> {
var phi_5042_: vec3<f32>;
let _e386 = given.uOwn[0i];
if (_e386 < 0f) {
let _e388 = (*c_6);
phi_5042_ = mix(_e388, vec3<f32>(0.93f, 0.92f, 0.9f), vec3((-0.96f * _e386)));
} else {
let _e392 = (*c_6);
phi_5042_ = _e392;
}
let _e394 = phi_5042_;
return _e394;
}
fn dsStem_f(ink_3: ptr<function, vec3<f32>>, v_1: ptr<function, vec2<f32>>, R_1: ptr<function, f32>, seed_2: ptr<function, f32>, on_2: ptr<function, f32>) {
var param_30: vec3<f32>;
var param_31: vec3<f32>;
var param_32: f32;
var param_33: vec3<f32>;
var param_34: vec3<f32>;
var param_35: f32;
var param_36: f32;
var param_37: vec2<f32>;
var param_38: vec3<f32>;
var param_39: f32;
var param_40: vec3<f32>;
var param_41: vec3<f32>;
var param_42: f32;
var param_43: f32;
var phi_5052_: f32;
var phi_5053_: f32;
var phi_5054_: i32;
var phi_1644_: bool;
var phi_5055_: f32;
var phi_5056_: f32;
let _e404 = given.uOwn[3i];
let _e405 = (_e404 > 0f);
if _e405 {
let _e407 = (*v_1)[1u];
phi_5052_ = -(_e407);
} else {
let _e410 = (*v_1)[1u];
phi_5052_ = _e410;
}
let _e412 = phi_5052_;
let _e413 = abs(_e404);
let _e414 = (*R_1);
let _e416 = given.uVar;
let _e417 = (_e416 > 0.5f);
if _e417 {
phi_5053_ = ((0.035f + ((0.1f * _e412) * _e412)) + (0.05f * _e412));
} else {
phi_5053_ = 0.03f;
}
let _e424 = phi_5053_;
let _e425 = (_e414 * _e424);
let _e427 = (*v_1)[0u];
let _e429 = (*seed_2);
let _e432 = given.uTravel;
let _e439 = (*seed_2);
let _e445 = ((_e427 - ((0.05f * sin((((_e412 * 5f) + _e429) + (0.1f * _e432)))) * _e412)) - (0.02f * sin(((_e439 * 3f) + (_e412 * 11f)))));
phi_5054_ = 0i;
loop {
let _e447 = phi_5054_;
let _e450 = ((_e447 < 1i) && (_e412 > 0f));
phi_1644_ = _e450;
if _e450 {
phi_1644_ = (abs(_e445) < 0.2f);
}
let _e454 = phi_1644_;
if _e454 {
if _e405 {
let _e456 = select(1f, -1f, (_e445 < 0f));
let _e457 = (*R_1);
let _e463 = (*seed_2);
let _e467 = abs(_e445);
let _e468 = (*R_1);
let _e471 = (*R_1);
let _e473 = ((_e467 - (0.45f * _e468)) / (0.5f * _e471));
let _e475 = (*R_1);
if _e417 {
phi_5055_ = -1f;
} else {
let _e482 = (*R_1);
phi_5055_ = ((1f - (_e473 * _e473)) - (abs((((_e412 - (_e457 * 1.25f)) - ((0.14f * (0.5f + (0.5f * _e456))) * fract(_e463))) + (((0.5f * _e473) * _e475) * 0.6f))) / (0.1f * _e482)));
}
let _e487 = phi_5055_;
let _e488 = (*ink_3);
param_30 = mix(vec3<f32>(0.22f, 0.3f, 0.22f), (_e488 * 0.6f), vec3<f32>(0.5f, 0.5f, 0.5f));
let _e491 = dsWhite_f((&param_30));
let _e492 = fwidth(_e445);
if (_e467 < _e425) {
phi_5056_ = ((-0.9f * _e445) / _e425);
} else {
phi_5056_ = (0.12f * _e456);
}
let _e499 = phi_5056_;
param_31 = _e491;
param_32 = _e499;
let _e500 = dsLit_f((&param_31), (&param_32));
let _e501 = (*on_2);
param_33 = _e500;
param_34 = _e491;
param_35 = 0f;
param_36 = (((_e413 * _e501) * max(smoothstep((_e492 + 0.001f), (-0.001f - _e492), (_e467 - _e425)), smoothstep(0f, 0.2f, _e487))) * smoothstep(0f, select(0.02f, 0.09f, _e417), _e412));
dsLay_f((&param_33), (&param_34), (&param_35), (&param_36));
} else {
let _e513 = (*v_1)[1u];
let _e517 = (*v_1)[0u];
let _e519 = (*seed_2);
param_37 = vec2<f32>(((_e513 * 26f) - (0.2f * _e432)), ((_e517 * 30f) + _e519));
let _e522 = dsN_f((&param_37));
let _e523 = (*R_1);
let _e529 = (_e445 / ((_e523 * (0.2f + (0.5f * _e412))) * (0.4f + _e522)));
let _e530 = -(_e529);
let _e531 = (*ink_3);
param_38 = _e531;
param_39 = _e530;
let _e532 = dsLit_f((&param_38), (&param_39));
let _e533 = (*on_2);
let _e542 = (*R_1);
param_40 = _e532;
let _e546 = (*ink_3);
param_41 = _e546;
param_42 = 0.35f;
param_43 = ((((_e413 * _e533) * exp((_e530 * _e529))) * exp((_e412 * -1.2f))) * smoothstep(0f, (1.2f * _e542), _e412));
dsLay_f((&param_40), (&param_41), (&param_42), (&param_43));
}
continue;
} else {
break;
}
continuing {
phi_5054_ = (_e447 + 1i);
}
}
return;
}
fn dsSound_f(x: ptr<function, f32>, y: ptr<function, f32>, apart: ptr<function, f32>, own: ptr<function, vec3<f32>>) -> vec4<f32> {
var m: vec4<f32>;
var param_44: vec2<f32>;
var param_45: vec2<f32>;
var param_46: vec3<f32>;
var phi_578_: bool;
let _e391 = (*x);
let _e392 = (*y);
param_44 = vec2<f32>(_e391, clamp((_e392 - 0.1f), 0f, 1f));
let _e396 = piece_f((&param_44));
let _e397 = (*x);
let _e398 = (*y);
let _e399 = (*apart);
param_45 = vec2<f32>(_e397, clamp((_e398 + _e399), 0f, 1f));
let _e403 = piece_f((&param_45));
let _e404 = (_e396 + _e403);
m = _e404;
let _e407 = m[0u];
let _e409 = m[1u];
let _e411 = m[2u];
let _e416 = (_e404.xyz / vec3(max(max(_e407, max(_e409, _e411)), 0.02f)));
let _e418 = m[3u];
let _e419 = smoothstep(0.02f, 0.25f, _e418);
let _e422 = given.uOwn[0i];
let _e423 = (_e422 != 0f);
phi_578_ = _e423;
if !(_e423) {
let _e427 = given.uOwn[7i];
phi_578_ = (_e427 != 0f);
}
let _e430 = phi_578_;
if _e430 {
let _e431 = (*own);
let _e434 = m[3u];
param_46 = mix(_e431, ((_e416 * _e416) * 0.8f), vec3(((0.4f * smoothstep(0.02f, 0.2f, _e434)) * (1f - (0.3f * _e422)))));
let _e442 = dsWhite_f((&param_46));
let _e445 = given.uOwn[7i];
return vec4<f32>(_e442.x, _e442.y, _e442.z, max(_e419, (0.75f * smoothstep(0f, 0.3f, abs(_e445)))));
}
let _e454 = (*own);
let _e457 = m[3u];
let _e461 = mix(_e454, ((_e416 * _e416) * 0.8f), vec3((0.4f * smoothstep(0.02f, 0.2f, _e457))));
return vec4<f32>(_e461.x, _e461.y, _e461.z, _e419);
}
fn dsPetal_f(r_1: ptr<function, f32>, a_1: ptr<function, f32>, i_1: ptr<function, f32>, n: ptr<function, f32>, seed_3: ptr<function, f32>, len: ptr<function, f32>, fat: ptr<function, f32>) -> vec3<f32> {
var param_47: f32;
let _e391 = (*i_1);
let _e392 = (*n);
let _e396 = (_e391 - (floor((_e391 / _e392)) * _e392));
let _e398 = (*seed_3);
let _e400 = fract(((_e396 * 0.618f) + _e398));
let _e402 = (*seed_3);
let _e406 = (*a_1);
let _e407 = (*i_1);
let _e414 = (*n);
let _e415 = (((((_e406 - _e407) - 0.5f) - (0.35f * (_e400 - 0.5f))) * 6.2831855f) / _e414);
let _e416 = (*fat);
let _e419 = (_e416 * (0.8f + (0.4f * _e400)));
let _e420 = (*len);
param_47 = fract((_e396 * 0.447f));
let _e425 = dsBand_f((&param_47));
let _e431 = ((_e420 * ((0.7f + (0.3f * fract(((_e396 * 0.379f) + (_e402 * 1.7f))))) + (0.3f * (_e425 - 0.3f)))) - (_e419 * 0.6f));
let _e432 = (*r_1);
let _e436 = (_e432 * (1f - ((0.5f * _e415) * _e415)));
let _e438 = clamp((_e436 / _e431), 0f, 1f);
let _e441 = ((0.65f * _e438) * _e438);
let _e445 = mix(0.03f, _e419, (_e438 * (0.35f + _e441)));
let _e448 = (*r_1);
let _e450 = vec2<f32>((_e436 - (_e431 * _e438)), (_e448 * _e415));
let _e451 = length(_e450);
let _e456 = (_e450 / vec2(max(max(_e445, _e451), 0.01f)));
return vec3<f32>((_e445 - _e451), _e456.x, _e456.y);
}
fn rot_f(a_2: ptr<function, f32>) -> mat2x2<f32> {
let _e384 = (*a_2);
let _e385 = cos(_e384);
let _e386 = (*a_2);
let _e387 = sin(_e386);
return mat2x2<f32>(vec2<f32>(_e385, -(_e387)), vec2<f32>(_e387, _e385));
}
fn dsFlower_f(ink_4: ptr<function, vec3<f32>>, v_2: ptr<function, vec2<f32>>, R_2: ptr<function, f32>, n_1: ptr<function, f32>, seed_4: ptr<function, f32>, age_1: ptr<function, f32>, on_3: ptr<function, f32>, heart: ptr<function, f32>) {
var q_2: vec2<f32>;
var param_48: f32;
var param_49: vec2<f32>;
var param_50: vec2<f32>;
var k: vec3<f32>;
var param_51: f32;
var param_52: f32;
var param_53: f32;
var param_54: f32;
var param_55: f32;
var param_56: f32;
var param_57: f32;
var inner: vec3<f32>;
var param_58: f32;
var param_59: f32;
var param_60: f32;
var param_61: f32;
var param_62: f32;
var param_63: f32;
var param_64: f32;
var lump: vec2<f32>;
var param_65: vec2<f32>;
var small: vec2<f32>;
var param_66: vec2<f32>;
var rad: vec2<f32>;
var b_2: vec2<f32>;
var param_67: vec2<f32>;
var param_68: vec3<f32>;
var param_69: f32;
var param_70: vec3<f32>;
var param_71: vec3<f32>;
var param_72: f32;
var param_73: f32;
var phi_5047_: f32;
var phi_5048_: f32;
var phi_5050_: f32;
let _e424 = (*v_2);
let _e425 = (*R_2);
let _e427 = (_e424 / vec2(_e425));
q_2 = _e427;
let _e428 = dot(_e427, _e427);
let _e429 = (*age_1);
let _e430 = smoothstep(0.06f, 0.6f, _e429);
let _e432 = given.uTravel;
let _e434 = (*seed_4);
let _e435 = ((_e432 * 0.04f) + _e434);
let _e436 = (*R_2);
let _e439 = given.uRes[1u];
let _e442 = (*R_2);
let _e443 = smoothstep(0.02f, 0.11f, _e442);
let _e446 = given.uOwn[6i];
if (_e446 < 0f) {
let _e452 = given.uTime;
param_48 = (_e446 * (((3.6f * sqrt(_e428)) - 0.6f) + (0.06f * _e452)));
let _e456 = rot_f((&param_48));
let _e457 = q_2;
q_2 = (_e456 * _e457);
}
if (_e446 > 0f) {
let _e461 = q_2[1u];
let _e463 = q_2[1u];
let _e467 = q_2[0u];
let _e472 = q_2[0u];
q_2[0u] = (_e472 - (_e446 * ((0.25f + ((0.5f * _e461) * _e463)) + (0.5f * max(_e467, 0f)))));
let _e475 = q_2[0u];
let _e479 = (*seed_4);
let _e483 = q_2[1u];
q_2[1u] = (_e483 + ((_e446 * 0.12f) * sin((((_e475 * 3f) - (_e435 * 5f)) + _e479))));
}
let _e486 = given.uDrone;
let _e491 = q_2[1u];
let _e495 = q_2[0u];
q_2[0u] = (_e495 - (((0.12f + (0.4f * _e486)) * _e430) * (_e491 + 0.3f)));
let _e503 = given.uOwn[3i];
let _e508 = q_2[1u];
q_2[1u] = (_e508 + (((0.11f * min(_e428, 1.1f)) * (0.4f + _e430)) * (1f + (2.4f * min(_e503, 0f)))));
let _e510 = q_2;
let _e512 = -(_e435);
let _e513 = (*seed_4);
param_49 = ((_e510 * 6.5f) + vec2<f32>(_e512, _e513));
let _e516 = dsN_f((&param_49));
let _e517 = (_e516 - 0.5f);
let _e518 = q_2;
let _e520 = (*seed_4);
param_50 = ((_e518 * 15f) + vec2<f32>(_e520, _e435));
let _e523 = dsN_f((&param_50));
let _e525 = ((_e523 - 0.5f) * _e443);
let _e526 = q_2[0u];
let _e528 = (*seed_4);
let _e532 = q_2[1u];
let _e534 = q_2[0u];
let _e537 = (*seed_4);
let _e544 = q_2[1u];
let _e546 = (*seed_4);
let _e549 = ((0.27f * (sin(((_e526 * 3.7f) + (_e528 * 2.3f))) + sin(((((_e532 * 4.3f) - (_e534 * 1.9f)) + _e537) + (_e435 * 0.7f))))) * cos(((_e544 * 2.1f) - _e546)));
let _e550 = q_2;
let _e551 = (0.3f * _e430);
let _e556 = q_2[1u];
let _e558 = q_2[0u];
let _e565 = (0.1f * _e430);
let _e572 = ((((_e550 * (1f - (_e549 * (0.25f + _e551)))) + ((vec2<f32>(-(_e556), _e558) * _e517) * 0.1f)) + (vec2<f32>(_e517, -(_e525)) * (0.05f + _e565))) + (vec2<f32>((_e549 - _e525), _e517) * 0.06f));
q_2 = _e572;
let _e575 = given.uOwn[1i];
let _e576 = max(_e575, 0f);
let _e578 = (1f - (0.84f * _e576));
let _e580 = max(-(_e575), 0f);
let _e581 = length(_e572);
let _e582 = (_e581 + 0.0001f);
let _e583 = q_2[1u];
let _e584 = q_2[0u];
let _e587 = (atan2(_e583, (_e584 + 0.00001f)) * 0.15915494f);
let _e588 = (*n_1);
let _e589 = (_e587 * _e588);
let _e590 = floor(_e589);
let _e591 = (*n_1);
let _e593 = floor((_e591 * 0.6f));
let _e595 = ((_e587 + 0.13f) * _e593);
let _e596 = (*n_1);
param_51 = _e582;
param_52 = _e589;
param_53 = _e590;
let _e599 = (*n_1);
param_54 = _e599;
let _e600 = (*seed_4);
param_55 = _e600;
param_56 = 1f;
param_57 = ((1.95f / _e596) * _e578);
let _e601 = dsPetal_f((&param_51), (&param_52), (&param_53), (&param_54), (&param_55), (&param_56), (&param_57));
k = _e601;
let _e603 = (*seed_4);
param_58 = _e582;
param_59 = _e595;
param_60 = floor(_e595);
param_61 = _e593;
param_62 = (_e603 + 5.3f);
param_63 = 0.58f;
param_64 = (0.16f * _e578);
let _e606 = dsPetal_f((&param_58), (&param_59), (&param_60), (&param_61), (&param_62), (&param_63), (&param_64));
inner = _e606;
let _e613 = k[0u];
k[0u] = (_e613 - (0.13f * smoothstep(0.34f, 0.5f, abs(((_e589 - _e590) - 0.5f)))));
let _e616 = inner[0u];
let _e618 = k[0u];
if ((_e616 + 0.04f) > _e618) {
let _e620 = inner[0u];
k = vec3<f32>((_e620 + 0.04f), _e606.y, _e606.z);
}
phi_5047_ = _e517;
if (_e580 > 0f) {
let _e627 = q_2;
let _e629 = (*seed_4);
param_65 = ((_e627 * 2.6f) + vec2((_e629 * 5f)));
let _e633 = dsBillow_f((&param_65));
lump = _e633;
let _e634 = q_2;
let _e636 = (*seed_4);
param_66 = ((_e634 * 6.1f) - vec2((_e636 * 3f)));
let _e640 = dsBillow_f((&param_66));
small = _e640;
let _e641 = k;
let _e643 = lump[0u];
let _e647 = small[0u];
let _e650 = q_2;
k = mix(_e641, vec3<f32>((((0.62f + (0.42f * _e643)) + (0.16f * _e647)) - length((_e650 * vec2<f32>(0.85f, 1.15f)))), (0.8f * clamp(_e582, 0f, 1f)), 0f), vec3(_e580));
let _e661 = lump[1u];
let _e666 = small[1u];
phi_5047_ = mix(_e517, (((0.45f * _e517) + clamp((_e661 * 0.22f), -0.4f, 0.6f)) + clamp((_e666 * 0.06f), -0.2f, 0.3f)), _e580);
}
let _e672 = phi_5047_;
let _e673 = k[0u];
let _e677 = k;
let _e679 = (_e677.yz * clamp((1f + (8f * _e673)), 0f, 1f));
k[1u] = _e679.x;
k[2u] = _e679.y;
let _e684 = q_2;
let _e686 = (_e684 / vec2(_e582));
rad = _e686;
let _e688 = (*seed_4);
param_67 = ((_e684 * 5.5f) + vec2<f32>((_e688 * 3f), _e512));
let _e692 = dsBillow_f((&param_67));
b_2 = _e692;
let _e693 = k[0u];
let _e695 = b_2[0u];
let _e702 = given.uTexture;
let _e710 = (_e693 + (((((_e695 - 0.4f) * 0.1f) + (_e672 * 0.06f)) + (_e525 * ((0.06f + _e565) + (0.1f * _e702)))) * (1f - (0.85f * _e576))));
phi_5048_ = _e710;
if (_e575 > 0f) {
phi_5048_ = (_e710 + (((0.05f * _e575) * smoothstep(0.75f, 0.95f, _e582)) - (0.004f * _e575)));
}
let _e719 = phi_5048_;
let _e724 = given.uTone;
let _e728 = ((mix(mix(0.15f, 0.035f, smoothstep(0.25f, 0.75f, _e582)), 0.32f, _e430) * (1.25f - (0.5f * _e724))) + (1f / (_e436 * _e439)));
let _e733 = b_2[0u];
let _e745 = given.uOwn[5i];
let _e758 = k[1u];
let _e761 = rad[1u];
let _e764 = rad[0u];
let _e766 = k[2u];
let _e772 = b_2[1u];
let _e776 = q_2;
let _e783 = (((((0.75f * dot(((_e686 * _e758) + (vec2<f32>(-(_e761), _e764) * _e766)), vec2<f32>(-0.64f, 0.77f))) + clamp((_e772 * 0.2f), -0.25f, 0.35f)) + (0.35f * dot(_e776, vec2<f32>(-0.64f, 0.77f)))) + (0.6f * _e672)) + (0.5f * _e525));
if (_e783 < 0f) {
phi_5050_ = (max(_e783, -0.65f) * smoothstep(-0.03f, 0.03f, _e719));
} else {
phi_5050_ = _e783;
}
let _e789 = phi_5050_;
let _e793 = (*ink_4);
param_68 = _e793;
param_69 = (_e789 * (1f - (0.5f * _e430)));
let _e794 = dsLit_f((&param_68), (&param_69));
let _e795 = (*heart);
let _e805 = (*on_3);
param_70 = mix(_e794, vec3<f32>(1f, 0.985f, 0.94f), vec3(clamp((_e795 * exp((((-0.0001f - _e581) * _e582) * 7f))), 0f, 1f)));
let _e813 = (*ink_4);
param_71 = _e813;
param_72 = (_e430 * 0.75f);
param_73 = ((max(max((smoothstep(-(_e728), (_e728 * 1.3f), (_e719 + 0.02f)) * (1f - (_e551 * (_e733 + _e525)))), (((0.5f * (1f - smoothstep(0.15f, 1.05f, _e582))) * (0.7f + _e672)) * (1f - (0.75f * max(_e575, -(min(_e745, 0f))))))), ((1f - _e443) * (1f - smoothstep(0.4f, 0.95f, _e582)))) * _e805) * (1f - smoothstep(1.2f, 1.6f, (_e428 * (1.2f + (0.4f * _e672))))));
dsLay_f((&param_70), (&param_71), (&param_72), (&param_73));
return;
}
fn dsPowder_f(k_1: ptr<function, i32>) -> vec3<f32> {
var param_74: vec3<f32>;
var phi_5043_: vec3<f32>;
var phi_5044_: vec3<f32>;
var phi_5045_: vec3<f32>;
let _e385 = (*k_1);
(*k_1) = (_e385 - (i32(floor((f32(_e385) / f32(4i)))) * 4i));
let _e393 = (*k_1);
if (_e393 == 0i) {
phi_5044_ = vec3<f32>(0.8f, 0.25f, 0.2f);
} else {
let _e395 = (*k_1);
if (_e395 == 1i) {
phi_5043_ = vec3<f32>(0.21f, 0.27f, 0.52f);
} else {
let _e397 = (*k_1);
phi_5043_ = select(vec3<f32>(0.16f, 0.42f, 0.33f), vec3<f32>(0.93f, 0.62f, 0.15f), vec3((_e397 == 2i)));
}
let _e402 = phi_5043_;
phi_5044_ = _e402;
}
let _e404 = phi_5044_;
let _e407 = given.uOwn[0i];
phi_5045_ = _e404;
if (_e407 > 0f) {
let _e409 = (*k_1);
let _e412 = given.uKind[_e409];
phi_5045_ = mix(_e404, _e412, vec3(_e407));
}
let _e416 = phi_5045_;
param_74 = _e416;
let _e417 = dsWhite_f((&param_74));
return _e417;
}
fn render_f(p_5: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_75: vec2<f32>;
var param_76: f32;
var param_77: vec2<f32>;
var param_78: i32;
var param_79: vec3<f32>;
var param_80: f32;
var param_81: vec3<f32>;
var param_82: vec3<f32>;
var param_83: f32;
var param_84: f32;
var param_85: i32;
var param_86: vec3<f32>;
var param_87: vec2<f32>;
var param_88: f32;
var param_89: f32;
var param_90: f32;
var param_91: f32;
var param_92: f32;
var param_93: f32;
var v_3: vec2<f32>;
var m_1: vec4<f32>;
var param_94: i32;
var param_95: f32;
var param_96: f32;
var param_97: f32;
var param_98: vec3<f32>;
var param_99: vec3<f32>;
var param_100: vec2<f32>;
var param_101: f32;
var param_102: f32;
var param_103: f32;
var param_104: f32;
var param_105: f32;
var param_106: f32;
var m_2: vec4<f32>;
var param_107: i32;
var param_108: f32;
var param_109: f32;
var param_110: f32;
var param_111: vec3<f32>;
var param_112: vec3<f32>;
var param_113: vec2<f32>;
var param_114: f32;
var param_115: f32;
var param_116: f32;
var param_117: i32;
var param_118: vec3<f32>;
var param_119: vec2<f32>;
var param_120: f32;
var param_121: f32;
var param_122: f32;
var param_123: f32;
var param_124: f32;
var param_125: f32;
var c_7: vec2<f32>;
var v_4: vec2<f32>;
var param_126: f32;
var param_127: i32;
var param_128: i32;
var param_129: i32;
var param_130: i32;
var param_131: i32;
var param_132: i32;
var m_3: vec4<f32>;
var param_133: f32;
var param_134: f32;
var param_135: f32;
var param_136: vec3<f32>;
var param_137: vec3<f32>;
var param_138: vec3<f32>;
var param_139: vec2<f32>;
var param_140: f32;
var param_141: f32;
var param_142: f32;
var param_143: f32;
var param_144: vec3<f32>;
var param_145: vec2<f32>;
var param_146: f32;
var param_147: f32;
var param_148: f32;
var param_149: vec2<f32>;
var param_150: vec2<f32>;
var param_151: vec2<f32>;
var param_152: f32;
var param_153: f32;
var param_154: f32;
var param_155: vec2<f32>;
var param_156: vec3<f32>;
var param_157: vec2<f32>;
var param_158: f32;
var m_4: vec4<f32>;
var param_159: vec2<f32>;
var param_160: vec2<f32>;
var param_161: vec2<f32>;
var param_162: vec2<f32>;
var param_163: vec2<f32>;
var q_3: vec2<f32>;
var phi_5107_: f32;
var phi_5092_: vec2<f32>;
var phi_5082_: vec2<f32>;
var phi_5069_: i32;
var phi_2901_: bool;
var phi_2909_: bool;
var phi_5070_: i32;
var phi_2995_: bool;
var phi_5260_: vec2<f32>;
var phi_5261_: f32;
var phi_5262_: f32;
var phi_5263_: i32;
var phi_3099_: bool;
var phi_5271_: f32;
var phi_5272_: f32;
var phi_5071_: i32;
var phi_3163_: bool;
var phi_5204_: i32;
var phi_5215_: f32;
var phi_5247_: f32;
var phi_5243_: f32;
var phi_5229_: f32;
var phi_5223_: f32;
var phi_5219_: f32;
var phi_5220_: i32;
var phi_3419_: bool;
var phi_3430_: bool;
var local: bool;
var phi_3503_: bool;
var phi_3510_: bool;
var phi_5205_: i32;
var phi_5209_: vec2<f32>;
var phi_5211_: i32;
var phi_3611_: bool;
var phi_5072_: i32;
var phi_3659_: bool;
var phi_5128_: i32;
var phi_5139_: f32;
var phi_5135_: f32;
var phi_5138_: f32;
var phi_5134_: f32;
var phi_5137_: f32;
var phi_5133_: f32;
var phi_5183_: f32;
var phi_5169_: f32;
var phi_5141_: f32;
var phi_5148_: f32;
var phi_5142_: i32;
var phi_3886_: bool;
var phi_3895_: bool;
var phi_3913_: bool;
var phi_3933_: bool;
var phi_5196_: f32;
var phi_5194_: f32;
var phi_5192_: f32;
var phi_5190_: vec3<f32>;
var phi_5188_: vec3<f32>;
var phi_5195_: f32;
var phi_5193_: f32;
var phi_5191_: f32;
var phi_5189_: vec3<f32>;
var phi_5187_: vec3<f32>;
var phi_5093_: vec3<f32>;
var phi_5111_: vec3<f32>;
var phi_5112_: vec3<f32>;
var phi_5109_: i32;
var phi_5110_: vec3<f32>;
var phi_5125_: vec3<f32>;
var local_1: f32;
var local_2: vec3<f32>;
var local_3: vec3<f32>;
let _e483 = given.uOwn[4i];
phi_5107_ = 0f;
if (_e483 < 0f) {
let _e488 = (*p_5)[1u];
let _e489 = (mix(-0.62f, -0.17f, -(_e483)) - _e488);
if (_e489 > 0f) {
let _e492 = (*p_5)[1u];
(*p_5)[1u] = (_e492 + (2f * _e489));
let _e498 = (1f + (4f * _e489));
let _e501 = given.uTime;
let _e504 = (*p_5);
param_75 = (_e504 * vec2<f32>(4f, 9f));
let _e506 = dsN_f((&param_75));
let _e513 = (*p_5)[0u];
let _e522 = (*p_5)[0u];
(*p_5)[0u] = (_e522 + ((0.004f + (0.05f * _e489)) * (sin(((((_e489 * 70f) / _e498) - (_e501 * 0.5f)) + (4f * _e506))) + (0.5f * sin(((((_e489 * 190f) / _e498) + (_e513 * 9f)) + (_e501 * 0.7f)))))));
}
phi_5107_ = _e489;
}
let _e525 = phi_5107_;
let _e528 = given.uOwn[5i];
if (_e528 > 0f) {
param_76 = 0.35f;
let _e530 = rot_f((&param_76));
let _e531 = (*p_5);
let _e533 = ((_e530 * _e531) * vec2<f32>(153.84615f, 153.84615f));
let _e534 = floor(_e533);
param_77 = _e534;
let _e535 = hash21_f((&param_77));
dsG = ((0.02f + (0.78f * length((((_e533 - _e534) - vec2<f32>(0.5f, 0.5f)) - ((vec2<f32>(_e535, fract((_e535 * 91.7f))) - vec2<f32>(0.5f, 0.5f)) * 0.5f))))) + (0.22f * _e535));
}
let _e551 = given.uRes[1u];
let _e552 = (1f / _e551);
let _e555 = given.uRes[0u];
let _e558 = clamp(((0.5f * _e555) * _e552), 0.26f, 0.86f);
let _e559 = (_e558 * 0.94f);
let _e561 = mix(0.72f, 1f, smoothstep(0.26f, 0.6f, _e559));
let _e563 = given.uTravel;
let _e564 = (_e563 * 0.05f);
let _e566 = given.uLevel;
let _e572 = given.uOwn[7i];
let _e575 = ((0.5f * (1f - smoothstep(0.05f, 0.5f, _e566))) * (1f - abs(_e572)));
let _e577 = given.uCue;
let _e578 = (1f - _e577);
let _e580 = given.uHits;
let _e581 = (1f - _e580);
let _e583 = given.uLoop;
let _e591 = (vec2<f32>(sin(_e564), cos((_e563 * 0.040000003f))) * 0.012f);
let _e598 = given.uKind[4i];
let _e600 = given.uVar;
let _e601 = (_e600 > 0.5f);
phi_5092_ = vec2<f32>((_e558 * 0.0376f), 0.42f);
phi_5082_ = vec2<f32>((_e558 * -0.282f), -0.385f);
if _e601 {
phi_5092_ = vec2<f32>((_e558 * 0.0752f), 0.42f);
phi_5082_ = vec2<f32>((_e558 * 0.31960002f), -0.385f);
}
let _e607 = phi_5092_;
let _e609 = phi_5082_;
phi_5069_ = 0i;
loop {
let _e611 = phi_5069_;
let _e612 = (_e611 < 1i);
phi_2901_ = _e612;
if _e612 {
let _e614 = given.uKeys;
phi_2901_ = (_e614 > 0.004f);
}
let _e617 = phi_2901_;
phi_2909_ = _e617;
if _e617 {
let _e619 = (*p_5)[1u];
phi_2909_ = (abs((_e619 + 0.3f)) < 0.05f);
}
let _e624 = phi_2909_;
if _e624 {
let _e626 = (*p_5)[0u];
let _e627 = (_e626 * 11.764706f);
let _e628 = floor(_e627);
let _e633 = (*p_5)[1u];
let _e640 = vec2<f32>((((_e627 - _e628) - 0.5f) * 0.085f), ((_e633 + 0.3f) - (0.02f * sin(((_e628 * 2.4f) + _e564)))));
param_78 = i32((_e628 - (floor((_e628 / 4f)) * 4f)));
let _e653 = dsPowder_f((&param_78));
param_79 = _e653;
param_80 = (dot(_e640, vec2<f32>(-0.64f, 0.77f)) * 70f);
let _e656 = dsLit_f((&param_79), (&param_80));
let _e658 = given.uKeys;
param_81 = _e656;
param_82 = _e653;
param_83 = 0f;
param_84 = (((_e658 * 0.9f) * (1f - smoothstep(-0.004f, 0.004f, (length(_e640) - (0.013f * (0.6f + (0.5f * fract((_e628 * 0.618f))))))))) * step(abs((_e628 + 0.5f)), 5f));
dsLay_f((&param_81), (&param_82), (&param_83), (&param_84));
continue;
} else {
break;
}
continuing {
phi_5069_ = (_e611 + 1i);
}
}
phi_5070_ = 0i;
loop {
let _e669 = phi_5070_;
let _e670 = (_e669 < 2i);
phi_2995_ = _e670;
if _e670 {
phi_2995_ = ((_e580 + _e577) > 0.004f);
}
let _e674 = phi_2995_;
if _e674 {
let _e675 = (_e669 == 0i);
let _e676 = (*p_5);
if _e675 {
phi_5260_ = vec2<f32>((((_e583 - 0.5f) * 2f) * _e559), ((mix(-0.24f, -0.28f, _e600) + (0.2f * abs(_e483))) + (0.05f * sin((_e583 * 12.566371f)))));
} else {
phi_5260_ = vec2<f32>(0.02f, 0.07f);
}
let _e688 = phi_5260_;
let _e689 = (_e676 - _e688);
if _e675 {
dsHit = _e689;
}
if _e675 {
let _e694 = given.uOwn[1i];
phi_5261_ = ((0.13f + (0.05f * _e581)) * (1f + (0.35f * max(abs(_e694), abs(_e483)))));
} else {
phi_5261_ = (0.15f + ((0.28f * _e578) * (_e577 + 1f)));
}
let _e706 = phi_5261_;
if _e675 {
phi_5262_ = smoothstep(0f, 0.5f, _e580);
} else {
phi_5262_ = (smoothstep(0f, 0.45f, _e577) * (1f - _e600));
}
let _e712 = phi_5262_;
phi_5263_ = 0i;
loop {
let _e714 = phi_5263_;
let _e717 = ((_e714 < 1i) && (_e712 > 0.004f));
phi_3099_ = _e717;
if _e717 {
phi_3099_ = (dot(_e689, _e689) < ((1.55f * _e706) * _e706));
}
let _e723 = phi_3099_;
if _e723 {
param_85 = select(0i, 2i, _e675);
let _e725 = dsPowder_f((&param_85));
if _e675 {
phi_5271_ = (0.03f * _e581);
} else {
phi_5271_ = (0.1f * _e578);
}
let _e734 = phi_5271_;
if _e675 {
phi_5272_ = 1.3f;
} else {
phi_5272_ = _e577;
}
let _e736 = phi_5272_;
param_86 = mix(_e725, _e598, vec3(select(0.3f, 0.5f, _e675)));
param_87 = _e689;
param_88 = _e706;
param_89 = select(13f, 8f, _e675);
param_90 = select(77f, 91f, _e675);
param_91 = _e734;
param_92 = _e712;
param_93 = _e736;
dsFlower_f((&param_86), (&param_87), (&param_88), (&param_89), (&param_90), (&param_91), (&param_92), (&param_93));
continue;
} else {
break;
}
continuing {
phi_5263_ = (_e714 + 1i);
}
}
continue;
} else {
break;
}
continuing {
phi_5070_ = (_e669 + 1i);
}
}
phi_5071_ = 0i;
loop {
let _e740 = phi_5071_;
let _e741 = (_e740 < 1i);
phi_3163_ = _e741;
if _e741 {
phi_3163_ = (_e600 < 0.5f);
}
let _e744 = phi_3163_;
if _e744 {
phi_5204_ = 0i;
loop {
let _e749 = phi_5204_;
if (_e749 < 6i) {
let _e752 = (floor(((_e583 * 9f) + 8.5f)) - f32(_e749));
let _e756 = (_e752 - (floor((_e752 / 9f)) * 9f));
let _e758 = ((_e756 + 0.5f) * 0.11111111f);
let _e760 = fract((_e583 - _e758));
let _e764 = (_e756 - (floor((_e756 / 2f)) * 2f));
let _e769 = (mix(-0.02f, 0.23f, _e764) + (0.07f * fract((_e756 * 0.382f))));
let _e779 = given.uSpace;
let _e785 = (((_e561 * ((0.165f - (0.025f * _e764)) + (0.05f * fract(((_e756 * 0.618f) + 0.35f))))) * (0.9f + (0.3f * _e779))) * (1f + (0.4f * _e760)));
let _e786 = (*p_5);
let _e794 = vec2<f32>(((((_e758 - 0.5f) * 2f) * _e559) + (0.1f * _e760)), (_e769 + (0.03f * _e760)));
v_3 = ((_e786 - _e794) - _e591);
let _e798 = ((_e756 * 11.3f) + 2.2f);
let _e801 = given.uOwn[3i];
let _e805 = v_3[1u];
v_3[1u] = (_e805 - (0.24f * min(_e801, 0f)));
phi_5247_ = _e760;
phi_5243_ = _e798;
phi_5229_ = 1f;
phi_5223_ = _e785;
phi_5219_ = 1f;
if (_e572 != 0f) {
let _e809 = max(-(_e572), 0f);
let _e810 = max(_e572, 0f);
if ((_e756 - (floor((_e756 / 3f)) * 3f)) > 0.5f) {
phi_5215_ = 1f;
} else {
phi_5215_ = smoothstep(0.3f, 0.4f, _e760);
}
let _e818 = phi_5215_;
let _e823 = v_3;
let _e824 = (_e823 + ((_e794 - vec2<f32>(0.03f, 0.05f)) * _e809));
v_3 = _e824;
let _e831 = smoothstep(0.35f, 0.75f, _e810);
let _e834 = (mix(_e785, 0.36f, _e809) * (1f - (0.36f * _e831)));
let _e835 = v_3[1u];
let _e837 = v_3[0u];
let _e842 = (((atan2(_e835, (_e837 + 0.00001f)) - _e756) * 0.47746372f) + 0.5f);
let _e843 = floor(_e842);
let _e855 = ((_e843 * 2.0944f) + _e756);
v_3 = (_e824 - (vec2<f32>(cos(_e855), sin(_e855)) * ((_e831 * 1.35f) * _e834)));
let _e868 = (_e798 + ((3.7f * (_e843 - (floor((_e843 / 3f)) * 3f))) * step(0.001f, _e831)));
phi_5247_ = (_e760 * ((1f - (0.7f * _e810)) - (0.5f * _e809)));
phi_5243_ = _e868;
phi_5229_ = mix(1f, smoothstep(0.02f, 0.13f, (0.5f - abs(((_e842 - _e843) - 0.5f)))), clamp((8f * _e831), 0f, 1f));
phi_5223_ = (_e834 * (1f - ((0.3f * _e831) * fract((_e868 * 0.618f)))));
phi_5219_ = (1f - (_e809 * _e818));
}
let _e876 = phi_5247_;
let _e878 = phi_5243_;
let _e880 = phi_5229_;
let _e882 = phi_5223_;
let _e884 = phi_5219_;
if (_e884 < 0.004f) {
continue;
}
phi_5220_ = 0i;
loop {
let _e887 = phi_5220_;
let _e889 = (_e760 < 0.63f);
let _e890 = ((_e887 < 1i) && _e889);
phi_3419_ = _e890;
local = _e889;
if _e890 {
let _e892 = dsT[1u];
phi_3419_ = (_e892 > 0.02f);
}
let _e895 = phi_3419_;
phi_3430_ = _e895;
if _e895 {
let _e896 = v_3;
phi_3430_ = (dot(_e896, _e896) < ((1.55f * _e882) * _e882));
}
let _e902 = phi_3430_;
if _e902 {
param_94 = i32(_e756);
let _e906 = dsPowder_f((&param_94));
param_95 = _e758;
param_96 = (0.5f - (1.15f * _e769));
param_97 = 0.28f;
param_98 = _e906;
let _e907 = dsSound_f((&param_95), (&param_96), (&param_97), (&param_98));
m_1 = _e907;
let _e914 = (_e756 * 5f);
let _e921 = m_1[3u];
param_99 = _e907.xyz;
let _e933 = v_3;
param_100 = _e933;
param_101 = ((_e882 * (1f - exp((_e760 * -18f)))) + 0.01f);
param_102 = (9f + (_e914 - (floor((_e914 / 6f)) * 6f)));
param_103 = _e878;
param_104 = _e876;
param_105 = ((((_e884 * _e921) * smoothstep(0f, 0.015f, _e760)) * (1f - smoothstep(0.42f, 0.63f, _e760))) * 0.97f);
param_106 = (0.5f * exp((_e760 * -14f)));
dsFlower_f((&param_99), (&param_100), (&param_101), (&param_102), (&param_103), (&param_104), (&param_105), (&param_106));
continue;
} else {
break;
}
continuing {
phi_5220_ = (_e887 + 1i);
}
}
let _e937 = local;
let _e938 = ((_e801 != 0f) && _e937);
phi_3503_ = _e938;
if _e938 {
let _e940 = dsT[1u];
phi_3503_ = (_e940 > 0.02f);
}
let _e943 = phi_3503_;
phi_3510_ = _e943;
if _e943 {
let _e945 = v_3[0u];
phi_3510_ = (abs(_e945) < 0.3f);
}
let _e949 = phi_3510_;
if _e949 {
param_107 = i32(_e756);
let _e953 = dsPowder_f((&param_107));
param_108 = _e758;
param_109 = (0.5f - (1.15f * _e769));
param_110 = 0.28f;
param_111 = _e953;
let _e954 = dsSound_f((&param_108), (&param_109), (&param_110), (&param_111));
m_2 = _e954;
let _e957 = m_2[3u];
param_112 = _e954.xyz;
let _e966 = v_3;
param_113 = _e966;
param_114 = _e882;
param_115 = _e878;
param_116 = (((((_e880 * _e884) * _e957) * smoothstep(0f, 0.015f, _e760)) * (1f - smoothstep(0.42f, 0.63f, _e760))) * 0.97f);
dsStem_f((&param_112), (&param_113), (&param_114), (&param_115), (&param_116));
}
continue;
} else {
break;
}
continuing {
phi_5204_ = (_e749 + 1i);
}
}
phi_5205_ = 0i;
loop {
let _e969 = phi_5205_;
if ((_e969 < 2i) && (_e575 > 0.01f)) {
let _e973 = (*p_5);
let _e974 = (_e969 == 0i);
if _e974 {
phi_5209_ = (vec2<f32>((_e558 * -0.4888f), 0.19f) + _e591);
} else {
phi_5209_ = (vec2<f32>((_e558 * 0.4418f), 0.04f) + _e591.yx);
}
let _e983 = phi_5209_;
let _e984 = (_e973 - _e983);
let _e985 = select(0.2f, 0.25f, _e974);
phi_5211_ = 0i;
loop {
let _e987 = phi_5211_;
let _e988 = (_e987 < 1i);
phi_3611_ = _e988;
if _e988 {
phi_3611_ = (dot(_e984, _e984) < ((1.55f * _e985) * _e985));
}
let _e994 = phi_3611_;
if _e994 {
param_117 = (1i - _e969);
let _e996 = dsPowder_f((&param_117));
param_118 = _e996;
param_119 = _e984;
param_120 = _e985;
param_121 = select(12f, 10f, _e974);
param_122 = select(47f, 41f, _e974);
param_123 = select(0.4f, 0.33f, _e974);
param_124 = _e575;
param_125 = 0f;
dsFlower_f((&param_118), (&param_119), (&param_120), (&param_121), (&param_122), (&param_123), (&param_124), (&param_125));
continue;
} else {
break;
}
continuing {
phi_5211_ = (_e987 + 1i);
}
}
continue;
} else {
break;
}
continuing {
phi_5205_ = (_e969 + 1i);
}
}
continue;
} else {
break;
}
continuing {
phi_5071_ = (_e740 + 1i);
}
}
phi_5072_ = 0i;
loop {
let _e1004 = phi_5072_;
let _e1005 = (_e1004 < 1i);
phi_3659_ = _e1005;
if _e1005 {
phi_3659_ = _e601;
}
let _e1007 = phi_3659_;
if _e1007 {
phi_5128_ = select(1i, 0i, (_e577 > 0.004f));
loop {
let _e1014 = phi_5128_;
if (_e1014 < select(4i, 7i, (_e575 > 0.01f))) {
let _e1018 = f32(_e1014);
let _e1020 = ((floor(((_e583 * 5f) + 4.5f)) - _e1018) + 1f);
let _e1024 = (_e1020 - (floor((_e1020 / 5f)) * 5f));
let _e1026 = ((_e1024 + 0.5f) * 0.2f);
let _e1032 = (_e1024 - (floor((_e1024 / 2f)) * 2f));
let _e1041 = given.uSpace;
c_7 = (vec2<f32>((((_e1026 - 0.5f) * 2f) * _e559), mix(0.2f, 0.31f, _e1032)) + _e591);
let _e1051 = (_e1014 == 0i);
phi_5139_ = ((_e561 * ((0.29f - (0.08f * _e1032)) + (0.05f * fract((_e1024 * 0.618f))))) * (0.9f + (0.3f * _e1041)));
phi_5135_ = fract((_e583 - _e1026));
if _e1051 {
c_7 = vec2<f32>(0.02f, 0.2f);
phi_5139_ = (0.26f + ((0.14f * _e578) * (_e577 + 1f)));
phi_5135_ = (0.14f + (0.2f * _e578));
}
let _e1059 = phi_5139_;
let _e1061 = phi_5135_;
phi_5138_ = _e1059;
phi_5134_ = _e1061;
if (_e1014 == 5i) {
c_7 = (vec2<f32>((_e558 * -0.42299998f), 0.24f) + _e591);
phi_5138_ = 0.24f;
phi_5134_ = 0.36f;
}
let _e1067 = phi_5138_;
let _e1069 = phi_5134_;
phi_5137_ = _e1067;
phi_5133_ = _e1069;
if (_e1014 == 6i) {
c_7 = (vec2<f32>((_e558 * 0.5452f), 0.3f) + _e591.yx);
phi_5137_ = 0.17f;
phi_5133_ = 0.4f;
}
let _e1076 = phi_5137_;
let _e1078 = phi_5133_;
let _e1080 = (_e1014 > 0i);
phi_5183_ = _e1078;
phi_5169_ = 1f;
phi_5141_ = _e1076;
if ((_e572 != 0f) && _e1080) {
let _e1083 = max(-(_e572), 0f);
let _e1084 = max(_e572, 0f);
let _e1088 = c_7;
c_7 = mix(_e1088, vec2<f32>(0.02f, 0.22f), vec2(_e1083));
phi_5183_ = (_e1078 * ((1f - (0.6f * _e1084)) - (0.3f * _e1083)));
phi_5169_ = (1f - (_e1083 * smoothstep(0.17f, 0.26f, _e1078)));
phi_5141_ = (mix(_e1076, 0.4f, _e1083) * (1f - (0.35f * smoothstep(0.35f, 0.75f, _e1084))));
}
let _e1102 = phi_5183_;
let _e1104 = phi_5169_;
let _e1106 = phi_5141_;
let _e1107 = (*p_5);
let _e1108 = c_7;
v_4 = (_e1107 - _e1108);
if ((_e572 > 0.35f) && _e1080) {
let _e1113 = v_4[0u];
let _e1115 = select(-1f, 1f, (_e1113 > 0f));
let _e1122 = v_4;
v_4 = (_e1122 - (vec2<f32>(((0.92f * _e1106) * _e1115), (-0.1f * _e1115)) * smoothstep(0.35f, 0.75f, _e572)));
}
let _e1126 = given.uOwn[3i];
if (_e1126 < 0f) {
param_126 = (3.1415927f * _e1126);
let _e1129 = rot_f((&param_126));
let _e1130 = v_4;
let _e1133 = c_7[1u];
v_4 = (_e1129 * (_e1130 + vec2<f32>(0f, (((-0.5f * _e1126) * (_e1133 + 0.16f)) * 2f))));
}
phi_5148_ = _e1106;
phi_5142_ = 0i;
loop {
let _e1141 = phi_5148_;
let _e1143 = phi_5142_;
let _e1146 = ((_e1143 < 1i) && (_e1078 < 0.6f));
phi_3886_ = _e1146;
if _e1146 {
let _e1148 = dsT[1u];
phi_3886_ = (_e1148 > 0.02f);
}
let _e1151 = phi_3886_;
phi_3895_ = _e1151;
if _e1151 {
let _e1153 = v_4[1u];
phi_3895_ = (_e1153 < (0.56f * _e1141));
}
let _e1157 = phi_3895_;
phi_3913_ = _e1157;
if _e1157 {
let _e1159 = v_4[1u];
phi_3913_ = (_e1159 > ((-0.1f - max((2f * _e1126), 0f)) - ((3f * _e1141) * min(1f, (_e1078 * 9f)))));
}
let _e1170 = phi_3913_;
phi_3933_ = _e1170;
if _e1170 {
let _e1172 = v_4[0u];
let _e1174 = v_4[1u];
let _e1180 = v_4[1u];
phi_3933_ = (abs((_e1172 + (0.3f * min(_e1174, 0f)))) < ((1.12f * _e1141) - (0.3f * min(_e1180, 0f))));
}
let _e1186 = phi_3933_;
if _e1186 {
let _e1187 = i32(_e1024);
param_127 = _e1187;
let _e1188 = dsPowder_f((&param_127));
param_128 = (_e1187 + 2i);
let _e1190 = dsPowder_f((&param_128));
if _e1051 {
param_129 = 0i;
let _e1195 = dsPowder_f((&param_129));
param_130 = 2i;
let _e1197 = dsPowder_f((&param_130));
phi_5195_ = smoothstep(0f, 0.45f, _e577);
phi_5193_ = 3.3f;
phi_5191_ = _e1141;
phi_5189_ = _e1197;
phi_5187_ = mix(_e1195, _e598, vec3<f32>(0.3f, 0.3f, 0.3f));
} else {
if (_e1014 > 4i) {
param_131 = (6i - _e1014);
let _e1200 = dsPowder_f((&param_131));
param_132 = (8i - _e1014);
let _e1202 = dsPowder_f((&param_132));
phi_5196_ = (_e575 * 1.4f);
phi_5194_ = (_e1018 * 3.3f);
phi_5192_ = _e1141;
phi_5190_ = _e1202;
phi_5188_ = _e1200;
} else {
param_133 = _e1026;
param_134 = 0.45f;
param_135 = 0.35f;
param_136 = _e1188;
let _e1204 = dsSound_f((&param_133), (&param_134), (&param_135), (&param_136));
m_3 = _e1204;
let _e1205 = _e1204.xyz;
let _e1208 = m_3[3u];
phi_5196_ = (((_e1104 * _e1208) * smoothstep(0f, 0.015f, _e1078)) * (1f - smoothstep(0.34f, 0.6f, _e1078)));
phi_5194_ = ((_e1024 * 7.7f) + 1.4f);
phi_5192_ = ((_e1141 * (1f - exp((_e1078 * -16f)))) + 0.01f);
phi_5190_ = mix(_e1205, _e1190, vec3<f32>(0.75f, 0.75f, 0.75f));
phi_5188_ = _e1205;
}
let _e1222 = phi_5196_;
let _e1224 = phi_5194_;
let _e1226 = phi_5192_;
let _e1228 = phi_5190_;
let _e1230 = phi_5188_;
phi_5195_ = _e1222;
phi_5193_ = _e1224;
phi_5191_ = _e1226;
phi_5189_ = _e1228;
phi_5187_ = _e1230;
}
let _e1232 = phi_5195_;
let _e1234 = phi_5193_;
let _e1236 = phi_5191_;
let _e1238 = phi_5189_;
let _e1240 = phi_5187_;
param_137 = _e1240;
param_138 = _e1238;
let _e1242 = v_4;
param_139 = _e1242;
param_140 = _e1236;
param_141 = _e1234;
param_142 = select(_e1078, _e1102, _e1080);
param_143 = _e1232;
dsWeep_f((&param_137), (&param_138), (&param_139), (&param_140), (&param_141), (&param_142), (&param_143));
local_1 = _e1236;
if (_e1126 > 0f) {
param_144 = _e1240;
let _e1244 = v_4;
param_145 = _e1244;
param_146 = _e1236;
param_147 = _e1234;
param_148 = _e1232;
dsStem_f((&param_144), (&param_145), (&param_146), (&param_147), (&param_148));
}
continue;
} else {
break;
}
continuing {
let _e1535 = local_1;
phi_5148_ = _e1535;
phi_5142_ = (_e1143 + 1i);
}
}
continue;
} else {
break;
}
continuing {
phi_5128_ = (_e1014 + 1i);
}
}
continue;
} else {
break;
}
continuing {
phi_5072_ = (_e1004 + 1i);
}
}
let _e1250 = given.uOwn[3i];
let _e1251 = abs(_e1250);
let _e1252 = abs(_e483);
let _e1261 = (1f - clamp((2f * max(max(_e1251, _e1252), max(-(_e572), max(_e528, -(_e528))))), 0f, 1f));
if (_e1261 > 0f) {
let _e1265 = given.uPhrase;
let _e1272 = given.uMic;
let _e1275 = (*p_5);
param_149 = _e1275;
param_150 = _e609;
param_151 = _e607;
param_152 = (1f + _e600);
param_153 = ((0.8f + (0.2f * _e1265)) * _e1261);
param_154 = ((0.0045f + (0.004f * _e1265)) + (0.005f * _e1272));
dsThread_f((&param_149), (&param_150), (&param_151), (&param_152), (&param_153), (&param_154));
}
let _e1277 = given.uPad;
let _e1280 = (*p_5)[1u];
let _e1286 = (*p_5)[1u];
let _e1288 = (*p_5)[0u];
let _e1297 = (*p_5);
param_155 = (_e1297 * vec2<f32>(60f, 260f));
let _e1299 = dsN_f((&param_155));
let _e1303 = (mix(mix(vec3<f32>(0.935f, 0.918f, 0.872f), vec3<f32>(0.95f, 0.885f, 0.78f), vec3(((_e1277 * 0.7f) * (1f - smoothstep(-0.5f, 0.5f, _e1280))))), vec3<f32>(0.76f, 0.83f, 0.86f), vec3((0.8f * smoothstep(0.1f, 0.62f, (_e1286 + (0.02f * sin((_e1288 * 5f)))))))) + vec3(((_e1299 - 0.5f) * 0.014f)));
let _e1305 = (*p_5)[0u];
let _e1307 = smoothstep(_e559, (_e558 * 0.80840003f), abs(_e1305));
let _e1310 = given.uOwn[2i];
phi_5093_ = _e1303;
if (_e1310 != 0f) {
param_156 = _e1303;
let _e1312 = (*p_5);
param_157 = _e1312;
param_158 = _e559;
let _e1313 = dsSky_f((&param_156), (&param_157), (&param_158));
phi_5093_ = _e1313;
}
let _e1315 = phi_5093_;
let _e1316 = dsC;
let _e1317 = dsT;
let _e1319 = (_e1316 + (_e1317 * _e1315));
phi_5111_ = _e1319;
if (_e525 > 0f) {
let _e1321 = (*p_5)[0u];
param_159 = vec2<f32>(((_e1321 / (_e558 * 1.88f)) + 0.5f), clamp((_e525 * 2.5f), 0f, 1f));
let _e1328 = piece_f((&param_159));
let _e1329 = (_e1328 * _e1307);
m_4 = _e1329;
let _e1335 = given.uKind[0i];
let _e1338 = m_4[3u];
let _e1342 = m_4[3u];
phi_5111_ = (mix((_e1319 * vec3<f32>(0.88f, 0.91f, 0.93f)), ((_e1329.xyz * 0.6f) + ((_e1335 * 0.3f) * (1f - _e1338))), vec3((0.1f + ((0.35f * _e1342) * smoothstep(0f, 0.1f, _e525))))) * (1f - (0.16f * exp((_e525 * -60f)))));
}
let _e1356 = phi_5111_;
phi_5110_ = _e1356;
if (_e483 > 0f) {
phi_5112_ = _e1356;
phi_5109_ = 0i;
loop {
let _e1359 = phi_5112_;
let _e1361 = phi_5109_;
local_3 = _e1359;
if (_e1361 < 4i) {
let _e1363 = f32(_e1361);
let _e1369 = (*p_5)[0u];
param_160 = vec2<f32>(((_e1369 * (1.5f + (0.5f * _e1363))) + (_e1363 * 7.3f)), _e1363);
let _e1376 = dsN_f((&param_160));
let _e1381 = (*p_5)[0u];
param_161 = vec2<f32>((_e1381 * 16f), (_e1363 * 3f));
let _e1385 = dsN_f((&param_161));
let _e1389 = (*p_5)[1u];
let _e1390 = (((mix(-0.62f, (-0.17f - (0.095f * _e1363)), _e483) + (((0.1f - (0.012f * _e1363)) * (_e1376 - 0.5f)) * 2f)) + (0.012f * (_e1385 - 0.5f))) - _e1389);
let _e1393 = given.uKind[0i];
let _e1402 = given.uDrone;
let _e1405 = (mix(_e1315, (_e1393 * (vec3<f32>(0.3f, 0.3f, 0.3f) + (_e1393 * 0.25f))), vec3((0.28f + (0.24f * _e1363)))) * (1f + (0.1f * _e1402)));
let _e1406 = (*p_5)[0u];
param_162 = vec2<f32>(((_e1406 / (_e558 * 1.88f)) + 0.5f), (0.35f + (0.2f * _e1363)));
let _e1413 = piece_f((&param_162));
let _e1426 = (*p_5);
param_163 = (_e1426 * vec2<f32>(160f, 240f));
let _e1428 = dsN_f((&param_163));
local_2 = mix(_e1359, ((mix(_e1405, mix(_e1315, _e1405, vec3<f32>(0.55f, 0.55f, 0.55f)), vec3(smoothstep(0.02f, 0.22f, _e1390))) + (((_e1413 * _e1307).xyz * 0.16f) * exp((_e1390 * -14f)))) + vec3((0.02f * (_e1428 - 0.5f)))), vec3(smoothstep((-1f / _e551), _e552, _e1390)));
continue;
} else {
break;
}
continuing {
let _e1555 = local_2;
phi_5112_ = _e1555;
phi_5109_ = (_e1361 + 1i);
}
}
let _e1559 = local_3;
phi_5110_ = _e1559;
}
let _e1439 = phi_5110_;
phi_5125_ = _e1439;
if (_e580 > 0.004f) {
let _e1443 = dsHit;
let _e1444 = dsHit;
let _e1445 = dot(_e1443, _e1444);
phi_5125_ = mix(_e1439, mix(_e598, vec3<f32>(1f, 0.97f, 0.9f), vec3<f32>(0.45f, 0.45f, 0.45f)), vec3((((_e580 * 0.5f) * exp((_e1445 * -26f))) * max(max(abs(_e1310), _e1252), max(_e1251, abs(_e528))))));
}
let _e1459 = phi_5125_;
let _e1460 = (*p_5);
q_3 = (_e1460 - _e609);
let _e1463 = q_3[1u];
let _e1468 = q_3[0u];
let _e1469 = q_3[1u];
let _e1474 = q_3[1u];
let _e1479 = q_3[0u];
return mix(_e1459, (vec3<f32>(0.13f, 0.125f, 0.14f) + vec3((0.14f * (1f - smoothstep(-0.008f, 0.004f, _e1479))))), vec3(((1f - smoothstep((-1f / _e551), _e552, max((abs((_e1468 - (0.02f * _e1469))) - (0.0065f - (0.006f * _e1463))), _e1474))) * _e1261)));
}
fn worldStand_f(p_6: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_164: f32;
var phi_5424_: f32;
let _e387 = given.uStand[0u];
param_164 = _e387;
let _e388 = rot_f((&param_164));
let _e389 = (*p_6);
(*p_6) = (_e388 * _e389);
let _e393 = given.uBend[0u];
if (_e393 > 1.5f) {
let _e395 = (6.2831855f / _e393);
let _e396 = (*p_6);
let _e397 = length(_e396);
if (_e397 > 0.00001f) {
let _e400 = (*p_6)[1u];
let _e402 = (*p_6)[0u];
phi_5424_ = atan2(_e400, _e402);
} else {
phi_5424_ = 0f;
}
let _e405 = phi_5424_;
let _e412 = abs(((_e405 - (floor((_e405 / _e395)) * _e395)) - (3.1415927f / _e393)));
(*p_6) = (vec2<f32>(cos(_e412), sin(_e412)) * _e397);
}
let _e419 = given.uBend[1u];
let _e421 = (*p_6);
let _e422 = (*p_6);
let _e427 = (*p_6);
(*p_6) = (_e427 * max(0.2f, (1f + ((0.55f * _e419) * dot(_e421, _e422)))));
let _e431 = given.uBend[2u];
let _e434 = (*p_6)[1u];
let _e437 = given.uTime;
let _e441 = (*p_6)[1u];
let _e449 = (*p_6)[0u];
let _e454 = (*p_6)[0u];
let _e463 = (*p_6);
(*p_6) = (_e463 + (vec2<f32>((sin(((_e434 * 9f) + (_e437 * 0.53f))) + (0.6f * sin(((_e441 * 21f) - (_e437 * 0.71f))))), (sin(((_e449 * 8f) - (_e437 * 0.47f))) + (0.6f * sin(((_e454 * 19f) + (_e437 * 0.67f)))))) * (0.02f * _e431)));
let _e465 = (*p_6);
let _e468 = given.uStand[3u];
let _e472 = given.uStand;
return ((_e465 / vec2(_e468)) + _e472.yz);
}
fn main_1() {
var param_165: vec2<f32>;
var param_166: vec2<f32>;
var param_167: vec3<f32>;
var param_168: vec2<f32>;
var param_169: vec3<f32>;
var param_170: f32;
var param_171: vec3<f32>;
var param_172: vec2<f32>;
var phi_5040_: vec2<f32>;
var phi_5041_: vec3<f32>;
dsC = vec3<f32>(0f, 0f, 0f);
dsT = vec3<f32>(1f, 1f, 1f);
dsHit = vec2<f32>(9f, 9f);
dsG = 0f;
let _e392 = gl_FragCoord_1[0u];
let _e395 = given.uRes[1u];
let _e397 = gl_FragCoord_1[1u];
let _e399 = gl_FragCoord_1;
let _e404 = vec4<f32>(_e392, (_e395 - _e397), _e399.z, _e399.w).xy;
let _e406 = given.uRes;
let _e410 = ((_e404 - (_e406 * 0.5f)) / vec2(_e395));
let _e412 = given.uSize;
let _e415 = (_e410 / vec2((0.5f + _e412)));
let _e417 = given.uWorld;
let _e418 = (_e417 > 0.5f);
phi_5040_ = _e415;
if _e418 {
param_165 = _e415;
let _e419 = worldStand_f((&param_165));
phi_5040_ = _e419;
}
let _e421 = phi_5040_;
param_166 = _e421;
let _e422 = render_f((&param_166));
let _e423 = max(_e422, vec3<f32>(0f, 0f, 0f));
phi_5041_ = _e423;
if _e418 {
param_167 = _e423;
param_168 = _e410;
let _e424 = worldColour_f((&param_167), (&param_168));
phi_5041_ = _e424;
}
let _e426 = phi_5041_;
param_169 = _e426;
let _e428 = given.uHue;
param_170 = _e428;
let _e429 = hueShift_f((&param_169), (&param_170));
param_171 = _e429;
let _e430 = grade_f((&param_171));
let _e432 = given.uTime;
param_172 = (_e404 + vec2((fract(_e432) * 91.7f)));
let _e437 = hash21_f((&param_172));
let _e442 = clamp((_e430 + vec3(((_e437 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e442.x, _e442.y, _e442.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
