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
var<private> bmN: f32;
var<private> bmDim: f32;
var<private> bmKB: vec3<f32>;
var<private> bmAmp: f32;
var<private> bmF: f32;
@group(0) @binding(0)
var<storage> given: U;
@group(0) @binding(1)
var uMapT: texture_2d<f32>;
@group(0) @binding(2)
var uMapS: sampler;
var<private> bmPx: f32;
var<private> bmK: vec3<f32>;
var<private> bmXs: vec3<f32>;
var<private> bmXc: vec3<f32>;
var<private> bmYs: vec3<f32>;
var<private> bmYc: vec3<f32>;
var<private> bmUs: vec3<f32>;
var<private> bmUc: vec3<f32>;
var<private> bmVs: vec3<f32>;
var<private> bmVc: vec3<f32>;
var<private> bmTip: vec2<f32>;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> bmLv: vec4<f32>;
var<private> bmZs: vec3<f32>;
var<private> bmZc: vec3<f32>;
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
var phi_5767_: bool;
let _e388 = given.uCalm;
let _e389 = (_e388 <= 0f);
phi_5767_ = _e389;
if _e389 {
let _e391 = given.uPull;
phi_5767_ = (_e391 <= 0f);
}
let _e394 = phi_5767_;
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
var phi_6306_: f32;
var phi_6307_: vec3<f32>;
var phi_6308_: f32;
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
phi_6306_ = _e408;
if (_e411 > 0f) {
let _e413 = (*c_5);
(*c_5) = max((_e413 + vec3((_e411 * (1f - (2f * min(_e408, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e421 = (*c_5);
param_3 = _e421;
let _e422 = worldLight_f((&param_3));
phi_6306_ = _e422;
}
let _e424 = phi_6306_;
let _e426 = given.uToned;
if (_e426 > 0f) {
let _e428 = clamp(_e424, 0f, 1f);
if (_e428 < 0.5f) {
let _e432 = given.uTones[0i];
let _e435 = given.uTones[1i];
phi_6307_ = mix(_e432, _e435, vec3(smoothstep(0f, 0.5f, _e428)));
} else {
let _e441 = given.uTones[1i];
let _e444 = given.uTones[2i];
phi_6307_ = mix(_e441, _e444, vec3(smoothstep(0.5f, 1f, _e428)));
}
let _e449 = phi_6307_;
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
phi_6308_ = mix(1f, (1f - _e474), -(_e476));
} else {
phi_6308_ = mix(1f, _e474, _e476);
}
let _e483 = phi_6308_;
let _e484 = (*c_5);
let _e486 = given.uMist;
(*c_5) = mix(_e484, _e486.xyz, vec3(clamp((_e469 * mix(1f, (1.4f * _e483), abs(_e476))), 0f, 1f)));
}
let _e495 = (*c_5);
let _e497 = given.uEdge;
let _e498 = (*p_1);
return (_e495 * (1f - (_e497 * smoothstep(0.3f, 1.05f, length((_e498 * vec2<f32>(0.8f, 1.1f)))))));
}
fn screenOf_f(light: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e384 = (*light);
(*light) = max(_e384, vec3<f32>(0f, 0f, 0f));
let _e386 = (*light);
let _e387 = (*light);
let _e391 = (*light);
(*light) = ((_e386 * (vec3<f32>(1f, 1f, 1f) + (_e387 * 0.18f))) / (vec3<f32>(1f, 1f, 1f) + _e391));
let _e394 = (*light);
return pow(_e394, vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn bmLay_f(was: ptr<function, vec3<f32>>, ground: ptr<function, vec3<f32>>, light_1: ptr<function, vec3<f32>>, deep: ptr<function, f32>) -> vec3<f32> {
var phi_5940_: vec3<f32>;
let _e388 = (*light_1)[0u];
let _e390 = (*light_1)[1u];
let _e392 = (*light_1)[2u];
let _e394 = max(_e388, max(_e390, _e392));
let _e395 = (*ground);
let _e396 = (*deep);
let _e399 = (*light_1);
let _e405 = (*deep);
let _e412 = (*was);
let _e415 = given.uOwn[3i];
if (_e415 > 0f) {
phi_5940_ = (_e395 * exp((((vec3<f32>(1.08f, 1.08f, 1.08f) - (_e399 / vec3((_e394 + 0.0001f)))) * (-(_e396) * _e394)) - vec3(((0.25f * _e405) * _e394)))));
} else {
let _e417 = (*ground);
let _e421 = (*light_1);
phi_5940_ = ((_e417 * exp((-0.5f * _e394))) + _e421);
}
let _e424 = phi_5940_;
return mix(_e412, _e424, vec3(abs(_e415)));
}
fn bmDn_f(x: ptr<function, f32>) -> f32 {
let _e384 = (*x);
return max(-(_e384), 0f);
}
fn bmUp_f(x_1: ptr<function, f32>) -> f32 {
let _e384 = (*x_1);
return max(_e384, 0f);
}
fn noise_f(p_2: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_5: vec2<f32>;
var param_6: vec2<f32>;
var param_7: vec2<f32>;
var param_8: vec2<f32>;
let _e389 = (*p_2);
let _e390 = floor(_e389);
let _e391 = (*p_2);
let _e392 = fract(_e391);
f = ((_e392 * _e392) * (vec2<f32>(3f, 3f) - (_e392 * 2f)));
param_5 = _e390;
let _e397 = hash21_f((&param_5));
param_6 = (_e390 + vec2<f32>(1f, 0f));
let _e399 = hash21_f((&param_6));
let _e401 = f[0u];
param_7 = (_e390 + vec2<f32>(0f, 1f));
let _e404 = hash21_f((&param_7));
param_8 = (_e390 + vec2<f32>(1f, 1f));
let _e406 = hash21_f((&param_8));
let _e407 = f[0u];
let _e410 = f[1u];
return mix(mix(_e397, _e399, _e401), mix(_e404, _e406, _e407), _e410);
}
fn bmGround_f(p_3: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_9: vec2<f32>;
var param_10: vec2<f32>;
var param_11: f32;
var param_12: f32;
let _e388 = (*p_3);
param_9 = ((_e388 * 3f) + vec2<f32>(9f, 9f));
let _e391 = noise_f((&param_9));
let _e392 = (*p_3);
param_10 = floor((_e392 * 420f));
let _e395 = hash21_f((&param_10));
let _e398 = given.uKind[0i];
let _e402 = given.uKind[1i];
let _e408 = given.uOwn[3i];
param_11 = _e408;
let _e409 = bmUp_f((&param_11));
let _e411 = (*p_3)[1u];
let _e414 = (*p_3);
let _e415 = (*p_3);
param_12 = _e408;
let _e427 = bmDn_f((&param_12));
let _e428 = (*p_3)[1u];
return ((mix(vec3<f32>(1.22f, 1.17f, 1.06f), (normalize((vec3<f32>(0.35f, 0.35f, 0.35f) + _e402)) * 1.9f), vec3<f32>(0.25f, 0.25f, 0.25f)) * (_e409 * ((((1.15f + (0.5f * _e411)) - (0.4f * dot(_e414, _e415))) + (0.25f * _e391)) + (0.1f * _e395)))) + ((mix((_e398 * _e398), (_e402 * _e402), vec3(smoothstep(-0.55f, 0.5f, (_e428 + (0.35f * (_e391 - 0.5f)))))) * _e427) * ((0.45f + (0.3f * _e391)) + (0.08f * _e395))));
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_420_: bool;
var phi_427_: bool;
var phi_434_: bool;
let _e385 = (*uv)[0u];
let _e386 = (_e385 < 0f);
phi_420_ = _e386;
if !(_e386) {
let _e388 = (*uv)[0u];
phi_420_ = (_e388 > 1f);
}
let _e391 = phi_420_;
phi_427_ = _e391;
if !(_e391) {
let _e394 = (*uv)[1u];
phi_427_ = (_e394 < 0f);
}
let _e397 = phi_427_;
phi_434_ = _e397;
if !(_e397) {
let _e400 = (*uv)[1u];
phi_434_ = (_e400 > 1f);
}
let _e403 = phi_434_;
if _e403 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e404 = (*uv);
let _e405 = textureSample(uMapT, uMapS, _e404);
return _e405;
}
fn kindColour_f(k: ptr<function, f32>) -> vec3<f32> {
let _e384 = (*k);
(*k) = clamp(_e384, 0f, 4f);
let _e386 = (*k);
let _e388 = i32(floor(_e386));
let _e391 = given.uKind[_e388];
let _e396 = given.uKind[min((_e388 + 1i), 4i)];
let _e397 = (*k);
return mix(_e391, _e396, vec3(fract(_e397)));
}
fn band_f(x_2: ptr<function, f32>) -> f32 {
let _e384 = (*x_2);
let _e386 = (clamp(_e384, 0f, 1f) * 15f);
let _e388 = i32(floor(_e386));
let _e391 = given.uBands[_e388];
let _e396 = given.uBands[min((_e388 + 1i), 15i)];
return mix(_e391, _e396, fract(_e386));
}
fn bmOf_f(k_1: ptr<function, f32>) -> f32 {
let _e385 = bmLv[3u];
let _e386 = (*k_1);
let _e389 = bmLv[2u];
let _e391 = (*k_1);
let _e394 = bmLv[1u];
let _e396 = (*k_1);
let _e399 = bmLv[0u];
return ((((((_e385 * _e386) + _e389) * _e391) + _e394) * _e396) + _e399);
}
fn bmPlace_f(t: ptr<function, f32>) -> f32 {
var param_13: f32;
var param_14: f32;
let _e388 = given.uOwn[4i];
if (_e388 != 0f) {
let _e390 = (*t);
param_13 = _e388;
let _e392 = bmDn_f((&param_13));
let _e398 = (*t);
param_14 = _e388;
let _e403 = bmUp_f((&param_14));
return mix(clamp((1.5f + ((1.9f * _e390) / (1f + (1.6f * _e392)))), 0f, 3f), (1.5f - (1.5f * cos((_e398 * 2.335f)))), _e403);
}
let _e405 = (*t);
return clamp((1.5f + (1.9f * _e405)), 0f, 3f);
}
fn bmTail_f(t_1: ptr<function, f32>, s: ptr<function, f32>) -> f32 {
var param_15: f32;
let _e387 = given.uTime;
let _e388 = (*s);
let _e390 = (*t_1);
let _e392 = fract(((_e387 / _e388) - _e390));
let _e401 = given.uOwn[7i];
param_15 = _e401;
let _e402 = bmDn_f((&param_15));
return mix(1f, (0.02f + ((3.2f * exp((-5f * _e392))) * smoothstep(0f, 0.02f, _e392))), _e402);
}
fn bmSheen_f(d: ptr<function, vec2<f32>>, v: ptr<function, f32>) -> f32 {
let _e385 = (*d);
let _e387 = (*d);
let _e390 = (dot(_e385, vec2<f32>(0.6f, 0.8f)) / (length(_e387) + 0.00001f));
let _e391 = (_e390 * _e390);
let _e395 = (*v);
return ((0.12f + ((2.6f * _e391) * _e391)) * (1f + (0.7f * _e395)));
}
fn bmLine_f(f_1: ptr<function, f32>, g: ptr<function, f32>, w: ptr<function, f32>) -> f32 {
let _e386 = (*g);
let _e387 = (*w);
let _e389 = max((_e386 * _e387), 0.0001f);
let _e390 = (*f_1);
let _e391 = (_e390 / _e389);
let _e395 = max((1f - ((0.11f * _e391) * _e391)), 0f);
let _e399 = (*w);
let _e401 = (*g);
return mix(((((_e395 * _e395) * _e395) * 0.36f) / _e399), _e401, clamp(((3.8f * _e389) - 0.6f), 0f, 1f));
}
fn bmFall_f(a: ptr<function, f32>, b: ptr<function, f32>, x_3: ptr<function, f32>) -> f32 {
let _e386 = (*a);
let _e387 = (*b);
let _e388 = (*x_3);
return (1f - smoothstep(_e386, _e387, _e388));
}
fn bmCross_f(a_1: ptr<function, vec2<f32>>, b_1: ptr<function, vec2<f32>>) -> f32 {
let _e386 = (*a_1)[0u];
let _e388 = (*b_1)[1u];
let _e391 = (*a_1)[1u];
let _e393 = (*b_1)[0u];
return ((_e386 * _e388) - (_e391 * _e393));
}
fn bmHere_f(u: ptr<function, f32>, dt: ptr<function, f32>, q_1: ptr<function, vec2<f32>>, E: ptr<function, vec2<f32>>, B: ptr<function, vec2<f32>>, W: ptr<function, vec2<f32>>, D: ptr<function, vec2<f32>>, F: ptr<function, vec2<f32>>, ps: ptr<function, vec2<f32>>, pv: ptr<function, vec2<f32>>, v_1: ptr<function, f32>, lps: ptr<function, f32>, det: ptr<function, f32>, ev: ptr<function, f32>) -> f32 {
var param_16: vec2<f32>;
var param_17: vec2<f32>;
var param_18: f32;
var param_19: f32;
var param_20: f32;
let _e402 = (*u);
let _e404 = (*u);
let _e406 = ((4f * _e402) * (1f - _e404));
let _e407 = (*u);
let _e409 = (4f - (8f * _e407));
let _e410 = (*W);
let _e411 = (*u);
let _e412 = (*D);
let _e415 = (*F);
(*pv) = ((_e410 + (_e412 * _e411)) + (_e415 * _e406));
let _e418 = (*q_1);
let _e419 = (*u);
let _e420 = (*E);
let _e423 = (*B);
let _e426 = (*pv);
let _e428 = (*pv);
let _e429 = (*pv);
(*v_1) = (dot(((_e418 - (_e420 * _e419)) - (_e423 * _e406)), _e426) / max(dot(_e428, _e429), 0.000000001f));
let _e433 = (*E);
(*ps) = _e433;
(*det) = 1f;
(*lps) = 1f;
(*ev) = 0f;
let _e434 = (*v_1);
if (abs(_e434) > 1.5f) {
return 0f;
}
let _e437 = (*E);
let _e438 = (*B);
let _e441 = (*v_1);
let _e442 = (*D);
let _e443 = (*F);
let _e448 = (*dt);
(*ps) = (((_e437 + (_e438 * _e409)) + ((_e442 + (_e443 * _e409)) * _e441)) / vec2(_e448));
let _e451 = (*ps);
(*lps) = length(_e451);
let _e453 = (*ps);
param_16 = _e453;
let _e454 = (*pv);
param_17 = _e454;
let _e455 = bmCross_f((&param_16), (&param_17));
let _e457 = bmPx;
let _e459 = (*lps);
(*det) = max(abs(_e455), (((0.25f * _e457) * _e459) + 0.00001f));
let _e463 = bmPx;
let _e465 = (*lps);
let _e467 = (*det);
(*ev) = min((((0.8f * _e463) * _e465) / _e467), 0.5f);
let _e470 = (*ev);
let _e472 = (*ev);
let _e474 = (*v_1);
param_18 = (1f - _e470);
param_19 = (1f + _e472);
param_20 = abs(_e474);
let _e476 = bmFall_f((&param_18), (&param_19), (&param_20));
return _e476;
}
fn bmOff_f(u_1: ptr<function, f32>, q_2: ptr<function, vec2<f32>>, E_1: ptr<function, vec2<f32>>, B_1: ptr<function, vec2<f32>>, W_1: ptr<function, vec2<f32>>, D_1: ptr<function, vec2<f32>>, F_1: ptr<function, vec2<f32>>) -> f32 {
var param_21: vec2<f32>;
var param_22: vec2<f32>;
let _e392 = (*u_1);
let _e394 = (*u_1);
let _e396 = ((4f * _e392) * (1f - _e394));
let _e397 = (*q_2);
let _e398 = (*u_1);
let _e399 = (*E_1);
let _e402 = (*B_1);
let _e405 = (*W_1);
let _e406 = (*u_1);
let _e407 = (*D_1);
let _e410 = (*F_1);
param_21 = ((_e397 - (_e399 * _e398)) - (_e402 * _e396));
param_22 = ((_e405 + (_e407 * _e406)) + (_e410 * _e396));
let _e413 = bmCross_f((&param_21), (&param_22));
return _e413;
}
fn bmRoots_f(u0_: ptr<function, f32>, du: ptr<function, f32>, q_3: ptr<function, vec2<f32>>, E_2: ptr<function, vec2<f32>>, B_2: ptr<function, vec2<f32>>, W_2: ptr<function, vec2<f32>>, D_2: ptr<function, vec2<f32>>, F_2: ptr<function, vec2<f32>>, fold: ptr<function, f32>) -> vec2<f32> {
var param_23: f32;
var param_24: vec2<f32>;
var param_25: vec2<f32>;
var param_26: vec2<f32>;
var param_27: vec2<f32>;
var param_28: vec2<f32>;
var param_29: vec2<f32>;
var param_30: f32;
var param_31: vec2<f32>;
var param_32: vec2<f32>;
var param_33: vec2<f32>;
var param_34: vec2<f32>;
var param_35: vec2<f32>;
var param_36: vec2<f32>;
var param_37: f32;
var param_38: vec2<f32>;
var param_39: vec2<f32>;
var param_40: vec2<f32>;
var param_41: vec2<f32>;
var param_42: vec2<f32>;
var param_43: vec2<f32>;
var phi_5937_: f32;
var phi_5938_: f32;
var phi_5939_: f32;
let _e413 = (*u0_);
param_23 = _e413;
let _e414 = (*q_3);
param_24 = _e414;
let _e415 = (*E_2);
param_25 = _e415;
let _e416 = (*B_2);
param_26 = _e416;
let _e417 = (*W_2);
param_27 = _e417;
let _e418 = (*D_2);
param_28 = _e418;
let _e419 = (*F_2);
param_29 = _e419;
let _e420 = bmOff_f((&param_23), (&param_24), (&param_25), (&param_26), (&param_27), (&param_28), (&param_29));
let _e421 = (*u0_);
let _e422 = (*du);
param_30 = (_e421 + (0.5f * _e422));
let _e425 = (*q_3);
param_31 = _e425;
let _e426 = (*E_2);
param_32 = _e426;
let _e427 = (*B_2);
param_33 = _e427;
let _e428 = (*W_2);
param_34 = _e428;
let _e429 = (*D_2);
param_35 = _e429;
let _e430 = (*F_2);
param_36 = _e430;
let _e431 = bmOff_f((&param_30), (&param_31), (&param_32), (&param_33), (&param_34), (&param_35), (&param_36));
let _e432 = (*u0_);
let _e433 = (*du);
param_37 = (_e432 + _e433);
let _e435 = (*q_3);
param_38 = _e435;
let _e436 = (*E_2);
param_39 = _e436;
let _e437 = (*B_2);
param_40 = _e437;
let _e438 = (*W_2);
param_41 = _e438;
let _e439 = (*D_2);
param_42 = _e439;
let _e440 = (*F_2);
param_43 = _e440;
let _e441 = bmOff_f((&param_37), (&param_38), (&param_39), (&param_40), (&param_41), (&param_42), (&param_43));
let _e444 = (4f * _e431);
let _e445 = ((2f * (_e420 + _e441)) - _e444);
let _e448 = ((_e444 - (3f * _e420)) - _e441);
let _e450 = (4f * _e445);
let _e452 = ((_e448 * _e448) - (_e450 * _e420));
(*fold) = 0f;
if (_e452 < 0f) {
return vec2<f32>(-1f, -1f);
}
let _e454 = bmPx;
let _e456 = (*du);
let _e459 = (*D_2);
let _e461 = (*W_2);
let _e462 = (*u0_);
let _e463 = (*D_2);
(*fold) = clamp((_e452 / (((1.3f * _e454) * length(((_e459 * ((2f * _e456) * _e448)) - ((_e461 + (_e463 * _e462)) * _e450)))) + 0.000000000001f)), 0f, 1f);
if (_e448 < 0f) {
phi_5937_ = -(sqrt(_e452));
} else {
phi_5937_ = sqrt(_e452);
}
let _e478 = phi_5937_;
let _e480 = (-0.5f * (_e448 + _e478));
if (abs(_e480) > 0.000000000001f) {
phi_5938_ = (_e420 / _e480);
} else {
phi_5938_ = -1f;
}
let _e485 = phi_5938_;
if (abs(_e445) > 0.000000000001f) {
phi_5939_ = (_e480 / _e445);
} else {
phi_5939_ = -1f;
}
let _e490 = phi_5939_;
let _e491 = vec2<f32>(_e485, _e490);
let _e492 = (*u0_);
let _e493 = (*du);
return mix(vec2<f32>(-1f, -1f), (vec2(_e492) + (_e491 * _e493)), (select(vec2<f32>(0f, 0f), vec2<f32>(1f, 1f), (_e491 >= vec2<f32>(0f, 0f))) * select(vec2<f32>(0f, 0f), vec2<f32>(1f, 1f), (_e491 < vec2<f32>(1f, 1f)))));
}
fn bmHalves_f(W_3: ptr<function, vec2<f32>>, W1_: ptr<function, vec2<f32>>, k_2: ptr<function, f32>) -> f32 {
let _e386 = (*W_3);
let _e387 = (*W1_);
let _e389 = (*k_2);
let _e390 = (*W_3);
let _e391 = (*W_3);
let _e393 = (*W1_);
let _e394 = (*W1_);
return select(1f, 0.5f, (dot(_e386, _e387) < (_e389 * max(dot(_e390, _e391), dot(_e393, _e394)))));
}
fn bmTurn_f(t_2: ptr<function, f32>, seconds: ptr<function, f32>) -> f32 {
let _e385 = (*t_2);
let _e386 = (*seconds);
return (6.2831855f * fract((_e385 / _e386)));
}
fn bmSeen_f(s_1: ptr<function, vec3<f32>>, c_6: ptr<function, vec3<f32>>, t_3: ptr<function, f32>, C: ptr<function, vec2<f32>>, H: ptr<function, vec2<f32>>, z: ptr<function, f32>) {
var param_44: f32;
var param_45: f32;
let _e391 = bmZs;
let _e392 = (*s_1);
let _e394 = bmZc;
let _e395 = (*c_6);
(*z) = (dot(_e391, _e392) + dot(_e394, _e395));
let _e398 = (*z);
let _e400 = (1f - (_e398 * 0.35714287f));
let _e401 = (*t_3);
let _e404 = bmXs;
let _e406 = (*s_1);
let _e409 = bmXc;
let _e411 = (*c_6);
let _e415 = (*t_3);
let _e419 = given.uOwn[4i];
let _e423 = bmYs;
let _e424 = (*s_1);
let _e427 = bmYc;
let _e428 = (*c_6);
(*C) = (vec2<f32>((0.7f * _e401), 0f) + (vec2<f32>((dot(_e404.yz, _e406.yz) + dot(_e409.yz, _e411.yz)), ((((0.1f * _e415) * (1f - abs(_e419))) + dot(_e423, _e424)) + dot(_e427, _e428))) * _e400));
let _e434 = bmTip;
let _e435 = bmUs;
let _e437 = (*s_1);
let _e440 = bmUc;
let _e442 = (*c_6);
let _e446 = bmVs;
let _e447 = (*s_1);
let _e449 = bmVc;
let _e450 = (*c_6);
let _e456 = (*t_3);
param_44 = _e456;
let _e457 = bmPlace_f((&param_44));
param_45 = _e457;
let _e458 = bmOf_f((&param_45));
(*H) = (((_e434 + vec2<f32>((dot(_e435.yz, _e437.yz) + dot(_e440.yz, _e442.yz)), (dot(_e446, _e447) + dot(_e449, _e450)))) * _e400) * (1f + (0.8f * _e458)));
return;
}
fn bmEx_f(x_4: ptr<function, f32>) -> f32 {
var phi_5936_: f32;
let _e384 = (*x_4);
if (_e384 == 0f) {
phi_5936_ = 1f;
} else {
let _e386 = (*x_4);
phi_5936_ = exp2(_e386);
}
let _e389 = phi_5936_;
return _e389;
}
fn bmArm_f(a_2: ptr<function, f32>) -> vec2<f32> {
let _e384 = (*a_2);
let _e386 = (*a_2);
return vec2<f32>(cos(_e384), sin(_e386));
}
fn bmSwing_f(T: ptr<function, f32>) {
var d1_: vec3<f32>;
var d2_: vec2<f32>;
var p1_: vec2<f32>;
var param_46: f32;
var param_47: f32;
var param_48: f32;
var p2_: vec2<f32>;
var param_49: f32;
var param_50: f32;
var param_51: f32;
var p3_: vec2<f32>;
var param_52: f32;
var param_53: f32;
var param_54: f32;
var a_3: vec2<f32>;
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
var q1_: vec2<f32>;
let _e418 = given.uPad;
let _e420 = given.uDrone;
let _e423 = given.uTexture;
let _e426 = given.uPhrase;
let _e428 = vec3<f32>((_e418 - _e420), (_e423 - _e418), (_e426 - _e423));
d1_ = _e428;
d2_ = (_e428.yz - _e428.xy);
let _e433 = d2_[1u];
let _e435 = d2_[0u];
let _e436 = (_e433 - _e435);
let _e439 = d1_[0u];
let _e440 = d2_[0u];
let _e445 = d2_[0u];
bmLv = vec4<f32>(_e420, ((_e439 - (0.5f * _e440)) + (_e436 * 0.33333334f)), ((0.5f * _e445) - (_e436 * 0.5f)), (_e436 * 0.16666667f));
let _e450 = (*T);
param_46 = _e450;
param_47 = 127f;
let _e451 = bmTurn_f((&param_46), (&param_47));
param_48 = _e451;
let _e452 = bmArm_f((&param_48));
p1_ = _e452;
let _e453 = (*T);
param_49 = _e453;
param_50 = 139f;
let _e454 = bmTurn_f((&param_49), (&param_50));
param_51 = _e454;
let _e455 = bmArm_f((&param_51));
p2_ = _e455;
let _e456 = (*T);
param_52 = _e456;
param_53 = 179f;
let _e457 = bmTurn_f((&param_52), (&param_53));
param_54 = _e457;
let _e458 = bmArm_f((&param_54));
p3_ = _e458;
let _e459 = (*T);
param_55 = _e459;
param_56 = 311f;
let _e460 = bmTurn_f((&param_55), (&param_56));
let _e461 = (*T);
let _e464 = given.uOwn[7i];
param_57 = _e464;
let _e465 = bmUp_f((&param_57));
param_58 = (_e461 * _e465);
param_59 = 53f;
let _e467 = bmTurn_f((&param_58), (&param_59));
param_60 = (_e460 + _e467);
let _e469 = bmArm_f((&param_60));
a_3 = _e469;
if (_e464 > 0f) {
let _e471 = (*T);
param_61 = _e471;
param_62 = 127f;
let _e472 = bmTurn_f((&param_61), (&param_62));
let _e473 = (*T);
param_63 = (_e473 * _e464);
param_64 = 41f;
let _e475 = bmTurn_f((&param_63), (&param_64));
param_65 = (_e472 + _e475);
let _e477 = bmArm_f((&param_65));
p1_ = _e477;
}
let _e479 = given.uCue;
let _e482 = ((4f * _e479) * (1f - _e479));
let _e484 = given.uSpace;
let _e488 = given.uLevel;
let _e495 = given.uOwn[1i];
param_66 = (_e495 * select(3.2f, 1.1f, (_e495 > 0f)));
let _e499 = bmEx_f((&param_66));
let _e501 = (*T);
param_67 = _e501;
param_68 = 11f;
let _e502 = bmTurn_f((&param_67), (&param_68));
let _e507 = given.uLow;
let _e514 = given.uOwn[0i];
param_69 = _e514;
let _e515 = bmDn_f((&param_69));
let _e518 = bmAmp;
let _e519 = (((0.07f + (0.02f * _e484)) + (0.17f * _e515)) * _e518);
let _e520 = bmAmp;
let _e522 = ((((0.085f + (0.02f * _e488)) + (0.065f * _e482)) * _e499) * mix(1f, _e520, 0.6f));
let _e523 = bmAmp;
param_70 = _e514;
let _e524 = bmDn_f((&param_70));
let _e528 = bmF;
param_71 = _e514;
let _e529 = bmUp_f((&param_71));
let _e533 = ((((0.2f + (0.01f * sin(_e502))) + (0.01f * _e507)) + (0.015f * _e482)) * ((_e523 * (1f - (0.9f * _e524))) / mix(1f, _e528, (0.8f * _e529))));
let _e535 = p1_[0u];
let _e538 = p1_[1u];
let _e541 = p1_[1u];
let _e543 = p1_[0u];
q1_ = ((vec2<f32>(((0.62f * _e535) - (0.78f * _e538)), ((0.62f * _e541) + (0.78f * _e543))) * _e533) * 0.8f);
let _e550 = p2_[0u];
let _e552 = p1_[0u];
bmXs = vec3<f32>(0f, (0.03f * _e550), (_e533 * _e552));
let _e556 = p2_[1u];
let _e558 = p1_[1u];
bmXc = vec3<f32>(0f, (0.03f * _e556), (_e533 * _e558));
let _e561 = p2_[0u];
let _e564 = p3_[0u];
let _e568 = p1_[1u];
bmYs = vec3<f32>((0.1f * _e561), (_e519 * _e564), ((_e533 * -1.15f) * _e568));
let _e571 = p2_[1u];
let _e574 = p3_[1u];
let _e577 = p1_[0u];
bmYc = vec3<f32>((0.1f * _e571), (_e519 * _e574), ((_e533 * 1.15f) * _e577));
let _e580 = p3_[0u];
let _e583 = q1_[0u];
bmZs = vec3<f32>((0.16f * _e580), 0.14f, _e583);
let _e585 = p3_[1u];
let _e588 = q1_[1u];
bmZc = vec3<f32>((0.16f * _e585), 0f, _e588);
let _e590 = p2_[0u];
let _e592 = p3_[0u];
bmUs = (vec3<f32>(0f, (0.3f * _e590), (0.3f * _e592)) * _e522);
let _e596 = p2_[1u];
let _e598 = p3_[1u];
bmUc = (vec3<f32>(0f, (0.3f * _e596), (0.3f * _e598)) * _e522);
let _e602 = bmYs;
let _e604 = a_3[0u];
let _e607 = a_3[1u];
let _e608 = bmZs;
bmYs = ((_e602 * _e604) - (_e608 * _e607));
let _e611 = a_3[1u];
let _e613 = a_3[0u];
let _e614 = bmZs;
bmZs = ((_e602 * _e611) + (_e614 * _e613));
let _e617 = bmYc;
let _e618 = a_3[0u];
let _e620 = a_3[1u];
let _e621 = bmZc;
bmYc = ((_e617 * _e618) - (_e621 * _e620));
let _e624 = a_3[1u];
let _e626 = a_3[0u];
let _e627 = bmZc;
bmZc = ((_e617 * _e624) + (_e627 * _e626));
let _e630 = a_3[0u];
let _e632 = p1_[0u];
let _e634 = a_3[0u];
let _e636 = p3_[0u];
let _e638 = a_3[1u];
let _e641 = p2_[0u];
bmVs = (vec3<f32>(((_e630 * 0.5f) * _e632), ((_e634 * 0.55f) * _e636), ((_e638 * -0.7f) * _e641)) * _e522);
let _e645 = a_3[0u];
let _e647 = p1_[1u];
let _e649 = a_3[0u];
let _e651 = p3_[1u];
let _e653 = a_3[1u];
let _e656 = p2_[1u];
bmVc = (vec3<f32>(((_e645 * 0.5f) * _e647), ((_e649 * 0.55f) * _e651), ((_e653 * -0.7f) * _e656)) * _e522);
let _e660 = a_3[0u];
let _e662 = a_3[1u];
bmTip = (vec2<f32>(0.15f, ((0.75f * _e660) - (0.3f * _e662))) * _e522);
return;
}
fn bmEye_f(p_4: ptr<function, vec2<f32>>) -> vec2<f32> {
let _e386 = given.uOwn[6i];
if (_e386 > 0f) {
let _e390 = (*p_4)[1u];
let _e395 = (1f / max((1f - ((1.7f * _e386) * (_e390 - 0.05f))), 0.2f));
let _e397 = (*p_4)[0u];
let _e398 = (*p_4)[1u];
(*p_4) = (vec2<f32>(_e397, (_e398 * (1f + (0.5f * _e386)))) * _e395);
let _e404 = bmPx;
bmPx = (_e404 * _e395);
}
if (_e386 < 0f) {
let _e407 = -(_e386);
let _e408 = mix(-1f, -0.2f, _e407);
let _e410 = (*p_4)[1u];
let _e411 = (_e408 - _e410);
if (_e411 > 0f) {
let _e417 = given.uTime;
let _e421 = (*p_4)[0u];
(*p_4)[1u] = (_e408 + (_e411 * (1f + (0.2f * sin(((((34f * _e411) / (0.4f + _e411)) - (_e417 * 0.7f)) + (3f * _e421)))))));
let _e437 = (*p_4)[0u];
(*p_4)[0u] = (_e437 + ((_e411 * 0.035f) * sin((((90f * _e411) / (0.5f + _e411)) + (_e417 * 0.9f)))));
bmDim = ((1f - (0.5f * smoothstep(0f, 0.012f, _e411))) - ((0.9f * _e411) * _e407));
}
let _e446 = (*p_4)[1u];
(*p_4)[1u] = (_e446 - (_e386 * -0.14f));
}
let _e448 = (*p_4);
return _e448;
}
fn rot_f(a_4: ptr<function, f32>) -> mat2x2<f32> {
let _e384 = (*a_4);
let _e385 = cos(_e384);
let _e386 = (*a_4);
let _e387 = sin(_e386);
return mat2x2<f32>(vec2<f32>(_e385, -(_e387)), vec2<f32>(_e387, _e385));
}
fn bmTrace_f(p_5: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_72: f32;
var param_73: f32;
var param_74: f32;
var param_75: f32;
var param_76: vec2<f32>;
var param_77: f32;
var param_78: f32;
var here: vec2<f32>;
var param_79: f32;
var param_80: f32;
var param_81: vec3<f32>;
var param_82: vec3<f32>;
var param_83: f32;
var param_84: vec2<f32>;
var param_85: vec2<f32>;
var param_86: f32;
var param_87: vec3<f32>;
var param_88: vec3<f32>;
var param_89: f32;
var param_90: vec2<f32>;
var param_91: vec2<f32>;
var param_92: f32;
var param_93: vec3<f32>;
var param_94: vec3<f32>;
var param_95: f32;
var param_96: vec2<f32>;
var param_97: vec2<f32>;
var param_98: f32;
var param_99: f32;
var param_100: f32;
var param_101: f32;
var param_102: f32;
var param_103: f32;
var col: vec3<f32>;
var param_104: vec3<f32>;
var param_105: vec3<f32>;
var param_106: f32;
var param_107: vec2<f32>;
var param_108: vec2<f32>;
var param_109: f32;
var param_110: vec3<f32>;
var param_111: vec3<f32>;
var param_112: f32;
var param_113: vec2<f32>;
var param_114: vec2<f32>;
var param_115: f32;
var param_116: vec2<f32>;
var param_117: vec2<f32>;
var param_118: f32;
var r_1: vec2<f32>;
var param_119: f32;
var param_120: f32;
var param_121: vec2<f32>;
var param_122: vec2<f32>;
var param_123: vec2<f32>;
var param_124: vec2<f32>;
var param_125: vec2<f32>;
var param_126: vec2<f32>;
var param_127: f32;
var param_128: f32;
var param_129: f32;
var param_130: vec2<f32>;
var param_131: vec2<f32>;
var param_132: vec2<f32>;
var param_133: vec2<f32>;
var param_134: vec2<f32>;
var param_135: vec2<f32>;
var param_136: vec2<f32>;
var param_137: vec2<f32>;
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
var param_151: vec2<f32>;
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
var param_162: vec2<f32>;
var param_163: f32;
var param_164: f32;
var param_165: vec2<f32>;
var param_166: vec3<f32>;
var param_167: vec3<f32>;
var param_168: vec3<f32>;
var param_169: f32;
var param_170: vec3<f32>;
var phi_6129_: f32;
var phi_6212_: f32;
var phi_6211_: f32;
var phi_6132_: f32;
var phi_6133_: f32;
var phi_6137_: vec3<f32>;
var phi_6136_: vec3<f32>;
var phi_6134_: f32;
var phi_6138_: vec2<f32>;
var phi_6176_: f32;
var phi_6164_: vec2<f32>;
var phi_6162_: vec2<f32>;
var phi_6160_: vec2<f32>;
var phi_6158_: vec2<f32>;
var phi_6156_: vec2<f32>;
var phi_6154_: vec2<f32>;
var phi_6150_: vec3<f32>;
var phi_6146_: vec3<f32>;
var phi_6139_: i32;
var phi_6197_: f32;
var phi_6183_: f32;
var phi_6182_: f32;
var phi_6166_: i32;
var phi_6181_: f32;
var phi_6200_: f32;
var phi_6201_: f32;
var phi_6214_: f32;
var phi_6191_: f32;
var phi_6141_: vec3<f32>;
var local: f32;
var local_1: vec2<f32>;
var local_2: vec2<f32>;
var local_3: vec3<f32>;
var local_4: vec3<f32>;
var local_5: f32;
var local_6: f32;
var local_7: f32;
let _e488 = given.uRes[0u];
let _e491 = given.uRes[1u];
bmPx = (1f / _e491);
param_72 = 0.6f;
param_73 = 1.1f;
param_74 = (_e488 / _e491);
let _e494 = bmFall_f((&param_72), (&param_73), (&param_74));
param_75 = (-0.9f * _e494);
let _e496 = rot_f((&param_75));
let _e497 = (*p_5);
(*p_5) = (_e496 * _e497);
let _e499 = (*p_5);
param_76 = _e499;
let _e500 = bmEye_f((&param_76));
(*p_5) = _e500;
let _e503 = given.uOwn[4i];
param_77 = _e503;
let _e504 = bmUp_f((&param_77));
param_78 = _e503;
let _e505 = bmDn_f((&param_78));
let _e507 = given.uTime;
let _e508 = (*p_5);
here = _e508;
let _e511 = given.uOwn[0i];
param_79 = (_e511 * 0.85f);
let _e513 = bmEx_f((&param_79));
bmF = _e513;
let _e514 = bmF;
let _e515 = bmKB;
bmKB = (_e515 * _e514);
let _e517 = (_e504 > 0f);
phi_6212_ = 1f;
if _e517 {
let _e518 = (0.3f / _e504);
let _e521 = (*p_5);
(*p_5) = (_e521 * (1f + (0.12f * _e504)));
let _e526 = (*p_5)[1u];
(*p_5)[1u] = (_e526 + (_e518 * (1f - _e504)));
let _e528 = (*p_5);
if (length(_e528) > 0.00001f) {
let _e532 = (*p_5)[0u];
let _e533 = (*p_5)[1u];
phi_6129_ = atan2(_e532, _e533);
} else {
phi_6129_ = 0f;
}
let _e536 = phi_6129_;
let _e538 = (*p_5);
(*p_5) = vec2<f32>((_e518 * _e536), (length(_e538) - _e518));
let _e546 = (*p_5)[1u];
let _e550 = bmKB;
bmKB = mix(_e550, (vec3<f32>(1f, 2f, floor((3.5f + (2.6f * _e511)))) * 2.335f), vec3(_e504));
bmAmp = (1f - (0.35f * _e504));
phi_6212_ = (mix((1f - smoothstep(2f, 3.1415927f, abs(_e536))), 1f, _e504) * smoothstep(0f, 0.06f, (_e546 + _e518)));
}
let _e561 = phi_6212_;
phi_6211_ = _e561;
phi_6132_ = _e507;
if (_e505 > 0f) {
let _e564 = (1f + (1.7f * _e505));
let _e565 = mix(4f, 0.8f, _e505);
let _e566 = (*p_5);
(*p_5) = (_e566 * _e564);
let _e568 = bmPx;
bmPx = (_e568 * _e564);
let _e571 = (*p_5)[1u];
let _e574 = floor(((_e571 / _e565) + 0.5f));
let _e576 = (*p_5)[1u];
(*p_5)[1u] = (_e576 - (_e574 * _e565));
let _e582 = (*p_5)[0u];
(*p_5)[0u] = (_e582 + (0.21f * _e574));
bmAmp = (1f - (0.35f * _e505));
let _e586 = (0.5f * _e565);
let _e588 = (*p_5)[1u];
phi_6211_ = (1f - smoothstep((_e586 - 0.05f), _e586, abs(_e588)));
phi_6132_ = (_e507 + (_e574 * 43f));
}
let _e593 = phi_6211_;
let _e595 = phi_6132_;
param_80 = _e595;
bmSwing_f((&param_80));
let _e596 = bmF;
phi_6133_ = (0.1f / _e596);
if _e517 {
let _e598 = bmF;
phi_6133_ = (2.6928f / floor((28f * mix(1f, _e598, 0.5f))));
}
let _e604 = phi_6133_;
let _e606 = (*p_5)[0u];
phi_6137_ = vec3<f32>(0.13459031f, 0.26673144f, 0.556361f);
phi_6136_ = vec3<f32>(0.99090135f, 0.9637709f, 0.83094066f);
phi_6134_ = ((floor((_e606 * 14.285714f)) - 6f) * 0.1f);
if (_e604 != 0.1f) {
let _e612 = bmKB;
let _e615 = bmKB;
let _e618 = (*p_5)[0u];
phi_6137_ = sin((_e615 * _e604));
phi_6136_ = cos((_e612 * _e604));
phi_6134_ = ((floor((_e618 / (0.7f * _e604))) - 6f) * _e604);
}
let _e625 = phi_6137_;
let _e627 = phi_6136_;
let _e629 = phi_6134_;
let _e630 = bmKB;
let _e631 = (_e629 - _e604);
let _e633 = cos((_e630 * _e631));
let _e634 = bmKB;
let _e636 = sin((_e634 * _e631));
param_81 = _e636;
param_82 = _e633;
param_83 = _e631;
bmSeen_f((&param_81), (&param_82), (&param_83), (&param_84), (&param_85), (&param_86));
let _e637 = param_84;
let _e638 = param_85;
let _e641 = ((_e633 * _e627) - (_e636 * _e625));
let _e644 = ((_e636 * _e627) + (_e633 * _e625));
param_87 = _e644;
param_88 = _e641;
param_89 = _e629;
bmSeen_f((&param_87), (&param_88), (&param_89), (&param_90), (&param_91), (&param_92));
let _e645 = param_90;
let _e646 = param_91;
let _e647 = param_92;
let _e650 = ((_e641 * _e627) - (_e644 * _e625));
let _e653 = ((_e644 * _e627) + (_e641 * _e625));
param_93 = _e653;
param_94 = _e650;
param_95 = (_e629 + _e604);
bmSeen_f((&param_93), (&param_94), (&param_95), (&param_96), (&param_97), (&param_98));
let _e655 = param_96;
let _e656 = param_97;
let _e657 = param_98;
let _e659 = given.uTone;
let _e661 = bmPx;
let _e667 = given.uOwn[2i];
param_99 = _e667;
let _e668 = bmDn_f((&param_99));
let _e673 = given.uOwn[5i];
param_100 = _e673;
let _e674 = bmDn_f((&param_100));
param_101 = (_e667 * select(2.4f, 1.6f, (_e667 > 0f)));
let _e681 = bmEx_f((&param_101));
let _e684 = given.uHits;
let _e685 = mix(1.3f, -0.95f, _e684);
let _e687 = given.uLoop;
let _e691 = (6f * _e687);
param_102 = _e507;
param_103 = 23f;
let _e696 = bmTurn_f((&param_102), (&param_103));
let _e697 = mix(2.3f, 2.335f, _e504);
let _e699 = given.uTexture;
let _e701 = (0.6f * smoothstep(0.1f, 0.6f, _e699));
col = vec3<f32>(0f, 0f, 0f);
if (_e684 > 0.002f) {
let _e703 = bmKB;
let _e706 = bmKB;
param_104 = sin((_e703 * _e685));
param_105 = cos((_e706 * _e685));
param_106 = _e685;
bmSeen_f((&param_104), (&param_105), (&param_106), (&param_107), (&param_108), (&param_109));
let _e709 = param_107;
phi_6138_ = _e709;
} else {
phi_6138_ = vec2<f32>(0f, 0f);
}
let _e711 = phi_6138_;
let _e712 = (*p_5);
let _e713 = (_e711 - _e712);
phi_6176_ = _e657;
phi_6164_ = _e638;
phi_6162_ = _e637;
phi_6160_ = _e646;
phi_6158_ = _e656;
phi_6156_ = _e655;
phi_6154_ = _e645;
phi_6150_ = _e653;
phi_6146_ = _e650;
phi_6139_ = 0i;
phi_6197_ = _e647;
phi_6183_ = f32();
loop {
let _e715 = phi_6176_;
let _e717 = phi_6164_;
let _e719 = phi_6162_;
let _e721 = phi_6160_;
let _e723 = phi_6158_;
let _e725 = phi_6156_;
let _e727 = phi_6154_;
let _e729 = phi_6150_;
let _e731 = phi_6146_;
let _e733 = phi_6139_;
let _e735 = phi_6197_;
let _e737 = phi_6183_;
if (_e733 < 13i) {
let _e741 = (_e629 + (f32(_e733) * _e604));
let _e744 = ((_e731 * _e627) - (_e729 * _e625));
let _e747 = ((_e729 * _e627) + (_e731 * _e625));
param_110 = _e747;
param_111 = _e744;
param_112 = (_e741 + (2f * _e604));
bmSeen_f((&param_110), (&param_111), (&param_112), (&param_113), (&param_114), (&param_115));
let _e750 = param_113;
let _e751 = param_114;
let _e752 = param_115;
let _e753 = (*p_5);
let _e754 = (_e753 - _e727);
let _e755 = (_e725 - _e727);
let _e756 = (_e723 - _e721);
let _e760 = ((((_e727 + _e725) - _e719) - _e750) * vec2<f32>(0.0625f, 0.0625f));
let _e764 = ((((_e721 + _e723) - _e717) - _e751) * vec2<f32>(0.0625f, 0.0625f));
let _e777 = bmPx;
local = _e752;
local_1 = _e751;
local_2 = _e750;
local_3 = _e747;
local_4 = _e744;
phi_6191_ = _e737;
if all((abs((_e754 - (_e755 * 0.5f))) < ((((abs(_e755) * 0.5f) + (max(abs(_e721), abs(_e723)) * 1.04f)) + abs(_e760)) + vec2((2f * _e777))))) {
param_116 = _e721;
param_117 = _e723;
param_118 = 0.5f;
let _e783 = bmHalves_f((&param_116), (&param_117), (&param_118));
phi_6182_ = _e737;
phi_6166_ = 0i;
loop {
let _e785 = phi_6182_;
let _e787 = phi_6166_;
local_7 = _e785;
if (_e787 < select(2i, 4i, (_e783 < 1f))) {
if ((_e787 & 1i) == 0i) {
param_119 = (_e783 * f32((_e787 / 2i)));
param_120 = _e783;
param_121 = _e754;
param_122 = _e755;
param_123 = _e760;
param_124 = _e721;
param_125 = _e756;
param_126 = _e764;
let _e796 = bmRoots_f((&param_119), (&param_120), (&param_121), (&param_122), (&param_123), (&param_124), (&param_125), (&param_126), (&param_127));
let _e797 = param_127;
r_1 = _e796;
phi_6181_ = _e797;
} else {
let _e798 = r_1;
r_1 = _e798.yx;
phi_6181_ = _e785;
}
let _e801 = phi_6181_;
let _e803 = r_1[0u];
local_6 = _e801;
if (_e803 < 0f) {
continue;
}
param_128 = _e803;
param_129 = _e604;
param_130 = _e754;
param_131 = _e755;
param_132 = _e760;
param_133 = _e721;
param_134 = _e756;
param_135 = _e764;
let _e805 = bmHere_f((&param_128), (&param_129), (&param_130), (&param_131), (&param_132), (&param_133), (&param_134), (&param_135), (&param_136), (&param_137), (&param_138), (&param_139), (&param_140), (&param_141));
let _e806 = param_136;
let _e807 = param_138;
let _e808 = param_139;
let _e809 = param_140;
let _e810 = (_e801 * _e805);
if (_e810 <= 0f) {
continue;
}
let _e812 = clamp(_e807, -1f, 1f);
let _e814 = (_e741 + (_e803 * _e604));
let _e815 = mix(_e735, _e715, _e803);
param_142 = -0.42f;
param_143 = 0.5f;
param_144 = _e815;
let _e816 = bmFall_f((&param_142), (&param_143), (&param_144));
let _e821 = (((mix(1.35f, 0.8f, _e659) * max(0.0009f, (0.5f * _e661))) * ((1f + (0.3f * _e668)) + (0.6f * _e674))) * (1f + (2.5f * abs((_e815 + 0.12f)))));
let _e824 = sin(((_e697 * _e814) + _e696));
let _e832 = ((0.5f + (0.5f * (_e812 + ((0.24f * _e824) * (1f - (_e812 * _e812)))))) * (26f * _e681));
let _e841 = min(((((_e681 * 13f) * (1f - ((_e824 * 0.48f) * _e812))) * _e808) / _e809), (0.45f / _e821));
let _e842 = floor(_e832);
let _e845 = fract(((_e842 * 0.618f) + 0.3f));
let _e850 = abs((fract(_e832) - 0.5f));
param_145 = _e850;
param_146 = _e841;
param_147 = _e821;
let _e851 = bmLine_f((&param_145), (&param_146), (&param_147));
phi_6200_ = _e851;
if (_e701 > 0.01f) {
param_148 = (0.5f - _e850);
param_149 = _e841;
param_150 = _e821;
let _e854 = bmLine_f((&param_148), (&param_149), (&param_150));
phi_6200_ = (_e851 + (_e701 * _e854));
}
let _e858 = phi_6200_;
phi_6201_ = _e858;
if (_e673 > 0f) {
param_151 = _e806;
param_152 = _e812;
let _e860 = bmSheen_f((&param_151), (&param_152));
phi_6201_ = mix(_e858, (_e841 * _e860), _e673);
}
let _e864 = phi_6201_;
phi_6214_ = _e864;
if (_e673 < 0f) {
let _e866 = bmF;
let _e869 = (floor((100f * _e866)) * 0.37136066f);
param_153 = abs((fract((((_e814 * _e869) - (0.5f * _e842)) - (0.3f * _e507))) - 0.5f));
param_154 = (_e869 / _e808);
param_155 = _e821;
let _e879 = bmLine_f((&param_153), (&param_154), (&param_155));
phi_6214_ = (_e864 * mix(1f, (_e821 * _e879), -(_e673)));
}
let _e885 = phi_6214_;
param_156 = (_e814 * mix(0.54f, 0.74272f, _e504));
param_157 = 27f;
let _e888 = bmTail_f((&param_156), (&param_157));
let _e898 = given.uKeys;
param_158 = _e814;
let _e908 = bmPlace_f((&param_158));
param_159 = _e908;
let _e909 = bmOf_f((&param_159));
param_160 = (0.5f + (0.5f * _e812));
let _e912 = band_f((&param_160));
let _e913 = (_e814 - (((2f * _e687) - 1f) * 1.4f));
let _e914 = (_e814 - _e685);
param_161 = _e908;
let _e922 = kindColour_f((&param_161));
let _e940 = given.uMic;
let _e948 = given.uLevel;
let _e963 = given.uKind[4i];
let _e983 = col;
col = (_e983 + ((((((mix(vec3<f32>(0.5f, 0.66f, 0.8f), ((_e922 * ((_e922 * _e922) * 2.2f)) + vec3<f32>(0.05f, 0.05f, 0.05f)), vec3((0.25f + (0.65f * clamp((_e909 * 1.5f), 0f, 1f))))) * (vec3((((0.8f + (0.6f * (0.5f + (0.5f * sin(((mix(1.7f, _e697, _e504) * _e814) - (_e696 * 2f))))))) + (0.5f * _e912)) + (0.4f * _e909))) + (vec3<f32>(1f, 0.8f, 0.55f) * (0.5f * _e940)))) * (1f + (((1.5f * (clamp(_e691, 0f, 1f) * clamp((6f - _e691), 0f, 1f))) * _e948) / ((1f + ((60f * _e913) * _e913)) + ((((1800f * _e913) * _e913) * _e913) * _e913))))) + ((((_e963 + vec3<f32>(0.5f, 0.5f, 0.5f)) * _e684) * 5f) / vec3(((1f + ((60f * _e914) * _e914)) + ((((1800f * _e914) * _e914) * _e914) * _e914))))) * ((_e885 * (_e593 * _e888)) * ((mix((0.35f + ((1.3f * _e845) * _e845)), 0.95f, smoothstep(0.1f, 0.3f, (_e821 * _e841))) * (1f + ((1.2f + (3f * _e898)) * smoothstep(0.86f, 1f, abs(_e812))))) / ((_e808 * _e808) + 0.2f)))) * _e810) * (0.1f + (_e816 * _e816))));
continue;
} else {
break;
}
continuing {
let _e1121 = local_6;
phi_6182_ = _e1121;
phi_6166_ = (_e787 + 1i);
}
}
let _e1129 = local_7;
phi_6191_ = _e1129;
}
let _e987 = phi_6191_;
local_5 = _e987;
continue;
} else {
break;
}
continuing {
let _e1097 = local;
phi_6176_ = _e1097;
phi_6164_ = _e721;
phi_6162_ = _e727;
phi_6160_ = _e723;
let _e1103 = local_1;
phi_6158_ = _e1103;
let _e1106 = local_2;
phi_6156_ = _e1106;
phi_6154_ = _e725;
let _e1110 = local_3;
phi_6150_ = _e1110;
let _e1113 = local_4;
phi_6146_ = _e1113;
phi_6139_ = (_e733 + 1i);
phi_6197_ = _e715;
let _e1118 = local_5;
phi_6183_ = _e1118;
}
}
let _e989 = (*p_5)[0u];
let _e993 = (*p_5)[1u];
param_162 = vec2<f32>(((_e989 * 0.5555556f) + 0.5f), (0.5f - (0.6f * _e993)));
let _e997 = piece_f((&param_162));
let _e998 = _e997.xyz;
let _e1001 = given.uOwn[1i];
param_163 = _e1001;
let _e1002 = bmDn_f((&param_163));
let _e1008 = given.uOwn[3i];
param_164 = _e1008;
let _e1009 = bmUp_f((&param_164));
let _e1013 = given.uCue;
let _e1017 = given.uEnergy;
let _e1023 = col;
let _e1024 = (_e1023 * ((vec3<f32>(1f, 1f, 1f) + _e998) * (((0.0072f + (0.04f * _e1002)) + ((0.03f * _e505) * _e1009)) * ((0.8f + (0.9f * _e1013)) + (0.5f * _e1017)))));
col = _e1024;
let _e1025 = (*p_5)[1u];
let _e1026 = (*p_5)[0u];
let _e1031 = here[1u];
let _e1035 = mix((_e1025 - (_e1026 * 0.14285715f)), _e1031, clamp((8f * abs(_e503)), 0f, 1f));
let _e1047 = given.uKind[4i];
let _e1056 = (((((_e1047 + vec3<f32>(0.4f, 0.4f, 0.4f)) * 0.25f) * _e684) * _e684) / vec3((1f + (350f * dot(_e713, _e713)))));
let _e1059 = col[0u];
let _e1061 = col[1u];
let _e1063 = col[2u];
let _e1065 = max(_e1059, max(_e1061, _e1063));
let _e1073 = ((_e1024 + vec3(((0.13f * _e1065) * _e1065))) / vec3((1f + (0.4f * _e1065))));
col = _e1073;
let _e1074 = (((vec3<f32>(0.0008f, 0.001f, 0.0017f) + ((vec3<f32>(0.0022f, 0.0034f, 0.006f) + ((_e998 * 0.006f) * _e998)) * max((1f - ((4f * _e1035) * _e1035)), 0f))) + _e1056) + _e1073);
phi_6141_ = _e1074;
if (_e1008 != 0f) {
param_165 = _e508;
let _e1076 = bmGround_f((&param_165));
let _e1077 = col;
param_166 = _e1074;
param_167 = _e1076;
param_168 = ((_e1077 + _e1056) * 1.5f);
param_169 = 3f;
let _e1080 = bmLay_f((&param_166), (&param_167), (&param_168), (&param_169));
phi_6141_ = _e1080;
}
let _e1082 = phi_6141_;
let _e1083 = bmDim;
param_170 = (_e1082 * _e1083);
let _e1085 = screenOf_f((&param_170));
return _e1085;
}
fn bmKnob_f(p_6: ptr<function, vec2<f32>>, m: ptr<function, vec2<f32>>, r_2: ptr<function, f32>, a_5: ptr<function, f32>, glow: ptr<function, vec3<f32>>, col_1: ptr<function, vec3<f32>>) {
var q_4: vec2<f32>;
var param_171: f32;
var param_172: f32;
var param_173: f32;
var param_174: f32;
var param_175: f32;
var param_176: f32;
var b_2: vec2<f32>;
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
let _e407 = (*p_6);
let _e408 = (*m);
let _e409 = (_e407 - _e408);
q_4 = _e409;
let _e410 = length(_e409);
let _e411 = bmPx;
let _e412 = (_e411 * 1.2f);
let _e413 = (*r_2);
if (_e410 > (2.4f * _e413)) {
return;
}
let _e416 = (*r_2);
let _e418 = (*r_2);
let _e420 = (*r_2);
param_171 = (_e416 * 0.9f);
param_172 = (_e418 * 1.9f);
param_173 = length((_e409 - (vec2<f32>(0.35f, -0.25f) * _e420)));
let _e424 = bmFall_f((&param_171), (&param_172), (&param_173));
let _e427 = (*col_1);
(*col_1) = (_e427 * (1f - (0.75f * _e424)));
let _e429 = (*r_2);
if (_e410 > (_e429 + _e412)) {
return;
}
let _e434 = (_e409 / vec2(max(_e410, 0.0001f)));
let _e435 = (*m);
let _e437 = normalize(-(_e435));
let _e439 = clamp(dot(_e434, _e437), 0f, 1f);
let _e441 = clamp(dot(_e434, vec2<f32>(-0.5f, 0.86f)), 0f, 1f);
let _e442 = (*r_2);
let _e444 = smoothstep(0.8f, 0.84f, (_e410 / _e442));
let _e446 = q_4[1u];
let _e448 = q_4[0u];
let _e456 = (*glow);
let _e463 = (*r_2);
param_174 = 0f;
param_175 = 0.03f;
param_176 = abs(((_e410 / _e463) - 0.79f));
let _e467 = bmFall_f((&param_174), (&param_175), (&param_176));
let _e468 = (*glow);
let _e476 = (*glow);
let _e479 = (*r_2);
let _e486 = (*a_5);
param_177 = _e486;
let _e487 = rot_f((&param_177));
b_2 = (_e487 * _e409);
let _e489 = (*r_2);
let _e492 = (*r_2);
let _e496 = b_2[0u];
param_178 = ((0.045f * _e489) - _e412);
param_179 = ((0.045f * _e492) + _e412);
param_180 = abs(_e496);
let _e498 = bmFall_f((&param_178), (&param_179), (&param_180));
let _e499 = (*r_2);
let _e502 = (*r_2);
let _e506 = b_2[1u];
let _e509 = (*r_2);
let _e512 = (*r_2);
param_181 = ((0.95f * _e509) - _e412);
param_182 = ((0.95f * _e512) + _e412);
let _e515 = b_2[1u];
param_183 = _e515;
let _e516 = bmFall_f((&param_181), (&param_182), (&param_183));
let _e518 = (*glow);
let _e523 = (*col_1);
let _e524 = (*r_2);
let _e526 = (*r_2);
param_184 = (_e524 - _e412);
param_185 = (_e526 + _e412);
param_186 = _e410;
let _e528 = bmFall_f((&param_184), (&param_185), (&param_186));
(*col_1) = mix(_e523, ((((vec3<f32>(0.0035f, 0.0035f, 0.0035f) + ((((_e456 * _e439) * 0.9f) + (vec3<f32>(0.014f, 0.016f, 0.02f) * _e441)) * (_e444 * (0.6f + (0.4f * cos((atan2(_e446, (_e448 + 0.00001f)) * 36f))))))) + ((((_e468 * _e439) * 2.2f) + (vec3<f32>(0.02f, 0.023f, 0.028f) * _e441)) * _e467)) + ((((_e476 * 0.1f) * (1f + (dot(_e409, _e437) / _e479))) + vec3<f32>(0.003f, 0.0035f, 0.004f)) * (1f - _e444))) + ((vec3<f32>(0.05f, 0.048f, 0.042f) + (_e518 * 1.5f)) * ((_e498 * smoothstep(((0.3f * _e499) - _e412), ((0.3f * _e502) + _e412), _e506)) * _e516))), vec3(_e528));
return;
}
fn bmPanel_f(p_7: ptr<function, vec2<f32>>, r_3: ptr<function, f32>, rim: ptr<function, f32>, spill: ptr<function, vec3<f32>>) -> vec3<f32> {
var param_187: f32;
var param_188: f32;
var param_189: f32;
var param_190: vec2<f32>;
var param_191: vec2<f32>;
var param_192: f32;
var param_193: f32;
var param_194: f32;
var param_195: vec2<f32>;
var param_196: vec2<f32>;
var param_197: f32;
var param_198: f32;
var param_199: vec3<f32>;
var param_200: vec3<f32>;
var param_201: vec2<f32>;
var param_202: vec2<f32>;
var param_203: f32;
var param_204: f32;
var param_205: vec3<f32>;
var param_206: vec3<f32>;
var phi_6108_: vec3<f32>;
var phi_6109_: vec3<f32>;
var phi_6110_: vec3<f32>;
let _e407 = bmPx;
let _e408 = (*p_7);
let _e411 = (*r_3);
let _e414 = clamp((((dot(_e408, vec2<f32>(-0.55f, 0.835f)) * 0.6f) / _e411) + 0.4f), 0f, 1f);
let _e416 = (_e414 * (_e414 * _e414));
let _e417 = (*rim);
let _e418 = (0.044f + _e407);
phi_6108_ = vec3<f32>(0f, 0f, 0f);
if (_e417 < _e418) {
let _e420 = (*rim);
let _e426 = (1f / (1f + pow((abs((_e420 - 0.036f)) * 160f), 3f)));
let _e427 = (*rim);
let _e432 = (1f + pow((abs((_e427 - 0.004f)) * 320f), 3f));
let _e434 = (*spill);
param_187 = 0f;
param_188 = 0.035f;
let _e435 = (*rim);
param_189 = _e435;
let _e436 = bmFall_f((&param_187), (&param_188), (&param_189));
phi_6108_ = ((_e434 * ((1.1f * _e436) + (1.5f / _e432))) + (vec3<f32>(0.05f, 0.058f, 0.07f) * ((_e416 * (_e426 + 0.08f)) + 0.032f)));
}
let _e449 = phi_6108_;
let _e450 = (*rim);
let _e451 = (0.044f - _e407);
phi_6110_ = _e449;
if (_e450 > _e451) {
let _e453 = (*p_7);
param_190 = (_e453 * 190f);
let _e455 = noise_f((&param_190));
let _e456 = (*p_7);
param_191 = (_e456 * 420f);
let _e458 = noise_f((&param_191));
let _e463 = (*p_7)[1u];
let _e465 = (*p_7)[0u];
let _e471 = (*spill);
let _e473 = (*rim);
let _e474 = (*rim);
param_192 = 0.04f;
param_193 = 0.07f;
let _e483 = (*rim);
param_194 = _e483;
let _e484 = bmFall_f((&param_192), (&param_193), (&param_194));
let _e488 = (((vec3<f32>(0.0055f, 0.0062f, 0.0072f) * (1f + (0.8f * (_e463 - (0.4f * _e465))))) + ((_e471 * 0.1f) / vec3((0.15f + ((_e473 * _e474) * 14f))))) * ((1f + (1.1f * ((_e455 + (0.5f * _e458)) - 0.75f))) * (1f - (0.6f * _e484))));
let _e489 = (*p_7)[0u];
phi_6109_ = _e488;
if (_e489 > 0.6f) {
let _e492 = given.uTone;
let _e495 = (*spill);
let _e497 = (*p_7);
param_195 = _e497;
param_196 = vec2<f32>(0.8f, -0.2f);
param_197 = 0.105f;
param_198 = (1.9f - (3.8f * _e492));
param_199 = (_e495 * 1.2f);
param_200 = _e488;
bmKnob_f((&param_195), (&param_196), (&param_197), (&param_198), (&param_199), (&param_200));
let _e498 = param_200;
let _e500 = given.uSpace;
let _e503 = (*spill);
let _e505 = (*p_7);
param_201 = _e505;
param_202 = vec2<f32>(0.8f, 0.2f);
param_203 = 0.105f;
param_204 = (1.9f - (3.8f * _e500));
param_205 = (_e503 * 1.2f);
param_206 = _e498;
bmKnob_f((&param_201), (&param_202), (&param_203), (&param_204), (&param_205), (&param_206));
let _e506 = param_206;
phi_6109_ = _e506;
}
let _e508 = phi_6109_;
let _e509 = (*rim);
phi_6110_ = mix(_e449, _e508, vec3(smoothstep(_e451, _e418, _e509)));
}
let _e514 = phi_6110_;
return _e514;
}
fn bmOut_f(s_2: ptr<function, vec3<f32>>, c_7: ptr<function, vec3<f32>>) -> vec2<f32> {
let _e385 = bmTip;
let _e386 = bmUs;
let _e388 = (*s_2);
let _e391 = bmUc;
let _e393 = (*c_7);
let _e397 = bmVs;
let _e399 = (*s_2);
let _e402 = bmVc;
let _e404 = (*c_7);
return (_e385 + vec2<f32>((dot(_e386.xz, _e388.xz) + dot(_e391.xz, _e393.xz)), (dot(_e397.xy, _e399.xy) + dot(_e402.xy, _e404.xy))));
}
fn bmAt_f(s_3: ptr<function, vec3<f32>>, c_8: ptr<function, vec3<f32>>) -> vec2<f32> {
let _e386 = bmXs[0u];
let _e388 = (*s_3)[0u];
let _e391 = bmXs[2u];
let _e393 = (*s_3)[2u];
let _e397 = bmXc[2u];
let _e399 = (*c_8)[2u];
let _e402 = bmYs;
let _e403 = (*s_3);
let _e405 = bmYc;
let _e406 = (*c_8);
return vec2<f32>((((_e386 * _e388) + (_e391 * _e393)) + (_e397 * _e399)), (dot(_e402, _e403) + dot(_e405, _e406)));
}
fn bmGhost_f(p_8: ptr<function, vec2<f32>>, n: i32) -> f32 {
var param_207: vec3<f32>;
var param_208: vec3<f32>;
var param_209: vec3<f32>;
var param_210: vec3<f32>;
var param_211: vec3<f32>;
var param_212: vec3<f32>;
var param_213: vec3<f32>;
var param_214: vec3<f32>;
var r_4: vec2<f32>;
var param_215: f32;
var param_216: f32;
var param_217: vec2<f32>;
var param_218: vec2<f32>;
var param_219: vec2<f32>;
var param_220: vec2<f32>;
var param_221: vec2<f32>;
var param_222: vec2<f32>;
var param_223: f32;
var param_224: f32;
var param_225: f32;
var param_226: vec2<f32>;
var param_227: vec2<f32>;
var param_228: vec2<f32>;
var param_229: vec2<f32>;
var param_230: vec2<f32>;
var param_231: vec2<f32>;
var param_232: vec2<f32>;
var param_233: vec2<f32>;
var param_234: f32;
var param_235: f32;
var param_236: f32;
var param_237: f32;
var phi_6090_: vec2<f32>;
var phi_6089_: vec2<f32>;
var phi_6088_: vec3<f32>;
var phi_6087_: vec3<f32>;
var phi_6086_: f32;
var phi_6085_: i32;
var phi_6095_: f32;
var phi_6091_: i32;
var phi_6106_: f32;
var phi_6097_: f32;
var local_8: f32;
var local_9: vec2<f32>;
var local_10: vec2<f32>;
var local_11: vec3<f32>;
var local_12: vec3<f32>;
var local_13: f32;
var local_14: f32;
let _e418 = (6.2831855f / f32(n));
let _e419 = bmK;
let _e421 = cos((_e419 * _e418));
let _e422 = bmK;
let _e424 = sin((_e422 * _e418));
param_207 = vec3<f32>(0f, 0f, 0f);
param_208 = vec3<f32>(1f, 1f, 1f);
let _e425 = bmAt_f((&param_207), (&param_208));
param_209 = vec3<f32>(0f, 0f, 0f);
param_210 = vec3<f32>(1f, 1f, 1f);
let _e426 = bmOut_f((&param_209), (&param_210));
phi_6090_ = (_e426 * 1.1f);
phi_6089_ = _e425;
phi_6088_ = vec3<f32>(0f, 0f, 0f);
phi_6087_ = vec3<f32>(1f, 1f, 1f);
phi_6086_ = 0f;
phi_6085_ = 0i;
loop {
let _e429 = phi_6090_;
let _e431 = phi_6089_;
let _e433 = phi_6088_;
let _e435 = phi_6087_;
let _e437 = phi_6086_;
let _e439 = phi_6085_;
local_8 = _e437;
if (_e439 < n) {
let _e443 = ((_e435 * _e421) - (_e433 * _e424));
let _e446 = ((_e433 * _e421) + (_e435 * _e424));
param_211 = _e446;
param_212 = _e443;
let _e447 = bmAt_f((&param_211), (&param_212));
param_213 = _e446;
param_214 = _e443;
let _e448 = bmOut_f((&param_213), (&param_214));
let _e449 = (_e448 * 1.1f);
let _e450 = (*p_8);
let _e451 = (_e450 - _e431);
let _e452 = (_e447 - _e431);
let _e453 = (_e449 - _e429);
local_9 = _e449;
local_10 = _e447;
local_11 = _e446;
local_12 = _e443;
phi_6097_ = _e437;
if all((abs((_e451 - (_e452 * 0.5f))) < ((abs(_e452) * 0.5f) + max(abs(_e429), abs(_e449))))) {
param_215 = 0f;
param_216 = 1f;
param_217 = _e451;
param_218 = _e452;
param_219 = vec2<f32>(0f, 0f);
param_220 = _e429;
param_221 = _e453;
param_222 = vec2<f32>(0f, 0f);
let _e465 = bmRoots_f((&param_215), (&param_216), (&param_217), (&param_218), (&param_219), (&param_220), (&param_221), (&param_222), (&param_223));
let _e466 = param_223;
r_4 = _e465;
phi_6095_ = _e437;
phi_6091_ = 0i;
loop {
let _e468 = phi_6095_;
let _e470 = phi_6091_;
local_14 = _e468;
if (_e470 < 2i) {
let _e473 = r_4[_e470];
if (_e473 < 0f) {
phi_6106_ = _e468;
continue;
}
let _e475 = r_4[_e470];
param_224 = _e475;
param_225 = _e418;
param_226 = _e451;
param_227 = _e452;
param_228 = vec2<f32>(0f, 0f);
param_229 = _e429;
param_230 = _e453;
param_231 = vec2<f32>(0f, 0f);
let _e476 = bmHere_f((&param_224), (&param_225), (&param_226), (&param_227), (&param_228), (&param_229), (&param_230), (&param_231), (&param_232), (&param_233), (&param_234), (&param_235), (&param_236), (&param_237));
let _e477 = param_234;
let _e478 = param_236;
phi_6106_ = (_e468 + ((_e466 * max((1f - (_e477 * _e477)), 0f)) / (_e478 + 0.008f)));
continue;
} else {
break;
}
continuing {
let _e487 = phi_6106_;
phi_6095_ = _e487;
phi_6091_ = (_e470 + 1i);
}
}
let _e515 = local_14;
phi_6097_ = _e515;
}
let _e490 = phi_6097_;
local_13 = _e490;
continue;
} else {
break;
}
continuing {
let _e496 = local_9;
phi_6090_ = _e496;
let _e499 = local_10;
phi_6089_ = _e499;
let _e502 = local_11;
phi_6088_ = _e502;
let _e505 = local_12;
phi_6087_ = _e505;
let _e508 = local_13;
phi_6086_ = _e508;
phi_6085_ = (_e439 + 1i);
}
}
let _e493 = local_8;
return _e493;
}
fn bmKnock_f(P: ptr<function, vec2<f32>>, t_4: ptr<function, f32>, knock: ptr<function, f32>) -> vec2<f32> {
let _e386 = (*t_4);
let _e387 = (*knock);
let _e390 = sin((0.5f * (_e386 - _e387)));
let _e395 = (1f / (1f + ((_e390 * 60f) * (2f * _e390))));
let _e396 = (*P);
let _e398 = given.uHits;
return (_e396 * (1f + ((((1.1f * _e398) * (1f - _e398)) * _e395) * _e395)));
}
fn bmMesh_f(p_9: ptr<function, vec2<f32>>, n_1: i32, light_2: ptr<function, f32>) -> vec4<f32> {
var param_238: f32;
var param_239: f32;
var at: vec3<f32>;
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
var param_252: vec2<f32>;
var param_253: f32;
var param_254: f32;
var param_255: vec2<f32>;
var param_256: f32;
var param_257: f32;
var param_258: vec2<f32>;
var param_259: f32;
var param_260: f32;
var param_261: vec3<f32>;
var param_262: vec3<f32>;
var param_263: vec2<f32>;
var param_264: f32;
var param_265: f32;
var param_266: vec3<f32>;
var param_267: vec3<f32>;
var param_268: vec3<f32>;
var param_269: vec3<f32>;
var param_270: vec2<f32>;
var param_271: f32;
var param_272: f32;
var param_273: vec2<f32>;
var param_274: vec2<f32>;
var param_275: f32;
var r_5: vec2<f32>;
var param_276: f32;
var param_277: f32;
var param_278: vec2<f32>;
var param_279: vec2<f32>;
var param_280: vec2<f32>;
var param_281: vec2<f32>;
var param_282: vec2<f32>;
var param_283: vec2<f32>;
var param_284: f32;
var param_285: f32;
var param_286: f32;
var param_287: vec2<f32>;
var param_288: vec2<f32>;
var param_289: vec2<f32>;
var param_290: vec2<f32>;
var param_291: vec2<f32>;
var param_292: vec2<f32>;
var param_293: vec2<f32>;
var param_294: vec2<f32>;
var param_295: f32;
var param_296: f32;
var param_297: f32;
var param_298: f32;
var param_299: f32;
var param_300: f32;
var param_301: f32;
var param_302: f32;
var param_303: f32;
var param_304: f32;
var param_305: vec2<f32>;
var param_306: f32;
var param_307: f32;
var param_308: f32;
var param_309: f32;
var param_310: f32;
var param_311: f32;
var param_312: vec2<f32>;
var phi_5965_: vec2<f32>;
var phi_5956_: vec2<f32>;
var phi_5953_: vec2<f32>;
var phi_5948_: f32;
var phi_5968_: vec2<f32>;
var phi_5964_: vec2<f32>;
var phi_5961_: vec2<f32>;
var phi_5958_: vec2<f32>;
var phi_5955_: vec2<f32>;
var phi_5952_: vec2<f32>;
var phi_5950_: vec3<f32>;
var phi_5949_: vec3<f32>;
var phi_5944_: f32;
var phi_5941_: i32;
var phi_5988_: f32;
var phi_5966_: vec2<f32>;
var phi_5986_: f32;
var phi_5971_: i32;
var phi_5985_: f32;
var phi_5994_: f32;
var phi_5993_: f32;
var phi_5995_: f32;
var phi_5996_: f32;
var phi_5997_: f32;
var local_15: f32;
var phi_5991_: f32;
var phi_5942_: vec3<f32>;
var local_16: f32;
var local_17: vec2<f32>;
var local_18: vec2<f32>;
var local_19: vec3<f32>;
var local_20: vec3<f32>;
var local_21: f32;
var local_22: f32;
var local_23: f32;
var local_24: f32;
var local_25: f32;
let _e463 = f32(n_1);
let _e464 = (6.2831855f / _e463);
let _e465 = bmK;
let _e467 = cos((_e465 * _e464));
let _e468 = bmK;
let _e470 = sin((_e468 * _e464));
let _e472 = given.uTime;
let _e476 = given.uTone;
let _e478 = bmPx;
let _e484 = given.uOwn[2i];
param_238 = _e484;
let _e485 = bmDn_f((&param_238));
let _e490 = given.uOwn[5i];
param_239 = _e490;
let _e491 = bmDn_f((&param_239));
let _e494 = ((mix(1.35f, 0.8f, _e476) * max(0.001f, (0.5f * _e478))) * ((1f + (0.5f * _e485)) + (0.7f * _e491)));
let _e496 = given.uHigh;
let _e498 = given.uTexture;
let _e502 = (0.7f * smoothstep(0.1f, 0.7f, (_e496 + (0.5f * _e498))));
let _e504 = given.uMid;
let _e509 = given.uLoop;
let _e512 = given.uHits;
let _e515 = (0.5f + ((1f - _e512) * 2.6f));
at = vec3<f32>(0f, 0f, 0f);
param_240 = vec3<f32>(0f, 0f, 0f);
param_241 = vec3<f32>(1f, 1f, 1f);
let _e516 = bmOut_f((&param_240), (&param_241));
let _e517 = -(_e470);
param_242 = _e517;
param_243 = _e467;
let _e518 = bmOut_f((&param_242), (&param_243));
param_244 = _e470;
param_245 = _e467;
let _e519 = bmOut_f((&param_244), (&param_245));
param_246 = vec3<f32>(0f, 0f, 0f);
param_247 = vec3<f32>(1f, 1f, 1f);
let _e520 = bmAt_f((&param_246), (&param_247));
param_248 = _e517;
param_249 = _e467;
let _e521 = bmAt_f((&param_248), (&param_249));
param_250 = _e470;
param_251 = _e467;
let _e522 = bmAt_f((&param_250), (&param_251));
let _e523 = (_e512 > 0.002f);
phi_5965_ = _e521;
phi_5956_ = _e522;
phi_5953_ = _e520;
phi_5948_ = 0f;
if _e523 {
param_252 = _e520;
param_253 = 0f;
param_254 = _e515;
let _e524 = bmKnock_f((&param_252), (&param_253), (&param_254));
param_255 = _e521;
param_256 = (-6.2831855f / _e463);
param_257 = _e515;
let _e526 = bmKnock_f((&param_255), (&param_256), (&param_257));
param_258 = _e522;
param_259 = _e464;
param_260 = _e515;
let _e527 = bmKnock_f((&param_258), (&param_259), (&param_260));
let _e528 = (*p_9);
let _e529 = bmK;
let _e532 = bmK;
param_261 = sin((_e529 * _e515));
param_262 = cos((_e532 * _e515));
let _e535 = bmAt_f((&param_261), (&param_262));
param_263 = _e535;
param_264 = _e515;
param_265 = _e515;
let _e536 = bmKnock_f((&param_263), (&param_264), (&param_265));
let _e537 = (_e528 - _e536);
phi_5965_ = _e526;
phi_5956_ = _e527;
phi_5953_ = _e524;
phi_5948_ = ((_e512 * _e512) / (1f + (500f * dot(_e537, _e537))));
}
let _e544 = phi_5965_;
let _e546 = phi_5956_;
let _e548 = phi_5953_;
let _e550 = phi_5948_;
(*light_2) = 0f;
phi_5968_ = _e518;
phi_5964_ = _e544;
phi_5961_ = _e516;
phi_5958_ = _e519;
phi_5955_ = _e546;
phi_5952_ = _e548;
phi_5950_ = _e470;
phi_5949_ = _e467;
phi_5944_ = 0f;
phi_5941_ = 0i;
phi_5988_ = f32();
loop {
let _e552 = phi_5968_;
let _e554 = phi_5964_;
let _e556 = phi_5961_;
let _e558 = phi_5958_;
let _e560 = phi_5955_;
let _e562 = phi_5952_;
let _e564 = phi_5950_;
let _e566 = phi_5949_;
let _e568 = phi_5944_;
let _e570 = phi_5941_;
let _e572 = phi_5988_;
local_16 = _e568;
if (_e570 < n_1) {
let _e575 = (f32(_e570) * _e464);
let _e578 = ((_e566 * _e467) - (_e564 * _e470));
let _e581 = ((_e564 * _e467) + (_e566 * _e470));
param_266 = _e581;
param_267 = _e578;
let _e582 = bmAt_f((&param_266), (&param_267));
param_268 = _e581;
param_269 = _e578;
let _e583 = bmOut_f((&param_268), (&param_269));
local_17 = _e583;
local_19 = _e581;
local_20 = _e578;
phi_5966_ = _e582;
if _e523 {
param_270 = _e582;
param_271 = (_e575 + (12.566371f / _e463));
param_272 = _e515;
let _e586 = bmKnock_f((&param_270), (&param_271), (&param_272));
phi_5966_ = _e586;
}
let _e588 = phi_5966_;
let _e589 = (*p_9);
let _e590 = (_e589 - _e562);
let _e591 = (_e560 - _e562);
let _e592 = (_e558 - _e556);
let _e596 = ((((_e562 + _e560) - _e554) - _e588) * vec2<f32>(0.0625f, 0.0625f));
let _e600 = ((((_e556 + _e558) - _e552) - _e583) * vec2<f32>(0.0625f, 0.0625f));
let _e602 = (_e590 - (_e591 * 0.5f));
let _e603 = dot(_e602, _e602);
let _e620 = bmPx;
local_18 = _e588;
local_21 = (_e568 + (1f / (1f + (_e603 * (420f + (9000f * _e603))))));
phi_5991_ = _e572;
if all((abs(_e602) < ((((abs(_e591) * 0.5f) + (max(abs(_e556), abs(_e558)) * 1.04f)) + abs(_e596)) + vec2((2f * _e620))))) {
param_273 = _e556;
param_274 = _e558;
param_275 = 0.75f;
let _e626 = bmHalves_f((&param_273), (&param_274), (&param_275));
phi_5986_ = _e572;
phi_5971_ = 0i;
loop {
let _e628 = phi_5986_;
let _e630 = phi_5971_;
local_25 = _e628;
if (_e630 < select(2i, 4i, (_e626 < 1f))) {
if ((_e630 & 1i) == 0i) {
param_276 = (_e626 * f32((_e630 / 2i)));
param_277 = _e626;
param_278 = _e590;
param_279 = _e591;
param_280 = _e596;
param_281 = _e556;
param_282 = _e592;
param_283 = _e600;
let _e639 = bmRoots_f((&param_276), (&param_277), (&param_278), (&param_279), (&param_280), (&param_281), (&param_282), (&param_283), (&param_284));
let _e640 = param_284;
r_5 = _e639;
phi_5985_ = _e640;
} else {
let _e641 = r_5;
r_5 = _e641.yx;
phi_5985_ = _e628;
}
let _e644 = phi_5985_;
let _e646 = r_5[0u];
local_23 = _e644;
if (_e646 < 0f) {
continue;
}
param_285 = _e646;
param_286 = _e464;
param_287 = _e590;
param_288 = _e591;
param_289 = _e596;
param_290 = _e556;
param_291 = _e592;
param_292 = _e600;
let _e648 = bmHere_f((&param_285), (&param_286), (&param_287), (&param_288), (&param_289), (&param_290), (&param_291), (&param_292), (&param_293), (&param_294), (&param_295), (&param_296), (&param_297), (&param_298));
let _e649 = param_293;
let _e650 = param_294;
let _e651 = param_295;
let _e652 = param_297;
let _e653 = param_298;
let _e654 = (_e644 * _e648);
if (_e654 <= 0f) {
continue;
}
let _e656 = clamp(_e651, -1f, 1f);
let _e663 = sqrt(((max((1f - (_e656 * _e656)), 0f) + (0.4f * _e653)) + 0.004f));
let _e664 = asin(_e656);
let _e666 = (_e575 + (_e646 * _e464));
phi_5994_ = 0f;
phi_5993_ = -1f;
loop {
let _e668 = phi_5994_;
let _e670 = phi_5993_;
local_15 = _e668;
if (_e670 < 2f) {
let _e672 = bmN;
let _e677 = length((_e649 + (_e650 * ((_e670 * _e672) * _e663))));
let _e679 = ((_e652 * _e663) * 6.2831855f);
let _e682 = min((_e677 / _e679), (0.45f / _e494));
let _e683 = bmN;
let _e693 = abs((fract((((((_e683 * _e666) - (_e670 * _e664)) * 0.15915494f) + (0.25f * _e670)) - fract((_e472 * 0.09f)))) - 0.5f));
param_299 = _e693;
param_300 = _e682;
param_301 = _e494;
let _e694 = bmLine_f((&param_299), (&param_300), (&param_301));
phi_5995_ = _e694;
if (_e502 > 0.01f) {
param_302 = (0.5f - _e693);
param_303 = _e682;
param_304 = _e494;
let _e697 = bmLine_f((&param_302), (&param_303), (&param_304));
phi_5995_ = (_e694 + (_e502 * _e697));
}
let _e701 = phi_5995_;
phi_5996_ = _e701;
if (_e490 > 0f) {
param_305 = _e649;
param_306 = _e656;
let _e705 = bmSheen_f((&param_305), (&param_306));
phi_5996_ = mix(_e701, (((0.8f * _e677) / _e679) * _e705), _e490);
}
let _e709 = phi_5996_;
phi_5997_ = _e709;
if (_e490 < 0f) {
param_307 = abs((fract((_e664 * 3.2f)) - 0.5f));
param_308 = (3.2f / ((_e663 * length(_e650)) + 0.0001f));
param_309 = _e494;
let _e720 = bmLine_f((&param_307), (&param_308), (&param_309));
phi_5997_ = (_e709 * mix(1f, ((2.2f * _e494) * _e720), -(_e490)));
}
let _e726 = phi_5997_;
local_24 = (_e668 + ((_e726 * select((0.2f + (0.8f * smoothstep(0f, 0.6f, _e504))), 1f, (_e670 < 0f))) / _e677));
continue;
} else {
break;
}
continuing {
let _e830 = local_24;
phi_5994_ = _e830;
phi_5993_ = (_e670 + 2f);
}
}
let _e733 = (_e666 * 0.15915494f);
param_310 = _e733;
param_311 = 16f;
let _e734 = bmTail_f((&param_310), (&param_311));
let _e737 = local_15;
let _e738 = (_e737 * (_e654 * _e734));
let _e742 = (0.5f + (0.5f * cos((_e666 - (_e509 * 6.2831855f)))));
let _e745 = sin((0.5f * (_e666 - _e515)));
let _e747 = (_e742 * _e742);
let _e748 = (_e747 * _e747);
let _e752 = given.uLevel;
let _e762 = (*light_2);
(*light_2) = (_e762 + (_e738 * ((0.8f + ((0.8f * (_e748 * _e748)) * _e752)) + ((5f * _e512) / (1f + ((_e745 * 50f) * (2f * _e745)))))));
let _e768 = at;
at = (_e768 + (vec3<f32>(_e733, (0.5f + (0.4f * _e656)), 1f) * _e738));
continue;
} else {
break;
}
continuing {
let _e825 = local_23;
phi_5986_ = _e825;
phi_5971_ = (_e630 + 1i);
}
}
let _e838 = local_25;
phi_5991_ = _e838;
}
let _e772 = phi_5991_;
local_22 = _e772;
continue;
} else {
break;
}
continuing {
phi_5968_ = _e556;
phi_5964_ = _e562;
phi_5961_ = _e558;
let _e804 = local_17;
phi_5958_ = _e804;
let _e807 = local_18;
phi_5955_ = _e807;
phi_5952_ = _e560;
let _e811 = local_19;
phi_5950_ = _e811;
let _e814 = local_20;
phi_5949_ = _e814;
let _e817 = local_21;
phi_5944_ = _e817;
phi_5941_ = (_e570 + 1i);
let _e821 = local_22;
phi_5988_ = _e821;
}
}
let _e775 = at[2u];
if (_e775 > 0f) {
let _e777 = at;
let _e779 = at[2u];
param_312 = (_e777.xy / vec2(_e779));
let _e782 = piece_f((&param_312));
phi_5942_ = _e782.xyz;
} else {
phi_5942_ = vec3<f32>(0f, 0f, 0f);
}
let _e785 = phi_5942_;
let _e787 = local_16;
return vec4<f32>(_e785.x, _e785.y, _e785.z, ((_e787 / _e463) + (0.9f * _e550)));
}
fn bmFigure_f(T_1: ptr<function, f32>) {
var param_313: f32;
var param_314: f32;
var param_315: f32;
var x3_: vec2<f32>;
var param_316: f32;
var param_317: f32;
var param_318: f32;
var y1_: vec2<f32>;
var param_319: f32;
var param_320: f32;
var param_321: f32;
var param_322: f32;
var param_323: f32;
var param_324: f32;
var y2_: vec2<f32>;
var param_325: f32;
var param_326: f32;
var param_327: f32;
var y3_: vec2<f32>;
var param_328: f32;
var param_329: f32;
var param_330: f32;
var a1_: vec2<f32>;
var param_331: f32;
var param_332: f32;
var param_333: f32;
var a2_: vec2<f32>;
var param_334: f32;
var param_335: f32;
var param_336: f32;
var a3_: vec2<f32>;
var param_337: f32;
var param_338: f32;
var param_339: f32;
var g_1: vec2<f32>;
var param_340: f32;
var param_341: f32;
var param_342: f32;
let _e422 = (*T_1);
param_313 = _e422;
param_314 = 13f;
let _e423 = bmTurn_f((&param_313), (&param_314));
let _e424 = sin(_e423);
let _e426 = given.uCue;
let _e429 = ((4f * _e426) * (1f - _e426));
let _e431 = given.uPad;
let _e434 = given.uDrone;
let _e436 = ((0.13f * _e431) + (0.035f * _e434));
let _e438 = given.uPhrase;
let _e441 = ((0.13f * _e438) + (0.06f * _e434));
bmK = vec3<f32>(1f, 2f, 3f);
let _e445 = (0.02f * _e424);
let _e451 = given.uTexture;
let _e464 = (((1f + (0.03f * _e424)) + (0.05f * _e429)) / (1f + (0.5f * max(((_e436 + _e441) - 0.12f), 0f))));
let _e468 = given.uLevel;
let _e472 = given.uLow;
let _e480 = given.uOwn[1i];
param_315 = (_e480 * select(2.7f, 1.3f, (_e480 > 0f)));
let _e484 = bmEx_f((&param_315));
let _e485 = ((_e464 * ((((0.026f + (0.05f * _e434)) + (0.02f * _e468)) + (0.012f * _e472)) + (0.022f * _e429))) * _e484);
let _e486 = (*T_1);
param_316 = _e486;
param_317 = 97f;
let _e487 = bmTurn_f((&param_316), (&param_317));
param_318 = _e487;
let _e488 = bmArm_f((&param_318));
x3_ = _e488;
let _e489 = (*T_1);
param_319 = _e489;
param_320 = 83f;
let _e490 = bmTurn_f((&param_319), (&param_320));
let _e494 = (*T_1);
let _e497 = given.uOwn[7i];
param_321 = _e497;
let _e498 = bmUp_f((&param_321));
param_322 = (_e494 * _e498);
param_323 = 37f;
let _e500 = bmTurn_f((&param_322), (&param_323));
param_324 = ((1.05f + (0.3f * sin(_e490))) + _e500);
let _e502 = bmArm_f((&param_324));
y1_ = _e502;
let _e503 = (*T_1);
param_325 = _e503;
param_326 = 71f;
let _e504 = bmTurn_f((&param_325), (&param_326));
param_327 = (_e504 + 0.6f);
let _e506 = bmArm_f((&param_327));
y2_ = _e506;
let _e507 = (*T_1);
param_328 = _e507;
param_329 = 113f;
let _e508 = bmTurn_f((&param_328), (&param_329));
param_330 = (1f - _e508);
let _e510 = bmArm_f((&param_330));
y3_ = _e510;
let _e511 = (*T_1);
param_331 = _e511;
param_332 = 127f;
let _e512 = bmTurn_f((&param_331), (&param_332));
param_333 = (2.1f + _e512);
let _e514 = bmArm_f((&param_333));
a1_ = (_e514 * _e485);
let _e516 = (*T_1);
param_334 = _e516;
param_335 = 89f;
let _e517 = bmTurn_f((&param_334), (&param_335));
param_336 = (1.3f - _e517);
let _e519 = bmArm_f((&param_336));
a2_ = (_e519 * _e485);
let _e521 = (*T_1);
param_337 = _e521;
param_338 = 149f;
let _e522 = bmTurn_f((&param_337), (&param_338));
param_339 = (0.4f + _e522);
let _e524 = bmArm_f((&param_339));
a3_ = (_e524 * _e485);
let _e526 = (vec3<f32>((0.335f - (0.35f * _e436)), 0f, _e436) * _e464);
let _e527 = (vec3<f32>(((0.235f + _e445) - (0.25f * _e441)), _e441, ((0.03f * _e438) + (0.05f * _e451))) * _e464);
let _e529 = x3_[0u];
bmXs = (_e526 * vec3<f32>(1f, 0f, _e529));
let _e533 = x3_[1u];
bmXc = (_e526 * vec3<f32>(0f, 0f, _e533));
let _e537 = y1_[0u];
let _e539 = y2_[0u];
let _e541 = y3_[0u];
bmYs = (_e527 * vec3<f32>(_e537, _e539, _e541));
let _e545 = y1_[1u];
let _e547 = y2_[1u];
let _e549 = y3_[1u];
bmYc = (_e527 * vec3<f32>(_e545, _e547, _e549));
let _e553 = a1_[0u];
let _e556 = a3_[0u];
bmUs = vec3<f32>((0.8f * _e553), 0f, (0.5f * _e556));
let _e560 = a1_[1u];
let _e563 = a3_[1u];
bmUc = vec3<f32>((0.8f * _e560), 0f, (0.5f * _e563));
let _e566 = a3_[0u];
let _e569 = a2_[0u];
bmVs = vec3<f32>((0.45f * _e566), (0.85f * _e569), 0f);
let _e572 = a3_[1u];
let _e575 = a2_[1u];
bmVc = vec3<f32>((0.45f * _e572), (0.85f * _e575), 0f);
bmTip = (vec2<f32>(0.3f, 0.7f) * _e485);
let _e581 = given.uOwn[0i];
if (_e581 != 0f) {
let _e584 = step(0f, _e581);
let _e587 = ((mix(0.31f, 0.18f, _e584) * _e464) + _e445);
let _e595 = (*T_1);
param_340 = _e595;
param_341 = 157f;
let _e596 = bmTurn_f((&param_340), (&param_341));
param_342 = _e596;
let _e597 = bmArm_f((&param_342));
g_1 = (_e597 * ((_e584 * ((0.16f + (0.05f * _e431)) - (0.03f * _e434))) + (0.1f * _e441)));
let _e599 = bmXs;
let _e601 = g_1[0u];
let _e603 = vec3(abs(_e581));
bmXs = mix(_e599, vec3<f32>(_e587, 0f, _e601), _e603);
let _e605 = bmXc;
let _e607 = g_1[1u];
bmXc = mix(_e605, vec3<f32>(0f, 0f, _e607), _e603);
let _e610 = bmYc;
let _e612 = g_1[0u];
bmYc = mix(_e610, vec3<f32>(_e587, (0.4f * _e436), -(_e612)), _e603);
let _e616 = bmYs;
let _e618 = g_1[1u];
bmYs = mix(_e616, vec3<f32>(0f, (0.3f * _e441), _e618), _e603);
}
return;
}
fn bmScreen_f(p_10: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_343: f32;
var param_344: f32;
var param_345: f32;
var param_346: vec2<f32>;
var id: vec2<f32>;
var param_347: f32;
var param_348: f32;
var param_349: f32;
var param_350: f32;
var param_351: f32;
var param_352: f32;
var param_353: f32;
var tint: vec4<f32>;
var param_354: vec2<f32>;
var param_355: f32;
var param_356: vec2<f32>;
var param_357: f32;
var param_358: f32;
var param_359: vec2<f32>;
var param_360: vec2<f32>;
var dye: vec3<f32>;
var param_361: vec2<f32>;
var param_362: vec3<f32>;
var param_363: vec3<f32>;
var param_364: vec3<f32>;
var param_365: f32;
var q_5: vec2<f32>;
var ln: vec2<f32>;
var tk: vec2<f32>;
var h_1: vec2<f32>;
var param_366: f32;
var param_367: f32;
var param_368: f32;
var param_369: f32;
var param_370: f32;
var param_371: f32;
var param_372: f32;
var param_373: f32;
var param_374: f32;
var param_375: f32;
var pan: vec3<f32>;
var param_376: vec2<f32>;
var param_377: f32;
var param_378: f32;
var param_379: vec3<f32>;
var param_380: vec2<f32>;
var param_381: vec3<f32>;
var phi_6112_: f32;
var phi_6111_: vec3<f32>;
var phi_6114_: vec2<f32>;
var phi_6120_: f32;
var phi_3241_: bool;
var phi_6121_: f32;
var phi_6125_: vec3<f32>;
var phi_6127_: vec3<f32>;
var phi_6128_: vec3<f32>;
let _e433 = given.uRes[0u];
let _e436 = given.uRes[1u];
let _e437 = (_e433 / _e436);
let _e439 = mix(0.66f, 1f, smoothstep(0.55f, 1.2f, _e437));
let _e445 = given.uOwn[4i];
param_343 = _e445;
let _e446 = bmUp_f((&param_343));
param_344 = _e445;
let _e447 = bmDn_f((&param_344));
let _e450 = given.uOwn[3i];
param_345 = _e450;
let _e451 = bmUp_f((&param_345));
let _e453 = given.uTime;
let _e456 = given.uOwn[0i];
let _e457 = abs(_e456);
let _e460 = given.uOwn[1i];
let _e465 = given.uOwn[2i];
let _e468 = abs(_e450);
let _e474 = max(_e446, _e447);
let _e477 = (*p_10);
(*p_10) = ((_e477 - (vec2<f32>((-0.15f * smoothstep(0.8f, 1.5f, _e437)), 0f) * (1f - _e474))) / vec2(_e439));
bmPx = (1f / (_e436 * _e439));
let _e483 = (*p_10);
param_346 = _e483;
let _e484 = bmEye_f((&param_346));
(*p_10) = _e484;
id = vec2<f32>(0f, 0f);
let _e485 = (*p_10);
let _e488 = given.uKind[1i];
phi_6112_ = _e453;
phi_6111_ = _e488;
if (_e447 > 0f) {
let _e491 = (1f + (1.7f * _e447));
let _e492 = mix(4f, 1.12f, _e447);
let _e493 = (*p_10);
(*p_10) = (_e493 * _e491);
let _e495 = bmPx;
bmPx = (_e495 * _e491);
let _e498 = (*p_10)[1u];
id[1u] = floor(((_e498 / (0.88f * _e492)) + 0.5f));
let _e504 = id[1u];
let _e507 = (*p_10)[1u];
(*p_10)[1u] = (_e507 - ((_e504 * 0.88f) * _e492));
let _e510 = id[1u];
let _e517 = (*p_10)[0u];
(*p_10)[0u] = (_e517 + ((0.5f * _e492) * (_e510 - (floor((_e510 / 2f)) * 2f))));
let _e519 = (*p_10)[0u];
id[0u] = floor(((_e519 / _e492) + 0.5f));
let _e524 = id[0u];
let _e526 = (*p_10)[0u];
(*p_10)[0u] = (_e526 - (_e524 * _e492));
let _e528 = id;
let _e531 = id[0u];
let _e532 = id[1u];
let _e534 = (_e531 + (2f * _e532));
param_347 = (_e534 - (floor((_e534 / 5f)) * 5f));
let _e539 = kindColour_f((&param_347));
phi_6112_ = (_e453 + dot(_e528, vec2<f32>(37f, 53f)));
phi_6111_ = _e539;
}
let _e541 = phi_6112_;
let _e543 = phi_6111_;
let _e544 = (2.5f * _e446);
let _e545 = (0.47f + _e544);
let _e551 = given.uOwn[5i];
param_348 = _e551;
let _e552 = bmDn_f((&param_348));
param_349 = ((_e465 * select(2.5f, 1.1f, (_e465 > 0f))) - (1.5f * _e552));
let _e555 = bmEx_f((&param_349));
bmN = floor(((132f * _e555) + 0.5f));
let _e559 = (*p_10);
let _e560 = length(_e559);
let _e561 = bmPx;
let _e565 = vec3(clamp((4f * ((((_e457 + abs(_e460)) + abs(_e465)) + _e468) + abs(_e445))), 0f, 1f));
let _e566 = mix(vec3<f32>(0.3f, 1f, 0.52f), (((_e543 * 1.7f) * _e543) + vec3<f32>(0.05f, 0.05f, 0.05f)), _e565);
let _e569 = given.uKind[2i];
let _e572 = mix(vec3<f32>(1f, 0.46f, 0.1f), ((_e569 * _e569) * 1.6f), _e565);
let _e574 = given.uLevel;
let _e578 = given.uEnergy;
let _e581 = ((0.55f + (0.3f * _e574)) + ((0.5f * _e578) * _e574));
phi_6127_ = vec3<f32>(0f, 0f, 0f);
if (_e560 < (_e545 + _e561)) {
let _e584 = (*p_10);
let _e587 = (1f - _e446);
let _e590 = (_e584 * (1f + (((0.1f * _e560) * _e560) * _e587)));
let _e593 = given.uOwn[7i];
phi_6114_ = _e590;
if (_e593 > 0f) {
param_350 = (_e541 * _e593);
param_351 = 89f;
let _e596 = bmTurn_f((&param_350), (&param_351));
param_352 = _e596;
let _e597 = rot_f((&param_352));
phi_6114_ = (_e597 * _e590);
}
let _e600 = phi_6114_;
param_353 = _e541;
bmFigure_f((&param_353));
if (_e457 > 0.4f) {
param_354 = _e600;
let _e602 = bmMesh_f((&param_354), 20i, (&param_355));
let _e603 = param_355;
tint = _e602;
phi_6120_ = _e603;
} else {
param_356 = _e600;
let _e604 = bmMesh_f((&param_356), 26i, (&param_357));
let _e605 = param_357;
tint = _e604;
phi_6120_ = _e605;
}
let _e607 = phi_6120_;
let _e609 = given.uSpace;
let _e612 = (1f - _e451);
param_358 = (_e541 - ((2f + (3f * _e609)) * _e612));
bmFigure_f((&param_358));
let _e615 = (_e451 > 0f);
phi_3241_ = _e615;
if !(_e615) {
phi_3241_ = (_e474 < 1f);
}
let _e619 = phi_3241_;
phi_6121_ = 0f;
if _e619 {
param_359 = (_e600 + (vec2<f32>(-0.035f, 0.05f) * _e451));
let _e622 = bmGhost_f((&param_359), 18i);
phi_6121_ = (_e622 * (1f - (_e474 * _e612)));
}
let _e627 = phi_6121_;
let _e629 = gl_FragCoord_1[0u];
let _e631 = gl_FragCoord_1[1u];
let _e633 = gl_FragCoord_1;
param_360 = floor((vec4<f32>(_e629, (_e436 - _e631), _e633.z, _e633.w).xy * 0.75f));
let _e641 = hash21_f((&param_360));
let _e643 = (0.82f + (0.36f * _e641));
let _e646 = given.uCue;
let _e649 = ((_e607 * 0.024f) * (1f + (0.7f * _e646)));
let _e650 = tint;
let _e651 = _e650.xyz;
dye = _e651;
let _e652 = (_e566 * 0.3f);
let _e657 = dye[0u];
let _e659 = dye[1u];
let _e661 = dye[2u];
let _e672 = (mix(_e566, (_e652 + ((_e651 * _e651) * 2f)), vec3((clamp((2f * max(_e657, max(_e659, _e661))), 0f, 1f) * 0.8f))) * _e649);
let _e692 = given.uMic;
let _e696 = tint[3u];
let _e701 = ((((vec3<f32>(0.005f, 0.0085f, 0.0072f) * (1.25f - (1.2f * _e560))) + (((_e672 + (((vec3<f32>(0.9f, 1f, 0.92f) * _e649) * _e649) * 0.22f)) * _e643) * _e581)) + (((((_e572 * _e627) * 0.0062f) * _e643) * ((0.6f + (0.6f * _e609)) + (0.8f * _e646))) * _e581)) + (((vec3<f32>(0.03f, 0.34f, 0.2f) + ((_e572 * 0.08f) * _e692)) * _e696) * (0.6f + (0.8f * _e581))));
phi_6125_ = _e701;
if (_e450 != 0f) {
param_361 = _e485;
let _e703 = bmGround_f((&param_361));
let _e712 = tint[3u];
param_362 = _e701;
param_363 = (_e703 * (1f - ((_e451 * 0.4f) * (1f - exp((-0.05f * _e627))))));
param_364 = (((_e672 * 1.6f) + ((_e652 * _e712) * _e612)) * _e581);
param_365 = 2.6f;
let _e717 = bmLay_f((&param_362), (&param_363), (&param_364), (&param_365));
phi_6125_ = _e717;
}
let _e719 = phi_6125_;
let _e720 = (*p_10);
let _e721 = (_e720 * vec2<f32>(11.299435f, 11.299435f));
q_5 = _e721;
let _e735 = vec2((_e561 + 0.0013f));
ln = (vec2<f32>(1f, 1f) - smoothstep(vec2<f32>(0.0009f, 0.0009f), _e735, (abs((fract((_e721 + vec2<f32>(0.5f, 0.5f))) - vec2<f32>(0.5f, 0.5f))) * 0.0885f)));
let _e741 = (*p_10);
tk = ((vec2<f32>(1f, 1f) - smoothstep(vec2<f32>(0.0009f, 0.0009f), _e735, (abs((fract(((_e721 * 5f) + vec2<f32>(0.5f, 0.5f))) - vec2<f32>(0.5f, 0.5f))) * 0.0177f))) * (vec2<f32>(1f, 1f) - smoothstep(vec2<f32>(0.008f, 0.008f), vec2((0.008f + _e561)), abs(_e741.yx))));
let _e749 = ln[0u];
let _e751 = ln[1u];
let _e754 = tk[0u];
let _e756 = tk[1u];
let _e761 = q_5[0u];
let _e764 = q_5[1u];
let _e772 = ((((_e587 * max(max(_e749, _e751), max(_e754, _e756))) * step(max(abs(_e761), abs(_e764)), 5.02f)) * 0.0009f) / (0.0009f + (0.5f * _e561)));
let _e778 = given.uKind[3i];
let _e782 = given.uKeys;
let _e785 = tint[3u];
param_366 = 0.63f;
let _e791 = rot_f((&param_366));
let _e792 = (*p_10);
h_1 = (_e791 * (_e792 - vec2<f32>(-0.2f, 0.27f)));
let _e796 = h_1[0u];
let _e797 = h_1[0u];
let _e801 = h_1[1u];
h_1[1u] = (_e801 + ((_e796 * _e797) * 1.2f));
let _e804 = h_1[0u];
param_367 = 0.06f;
param_368 = 0.1f;
param_369 = abs(_e804);
let _e806 = bmFall_f((&param_367), (&param_368), (&param_369));
let _e808 = h_1[1u];
param_370 = 0.02f;
param_371 = 0.055f;
param_372 = abs(_e808);
let _e810 = bmFall_f((&param_370), (&param_371), (&param_372));
param_373 = (_e544 + 0.4f);
param_374 = (_e544 + 0.475f);
param_375 = _e560;
let _e815 = bmFall_f((&param_373), (&param_374), (&param_375));
phi_6127_ = ((((_e719 * (1f - (0.35f * _e772))) + (((vec3<f32>(0.01f, 0.017f, 0.014f) + (((_e778 * 0.1f) + vec3<f32>(0.02f, 0.02f, 0.02f)) * _e782)) + ((vec3<f32>(0.1f, 0.6f, 0.4f) * _e785) * 0.35f)) * _e772)) + (((vec3<f32>(0.013f, 0.017f, 0.022f) * _e587) * _e806) * _e810)) * mix(((_e815 * 0.75f) + 0.25f), 1f, (0.6f * _e468)));
}
let _e822 = phi_6127_;
let _e826 = given.uCue;
phi_6128_ = _e822;
if (_e560 > (_e545 - _e561)) {
let _e834 = (_e560 - _e545);
let _e835 = (*p_10);
param_376 = _e835;
param_377 = _e560;
param_378 = _e834;
param_379 = ((_e566 * ((0.012f + (0.03f * _e574)) + (0.02f * _e826))) + (_e572 * 0.004f));
let _e836 = bmPanel_f((&param_376), (&param_377), (&param_378), (&param_379));
pan = _e836;
if (_e450 != 0f) {
let _e838 = pan;
param_380 = _e485;
let _e839 = bmGround_f((&param_380));
let _e843 = pan[1u];
pan = mix(_e838, ((_e839 * mix(0.35f, 0.75f, _e451)) * (0.6f + clamp((40f * _e843), 0f, 1f))), vec3(_e468));
}
let _e850 = pan;
phi_6128_ = mix(_e822, _e850, vec3(smoothstep(-(_e561), _e561, _e834)));
}
let _e856 = phi_6128_;
let _e857 = bmDim;
param_381 = (_e856 * _e857);
let _e859 = screenOf_f((&param_381));
return _e859;
}
fn render_f(p_11: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_382: vec2<f32>;
var param_383: vec2<f32>;
var phi_6304_: vec3<f32>;
let _e387 = given.uVar;
if (_e387 < 0.5f) {
let _e389 = (*p_11);
param_382 = _e389;
let _e390 = bmScreen_f((&param_382));
phi_6304_ = _e390;
} else {
let _e391 = (*p_11);
param_383 = _e391;
let _e392 = bmTrace_f((&param_383));
phi_6304_ = _e392;
}
let _e394 = phi_6304_;
return _e394;
}
fn worldStand_f(p_12: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_384: f32;
var phi_6305_: f32;
let _e387 = given.uStand[0u];
param_384 = _e387;
let _e388 = rot_f((&param_384));
let _e389 = (*p_12);
(*p_12) = (_e388 * _e389);
let _e393 = given.uBend[0u];
if (_e393 > 1.5f) {
let _e395 = (6.2831855f / _e393);
let _e396 = (*p_12);
let _e397 = length(_e396);
if (_e397 > 0.00001f) {
let _e400 = (*p_12)[1u];
let _e402 = (*p_12)[0u];
phi_6305_ = atan2(_e400, _e402);
} else {
phi_6305_ = 0f;
}
let _e405 = phi_6305_;
let _e412 = abs(((_e405 - (floor((_e405 / _e395)) * _e395)) - (3.1415927f / _e393)));
(*p_12) = (vec2<f32>(cos(_e412), sin(_e412)) * _e397);
}
let _e419 = given.uBend[1u];
let _e421 = (*p_12);
let _e422 = (*p_12);
let _e427 = (*p_12);
(*p_12) = (_e427 * max(0.2f, (1f + ((0.55f * _e419) * dot(_e421, _e422)))));
let _e431 = given.uBend[2u];
let _e434 = (*p_12)[1u];
let _e437 = given.uTime;
let _e441 = (*p_12)[1u];
let _e449 = (*p_12)[0u];
let _e454 = (*p_12)[0u];
let _e463 = (*p_12);
(*p_12) = (_e463 + (vec2<f32>((sin(((_e434 * 9f) + (_e437 * 0.53f))) + (0.6f * sin(((_e441 * 21f) - (_e437 * 0.71f))))), (sin(((_e449 * 8f) - (_e437 * 0.47f))) + (0.6f * sin(((_e454 * 19f) + (_e437 * 0.67f)))))) * (0.02f * _e431)));
let _e465 = (*p_12);
let _e468 = given.uStand[3u];
let _e472 = given.uStand;
return ((_e465 / vec2(_e468)) + _e472.yz);
}
fn main_1() {
var param_385: vec2<f32>;
var param_386: vec2<f32>;
var param_387: vec3<f32>;
var param_388: vec2<f32>;
var param_389: vec3<f32>;
var param_390: f32;
var param_391: vec3<f32>;
var param_392: vec2<f32>;
var phi_5934_: vec2<f32>;
var phi_5935_: vec3<f32>;
bmN = 132f;
bmDim = 1f;
bmKB = vec3<f32>(1.35f, 2.7f, 5.9f);
bmAmp = 1f;
bmF = 1f;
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
phi_5934_ = _e415;
if _e418 {
param_385 = _e415;
let _e419 = worldStand_f((&param_385));
phi_5934_ = _e419;
}
let _e421 = phi_5934_;
param_386 = _e421;
let _e422 = render_f((&param_386));
let _e423 = max(_e422, vec3<f32>(0f, 0f, 0f));
phi_5935_ = _e423;
if _e418 {
param_387 = _e423;
param_388 = _e410;
let _e424 = worldColour_f((&param_387), (&param_388));
phi_5935_ = _e424;
}
let _e426 = phi_5935_;
param_389 = _e426;
let _e428 = given.uHue;
param_390 = _e428;
let _e429 = hueShift_f((&param_389), (&param_390));
param_391 = _e429;
let _e430 = grade_f((&param_391));
let _e432 = given.uTime;
param_392 = (_e404 + vec2((fract(_e432) * 91.7f)));
let _e437 = hash21_f((&param_392));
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
