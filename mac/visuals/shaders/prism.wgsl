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
var<private> gCol: array<vec3<f32>, 5>;
@group(0) @binding(0)
var<storage> given: U;
var<private> gTurn: f32;
var<private> gIn: vec2<f32>;
var<private> gDir: f32;
var<private> gSpread: f32;
var<private> gTall: f32;
var<private> gRow: vec2<f32>;
var<private> gA: vec2<f32>;
var<private> gE: vec2<f32>;
var<private> gPulse: f32;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> gPivot: vec2<f32>;
var<private> gStep: f32;
var<private> gMany: f32;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e331 = (*p);
(*p) = fract((_e331 * vec2<f32>(105.354f, 406.228f)));
let _e334 = (*p);
let _e335 = (*p);
let _e338 = (*p);
(*p) = (_e338 + vec2(dot(_e334, (_e335 + vec2<f32>(47.04f, 47.04f)))));
let _e342 = (*p)[0u];
let _e344 = (*p)[1u];
return fract((_e342 * _e344));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e331 = (*c);
let _e339 = (*c)[2u];
let _e343 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e331.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e343)) * _e339);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e333 = (*c_1);
let _e338 = (*c_1);
let _e344 = (*c_1)[2u];
let _e346 = (*c_1)[1u];
let _e349 = mix(vec4<f32>(_e333.z, _e333.y, -1f, 0.6666667f), vec4<f32>(_e338.y, _e338.z, 0f, -0.33333334f), vec4(step(_e344, _e346)));
q = _e349;
let _e352 = (*c_1)[0u];
let _e357 = (*c_1)[0u];
let _e362 = q[0u];
let _e363 = (*c_1)[0u];
r = mix(vec4<f32>(_e349.x, _e349.y, _e349.w, _e352), vec4<f32>(_e357, _e349.y, _e349.z, _e349.x), vec4(step(_e362, _e363)));
let _e368 = r[0u];
let _e370 = r[3u];
let _e372 = r[1u];
let _e374 = (_e368 - min(_e370, _e372));
let _e376 = r[2u];
let _e377 = r[3u];
let _e378 = r[1u];
let _e385 = r[0u];
let _e388 = r[0u];
return vec3<f32>(abs((_e376 + ((_e377 - _e378) / ((6f * _e374) + 0.000001f)))), (_e374 / (_e385 + 0.000001f)), _e388);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_4152_: bool;
let _e335 = given.uCalm;
let _e336 = (_e335 <= 0f);
phi_4152_ = _e336;
if _e336 {
let _e338 = given.uPull;
phi_4152_ = (_e338 <= 0f);
}
let _e341 = phi_4152_;
if _e341 {
let _e342 = (*c_2);
return _e342;
}
let _e343 = (*c_2);
param = _e343;
let _e344 = gradeToHsv_f((&param));
h = _e344;
let _e346 = given.uArcMid;
let _e348 = given.uArcWide;
let _e350 = h[0u];
let _e358 = h[1u];
let _e361 = h[2u];
param_1 = vec3<f32>(fract((_e346 + (_e348 * sin((6.2831855f * (_e350 - 0.32f)))))), (_e358 * 0.9f), _e361);
let _e363 = gradeToRgb_f((&param_1));
let _e364 = (*c_2);
let _e366 = given.uPull;
(*c_2) = mix(_e364, _e363, vec3(_e366));
let _e369 = (*c_2);
let _e371 = (*c_2);
(*c_2) = mix(_e371, vec3(dot(_e369, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e335));
let _e375 = min(_e335, 0.5f);
let _e376 = (*c_2);
return ((_e376 * (1f - (0.2f * _e375))) + vec3((0.024f * _e375)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e332 = (*turn);
let _e333 = (_e332 * 6.2831855f);
let _e334 = cos(_e333);
let _e335 = (*c_3);
let _e337 = (*c_3);
let _e342 = (*c_3);
return (((_e335 * _e334) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e337) * sin(_e333))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e342)) * (1f - _e334)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e331 = (*c_4);
return dot(_e331, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_4581_: f32;
var phi_4582_: vec3<f32>;
var phi_4583_: f32;
let _e335 = (*c_5);
let _e339 = given.uTouch[0u];
(*c_5) = (min(_e335, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e339)));
let _e343 = (*c_5);
let _e346 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e343, vec3((1f + (select(1.1f, 0.7f, (_e346 < 0f)) * _e346)))), vec3<f32>(0f, 0f, 0f));
let _e354 = (*c_5);
param_2 = _e354;
let _e355 = worldLight_f((&param_2));
let _e358 = given.uTouch[3u];
phi_4581_ = _e355;
if (_e358 > 0f) {
let _e360 = (*c_5);
(*c_5) = max((_e360 + vec3((_e358 * (1f - (2f * min(_e355, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e368 = (*c_5);
param_3 = _e368;
let _e369 = worldLight_f((&param_3));
phi_4581_ = _e369;
}
let _e371 = phi_4581_;
let _e373 = given.uToned;
if (_e373 > 0f) {
let _e375 = clamp(_e371, 0f, 1f);
if (_e375 < 0.5f) {
let _e379 = given.uTones[0i];
let _e382 = given.uTones[1i];
phi_4582_ = mix(_e379, _e382, vec3(smoothstep(0f, 0.5f, _e375)));
} else {
let _e388 = given.uTones[1i];
let _e391 = given.uTones[2i];
phi_4582_ = mix(_e388, _e391, vec3(smoothstep(0.5f, 1f, _e375)));
}
let _e396 = phi_4582_;
let _e397 = (*c_5);
(*c_5) = mix(_e397, _e396, vec3(_e373));
}
let _e400 = (*c_5);
param_4 = _e400;
let _e401 = worldLight_f((&param_4));
let _e403 = (*c_5);
let _e406 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e401), _e403, vec3((1f + (select(1.2f, 1f, (_e406 < 0f)) * _e406)))), vec3<f32>(0f, 0f, 0f));
let _e416 = given.uMist[3u];
if (_e416 > 0f) {
let _e419 = (*p_1)[1u];
let _e421 = clamp((0.5f + _e419), 0f, 1f);
let _e423 = given.uMistFrom;
if (_e423 < 0f) {
phi_4583_ = mix(1f, (1f - _e421), -(_e423));
} else {
phi_4583_ = mix(1f, _e421, _e423);
}
let _e430 = phi_4583_;
let _e431 = (*c_5);
let _e433 = given.uMist;
(*c_5) = mix(_e431, _e433.xyz, vec3(clamp((_e416 * mix(1f, (1.4f * _e430), abs(_e423))), 0f, 1f)));
}
let _e442 = (*c_5);
let _e444 = given.uEdge;
let _e445 = (*p_1);
return (_e442 * (1f - (_e444 * smoothstep(0.3f, 1.05f, length((_e445 * vec2<f32>(0.8f, 1.1f)))))));
}
fn grain_f(p_2: ptr<function, vec2<f32>>) -> f32 {
var q_1: vec3<f32>;
let _e332 = (*p_2);
let _e335 = fract((_e332.xyx * 0.1031f));
q_1 = (_e335 + vec3(dot(_e335, (_e335.yzx + vec3<f32>(33.33f, 33.33f, 33.33f)))));
let _e342 = q_1[0u];
let _e344 = q_1[1u];
let _e347 = q_1[2u];
return fract(((_e342 + _e344) * _e347));
}
fn rot_f(a: ptr<function, f32>) -> mat2x2<f32> {
let _e331 = (*a);
let _e332 = cos(_e331);
let _e333 = (*a);
let _e334 = sin(_e333);
return mat2x2<f32>(vec2<f32>(_e332, -(_e334)), vec2<f32>(_e334, _e332));
}
fn screenOf_f(light: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e331 = (*light);
(*light) = max(_e331, vec3<f32>(0f, 0f, 0f));
let _e333 = (*light);
let _e334 = (*light);
let _e338 = (*light);
(*light) = ((_e333 * (vec3<f32>(1f, 1f, 1f) + (_e334 * 0.18f))) / (vec3<f32>(1f, 1f, 1f) + _e338));
let _e341 = (*light);
return pow(_e341, vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn hash31_f(p_3: ptr<function, vec3<f32>>) -> f32 {
let _e331 = (*p_3);
(*p_3) = fract((_e331 * 0.1031f));
let _e334 = (*p_3);
let _e335 = (*p_3);
let _e339 = (*p_3);
(*p_3) = (_e339 + vec3(dot(_e334, (_e335.zyx + vec3<f32>(31.32f, 31.32f, 31.32f)))));
let _e343 = (*p_3)[0u];
let _e345 = (*p_3)[1u];
let _e348 = (*p_3)[2u];
return fract(((_e343 + _e345) * _e348));
}
fn noise_f(p_4: ptr<function, vec3<f32>>) -> f32 {
var f: vec3<f32>;
var param_5: vec3<f32>;
var param_6: vec3<f32>;
var param_7: vec3<f32>;
var param_8: vec3<f32>;
var param_9: vec3<f32>;
var param_10: vec3<f32>;
var param_11: vec3<f32>;
var param_12: vec3<f32>;
let _e340 = (*p_4);
let _e341 = floor(_e340);
let _e342 = (*p_4);
let _e343 = fract(_e342);
f = ((_e343 * _e343) * (vec3<f32>(3f, 3f, 3f) - (_e343 * 2f)));
param_5 = _e341;
let _e348 = hash31_f((&param_5));
param_6 = (_e341 + vec3<f32>(1f, 0f, 0f));
let _e350 = hash31_f((&param_6));
let _e352 = f[0u];
param_7 = (_e341 + vec3<f32>(0f, 1f, 0f));
let _e355 = hash31_f((&param_7));
param_8 = (_e341 + vec3<f32>(1f, 1f, 0f));
let _e357 = hash31_f((&param_8));
let _e358 = f[0u];
let _e361 = f[1u];
param_9 = (_e341 + vec3<f32>(0f, 0f, 1f));
let _e364 = hash31_f((&param_9));
param_10 = (_e341 + vec3<f32>(1f, 0f, 1f));
let _e366 = hash31_f((&param_10));
let _e367 = f[0u];
param_11 = (_e341 + vec3<f32>(0f, 1f, 1f));
let _e370 = hash31_f((&param_11));
param_12 = (_e341 + vec3<f32>(1f, 1f, 1f));
let _e372 = hash31_f((&param_12));
let _e373 = f[0u];
let _e375 = f[1u];
let _e378 = f[2u];
return mix(mix(mix(_e348, _e350, _e352), mix(_e355, _e357, _e358), _e361), mix(mix(_e364, _e366, _e367), mix(_e370, _e372, _e373), _e375), _e378);
}
fn reach_f(P: ptr<function, vec3<f32>>) -> f32 {
let _e331 = (*P);
let _e333 = length(_e331.xz);
let _e334 = gTall;
let _e336 = (_e334 + (0.32f * _e333));
let _e342 = (*P)[1u];
return smoothstep((_e336 + 0.05f), ((_e336 - 0.3f) - (0.4f * _e333)), _e342);
}
fn spectrum_f(x: ptr<function, f32>) -> vec3<f32> {
var phi_4330_: vec3<f32>;
var phi_4329_: i32;
var local: vec3<f32>;
var local_1: vec3<f32>;
phi_4330_ = vec3<f32>(0f, 0f, 0f);
phi_4329_ = 0i;
loop {
let _e332 = phi_4330_;
let _e334 = phi_4329_;
local = _e332;
if (_e334 < 5i) {
let _e336 = (*x);
let _e338 = (_e336 - f32(_e334));
let _e340 = gCol[_e334];
local_1 = (_e332 + (_e340 * exp(((-(_e338) * _e338) * 1.5f))));
continue;
} else {
break;
}
continuing {
let _e352 = local_1;
phi_4330_ = _e352;
phi_4329_ = (_e334 + 1i);
}
}
let _e349 = local;
return _e349;
}
fn cutx_f(x_1: ptr<function, f32>) -> f32 {
let _e331 = (*x_1);
let _e333 = (*x_1);
return (floor(_e333) + smoothstep(0.46f, 0.54f, fract(_e331)));
}
fn fan_f(q_2: ptr<function, vec2<f32>>) -> vec3<f32> {
var v: vec2<f32>;
var param_13: f32;
var param_14: f32;
var phi_4331_: f32;
var phi_4332_: f32;
var phi_4333_: f32;
var phi_4337_: f32;
var phi_4342_: f32;
var phi_4340_: f32;
var phi_4338_: f32;
var phi_4343_: f32;
let _e334 = (*q_2);
let _e335 = gE;
let _e336 = (_e334 - _e335);
v = _e336;
let _e337 = length(_e336);
let _e339 = v[1u];
let _e341 = v[0u];
let _e343 = gDir;
let _e344 = (atan2(_e339, _e341) - _e343);
let _e347 = given.uOwn[1i];
phi_4331_ = _e344;
if (_e347 > 0f) {
let _e349 = (_e344 + 3.1415927f);
phi_4331_ = ((_e349 - (floor((_e349 / 6.2831855f)) * 6.2831855f)) - 3.1415927f);
}
let _e356 = phi_4331_;
let _e357 = gSpread;
let _e358 = (_e356 / _e357);
let _e359 = abs(_e358);
let _e361 = max((_e359 - 0.8f), 0f);
let _e365 = exp(((_e361 * -2.6f) * (_e361 * 2.6f)));
let _e367 = given.uTime;
let _e370 = given.uTravel;
let _e372 = ((_e367 * 0.25f) + (_e370 * 0.1f));
let _e376 = (_e372 * 0.6f);
let _e383 = (0.5f + (0.5f * sin((((_e358 * 13f) + _e372) + (2.2f * sin(((_e358 * 4.1f) - _e376)))))));
let _e386 = given.uOwn[3i];
let _e387 = (_e386 > 0f);
phi_4332_ = _e383;
if _e387 {
let _e399 = (0.5f + (0.5f * sin((((_e358 * (30f + (24f * _e347))) + _e372) + (1.4f * sin(((_e358 * 9f) - _e376)))))));
phi_4332_ = mix(_e383, ((1.35f * _e399) * _e399), _e386);
}
let _e404 = phi_4332_;
let _e407 = (((_e404 * _e404) * _e404) * _e404);
let _e408 = (0.6f + _e407);
phi_4333_ = _e408;
if _e387 {
phi_4333_ = mix(_e408, (1.25f * max(_e407, 0f)), _e386);
}
let _e413 = phi_4333_;
phi_4337_ = _e413;
if (_e386 < 0f) {
phi_4337_ = mix(_e413, 1f, -(_e386));
}
let _e418 = phi_4337_;
let _e423 = gPulse;
let _e424 = (_e337 - _e423);
let _e428 = ((clamp(_e358, -1.3f, 1.3f) * 2f) + 2f);
let _e431 = given.uOwn[6i];
phi_4342_ = _e365;
phi_4340_ = _e428;
phi_4338_ = _e418;
if (_e431 > 0f) {
param_13 = _e428;
let _e433 = cutx_f((&param_13));
phi_4342_ = mix(_e365, smoothstep(1.24f, 1.2f, _e359), _e431);
phi_4340_ = mix(_e428, _e433, _e431);
phi_4338_ = mix(_e418, (1f + (0.5f * step(0.5f, fract(((_e358 * 4f) + 0.5f))))), (_e431 * (1f - max(_e386, 0f))));
}
let _e448 = phi_4342_;
let _e450 = phi_4340_;
let _e452 = phi_4338_;
if (_e347 < 0f) {
phi_4343_ = (_e452 * (1f - (0.1f * _e347)));
} else {
phi_4343_ = (_e452 * (1f - (0.4f * _e347)));
}
let _e461 = phi_4343_;
param_14 = _e450;
let _e462 = spectrum_f((&param_14));
let _e466 = given.uHits;
return (_e462 * (((_e448 * _e461) * (smoothstep(0f, 0.3f, _e337) / (1f + (0.08f * _e337)))) * (1f + (((3.2f * pow(_e466, 0.3f)) * step(0.01f, _e466)) * exp(((_e424 * -1.25f) * (_e424 * 1.25f)))))));
}
fn fans_f(q_3: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_15: vec2<f32>;
var param_16: vec2<f32>;
var param_17: vec2<f32>;
var phi_4344_: vec3<f32>;
let _e334 = (*q_3);
param_15 = _e334;
let _e335 = fan_f((&param_15));
let _e338 = given.uOwn[7i];
phi_4344_ = _e335;
if (_e338 > 0f) {
let _e341 = (*q_3);
let _e342 = gRow;
param_16 = (_e341 - _e342);
let _e344 = fan_f((&param_16));
let _e345 = (*q_3);
let _e346 = gRow;
param_17 = (_e345 - (_e346 * 2f));
let _e349 = fan_f((&param_17));
phi_4344_ = mix(_e335, ((_e335 * 0.55f) + ((_e344 + _e349) * 0.55f)), vec3(_e338));
}
let _e356 = phi_4344_;
return _e356;
}
fn noise_ff(p_5: ptr<function, vec2<f32>>) -> f32 {
var f_1: vec2<f32>;
var param_18: vec2<f32>;
var param_19: vec2<f32>;
var param_20: vec2<f32>;
var param_21: vec2<f32>;
let _e336 = (*p_5);
let _e337 = floor(_e336);
let _e338 = (*p_5);
let _e339 = fract(_e338);
f_1 = ((_e339 * _e339) * (vec2<f32>(3f, 3f) - (_e339 * 2f)));
param_18 = _e337;
let _e344 = hash21_f((&param_18));
param_19 = (_e337 + vec2<f32>(1f, 0f));
let _e346 = hash21_f((&param_19));
let _e348 = f_1[0u];
param_20 = (_e337 + vec2<f32>(0f, 1f));
let _e351 = hash21_f((&param_20));
param_21 = (_e337 + vec2<f32>(1f, 1f));
let _e353 = hash21_f((&param_21));
let _e354 = f_1[0u];
let _e357 = f_1[1u];
return mix(mix(_e344, _e346, _e348), mix(_e351, _e353, _e354), _e357);
}
fn lines_f(q_4: ptr<function, vec2<f32>>, t: ptr<function, f32>) -> f32 {
var param_22: vec2<f32>;
var param_23: vec2<f32>;
let _e334 = (*q_4);
let _e335 = (*t);
let _e336 = (*t);
param_22 = (_e334 + vec2<f32>(_e335, (_e336 * -0.7f)));
let _e341 = noise_ff((&param_22));
let _e342 = (*q_4);
let _e344 = (*t);
let _e346 = (*t);
param_23 = ((_e342 * 2.1f) - vec2<f32>((_e344 * 0.6f), _e346));
let _e349 = noise_ff((&param_23));
return pow((1f - abs((((_e341 + (0.5f * _e349)) * 1.3333334f) - 1f))), 10f);
}
fn within_f(P_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q_5: vec2<f32>;
var ab: vec2<f32>;
var off: vec2<f32>;
var param_24: f32;
var param_25: f32;
var param_26: vec2<f32>;
var param_27: f32;
var phi_4386_: f32;
let _e338 = (*P_1);
let _e339 = _e338.xz;
q_5 = _e339;
let _e340 = gE;
let _e341 = gA;
let _e342 = (_e340 - _e341);
ab = _e342;
let _e343 = gA;
let _e348 = clamp((dot((_e339 - _e343), _e342) / dot(_e342, _e342)), 0f, 1f);
let _e349 = gA;
let _e352 = ((_e339 - _e349) - (_e342 * _e348));
off = _e352;
let _e353 = length(_e352);
let _e355 = off[0u];
let _e357 = ab[1u];
let _e360 = off[1u];
let _e362 = ab[0u];
let _e368 = (*P_1)[1u];
let _e371 = given.uOwn[2i];
if (_e371 != 0f) {
let _e373 = gTall;
phi_4386_ = (_e373 * 0.52325577f);
} else {
phi_4386_ = 0.45f;
}
let _e377 = phi_4386_;
let _e381 = ((_e368 - _e377) / (0.07f + (0.3f * _e348)));
param_24 = (2f + (((select(-1f, 1f, (((_e355 * _e357) - (_e360 * _e362)) > 0f)) * _e353) * 30f) / (0.25f + _e348)));
let _e387 = spectrum_f((&param_24));
let _e389 = given.uLevel;
let _e392 = given.uHits;
let _e411 = given.uTime;
let _e414 = given.uTravel;
let _e416 = ((_e411 * 0.2f) + (_e414 * 0.08f));
let _e418 = q_5[0u];
let _e420 = (*P_1)[1u];
param_25 = (2f + (2.5f * sin((((_e418 * 5f) + (_e420 * 3f)) + _e416))));
let _e427 = spectrum_f((&param_25));
let _e429 = (*P_1)[1u];
param_26 = ((_e339 * 5f) + vec2((_e429 * 1.5f)));
param_27 = _e416;
let _e433 = lines_f((&param_26), (&param_27));
return ((mix((vec3<f32>(1f, 0.93f, 0.8f) * ((0.6f + _e389) + (2f * _e392))), (_e387 * 1.5f), vec3((_e348 * _e348))) * exp((((-(_e353) * _e353) / (0.0012f + ((0.012f * _e348) * _e348))) - (_e381 * _e381)))) + ((_e427 * _e433) * (0.45f + (1.4f * _e392))));
}
fn glassAt_f(ro: ptr<function, vec3<f32>>, rd: ptr<function, vec3<f32>>, inside: ptr<function, bool>, n: ptr<function, vec3<f32>>, edge: ptr<function, f32>) -> f32 {
var phi_4356_: f32;
var phi_4355_: vec3<f32>;
var phi_4354_: f32;
var phi_4353_: f32;
var phi_4352_: f32;
var phi_4351_: vec3<f32>;
var phi_4350_: i32;
var phi_4357_: vec3<f32>;
var phi_4374_: f32;
var phi_4371_: f32;
var phi_4367_: vec3<f32>;
var phi_4385_: f32;
var phi_4382_: vec3<f32>;
var phi_4378_: f32;
var phi_4383_: f32;
var phi_4379_: vec3<f32>;
var phi_4376_: f32;
var phi_4373_: f32;
var phi_4370_: f32;
var phi_4366_: vec3<f32>;
var local_2: vec3<f32>;
var local_3: f32;
var local_4: f32;
var local_5: f32;
var local_6: vec3<f32>;
var local_7: f32;
var local_8: f32;
var local_9: f32;
var local_10: f32;
var local_11: f32;
var local_12: f32;
var local_13: f32;
var local_14: f32;
var local_15: f32;
var local_16: vec3<f32>;
var local_17: f32;
var local_18: f32;
var local_19: f32;
var local_20: vec3<f32>;
phi_4356_ = 100000f;
phi_4355_ = vec3<f32>(0f, 0f, 0f);
phi_4354_ = 100000f;
phi_4353_ = -100000f;
phi_4352_ = -100000f;
phi_4351_ = vec3<f32>(0f, 0f, 0f);
phi_4350_ = 0i;
loop {
let _e336 = phi_4356_;
let _e338 = phi_4355_;
let _e340 = phi_4354_;
let _e342 = phi_4353_;
let _e344 = phi_4352_;
let _e346 = phi_4351_;
let _e348 = phi_4350_;
local_2 = _e338;
local_3 = _e336;
local_4 = _e340;
local_5 = _e340;
local_6 = _e346;
local_7 = _e344;
local_8 = _e342;
local_9 = _e340;
local_10 = _e344;
local_11 = _e344;
local_12 = _e340;
local_13 = _e344;
local_14 = _e344;
if (_e348 < 4i) {
let _e350 = gTurn;
let _e353 = f32(_e348);
let _e356 = (((_e350 * 0.5f) + 0.35f) + (_e353 * 2.0943952f));
let _e357 = (_e348 < 3i);
if _e357 {
phi_4357_ = vec3<f32>(cos(_e356), 0f, sin(_e356));
} else {
phi_4357_ = vec3<f32>(0f, 1f, 0f);
}
let _e362 = phi_4357_;
let _e363 = gTall;
let _e365 = (*rd);
let _e366 = dot(_e365, _e362);
let _e367 = (*ro);
let _e371 = (-((dot(_e367, _e362) - select(_e363, 0.34f, _e357))) / _e366);
if (_e366 < 0f) {
if (_e371 > _e344) {
phi_4374_ = _e344;
phi_4371_ = _e371;
phi_4367_ = _e362;
} else {
phi_4374_ = max(_e342, _e371);
phi_4371_ = _e344;
phi_4367_ = _e346;
}
let _e376 = phi_4374_;
let _e378 = phi_4371_;
let _e380 = phi_4367_;
phi_4383_ = _e336;
phi_4379_ = _e338;
phi_4376_ = _e340;
phi_4373_ = _e376;
phi_4370_ = _e378;
phi_4366_ = _e380;
} else {
if (_e371 < _e340) {
phi_4385_ = _e340;
phi_4382_ = _e362;
phi_4378_ = _e371;
} else {
phi_4385_ = min(_e336, _e371);
phi_4382_ = _e338;
phi_4378_ = _e340;
}
let _e384 = phi_4385_;
let _e386 = phi_4382_;
let _e388 = phi_4378_;
phi_4383_ = _e384;
phi_4379_ = _e386;
phi_4376_ = _e388;
phi_4373_ = _e342;
phi_4370_ = _e344;
phi_4366_ = _e346;
}
let _e390 = phi_4383_;
let _e392 = phi_4379_;
let _e394 = phi_4376_;
let _e396 = phi_4373_;
let _e398 = phi_4370_;
let _e400 = phi_4366_;
local_15 = _e390;
local_16 = _e392;
local_17 = _e394;
local_18 = _e396;
local_19 = _e398;
local_20 = _e400;
continue;
} else {
break;
}
continuing {
let _e439 = local_15;
phi_4356_ = _e439;
let _e442 = local_16;
phi_4355_ = _e442;
let _e445 = local_17;
phi_4354_ = _e445;
let _e448 = local_18;
phi_4353_ = _e448;
let _e451 = local_19;
phi_4352_ = _e451;
let _e454 = local_20;
phi_4351_ = _e454;
phi_4350_ = (_e348 + 1i);
}
}
let _e402 = (*inside);
if _e402 {
let _e404 = local_2;
(*n) = _e404;
let _e406 = local_3;
let _e408 = local_4;
(*edge) = (_e406 - _e408);
let _e411 = local_5;
return _e411;
}
let _e413 = local_6;
(*n) = _e413;
let _e415 = local_7;
let _e417 = local_8;
let _e420 = local_9;
let _e422 = local_10;
(*edge) = min((_e415 - _e417), (_e420 - _e422));
let _e426 = local_11;
let _e428 = local_12;
let _e431 = local_13;
let _e435 = local_14;
return select(-1f, _e435, ((_e426 < _e428) && (_e431 > 0f)));
}
fn room_f(ro_1: ptr<function, vec3<f32>>, rd_1: ptr<function, vec3<f32>>, t_1: ptr<function, f32>) -> vec3<f32> {
var P_2: vec3<f32>;
var param_28: vec2<f32>;
var fa: vec3<f32>;
var param_29: vec2<f32>;
var param_30: vec3<f32>;
var param_31: vec2<f32>;
var param_32: vec3<f32>;
var param_33: vec2<f32>;
var param_34: vec3<f32>;
var phi_4345_: f32;
var phi_4346_: f32;
var phi_4349_: f32;
var phi_4347_: f32;
var phi_4348_: vec3<f32>;
let _e343 = (*rd_1)[1u];
if (_e343 < 0f) {
let _e346 = (*ro_1)[1u];
let _e348 = (*rd_1)[1u];
phi_4345_ = (-(_e346) / _e348);
} else {
phi_4345_ = 100000f;
}
let _e351 = phi_4345_;
let _e353 = (*rd_1)[2u];
if (_e353 > 0f) {
let _e356 = (*ro_1)[2u];
let _e358 = (*rd_1)[2u];
phi_4346_ = ((4.6f - _e356) / _e358);
} else {
phi_4346_ = 100000f;
}
let _e361 = phi_4346_;
(*t_1) = min(_e351, _e361);
let _e363 = (*ro_1);
let _e364 = (*rd_1);
let _e365 = (*t_1);
let _e368 = (_e363 + (_e364 * min(_e365, 50f)));
P_2 = _e368;
let _e371 = given.uOwn[0i];
if (_e371 > 0f) {
let _e373 = (_e351 < _e361);
if _e373 {
let _e375 = P_2[2u];
phi_4349_ = (4.6f - _e375);
} else {
let _e378 = P_2[1u];
phi_4349_ = _e378;
}
let _e380 = phi_4349_;
let _e389 = (*t_1);
let _e395 = _e368.xz;
let _e396 = dot(_e395, _e395);
let _e403 = given.uOwn[7i];
let _e411 = P_2[1u];
param_28 = ((_e395 * 9f) + vec2((_e411 * 7f)));
let _e415 = noise_ff((&param_28));
param_29 = _e395;
let _e419 = fans_f((&param_29));
fa = _e419;
let _e421 = fa[0u];
let _e423 = fa[1u];
let _e425 = fa[2u];
param_30 = _e368;
let _e430 = reach_f((&param_30));
let _e431 = (clamp((1.9f * max(_e421, max(_e423, _e425))), 0f, 1f) * _e430);
param_31 = _e395;
let _e432 = fans_f((&param_31));
param_32 = _e368;
let _e433 = reach_f((&param_32));
let _e436 = (*t_1);
let _e441 = (*t_1);
let _e445 = fa[0u];
let _e446 = fa[1u];
let _e447 = fa[2u];
return mix((_e432 * (((_e433 * select(0.85f, 0.5f, _e373)) * exp((_e436 * -0.02f))) * step(_e441, 10000f))), ((((((((vec3<f32>(1.75f, 1.68f, 1.55f) * _e371) * select(0.74f, 0.95f, _e373)) * (1f - (0.28f * exp((-1.1f * _e380))))) * exp((-0.018f * _e389))) * (1f - (((0.45f * step(_e351, _e361)) * exp((_e396 * -2.4f))) * (1f + min(_e403, 0f))))) * (0.97f + (0.06f * _e415))) * mix(vec3<f32>(1f, 1f, 1f), (_e419 / vec3(max(max(_e445, max(_e446, _e447)), 0.02f))), vec3((0.95f * _e431)))) * (1f + (0.2f * _e431))), vec3(_e371));
}
phi_4348_ = vec3<f32>(0f, 0f, 0f);
if (_e371 < 0f) {
let _e466 = given.uKind[0i];
if (_e351 < _e361) {
let _e469 = (*t_1);
phi_4347_ = (0.1f + (0.1f * exp((-0.2f * _e469))));
} else {
let _e475 = P_2[1u];
phi_4347_ = (0.1f + (0.34f * exp((-0.9f * _e475))));
}
let _e481 = phi_4347_;
let _e483 = (*t_1);
let _e488 = given.uLevel;
phi_4348_ = ((((_e466 * -(_e371)) * _e481) * exp((-0.015f * _e483))) * (0.8f + (0.5f * _e488)));
}
let _e493 = phi_4348_;
param_33 = _e368.xz;
let _e495 = fans_f((&param_33));
param_34 = _e368;
let _e496 = reach_f((&param_34));
let _e500 = (*t_1);
let _e505 = (*t_1);
return (_e493 + (_e495 * (((_e496 * select(0.85f, 0.5f, (_e351 < _e361))) * exp((_e500 * -0.02f))) * step(_e505, 10000f))));
}
fn beamRoom_f(p_6: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_35: vec3<f32>;
var param_36: vec3<f32>;
var param_37: f32;
var param_38: vec3<f32>;
var param_39: vec3<f32>;
var param_40: bool;
var param_41: vec3<f32>;
var param_42: f32;
var param_43: vec3<f32>;
var param_44: vec3<f32>;
var param_45: bool;
var param_46: vec3<f32>;
var param_47: f32;
var P_3: vec3<f32>;
var param_48: vec3<f32>;
var param_49: vec3<f32>;
var param_50: bool;
var param_51: vec3<f32>;
var param_52: f32;
var param_53: vec3<f32>;
var param_54: vec3<f32>;
var param_55: f32;
var param_56: vec3<f32>;
var param_57: vec3<f32>;
var param_58: f32;
var param_59: vec2<f32>;
var param_60: f32;
var param_61: vec2<f32>;
var param_62: vec2<f32>;
var param_63: vec3<f32>;
var param_64: vec3<f32>;
var param_65: vec3<f32>;
var phi_4388_: vec3<f32>;
var phi_4387_: vec3<f32>;
var phi_4390_: vec3<f32>;
var phi_4389_: vec3<f32>;
var phi_4419_: f32;
var phi_4415_: vec3<f32>;
var phi_4411_: vec3<f32>;
var phi_4399_: f32;
var phi_4391_: i32;
var phi_1752_: bool;
var phi_4474_: f32;
var phi_4472_: vec3<f32>;
var phi_4470_: vec3<f32>;
var phi_4464_: f32;
var phi_4418_: f32;
var phi_4414_: vec3<f32>;
var phi_4410_: vec3<f32>;
var phi_4398_: f32;
var phi_1770_: bool;
var phi_4396_: f32;
var phi_4420_: vec3<f32>;
var phi_4428_: vec3<f32>;
var phi_4422_: f32;
var phi_4456_: f32;
var phi_4425_: vec3<f32>;
var phi_4424_: i32;
var phi_4457_: vec3<f32>;
var local_21: vec3<f32>;
var phi_4429_: f32;
var phi_4450_: vec3<f32>;
var phi_4435_: i32;
var phi_2180_: bool;
var phi_4437_: vec3<f32>;
var phi_4444_: f32;
var phi_4445_: f32;
var local_22: vec3<f32>;
var local_23: f32;
var local_24: vec3<f32>;
var local_25: vec3<f32>;
var local_26: f32;
var local_27: f32;
var local_28: vec3<f32>;
var local_29: vec3<f32>;
var local_30: f32;
var local_31: vec3<f32>;
var local_32: vec3<f32>;
let _e364 = given.uTime;
let _e367 = (0.1f * sin((_e364 * 0.05f)));
let _e368 = (_e367 - 0.5f);
let _e375 = cos(_e368);
let _e379 = (vec3<f32>(1.75f, 0.5f, 2.3f) + vec3<f32>((sin(_e368) * 7f), (1.55f + (0.15f * sin((_e364 * 0.04f)))), (_e375 * -7f)));
let _e382 = given.uOwn[5i];
phi_4388_ = _e379;
phi_4387_ = vec3<f32>(1.75f, 0.5f, 2.3f);
if (_e382 > 0f) {
let _e384 = vec3(_e382);
let _e385 = mix(vec3<f32>(1.75f, 0.5f, 2.3f), vec3<f32>(1.2f, 0.2f, 1.5f), _e384);
phi_4388_ = mix(_e379, (_e385 + vec3<f32>((0.25f * sin(_e367)), 7.2f, -1.6f)), _e384);
phi_4387_ = _e385;
}
let _e392 = phi_4388_;
let _e394 = phi_4387_;
phi_4390_ = _e392;
phi_4389_ = _e394;
if (_e382 < 0f) {
let _e396 = gTall;
let _e403 = vec3(-(_e382));
let _e404 = mix(_e394, vec3<f32>(0.55f, (0.62f + (0.4f * max((_e396 - 0.86f), 0f))), 0.8f), _e403);
let _e405 = (_e367 - 0.35f);
let _e408 = cos(_e405);
phi_4390_ = mix(_e392, (_e404 + vec3<f32>((sin(_e405) * 3.1f), -0.05f, (_e408 * -3.1f))), _e403);
phi_4389_ = _e404;
}
let _e415 = phi_4390_;
let _e417 = phi_4389_;
let _e419 = normalize((_e417 - _e415));
let _e421 = normalize(cross(vec3<f32>(0f, 1f, 0f), _e419));
let _e425 = (*p_6)[0u];
let _e429 = (*p_6)[1u];
let _e432 = normalize((((_e419 * 1.3f) + (_e421 * _e425)) + (cross(_e419, _e421) * _e429)));
param_35 = _e415;
param_36 = _e432;
let _e433 = room_f((&param_35), (&param_36), (&param_37));
let _e434 = param_37;
param_38 = _e415;
param_39 = _e432;
param_40 = false;
let _e435 = glassAt_f((&param_38), (&param_39), (&param_40), (&param_41), (&param_42));
let _e436 = param_41;
let _e437 = param_42;
let _e440 = given.uOwn[7i];
phi_4418_ = _e437;
phi_4414_ = vec3<f32>(0f, 0f, 0f);
phi_4410_ = _e436;
phi_4398_ = _e435;
if (_e440 > 0f) {
phi_4419_ = _e437;
phi_4415_ = vec3<f32>(0f, 0f, 0f);
phi_4411_ = _e436;
phi_4399_ = _e435;
phi_4391_ = 1i;
loop {
let _e443 = phi_4419_;
let _e445 = phi_4415_;
let _e447 = phi_4411_;
let _e449 = phi_4399_;
let _e451 = phi_4391_;
local_27 = _e443;
local_28 = _e445;
local_29 = _e447;
local_30 = _e449;
if (_e451 < 3i) {
let _e454 = gRow[0u];
let _e456 = gRow[1u];
let _e460 = (vec3<f32>(_e454, 0f, _e456) * (f32(_e451) * _e440));
param_43 = (_e415 - _e460);
param_44 = _e432;
param_45 = false;
let _e462 = glassAt_f((&param_43), (&param_44), (&param_45), (&param_46), (&param_47));
let _e463 = param_46;
let _e464 = param_47;
let _e465 = (_e462 > 0f);
phi_1752_ = _e465;
if _e465 {
phi_1752_ = ((_e449 < 0f) || (_e462 < _e449));
}
let _e470 = phi_1752_;
phi_4474_ = _e443;
phi_4472_ = _e445;
phi_4470_ = _e447;
phi_4464_ = _e449;
if _e470 {
phi_4474_ = _e464;
phi_4472_ = _e460;
phi_4470_ = _e463;
phi_4464_ = _e462;
}
let _e472 = phi_4474_;
let _e474 = phi_4472_;
let _e476 = phi_4470_;
let _e478 = phi_4464_;
local_23 = _e472;
local_24 = _e474;
local_25 = _e476;
local_26 = _e478;
continue;
} else {
break;
}
continuing {
let _e805 = local_23;
phi_4419_ = _e805;
let _e808 = local_24;
phi_4415_ = _e808;
let _e811 = local_25;
phi_4411_ = _e811;
let _e814 = local_26;
phi_4399_ = _e814;
phi_4391_ = (_e451 + 1i);
}
}
let _e823 = local_27;
phi_4418_ = _e823;
let _e826 = local_28;
phi_4414_ = _e826;
let _e829 = local_29;
phi_4410_ = _e829;
let _e832 = local_30;
phi_4398_ = _e832;
}
let _e481 = phi_4418_;
let _e483 = phi_4414_;
let _e485 = phi_4410_;
let _e487 = phi_4398_;
let _e488 = (_e440 < 0f);
phi_1770_ = _e488;
if _e488 {
phi_1770_ = (_e440 < -0.98f);
}
let _e491 = phi_1770_;
phi_4396_ = _e487;
if _e491 {
phi_4396_ = -1f;
}
let _e493 = phi_4396_;
phi_4428_ = _e433;
phi_4422_ = _e434;
if ((_e493 > 0f) && (_e493 < _e434)) {
let _e498 = (_e415 + (_e432 * _e493));
P_3 = _e498;
let _e504 = (0.96f * pow((1f - clamp(dot(-(_e432), _e485), 0f, 1f)), 5f));
let _e506 = refract(_e432, _e485, 0.6756757f);
let _e507 = (_e498 - _e483);
param_48 = (_e507 + (_e506 * 0.001f));
param_49 = _e506;
param_50 = true;
let _e510 = glassAt_f((&param_48), (&param_49), (&param_50), (&param_51), (&param_52));
let _e511 = param_51;
let _e512 = param_52;
let _e513 = (_e506 * _e510);
let _e515 = -(_e511);
let _e516 = refract(_e506, _e515, 1.48f);
let _e519 = select(0f, 1f, (dot(_e516, _e516) < 0.5f));
param_53 = (_e498 + _e513);
param_54 = mix(_e516, reflect(_e506, _e515), vec3(_e519));
let _e523 = room_f((&param_53), (&param_54), (&param_55));
let _e524 = (0.96f - _e504);
param_56 = (_e507 + (_e513 * 0.3f));
let _e530 = within_f((&param_56));
param_57 = (_e507 + (_e513 * 0.7f));
let _e533 = within_f((&param_57));
let _e539 = given.uOwn[0i];
let _e547 = given.uLevel;
let _e551 = given.uCue;
let _e555 = P_3[1u];
let _e557 = gTall;
param_58 = (((3f * _e555) / _e557) + 0.5f);
let _e560 = spectrum_f((&param_58));
let _e576 = (((((_e523 * _e524) * mix(0.9f, 0.5f, _e519)) + ((((_e530 + _e533) * _e510) * 1.3f) * (1f - (0.45f * max(_e539, 0f))))) + (((vec3<f32>(0.6f, 0.75f, 1f) * ((0.25f + (0.6f * _e547)) + _e551)) + (_e560 * 0.6f)) * (smoothstep((_e493 * 0.012f), (_e493 * 0.004f), _e481) + ((0.5f * smoothstep(0.02f, 0f, _e512)) * _e524)))) + ((vec3<f32>(0.6f, 0.75f, 1f) * (0.012f + (0.07f * (0.04f + _e504)))) * (0.5f + _e547)));
if _e488 {
phi_4420_ = mix(_e576, _e433, vec3(-(_e440)));
} else {
phi_4420_ = _e576;
}
let _e581 = phi_4420_;
phi_4428_ = _e581;
phi_4422_ = _e493;
}
let _e583 = phi_4428_;
let _e585 = phi_4422_;
let _e587 = gl_FragCoord_1[0u];
let _e590 = given.uRes[1u];
let _e592 = gl_FragCoord_1[1u];
let _e594 = gl_FragCoord_1;
param_59 = (vec4<f32>(_e587, (_e590 - _e592), _e594.z, _e594.w).xy + vec2((fract((_e364 * 1.7f)) * 43f)));
let _e605 = grain_f((&param_59));
let _e608 = given.uOwn[6i];
phi_4456_ = _e605;
if (_e608 < 0f) {
param_60 = 0.5f;
let _e610 = rot_f((&param_60));
let _e611 = (*p_6);
param_61 = (floor(((_e610 * _e611) * vec2<f32>(86.95652f, 86.95652f))) + vec2<f32>(200f, 200f));
let _e616 = hash21_f((&param_61));
phi_4456_ = mix(_e605, _e616, min((-4f * _e608), 1f));
}
let _e621 = phi_4456_;
let _e623 = (min(_e585, 14f) * 0.14285715f);
phi_4425_ = vec3<f32>(0f, 0f, 0f);
phi_4424_ = 0i;
loop {
let _e625 = phi_4425_;
let _e627 = phi_4424_;
local_21 = _e625;
if (_e627 < 7i) {
let _e633 = (_e415 + (_e432 * ((f32(_e627) + _e621) * _e623)));
param_62 = _e633.xz;
let _e635 = fans_f((&param_62));
param_63 = _e633;
let _e636 = reach_f((&param_63));
let _e637 = (_e635 * _e636);
let _e640 = given.uOwn[4i];
phi_4457_ = _e637;
if (_e640 > 0f) {
param_64 = ((_e633 * vec3<f32>(1.3f, 1.1f, 1.3f)) + (vec3<f32>(-0.05f, -0.06f, 0.03f) * _e364));
let _e645 = noise_f((&param_64));
param_65 = ((_e633 * 3.1f) + (vec3<f32>(0.04f, -0.09f, 0.02f) * _e364));
let _e649 = noise_f((&param_65));
phi_4457_ = (_e637 * (1f + (_e640 * ((2f * smoothstep(0.45f, 1.05f, (_e645 + (0.5f * _e649)))) - 0.45f))));
}
let _e659 = phi_4457_;
local_31 = (_e625 + _e659);
continue;
} else {
break;
}
continuing {
let _e841 = local_31;
phi_4425_ = _e841;
phi_4424_ = (_e627 + 1i);
}
}
let _e663 = local_21;
let _e668 = given.uOwn[4i];
let _e675 = given.uOwn[3i];
let _e686 = given.uOwn[0i];
let _e693 = gA[0u];
let _e696 = given.uOwn[2i];
if (_e696 != 0f) {
let _e698 = gTall;
phi_4429_ = (_e698 * 0.52325577f);
} else {
phi_4429_ = 0.45f;
}
let _e702 = phi_4429_;
let _e704 = gA[1u];
let _e707 = gIn[0u];
let _e709 = gIn[1u];
let _e710 = vec3<f32>(_e707, 0f, _e709);
let _e711 = (_e415 - vec3<f32>(_e693, _e702, _e704));
let _e712 = dot(_e432, _e710);
let _e714 = (1f - (_e712 * _e712));
phi_4450_ = (_e583 + ((((((_e663 * _e623) * 0.34f) * (1f + (0.4f * max(_e668, 0f)))) * (1f - (0.65f * max(_e675, 0f)))) * (1f + (0.97f * min(_e668, 0f)))) * (1f - (0.85f * max(_e686, 0f)))));
phi_4435_ = 0i;
loop {
let _e716 = phi_4450_;
let _e718 = phi_4435_;
local_22 = _e716;
if (_e718 < 3i) {
let _e720 = (_e718 > 0i);
phi_2180_ = _e720;
if _e720 {
phi_2180_ = (_e440 <= 0f);
}
let _e723 = phi_2180_;
if _e723 {
break;
}
let _e725 = gRow[0u];
let _e727 = gRow[1u];
phi_4437_ = (_e711 - (vec3<f32>(_e725, 0f, _e727) * (f32(_e718) * _e440)));
if (_e718 == 0i) {
phi_4437_ = _e711;
}
let _e735 = phi_4437_;
let _e736 = dot(_e432, _e735);
let _e737 = dot(_e710, _e735);
let _e740 = (((_e712 * _e737) - _e736) / _e714);
let _e743 = ((_e737 - (_e712 * _e736)) / _e714);
let _e748 = length(((_e735 + (_e432 * _e740)) - (_e710 * _e743)));
let _e749 = gPulse;
let _e750 = (_e743 - _e749);
let _e759 = (((step(_e740, _e585) * smoothstep(0.02f, -0.06f, _e743)) * exp((_e743 * 0.1f))) / sqrt(_e714));
phi_4444_ = _e759;
if _e720 {
phi_4444_ = (_e759 * (_e440 * smoothstep(-1.75f, -0.9f, _e743)));
}
let _e764 = phi_4444_;
phi_4445_ = _e764;
if _e488 {
phi_4445_ = (_e764 * (1f + _e440));
}
let _e768 = phi_4445_;
let _e771 = given.uLevel;
let _e776 = (-(_e748) * _e748);
let _e786 = given.uHits;
local_32 = (_e716 + ((((vec3<f32>(1f, 0.92f, 0.78f) * _e768) * (0.55f + (0.8f * _e771))) * ((exp((_e776 * 555.55554f)) * 1.2f) + (0.07f * exp((_e776 * 50f))))) * (1f + ((5f * sqrt(_e786)) * exp(((_e750 * -2.2222223f) * (_e750 * 2.2222223f)))))));
continue;
} else {
break;
}
continuing {
let _e848 = local_32;
phi_4450_ = _e848;
phi_4435_ = (_e718 + 1i);
}
}
let _e798 = local_22;
return _e798;
}
fn rich_f(c_6: ptr<function, vec3<f32>>, k: ptr<function, f32>) -> vec3<f32> {
let _e332 = (*c_6);
let _e335 = (*c_6);
let _e336 = (*k);
return max(mix(vec3(dot(_e332, vec3<f32>(0.3f, 0.59f, 0.11f))), _e335, vec3(_e336)), vec3<f32>(0f, 0f, 0f));
}
fn filmHue_f(ph: ptr<function, f32>) -> vec3<f32> {
var param_66: vec3<f32>;
var param_67: f32;
var phi_4485_: vec3<f32>;
var phi_4484_: i32;
var phi_4486_: i32;
var phi_4487_: i32;
var phi_4488_: i32;
var local_33: vec3<f32>;
var local_34: vec3<f32>;
let _e333 = (*ph);
phi_4485_ = vec3<f32>(0f, 0f, 0f);
phi_4484_ = 0i;
loop {
let _e337 = phi_4485_;
let _e339 = phi_4484_;
local_33 = _e337;
if (_e339 < 5i) {
let _e343 = abs(((fract(_e333) * 5f) - f32(_e339)));
let _e345 = min(_e343, (5f - _e343));
if (_e339 == 0i) {
phi_4488_ = 1i;
} else {
if (_e339 == 1i) {
phi_4487_ = 0i;
} else {
if (_e339 == 2i) {
phi_4486_ = 3i;
} else {
phi_4486_ = select(4i, 2i, (_e339 == 3i));
}
let _e352 = phi_4486_;
phi_4487_ = _e352;
}
let _e354 = phi_4487_;
phi_4488_ = _e354;
}
let _e356 = phi_4488_;
let _e359 = given.uKind[_e356];
param_66 = _e359;
param_67 = 2.2f;
let _e360 = rich_f((&param_66), (&param_67));
local_34 = (_e337 + (_e360 * exp(((-(_e345) * _e345) * 2.6f))));
continue;
} else {
break;
}
continuing {
let _e372 = local_34;
phi_4485_ = _e372;
phi_4484_ = (_e339 + 1i);
}
}
let _e369 = local_33;
return _e369;
}
fn sheetAt_f(i: ptr<function, i32>, xz: ptr<function, vec2<f32>>, q_6: ptr<function, vec2<f32>>) -> f32 {
var param_68: f32;
var d2_: vec2<f32>;
var dd: vec2<f32>;
var phi_4482_: vec2<f32>;
var phi_4483_: f32;
let _e336 = (*xz);
let _e337 = gPivot;
let _e339 = (*i);
let _e341 = gStep;
param_68 = (0.32f - (f32(_e339) * _e341));
let _e344 = rot_f((&param_68));
(*q_6) = (((_e336 - _e337) * _e344) - vec2<f32>(1.75f, 0.85f));
let _e349 = given.uOwn[1i];
if (_e349 > 0f) {
let _e352 = (*q_6);
(*q_6) = (_e352 + (vec2<f32>(0.75f, 0.85f) * _e349));
let _e356 = (*q_6);
(*q_6) = (_e356 * (1f + (0.7f * _e349)));
}
if (_e349 < 0f) {
let _e359 = (*i);
let _e365 = (*q_6);
(*q_6) = (_e365 + (((vec2<f32>(0.3f, 0.46f) * (f32(_e359) - 2.5f)) - vec2<f32>(0f, 0.1f)) * _e349));
}
let _e367 = gMany;
let _e368 = (*i);
let _e373 = (1.6f * (1f - clamp((_e367 - f32(_e368)), 0f, 1f)));
let _e376 = given.uOwn[2i];
if (_e376 != 0f) {
let _e378 = abs(_e376);
let _e379 = (_e376 > 0f);
if _e379 {
phi_4482_ = mix(vec2<f32>(2.1f, 1.25f), vec2<f32>(1.35f, 1.35f), vec2(_e378));
} else {
phi_4482_ = mix(vec2<f32>(2.1f, 1.25f), vec2<f32>(2.7f, 0.34f), vec2(_e378));
}
let _e385 = phi_4482_;
if _e379 {
phi_4483_ = mix(0.3f, 1.35f, _e378);
} else {
phi_4483_ = mix(0.3f, 0.06f, _e378);
}
let _e389 = phi_4483_;
let _e390 = (*q_6);
let _e394 = ((abs(_e390) - _e385) + vec2(_e389));
d2_ = _e394;
let _e398 = d2_[0u];
let _e400 = d2_[1u];
return (((length(max(_e394, vec2<f32>(0f, 0f))) + min(max(_e398, _e400), 0f)) - _e389) + _e373);
}
let _e406 = (*q_6);
let _e407 = abs(_e406);
let _e409 = (_e407 + vec2<f32>(-1.8f, -0.95f));
dd = _e409;
let _e413 = dd[0u];
let _e415 = dd[1u];
return (((length(max(_e409, vec2<f32>(0f, 0f))) + min(max(_e413, _e415), 0f)) - 0.3f) + _e373);
}
fn sheetLight_f(ro_2: ptr<function, vec3<f32>>, rd_2: ptr<function, vec3<f32>>, P_4: ptr<function, vec3<f32>>, hq: ptr<function, vec2<f32>>, hi: ptr<function, f32>, hd: ptr<function, f32>, lv: ptr<function, array<f32, 5>>) -> vec3<f32> {
var wv: vec2<f32>;
var param_69: vec2<f32>;
var param_70: vec2<f32>;
var rr: vec3<f32>;
var param_71: f32;
var param_72: vec3<f32>;
var param_73: f32;
var param_74: f32;
var param_75: i32;
var param_76: vec2<f32>;
var param_77: vec2<f32>;
var param_78: f32;
var param_79: f32;
var phi_4495_: f32;
var phi_4496_: f32;
var phi_4498_: f32;
var phi_4497_: f32;
var phi_4499_: f32;
var phi_4512_: f32;
var phi_4501_: f32;
var phi_4500_: i32;
var phi_4513_: f32;
var phi_4516_: f32;
var phi_4515_: f32;
var phi_4514_: vec3<f32>;
var local_35: f32;
var phi_4520_: f32;
var local_36: f32;
let _e350 = (*hi);
let _e351 = (_e350 * 2f);
let _e358 = (*lv)[i32((_e351 - (floor((_e351 / 5f)) * 5f)))];
let _e360 = given.uTime;
let _e363 = given.uTravel;
let _e366 = (*P_4);
let _e369 = (*hi);
let _e373 = vec2(((_e360 * 0.05f) + (_e363 * 0.02f)));
param_69 = (((_e366.xz * 0.6f) + vec2((_e369 * 3.1f))) + _e373);
let _e375 = noise_ff((&param_69));
let _e377 = (*P_4);
let _e380 = (*hi);
param_70 = ((((_e377.xz * 0.6f) + vec2((_e380 * 5.7f))) - _e373) + vec2<f32>(9f, 9f));
let _e386 = noise_ff((&param_70));
wv = vec2<f32>((_e375 - 0.5f), (_e386 - 0.5f));
let _e390 = wv[0u];
let _e393 = wv[1u];
let _e396 = normalize(vec3<f32>((_e390 * 0.22f), 1f, (_e393 * 0.22f)));
let _e397 = (*rd_2);
let _e401 = (*rd_2);
let _e402 = reflect(_e401, _e396);
rr = _e402;
let _e403 = (*P_4);
let _e405 = gPivot;
let _e409 = given.uHits;
let _e412 = (length((_e403.xz - _e405)) - ((1f - _e409) * 6f));
let _e418 = (sqrt(_e409) * exp(((-(_e412) * _e412) * 1.6f)));
let _e419 = (*hi);
let _e422 = (*hq)[0u];
let _e426 = (*hq)[1u];
let _e429 = wv[0u];
let _e430 = wv[1u];
let _e437 = given.uLoop;
let _e441 = (1f - clamp(dot(_e396, -(_e397)), 0f, 1f));
let _e444 = ((((((((_e419 * 0.23f) + (0.22f * _e422)) + (0.1f * _e426)) + (0.5f * (_e429 + _e430))) + (0.35f * _e358)) + _e437) + (0.3f * _e418)) + ((1.9f * _e441) * _e441));
let _e447 = given.uOwn[3i];
phi_4495_ = _e444;
if (_e447 > 0f) {
phi_4495_ = (((_e444 - _e437) * (1f + (1.8f * _e447))) + _e437);
}
let _e455 = phi_4495_;
phi_4496_ = _e455;
if (_e447 < 0f) {
let _e458 = (*hi);
phi_4496_ = (mix((_e455 - _e437), ((_e458 * 0.23f) + (0.25f * _e358)), (-0.85f * _e447)) + _e437);
}
let _e466 = phi_4496_;
let _e469 = (*hi);
let _e474 = pow((0.5f + (0.5f * cos(((_e466 * 12.566371f) + _e469)))), 1.5f);
let _e477 = given.uOwn[6i];
phi_4498_ = _e474;
phi_4497_ = _e466;
if (_e477 > 0f) {
param_71 = (_e466 * 5f);
let _e482 = cutx_f((&param_71));
phi_4498_ = mix(_e474, smoothstep(0.3f, 0.36f, _e474), _e477);
phi_4497_ = mix(_e466, (_e482 * 0.2f), _e477);
}
let _e486 = phi_4498_;
let _e488 = phi_4497_;
let _e491 = given.uKind[1i];
param_72 = _e491;
param_73 = 2f;
let _e492 = rich_f((&param_72), (&param_73));
param_74 = _e488;
let _e495 = filmHue_f((&param_74));
let _e499 = mix(((_e492 * vec3<f32>(0.25f, 0.2f, 0.9f)) * 0.5f), _e495, vec3((0.1f + (0.9f * _e486))));
let _e507 = (pow(clamp(dot(_e402, vec3<f32>(-0.17744336f, 0.42586407f, 0.8872168f)), 0f, 1f), 14f) + (0.12f * pow(clamp(dot(_e402, vec3<f32>(-0.7990019f, 0.39950094f, 0.44943854f)), 0f, 1f), 6f)));
let _e510 = given.uOwn[5i];
let _e511 = (_e510 > 0f);
phi_4499_ = _e507;
if _e511 {
phi_4499_ = mix(_e507, (0.12f + (0.75f * pow(clamp(dot(_e402, vec3<f32>(-0.0460502f, 0.921004f, 0.3868217f)), 0f, 1f), 5f))), _e510);
}
let _e519 = phi_4499_;
let _e522 = given.uOwn[0i];
phi_4512_ = _e519;
if (_e522 > 0f) {
phi_4512_ = mix(_e519, max(_e519, 0.32f), _e522);
}
let _e527 = phi_4512_;
let _e530 = (0.12f + (0.88f * pow(_e441, 2.5f)));
phi_4501_ = 1f;
phi_4500_ = 1i;
loop {
let _e532 = phi_4501_;
let _e534 = phi_4500_;
local_35 = _e532;
if (_e534 < 12i) {
let _e536 = (*hi);
let _e538 = f32(_e534);
let _e540 = gMany;
if (_e538 > _e540) {
break;
}
let _e542 = (*P_4);
let _e545 = (*hi);
let _e549 = rr[1u];
param_75 = _e534;
param_76 = (_e542.xz + (_e402.xz * (((_e538 - _e545) * 0.1f) / max(_e549, 0.08f))));
let _e554 = sheetAt_f((&param_75), (&param_76), (&param_77));
local_36 = (_e532 * (1f - ((step((_e536 + 0.5f), _e538) * 0.8f) * smoothstep(0.25f, -0.35f, _e554))));
continue;
} else {
break;
}
continuing {
let _e633 = local_36;
phi_4501_ = _e633;
phi_4500_ = (_e534 + 1i);
}
}
phi_4513_ = _e530;
if _e511 {
phi_4513_ = mix(_e530, max(_e530, 0.5f), _e510);
}
let _e564 = phi_4513_;
let _e567 = given.uOwn[4i];
let _e568 = (_e567 < 0f);
phi_4516_ = _e564;
phi_4515_ = _e527;
phi_4514_ = _e499;
if _e568 {
let _e569 = (*hi);
let _e571 = (*hq)[0u];
param_78 = ((_e569 * 0.23f) + ((0.15f * _e571) * (1f + _e447)));
let _e576 = filmHue_f((&param_78));
let _e577 = -(_e567);
let _e580 = wv[0u];
let _e581 = wv[1u];
phi_4516_ = mix(_e564, 0.5f, _e577);
phi_4515_ = mix(_e527, (0.55f + (0.1f * (_e580 + _e581))), _e577);
phi_4514_ = mix(_e499, _e576, vec3(_e577));
}
let _e588 = phi_4516_;
let _e590 = phi_4515_;
let _e592 = phi_4514_;
let _e596 = local_35;
if _e568 {
phi_4520_ = mix((0.08f + (1.5f * _e358)), (0.5f + (0.8f * _e358)), -(_e567));
} else {
phi_4520_ = (0.08f + (1.5f * _e358));
}
let _e607 = phi_4520_;
param_79 = (_e488 + 0.3f);
let _e611 = filmHue_f((&param_79));
let _e612 = (*hd);
return (((((((_e592 * _e590) * _e588) * _e596) * _e607) * 2.4f) + ((_e611 * smoothstep(-0.035f, 0f, _e612)) * ((0.06f + (0.9f * _e358)) + (1.2f * _e418)))) + (((_e592 * _e418) * 0.6f) * _e588));
}
fn films_f(p_7: ptr<function, vec2<f32>>) -> vec3<f32> {
var lv_1: array<f32, 5>;
var param_80: vec2<f32>;
var param_81: vec2<f32>;
var ro_3: vec3<f32>;
var rd_3: vec3<f32>;
var param_82: i32;
var param_83: vec2<f32>;
var param_84: vec2<f32>;
var param_85: vec2<f32>;
var over: array<f32, 12>;
var param_86: i32;
var param_87: vec2<f32>;
var param_88: vec2<f32>;
var param_89: vec3<f32>;
var param_90: vec3<f32>;
var param_91: vec3<f32>;
var param_92: vec2<f32>;
var param_93: f32;
var param_94: f32;
var param_95: array<f32, 5>;
var k_1: vec3<f32>;
var param_96: f32;
var param_97: f32;
var phi_4531_: f32;
var phi_4530_: i32;
var local_37: f32;
var local_38: f32;
var phi_4533_: vec3<f32>;
var phi_4542_: vec3<f32>;
var phi_4539_: f32;
var phi_4538_: f32;
var phi_4537_: vec2<f32>;
var phi_4536_: vec3<f32>;
var phi_4535_: f32;
var phi_4534_: i32;
var phi_4569_: f32;
var phi_4566_: f32;
var phi_4563_: vec2<f32>;
var phi_4560_: vec3<f32>;
var phi_4558_: f32;
var phi_4568_: f32;
var phi_4565_: f32;
var phi_4562_: vec2<f32>;
var phi_4559_: vec3<f32>;
var phi_4557_: f32;
var local_39: f32;
var local_40: vec3<f32>;
var local_41: vec2<f32>;
var local_42: f32;
var local_43: f32;
var phi_4547_: vec3<f32>;
var phi_4545_: vec3<f32>;
var phi_4544_: vec3<f32>;
var phi_4543_: i32;
var phi_4575_: vec3<f32>;
var phi_4574_: vec3<f32>;
var local_44: vec3<f32>;
var local_45: vec3<f32>;
var phi_4548_: vec3<f32>;
var local_46: vec3<f32>;
var local_47: f32;
let _e355 = given.uDrone;
let _e357 = given.uPad;
let _e359 = given.uTexture;
let _e361 = given.uPhrase;
let _e363 = given.uHits;
let _e364 = array<f32, 5>(_e355, _e357, _e359, _e361, _e363);
lv_1 = _e364;
let _e366 = gl_FragCoord_1[0u];
let _e369 = given.uRes[1u];
let _e371 = gl_FragCoord_1[1u];
let _e373 = gl_FragCoord_1;
let _e377 = vec4<f32>(_e366, (_e369 - _e371), _e373.z, _e373.w);
let _e380 = given.uTime;
param_80 = (_e377.xy + vec2((fract((_e380 * 3.7f)) * 61f)));
let _e386 = grain_f((&param_80));
param_81 = ((_e377.yx + vec2<f32>(31f, 31f)) + vec2((fract((_e380 * 2.9f)) * 47f)));
let _e394 = grain_f((&param_81));
let _e399 = (*p_7);
(*p_7) = (_e399 + ((vec2<f32>(_e386, _e394) - vec2<f32>(0.5f, 0.5f)) / vec2(_e369)));
gPivot = vec2<f32>(-1.55f, -0.9f);
let _e402 = given.uLevel;
let _e406 = given.uCue;
gStep = ((0.1f + (0.2f * _e402)) + (0.04f * _e406));
let _e411 = given.uOwn[7i];
let _e412 = (_e411 > 0f);
gMany = (6f + (select(4f, 6f, _e412) * _e411));
if _e412 {
let _e418 = gStep;
gStep = (_e418 * (1f - (0.45f * _e411)));
}
if (_e411 < 0f) {
let _e423 = gStep;
gStep = (_e423 * (1f - (1.3f * _e411)));
}
let _e427 = given.uOwn[1i];
if (_e427 > 0f) {
let _e429 = gStep;
let _e430 = gMany;
gStep = mix(_e429, ((6.2831855f / _e430) + (0.06f * _e402)), _e427);
let _e435 = gPivot;
gPivot = mix(_e435, vec2<f32>(0.1f, 0.5f), vec2(_e427));
}
if (_e427 < 0f) {
let _e441 = gStep;
gStep = (_e441 * (1f + (0.9f * _e427)));
let _e445 = gPivot;
gPivot = (_e445 + (vec2<f32>(0f, 0.3f) * -(_e427)));
}
let _e450 = ((0.18f * sin((_e380 * 0.05f))) + 0.15f);
let _e451 = sin(_e450);
let _e457 = cos(_e450);
ro_3 = (vec3<f32>(0.1f, 0.2f, 0.5f) + vec3<f32>((_e451 * 5.6f), (1.9f + (0.2f * sin((_e380 * 0.037f)))), (_e457 * -5.6f)));
let _e464 = given.uOwn[5i];
if (_e464 > 0f) {
let _e466 = ro_3;
ro_3 = mix(_e466, (vec3<f32>(0.1f, 0.2f, 0.5f) + vec3<f32>((1.2f * _e451), 6.4f, -1.4f)), vec3(_e464));
}
let _e472 = (_e464 < 0f);
if _e472 {
let _e473 = ro_3;
ro_3 = mix(_e473, (vec3<f32>(0.1f, 0.2f, 0.5f) + vec3<f32>((_e451 * 4.2f), 0.95f, (_e457 * -4.2f))), vec3(-(_e464)));
}
let _e481 = ro_3;
let _e483 = normalize((vec3<f32>(0.1f, 0.2f, 0.5f) - _e481));
let _e485 = normalize(cross(vec3<f32>(0f, 1f, 0f), _e483));
let _e489 = (*p_7)[0u];
let _e493 = (*p_7)[1u];
rd_3 = normalize((((_e483 * 1.5f) + (_e485 * _e489)) + (cross(_e483, _e485) * _e493)));
if _e472 {
let _e498 = rd_3[1u];
rd_3[1u] = min(_e498, -0.002f);
}
let _e501 = ro_3[1u];
let _e504 = rd_3[1u];
let _e506 = ((-0.06f - _e501) / min(_e504, -0.002f));
let _e507 = ro_3;
let _e508 = rd_3;
let _e510 = (_e507 + (_e508 * _e506));
let _e513 = given.uOwn[0i];
phi_4542_ = vec3<f32>(0f, 0f, 0f);
if (_e513 != 0f) {
phi_4531_ = 1f;
phi_4530_ = 0i;
loop {
let _e516 = phi_4531_;
let _e518 = phi_4530_;
local_37 = _e516;
local_38 = _e516;
if (_e518 < 12i) {
let _e520 = f32(_e518);
let _e521 = gMany;
if (_e520 > _e521) {
break;
}
param_82 = _e518;
param_83 = (_e510.xz + (vec2<f32>(-0.1f, 0.14f) * (0.6f + (_e520 * 0.35f))));
let _e528 = sheetAt_f((&param_82), (&param_83), (&param_84));
local_47 = (_e516 * (1f - (0.5f * smoothstep(0.22f, -0.22f, _e528))));
continue;
} else {
break;
}
continuing {
let _e738 = local_47;
phi_4531_ = _e738;
phi_4530_ = (_e518 + 1i);
}
}
param_85 = (_e510.xz * 14f);
let _e536 = noise_ff((&param_85));
let _e546 = local_37;
let _e552 = given.uKind[0i];
let _e561 = local_38;
if (_e513 > 0f) {
phi_4533_ = ((((vec3<f32>(1.7f, 1.63f, 1.5f) * (0.97f + (0.06f * _e536))) * exp((-0.06f * max((_e506 - 5f), 0f)))) * (0.3f + (0.7f * _e546))) * _e513);
} else {
phi_4533_ = ((((_e552 * (0.1f + (0.22f * exp((-0.22f * max((_e506 - 3f), 0f)))))) * (0.35f + (0.65f * _e561))) * (0.8f + (0.4f * _e402))) * -(_e513));
}
let _e573 = phi_4533_;
phi_4542_ = _e573;
}
let _e575 = phi_4542_;
phi_4539_ = 0f;
phi_4538_ = 0f;
phi_4537_ = vec2<f32>(0f, 0f);
phi_4536_ = vec3<f32>(0f, 0f, 0f);
phi_4535_ = 0f;
phi_4534_ = 11i;
loop {
let _e577 = phi_4539_;
let _e579 = phi_4538_;
let _e581 = phi_4537_;
let _e583 = phi_4536_;
let _e585 = phi_4535_;
let _e587 = phi_4534_;
local_39 = _e585;
local_40 = _e583;
local_41 = _e581;
local_42 = _e579;
local_43 = _e577;
local_46 = _e583;
if (_e587 >= 0i) {
over[_e587] = 1f;
let _e590 = f32(_e587);
let _e591 = gMany;
if (_e590 >= _e591) {
phi_4568_ = _e577;
phi_4565_ = _e579;
phi_4562_ = _e581;
phi_4559_ = _e583;
phi_4557_ = _e585;
continue;
}
let _e594 = ro_3[1u];
let _e596 = rd_3[1u];
let _e597 = (((_e590 * 0.1f) - _e594) / _e596);
let _e598 = ro_3;
let _e599 = rd_3;
let _e601 = (_e598 + (_e599 * _e597));
param_86 = _e587;
param_87 = _e601.xz;
let _e603 = sheetAt_f((&param_86), (&param_87), (&param_88));
let _e604 = param_88;
let _e605 = (_e597 > 0f);
if _e605 {
over[_e587] = _e603;
}
phi_4569_ = _e577;
phi_4566_ = _e579;
phi_4563_ = _e581;
phi_4560_ = _e583;
phi_4558_ = _e585;
if (((_e585 < 0.5f) && (_e603 < 0f)) && _e605) {
phi_4569_ = _e603;
phi_4566_ = _e590;
phi_4563_ = _e604;
phi_4560_ = _e601;
phi_4558_ = 1f;
}
let _e611 = phi_4569_;
let _e613 = phi_4566_;
let _e615 = phi_4563_;
let _e617 = phi_4560_;
let _e619 = phi_4558_;
phi_4568_ = _e611;
phi_4565_ = _e613;
phi_4562_ = _e615;
phi_4559_ = _e617;
phi_4557_ = _e619;
continue;
} else {
break;
}
continuing {
let _e621 = phi_4568_;
let _e623 = phi_4565_;
let _e625 = phi_4562_;
let _e627 = phi_4559_;
let _e629 = phi_4557_;
phi_4539_ = _e621;
phi_4538_ = _e623;
phi_4537_ = _e625;
phi_4536_ = _e627;
phi_4535_ = _e629;
phi_4534_ = (_e587 - 1i);
}
}
let _e632 = local_39;
if (_e632 < 0.5f) {
return _e575;
}
let _e634 = ro_3;
param_89 = _e634;
let _e635 = rd_3;
param_90 = _e635;
let _e637 = local_40;
param_91 = _e637;
let _e639 = local_41;
param_92 = _e639;
let _e641 = local_42;
param_93 = _e641;
let _e643 = local_43;
param_94 = _e643;
param_95 = _e364;
let _e644 = sheetLight_f((&param_89), (&param_90), (&param_91), (&param_92), (&param_93), (&param_94), (&param_95));
let _e645 = (_e513 > 0f);
phi_4547_ = _e644;
if _e645 {
phi_4547_ = (_e644 + (vec3<f32>(0.9f, 0.95f, 1f) * (_e513 * 0.05f)));
}
let _e650 = phi_4547_;
let _e653 = given.uOwn[4i];
phi_4548_ = _e650;
if (_e653 > 0f) {
phi_4545_ = vec3<f32>(0f, 0f, 0f);
phi_4544_ = vec3<f32>(1f, 1f, 1f);
phi_4543_ = 0i;
loop {
let _e656 = phi_4545_;
let _e658 = phi_4544_;
let _e660 = phi_4543_;
local_44 = _e658;
local_45 = _e656;
if (_e660 < 12i) {
let _e663 = over[_e660];
if (_e663 >= 0f) {
phi_4575_ = _e656;
phi_4574_ = _e658;
continue;
}
let _e665 = f32(_e660);
let _e666 = (_e665 * 2f);
let _e673 = lv_1[i32((_e666 - (floor((_e666 / 5f)) * 5f)))];
let _e674 = (_e665 * 0.23f);
param_96 = (_e674 + 0.2f);
let _e676 = filmHue_f((&param_96));
k_1 = _e676;
let _e678 = k_1[0u];
let _e680 = k_1[1u];
let _e682 = k_1[2u];
let _e687 = (_e676 / vec3(max(max(_e678, max(_e680, _e682)), 0.05f)));
k_1 = _e687;
param_97 = (_e674 + 0.5f);
let _e698 = filmHue_f((&param_97));
let _e699 = over[_e660];
phi_4575_ = (((_e656 * 0.82f) + (_e687 * (0.035f + (0.1f * _e673)))) + ((_e698 * smoothstep(-0.035f, 0f, _e699)) * (0.14f + (0.5f * _e673))));
phi_4574_ = (_e658 * mix(vec3<f32>(1f, 1f, 1f), (vec3<f32>(0.16f, 0.16f, 0.16f) + (_e687 * 0.84f)), vec3<f32>(0.8f, 0.8f, 0.8f)));
continue;
} else {
break;
}
continuing {
let _e707 = phi_4575_;
let _e709 = phi_4574_;
phi_4545_ = _e707;
phi_4544_ = _e709;
phi_4543_ = (_e660 + 1i);
}
}
let _e712 = local_44;
let _e716 = local_45;
phi_4548_ = mix(_e650, (((_e575 * _e712) + (_e716 * select(1.6f, 0.35f, _e645))) + (_e650 * 0.75f)), vec3(_e653));
}
let _e724 = phi_4548_;
let _e725 = ro_3;
let _e727 = local_46;
let _e731 = max((length((_e727 - _e725)) - 5f), 0f);
return (_e724 * exp((_e731 * -0.12f)));
}
fn place_f() {
var param_98: vec3<f32>;
var param_99: f32;
var param_100: vec3<f32>;
var param_101: f32;
var param_102: vec3<f32>;
var param_103: f32;
var param_104: vec3<f32>;
var param_105: f32;
var param_106: vec3<f32>;
var param_107: f32;
var phi_4328_: f32;
let _e342 = given.uKind[4i];
param_98 = _e342;
param_99 = 2.3f;
let _e343 = rich_f((&param_98), (&param_99));
let _e345 = given.uHits;
let _e347 = given.uTexture;
gCol[0i] = (_e343 * (0.16f + (1.5f * max(_e345, (0.5f * _e347)))));
let _e356 = given.uKind[2i];
param_100 = _e356;
param_101 = 2.3f;
let _e357 = rich_f((&param_100), (&param_101));
gCol[1i] = (_e357 * (0.16f + (1.5f * _e347)));
let _e364 = given.uKind[3i];
param_102 = _e364;
param_103 = 2.3f;
let _e365 = rich_f((&param_102), (&param_103));
let _e367 = given.uPhrase;
gCol[2i] = (_e365 * (0.16f + (1.5f * _e367)));
let _e374 = given.uKind[0i];
param_104 = _e374;
param_105 = 2.3f;
let _e375 = rich_f((&param_104), (&param_105));
let _e377 = given.uDrone;
gCol[3i] = (_e375 * (0.16f + (1.5f * _e377)));
let _e384 = given.uKind[1i];
param_106 = _e384;
param_107 = 2.3f;
let _e385 = rich_f((&param_106), (&param_107));
let _e387 = given.uPad;
gCol[4i] = (_e385 * (0.16f + (1.5f * _e387)));
let _e393 = given.uTime;
gTurn = (0.16f * sin((_e393 * 0.06f)));
gIn = vec2<f32>(0.97664446f, 0.21486178f);
let _e397 = gTurn;
gDir = (1f + _e397);
let _e400 = given.uLevel;
let _e406 = given.uCue;
gSpread = ((0.15f + ((0.33f * _e400) * sqrt(_e400))) + (0.08f * _e406));
gTall = 0.86f;
let _e411 = given.uOwn[2i];
if (_e411 != 0f) {
if (_e411 > 0f) {
phi_4328_ = (1f + (1.1f * _e411));
} else {
phi_4328_ = (1f + (0.72f * _e411));
}
let _e419 = phi_4328_;
let _e420 = gTall;
gTall = (_e420 * _e419);
}
gRow = vec2<f32>(1.75f, 0.55f);
let _e424 = given.uOwn[7i];
if (_e424 < 0f) {
let _e428 = gTall;
gTall = (_e428 * (1f + (0.2f * _e424)));
}
let _e432 = given.uOwn[1i];
if (_e432 > 0f) {
let _e434 = gSpread;
gSpread = mix(_e434, (1.75f + (0.35f * _e400)), _e432);
}
if (_e432 < 0f) {
let _e441 = gSpread;
gSpread = (_e441 * (1f + (0.72f * _e432)));
}
let _e443 = gIn;
gA = (-(_e443) * 0.3f);
let _e446 = gDir;
let _e448 = gDir;
gE = (vec2<f32>(cos(_e446), sin(_e448)) * 0.3f);
gPulse = (-3.5f + (9.5f * (1f - _e345)));
return;
}
fn render_f(p_8: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_108: vec2<f32>;
var param_109: vec2<f32>;
var param_110: vec3<f32>;
var gp: vec2<f32>;
var param_111: f32;
var param_112: vec2<f32>;
var phi_4578_: vec3<f32>;
var phi_4579_: vec3<f32>;
place_f();
let _e338 = given.uVar;
if (_e338 > 0.5f) {
let _e340 = (*p_8);
param_108 = _e340;
let _e341 = films_f((&param_108));
phi_4578_ = _e341;
} else {
let _e342 = (*p_8);
param_109 = _e342;
let _e343 = beamRoom_f((&param_109));
phi_4578_ = _e343;
}
let _e345 = phi_4578_;
param_110 = _e345;
let _e346 = screenOf_f((&param_110));
let _e349 = given.uOwn[6i];
phi_4579_ = _e346;
if (_e349 < 0f) {
let _e351 = dot(_e346, vec3<f32>(0.3f, 0.59f, 0.11f));
param_111 = 0.5f;
let _e352 = rot_f((&param_111));
let _e353 = (*p_8);
let _e355 = ((_e352 * _e353) * vec2<f32>(86.95652f, 86.95652f));
gp = _e355;
let _e359 = gp[0u];
let _e360 = dpdx(_e359);
let _e361 = gp[0u];
let _e362 = dpdy(_e361);
let _e367 = clamp((1.2f * length(vec2<f32>(_e360, -(_e362)))), 0.02f, 0.5f);
let _e371 = (0.62f * sqrt(clamp((1.15f * _e351), 0f, 1f)));
phi_4579_ = mix(_e346, (min(((_e346 * 1.3f) + vec3<f32>(0.03f, 0.03f, 0.03f)), vec3<f32>(1f, 1f, 1f)) * (smoothstep((_e371 + _e367), (_e371 - _e367), length((fract(_e355) - vec2<f32>(0.5f, 0.5f)))) * smoothstep(0.01f, 0.06f, _e351))), vec3(-(_e349)));
}
let _e386 = phi_4579_;
let _e389 = gl_FragCoord_1[0u];
let _e392 = given.uRes[1u];
let _e394 = gl_FragCoord_1[1u];
let _e396 = gl_FragCoord_1;
let _e410 = given.uTime;
param_112 = (floor((vec4<f32>(_e389, (_e392 - _e394), _e396.z, _e396.w).xy / vec2(max(1f, floor(((_e392 * 0.0018518518f) + 0.5f)))))) + vec2((floor((_e410 * 12f)) * 17f)));
let _e416 = grain_f((&param_112));
let _e424 = given.uOwn[0i];
return (_e386 + ((((_e386 * (_e416 - 0.5f)) * 0.2f) * (1f - dot(_e386, vec3<f32>(0.3f, 0.59f, 0.11f)))) * (1f - (0.75f * max(_e424, 0f)))));
}
fn worldStand_f(p_9: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_113: f32;
var phi_4580_: f32;
let _e334 = given.uStand[0u];
param_113 = _e334;
let _e335 = rot_f((&param_113));
let _e336 = (*p_9);
(*p_9) = (_e335 * _e336);
let _e340 = given.uBend[0u];
if (_e340 > 1.5f) {
let _e342 = (6.2831855f / _e340);
let _e343 = (*p_9);
let _e344 = length(_e343);
if (_e344 > 0.00001f) {
let _e347 = (*p_9)[1u];
let _e349 = (*p_9)[0u];
phi_4580_ = atan2(_e347, _e349);
} else {
phi_4580_ = 0f;
}
let _e352 = phi_4580_;
let _e359 = abs(((_e352 - (floor((_e352 / _e342)) * _e342)) - (3.1415927f / _e340)));
(*p_9) = (vec2<f32>(cos(_e359), sin(_e359)) * _e344);
}
let _e366 = given.uBend[1u];
let _e368 = (*p_9);
let _e369 = (*p_9);
let _e374 = (*p_9);
(*p_9) = (_e374 * max(0.2f, (1f + ((0.55f * _e366) * dot(_e368, _e369)))));
let _e378 = given.uBend[2u];
let _e381 = (*p_9)[1u];
let _e384 = given.uTime;
let _e388 = (*p_9)[1u];
let _e396 = (*p_9)[0u];
let _e401 = (*p_9)[0u];
let _e410 = (*p_9);
(*p_9) = (_e410 + (vec2<f32>((sin(((_e381 * 9f) + (_e384 * 0.53f))) + (0.6f * sin(((_e388 * 21f) - (_e384 * 0.71f))))), (sin(((_e396 * 8f) - (_e384 * 0.47f))) + (0.6f * sin(((_e401 * 19f) + (_e384 * 0.67f)))))) * (0.02f * _e378)));
let _e412 = (*p_9);
let _e415 = given.uStand[3u];
let _e419 = given.uStand;
return ((_e412 / vec2(_e415)) + _e419.yz);
}
fn main_1() {
var param_114: vec2<f32>;
var param_115: vec2<f32>;
var param_116: vec3<f32>;
var param_117: vec2<f32>;
var param_118: vec3<f32>;
var param_119: f32;
var param_120: vec3<f32>;
var param_121: vec2<f32>;
var phi_4326_: vec2<f32>;
var phi_4327_: vec3<f32>;
let _e339 = gl_FragCoord_1[0u];
let _e342 = given.uRes[1u];
let _e344 = gl_FragCoord_1[1u];
let _e346 = gl_FragCoord_1;
let _e351 = vec4<f32>(_e339, (_e342 - _e344), _e346.z, _e346.w).xy;
let _e353 = given.uRes;
let _e357 = ((_e351 - (_e353 * 0.5f)) / vec2(_e342));
let _e359 = given.uSize;
let _e362 = (_e357 / vec2((0.5f + _e359)));
let _e364 = given.uWorld;
let _e365 = (_e364 > 0.5f);
phi_4326_ = _e362;
if _e365 {
param_114 = _e362;
let _e366 = worldStand_f((&param_114));
phi_4326_ = _e366;
}
let _e368 = phi_4326_;
param_115 = _e368;
let _e369 = render_f((&param_115));
let _e370 = max(_e369, vec3<f32>(0f, 0f, 0f));
phi_4327_ = _e370;
if _e365 {
param_116 = _e370;
param_117 = _e357;
let _e371 = worldColour_f((&param_116), (&param_117));
phi_4327_ = _e371;
}
let _e373 = phi_4327_;
param_118 = _e373;
let _e375 = given.uHue;
param_119 = _e375;
let _e376 = hueShift_f((&param_118), (&param_119));
param_120 = _e376;
let _e377 = grade_f((&param_120));
let _e379 = given.uTime;
param_121 = (_e351 + vec2((fract(_e379) * 91.7f)));
let _e384 = hash21_f((&param_121));
let _e389 = clamp((_e377 + vec3(((_e384 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e389.x, _e389.y, _e389.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
